package handler

import (
	"net/http"

	"mi_app/backend/internal/job"
	"mi_app/backend/internal/queue"
)

func TestPackHandler(w http.ResponseWriter, r *http.Request) {

	j := job.Job{
		ID:   "pack-test-1",
		Type: "OPEN_PACK_TEST",
		Payload: map[string]any{
			"pack": "basic_pack",
			"user": "test_user",
		},
	}

	err := queue.PushJob("game_queue", j)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}

	w.Write([]byte(`{"status":"pack enviado a cola"}`))
}
