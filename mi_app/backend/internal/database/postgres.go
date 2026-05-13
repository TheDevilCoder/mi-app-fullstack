package database

import (
	"database/sql"
	"fmt"

	_ "github.com/lib/pq"
)

func Connect() (*sql.DB, error) {

	connStr := "host=localhost port=5432 user=admin password=admin123 dbname=mi_app_db sslmode=disable"

	db, err := sql.Open("postgres", connStr)

	if err != nil {
		return nil, err
	}

	err = db.Ping()

	if err != nil {
		return nil, err
	}

	fmt.Println("Conectado a PostgreSQL 🚀")

	return db, nil
}
