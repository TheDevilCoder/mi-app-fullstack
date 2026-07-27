package domain

import "time"

type AlbumPage struct {
	ID int

	AlbumID int

	PageNumber int

	Name string

	BackgroundImage string

	LayoutType string

	IsCover bool

	IsBackCover bool

	IsSummary bool

	CreatedAt time.Time
}
