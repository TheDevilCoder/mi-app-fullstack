package usecase

import (
	"mi_app/backend/internal/domain"
	"mi_app/backend/internal/repository"
)

type UserUsecase struct {
	repo *repository.UserRepository
}

func NewUserUsecase(repo *repository.UserRepository) *UserUsecase {
	return &UserUsecase{repo: repo}
}

func (u *UserUsecase) CreateUser(name string, email string) (domain.User, error) {

	user := domain.User{
		Name:  name,
		Email: email,
	}

	return u.repo.Create(user)
}

func (u *UserUsecase) GetUsers() ([]domain.User, error) {
	return u.repo.GetAll()
}
