package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

type StoreHandler struct {
	repo *repository.StoreRepository
}

func NewStoreHandler(
	repo *repository.StoreRepository,
) *StoreHandler {

	return &StoreHandler{
		repo: repo,
	}
}

func (h *StoreHandler) GetStore(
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

	//-----------------------------------------------------------------------------------
	//- Bloque de código nuevo
	// MVP
	//tenantID := 1
	//-----------------------------------------------------------------------------------

	tenantIDValue := r.Context().Value(
		middleware.TenantIDKey,
	)

	if tenantIDValue == nil {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	tenantID := tenantIDValue.(int)

	items, err := h.repo.GetStoreOptions(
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

	json.NewEncoder(w).Encode(
		items,
	)
}
