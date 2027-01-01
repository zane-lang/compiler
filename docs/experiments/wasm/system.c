/* The system functions that the C library and the component call in a Cambrian
   app (README.md). An app has no files and no environment, and prints to
   Cambrian's console. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/uio.h>

/* A pointer in the component model's ABI, whose memory is 32-bit. */
typedef uint32_t address;
#define ADDRESS(p) ((address)(uintptr_t)(p))

__attribute__((import_module("browser:ui/console@0.1.0"), import_name("log")))
void browser_log(int32_t level, address text, address size);

void __wasm_call_ctors(void);
void _initialize(void) { __wasm_call_ctors(); }

/* The memory of an argument the host passes. */
address cabi_realloc(address old, address old_size, address align, address size) {
	(void)old_size;
	(void)align;
	if (!size) return align;
	void *p = realloc((void *)(uintptr_t)old, size);
	if (!p) __builtin_trap();
	return ADDRESS(p);
}

/* What is written to stdout and stderr goes to the console, a call at a
   time. */
int __wasi_fd_write(int fd, const struct iovec *parts, size_t count, size_t *written) {
	*written = 0;
	for (size_t i = 0; i < count; i++) {
		if (parts[i].iov_len) browser_log(fd == 2 ? 3 : 1, ADDRESS(parts[i].iov_base), (address)parts[i].iov_len);
		*written += parts[i].iov_len;
	}
	return 0;
}

/* There are no sockets, and a program with one thread that waits for
   another waits for ever. */
ssize_t send(int socket, const void *bytes, size_t size, int flags) {
	(void)socket, (void)bytes, (void)size, (void)flags;
	return -1;
}
int __syscall_pause(void) { __builtin_trap(); }

_Noreturn void __wasi_proc_exit(int code) {
	(void)code;
	__builtin_trap();
}
int __wasi_environ_sizes_get(size_t *count, size_t *size) {
	*count = *size = 0;
	return 0;
}
int __wasi_environ_get(uint8_t **variables, uint8_t *bytes) {
	(void)variables, (void)bytes;
	return 0;
}
int __wasi_fd_fdstat_get(int fd, void *status) {
	(void)fd, (void)status;
	return 8; /* badf: nothing is a terminal */
}

/* Told after the linear memory grew, which nothing here follows. */
void emscripten_notify_memory_growth(size_t memory) { (void)memory; }

/* No file is open but the outputs, and no clock is offered. */
int __wasi_fd_close(int fd) {
	(void)fd;
	return 8;
}
int __wasi_fd_seek(int fd, int64_t by, int whence, uint64_t *at) {
	(void)fd, (void)by, (void)whence, (void)at;
	return 8;
}
int __wasi_clock_time_get(int clock, uint64_t precision, uint64_t *time) {
	(void)clock, (void)precision, (void)time;
	return 52; /* nosys */
}
