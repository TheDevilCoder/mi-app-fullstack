package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

var myFiguritasRepo *repository.InventoryRepository

func SetMyFiguritasRepository(
	repo *repository.InventoryRepository,
) {
	myFiguritasRepo = repo
}

func MyFiguritasHandler(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodGet {

		http.Error(
			w,
			"method not allowed",
			http.StatusMethodNotAllowed,
		)

		return
	}

	userID := middleware.GetUserID(
		r.Context(),
	)

	tenantID := middleware.GetTenantID(
		r.Context(),
	)

	items, err := myFiguritasRepo.GetInventory(
		userID,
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

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(
		w,
	).Encode(
		items,
	)
}
