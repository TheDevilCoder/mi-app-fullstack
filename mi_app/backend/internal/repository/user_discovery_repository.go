package repository

import (
	"database/sql"

	"mi_app/backend/internal/dto"
)

type UserDiscoveryRepository struct {
	db *sql.DB
}

func NewUserDiscoveryRepository(
	db *sql.DB,
) *UserDiscoveryRepository {

	return &UserDiscoveryRepository{
		db: db,
	}
}

func (r *UserDiscoveryRepository) GetDiscoverUsers(
	tenantID int,
) (
	[]dto.UserDiscoveryResponse,
	error,
) {

	query := `
	SELECT
		u.id,

		COALESCE(
			NULLIF(u.username, ''),
			u.name
		) AS username,

		COALESCE(inv.total_figus, 0) AS total_figus,

		COALESCE(inv.duplicates, 0) AS duplicates,

		COALESCE(
			FLOOR(
				(album.album_count * 100.0) /
				NULLIF(total.total_cards, 0)
			),
			0
		) AS album_completion

	FROM users u

	LEFT JOIN (
		SELECT
			user_id,
			SUM(quantity) AS total_figus,
			SUM(
				CASE
					WHEN quantity > 1
					THEN quantity - 1
					ELSE 0
				END
			) AS duplicates
		FROM user_inventory_items
		WHERE tenant_id = $1
		GROUP BY user_id
	) inv
	ON inv.user_id = u.id

	LEFT JOIN (
		SELECT
			user_id,
			COUNT(*) AS album_count
		FROM user_album_items
		WHERE tenant_id = $1
		GROUP BY user_id
	) album
	ON album.user_id = u.id

	CROSS JOIN (
		SELECT COUNT(*) AS total_cards
		FROM figuritas
		WHERE tenant_id = $1
	) total

	WHERE EXISTS (
		SELECT 1
		FROM user_tenants ut
		WHERE ut.user_id = u.id
		AND ut.tenant_id = $1
	)

	ORDER BY username
	`

	rows, err := r.db.Query(
		query,
		tenantID,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var users []dto.UserDiscoveryResponse

	for rows.Next() {

		var user dto.UserDiscoveryResponse

		err := rows.Scan(
			&user.ID,
			&user.Username,
			&user.TotalFigus,
			&user.Duplicates,
			&user.AlbumCompletion,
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
