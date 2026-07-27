package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/usecase"
)

type BootstrapHandler struct {
	usecase *usecase.UserUsecase
}

func NewBootstrapHandler(
	u *usecase.UserUsecase,
) *BootstrapHandler {

	return &BootstrapHandler{
		usecase: u,
	}
}

func (h *BootstrapHandler) Bootstrap(
	w http.ResponseWriter,
	r *http.Request,
) {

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

	response, err := h.usecase.GetBootstrap(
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

	json.NewEncoder(w).Encode(
		response,
	)
}
