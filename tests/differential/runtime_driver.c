/* The runtime's half of the runtime differential test (runtime_corpus.ml):
   one call of a runtime function per line of standard input, its result
   written as one line of output. runtime_corpus.ml computes the same calls
   with the compile-time evaluator (lib/optimize/eval.ml) and compares the
   two outputs. A text argument or result is written as hexadecimal bytes,
   `-` for the empty text, and a float as the hexadecimal of its bits, so
   every byte and every bit pattern survives the trip. All output goes
   through `zane_print`, so the lines that `print` writes stay in order with
   the others. An index out of range ends the program through
   `zane_out_of_range`, so runtime_corpus.ml gives each such call a process
   of its own. */

#include "zane.h"

#include <inttypes.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* The frame ranges a program defines from its root manifest, as
   tests/runtime/scopes.h defines them. */
const int64_t zane_fixed_region = (int64_t)256 << 20, zane_spawned_fixed_region = (int64_t)8 << 20;

static void out(const char *bytes, size_t length) {
	zane_text t = { bytes, (int64_t)length, 0 };
	zane_print(&t);
}

static void line(const char *format, ...) __attribute__((format(printf, 1, 2)));

static void line(const char *format, ...) {
	char buffer[128];
	va_list args;
	va_start(args, format);
	int length = vsnprintf(buffer, sizeof buffer - 1, format, args);
	va_end(args);
	buffer[length] = '\n';
	out(buffer, (size_t)length + 1);
}

static void hex_line(const zane_text *t) {
	if (t->length == 0) {
		out("-\n", 2);
		return;
	}
	char *buffer = malloc((size_t)t->length * 2 + 1);
	for (int64_t i = 0; i < t->length; i++) sprintf(buffer + 2 * i, "%02x", (unsigned char)t->bytes[i]);
	buffer[t->length * 2] = '\n';
	out(buffer, (size_t)t->length * 2 + 1);
	free(buffer);
}

static void text_line(const zane_text *t) {
	out(t->bytes, (size_t)t->length);
	out("\n", 1);
}

/* The next space-separated token of the line, or NULL at its end. */
static char *token(char **at) {
	char *s = *at;
	while (*s == ' ') s++;
	if (*s == '\0' || *s == '\n') return NULL;
	char *start = s;
	while (*s && *s != ' ' && *s != '\n') s++;
	if (*s) *s++ = '\0';
	*at = s;
	return start;
}

/* A text argument from its hexadecimal bytes, in a block of its own. */
static zane_text text(char **at) {
	char *hex = token(at);
	if (!hex || strcmp(hex, "-") == 0) return (zane_text){ "", 0, 0 };
	size_t n = strlen(hex) / 2;
	char *bytes = malloc(n ? n : 1);
	for (size_t i = 0; i < n; i++) {
		unsigned byte;
		sscanf(hex + 2 * i, "%2x", &byte);
		bytes[i] = (char)byte;
	}
	return (zane_text){ bytes, (int64_t)n, 0 };
}

static int64_t integer(char **at) { return strtoll(token(at), NULL, 10); }

static void parsed_f64(int64_t ok, double value) {
	uint64_t bits;
	memcpy(&bits, &value, sizeof bits);
	if (ok) line("1 %016" PRIx64, bits);
	else line("0");
}

/* `list n op index`: a list of n I64 elements, element k holding k*k*31+7,
   then the operation at the index, then the count and every element read
   back. `at` reads the one element at the index instead. */
static void list(char **at) {
	int64_t n = integer(at);
	char *op = token(at);
	int64_t index = integer(at);
	zane_list l;
	zane_list_new(&l);
	for (int64_t k = 1; k <= n; k++) *(int64_t *)zane_list_push(&l, 8) = k * k * 31 + 7;
	if (strcmp(op, "at") == 0) {
		line("%" PRId64, *(int64_t *)zane_list_at(&l, index, 8));
		return;
	}
	if (strcmp(op, "remove") == 0) zane_list_remove(&l, index, 8);
	else if (strcmp(op, "swap") == 0) zane_list_swap_remove(&l, index, 8);
	char buffer[32];
	int length = snprintf(buffer, sizeof buffer, "%" PRId64, ZL_COUNT(&l));
	out(buffer, (size_t)length);
	for (int64_t i = 1; i <= ZL_COUNT(&l); i++) {
		length = snprintf(buffer, sizeof buffer, " %" PRId64, *(int64_t *)zane_list_at(&l, i, 8));
		out(buffer, (size_t)length);
	}
	out("\n", 1);
}

