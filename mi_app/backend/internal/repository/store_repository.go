package repository

import (
	"database/sql"
)

type StorePackOption struct {
	ID             int     `json:"id"`
	Title          string  `json:"title"`
	PackQuantity   int     `json:"pack_quantity"`
	PriceUSD       float64 `json:"price_usd"`
	RowPosition    int     `json:"row_position"`
	ColumnPosition int     `json:"column_position"`
}

type StoreRepository struct {
	db *sql.DB
}

func NewStoreRepository(
	db *sql.DB,
) *StoreRepository {

	return &StoreRepository{
		db: db,
	}
}

func (r *StoreRepository) GetStoreOptions(
	tenantID int,
) ([]StorePackOption, error) {

	rows, err := r.db.Query(`
		SELECT
			id,
			title,
			pack_quantity,
			price_usd,
			row_position,
			col_position
		FROM store_pack_options
		WHERE tenant_id=$1
		AND is_active=true
		ORDER BY
			row_position,
			col_position
	`, tenantID)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	var items []StorePackOption

	for rows.Next() {

		var item StorePackOption

		err := rows.Scan(
			&item.ID,
			&item.Title,
			&item.PackQuantity,
			&item.PriceUSD,
			&item.RowPosition,
			&item.ColumnPosition,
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
