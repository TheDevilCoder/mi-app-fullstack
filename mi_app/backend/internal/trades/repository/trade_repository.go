package repository

import (
	"database/sql"
	"fmt"
	"mi_app/backend/internal/trades/model"
	"time"
)

type TradeRepository struct {
	db *sql.DB
}

func NewTradeRepository(
	db *sql.DB,
) *TradeRepository {

	return &TradeRepository{
		db: db,
	}
}

// =====================================
// CREATE TRADE
// =====================================

func (r *TradeRepository) Create(
	trade *model.Trade,
) error {

	query := `
		INSERT INTO trades
		(
			tenant_id,
			from_user_id,
			to_user_id,
			requested_figurita_id,
			offered_figurita_id,
			status
		)

		VALUES
		($1,$2,$3,$4,$5,$6)

		RETURNING id, created_at, updated_at
	`

	//====================================================
	fmt.Println("========== CREATE TRADE ==========")
	fmt.Println("Tenant:", trade.TenantID)
	fmt.Println("From:", trade.FromUserID)
	fmt.Println("To:", trade.ToUserID)
	fmt.Println("Requested:", trade.RequestedFiguritaID)
	fmt.Println("Offered:", trade.OfferedFiguritaID)
	fmt.Println("Status:", trade.Status)
	fmt.Println("=================================")
	//====================================================

	return r.db.QueryRow(
		query,

		trade.TenantID,
		trade.FromUserID,
		trade.ToUserID,
		trade.RequestedFiguritaID,
		trade.OfferedFiguritaID,
		trade.Status,
	).Scan(

		&trade.ID,
		&trade.CreatedAt,
		&trade.UpdatedAt,
	)
}

//======================================
//== desde aca - comentado

// func (r *TradeRepository) Create(
// 	trade *model.Trade,
// ) error {

// 	query := `
// 		INSERT INTO trades
// 		(
// 			tenant_id,
// 			from_user_id,
// 			to_user_id,
// 			requested_figurita_id,
// 			offered_figurita_id,
// 			status
// 		)

// 		VALUES
// 		($1,$2,$3,$4,$5,$6)

// 		RETURNING id, created_at, updated_at
// 	`

// 	return r.db.QueryRow(
// 		query,

// 		trade.TenantID,
// 		trade.FromUserID,
// 		trade.ToUserID,
// 		trade.RequestedFiguritaID,
// 		trade.OfferedFiguritaID,
// 		trade.Status,
// 	).Scan(

// 		&trade.ID,
// 		&trade.CreatedAt,
// 		&trade.UpdatedAt,
// 	)
// }
//== hasta acá - comentado
//======================================

// =====================================
// GET BY ID
// =====================================

func (r *TradeRepository) GetByID(
	id int,
) (*model.Trade, error) {

	row := r.db.QueryRow(
		`
		SELECT
		id,
		tenant_id,
		from_user_id,
		to_user_id,
		requested_figurita_id,
		offered_figurita_id,
		status,
		created_at,
		updated_at

		FROM trades

		WHERE id=$1
		`,
		id,
	)

	trade := &model.Trade{}

	err := row.Scan(
		&trade.ID,
		&trade.TenantID,
		&trade.FromUserID,
		&trade.ToUserID,
		&trade.RequestedFiguritaID,
		&trade.OfferedFiguritaID,
		&trade.Status,
		&trade.CreatedAt,
		&trade.UpdatedAt,
	)

	if err != nil {

		return nil, err

	}

	return trade, nil
}

// =====================================
// GET SENT
// solicitudes enviadas
// =====================================

func (r *TradeRepository) GetByRequester(
	userID int,
) ([]model.Trade, error) {

	query := `
	SELECT
		id,
		tenant_id,
		from_user_id,
		to_user_id,
		requested_figurita_id,
		offered_figurita_id,
		status,
		created_at,
		updated_at

	FROM trades

	WHERE from_user_id=$1

	ORDER BY created_at DESC
	`

	return r.scanTrades(
		query,
		userID,
	)

}

// =====================================
// GET RECEIVED
// solicitudes recibidas
// =====================================

func (r *TradeRepository) GetByTarget(
	userID int,
) ([]model.Trade, error) {

	query := `
	SELECT
		id,
		tenant_id,
		from_user_id,
		to_user_id,
		requested_figurita_id,
		offered_figurita_id,
		status,
		created_at,
		updated_at

	FROM trades

	WHERE to_user_id=$1

	ORDER BY created_at DESC
	`

	return r.scanTrades(
		query,
		userID,
	)

}

