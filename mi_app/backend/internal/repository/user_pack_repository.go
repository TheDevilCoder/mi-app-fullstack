package repository

import (
	"database/sql"
	"time"
)

type UserPackRepository struct {
	db *sql.DB
}

func NewUserPackRepository(
	db *sql.DB,
) *UserPackRepository {

	return &UserPackRepository{
		db: db,
	}
}

type PackFigurita struct {
	FiguritaID int
}

type UserPack struct {
	ID         int
	UserID     int
	TenantID   int
	PackID     int
	AssignedAt time.Time
	OpenedAt   sql.NullTime
}

// =========================
// ASIGNAR PACK
// =========================

func (r *UserPackRepository) AssignPackToUser(
	userID int,
	tenantID int,
	packID int,
) error {

	_, err := r.db.Exec(`
		INSERT INTO user_packs
		(
			user_id,
			tenant_id,
			pack_id
		)
		VALUES
		($1,$2,$3)
	`,
		userID,
		tenantID,
		packID,
	)

	return err
}

// =========================
// PACKS CERRADOS
// =========================

func (r *UserPackRepository) GetClosedPacks(
	userID int,
	tenantID int,
) ([]UserPack, error) {

	rows, err := r.db.Query(`
		SELECT
			id,
			user_id,
			tenant_id,
			pack_id,
			assigned_at,
			opened_at
		FROM user_packs
		WHERE
			user_id=$1
			AND tenant_id=$2
			AND opened_at IS NULL
		ORDER BY assigned_at
	`,
		userID,
		tenantID,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var packs []UserPack

	for rows.Next() {

		var p UserPack

		err := rows.Scan(
			&p.ID,
			&p.UserID,
			&p.TenantID,
			&p.PackID,
			&p.AssignedAt,
			&p.OpenedAt,
		)

		if err != nil {
			return nil, err
		}

		packs = append(
			packs,
			p,
		)
	}

	return packs, nil
}

// =========================
// CANTIDAD CERRADOS
// =========================

func (r *UserPackRepository) GetClosedPackCount(
	userID int,
	tenantID int,
) (int, error) {

	var count int

	err := r.db.QueryRow(`
		SELECT COUNT(*)
		FROM user_packs
		WHERE
			user_id=$1
			AND tenant_id=$2
			AND opened_at IS NULL
	`,
		userID,
		tenantID,
	).Scan(&count)

	return count, err
}

// =========================
// OBTENER PACK
// =========================

func (r *UserPackRepository) GetUserPack(
	userPackID int,
) (*UserPack, error) {

	var p UserPack

	err := r.db.QueryRow(`
		SELECT
			id,
			user_id,
			tenant_id,
			pack_id,
			assigned_at,
			opened_at
		FROM user_packs
		WHERE id=$1
	`,
		userPackID,
	).Scan(
		&p.ID,
		&p.UserID,
		&p.TenantID,
		&p.PackID,
		&p.AssignedAt,
		&p.OpenedAt,
	)

	if err != nil {
		return nil, err
	}

	return &p, nil
}

// =========================
// MARCAR ABIERTO
// =========================

func (r *UserPackRepository) MarkPackOpened(
	userPackID int,
) error {

	_, err := r.db.Exec(`
		UPDATE user_packs
		SET opened_at = NOW()
		WHERE id = $1
	`,
		userPackID,
	)

	return err
}

// =========================
// PACKS DISPONIBLES
// =========================

func (r *UserPackRepository) GetAvailablePacks(
	tenantID int,
	limit int,
) ([]int, error) {

	rows, err := r.db.Query(`
		SELECT id
		FROM packs
		WHERE tenant_id = $1
		AND id NOT IN (
			SELECT pack_id
			FROM user_packs
		)
		ORDER BY id
		LIMIT $2
	`,
		tenantID,
		limit,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var packs []int

	for rows.Next() {

		var id int

		err := rows.Scan(
			&id,
		)

		if err != nil {
			return nil, err
		}

		packs = append(
			packs,
			id,
		)
	}

	return packs, nil
}

// =========================
// CANTIDAD DISPONIBLE
// =========================

func (r *UserPackRepository) GetAvailablePackCount(
	tenantID int,
) (int, error) {

	var count int

	err := r.db.QueryRow(`
		SELECT COUNT(*)
		FROM packs
		WHERE tenant_id = $1
		AND id NOT IN (
			SELECT pack_id
			FROM user_packs
		)
	`,
		tenantID,
	).Scan(
		&count,
	)

	return count, err
}

// =========================
// FIGURITAS DEL PACK
// =========================

func (r *UserPackRepository) GetPackFiguritas(
	packID int,
) ([]PackFigurita, error) {

	rows, err := r.db.Query(`
		SELECT
			lc.figurita_id
		FROM pack_cards pc
		INNER JOIN lot_cards lc
			ON lc.id = pc.lot_card_id
		WHERE pc.pack_id = $1
		ORDER BY pc.id
	`,
		packID,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var result []PackFigurita

	for rows.Next() {

		var item PackFigurita

		err := rows.Scan(
			&item.FiguritaID,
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
