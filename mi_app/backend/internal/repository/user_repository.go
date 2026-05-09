package repository

import (
	"database/sql"

	"mi_app/backend/internal/domain"
)

type UserRepository struct {
	db *sql.DB
}

func NewUserRepository(db *sql.DB) *UserRepository {
	return &UserRepository{db: db}
}

func (r *UserRepository) Create(user domain.User) (domain.User, error) {

	query := "INSERT INTO users(name, email) VALUES($1, $2) RETURNING id"

	err := r.db.QueryRow(query, user.Name, user.Email).Scan(&user.ID)

	if err != nil {
		return user, err
	}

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
