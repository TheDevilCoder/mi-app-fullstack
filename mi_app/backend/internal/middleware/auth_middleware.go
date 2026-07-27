package middleware

import (
	"context"
	"net/http"
	"strings"

	"mi_app/backend/internal/auth"
)

type ContextKey string

const (
	UserIDKey   ContextKey = "user_id"
	TenantIDKey ContextKey = "tenant_id"
	RoleKey     ContextKey = "role"
)

// =========================
// GETTERS SEGUROS
// =========================

func GetUserID(ctx context.Context) int {
	v := ctx.Value(UserIDKey)
	if v == nil {
		return 0
	}
	id, ok := v.(int)
	if !ok {
		return 0
	}
	return id
}

func GetTenantID(ctx context.Context) int {
	v := ctx.Value(TenantIDKey)
	if v == nil {
		return 0
	}
	id, ok := v.(int)
	if !ok {
		return 0
	}
	return id
}

func GetRole(ctx context.Context) string {
	v := ctx.Value(RoleKey)
	if v == nil {
		return ""
	}
	role, ok := v.(string)
	if !ok {
		return ""
	}
	return role
}

// =========================
// AUTH MIDDLEWARE (FIXED)
// =========================

func AuthMiddleware(next http.HandlerFunc) http.HandlerFunc {

	return func(w http.ResponseWriter, r *http.Request) {

		authHeader := r.Header.Get("Authorization")
		if authHeader == "" {
			http.Error(w, "missing token", http.StatusUnauthorized)
			return
		}

		tokenString := strings.TrimPrefix(authHeader, "Bearer ")

		claims, err := auth.ValidateJWT(tokenString)
		if err != nil {
			http.Error(w, "invalid token", http.StatusUnauthorized)
			return
		}

		ctx := context.WithValue(r.Context(), UserIDKey, claims.UserID)
		ctx = context.WithValue(ctx, TenantIDKey, claims.TenantID)
		ctx = context.WithValue(ctx, RoleKey, claims.Role)

		next(w, r.WithContext(ctx))
	}
}
