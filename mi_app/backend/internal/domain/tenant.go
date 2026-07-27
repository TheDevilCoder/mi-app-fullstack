package domain

import "time"

type Tenant struct {
	ID int

	Name string
	Slug string

	LogoURL string

	BackgroundURL string

	PrimaryColor   string
	SecondaryColor string

	LanguageCode string

	IsActive bool

	CreatedAt time.Time
	UpdatedAt time.Time
}
