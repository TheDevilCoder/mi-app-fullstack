package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/dto"
	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/usecase"
)

type TenantHandler struct {
	usecase *usecase.UserUsecase
}

func NewTenantHandler(
	u *usecase.UserUsecase,
) *TenantHandler {

	return &TenantHandler{
		usecase: u,
	}
}

func (h *TenantHandler) SwitchTenant(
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

	var request dto.SwitchTenantRequest

	err := json.NewDecoder(
		r.Body,
	).Decode(&request)

	if err != nil {

		http.Error(
			w,
			"invalid body",
			http.StatusBadRequest,
		)

		return
	}

	accessToken,
		refreshToken,
		err := h.usecase.SwitchTenant(
		userID,
		request.TenantID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusBadRequest,
		)

		return
	}

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(w).Encode(
		dto.SwitchTenantResponse{
			AccessToken:  accessToken,
			RefreshToken: refreshToken,
		},
	)
}