// =====================================
// UPDATE TRADE
// =====================================

func (r *TradeRepository) Update(
	trade *model.Trade,
) error {

	query := `
	UPDATE trades

	SET
		offered_figurita_id = $1,
		status              = $2,
		updated_at          = NOW(),
		completed_at        = $3

	WHERE id = $4
	`

	var completedAt any

	if trade.Status == model.TradeCompleted {

		if trade.CompletedAt == nil {

			now := time.Now()

			trade.CompletedAt = &now
		}

		completedAt = trade.CompletedAt

	} else {

		completedAt = nil

	}

	_, err := r.db.Exec(

		query,

		trade.OfferedFiguritaID,
		trade.Status,
		completedAt,
		trade.ID,
	)

	return err
}

// =====================================
// UPDATE STATUS SIMPLE
// =====================================

func (r *TradeRepository) UpdateStatus(
	id int,
	status string,
) error {

	query := `
	UPDATE trades

	SET
		status=$1,
		updated_at=NOW()

	WHERE id=$2
	`

	_, err := r.db.Exec(
		query,
		status,
		id,
	)

	return err
}

// =====================================
// CREATE EVENT
// =====================================

func (r *TradeRepository) CreateEvent(
	event *model.TradeEvent,
) error {

	query := `
	INSERT INTO trade_events
	(
		trade_id,
		performed_by_user_id,
		event,
		metadata
	)

	VALUES
	($1,$2,$3,$4)

	RETURNING id, created_at
	`

	return r.db.QueryRow(

		query,

		event.TradeID,
		event.PerformedByUserID,
		event.Event,
		event.Metadata,
	).Scan(

		&event.ID,
		&event.CreatedAt,
	)

}

// =====================================
// GET RECEIVED DETAIL
// =====================================

func (r *TradeRepository) GetReceivedTradesDetail(
	userID int,
) ([]model.TradeListItem, error) {

	query := `
	SELECT
		t.id,
		t.tenant_id,

		t.from_user_id,
		uf.username,

		t.to_user_id,
		ut.username,

		t.requested_figurita_id,
		fr.name,

		t.offered_figurita_id,
		fo.name,

		t.status,
		t.created_at,
		t.updated_at,
		t.completed_at

	FROM trades t

	INNER JOIN users uf
		ON uf.id = t.from_user_id

	INNER JOIN users ut
		ON ut.id = t.to_user_id

	INNER JOIN figuritas fr
		ON fr.id = t.requested_figurita_id

	LEFT JOIN figuritas fo
		ON fo.id = t.offered_figurita_id

	WHERE t.to_user_id = $1

	ORDER BY t.created_at DESC
	`

	return r.scanTradeDetails(query, userID)
}

// =====================================
// GET SENT DETAIL
// =====================================

func (r *TradeRepository) GetSentTradesDetail(
	userID int,
) ([]model.TradeListItem, error) {

	query := `
	SELECT
		t.id,
		t.tenant_id,

		t.from_user_id,
		uf.username,

		t.to_user_id,
		ut.username,

		t.requested_figurita_id,
		fr.name,

		t.offered_figurita_id,
		fo.name,

		t.status,
		t.created_at,
		t.updated_at,
		t.completed_at

	FROM trades t

	INNER JOIN users uf
		ON uf.id = t.from_user_id

	INNER JOIN users ut
		ON ut.id = t.to_user_id

	INNER JOIN figuritas fr
		ON fr.id = t.requested_figurita_id

	LEFT JOIN figuritas fo
		ON fo.id = t.offered_figurita_id

	WHERE t.from_user_id = $1

	ORDER BY t.created_at DESC
	`

	return r.scanTradeDetails(query, userID)
}

// =====================================
// SCAN HELPER
// =====================================

