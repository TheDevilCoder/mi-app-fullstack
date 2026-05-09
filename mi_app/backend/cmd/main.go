package main

import (
	"fmt"
	"net/http"

	"mi_app/backend/internal/database"
	"mi_app/backend/internal/handler"
	"mi_app/backend/internal/repository"
	"mi_app/backend/internal/usecase"
)

func withCORS(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {

		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type")

		if r.Method == "OPTIONS" {
			w.WriteHeader(http.StatusOK)
			return
		}

		next(w, r)
	}
}

func main() {

	db, err := database.Connect()
	if err != nil {
		fmt.Println("Error DB:", err)
		return
	}

	repo := repository.NewUserRepository(db)
	userUsecase := usecase.NewUserUsecase(repo)
	userHandler := handler.NewUserHandler(userUsecase)

	http.HandleFunc("/users", withCORS(func(w http.ResponseWriter, r *http.Request) {

		if r.Method == http.MethodPost {
			userHandler.CreateUser(w, r)
			return
		}

		if r.Method == http.MethodGet {
			userHandler.GetUsers(w, r)
			return
		}

		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}))

	fmt.Println("Servidor corriendo en puerto 8080")

	http.ListenAndServe(":8080", nil)
}
