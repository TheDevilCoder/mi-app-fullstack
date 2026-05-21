package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/auth"
	"mi_app/backend/internal/dto"
	"mi_app/backend/internal/usecase"
)

type AuthHandler struct {
	usecase *usecase.UserUsecase
}

type ErrorResponse struct {
	Code    string `json:"code"`
	Message string `json:"message"`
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
	w.Header().Set(
		"Content-Type",
		"application/json; charset=utf-8",
	)

	w.WriteHeader(status)

	err := json.NewEncoder(w).Encode(data)
	if err != nil {
		http.Error(
			w,
			"json encoding error",
			http.StatusInternalServerError,
		)
	}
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
		ErrorResponse{
			Code:    code,
			Message: message,
		},
	)
}

func getFriendlyMessage(code string) string {
	switch code {

	case "INVALID_CREDENTIALS":
		return "Credenciales inválidas"

	case "EMAIL_NOT_FOUND":
		return "El email especificado no existe"

	case "INVALID_TOKEN":
		return "Token inválido"

	case "EXPIRED_TOKEN":
		return "Token expirado"

	case "CORRUPTED_TOKEN":
		return "Token corrupto"

	case "USER_ALREADY_EXISTS":
		return "El email ya está registrado"

	default:
		return "Ocurrió un error"
	}
}

func (h *AuthHandler) Login(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {
		writeError(
			w,
			http.StatusMethodNotAllowed,
			"METHOD_NOT_ALLOWED",
			"Método no permitido",
		)
		return
	}

	var req dto.LoginRequest

	err := json.NewDecoder(
		r.Body,
	).Decode(&req)

	if err != nil {
		writeError(
			w,
			http.StatusBadRequest,
			"INVALID_BODY",
			"Body inválido",
		)
		return
	}

	user, err := h.usecase.Login(
		req.Email,
		req.Password,
	)

	if err != nil {

		code := err.Error()

		writeError(
			w,
			http.StatusUnauthorized,
			code,
			getFriendlyMessage(code),
		)

		return
	}

	accessToken, err := auth.GenerateJWT(
		user.ID,
	)

	if err != nil {
		writeError(
			w,
			http.StatusInternalServerError,
			"TOKEN_ERROR",
			"Error generando access token",
		)
		return
	}

	refreshToken, err := auth.GenerateRefreshToken(
		user.ID,
	)

	if err != nil {
		writeError(
			w,
			http.StatusInternalServerError,
			"TOKEN_ERROR",
			"Error generando refresh token",
		)
		return
	}

	writeJSON(
		w,
		http.StatusOK,
		dto.LoginResponse{
			AccessToken:  accessToken,
			RefreshToken: refreshToken,
		},
	)
}

func (h *AuthHandler) ForgotPassword(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {
		writeError(
			w,
			http.StatusMethodNotAllowed,
			"METHOD_NOT_ALLOWED",
			"Método no permitido",
		)
		return
	}

	var req dto.ForgotPasswordRequest

	err := json.NewDecoder(
		r.Body,
	).Decode(&req)

	if err != nil {
		writeError(
			w,
			http.StatusBadRequest,
			"INVALID_BODY",
			"Body inválido",
		)
		return
	}

	err = h.usecase.ForgotPassword(
		req.Email,
	)

	if err != nil {

		code := err.Error()

		writeError(
			w,
			http.StatusBadRequest,
			code,
			getFriendlyMessage(code),
		)

		return
	}

	writeJSON(
		w,
		http.StatusOK,
		map[string]string{
			"message": "reset email sent",
		},
	)
}

func (h *AuthHandler) ResetPassword(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {
		writeError(
			w,
			http.StatusMethodNotAllowed,
			"METHOD_NOT_ALLOWED",
			"Método no permitido",
		)
		return
	}

	var req dto.ResetPasswordRequest

	err := json.NewDecoder(
		r.Body,
	).Decode(&req)

	if err != nil {
		writeError(
			w,
			http.StatusBadRequest,
			"INVALID_BODY",
			"Body inválido",
		)
		return
	}

	err = h.usecase.ResetPassword(
		req.Token,
		req.NewPassword,
	)

	if err != nil {

		code := err.Error()

		writeError(
			w,
			http.StatusBadRequest,
			code,
			getFriendlyMessage(code),
		)

		return
	}

	writeJSON(
		w,
		http.StatusOK,
		map[string]string{
			"message": "password updated",
		},
	)
}

func (h *AuthHandler) GetResetPasswordInfo(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodGet {
		writeError(
			w,
			http.StatusMethodNotAllowed,
			"METHOD_NOT_ALLOWED",
			"Método no permitido",
		)
		return
	}

	token := r.URL.Query().Get("token")

	if token == "" {
		writeError(
			w,
			http.StatusBadRequest,
			"MISSING_TOKEN",
			"Token requerido",
		)
		return
	}

	name, email, err := h.usecase.GetResetUserInfo(token)

	if err != nil {

		code := err.Error()

		writeError(
			w,
			http.StatusBadRequest,
			code,
			getFriendlyMessage(code),
		)

		return
	}

	writeJSON(
		w,
		http.StatusOK,
		map[string]string{
			"name":  name,
			"email": email,
		},
	)
}

func (h *AuthHandler) RefreshToken(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {
		writeError(
			w,
			http.StatusMethodNotAllowed,
			"METHOD_NOT_ALLOWED",
			"Método no permitido",
		)
		return
	}

	var req struct {
		RefreshToken string `json:"refresh_token"`
	}

	err := json.NewDecoder(
		r.Body,
	).Decode(&req)

	if err != nil {
		writeError(
			w,
			http.StatusBadRequest,
			"INVALID_BODY",
			"Body inválido",
		)
		return
	}

	userID, err := auth.ValidateJWT(req.RefreshToken)

	if err != nil {
		writeError(
			w,
			http.StatusUnauthorized,
			"INVALID_REFRESH_TOKEN",
			"Refresh token inválido",
		)
		return
	}

	newAccessToken, err := auth.GenerateJWT(userID)

	if err != nil {
		writeError(
			w,
			http.StatusInternalServerError,
			"TOKEN_ERROR",
			"Error generando token",
		)
		return
	}

	writeJSON(
		w,
		http.StatusOK,
		map[string]string{
			"access_token": newAccessToken,
		},
	)
}
