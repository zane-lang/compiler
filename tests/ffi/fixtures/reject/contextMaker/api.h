#include <zane_ffi.h>

typedef struct queue_t { int64_t taken; } queue_t;
extern queue_t queue;

typedef struct tap_t tap_t;
tap_t *queue_tap(queue_t *queue);
void tap_free(tap_t *tap);

typedef struct note_t note_t;
note_t *note_of(const void *held);
void note_free(note_t *note);
