package middleware

import "context"

// Backward compatibility helpers (TEMPORAL)

func GetUserIDLegacy(ctx context.Context) any {
	return ctx.Value("userID")
}

func GetTenantIDLegacy(ctx context.Context) any {
	return ctx.Value("tenantID")
}

func GetRoleLegacy(ctx context.Context) any {
	return ctx.Value("role")
}
