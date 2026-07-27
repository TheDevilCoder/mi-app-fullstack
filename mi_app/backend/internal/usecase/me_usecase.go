package usecase

import (
	"mi_app/backend/internal/domain"
)

type MeUsecase struct {
	tenantRepo TenantRepository
}

func NewMeUsecase(
	tenantRepo TenantRepository,
) *MeUsecase {

	return &MeUsecase{
		tenantRepo: tenantRepo,
	}
}

func (u *MeUsecase) GetTenant(
	tenantID int,
) (*domain.Tenant, error) {

	return u.tenantRepo.FindByID(
		tenantID,
	)
}
