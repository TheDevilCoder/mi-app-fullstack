package model

import "time"

type Trade struct {
	ID int `json:"id"`

	TenantID int `json:"tenant_id"`

	// Usuario que inicia el intercambio
	FromUserID int `json:"from_user_id"`

	// Usuario dueño de la figurita solicitada
	ToUserID int `json:"to_user_id"`

	// Figurita que pide el usuario A
	RequestedFiguritaID int `json:"requested_figurita_id"`

	// Figurita que ofrece el usuario B
	OfferedFiguritaID *int `json:"offered_figurita_id"`

	Status string `json:"status"`

	CreatedAt time.Time `json:"created_at"`

	UpdatedAt time.Time `json:"updated_at"`

	CompletedAt *time.Time `json:"completed_at"`
}

// ======================================================
// TRADE LIST ITEM
// Modelo enriquecido para mostrar Trades en la UI
// ======================================================

type TradeListItem struct {
	ID int `json:"id"`

	TenantID int `json:"tenant_id"`

	FromUserID   int    `json:"from_user_id"`
	FromUsername string `json:"from_username"`

	ToUserID   int    `json:"to_user_id"`
	ToUsername string `json:"to_username"`

	RequestedFiguritaID   int    `json:"requested_figurita_id"`
	RequestedFiguritaName string `json:"requested_figurita_name"`

	OfferedFiguritaID   *int    `json:"offered_figurita_id"`
	OfferedFiguritaName *string `json:"offered_figurita_name"`

	Status string `json:"status"`

	CreatedAt   time.Time  `json:"created_at"`
	UpdatedAt   time.Time  `json:"updated_at"`
	CompletedAt *time.Time `json:"completed_at"`
}
