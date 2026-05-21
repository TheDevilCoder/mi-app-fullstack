package domain

import "time"

type User struct {
	ID             int
	Name           string
	Email          string
	Password       string
	ResetToken     string
	ResetExpiresAt time.Time
}
