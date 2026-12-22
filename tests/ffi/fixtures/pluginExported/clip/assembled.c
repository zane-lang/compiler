#include "api.h"

/* A source holding assembly is an object of its own, which reads a
   thread-local variable as a dynamic library must. */
static _Thread_local int64_t clip_times = 3;

int64_t clip_assembled(int64_t x) {
	__asm__ volatile("" : "+r"(x), "+m"(clip_times));
	return clip_times * x;
}
