package usecase

import (
	"mi_app/backend/internal/repository"
)

type InventoryUsecase struct {
	repository *repository.InventoryRepository
}

func NewInventoryUsecase(
	repository *repository.InventoryRepository,
) *InventoryUsecase {

	return &InventoryUsecase{
		repository: repository,
	}
}

func (u *InventoryUsecase) AddFigurita(
	userID int,
	tenantID int,
	figuritaID int,
) error {

	return u.repository.AddFigurita(
		userID,
		tenantID,
		figuritaID,
	)
}

func (u *InventoryUsecase) GetInventory(
	userID int,
	tenantID int,
) ([]repository.InventoryItem, error) {

	return u.repository.GetInventory(
		userID,
		tenantID,
	)
}

func (u *InventoryUsecase) RemoveFigurita(
	userID int,
	tenantID int,
	figuritaID int,
) error {

	return u.repository.RemoveFigurita(
		userID,
		tenantID,
		figuritaID,
	)
}

func (u *InventoryUsecase) HasFigurita(
	userID int,
	tenantID int,
	figuritaID int,
) (bool, error) {

	return u.repository.HasFigurita(
		userID,
		tenantID,
		figuritaID,
	)
}
