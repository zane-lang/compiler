#include "api.h"

queue_t queue = {0};

tap_t *queue_tap(queue_t *q) { (void)q; return 0; }
void tap_free(tap_t *tap) { (void)tap; }

note_t *note_of(const void *held) { (void)held; return 0; }
void note_free(note_t *note) { (void)note; }
