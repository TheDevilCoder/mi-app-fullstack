package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/dto"
	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

var myPacksRepo *repository.UserPackRepository

func SetMyPacksRepository(
	repo *repository.UserPackRepository,
) {
	myPacksRepo = repo
}

func MyPacksHandler(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodGet {

		http.Error(
			w,
			"method not allowed",
			http.StatusMethodNotAllowed,
		)

		return
	}

	userID := middleware.GetUserID(
		r.Context(),
	)

	tenantID := middleware.GetTenantID(
		r.Context(),
	)

	if userID <= 0 || tenantID <= 0 {

		http.Error(
			w,
			"unauthorized",
			http.StatusUnauthorized,
		)

		return
	}

	packs, err := myPacksRepo.GetClosedPacks(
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

	response := make(
		[]dto.MyPackResponse,
		0,
		len(packs),
	)

	for _, pack := range packs {

		response = append(
			response,
			dto.MyPackResponse{
				ID:     pack.ID,
				PackID: pack.PackID,
			},
		)
	}

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(w).Encode(
		response,
	)
}
