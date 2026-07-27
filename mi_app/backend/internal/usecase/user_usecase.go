package usecase

import (
	"errors"
	"fmt"
	"time"

	"mi_app/backend/internal/auth"
	"mi_app/backend/internal/domain"
	"mi_app/backend/internal/dto"
	"mi_app/backend/internal/services"

	"golang.org/x/crypto/bcrypt"
)

// =========================
// REPOSITORIES
// =========================

type UserRepository interface {
	Create(user *domain.User) (*domain.User, error)
	GetAll() ([]domain.User, error)
	GetByEmail(email string) (*domain.User, error)
	GetByID(id int) (*domain.User, error)
	ExistsByEmail(email string) (bool, error)

	GetProfile(userID int) (*domain.User, error)

	UpdateProfile(
		userID int,
		username *string,
		photoURL *string,
		avatarURL *string,
		languageCode *string,
	) error

	SaveResetToken(email string, token string, expiresAt string) error
	GetByResetToken(token string) (*domain.User, error)
	GetResetTokenInfo(token string) (string, string, error)
	UpdatePasswordByResetToken(token string, newPassword string) error
}

type UserTenantRepository interface {
	FindByUserID(userID int) ([]domain.UserTenant, error)
}

type LoginHistoryRepository interface {
	Save(userID int, tenantID int, ip string, userAgent string) error
}

type TenantRepository interface {
	FindByID(id int) (*domain.Tenant, error)
}

// =========================
// DTO
// =========================

type TenantBootstrap struct {
	ID             int     `json:"id"`
	Name           string  `json:"name"`
	Role           string  `json:"role"`
	IsDefault      bool    `json:"is_default"`
	LogoURL        *string `json:"logo_url"`
	BackgroundURL  *string `json:"background_url"`
	PrimaryColor   *string `json:"primary_color"`
	SecondaryColor *string `json:"secondary_color"`
	LanguageCode   *string `json:"language_code"`
}

type MeBootstrapResponse struct {
	User            dto.MeUser        `json:"user"`
	CurrentTenantID int               `json:"current_tenant_id"`
	Role            string            `json:"role"`
	Tenants         []TenantBootstrap `json:"tenants"`
}

// =========================
// USECASE
// =========================

type UserUsecase struct {
	repo           UserRepository
	userTenant     UserTenantRepository
	loginRepo      LoginHistoryRepository
	tenantRepo     TenantRepository
	sessionService *services.SessionService
}

func NewUserUsecase(
	repo UserRepository,
	userTenant UserTenantRepository,
	loginRepo LoginHistoryRepository,
	tenantRepo TenantRepository,
	sessionService *services.SessionService,
) *UserUsecase {

	return &UserUsecase{
		repo:           repo,
		userTenant:     userTenant,
		loginRepo:      loginRepo,
		tenantRepo:     tenantRepo,
		sessionService: sessionService,
	}
}

// =========================
// LOGIN
// =========================

func (u *UserUsecase) Login(
	email,
	password string,
	ip string,
	userAgent string,
) (string, string, error) {

	user, err := u.repo.GetByEmail(email)
	if err != nil {
		return "", "", errors.New("INVALID_CREDENTIALS")
	}

	err = bcrypt.CompareHashAndPassword(
		[]byte(user.Password),
		[]byte(password),
	)

	if err != nil {
		return "", "", errors.New("INVALID_CREDENTIALS")
	}

	tenants, err := u.userTenant.FindByUserID(user.ID)
	if err != nil || len(tenants) == 0 {
		return "", "", errors.New("TENANT_NOT_FOUND")
	}

	var selected *domain.UserTenant

	for i := range tenants {
		if tenants[i].IsDefault {
			selected = &tenants[i]
			break
		}
	}

	if selected == nil {
		selected = &tenants[0]
	}

	// 🧠 PRO: guardar tenant activo en Redis
	_ = u.sessionService.SetActiveTenant(
		user.ID,
		selected.TenantID,
	)

	accessToken, err := auth.GenerateJWT(
		user.ID,
		selected.TenantID,
		selected.Role,
	)
	if err != nil {
		return "", "", err
	}

	refreshToken, err := auth.GenerateRefreshToken(
		user.ID,
		selected.TenantID,
		selected.Role,
	)
	if err != nil {
		return "", "", err
	}

	_ = u.loginRepo.Save(
		user.ID,
		selected.TenantID,
		ip,
		userAgent,
	)

	return accessToken, refreshToken, nil
}

// =========================
// CREATE USER
// =========================

func (u *UserUsecase) CreateUser(
	name,
	email,
	password string,
) (*domain.User, error) {

	exists, err := u.repo.ExistsByEmail(email)
	if err != nil {
		return nil, err
	}

	if exists {
		return nil, errors.New("USER_ALREADY_EXISTS")
	}

	user := &domain.User{
		Name:     name,
		Email:    email,
		Password: password,
	}

	return u.repo.Create(user)
}

// =========================
// GET USERS
// =========================

func (u *UserUsecase) GetUsers() ([]domain.User, error) {
	return u.repo.GetAll()
}

// =========================
// FORGOT PASSWORD
// =========================

func (u *UserUsecase) ForgotPassword(email string) error {

	user, err := u.repo.GetByEmail(email)
	if err != nil || user == nil {
		return errors.New("EMAIL_NOT_FOUND")
	}

	token := fmt.Sprintf("%d", time.Now().UnixNano())

	expiresAt := time.Now().UTC().Add(2 * time.Hour).Format(time.RFC3339)

	return u.repo.SaveResetToken(email, token, expiresAt)
}

// =========================
// RESET PASSWORD
// =========================

