package dto

type HomeDashboardResponse struct {
	User          HomeUserInfo          `json:"user"`
	Album         HomeAlbumInfo         `json:"album"`
	Packs         HomePacksInfo         `json:"packs"`
	Inventory     HomeInventoryInfo     `json:"inventory"`
	Trades        HomeTradesInfo        `json:"trades"`
	Notifications HomeNotificationsInfo `json:"notifications"`
}

type HomeUserInfo struct {
	Username    string `json:"username"`
	DisplayName string `json:"display_name"`
	Avatar      string `json:"avatar"`
	Level       int    `json:"level"`
}

type HomeAlbumInfo struct {
	Pasted   int `json:"pasted"`
	Total    int `json:"total"`
	Progress int `json:"progress"`
}

type HomePacksInfo struct {
	Unopened int `json:"unopened"`
}

type HomeInventoryInfo struct {
	Duplicates int `json:"duplicates"`
}

type HomeTradesInfo struct {
	ReceivedPending int `json:"received_pending"`
	SentPending     int `json:"sent_pending"`
	Completed       int `json:"completed"`
}

type HomeNotificationsInfo struct {
	Album        bool `json:"album"`
	Packs        bool `json:"packs"`
	Trades       bool `json:"trades"`
	Store        bool `json:"store"`
	UnreadTrades int  `json:"unread_trades"`
}
