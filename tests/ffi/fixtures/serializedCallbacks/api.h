#include <zane_ffi.h>

/* Outside state whose functions call back into the program. A loop holds its
   cell from its first step to its last, and lends it to the step while the
   step runs: the calls the step makes, which are the `_inside` ones, may
   reach the cell then, one conflicting access at a time, and no other call
   may. */
typedef struct cell_t {
	int64_t readers, writers, loops, scans, overlaps;
} cell_t;
extern cell_t zane_left, zane_right;

int64_t cell_read(const cell_t *cell);
int64_t cell_write(cell_t *cell);
int64_t cell_read_inside(const cell_t *cell);
int64_t cell_write_inside(cell_t *cell);
int64_t cell_overlaps(const cell_t *cell);

/* Each calls `step` with the context `app` three times: a loop over the
   left cell or the right cell, writing it, the loop with its steps on a
   thread C starts, and a loop that only reads the left cell. */
void left_loop(void *app, void (*step)(void *app));
void right_loop(void *app, void (*step)(void *app));
void left_loop_elsewhere(void *app, void (*step)(void *app));
void left_scan(const void *app, void (*step)(const void *app));

/* The loop over the left cell whose steps call an export of the program that
   writes the cell. Gives how often the export has returned. */
int64_t left_loop_export(cell_t *left);

/* Waits until both loops have called it, at most 20 s. */
int64_t both_loops(int64_t loop);
