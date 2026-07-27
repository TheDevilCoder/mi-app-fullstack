package handler

import (
	"net/http"

	"mi_app/backend/internal/job"
	"mi_app/backend/internal/queue"

	//"mi_app/backend/internal/queue"

	"github.com/gin-gonic/gin"
)

func TestJobHandler(c *gin.Context) {

	j := job.Job{
		ID:   "test-1",
		Type: "TEST_JOB",
		Payload: map[string]any{
			"message": "hola mundo pack system",
		},
	}

	// err := queue.PushJob(
	// 	&database.RedisClientWrapper{Client: database.RedisClient},
	// 	"game_queue",
	// 	j,
	// )
	err := queue.PushJob("game_queue", j)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"status": "job enviado",
	})
}
