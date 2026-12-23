#include <zane_ffi.h>

/* Outside state whose functions count conflicting accesses that overlap. */
typedef struct cell_t {
	int64_t inside, overlaps;
} cell_t;
extern cell_t zane_cell;

/* Stays inside for a fixed time, or until another call joins it. */
int64_t cell_write(cell_t *cell);
int64_t cell_overlaps(const cell_t *cell);

/* Calls the host's function while it holds the cell, as an event loop's C
   calls its owner. */
int64_t cell_loop(cell_t *cell);
/* A slot of the cell, with a state of its own. */
typedef struct slot_t slot_t;
slot_t *cell_slot(cell_t *cell);
int64_t slot_value(const slot_t *slot);
void slot_free(slot_t *slot);

/* What the loop calls, which the host sets before it. */
void taken_hook(void (*hook)(void));
