#define _POSIX_C_SOURCE 200809L

#include "api.h"

#include <errno.h>
#include <pthread.h>
#include <stdlib.h>
#include <time.h>

cell_t zane_left, zane_right;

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

/* Inside `cell` until a conflicting access overlaps, or for 60 ms. A call
   from outside a loop conflicts with the loop for as long as it runs. */
static int64_t stay(cell_t *cell, int write, int inside) {
	pthread_mutex_lock(&lock);
	struct timespec until = after(60);
	int64_t before = cell->overlaps;
	if (cell->writers || (write && cell->readers) || (!inside && (cell->loops || (write && cell->scans)))) cell->overlaps++;
	int64_t *count = write ? &cell->writers : &cell->readers;
	++*count;
	pthread_cond_broadcast(&changed);
	while (cell->overlaps == before && pthread_cond_timedwait(&changed, &lock, &until) != ETIMEDOUT) {
	}
	--*count;
	pthread_mutex_unlock(&lock);
	return 1;
}

int64_t cell_read(const cell_t *cell) { return stay((cell_t *)cell, 0, 0); }
int64_t cell_write(cell_t *cell) { return stay(cell, 1, 0); }
int64_t cell_read_inside(const cell_t *cell) { return stay((cell_t *)cell, 0, 1); }
int64_t cell_write_inside(cell_t *cell) { return stay(cell, 1, 1); }
int64_t cell_overlaps(const cell_t *cell) { return cell->overlaps; }

/* A loop starts on, or goes on after a step with, a cell nothing else is
   inside, but for the reads beside a scan. */
static void alone(cell_t *cell, int write) {
	if (cell->writers || (write && cell->readers)) cell->overlaps++;
}

static void loop(cell_t *cell, int write, void *app, void (*step)(void *app)) {
	int64_t *running = write ? &cell->loops : &cell->scans;
	pthread_mutex_lock(&lock);
	alone(cell, write);
	++*running;
	for (int i = 0; i < 3; i++) {
		pthread_mutex_unlock(&lock);
		step(app);
		pthread_mutex_lock(&lock);
		alone(cell, write);
	}
	--*running;
	pthread_mutex_unlock(&lock);
}

void left_loop(void *app, void (*step)(void *app)) { loop(&zane_left, 1, app, step); }
void right_loop(void *app, void (*step)(void *app)) { loop(&zane_right, 1, app, step); }
void left_scan(const void *app, void (*step)(const void *app)) {
	loop(&zane_left, 0, (void *)app, (void (*)(void *))step);
}

struct elsewhere {
	void *app;
	void (*step)(void *app);
};

static void *run(void *arg) {
	struct elsewhere *e = arg;
	left_loop(e->app, e->step);
	return NULL;
}

void left_loop_elsewhere(void *app, void (*step)(void *app)) {
	struct elsewhere e = { app, step };
	pthread_t thread;
	if (pthread_create(&thread, NULL, run, &e)) abort();
	pthread_join(thread, NULL);
}

int64_t callbacks_write_inside(void);

static void export_step(void *returned) { *(int64_t *)returned += callbacks_write_inside(); }

int64_t left_loop_export(cell_t *left) {
	int64_t returned = 0;
	loop(left, 1, &returned, export_step);
	return returned;
}

int64_t both_loops(int64_t loop) {
	static int64_t arrived;
	pthread_mutex_lock(&lock);
	struct timespec until = after(20000);
	arrived |= loop;
	pthread_cond_broadcast(&changed);
	while (arrived != 3 && pthread_cond_timedwait(&changed, &lock, &until) != ETIMEDOUT) {
	}
	int64_t both = arrived == 3;
	pthread_mutex_unlock(&lock);
	return both;
}
