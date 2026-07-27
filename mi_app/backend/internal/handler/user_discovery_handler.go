package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/usecase"
)

type UserDiscoveryHandler struct {
	usecase *usecase.UserDiscoveryUsecase
}

func NewUserDiscoveryHandler(
	usecase *usecase.UserDiscoveryUsecase,
) *UserDiscoveryHandler {

	return &UserDiscoveryHandler{
		usecase: usecase,
	}
}

func (h *UserDiscoveryHandler) GetDiscoverUsers(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodGet {

		http.Error(
			w,
			"Method not allowed",
			http.StatusMethodNotAllowed,
		)

		return
	}

	tenantID := middleware.GetTenantID(
		r.Context(),
	)

	users, err := h.usecase.GetDiscoverUsers(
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
		users,
	)
}
