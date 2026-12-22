#include <zane_ffi.h>

/* The state C keeps outside the program: how many events it has handed
   out. */
typedef struct queue_t { int64_t taken; } queue_t;
extern queue_t zane_queue;

/* A counter C made, whose count is outside state too. */
typedef struct tap_t tap_t;
tap_t *queue_tap(queue_t *queue, int64_t from);
void tap_free(tap_t *tap);

/* Calls `on_event` with the context `app` and the number of each of the
   next `events` events, and returns the last number. */
int64_t queue_run(void *app, void (*on_event)(void *app, int64_t n), int32_t events);

/* The number of events handed out so far. */
int64_t queue_taken(const void *app);

/* The next count of the last tap made, or 0 when there is none. */
int64_t tap_next(void *holder);

/* A note, whose memory is the program's state. */
typedef struct note_t note_t;
note_t *note_of(const void *pad);
void note_free(note_t *note);
int64_t note_value(const note_t *note);
