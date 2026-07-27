package domain

import "time"

type UserTenant struct {
	ID int

	UserID   int
	TenantID int

	Role string

	IsDefault bool

	TenantName string

	CreatedAt time.Time
}
