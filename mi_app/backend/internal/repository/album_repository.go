package repository

import (
	"database/sql"
	"errors"
)

type AlbumRepository struct {
	db *sql.DB
}

func NewAlbumRepository(db *sql.DB) *AlbumRepository {
	return &AlbumRepository{db: db}
}

type AlbumItem struct {
	FiguritaID int
	Status     string
	Quantity   int
}

// ==========================
// GET ALBUM
// ==========================
func (r *AlbumRepository) GetUserAlbum(userID, tenantID int) ([]AlbumItem, error) {

	rows, err := r.db.Query(`
		SELECT figurita_id, status, quantity
		FROM user_inventory_items
		WHERE user_id=$1 AND tenant_id=$2
	`, userID, tenantID)

	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var items []AlbumItem

	for rows.Next() {
		var item AlbumItem

		err := rows.Scan(&item.FiguritaID, &item.Status, &item.Quantity)
		if err != nil {
			return nil, err
		}

		items = append(items, item)
	}

	return items, nil
}

// ==========================
// 🧩 PEGA FIGURITA (CON REGLAS)
// ==========================
func (r *AlbumRepository) PasteFigurita(userID, tenantID, figuritaID, page, position int) error {

	var status string

	err := r.db.QueryRow(`
		SELECT status
		FROM user_inventory_items
		WHERE user_id=$1
		  AND tenant_id=$2
		  AND figurita_id=$3
	`, userID, tenantID, figuritaID).Scan(&status)

	if err == sql.ErrNoRows {
		return errors.New("figurita no existe en inventario")
	}

	if err != nil {
		return err
	}

	// =========================
	// YA PEGADA → NO HACER NADA
	// =========================
	if status == "pasted" {
		return errors.New("figurita ya está pegada")
	}

	// =========================
	// PEGAR FIGURITA
	// =========================
	_, err = r.db.Exec(`
		UPDATE user_inventory_items
		SET status = 'pasted'
		WHERE user_id=$1
		  AND tenant_id=$2
		  AND figurita_id=$3
	`, userID, tenantID, figuritaID)

	return err
}

type AlbumStats struct {
	Pasted int
	Total  int
}

func (r *AlbumRepository) GetAlbumStats(
	userID int,
	tenantID int,
) (int, int, error) {

	var stats AlbumStats

	err := r.db.QueryRow(`
		SELECT
			COUNT(*) FILTER (WHERE status = 'pasted') AS pasted,
			COUNT(*) AS total
		FROM user_inventory_items
		WHERE user_id = $1
		  AND tenant_id = $2
	`,
		userID,
		tenantID,
	).Scan(
		&stats.Pasted,
		&stats.Total,
	)
	if err != nil {
		return 0, 0, err
	}

	return stats.Pasted, stats.Total, nil
}
