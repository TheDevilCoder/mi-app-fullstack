package dto

type UserDiscoveryResponse struct {
	ID              int    `json:"id"`
	Username        string `json:"username"`
	TotalFigus      int    `json:"total_figus"`
	Duplicates      int    `json:"duplicates"`
	AlbumCompletion int    `json:"album_completion"`
}
