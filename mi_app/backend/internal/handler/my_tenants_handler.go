package handler

import (
	"encoding/json"
	"net/http"

	"mi_app/backend/internal/middleware"
	"mi_app/backend/internal/repository"
)

type MyTenantsResponse struct {
	TenantID  int    `json:"tenant_id"`
	Name      string `json:"name"`
	Role      string `json:"role"`
	IsDefault bool   `json:"is_default"`
}

func MyTenants(
	repo *repository.UserTenantRepository,
) http.HandlerFunc {

	return func(
		w http.ResponseWriter,
		r *http.Request,
	) {

		// FIX: usar getters seguros del middleware
		userID := middleware.GetUserID(r.Context())
		if userID == 0 {
			http.Error(w, "unauthorized", http.StatusUnauthorized)
			return
		}

		tenants, err := repo.FindByUserID(userID)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}

		response := make([]MyTenantsResponse, 0, len(tenants))

		for _, t := range tenants {
			response = append(response, MyTenantsResponse{
				TenantID:  t.TenantID,
				Name:      t.TenantName,
				Role:      t.Role,
				IsDefault: t.IsDefault,
			})
		}

		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(response)
	}
}
