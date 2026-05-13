package usecase

import (
	"errors"

	"golang.org/x/crypto/bcrypt"

	"mi_app/backend/internal/domain"
)

type UserRepository interface {
	Create(user *domain.User) (*domain.User, error)
	GetAll() ([]domain.User, error)
	GetByEmail(email string) (*domain.User, error)
}

type UserUsecase struct {
	repo UserRepository
}

func NewUserUsecase(repo UserRepository) *UserUsecase {
	return &UserUsecase{repo: repo}
}

func (u *UserUsecase) CreateUser(name, email, password string) (*domain.User, error) {

	user := &domain.User{
		Name:     name,
		Email:    email,
		Password: password,
	}

	return u.repo.Create(user)
}

func (u *UserUsecase) GetUsers() ([]domain.User, error) {
	return u.repo.GetAll()
}

func (u *UserUsecase) Login(email, password string) (*domain.User, error) {

	user, err := u.repo.GetByEmail(email)
	if err != nil {
		return nil, errors.New("invalid credentials")
	}

	err = bcrypt.CompareHashAndPassword(
		[]byte(user.Password),
		[]byte(password),
	)

	if err != nil {
		return nil, errors.New("invalid credentials")
	}

	user.Password = ""
	return user, nil
}
