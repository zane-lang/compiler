#include <zane_ffi.h>

/* Outside state whose functions count conflicting accesses that overlap. Each
   access stays inside until a conflicting one joins it, or for a fixed time
   when none does, so accesses that nothing serializes overlap every time,
   whatever the scheduler does. */
typedef struct cell_t {
	int64_t readers, writers, overlaps, together;
} cell_t;
extern cell_t zane_left, zane_right;

int64_t cell_read(const cell_t *cell);
int64_t cell_write(cell_t *cell);

/* A read and a write that wait for another read or another write, to this cell
   or to the other, that the program may run beside it: two that never meet
   are counted as apart. */
int64_t cell_read_together(const cell_t *cell);
int64_t cell_write_beside(cell_t *cell);

/* How many accesses found a conflicting one inside. */
int64_t cell_overlaps(const cell_t *cell);

/* A slot of a cell, with a state of its own. */
typedef struct slot_t slot_t;
slot_t *cell_slot(cell_t *cell);
int64_t slot_peek(const slot_t *slot);
/* Writes the cell and the slot. */
int64_t cell_press(cell_t *cell, slot_t *slot);
/* What a call on a context reaches: writes the left cell, and reads the slot
   made last. */
int64_t desk_write(void *desk);
int64_t drawer_peek(const void *drawer);

/* The cell's text, in a buffer a write fills with one other letter, and
   whether a text is all one letter. */
zane_bytes cell_text(const cell_t *cell);
void cell_letter(cell_t *cell);
int64_t mixed_letters(zane_bytes text);

/* Writes the cell the slot is of, as the slot goes. */
void slot_free(slot_t *slot);
