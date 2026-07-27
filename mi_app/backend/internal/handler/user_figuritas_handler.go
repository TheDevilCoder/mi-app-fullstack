package handler

import (
	"encoding/json"
	"net/http"
	"strconv"

	"mi_app/backend/internal/middleware"
)

func UserFiguritasHandler(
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

	userIDStr := r.URL.Query().Get(
		"user_id",
	)

	userID, err := strconv.Atoi(
		userIDStr,
	)

	if err != nil {

		http.Error(
			w,
			"invalid user_id",
			http.StatusBadRequest,
		)

		return
	}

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
