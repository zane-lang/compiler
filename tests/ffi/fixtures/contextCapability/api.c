#include "api.h"

#include <stdlib.h>

queue_t zane_queue = {0};

struct tap_t {
	int64_t count;
};

static tap_t *last;

tap_t *queue_tap(queue_t *queue, int64_t from) {
	(void)queue;
	last = malloc(sizeof *last);
	if (!last) abort();
	last->count = from;
	return last;
}

void tap_free(tap_t *tap) {
	if (last == tap) last = 0;
	free(tap);
}

int64_t queue_run(void *app, void (*on_event)(void *app, int64_t n), int32_t events) {
	for (int32_t i = 0; i < events; i++) on_event(app, ++zane_queue.taken);
	return zane_queue.taken;
}

int64_t queue_taken(const void *app) {
	(void)app;
	return zane_queue.taken;
}

struct note_t {
	int64_t value;
};

note_t *note_of(const void *pad) {
	note_t *note = malloc(sizeof *note);
	if (!note) abort();
	note->value = pad ? 21 : 0;
	return note;
}

void note_free(note_t *note) { free(note); }

int64_t note_value(const note_t *note) { return note->value; }

int64_t tap_next(void *holder) {
	(void)holder;
	return last ? ++last->count : 0;
}
