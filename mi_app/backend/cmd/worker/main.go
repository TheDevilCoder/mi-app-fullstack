package main

import (
	"context"
	"encoding/json"
	"fmt"
	"strconv"
	"time"

	"mi_app/backend/internal/config"
	"mi_app/backend/internal/database"
	"mi_app/backend/internal/game"
	"mi_app/backend/internal/job"
	"mi_app/backend/internal/repository"
)

func main() {

	fmt.Println("🟡 Worker arrancando...")

	config.LoadEnv()

	database.InitRedis()

	db, err := database.Connect()
	if err != nil {

		fmt.Println(
			"🔴 ERROR DB CONNECT:",
			err,
		)

		return
	}

	// =========================
	// REPOSITORIES
	// =========================

	userRepo := repository.NewUserRepository(db)

	inventoryRepo := repository.NewInventoryRepository(
		db,
		userRepo,
	)

	fmt.Println(
		"🚀 WORKER LISTO - esperando jobs...",
	)

	for {

		result, err := database.RedisClient.BLPop(
			context.Background(),
			0,
			"game_queue",
		).Result()

		if err != nil {

			fmt.Println(
				"🔴 ERROR REDIS:",
				err,
			)

			time.Sleep(
				2 * time.Second,
			)

			continue
		}

		var j job.Job

		err = json.Unmarshal(
			[]byte(result[1]),
			&j,
		)

		if err != nil {

			fmt.Println(
				"🔴 ERROR PARSE JOB:",
				err,
			)

			continue
		}

		fmt.Println(
			"🎮 JOB:",
			j.Type,
			j.Payload,
		)

		// =========================
		// SOLO PACKS
		// =========================

		if j.Type != "OPEN_PACK" &&
			j.Type != "OPEN_PACK_TEST" {

			fmt.Println(
				"⏭ ignorando job:",
				j.Type,
			)

			continue
		}

		// =========================
		// PAYLOAD
		// =========================

		userID := 1
		tenantID := 1

		if j.Payload != nil {

			if v, ok := j.Payload["user"]; ok {

				if s, ok := v.(string); ok {

					if id, err := strconv.Atoi(s); err == nil {

						userID = id
					}
				}
			}

			if v, ok := j.Payload["tenant"]; ok {

				if s, ok := v.(string); ok {

					if id, err := strconv.Atoi(s); err == nil {

						tenantID = id
					}
				}
			}
		}

		fmt.Println(
			"👤 USER:",
			userID,
			"TENANT:",
			tenantID,
		)

		drops := game.GetBasicPackDrops()

		// pack=5 figuritas
		for i := 0; i < 5; i++ {

			fmt.Println(
				"🎲 ROLLING FIGURITA...",
			)

			figu := game.RollDrop(
				drops,
			)

			fmt.Println(
				"📦 FIGURITA:",
			)

			fmt.Println(
				"   Nombre:",
				figu.Nombre,
			)

			fmt.Println(
				"   Rareza:",
				figu.Rareza,
			)

			fmt.Println(
				"   ID:",
				figu.ID,
			)

			err := inventoryRepo.AddFigurita(
				userID,
				tenantID,
				figu.ID,
			)

			if err != nil {

				fmt.Println(
					"❌ ERROR INVENTARIO:",
					err,
				)

			} else {

				fmt.Println(
					"✅ INVENTARIO OK",
				)
			}
		}

		fmt.Println(
			"🎉 PACK ABIERTO",
		)

		fmt.Println(
			"=====================================",
		)
	}
}
