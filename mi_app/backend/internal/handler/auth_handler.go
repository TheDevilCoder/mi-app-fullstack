package handler

import (
	"encoding/json"
	"mi_app/backend/internal/auth"
	"mi_app/backend/internal/usecase"
	"net/http"
)

type AuthHandler struct {
	usecase *usecase.UserUsecase
}

func NewAuthHandler(u *usecase.UserUsecase) *AuthHandler {
	return &AuthHandler{
		usecase: u,
	}
}

func writeJSON(
	w http.ResponseWriter,
	status int,
	data interface{},
) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(data)
}

func writeError(
	w http.ResponseWriter,
	status int,
	code string,
	message string,
) {
	writeJSON(
		w,
		status,
		map[string]string{
			"code":    code,
			"message": message,
		},
	)
}

func getFriendlyMessage(code string) string {
	switch code {

	case "INVALID_CREDENTIALS":
		return "Credenciales inválidas"

	case "TENANT_NOT_FOUND":
		return "No tiene tenant asociado"

	default:
		return "Error de autenticación"
	}
}

func (h *AuthHandler) Login(w http.ResponseWriter, r *http.Request) {

	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	var body struct {
		Email    string `json:"email"`
		Password string `json:"password"`
	}

	err := json.NewDecoder(r.Body).Decode(&body)
	if err != nil {
		http.Error(w, "invalid body", http.StatusBadRequest)
		return
	}

	ip := r.RemoteAddr
	userAgent := r.UserAgent()

	accessToken, refreshToken, err := h.usecase.Login(
		body.Email,
		body.Password,
		ip,
		userAgent,
	)

	if err != nil {
		http.Error(w, err.Error(), http.StatusUnauthorized)
		return
	}

	w.Header().Set("Content-Type", "application/json")

	json.NewEncoder(w).Encode(map[string]string{
		"access_token":  accessToken,
		"refresh_token": refreshToken,
	})
}

func (h *AuthHandler) Refresh(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {

		http.Error(
			w,
			"Method not allowed",
			http.StatusMethodNotAllowed,
		)

		return
	}

	var body struct {
		RefreshToken string `json:"refresh_token"`
	}

	err := json.NewDecoder(
		r.Body,
	).Decode(
		&body,
	)

	if err != nil {

		http.Error(
			w,
			"invalid body",
			http.StatusBadRequest,
		)

		return
	}

	accessToken, err := auth.RefreshAccessToken(
		body.RefreshToken,
	)

	if err != nil {

		http.Error(
			w,
			"invalid refresh token",
			http.StatusUnauthorized,
		)

		return
	}

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(w).Encode(
		map[string]string{
			"access_token": accessToken,
		},
	)
}
