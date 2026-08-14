package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/trades/model"
	"mi_app/backend/internal/trades/usecase"
)

type TradeHandler struct {
	usecase *usecase.TradeUsecase
}

func NewTradeHandler(
	usecase *usecase.TradeUsecase,
) *TradeHandler {

	return &TradeHandler{
		usecase: usecase,
	}

}

// ==================================================
// CREAR SOLICITUD
// Usuario A pide figurita a Usuario B
// ==================================================

func (h *TradeHandler) CreateTrade(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {

		http.Error(
			w,
			"method not allowed",
			http.StatusMethodNotAllowed,
		)

		return
	}

	var trade model.Trade

	err := json.NewDecoder(r.Body).Decode(&trade)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	userID := r.Context().Value(middleware.UserIDKey).(int)
	tenantID := r.Context().Value(middleware.TenantIDKey).(int)

	trade.FromUserID = userID
	trade.TenantID = tenantID

	err = h.usecase.CreateTrade(
		&trade,
		userID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(w).Encode(trade)

}

// ==================================================
// SOLICITUDES ENVIADAS
// ==================================================

func (h *TradeHandler) GetSentTrades(
	w http.ResponseWriter,
	r *http.Request,
) {

	userIDValue := r.Context().Value(
		middleware.UserIDKey,
	)

	if userIDValue == nil {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	userID := userIDValue.(int)

	result, err := h.usecase.GetSentTrades(
		userID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}

	json.NewEncoder(
		w,
	).Encode(
		result,
	)

}

// ==================================================
// SOLICITUDES RECIBIDAS
// ==================================================

func (h *TradeHandler) GetReceivedTrades(
	w http.ResponseWriter,
	r *http.Request,
) {

	userIDValue := r.Context().Value(
		middleware.UserIDKey,
	)

	if userIDValue == nil {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	userID := userIDValue.(int)

	result, err := h.usecase.GetReceivedTrades(
		userID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}

	json.NewEncoder(
		w,
	).Encode(
		result,
	)

}

// ==================================================
// RECHAZAR SOLICITUD
// ==================================================

func (h *TradeHandler) RejectTrade(
	w http.ResponseWriter,
	r *http.Request,
) {

	var body struct {
		TradeID int `json:"trade_id"`
	}

	err := json.NewDecoder(
		r.Body,
	).Decode(
		&body,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	userIDValue := r.Context().Value(
		middleware.UserIDKey,
	)

	if userIDValue == nil {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	userID := userIDValue.(int)

	err = h.usecase.RejectTrade(
		body.TradeID,
		userID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	json.NewEncoder(
		w,
	).Encode(
		map[string]string{

			"status": "rejected",
		},
	)

}

// ==================================================
// ACEPTAR TRADE
// ==================================================

func (h *TradeHandler) AcceptTrade(
	w http.ResponseWriter,
	r *http.Request,
) {

	var body struct {
		TradeID    int `json:"trade_id"`
		FiguritaID int `json:"figurita_id"`
	}

	err := json.NewDecoder(r.Body).Decode(&body)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	userID := r.Context().Value(middleware.UserIDKey).(int)

	err = h.usecase.AcceptTrade(
		body.TradeID,
		userID,
		body.FiguritaID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	json.NewEncoder(w).Encode(
		map[string]string{
			"status": "accepted",
		},
	)

}

// ==================================================
// COMPLETAR TRADE
// ==================================================

func (h *TradeHandler) CompleteTrade(
	w http.ResponseWriter,
	r *http.Request,
) {

	var body struct {
		TradeID int `json:"trade_id"`
	}

	err := json.NewDecoder(r.Body).Decode(&body)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	err = h.usecase.CompleteTrade(
		body.TradeID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	json.NewEncoder(w).Encode(
		map[string]string{
			"status": "completed",
		},
	)

}

// ==================================================
// CONTRAOFERTA
// Usuario B ofrece una figurita
// ==================================================

func (h *TradeHandler) CounterOffer(
	w http.ResponseWriter,
	r *http.Request,
) {

	var body struct {
		TradeID    int `json:"trade_id"`
		FiguritaID int `json:"figurita_id"`
	}

	err := json.NewDecoder(
		r.Body,
	).Decode(
		&body,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	userID := r.Context().Value(
		middleware.UserIDKey,
	).(int)

	err = h.usecase.CounterOffer(
		body.TradeID,
		userID,
		body.FiguritaID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	json.NewEncoder(w).Encode(
		map[string]string{
			"status": "counter_offer_created",
		},
	)

}

// ==================================================
// CONFIRMAR TRADE
// Usuario A acepta o cancela contraoferta
// ==================================================

func (h *TradeHandler) ConfirmTrade(
	w http.ResponseWriter,
	r *http.Request,
) {

	var body struct {
		TradeID int `json:"trade_id"`

		Accept bool `json:"accept"`
	}

	err := json.NewDecoder(
		r.Body,
	).Decode(
		&body,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	userID := r.Context().Value(
		middleware.UserIDKey,
	).(int)

	err = h.usecase.ConfirmTrade(
		body.TradeID,
		userID,
		body.Accept,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	json.NewEncoder(w).Encode(
		map[string]string{
			"status": "confirmed",
		},
	)

}

// ==================================================
// MARCAR NOTIFICACIONES COMO LEÍDAS
// ==================================================

func (h *TradeHandler) MarkEventsAsRead(
	w http.ResponseWriter,
	r *http.Request,
) {

	userIDValue := r.Context().Value(
		middleware.UserIDKey,
	)

	if userIDValue == nil {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	userID := userIDValue.(int)

	err := h.usecase.MarkEventsAsRead(
		userID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(w).Encode(
		map[string]string{
			"status": "ok",
		},
	)

}
