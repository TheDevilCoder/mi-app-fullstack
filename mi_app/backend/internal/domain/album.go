package domain

import "time"

type Album struct {
	ID int

	TenantID int

	Name string

	Description string

	CoverImage string

	BackCoverImage string

	BackgroundImage string

	TotalPages int

	TotalStickers int

	IsActive bool

	CreatedAt time.Time

	UpdatedAt time.Time
}
