package repository

import (
	"database/sql"

	"mi_app/backend/internal/domain"
)

type TenantRepository struct {
	db *sql.DB
}

func NewTenantRepository(
	db *sql.DB,
) *TenantRepository {

	return &TenantRepository{
		db: db,
	}
}

func (r *TenantRepository) FindBySlug(
	slug string,
) (*domain.Tenant, error) {

	query := `
	SELECT
		id,
		name,
		slug,
		logo_url,
		background_url,
		primary_color,
		secondary_color,
		language_code,
		is_active
	FROM tenants
	WHERE slug = $1
	`

	var tenant domain.Tenant

	err := r.db.QueryRow(
		query,
		slug,
	).Scan(
		&tenant.ID,
		&tenant.Name,
		&tenant.Slug,
		&tenant.LogoURL,
		&tenant.BackgroundURL,
		&tenant.PrimaryColor,
		&tenant.SecondaryColor,
		&tenant.LanguageCode,
		&tenant.IsActive,
	)

	if err != nil {
		return nil, err
	}

	return &tenant, nil
}

func (r *TenantRepository) FindByID(
	id int,
) (*domain.Tenant, error) {

	query := `
	SELECT
		id,
		name,
		slug,
		logo_url,
		background_url,
		primary_color,
		secondary_color,
		language_code,
		is_active
	FROM tenants
	WHERE id = $1
	`

	var tenant domain.Tenant

	err := r.db.QueryRow(
		query,
		id,
	).Scan(
		&tenant.ID,
		&tenant.Name,
		&tenant.Slug,
		&tenant.LogoURL,
		&tenant.BackgroundURL,
		&tenant.PrimaryColor,
		&tenant.SecondaryColor,
		&tenant.LanguageCode,
		&tenant.IsActive,
	)

	if err != nil {
		return nil, err
	}

	return &tenant, nil
}
