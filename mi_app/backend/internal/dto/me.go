package dto

type MeUser struct {
	ID           int     `json:"id"`
	Name         string  `json:"name"`
	Email        string  `json:"email"`
	Username     *string `json:"username,omitempty"`
	PhotoURL     *string `json:"photo_url,omitempty"`
	AvatarURL    *string `json:"avatar_url,omitempty"`
	LanguageCode *string `json:"language_code,omitempty"`
	Coins        int     `json:"coins"`
}
