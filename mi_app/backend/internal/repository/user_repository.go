package repository

import (
	"database/sql"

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
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(user.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, err
	}

	// 🚀 usar := SOLO una vez
	err = r.db.QueryRow(
		query,
		user.Name,
		user.Email,
		string(hashedPassword),
	).Scan(&user.ID)

	if err != nil {
		return nil, err
	}

	// no devolvemos password en texto plano
	user.Password = ""

	return user, nil
}

func (r *UserRepository) GetAll() ([]domain.User, error) {

	rows, err := r.db.Query("SELECT id, name, email FROM users")
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var users []domain.User

	for rows.Next() {
		var user domain.User

		err := rows.Scan(&user.ID, &user.Name, &user.Email)
		if err != nil {
			return nil, err
		}

		users = append(users, user)
	}

	return users, nil
}

func (r *UserRepository) GetByEmail(email string) (*domain.User, error) {

	query := "SELECT id, name, email, password FROM users WHERE email = $1"

	var user domain.User

	err := r.db.QueryRow(query, email).Scan(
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
