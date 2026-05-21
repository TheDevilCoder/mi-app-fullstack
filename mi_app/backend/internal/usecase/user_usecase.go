package usecase

import (
	"errors"
	"fmt"
	"time"

	"golang.org/x/crypto/bcrypt"

	"mi_app/backend/internal/domain"
	"mi_app/backend/internal/services"
)

type UserRepository interface {
	Create(user *domain.User) (*domain.User, error)
	GetAll() ([]domain.User, error)
	GetByEmail(email string) (*domain.User, error)
	ExistsByEmail(email string) (bool, error)

	SaveResetToken(
		email string,
		token string,
		expiresAt string,
	) error

	GetByResetToken(
		token string,
	) (*domain.User, error)

	GetResetTokenInfo(
		token string,
	) (string, string, error)

	UpdatePasswordByResetToken(
		token string,
		newPassword string,
	) error
}

type UserUsecase struct {
	repo UserRepository
}

func NewUserUsecase(repo UserRepository) *UserUsecase {
	return &UserUsecase{
		repo: repo,
	}
}

// ---------------- CREATE USER ----------------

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

// ---------------- GET USERS ----------------

func (u *UserUsecase) GetUsers() ([]domain.User, error) {
	return u.repo.GetAll()
}

// ---------------- LOGIN ----------------

func (u *UserUsecase) Login(
	email,
	password string,
) (*domain.User, error) {

	user, err := u.repo.GetByEmail(email)

	if err != nil {
		return nil, errors.New("INVALID_CREDENTIALS")
	}

	err = bcrypt.CompareHashAndPassword(
		[]byte(user.Password),
		[]byte(password),
	)

	if err != nil {
		return nil, errors.New("INVALID_CREDENTIALS")
	}

	user.Password = ""

	return user, nil
}

// ---------------- FORGOT PASSWORD ----------------

func (u *UserUsecase) ForgotPassword(
	email string,
) error {

	user, err := u.repo.GetByEmail(email)

	if err != nil || user == nil {
		return errors.New("EMAIL_NOT_FOUND")
	}

	token := fmt.Sprintf(
		"%d",
		time.Now().UnixNano(),
	)

	expiresAt := time.Now().
		UTC().
		Add(2 * time.Hour).
		Format(time.RFC3339)

	err = u.repo.SaveResetToken(
		email,
		token,
		expiresAt,
	)

	if err != nil {
		return err
	}

	resetLink := "http://localhost:3000/reset-password?token=" + token

	go func(
		email,
		link string,
	) {

		err := services.SendResetEmail(
			email,
			link,
		)

		if err != nil {
			fmt.Println(
				"EMAIL ERROR:",
				err,
			)
		}

	}(
		email,
		resetLink,
	)

	return nil
}

// ---------------- RESET PASSWORD ----------------

func (u *UserUsecase) ResetPassword(
	token string,
	newPassword string,
) error {

	_, expiresStr, err := u.repo.GetResetTokenInfo(
		token,
	)

	if err != nil {
		return errors.New("INVALID_TOKEN")
	}

	expires, err := time.Parse(
		time.RFC3339,
		expiresStr,
	)

	if err != nil {
		return errors.New("CORRUPTED_TOKEN")
	}

	if time.Now().
		UTC().
		After(expires) {

		return errors.New("EXPIRED_TOKEN")
	}

	hashedPassword, err := bcrypt.GenerateFromPassword(
		[]byte(newPassword),
		bcrypt.DefaultCost,
	)

	if err != nil {
		return err
	}

	return u.repo.UpdatePasswordByResetToken(
		token,
		string(hashedPassword),
	)
}

// ---------------- RESET INFO ----------------

func (u *UserUsecase) GetResetUserInfo(
	token string,
) (
	string,
	string,
	error,
) {

	user, err := u.repo.GetByResetToken(
		token,
	)

	if err != nil {
		return "", "", errors.New("INVALID_TOKEN")
	}

	return user.Name,
		user.Email,
		nil
}
