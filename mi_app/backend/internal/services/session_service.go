package services

import (
	"context"
	"fmt"
	"time"

	"github.com/redis/go-redis/v9"
)

type SessionService struct {
	Client *redis.Client
}

func NewSessionService(client *redis.Client) *SessionService {
	return &SessionService{
		Client: client,
	}
}

// =========================
// SET ACTIVE TENANT
// =========================

func (s *SessionService) SetActiveTenant(
	userID int,
	tenantID int,
) error {

	ctx := context.Background()

	key := fmt.Sprintf("user:%d:active_tenant", userID)

	err := s.Client.Set(
		ctx,
		key,
		tenantID,
		24*time.Hour,
	).Err()

	return err
}

// =========================
// GET ACTIVE TENANT
// =========================

func (s *SessionService) GetActiveTenant(
	userID int,
) (int, error) {

	ctx := context.Background()

	key := fmt.Sprintf("user:%d:active_tenant", userID)

	val, err := s.Client.Get(ctx, key).Result()
	if err != nil {
		return 0, err
	}

	var tenantID int
	_, err = fmt.Sscanf(val, "%d", &tenantID)
	if err != nil {
		return 0, err
	}

	return tenantID, nil
}

// =========================
// DELETE SESSION
// =========================

func (s *SessionService) ClearSession(
	userID int,
) error {

	ctx := context.Background()

	key := fmt.Sprintf("user:%d:active_tenant", userID)

	return s.Client.Del(ctx, key).Err()
}
