package domain

import "time"

type User struct {
	ID       int
	Name     string
	Email    string
	Password string

	Username     *string
	PhotoURL     *string
	AvatarURL    *string
	LanguageCode *string

	Coins int

	GoogleID *string

	IsActive bool

	ResetToken     string
	ResetExpiresAt time.Time

	CreatedAt time.Time
	UpdatedAt time.Time
}