func (u *UserUsecase) ResetPassword(token, newPassword string) error {

	_, expiresStr, err := u.repo.GetResetTokenInfo(token)
	if err != nil {
		return errors.New("INVALID_TOKEN")
	}

	expires, err := time.Parse(time.RFC3339, expiresStr)
	if err != nil {
		return errors.New("CORRUPTED_TOKEN")
	}

	if time.Now().UTC().After(expires) {
		return errors.New("EXPIRED_TOKEN")
	}

	hashed, err := bcrypt.GenerateFromPassword([]byte(newPassword), bcrypt.DefaultCost)
	if err != nil {
		return err
	}

	return u.repo.UpdatePasswordByResetToken(token, string(hashed))
}

// =========================
// RESET INFO
// =========================

func (u *UserUsecase) GetResetUserInfo(token string) (string, string, error) {

	user, err := u.repo.GetByResetToken(token)
	if err != nil {
		return "", "", errors.New("INVALID_TOKEN")
	}

	return user.Name, user.Email, nil
}

// =========================
// GET ME
// =========================

func (u *UserUsecase) GetMe(
	userID int,
	currentTenantID int,
	role string,
) (*MeBootstrapResponse, error) {

	dbUser, err := u.repo.GetByID(userID)
	if err != nil {
		return nil, err
	}

	userDTO := dto.MeUser{
		ID:           dbUser.ID,
		Name:         dbUser.Name,
		Email:        dbUser.Email,
		Username:     dbUser.Username,
		PhotoURL:     dbUser.PhotoURL,
		AvatarURL:    dbUser.AvatarURL,
		LanguageCode: dbUser.LanguageCode,
		Coins:        dbUser.Coins,
	}

	tenants, err := u.userTenant.FindByUserID(userID)
	if err != nil {
		return nil, err
	}

	var responseTenants []TenantBootstrap

	for _, item := range tenants {

		tenant, err := u.tenantRepo.FindByID(item.TenantID)
		if err != nil {
			continue
		}

		responseTenants = append(responseTenants, TenantBootstrap{
			ID:             tenant.ID,
			Name:           tenant.Name,
			Role:           item.Role,
			IsDefault:      item.IsDefault,
			LogoURL:        &tenant.LogoURL,
			BackgroundURL:  &tenant.BackgroundURL,
			PrimaryColor:   &tenant.PrimaryColor,
			SecondaryColor: &tenant.SecondaryColor,
			LanguageCode:   &tenant.LanguageCode,
		})
	}

	return &MeBootstrapResponse{
		User:            userDTO,
		CurrentTenantID: currentTenantID,
		Role:            role,
		Tenants:         responseTenants,
	}, nil
}

// =========================
// PROFILE
// =========================

func (u *UserUsecase) GetProfile(
	userID int,
) (*dto.ProfileResponse, error) {

	user, err := u.repo.GetProfile(userID)
	if err != nil {
		return nil, err
	}

	return &dto.ProfileResponse{
		ID:           user.ID,
		Name:         user.Name,
		Email:        user.Email,
		Username:     user.Username,
		PhotoURL:     user.PhotoURL,
		AvatarURL:    user.AvatarURL,
		LanguageCode: user.LanguageCode,
		Coins:        user.Coins,
	}, nil
}

func (u *UserUsecase) UpdateProfile(
	userID int,
	request dto.UpdateProfileRequest,
) error {

	return u.repo.UpdateProfile(
		userID,
		request.Username,
		request.PhotoURL,
		request.AvatarURL,
		request.LanguageCode,
	)
}

// =========================
// SWITCH TENANT (PRO)
// =========================

func (u *UserUsecase) SwitchTenant(
	userID int,
	tenantID int,
) (string, string, error) {

	tenants, err := u.userTenant.FindByUserID(userID)
	if err != nil {
		return "", "", err
	}

	var selected *domain.UserTenant

	for i := range tenants {
		if tenants[i].TenantID == tenantID {
			selected = &tenants[i]
			break
		}
	}

	if selected == nil {
		return "", "", errors.New("TENANT_NOT_ALLOWED")
	}

	// 🧠 PRO: actualizar Redis
	_ = u.sessionService.SetActiveTenant(userID, tenantID)

	accessToken, err := auth.GenerateJWT(
		userID,
		selected.TenantID,
		selected.Role,
	)
	if err != nil {
		return "", "", err
	}

	refreshToken, err := auth.GenerateRefreshToken(
		userID,
		selected.TenantID,
		selected.Role,
	)
	if err != nil {
		return "", "", err
	}

	return accessToken, refreshToken, nil
}

// =========================
// BOOTSTRAP
// =========================

func (u *UserUsecase) GetBootstrap(
	userID int,
	currentTenantID int,
) (*dto.BootstrapResponse, error) {

	user, err := u.repo.GetProfile(userID)
	if err != nil {
		return nil, err
	}

	tenant, err := u.tenantRepo.FindByID(currentTenantID)
	if err != nil {
		return nil, err
	}

	return &dto.BootstrapResponse{
		User: dto.MeUser{
			ID:           user.ID,
			Name:         user.Name,
			Email:        user.Email,
			Username:     user.Username,
			PhotoURL:     user.PhotoURL,
			AvatarURL:    user.AvatarURL,
			LanguageCode: user.LanguageCode,
			Coins:        user.Coins,
		},

		CurrentTenant: dto.BootstrapTenant{
			ID:           tenant.ID,
			Name:         tenant.Name,
			LanguageCode: tenant.LanguageCode,
		},

		ServerTime: time.Now().UTC().Format(time.RFC3339),
	}, nil
}
