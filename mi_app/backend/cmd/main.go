package main

import (
	"fmt"
	"net/http"

	"mi_app/backend/internal/config"
	"mi_app/backend/internal/database"

	appHandler "mi_app/backend/internal/handler"

	"mi_app/backend/internal/middleware"

	appRepository "mi_app/backend/internal/repository"

	"mi_app/backend/internal/services"

	tradeHandler "mi_app/backend/internal/trades/handler"
	tradeRepository "mi_app/backend/internal/trades/repository"
	tradeUsecase "mi_app/backend/internal/trades/usecase"

	"mi_app/backend/internal/usecase"
)

func withCORS(next http.HandlerFunc) http.HandlerFunc {

	return func(w http.ResponseWriter, r *http.Request) {

		w.Header().Set(
			"Access-Control-Allow-Origin",
			"*",
		)

		w.Header().Set(
			"Access-Control-Allow-Methods",
			"GET, POST, OPTIONS",
		)

		w.Header().Set(
			"Access-Control-Allow-Headers",
			"Content-Type, Authorization",
		)

		if r.Method == "OPTIONS" {

			w.WriteHeader(http.StatusOK)

			return
		}

		next(w, r)
	}
}

func main() {

	config.LoadEnv()

	database.InitRedis()

	db, err := database.Connect()

	if err != nil {

		fmt.Println("Error DB:", err)

		return
	}

	// =========================
	// REPOSITORIES
	// =========================

	userRepo := appRepository.NewUserRepository(db)

	inventoryRepo := appRepository.NewInventoryRepository(
		db,
		userRepo,
	)

	userTenantRepo := appRepository.NewUserTenantRepository(db)

	loginHistoryRepo := appRepository.NewLoginHistoryRepository(db)

	albumRepo := appRepository.NewAlbumRepository(db)

	storeRepo := appRepository.NewStoreRepository(db)

	userPackRepo := appRepository.NewUserPackRepository(db)

	tenantRepo := appRepository.NewTenantRepository(db)

	userDiscoveryRepo := appRepository.NewUserDiscoveryRepository(
		db,
	)

	// =========================
	// TRADES
	// =========================

	tradeRepo := tradeRepository.NewTradeRepository(
		db,
	)

	// =========================
	// SERVICES
	// =========================

	sessionService := services.NewSessionService(
		database.RedisClient,
	)

	// =========================
	// USECASES
	// =========================

	userUsecase := usecase.NewUserUsecase(
		userRepo,
		userTenantRepo,
		loginHistoryRepo,
		tenantRepo,
		sessionService,
	)

	userDiscoveryUsecase := usecase.NewUserDiscoveryUsecase(
		userDiscoveryRepo,
	)

	inventoryUsecase := usecase.NewInventoryUsecase(
		inventoryRepo,
	)

	tradeUC := tradeUsecase.NewTradeUsecase(
		tradeRepo,
		inventoryUsecase,
	)

	// =========================
	// HANDLERS
	// =========================

	albumHandler := appHandler.NewAlbumHandler(
		albumRepo,
	)

	storeHandler := appHandler.NewStoreHandler(
		storeRepo,
	)

	userHandler := appHandler.NewUserHandler(
		userUsecase,
	)

	authHandler := appHandler.NewAuthHandler(
		userUsecase,
	)

	userDiscoveryHandler := appHandler.NewUserDiscoveryHandler(
		userDiscoveryUsecase,
	)

	tradeHandlerInstance := tradeHandler.NewTradeHandler(
		tradeUC,
	)

	appHandler.SetUserPackRepository(
		userPackRepo,
	)

	appHandler.SetOpenPackRepository(
		userPackRepo,
	)

	appHandler.SetMyPacksRepository(
		userPackRepo,
	)

	appHandler.SetInventoryRepository(
		inventoryRepo,
	)

	appHandler.SetMyFiguritasRepository(
		inventoryRepo,
	)

	profileHandler := appHandler.NewProfileHandler(
		userUsecase,
	)

	bootstrapHandler := appHandler.NewBootstrapHandler(
		userUsecase,
	)

	tenantHandler := appHandler.NewTenantHandler(
		userUsecase,
	)

	meHandler := appHandler.NewMeHandler(
		userUsecase,
	)

	homeDashboardUsecase := usecase.NewHomeDashboardUsecase(
		userRepo,
		userPackRepo,
		albumRepo,
		inventoryRepo,
		tradeRepo,
	)
	homeDashboardHandler := appHandler.NewHomeDashboardHandler(
		homeDashboardUsecase,
	)

	// =========================
	// ROUTES
	// =========================

	http.HandleFunc(
		"/store",
		withCORS(
			middleware.AuthMiddleware(
				storeHandler.GetStore,
			),
		),
	)

	http.HandleFunc(
		"/store/buy",
		withCORS(
			middleware.AuthMiddleware(
				appHandler.StoreBuyHandler,
			),
		),
	)

	http.HandleFunc(
		"/open-pack",
		withCORS(
			middleware.AuthMiddleware(
				appHandler.OpenPackHandler,
			),
		),
	)

	http.HandleFunc(
		"/my-packs",
		withCORS(
			middleware.AuthMiddleware(
				appHandler.MyPacksHandler,
			),
		),
	)

	http.HandleFunc(
		"/my-figuritas",
		withCORS(
			middleware.AuthMiddleware(
				appHandler.MyFiguritasHandler,
			),
		),
	)

	http.HandleFunc(
		"/user-figuritas",
		withCORS(
			middleware.AuthMiddleware(
				appHandler.UserFiguritasHandler,
			),
		),
	)

	http.HandleFunc(
		"/users",
		withCORS(
			func(w http.ResponseWriter, r *http.Request) {

				if r.Method == http.MethodPost {

					userHandler.CreateUser(w, r)

					return
				}

				if r.Method == http.MethodGet {

					middleware.AuthMiddleware(
						userHandler.GetUsers,
					)(w, r)

					return
				}

				http.Error(
					w,
					"Method not allowed",
					http.StatusMethodNotAllowed,
				)

			},
		),
	)

	http.HandleFunc(
		"/users/discover",
		withCORS(
			middleware.AuthMiddleware(
				userDiscoveryHandler.GetDiscoverUsers,
			),
		),
	)

	http.HandleFunc(
		"/login",
		withCORS(
			authHandler.Login,
		),
	)

	http.HandleFunc(
		"/refresh",
		withCORS(
			authHandler.Refresh,
		),
	)

	http.HandleFunc(
		"/me",
		withCORS(
			middleware.AuthMiddleware(
				meHandler.Me,
			),
		),
	)

	http.HandleFunc(
		"/home/dashboard",
		withCORS(
			middleware.AuthMiddleware(
				homeDashboardHandler.Dashboard,
			),
		),
	)

	http.HandleFunc(
		"/album",
		withCORS(
			middleware.AuthMiddleware(
				albumHandler.GetAlbum,
			),
		),
	)

	http.HandleFunc(
		"/profile",
		withCORS(
			middleware.AuthMiddleware(
				func(w http.ResponseWriter, r *http.Request) {

					switch r.Method {

					case http.MethodGet:

						profileHandler.GetProfile(
							w,
							r,
						)

					case http.MethodPut:

						profileHandler.UpdateProfile(
							w,
							r,
						)

					default:

						http.Error(
							w,
							"Method not allowed",
							405,
						)

					}

				},
			),
		),
	)

	http.HandleFunc(
		"/bootstrap",
		withCORS(
			middleware.AuthMiddleware(
				bootstrapHandler.Bootstrap,
			),
		),
	)

	http.HandleFunc(
		"/switch-tenant",
		withCORS(
			middleware.AuthMiddleware(
				tenantHandler.SwitchTenant,
			),
		),
	)

	http.HandleFunc(
		"/my-tenants",
		withCORS(
			middleware.AuthMiddleware(
				appHandler.MyTenants(userTenantRepo),
			),
		),
	)

	// =========================
	// TRADES ROUTES
	// =========================

	http.HandleFunc(
		"/trades/create",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.CreateTrade,
			),
		),
	)

	http.HandleFunc(
		"/trades/sent",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.GetSentTrades,
			),
		),
	)

	http.HandleFunc(
		"/trades/received",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.GetReceivedTrades,
			),
		),
	)

	http.HandleFunc(
		"/trades/accept",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.AcceptTrade,
			),
		),
	)

	http.HandleFunc(
		"/trades/read-events",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.MarkEventsAsRead,
			),
		),
	)

	http.HandleFunc(
		"/trades/counter-offer",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.CounterOffer,
			),
		),
	)

	http.HandleFunc(
		"/trades/confirm",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.ConfirmTrade,
			),
		),
	)

	http.HandleFunc(
		"/trades/complete",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.CompleteTrade,
			),
		),
	)

	http.HandleFunc(
		"/trades/reject",
		withCORS(
			middleware.AuthMiddleware(
				tradeHandlerInstance.RejectTrade,
			),
		),
	)

	fmt.Println(
		"Servidor corriendo en http://localhost:8080",
	)

	err = http.ListenAndServe(
		":8080",
		nil,
	)

	fmt.Println(
		"ERROR LISTEN:",
		err,
	)

}
