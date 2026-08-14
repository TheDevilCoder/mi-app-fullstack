package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/usecase"
)

type HomeDashboardHandler struct {
	usecase *usecase.HomeDashboardUsecase
}

func NewHomeDashboardHandler(
	u *usecase.HomeDashboardUsecase,
) *HomeDashboardHandler {

	return &HomeDashboardHandler{
		usecase: u,
	}
}

func (h *HomeDashboardHandler) Dashboard(
	w http.ResponseWriter,
	r *http.Request,
) {

	userID := middleware.GetUserID(r.Context())
	tenantID := middleware.GetTenantID(r.Context())
	role := middleware.GetRole(r.Context())

	if userID == 0 || tenantID == 0 || role == "" {
		http.Error(w, "unauthorized", http.StatusUnauthorized)
		return
	}

	response, err := h.usecase.GetDashboard(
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

	w.Header().Set(
		"Content-Type",
		"application/json",
	)

	json.NewEncoder(w).Encode(
		response,
	)
}
