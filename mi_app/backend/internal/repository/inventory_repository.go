package repository

import (
	"database/sql"
	"fmt"
)

type InventoryRepository struct {
	db       *sql.DB
	userRepo *UserRepository
}

func NewInventoryRepository(
	db *sql.DB,
	userRepo *UserRepository,
) *InventoryRepository {

	return &InventoryRepository{
		db:       db,
		userRepo: userRepo,
	}
}

type InventoryItem struct {
	FiguritaID   int    `json:"figurita_id"`
	Name         string `json:"name"`
	Rarity       string `json:"rarity"`
	ImageURL     string `json:"image_url"`
	ThumbnailURL string `json:"thumbnail_url"`
	Quantity     int    `json:"quantity"`
	// Status       string `json:"status"`
}

// =====================================================
// AGREGAR FIGURITA
// =====================================================

func (r *InventoryRepository) AddFigurita(
	userID int,
	tenantID int,
	figuritaID int,
) error {

	var id int
	var quantity int
	var status string

	err := r.db.QueryRow(`
		SELECT
			id,
			quantity,
			status
		FROM user_inventory_items
		WHERE
			user_id=$1
			AND tenant_id=$2
			AND figurita_id=$3
	`,
		userID,
		tenantID,
		figuritaID,
	).Scan(
		&id,
		&quantity,
		&status,
	)

	// No existe todavía

	if err == sql.ErrNoRows {

		_, err = r.db.Exec(`
			INSERT INTO user_inventory_items
			(
				user_id,
				tenant_id,
				figurita_id,
				quantity,
				status
			)
			VALUES
			($1,$2,$3,1,'owned')
		`,
			userID,
			tenantID,
			figuritaID,
		)

		return err
	}

	if err != nil {
		return err
	}

	// Ya existía → pasa a duplicada

	newQty := quantity + 1

	_, err = r.db.Exec(`
		UPDATE user_inventory_items
		SET
			quantity=$1,
			status='duplicate'
		WHERE id=$2
	`,
		newQty,
		id,
	)

	if err != nil {
		return err
	}

	// Economía

	return r.userRepo.AddCoins(
		userID,
		1,
	)
}

// =====================================================
// QUITAR FIGURITA
// =====================================================

func (r *InventoryRepository) RemoveFigurita(
	userID int,
	tenantID int,
	figuritaID int,
) error {

	var id int
	var quantity int

	err := r.db.QueryRow(`
		SELECT
			id,
			quantity
		FROM user_inventory_items
		WHERE
			user_id=$1
			AND tenant_id=$2
			AND figurita_id=$3
	`,
		userID,
		tenantID,
		figuritaID,
	).Scan(
		&id,
		&quantity,
	)

	if err == sql.ErrNoRows {
		return fmt.Errorf("figurita not found")
	}

	if err != nil {
		return err
	}

	if quantity <= 0 {
		return fmt.Errorf("user does not own figurita")
	}

	// Última copia

	if quantity == 1 {

		_, err = r.db.Exec(`
			DELETE
			FROM user_inventory_items
			WHERE id=$1
		`,
			id,
		)

		return err
	}

	// Todavía quedan duplicadas

	newQty := quantity - 1

	status := "duplicate"

	if newQty == 1 {
		status = "owned"
	}

	_, err = r.db.Exec(`
		UPDATE user_inventory_items
		SET
			quantity=$1,
			status=$2
		WHERE id=$3
	`,
		newQty,
		status,
		id,
	)

	return err
}

// =====================================================
// TIENE FIGURITA
// =====================================================

func (r *InventoryRepository) HasFigurita(
	userID int,
	tenantID int,
	figuritaID int,
) (bool, error) {

	var quantity int

	err := r.db.QueryRow(`
		SELECT quantity
		FROM user_inventory_items
		WHERE
			user_id=$1
			AND tenant_id=$2
			AND figurita_id=$3
	`,
		userID,
		tenantID,
		figuritaID,
	).Scan(
		&quantity,
	)

	if err == sql.ErrNoRows {
		return false, nil
	}

	if err != nil {
		return false, err
	}

	return quantity > 0, nil
}

// =====================================================
// INVENTARIO
// =====================================================

func (r *InventoryRepository) GetInventory(
	userID int,
	tenantID int,
) ([]InventoryItem, error) {

	rows, err := r.db.Query(`
	SELECT
		f.id,
		f.name,
		f.rarity,
		COALESCE(f.image_url,''),
		COALESCE(f.thumbnail_url,''),
		SUM(ui.quantity) as quantity
	FROM user_inventory_items ui
	INNER JOIN figuritas f
		ON f.id = ui.figurita_id
	WHERE
		ui.user_id=$1
		AND ui.tenant_id=$2
	GROUP BY
		f.id, f.name, f.rarity, f.image_url, f.thumbnail_url
	ORDER BY f.id
`,
		userID,
		tenantID,
	)
	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var items []InventoryItem

	for rows.Next() {

		var item InventoryItem

		err := rows.Scan(
			&item.FiguritaID,
			&item.Name,
			&item.Rarity,
			&item.ImageURL,
			&item.ThumbnailURL,
			&item.Quantity,
		)

		if err != nil {
			return nil, err
		}

		items = append(
			items,
			item,
		)
	}

	return items, nil
}

func (r *InventoryRepository) GetDuplicateCount(
	userID int,
	tenantID int,
) (int, error) {

	var count int

	err := r.db.QueryRow(`
		SELECT COALESCE(SUM(quantity - 1), 0)
		FROM user_inventory_items
		WHERE
			user_id = $1
			AND tenant_id = $2
			AND quantity > 1
	`,
		userID,
		tenantID,
	).Scan(&count)

	return count, err
}
