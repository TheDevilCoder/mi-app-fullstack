package game

import (
	"math/rand"
	"time"
)

// 🔥 IMPORTANTE: inicializar random UNA vez
func init() {
	rand.Seed(time.Now().UnixNano())
}

type FiguritaDrop struct {
	ID           int
	Nombre       string
	Rareza       string
	Probabilidad float64
}

// PACK BÁSICO (hardcode MVP)
func GetBasicPackDrops() []FiguritaDrop {
	return []FiguritaDrop{
		{ID: 1, Nombre: "Figurita Común 1", Rareza: "common", Probabilidad: 0.70},
		{ID: 2, Nombre: "Figurita Común 2", Rareza: "common", Probabilidad: 0.20},
		{ID: 3, Nombre: "Figurita Rara 1", Rareza: "rare", Probabilidad: 0.08},
		{ID: 4, Nombre: "Figurita Épica 1", Rareza: "epic", Probabilidad: 0.02},
	}
}

// función que elige 1 figurita según probabilidad
func RollDrop(drops []FiguritaDrop) FiguritaDrop {

	r := rand.Float64()
	acumulado := 0.0

	for _, d := range drops {
		acumulado += d.Probabilidad
		if r <= acumulado {
			return d
		}
	}

	// fallback seguro
	return drops[0]
}
