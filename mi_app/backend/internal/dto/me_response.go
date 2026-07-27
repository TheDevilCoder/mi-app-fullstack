package dto

type TenantThemeResponse struct {
	ID             int    `json:"id"`
	Name           string `json:"name"`
	Slug           string `json:"slug"`
	LogoURL        string `json:"logo_url"`
	BackgroundURL  string `json:"background_url"`
	PrimaryColor   string `json:"primary_color"`
	SecondaryColor string `json:"secondary_color"`
	LanguageCode   string `json:"language_code"`
}

type MeResponse struct {
	UserID int    `json:"user_id"`
	Role   string `json:"role"`

	Tenant TenantThemeResponse `json:"tenant"`
}
