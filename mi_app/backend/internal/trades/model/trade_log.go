package model

import (
	"time"

	"database/sql/driver"
	"encoding/json"
)

type JSONMap map[string]any

func (m JSONMap) Value() (driver.Value, error) {
	return json.Marshal(m)
}

type TradeEvent struct {
	ID int `json:"id"`

	TradeID int `json:"trade_id"`

	PerformedByUserID int `json:"performed_by_user_id"`

	Event string `json:"event"`

	Metadata JSONMap `json:"metadata"`

	CreatedAt time.Time `json:"created_at"`
}