static void call(char *at) {
	char *op = token(&at);
	if (!op) return;
	if (strcmp(op, "ti32") == 0) {
		zane_text t;
		zane_text_i32(&t, (int32_t)integer(&at));
		text_line(&t);
	} else if (strcmp(op, "ti64") == 0) {
		zane_text t;
		zane_text_i64(&t, integer(&at));
		text_line(&t);
	} else if (strcmp(op, "tf32") == 0) {
		uint32_t bits = (uint32_t)strtoul(token(&at), NULL, 16);
		float value;
		memcpy(&value, &bits, sizeof value);
		zane_text t;
		zane_text_f32(&t, value);
		text_line(&t);
	} else if (strcmp(op, "tf64") == 0) {
		uint64_t bits = strtoull(token(&at), NULL, 16);
		double value;
		memcpy(&value, &bits, sizeof value);
		zane_text t;
		zane_text_f64(&t, value);
		text_line(&t);
	} else if (strcmp(op, "pi64") == 0) {
		zane_text t = text(&at);
		int64_t value = 0;
		if (zane_parse_i64(&t, &value)) line("1 %" PRId64, value);
		else line("0");
	} else if (strcmp(op, "pf64") == 0) {
		zane_text t = text(&at);
		double value = 0;
		int64_t ok = zane_parse_f64(&t, &value);
		parsed_f64(ok, value);
	} else if (strcmp(op, "pfat") == 0) {
		zane_text t = text(&at);
		int64_t start = integer(&at), count = integer(&at);
		double value = 0;
		int64_t ok = zane_parse_f64_at(&t, &value, start, count);
		parsed_f64(ok, value);
	} else if (strcmp(op, "join") == 0) {
		zane_text l = text(&at), r = text(&at), t;
		zane_text_join(&t, &l, &r);
		hex_line(&t);
	} else if (strcmp(op, "eq") == 0) {
		zane_text l = text(&at), r = text(&at);
		line("%" PRId64, zane_text_equal(&l, &r));
	} else if (strcmp(op, "taken") == 0) {
		zane_text view = text(&at), t;
		zane_text_taken(&t, &view, zane_text_expect());
		hex_line(&t);
	} else if (strcmp(op, "expect") == 0) {
		line("%" PRId64, zane_text_expect());
	} else if (strcmp(op, "list") == 0) {
		list(&at);
	} else if (strcmp(op, "array") == 0) {
		int64_t count = integer(&at), index = integer(&at);
		static char cells[8 * 1024];
		line("%" PRId64, (int64_t)(((char *)zane_array_at(cells, index, count, 8) - cells) / 8));
	} else if (strcmp(op, "threads") == 0) {
		line("%" PRId64, zane_set_threads(integer(&at)));
	} else if (strcmp(op, "auto") == 0) {
		zane_set_threads_auto();
		line("unit");
	} else if (strcmp(op, "const") == 0) {
		int64_t state = integer(&at), value = 0;
		int64_t made = zane_constant_begin(&state);
		if (made) {
			zane_constant_end(&state, (char *)&value, NULL);
			line("%" PRId64 " %" PRId64, made, zane_constant_begin(&state));
		} else {
			line("%" PRId64 " %" PRId64, made, state);
		}
	} else if (strcmp(op, "handle") == 0) {
		static int object;
		line("%" PRId64, zane_handle_made(integer(&at) ? &object : NULL));
	} else if (strcmp(op, "writeback") == 0) {
		int64_t target = 0, copy = integer(&at);
		zane_writeback((char *)&target, (char *)&copy, 8, NULL);
		line("%" PRId64, target);
	} else if (strcmp(op, "print") == 0) {
		zane_text t = text(&at);
		zane_print(&t);
		out("\n", 1);
	} else {
		fprintf(stderr, "unknown call %s\n", op);
		exit(2);
	}
}

/* Each line of standard input, read whole however long it is (a line can
   hold two 1,000-byte texts as hexadecimal). */
void zane_main(void) {
	size_t room = 4096, length = 0;
	char *buffer = malloc(room);
	while (fgets(buffer + length, (int)(room - length), stdin)) {
		length += strlen(buffer + length);
		if (length > 0 && buffer[length - 1] != '\n' && !feof(stdin)) {
			room *= 2;
			buffer = realloc(buffer, room);
			continue;
		}
		call(buffer);
		length = 0;
	}
	free(buffer);
}
