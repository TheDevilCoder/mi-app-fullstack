package dto

type BootstrapResponse struct {
	User          MeUser          `json:"user"`
	CurrentTenant BootstrapTenant `json:"current_tenant"`
	ServerTime    string          `json:"server_time"`
}

type BootstrapTenant struct {
	ID           int    `json:"id"`
	Name         string `json:"name"`
	LanguageCode string `json:"language_code"`
}
