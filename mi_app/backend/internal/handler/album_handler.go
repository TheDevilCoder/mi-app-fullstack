package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

type AlbumHandler struct {
	repo *repository.AlbumRepository
}

func NewAlbumHandler(repo *repository.AlbumRepository) *AlbumHandler {
	return &AlbumHandler{
		repo: repo,
	}
}

func (h *AlbumHandler) GetAlbum(
	w http.ResponseWriter,
	r *http.Request,
) {

	userID := middleware.GetUserID(r.Context())
	tenantID := middleware.GetTenantID(r.Context())

	// FIX: validación más explícita (evita falsos positivos futuros)
	if userID <= 0 || tenantID <= 0 {
		http.Error(w, "unauthorized", http.StatusUnauthorized)
		return
	}

	items, err := h.repo.GetUserAlbum(
		userID,
		tenantID,
	)

	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	owned := make([]repository.AlbumItem, 0)
	duplicates := make([]repository.AlbumItem, 0)
	pasted := make([]repository.AlbumItem, 0)

	for _, item := range items {

		switch item.Status {

		case "owned":
			owned = append(owned, item)

		case "duplicate":
			duplicates = append(duplicates, item)

		case "pasted":
			pasted = append(pasted, item)
		}
	}

	// =========================
	// PROGRESO DEL ÁLBUM
	// =========================

	totalFiguritas := 100
	pastedCount := len(pasted)

	progress := 0
	if totalFiguritas > 0 {
		progress = (pastedCount * 100) / totalFiguritas
	}

	w.Header().Set("Content-Type", "application/json")

	json.NewEncoder(w).Encode(
		map[string]interface{}{
			"owned":      owned,
			"duplicates": duplicates,
			"pasted":     pasted,
			"progress":   progress,
		},
	)
}
