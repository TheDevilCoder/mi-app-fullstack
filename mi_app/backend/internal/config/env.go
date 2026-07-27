package config

import (
	"log"
	"os"
	"path/filepath"

	"github.com/joho/godotenv"
)

func LoadEnv() {

	// 🔥 detecta ruta real del ejecutable y sube al root del backend
	wd, err := os.Getwd()
	if err != nil {
		log.Println("⚠️ no se pudo obtener working directory")
	}

	// intentos de carga en orden seguro
	paths := []string{
		filepath.Join(wd, ".env"),
		filepath.Join(wd, "backend/.env"),
		".env",
		"backend/.env",
	}

	loaded := false

	for _, p := range paths {
		err := godotenv.Load(p)
		if err == nil {
			log.Println("✅ .env cargado desde:", p)
			loaded = true
			break
		}
	}

	if !loaded {
		log.Println("⚠️ .env no encontrado - usando variables del sistema")
	}
}

func GetEnv(key string) string {

	value := os.Getenv(key)

	if value == "" {
		log.Printf("⚠️ variable de entorno vacía: %s\n", key)
	}

	return value
}
