package repository

import (
	"database/sql"
)

type LoginHistoryRepository struct {
	db *sql.DB
}

func NewLoginHistoryRepository(
	db *sql.DB,
) *LoginHistoryRepository {

	return &LoginHistoryRepository{
		db: db,
	}
}

func (r *LoginHistoryRepository) Save(
	userID int,
	tenantID int,
	ip string,
	userAgent string,
) error {

	query := `
	INSERT INTO login_history(
		user_id,
		tenant_id,
		ip,
		user_agent
	)
	VALUES($1,$2,$3,$4)
	`

	_, err := r.db.Exec(
		query,
		userID,
		tenantID,
		ip,
		userAgent,
	)

	return err
}
