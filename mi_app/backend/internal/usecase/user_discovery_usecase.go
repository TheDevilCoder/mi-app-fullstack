package usecase

import (
	"mi_app/backend/internal/dto"
)

type UserDiscoveryRepository interface {
	GetDiscoverUsers(
		tenantID int,
	) (
		[]dto.UserDiscoveryResponse,
		error,
	)
}

type UserDiscoveryUsecase struct {
	repo UserDiscoveryRepository
}

func NewUserDiscoveryUsecase(
	repo UserDiscoveryRepository,
) *UserDiscoveryUsecase {

	return &UserDiscoveryUsecase{
		repo: repo,
	}
}

func (u *UserDiscoveryUsecase) GetDiscoverUsers(
	tenantID int,
) (
	[]dto.UserDiscoveryResponse,
	error,
) {

	return u.repo.GetDiscoverUsers(
		tenantID,
	)
}
