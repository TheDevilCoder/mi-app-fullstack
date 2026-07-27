package dto

type SwitchTenantRequest struct {
	TenantID int `json:"tenant_id"`
}

type SwitchTenantResponse struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
}
