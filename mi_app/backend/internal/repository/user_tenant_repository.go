package repository

import (
	"database/sql"

	"mi_app/backend/internal/domain"
)

type UserTenantRepository struct {
	db *sql.DB
}

func NewUserTenantRepository(
	db *sql.DB,
) *UserTenantRepository {

	return &UserTenantRepository{
		db: db,
	}
}

func (r *UserTenantRepository) FindByUserID(
	userID int,
) (
	[]domain.UserTenant,
	error,
) {
	query := `
	SELECT
	ut.id,
	ut.user_id,
	ut.tenant_id,
	ut.role,
	ut.is_default,
	t.name
	FROM user_tenants ut
	INNER JOIN tenants t
	ON t.id = ut.tenant_id
	WHERE ut.user_id = $1
	ORDER BY ut.is_default DESC, ut.id ASC
	`

	rows, err := r.db.Query(
		query,
		userID,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var result []domain.UserTenant

	for rows.Next() {

		var item domain.UserTenant

		err := rows.Scan(
			&item.ID,
			&item.UserID,
			&item.TenantID,
			&item.Role,
			&item.IsDefault,
			&item.TenantName,
		)

		if err != nil {
			return nil, err
		}

		result = append(
			result,
			item,
		)
	}

	return result, nil
}
