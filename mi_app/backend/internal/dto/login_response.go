package dto

// type LoginResponse struct {
// 	Token string `json:"token"`
// }
type LoginResponse struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
}
