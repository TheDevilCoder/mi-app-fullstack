package domain

import "time"

type Figurita struct {
	ID int

	AlbumID int

	AlbumPageID int

	Number int

	Name string

	ImageURL string

	BackImageURL string

	Description string

	Rarity string

	Type string

	IsTradeable bool

	IsBuyable bool

	IsLocked bool

	CreatedAt time.Time

	UpdatedAt time.Time
}
