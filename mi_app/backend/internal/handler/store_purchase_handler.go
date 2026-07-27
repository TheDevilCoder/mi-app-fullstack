package handler

import (
	"encoding/json"
	"fmt"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

type StorePurchaseRequest struct {
	PackQuantity int `json:"pack_quantity"`
}

type StorePurchaseResponse struct {
	Success bool   `json:"success"`
	Message string `json:"message"`
}

var userPackRepo *repository.UserPackRepository

func SetUserPackRepository(
	repo *repository.UserPackRepository,
) {
	userPackRepo = repo
}

func StoreBuyHandler(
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

	var req StorePurchaseRequest

	err := json.NewDecoder(
		r.Body,
	).Decode(
		&req,
	)

	if err != nil {

		http.Error(
			w,
			"body invalido",
			http.StatusBadRequest,
		)

		return
	}

	userIDValue := r.Context().Value(
		middleware.UserIDKey,
	)

	tenantIDValue := r.Context().Value(
		middleware.TenantIDKey,
	)

	if userIDValue == nil || tenantIDValue == nil {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	userID := userIDValue.(int)
	tenantID := tenantIDValue.(int)

	if req.PackQuantity <= 0 {

		http.Error(
			w,
			"cantidad invalida",
			http.StatusBadRequest,
		)

		return
	}

	fmt.Println(
		"🛒 COMPRA:",
		req.PackQuantity,
		"packs",
	)

	// =========================
	// BUSCAR PACKS DISPONIBLES
	// =========================

	availablePacks, err := userPackRepo.GetAvailablePacks(
		tenantID,
		req.PackQuantity,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}

	// =========================
	// VALIDAR STOCK
	// =========================

	if len(availablePacks) < req.PackQuantity {

		availableCount, err := userPackRepo.GetAvailablePackCount(
			tenantID,
		)

		if err != nil {

			http.Error(
				w,
				err.Error(),
				http.StatusInternalServerError,
			)

			return
		}

		http.Error(
			w,
			fmt.Sprintf(
				"No hay %d packs disponibles. Actualmente quedan %d paquetes para la venta",
				req.PackQuantity,
				availableCount,
			),
			http.StatusBadRequest,
		)

		return
	}
	// =========================
	// ASIGNAR PACKS AL USUARIO
	// =========================

	for _, packID := range availablePacks {

		err = userPackRepo.AssignPackToUser(
			userID,
			tenantID,
			packID,
		)

		if err != nil {

			http.Error(
				w,
				err.Error(),
				http.StatusInternalServerError,
			)

			return
		}
	}

	resp := StorePurchaseResponse{
		Success: true,
		Message: fmt.Sprintf(
			"Compraste %d packs",
			req.PackQuantity,
		),
	}

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	err = json.NewEncoder(
		w,
	).Encode(
		resp,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}
}