func (r *TradeRepository) scanTrades(
	query string,
	param int,
) ([]model.Trade, error) {

	rows, err := r.db.Query(
		query,
		param,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	trades := []model.Trade{}

	for rows.Next() {

		var trade model.Trade

		err := rows.Scan(

			&trade.ID,
			&trade.TenantID,
			&trade.FromUserID,
			&trade.ToUserID,
			&trade.RequestedFiguritaID,
			&trade.OfferedFiguritaID,
			&trade.Status,
			&trade.CreatedAt,
			&trade.UpdatedAt,
		)

		if err != nil {
			return nil, err
		}

		trades = append(
			trades,
			trade,
		)

	}

	return trades, nil
}

// =====================================
// SCAN TRADE DETAILS HELPER
// =====================================

func (r *TradeRepository) scanTradeDetails(
	query string,
	param int,
) ([]model.TradeListItem, error) {

	rows, err := r.db.Query(
		query,
		param,
	)

	if err != nil {
		return nil, err
	}

	defer rows.Close()

	trades := []model.TradeListItem{}

	for rows.Next() {

		var trade model.TradeListItem

		err := rows.Scan(

			&trade.ID,
			&trade.TenantID,

			&trade.FromUserID,
			&trade.FromUsername,

			&trade.ToUserID,
			&trade.ToUsername,

			&trade.RequestedFiguritaID,
			&trade.RequestedFiguritaName,

			&trade.OfferedFiguritaID,
			&trade.OfferedFiguritaName,

			&trade.Status,

			&trade.CreatedAt,
			&trade.UpdatedAt,
			&trade.CompletedAt,
		)

		if err != nil {
			return nil, err
		}

		trades = append(
			trades,
			trade,
		)
	}

	return trades, nil
}

// =====================================
// PENDING RECEIVED COUNT
// =====================================

func (r *TradeRepository) GetPendingReceivedCount(
	userID int,
) (int, error) {

	var count int

	err := r.db.QueryRow(`
		SELECT COUNT(*)
		FROM trades
		WHERE
			to_user_id = $1
			AND status = 'pending'
	`,
		userID,
	).Scan(&count)

	return count, err
}

// =====================================
// PENDING SENT COUNT
// =====================================

func (r *TradeRepository) GetPendingSentCount(
	userID int,
) (int, error) {

	var count int

	err := r.db.QueryRow(`
		SELECT COUNT(*)
		FROM trades
		WHERE
			from_user_id = $1
			AND status = 'pending'
	`,
		userID,
	).Scan(&count)

	return count, err
}

func (r *TradeRepository) GetDashboardStats(
	userID int,
) (received int, sent int, completed int, err error) {

	err = r.db.QueryRow(`
		SELECT
			COUNT(*) FILTER (
				WHERE to_user_id = $1
				AND status = 'pending'
			) AS received,

			COUNT(*) FILTER (
				WHERE from_user_id = $1
				AND status = 'pending'
			) AS sent,

			COUNT(*) FILTER (
				WHERE (from_user_id = $1 OR to_user_id = $1)
				AND status = 'completed'
			) AS completed

		FROM trades
	`,
		userID,
	).Scan(
		&received,
		&sent,
		&completed,
	)

	return
}

func (r *TradeRepository) GetCompletedCount(
	userID int,
) (int, error) {

	var total int

	err := r.db.QueryRow(`
		SELECT COUNT(*)
		FROM trades
		WHERE
			(from_user_id = $1 OR to_user_id = $1)
			AND status = 'completed'
	`,
		userID,
	).Scan(&total)

	return total, err
}

// =====================================
// UNREAD EVENTS COUNT
// =====================================

func (r *TradeRepository) GetUnreadEventsCount(
	userID int,
) (int, error) {

	var total int

	err := r.db.QueryRow(`
		SELECT COUNT(*)
		FROM trade_events te
		INNER JOIN trades t
			ON t.id = te.trade_id
		WHERE
			te.read_at IS NULL
			AND te.performed_by_user_id <> $1
			AND (
				t.from_user_id = $1
				OR
				t.to_user_id = $1
			)
	`,
		userID,
	).Scan(&total)

	return total, err
}

// =====================================
// MARK EVENTS AS READ
// =====================================

func (r *TradeRepository) MarkEventsAsRead(
	userID int,
) error {

	_, err := r.db.Exec(`
		UPDATE trade_events te

		SET read_at = NOW()

		FROM trades t

		WHERE
			t.id = te.trade_id
			AND te.read_at IS NULL
			AND te.performed_by_user_id <> $1
			AND (
				t.from_user_id = $1
				OR
				t.to_user_id = $1
			)
	`,
		userID,
	)

	return err
}
