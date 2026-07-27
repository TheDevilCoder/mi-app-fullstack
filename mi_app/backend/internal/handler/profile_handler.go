package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/dto"
	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/usecase"
)

type ProfileHandler struct {
	usecase *usecase.UserUsecase
}

func NewProfileHandler(
	u *usecase.UserUsecase,
) *ProfileHandler {

	return &ProfileHandler{
		usecase: u,
	}
}

// ==========================================
// GET PROFILE
// ==========================================

func (h *ProfileHandler) GetProfile(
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

	profile, err := h.usecase.GetProfile(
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

	json.NewEncoder(w).Encode(profile)
}

// ==========================================
// UPDATE PROFILE
// ==========================================

func (h *ProfileHandler) UpdateProfile(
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

	var request dto.UpdateProfileRequest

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

	err = h.usecase.UpdateProfile(
		userID,
		request,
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
			"message": "profile updated",
		},
	)
}
