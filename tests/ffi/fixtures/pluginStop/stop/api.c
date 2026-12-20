#define _POSIX_C_SOURCE 200809L
#include "api.h"

#ifdef _WIN32
#include <windows.h>
#else
#include <time.h>
#endif

int64_t stop_sleep(int64_t ms) {
#ifdef _WIN32
	Sleep((DWORD)ms);
#else
	struct timespec t = { (time_t)(ms / 1000), (long)(ms % 1000) * 1000000L };
	nanosleep(&t, NULL);
#endif
	return ms;
}
