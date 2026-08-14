package usecase

import (
	"errors"
	"fmt"

	"mi_app/backend/internal/trades/model"
	"mi_app/backend/internal/trades/repository"
	"mi_app/backend/internal/usecase"
)

type TradeUsecase struct {
	repository *repository.TradeRepository

	inventoryUsecase *usecase.InventoryUsecase
}

func NewTradeUsecase(
	repository *repository.TradeRepository,
	inventoryUsecase *usecase.InventoryUsecase,
) *TradeUsecase {

	return &TradeUsecase{
		repository: repository,

		inventoryUsecase: inventoryUsecase,
	}
}

// ======================================================
// CREAR SOLICITUD INICIAL
// Usuario A pide figurita del Usuario B
// ======================================================

func (u *TradeUsecase) CreateTrade(
	trade *model.Trade,
	userID int,
) error {

	trade.Status = model.TradePending

	err := u.repository.Create(trade)

	if err != nil {
		return err
	}

	event := &model.TradeEvent{

		TradeID: trade.ID,

		PerformedByUserID: userID,

		Event: "TRADE_CREATED",

		Metadata: model.JSONMap{
			"status": trade.Status,
		},
	}

	return u.repository.CreateEvent(event)
}

// ======================================================
// SOLICITUDES ENVIADAS
// ======================================================

func (u *TradeUsecase) GetSentTrades(
	userID int,
) ([]model.TradeListItem, error) {

	return u.repository.GetSentTradesDetail(
		userID,
	)

}

// ======================================================
// SOLICITUDES RECIBIDAS
// ======================================================

func (u *TradeUsecase) GetReceivedTrades(
	userID int,
) ([]model.TradeListItem, error) {

	return u.repository.GetReceivedTradesDetail(
		userID,
	)

}

// ======================================================
// RECHAZAR SOLICITUD
// Usuario B rechaza
// ======================================================

func (u *TradeUsecase) RejectTrade(
	tradeID int,
	userID int,
) error {

	trade, err := u.repository.GetByID(
		tradeID,
	)

	if err != nil {
		return err
	}

	if trade.ToUserID != userID {

		return errors.New(
			"usuario no autorizado",
		)

	}

	trade.Status = model.TradeRejected

	err = u.repository.Update(
		trade,
	)

	if err != nil {
		return err
	}

	return u.repository.CreateEvent(
		&model.TradeEvent{

			TradeID: tradeID,

			PerformedByUserID: userID,

			Event: "TRADE_REJECTED",

			Metadata: model.JSONMap{
				"status": trade.Status,
			},
		},
	)

}

// ======================================================
// CONTRAOFERTA
// Usuario B ofrece figurita
// ======================================================

func (u *TradeUsecase) CounterOffer(
	tradeID int,
	userID int,
	figuritaID int,
) error {

	trade, err := u.repository.GetByID(
		tradeID,
	)

	if err != nil {
		return err
	}

	if trade.ToUserID != userID {

		return errors.New(
			"usuario no autorizado",
		)

	}

	trade.OfferedFiguritaID = &figuritaID

	trade.Status = model.TradeWaitingConfirmation

	err = u.repository.Update(
		trade,
	)

	if err != nil {
		return err
	}

	return u.repository.CreateEvent(
		&model.TradeEvent{

			TradeID: tradeID,

			PerformedByUserID: userID,

			Event: "COUNTER_OFFER_CREATED",

			Metadata: model.JSONMap{
				"figurita_id": figuritaID,
			},
		},
	)

}

// ======================================================
// CONFIRMACION FINAL
// Usuario A acepta o rechaza
// ======================================================

func (u *TradeUsecase) ConfirmTrade(
	tradeID int,
	userID int,
	accept bool,
) error {

	trade, err := u.repository.GetByID(
		tradeID,
	)

	if err != nil {
		return err
	}

	if trade.FromUserID != userID {

		return errors.New(
			"usuario no autorizado",
		)

	}

	if !accept {

		trade.Status = model.TradeCancelled

		err = u.repository.Update(
			trade,
		)

		if err != nil {
			return err
		}

		return u.repository.CreateEvent(
			&model.TradeEvent{

				TradeID: tradeID,

				PerformedByUserID: userID,

				Event: "TRADE_CANCELLED",

				Metadata: model.JSONMap{
					"status": trade.Status,
				},
			},
		)

	}

	trade.Status = model.TradeAccepted

	err = u.repository.Update(
		trade,
	)

	if err != nil {
		return err
	}

	return u.repository.CreateEvent(
		&model.TradeEvent{

			TradeID: tradeID,

			PerformedByUserID: userID,

			Event: "TRADE_ACCEPTED",

			Metadata: model.JSONMap{
				"status": trade.Status,
			},
		},
	)

}

