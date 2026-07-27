package dto

type CreateTradeRequest struct {
	TargetID int `json:"target_id"`

	RequestedFiguritaID int `json:"requested_figurita_id"`
}

type CounterOfferRequest struct {
	OfferedFiguritaID int `json:"offered_figurita_id"`
}

type ConfirmTradeRequest struct {
	Accept bool `json:"accept"`
}

type TradeResponse struct {
	ID int `json:"id"`

	FromUserID int `json:"from_user_id"`

	ToUserID int `json:"to_user_id"`

	RequestedFiguritaID int `json:"requested_figurita_id"`

	OfferedFiguritaID *int `json:"offered_figurita_id"`

	Status string `json:"status"`
}

type TradeListItemResponse struct {
	ID int `json:"id"`

	Status string `json:"status"`

	FromUserID   int    `json:"from_user_id"`
	FromUsername string `json:"from_username"`

	ToUserID   int    `json:"to_user_id"`
	ToUsername string `json:"to_username"`

	RequestedFiguritaID   int    `json:"requested_figurita_id"`
	RequestedFiguritaName string `json:"requested_figurita_name"`

	OfferedFiguritaID   *int    `json:"offered_figurita_id"`
	OfferedFiguritaName *string `json:"offered_figurita_name"`
}
