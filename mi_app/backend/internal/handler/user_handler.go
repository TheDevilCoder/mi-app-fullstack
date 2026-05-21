package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/dto"
	"mi_app/backend/internal/usecase"
)

type UserHandler struct {
	usecase *usecase.UserUsecase
}

func NewUserHandler(u *usecase.UserUsecase) *UserHandler {
	return &UserHandler{usecase: u}
}

func (h *UserHandler) CreateUser(w http.ResponseWriter, r *http.Request) {

	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	var request dto.RegisterRequest

	// var request struct {
	// 	Name     string `json:"name"`
	// 	Email    string `json:"email"`
	// 	Password string `json:"password"`
	// }

	err := json.NewDecoder(r.Body).Decode(&request)
	if err != nil {
		http.Error(w, "Invalid JSON", http.StatusBadRequest)
		return
	}

	user, err := h.usecase.CreateUser(
		request.Name,
		request.Email,
		request.Password,
	)

	// // if err != nil {
	// // 	http.Error(w, err.Error(), http.StatusInternalServerError)
	// // 	return
	// // }
	// if err != nil {

	// 	if err.Error() == "email ya registrado" {
	// 		http.Error(w, err.Error(), http.StatusBadRequest)
	// 		return
	// 	}

	// 	http.Error(w, err.Error(), http.StatusInternalServerError)
	// 	return
	// }

	// Nuevo mensaje de error con funcionalidad de manejo de errores
	if err != nil {

		w.Header().Set("Content-Type", "application/json")

		if err.Error() == "email ya registrado" {

			w.WriteHeader(http.StatusBadRequest)

			json.NewEncoder(w).Encode(
				dto.ErrorResponse{
					Code:    "USER_ALREADY_EXISTS",
					Message: "email ya registrado",
				},
			)

			return
		}

		w.WriteHeader(http.StatusInternalServerError)

		json.NewEncoder(w).Encode(
			dto.ErrorResponse{
				Code:    "INTERNAL_ERROR",
				Message: "error interno",
			},
		)

		return
	}

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)
	json.NewEncoder(w).Encode(user)
}

func (h *UserHandler) GetUsers(w http.ResponseWriter, r *http.Request) {

	if r.Method != http.MethodGet {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	users, err := h.usecase.GetUsers()
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(users)
}
