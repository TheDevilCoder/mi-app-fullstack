package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

type OpenPackRequest struct {
	UserPackID int `json:"user_pack_id"`
}

var openPackRepo *repository.UserPackRepository

func SetOpenPackRepository(
	repo *repository.UserPackRepository,
) {
	openPackRepo = repo
}

var inventoryRepo *repository.InventoryRepository

func SetInventoryRepository(
	repo *repository.InventoryRepository,
) {
	inventoryRepo = repo
}

func OpenPackHandler(
	w http.ResponseWriter,
	r *http.Request,
) {

	if r.Method != http.MethodPost {

		http.Error(
			w,
			"method not allowed",
			http.StatusMethodNotAllowed,
		)

		return
	}

	var req OpenPackRequest

	err := json.NewDecoder(
		r.Body,
	).Decode(&req)

	if err != nil {

		http.Error(
			w,
			"body invalido",
			http.StatusBadRequest,
		)

		return
	}

	if req.UserPackID <= 0 {

		http.Error(
			w,
			"user_pack_id invalido",
			http.StatusBadRequest,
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

	pack, err := openPackRepo.GetUserPack(
		req.UserPackID,
	)

	if err != nil {

		http.Error(
			w,
			"pack no encontrado",
			http.StatusNotFound,
		)

		return
	}

	if pack.UserID != userID {

		http.Error(
			w,
			"pack no pertenece al usuario",
			http.StatusForbidden,
		)

		return
	}

	if pack.TenantID != tenantID {

		http.Error(
			w,
			"tenant invalido",
			http.StatusForbidden,
		)

		return
	}

	if pack.OpenedAt.Valid {

		http.Error(
			w,
			"pack ya abierto",
			http.StatusBadRequest,
		)

		return
	}

	figuritas, err := openPackRepo.GetPackFiguritas(
		pack.PackID,
	)

	if err != nil {

		http.Error(
			w,
			err.Error(),
			http.StatusInternalServerError,
		)

		return
	}

	for _, f := range figuritas {

		err = inventoryRepo.AddFigurita(
			userID,
			tenantID,
			f.FiguritaID,
		)

		if err != nil {

			http.Error(
				w,
				err.Error(),
				http.StatusInternalServerError,
			)

			return
		}
	}

	err = openPackRepo.MarkPackOpened(
		req.UserPackID,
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

	json.NewEncoder(
		w,
	).Encode(
		map[string]any{
			"success":      true,
			"user_pack_id": req.UserPackID,
			"cards_added":  len(figuritas),
			"message":      "pack abierto correctamente",
		},
	)

}
