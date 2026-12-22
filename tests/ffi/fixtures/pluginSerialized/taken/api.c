#define _POSIX_C_SOURCE 200809L

#include "api.h"

#include <errno.h>
#include <pthread.h>
#include <stdlib.h>
#include <time.h>

cell_t zane_cell;

struct slot_t {
	int64_t value;
};

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t changed = PTHREAD_COND_INITIALIZER;
static void (*hook)(void);

void taken_hook(void (*h)(void)) { hook = h; }

static int64_t enter(cell_t *cell) {
	if (cell->inside++) cell->overlaps++;
	pthread_cond_broadcast(&changed);
	return cell->overlaps;
}

int64_t cell_write(cell_t *cell) {
	struct timespec until;
	clock_gettime(CLOCK_REALTIME, &until);
	until.tv_nsec += 200000000;
	if (until.tv_nsec >= 1000000000) {
		until.tv_sec++;
		until.tv_nsec -= 1000000000;
	}
	pthread_mutex_lock(&lock);
	int64_t before = enter(cell);
	while (cell->overlaps == before && pthread_cond_timedwait(&changed, &lock, &until) != ETIMEDOUT) {
	}
	cell->inside--;
	pthread_mutex_unlock(&lock);
	return 1;
}

int64_t cell_overlaps(const cell_t *cell) { return cell->overlaps; }

int64_t cell_loop(cell_t *cell) {
	(void)cell;
	hook();
	return 1;
}

slot_t *cell_slot(cell_t *cell) {
	(void)cell;
	slot_t *slot = calloc(1, sizeof *slot);
	if (!slot) abort();
	slot->value = 7;
	return slot;
}

int64_t slot_value(const slot_t *slot) { return slot->value; }
void slot_free(slot_t *slot) { free(slot); }
