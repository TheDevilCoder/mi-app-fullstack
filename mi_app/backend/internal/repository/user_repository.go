package repository

import (
	"database/sql"
	"errors"
	"time"

	"mi_app/backend/internal/domain"

	"golang.org/x/crypto/bcrypt"
)

type UserRepository struct {
	db *sql.DB
}

func NewUserRepository(db *sql.DB) *UserRepository {
	return &UserRepository{db: db}
}

func (r *UserRepository) Create(user *domain.User) (*domain.User, error) {

	query := "INSERT INTO users (name, email, password) VALUES ($1, $2, $3) RETURNING id"

	// 🔐 hash password
	hashedPassword, err := bcrypt.GenerateFromPassword(
		[]byte(user.Password),
		bcrypt.DefaultCost,
	)

	if err != nil {
		return nil, err
	}

	err = r.db.QueryRow(
		query,
		user.Name,
		user.Email,
		string(hashedPassword),
	).Scan(&user.ID)

	if err != nil {
		return nil, err
	}

	user.Password = ""

	return user, nil
}

func (r *UserRepository) GetAll() ([]domain.User, error) {

	rows, err := r.db.Query(
		"SELECT id, name, email FROM users",
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var users []domain.User

	for rows.Next() {

		var user domain.User

		err := rows.Scan(
			&user.ID,
			&user.Name,
			&user.Email,
		)

		if err != nil {
			return nil, err
		}

		users = append(
			users,
			user,
		)
	}

	return users, nil
}

func (r *UserRepository) GetByEmail(
	email string,
) (
	*domain.User,
	error,
) {

	query := `
		SELECT id, name, email, password
		FROM users
		WHERE email = $1
	`

	var user domain.User

	err := r.db.QueryRow(
		query,
		email,
	).Scan(
		&user.ID,
		&user.Name,
		&user.Email,
		&user.Password,
	)

	if err != nil {
		return nil, err
	}

	return &user, nil
}

func (r *UserRepository) SaveResetToken(
	email string,
	token string,
	expiresAt string,
) error {

	query := `
		UPDATE users
		SET reset_token = $1,
		    reset_expires = $2
		WHERE email = $3
	`

	_, err := r.db.Exec(
		query,
		token,
		expiresAt,
		email,
	)

	return err
}

func (r *UserRepository) GetByResetToken(
	token string,
) (
	*domain.User,
	error,
) {

	query := `
		SELECT
			id,
			name,
			email,
			password,
			reset_token,
			reset_expires
		FROM users
		WHERE reset_token = $1
	`

	var user domain.User
	var resetExpires sql.NullTime

	err := r.db.QueryRow(
		query,
		token,
	).Scan(
		&user.ID,
		&user.Name,
		&user.Email,
		&user.Password,
		&user.ResetToken,
		&resetExpires,
	)

	if err != nil {
		return nil, err
	}

	if resetExpires.Valid {
		user.ResetExpiresAt = resetExpires.Time
	}

	return &user, nil
}

func (r *UserRepository) ExistsByEmail(
	email string,
) (
	bool,
	error,
) {

	var count int

	err := r.db.QueryRow(
		"SELECT COUNT(*) FROM users WHERE email = $1",
		email,
	).Scan(&count)

	if err != nil {
		return false, err
	}

	return count > 0, nil
}

func (r *UserRepository) UpdatePasswordByResetToken(
	token string,
	newPassword string,
) error {

	query := `
		UPDATE users
		SET password = $1,
		    reset_token = NULL,
		    reset_expires = NULL
		WHERE reset_token = $2
	`

	result, err := r.db.Exec(
		query,
		newPassword,
		token,
	)

	if err != nil {
		return err
	}

	rows, err := result.RowsAffected()

	if err != nil {
		return err
	}

	if rows == 0 {
		return errors.New(
			"token no encontrado",
		)
	}

	return nil
}

func (r *UserRepository) GetResetTokenInfo(
	token string,
) (
	string,
	string,
	error,
) {

	query := `
		SELECT email, reset_expires
		FROM users
		WHERE reset_token = $1
	`

	var email string
	var expires time.Time

	err := r.db.QueryRow(
		query,
		token,
	).Scan(
		&email,
		&expires,
	)

	if err != nil {
		return "", "", err
	}

	return email,
		expires.UTC().Format(time.RFC3339),
		nil
}

//
// 🪙 ECONOMÍA DEL JUEGO (NUEVO)
//

func (r *UserRepository) AddCoins(
	userID int,
	amount int,
) error {

	_, err := r.db.Exec(`
		UPDATE users
		SET coins = COALESCE(coins, 0) + $1
		WHERE id = $2
	`,
		amount,
		userID,
	)

	return err
}

// ==========================================
// =  GetByID
// ==========================================
func (r *UserRepository) GetByID(
	id int,
) (
	*domain.User,
	error,
) {

	query := `
		SELECT
			id,
			name,
			email,
			username,
			photo_url,
			avatar_url,
			language_code,
			coins,
			google_id,
			is_active,
			created_at,
			updated_at
		FROM users
		WHERE id = $1
	`

	var user domain.User

	err := r.db.QueryRow(
		query,
		id,
	).Scan(
		&user.ID,
		&user.Name,
		&user.Email,
		&user.Username,
		&user.PhotoURL,
		&user.AvatarURL,
		&user.LanguageCode,
		&user.Coins,
		&user.GoogleID,
		&user.IsActive,
		&user.CreatedAt,
		&user.UpdatedAt,
	)

	if err != nil {
		return nil, err
	}

	return &user, nil
}

// ==========================================
// PROFILE
// ==========================================

func (r *UserRepository) GetProfile(
	userID int,
) (*domain.User, error) {

	query := `
	SELECT
		id,
		name,
		email,
		username,
		photo_url,
		avatar_url,
		language_code,
		coins
	FROM users
	WHERE id = $1
	`

	var user domain.User

	err := r.db.QueryRow(
		query,
		userID,
	).Scan(
		&user.ID,
		&user.Name,
		&user.Email,
		&user.Username,
		&user.PhotoURL,
		&user.AvatarURL,
		&user.LanguageCode,
		&user.Coins,
	)

	if err != nil {
		return nil, err
	}

	return &user, nil
}

func (r *UserRepository) UpdateProfile(
	userID int,
	username *string,
	photoURL *string,
	avatarURL *string,
	languageCode *string,
) error {

	query := `
	UPDATE users
	SET
		username = $1,
		photo_url = $2,
		avatar_url = $3,
		language_code = $4,
		updated_at = NOW()
	WHERE id = $5
	`

	_, err := r.db.Exec(
		query,
		username,
		photoURL,
		avatarURL,
		languageCode,
		userID,
	)

	return err
}