// ======================================================
// COMPLETAR INTERCAMBIO
// ======================================================

func (u *TradeUsecase) CompleteTrade(
	tradeID int,
) error {

	trade, err := u.repository.GetByID(tradeID)
	if err != nil {
		return err
	}

	// ==================================================
	// SOLO SE PUEDE COMPLETAR SI ESTÁ ACCEPTED
	// ==================================================

	if trade.Status != model.TradeAccepted {
		return errors.New("trade no listo para completar")
	}

	// ==================================================
	// VALIDACIONES BASE
	// ==================================================

	if trade.OfferedFiguritaID == nil {
		return errors.New("trade does not contain offered figurita")
	}

	// ==================================================
	// CHECK STOCK REAL (IMPORTANTE)
	// esto es lo que resuelve el problema de múltiples trades
	// ==================================================

	hasRequested, err := u.inventoryUsecase.HasFigurita(
		trade.ToUserID,
		trade.TenantID,
		trade.RequestedFiguritaID,
	)

	if err != nil {
		return err
	}

	if !hasRequested {
		return errors.New("target user no longer owns requested figurita")
	}

	hasOffered, err := u.inventoryUsecase.HasFigurita(
		trade.FromUserID,
		trade.TenantID,
		*trade.OfferedFiguritaID,
	)

	if err != nil {
		return err
	}

	if !hasOffered {
		return errors.New("requester no longer owns offered figurita")
	}

	// ==================================================
	// REMOVER FIGURITAS
	// ==================================================

	err = u.inventoryUsecase.RemoveFigurita(
		trade.FromUserID,
		trade.TenantID,
		*trade.OfferedFiguritaID,
	)

	if err != nil {
		return err
	}

	err = u.inventoryUsecase.RemoveFigurita(
		trade.ToUserID,
		trade.TenantID,
		trade.RequestedFiguritaID,
	)

	if err != nil {
		return err
	}

	// ==================================================
	// AGREGAR FIGURITAS
	// ==================================================

	err = u.inventoryUsecase.AddFigurita(
		trade.FromUserID,
		trade.TenantID,
		trade.RequestedFiguritaID,
	)

	if err != nil {
		return err
	}

	err = u.inventoryUsecase.AddFigurita(
		trade.ToUserID,
		trade.TenantID,
		*trade.OfferedFiguritaID,
	)

	if err != nil {
		return err
	}

	// ==================================================
	// COMPLETAR TRADE
	// ==================================================

	trade.Status = model.TradeCompleted

	err = u.repository.Update(trade)
	if err != nil {
		return err
	}

	// ==================================================
	// EVENTO
	// ==================================================

	return u.repository.CreateEvent(&model.TradeEvent{
		TradeID:           tradeID,
		PerformedByUserID: trade.FromUserID,
		Event:             "TRADE_COMPLETED",
		Metadata: model.JSONMap{
			"status": trade.Status,
		},
	})
}

// ==================================================
// ACCEPT TRADE
// Usuario B acepta propuesta
// ==================================================

func (u *TradeUsecase) AcceptTrade(
	tradeID int,
	userID int,
	figuritaID int,
) error {

	trade, err := u.repository.GetByID(tradeID)
	if err != nil {
		return err
	}

	if trade.ToUserID != userID {
		return fmt.Errorf("user cannot accept this trade")
	}

	// ESTA ES LA LINEA QUE FALTABA
	trade.OfferedFiguritaID = &figuritaID

	trade.Status = model.TradeAccepted

	err = u.repository.Update(trade)
	if err != nil {
		return err
	}

	return u.repository.CreateEvent(
		&model.TradeEvent{
			TradeID:           tradeID,
			PerformedByUserID: userID,
			Event:             "TRADE_ACCEPTED",
			Metadata: model.JSONMap{
				"offered_figurita_id": figuritaID,
			},
		},
	)
}

// ==================================================
// MARCAR EVENTOS COMO LEÍDOS
// ==================================================

func (u *TradeUsecase) MarkEventsAsRead(
	userID int,
) error {

	return u.repository.MarkEventsAsRead(
		userID,
	)

}
