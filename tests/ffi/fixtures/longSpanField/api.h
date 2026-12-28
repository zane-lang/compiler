#include <zane_ffi.h>

typedef struct {
	int64_t time;
	uint8_t code;
	float value;
} event_t;

typedef struct {
	int32_t channel;
	zane_span events; /* event_t */
} track_t;

int64_t with_long(int64_t (*f)(track_t track));
