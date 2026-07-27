package queue

import (
	"context"
	"encoding/json"

	"mi_app/backend/internal/database"
	"mi_app/backend/internal/job"
)

func PushJob(queue string, job job.Job) error {

	data, err := json.Marshal(job)
	if err != nil {
		return err
	}

	return database.RedisClient.RPush(
		context.Background(),
		queue,
		data,
	).Err()
}
