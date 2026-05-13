package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/auth"
	"mi_app/backend/internal/usecase"
)

type AuthHandler struct {
	usecase *usecase.UserUsecase
}

func NewAuthHandler(u *usecase.UserUsecase) *AuthHandler {
	return &AuthHandler{usecase: u}
}

func (h *AuthHandler) Login(w http.ResponseWriter, r *http.Request) {

	var req struct {
		Email    string
		Password string
	}

	json.NewDecoder(r.Body).Decode(&req)

	user, err := h.usecase.Login(req.Email, req.Password)
	if err != nil {
		http.Error(w, "invalid credentials", 401)
		return
	}

	token, err := auth.GenerateToken(user.ID)
	if err != nil {
		http.Error(w, "error generating token", 500)
		return
	}

	json.NewEncoder(w).Encode(map[string]string{
		"token": token,
	})
}
