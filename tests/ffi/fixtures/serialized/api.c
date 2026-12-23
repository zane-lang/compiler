#define _POSIX_C_SOURCE 200809L

#include "api.h"

#include <errno.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

cell_t zane_left, zane_right;

struct slot_t {
	cell_t state;
	cell_t *of;
};

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t changed = PTHREAD_COND_INITIALIZER;

static struct timespec after(int64_t ms) {
	struct timespec at;
	clock_gettime(CLOCK_REALTIME, &at);
	at.tv_sec += (time_t)(ms / 1000);
	at.tv_nsec += (long)(ms % 1000) * 1000000;
	if (at.tv_nsec >= 1000000000) {
		at.tv_sec++;
		at.tv_nsec -= 1000000000;
	}
	return at;
}

/* `count` more accesses inside `cell`, of which it notes a conflict. */
static void enter(cell_t *cell, int write) {
	if (cell->writers || (write && cell->readers)) cell->overlaps++;
	if (write) cell->writers++;
	else cell->readers++;
	pthread_cond_broadcast(&changed);
}

static void leave(cell_t *cell, int write) {
	if (write) cell->writers--;
	else cell->readers--;
}

/* Stays inside `cell`, and `also` when it is not null, until a conflicting
   access overlaps, or for 200 ms. */
static int64_t stay(cell_t *cell, cell_t *also, int write) {
	pthread_mutex_lock(&lock);
	struct timespec until = after(200);
	int64_t before = cell->overlaps + (also ? also->overlaps : 0);
	enter(cell, write);
	if (also) enter(also, write);
	while (cell->overlaps + (also ? also->overlaps : 0) == before && pthread_cond_timedwait(&changed, &lock, &until) != ETIMEDOUT) {
	}
	leave(cell, write);
	if (also) leave(also, write);
	pthread_mutex_unlock(&lock);
	return 1;
}

int64_t cell_read(const cell_t *cell) { return stay((cell_t *)cell, NULL, 0); }
int64_t cell_write(cell_t *cell) { return stay(cell, NULL, 1); }

/* Waits for a second caller, for as long as a loaded machine may need. */
static int64_t meet(int64_t *met) {
	pthread_mutex_lock(&lock);
	struct timespec until = after(20000);
	int64_t second = ++*met;
	pthread_cond_broadcast(&changed);
	while (*met < 2 && pthread_cond_timedwait(&changed, &lock, &until) != ETIMEDOUT) {
	}
	int64_t both = *met == 2;
	(void)second;
	pthread_mutex_unlock(&lock);
	return both;
}

int64_t cell_read_together(const cell_t *cell) { return meet(&((cell_t *)cell)->together); }

int64_t cell_write_beside(cell_t *cell) {
	static int64_t met;
	(void)cell;
	return meet(&met);
}

int64_t cell_overlaps(const cell_t *cell) { return cell->overlaps; }

static slot_t *newest;

slot_t *cell_slot(cell_t *cell) {
	slot_t *slot = calloc(1, sizeof *slot);
	if (!slot) abort();
	slot->of = cell;
	return newest = slot;
}

int64_t slot_peek(const slot_t *slot) { return stay((cell_t *)&slot->state, NULL, 0); }
int64_t cell_press(cell_t *cell, slot_t *slot) {
	int64_t before = slot->state.overlaps;
	stay(cell, &slot->state, 1);
	return slot->state.overlaps - before;
}

int64_t desk_write(void *desk) {
	(void)desk;
	int64_t before = zane_left.overlaps;
	stay(&zane_left, NULL, 1);
	return zane_left.overlaps - before;
}

int64_t drawer_peek(const void *drawer) {
	(void)drawer;
	return stay(&newest->state, NULL, 0);
}

static uint8_t text[1 << 16];

zane_bytes cell_text(const cell_t *cell) {
	(void)cell;
	return (zane_bytes){ text, sizeof text };
}

void cell_letter(cell_t *cell) {
	static int64_t letter;
	(void)cell;
	memset(text, (int)('a' + letter++ % 26), sizeof text);
}

int64_t mixed_letters(zane_bytes t) {
	for (size_t i = 1; i < t.size; i++)
		if (t.data[i] != t.data[0]) return 1;
	return 0;
}

void slot_free(slot_t *slot) {
	stay(slot->of, NULL, 1);
	free(slot);
}
