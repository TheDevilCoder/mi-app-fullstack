package database

import (
	"database/sql"
	"fmt"
	"time"

	"mi_app/backend/internal/config"

	_ "github.com/lib/pq"
)

func Connect() (*sql.DB, error) {

	connStr := fmt.Sprintf(
		"host=%s port=%s user=%s password=%s dbname=%s sslmode=disable",
		config.GetEnv("DB_HOST"),
		config.GetEnv("DB_PORT"),
		config.GetEnv("DB_USER"),
		config.GetEnv("DB_PASSWORD"),
		config.GetEnv("DB_NAME"),
	)

	db, err := sql.Open(
		"postgres",
		connStr,
	)

	if err != nil {
		return nil, err
	}

	// Pool conexiones
	db.SetMaxOpenConns(25)
	db.SetMaxIdleConns(25)
	db.SetConnMaxLifetime(
		5 * time.Minute,
	)

	err = db.Ping()

	if err != nil {
		return nil, err
	}

	fmt.Println(
		"Conectado a PostgreSQL 🚀",
	)

	fmt.Println(
		"Servidor corriendo en puerto 8080 🚀",
	)

	return db, nil
}
