#define _POSIX_C_SOURCE 200809L
#include "api.h"

#ifdef _WIN32
#include <windows.h>
#else
#include <time.h>
#endif

static int64_t started;

int64_t stop_sleep(int64_t ms) {
#if defined(_MSC_VER) && !defined(__clang__)
	InterlockedIncrement64(&started);
#else
	__atomic_fetch_add(&started, 1, __ATOMIC_SEQ_CST);
#endif
#ifdef _WIN32
	Sleep((DWORD)ms);
#else
	struct timespec t = { (time_t)(ms / 1000), (long)(ms % 1000) * 1000000L };
	nanosleep(&t, NULL);
#endif
	return ms;
}

int64_t stop_started(void) {
#if defined(_MSC_VER) && !defined(__clang__)
	return InterlockedCompareExchange64(&started, 0, 0);
#else
	return __atomic_load_n(&started, __ATOMIC_SEQ_CST);
#endif
}
