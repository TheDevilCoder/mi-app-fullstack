package main

import (
	"fmt"
	"net/http"

	"mi_app/backend/internal/config"
	"mi_app/backend/internal/database"
	"mi_app/backend/internal/handler"
	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
	"mi_app/backend/internal/services"
	"mi_app/backend/internal/usecase"
)

func withCORS(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {

		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")

		if r.Method == "OPTIONS" {
			w.WriteHeader(http.StatusOK)
			return
		}

		next(w, r)
	}
}

func main() {

	config.LoadEnv()

	db, err := database.Connect()
	if err != nil {
		fmt.Println("Error DB:", err)
		return
	}

	repo := repository.NewUserRepository(db)
	userUsecase := usecase.NewUserUsecase(repo)

	userHandler := handler.NewUserHandler(userUsecase)
	authHandler := handler.NewAuthHandler(userUsecase)

	// 🔐 USERS (CREATE + GET)
	http.HandleFunc("/users", withCORS(func(w http.ResponseWriter, r *http.Request) {

		if r.Method == http.MethodPost {
			userHandler.CreateUser(w, r)
			return
		}

		if r.Method == http.MethodGet {
			middleware.AuthMiddleware(userHandler.GetUsers)(w, r)
			return
		}

		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}))

	// 🔐 LOGIN
	http.HandleFunc("/login", withCORS(authHandler.Login))

	// 🔥 FORGOT PASSWORD
	http.HandleFunc("/forgot-password", withCORS(authHandler.ForgotPassword))

	// 🔥 RESET PASSWORD (NUEVO)
	http.HandleFunc("/reset-password", withCORS(authHandler.ResetPassword))

	http.HandleFunc(
		"/reset-password-info",
		withCORS(authHandler.GetResetPasswordInfo),
	)

	// endpoint temporal para testeo de envío de mail
	http.HandleFunc("/test-email", withCORS(func(w http.ResponseWriter, r *http.Request) {

		err := services.SendResetEmail("anseloni@gmail.com", "TOKEN_DE_PRUEBA")
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}

		w.Write([]byte("email enviado"))
	}))
	// fin de endpoint temporal para testeo de envío de mail

	// Test RESET EMAIL
	http.HandleFunc("/test-reset", withCORS(func(w http.ResponseWriter, r *http.Request) {

		token := r.URL.Query().Get("token")

		w.Write([]byte("TOKEN RECIBIDO: " + token))
	}))
	//FIN Test RESET EMAIL

	http.HandleFunc("/refresh", withCORS(authHandler.RefreshToken))

	fmt.Println("Servidor corriendo en http://localhost:8080")

	err = http.ListenAndServe(":8080", nil)
	if err != nil {
		fmt.Println("Error servidor:", err)
	}
}
