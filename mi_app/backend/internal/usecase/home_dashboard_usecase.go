package usecase

import (
	"mi_app/backend/internal/domain"
	"mi_app/backend/internal/dto"
)

type HomeDashboardUserRepository interface {
	GetProfile(userID int) (*domain.User, error)
}

type HomeDashboardPackRepository interface {
	GetClosedPackCount(userID int, tenantID int) (int, error)
}

type HomeDashboardAlbumRepository interface {
	GetAlbumStats(userID int, tenantID int) (int, int, error)
}

type HomeDashboardInventoryRepository interface {
	GetDuplicateCount(userID int, tenantID int) (int, error)
}

type HomeDashboardTradeRepository interface {
	GetPendingReceivedCount(userID int) (int, error)
	GetPendingSentCount(userID int) (int, error)
	GetCompletedCount(userID int) (int, error)
	GetUnreadEventsCount(userID int) (int, error)
}

type HomeDashboardUsecase struct {
	userRepo      HomeDashboardUserRepository
	packRepo      HomeDashboardPackRepository
	albumRepo     HomeDashboardAlbumRepository
	inventoryRepo HomeDashboardInventoryRepository
	tradeRepo     HomeDashboardTradeRepository
}

func NewHomeDashboardUsecase(
	userRepo HomeDashboardUserRepository,
	packRepo HomeDashboardPackRepository,
	albumRepo HomeDashboardAlbumRepository,
	inventoryRepo HomeDashboardInventoryRepository,
	tradeRepo HomeDashboardTradeRepository,
) *HomeDashboardUsecase {

	return &HomeDashboardUsecase{
		userRepo:      userRepo,
		packRepo:      packRepo,
		albumRepo:     albumRepo,
		inventoryRepo: inventoryRepo,
		tradeRepo:     tradeRepo,
	}
}

func (u *HomeDashboardUsecase) GetDashboard(
	userID int,
	tenantID int,
) (*dto.HomeDashboardResponse, error) {

	user, err := u.userRepo.GetProfile(userID)
	if err != nil {
		return nil, err
	}

	packCount, err := u.packRepo.GetClosedPackCount(userID, tenantID)
	if err != nil {
		return nil, err
	}

	pasted, total, err := u.albumRepo.GetAlbumStats(userID, tenantID)
	if err != nil {
		return nil, err
	}

	duplicates, err := u.inventoryRepo.GetDuplicateCount(userID, tenantID)
	if err != nil {
		return nil, err
	}

	receivedPending, err := u.tradeRepo.GetPendingReceivedCount(userID)
	if err != nil {
		return nil, err
	}

	sentPending, err := u.tradeRepo.GetPendingSentCount(userID)
	if err != nil {
		return nil, err
	}

	completedTrades, err := u.tradeRepo.GetCompletedCount(userID)
	if err != nil {
		return nil, err
	}

	unreadEvents, err := u.tradeRepo.GetUnreadEventsCount(userID)
	if err != nil {
		return nil, err
	}

	progress := 0
	if total > 0 {
		progress = pasted * 100 / total
	}

	username := ""
	if user.Username != nil {
		username = *user.Username
	}

	avatar := ""
	if user.AvatarURL != nil {
		avatar = *user.AvatarURL
	}

	response := &dto.HomeDashboardResponse{
		User: dto.HomeUserInfo{
			Username:    username,
			DisplayName: user.Name,
			Avatar:      avatar,
			Level:       0,
		},
		Album: dto.HomeAlbumInfo{
			Pasted:   pasted,
			Total:    total,
			Progress: progress,
		},
		Packs: dto.HomePacksInfo{
			Unopened: packCount,
		},
		Inventory: dto.HomeInventoryInfo{
			Duplicates: duplicates,
		},
		Trades: dto.HomeTradesInfo{
			ReceivedPending: receivedPending,
			SentPending:     sentPending,
			Completed:       completedTrades,
		},
		Notifications: dto.HomeNotificationsInfo{
			Album:        false,
			Packs:        packCount > 0,
			Trades:       unreadEvents > 0,
			Store:        false,
			UnreadTrades: unreadEvents,
		},
	}

	return response, nil
}
