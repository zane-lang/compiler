/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

#ifdef __wasm__
/* ---------------------------------------------------------------------- */
/* The system functions of a WebAssembly app (docs/design/lowering.md §7) */
/* ---------------------------------------------------------------------- */

/* A WebAssembly component has no system under its C library but the
   interfaces that its host offers. These functions stand in for that system:
   output, the time since the host started the app and random bytes come from
   the WASI interfaces that system.wit declares, and there are no files,
   no environment and no other threads. */

#include <sys/types.h>
#include <wasi/api.h>

/* An address in the host's calls, whose memory is 32-bit. */
typedef uint32_t zane_address;
#define ZANE_ADDRESS(p) ((zane_address)(uintptr_t)(p))
#define ZANE_IMPORT(module, name) __attribute__((import_module(module), import_name(name)))

ZANE_IMPORT("wasi:cli/stdout@0.2.0", "get-stdout") int32_t zane_host_stdout(void);
ZANE_IMPORT("wasi:cli/stderr@0.2.0", "get-stderr") int32_t zane_host_stderr(void);
ZANE_IMPORT("wasi:io/streams@0.2.0", "[method]output-stream.blocking-write-and-flush")
void zane_host_write(int32_t stream, zane_address at, zane_address size, zane_address result);
ZANE_IMPORT("wasi:io/error@0.2.0", "[resource-drop]error") void zane_host_drop_error(int32_t error);
ZANE_IMPORT("wasi:clocks/monotonic-clock@0.2.0", "now") uint64_t zane_host_now(void);
ZANE_IMPORT("wasi:random/random@0.2.0", "get-random-u64") uint64_t zane_host_random(void);

/* The host calls `_initialize` once, before any export. */
void __wasm_call_ctors(void);
__attribute__((visibility("default"))) void _initialize(void) { __wasm_call_ctors(); }

/* The memory of a list or string that the host passes. For no bytes the host
   gets `align`, an address of no block, and may pass it back as `old`. */
__attribute__((visibility("default"))) zane_address cabi_realloc(zane_address old, zane_address old_size,
                                                                  zane_address align, zane_address size) {
	void *block = old_size ? (void *)(uintptr_t)old : NULL;
	if (!size) {
		free(block);
		return align;
	}
	void *p = realloc(block, size);
	if (!p) __builtin_trap();
	return ZANE_ADDRESS(p);
}

/* The most bytes that one call of `blocking-write-and-flush` takes. */
enum { ZANE_WRITE_MOST = 4096 };

__wasi_errno_t __wasi_fd_write(__wasi_fd_t fd, const __wasi_ciovec_t *parts, size_t count, __wasi_size_t *written) {
	/* The streams for stdout and stderr, each opened by its first write. */
	static int32_t streams[2];
	static int opened[2];
	if (fd != 1 && fd != 2) return __WASI_ERRNO_BADF;
	int i = (int)fd - 1;
	if (!opened[i]) {
		streams[i] = i ? zane_host_stderr() : zane_host_stdout();
		opened[i] = 1;
	}
	*written = 0;
	for (size_t p = 0; p < count; p++) {
		const uint8_t *at = parts[p].buf;
		for (size_t left = parts[p].buf_len; left;) {
			size_t n = left < ZANE_WRITE_MOST ? left : ZANE_WRITE_MOST;
			/* `result<_, stream-error>`: whether it is an error, then the
			   error's case, and the handle of a `last-operation-failed`. */
			uint32_t result[3] = {0};
			zane_host_write(streams[i], ZANE_ADDRESS(at), (zane_address)n, ZANE_ADDRESS(result));
			if (result[0] & 0xff) {
				if (!(result[1] & 0xff)) zane_host_drop_error((int32_t)result[2]);
				return __WASI_ERRNO_IO;
			}
			at += n;
			left -= n;
			*written += n;
		}
	}
	return 0;
}

/* The time of day is not offered. */
__wasi_errno_t __wasi_clock_time_get(__wasi_clockid_t clock, __wasi_timestamp_t precision, __wasi_timestamp_t *time) {
	(void)precision;
	if (clock != __WASI_CLOCKID_MONOTONIC) return __WASI_ERRNO_NOSYS;
	*time = zane_host_now();
	return 0;
}

__wasi_errno_t __wasi_random_get(uint8_t *bytes, __wasi_size_t size) {
	while (size) {
		uint64_t word = zane_host_random();
		size_t n = size < sizeof word ? size : sizeof word;
		memcpy(bytes, &word, n);
		bytes += n;
		size -= n;
	}
	return 0;
}

_Noreturn void __wasi_proc_exit(__wasi_exitcode_t code) {
	(void)code;
	__builtin_trap();
}

__wasi_errno_t __wasi_environ_sizes_get(__wasi_size_t *count, __wasi_size_t *size) {
	*count = *size = 0;
	return 0;
}

__wasi_errno_t __wasi_environ_get(uint8_t **variables, uint8_t *bytes) {
	(void)variables, (void)bytes;
	return 0;
}

/* No file is open but the outputs, which are no terminals and do not
   seek. */
__wasi_errno_t __wasi_fd_fdstat_get(__wasi_fd_t fd, __wasi_fdstat_t *status) {
	(void)fd, (void)status;
	return __WASI_ERRNO_BADF;
}

__wasi_errno_t __wasi_fd_close(__wasi_fd_t fd) {
	(void)fd;
	return __WASI_ERRNO_BADF;
}

__wasi_errno_t __wasi_fd_seek(__wasi_fd_t fd, __wasi_filedelta_t by, __wasi_whence_t whence, __wasi_filesize_t *at) {
	(void)fd, (void)by, (void)whence, (void)at;
	return __WASI_ERRNO_BADF;
}

__wasi_errno_t __wasi_fd_read(__wasi_fd_t fd, const __wasi_iovec_t *parts, size_t count, __wasi_size_t *read) {
	(void)fd, (void)parts, (void)count, (void)read;
	return __WASI_ERRNO_BADF;
}

/* There are no sockets. */
ssize_t send(int socket, const void *bytes, size_t size, int flags) {
	(void)socket, (void)bytes, (void)size, (void)flags;
	return -1;
}

/* The app's only thread would wait here for ever. */
int __syscall_pause(void) { __builtin_trap(); }

/* Called after the memory grows, which nothing follows. */
void emscripten_notify_memory_growth(size_t memory) { (void)memory; }
#endif
