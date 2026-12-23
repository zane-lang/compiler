/* Copyright (C) 2026 The Zane Authors

   This file is part of the Zane runtime library. It is governed by the GNU
   General Public License, version 3, along with the Zane Compiler Runtime
   Library Exception; the compiler's LICENSE, at the root of its source and
   in share/ of its releases, holds both. */

#include "zane_internal.h"

#include <errno.h>
#include <limits.h>
#include <sys/stat.h>
#include <sys/types.h>
#ifdef _WIN32
#include <direct.h>
#include <wchar.h>
#include <windows.h>
#else
#include <dirent.h>
#endif

/* ---------------------------------------------------------------------- */
/* The program's files (effects.md §6.7)                                  */
/* ---------------------------------------------------------------------- */

/* A path is a string's bytes, UTF-8 where the system names files in
   UTF-16, and every operation reports how it failed by one of these codes,
   the same on every system, which `@capabilities$Filesystem`'s methods abort
   with: */
enum {
	ZANE_FILE_OK = 0,
	ZANE_FILE_NOT_FOUND = 1,
	ZANE_FILE_DENIED = 2,
	ZANE_FILE_EXISTS = 3,
	/* A file where a directory was named, or a directory where a file was. */
	ZANE_FILE_WRONG_KIND = 4,
	ZANE_FILE_NOT_EMPTY = 5,
	/* Any other failure, a path holding a zero byte included. */
	ZANE_FILE_FAILED = 6,
};

static int64_t zane_file_code(int error) {
	switch (error) {
	case ENOENT: return ZANE_FILE_NOT_FOUND;
	case EACCES:
	case EPERM:
	case EROFS: return ZANE_FILE_DENIED;
	case EEXIST: return ZANE_FILE_EXISTS;
	case EISDIR:
	case ENOTDIR: return ZANE_FILE_WRONG_KIND;
	case ENOTEMPTY: return ZANE_FILE_NOT_EMPTY;
	default: return ZANE_FILE_FAILED;
	}
}

/* The blocks new strings and lists are made in: the innermost scope's, as
   for every value the runtime makes (block.c). */
static zane_mark *zane_files_here(void) { return zane_self->top; }

/* A string the runtime made from `n` bytes, which owns them. */
static zane_text zane_files_text(const char *bytes, int64_t n) {
	if (n <= 0) return (zane_text){ "", 0, 0 };
	char *copy = zane_alloc(zane_files_here(), n, 8);
	memcpy(copy, bytes, (size_t)n);
	return (zane_text){ copy, n, n };
}

#ifdef _WIN32
static int64_t zane_file_win_code(DWORD error) {
	switch (error) {
	case ERROR_FILE_NOT_FOUND:
	case ERROR_PATH_NOT_FOUND:
	case ERROR_INVALID_NAME: return ZANE_FILE_NOT_FOUND;
	case ERROR_ACCESS_DENIED:
	case ERROR_SHARING_VIOLATION:
	case ERROR_WRITE_PROTECT: return ZANE_FILE_DENIED;
	case ERROR_ALREADY_EXISTS:
	case ERROR_FILE_EXISTS: return ZANE_FILE_EXISTS;
	case ERROR_DIRECTORY: return ZANE_FILE_WRONG_KIND;
	case ERROR_DIR_NOT_EMPTY: return ZANE_FILE_NOT_EMPTY;
	default: return ZANE_FILE_FAILED;
	}
}

/* A path in UTF-16, terminated, for the system's wide functions; NULL when
   it holds a zero byte, is not UTF-8, or is too long for the conversion's
   `int` length. The caller frees it. */
static wchar_t *zane_file_path(const zane_text *path) {
	if (path->length < 0 || path->length > INT_MAX) return NULL;
	if (memchr(path->bytes, 0, (size_t)path->length)) return NULL;
	if (path->length == 0) {
		wchar_t *empty = malloc(sizeof(wchar_t));
		if (empty) empty[0] = 0;
		return empty;
	}
	int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, path->bytes, (int)path->length, NULL, 0);
	if (n <= 0) return NULL;
	wchar_t *wide = malloc(((size_t)n + 1) * sizeof(wchar_t));
	if (!wide) zane_broken("naming a file");
	MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, path->bytes, (int)path->length, wide, n);
	wide[n] = 0;
	return wide;
}
typedef wchar_t zane_path_char;
#define ZANE_FOPEN(p, m) _wfopen((p), L##m)
#else
/* A path terminated with a zero byte, for the system's functions; NULL
   when it holds one already. The caller frees it. */
static char *zane_file_path(const zane_text *path) {
	if (path->length < 0) return NULL;
	if (memchr(path->bytes, 0, (size_t)path->length)) return NULL;
	char *c = malloc((size_t)path->length + 1);
	if (!c) zane_broken("naming a file");
	memcpy(c, path->bytes, (size_t)path->length);
	c[path->length] = 0;
	return c;
}
typedef char zane_path_char;
#define ZANE_FOPEN(p, m) fopen((p), m)
#endif

static int64_t zane_file_kind_now(const zane_text *path);

/* The code for a failed open of `path` as a file: Windows reports a
   directory as denied, so a denial at a directory gives WRONG_KIND. */
static int64_t zane_open_code(const zane_text *path, int error) {
	if (error == EACCES && zane_file_kind_now(path) == 2) return ZANE_FILE_WRONG_KIND;
	return zane_file_code(error);
}

/* `readFile`: the file's bytes, or an empty string and the failure's code
   in `status`. The file is read to its end however it reports its size, so
   a file the system makes as it is read is read whole. */
static void zane_file_read_now(zane_text *out, const zane_text *path, int64_t *status) {
	*out = (zane_text){ "", 0, 0 };
	zane_path_char *p = zane_file_path(path);
	if (!p) {
		*status = ZANE_FILE_FAILED;
		return;
	}
	errno = 0;
	FILE *f = ZANE_FOPEN(p, "rb");
	free(p);
	if (!f) {
		*status = zane_open_code(path, errno);
		return;
	}
	size_t room = 4096, n = 0;
	char *buffer = malloc(room);
	if (!buffer) zane_broken("reading a file");
	for (;;) {
		if (n == room) {
			if (room > SIZE_MAX / 2) zane_broken("reading a file too large to hold");
			room *= 2;
			char *grown = realloc(buffer, room);
			if (!grown) zane_broken("reading a file");
			buffer = grown;
		}
		size_t got = fread(buffer + n, 1, room - n, f);
		n += got;
		if (got == 0) break;
	}
	int failed = ferror(f);
	int error = errno;
	fclose(f);
	if (failed) {
		free(buffer);
		*status = zane_file_code(error ? error : EIO);
		return;
	}
	*out = zane_files_text(buffer, (int64_t)n);
	free(buffer);
	*status = ZANE_FILE_OK;
}

/* `writeFile` and `appendFile`: the file made to hold `bytes`, or to end
   with them, made when it does not exist. */
static int64_t zane_file_write_now(const zane_text *path, const zane_text *bytes, int64_t append) {
	zane_path_char *p = zane_file_path(path);
	if (!p) return ZANE_FILE_FAILED;
	errno = 0;
	FILE *f = append ? ZANE_FOPEN(p, "ab") : ZANE_FOPEN(p, "wb");
	free(p);
	if (!f) return zane_open_code(path, errno);
	size_t n = (size_t)bytes->length;
	int failed = n && fwrite(bytes->bytes, 1, n, f) != n;
	int error = errno;
	if (fclose(f) != 0 && !failed) {
		failed = 1;
		error = errno;
	}
	return failed ? zane_file_code(error ? error : EIO) : ZANE_FILE_OK;
}

/* `kind`: 0 when nothing is at the path, 1 for a file, 2 for a directory,
   and 3 for anything else, or for a path the system cannot look at. */
static int64_t zane_file_kind_now(const zane_text *path) {
	zane_path_char *p = zane_file_path(path);
	if (!p) return 3;
#ifdef _WIN32
	struct _stat64 s;
	int failed = _wstat64(p, &s);
#else
	struct stat s;
	int failed = stat(p, &s);
#endif
	int error = errno;
	free(p);
	if (failed) return error == ENOENT || error == ENOTDIR ? 0 : 3;
	if (S_ISREG(s.st_mode)) return 1;
	if (S_ISDIR(s.st_mode)) return 2;
	return 3;
}

/* `removeFile` and `removeDirectory`: the file, or the empty directory,
   taken away. */
static int64_t zane_file_remove_now(const zane_text *path, int64_t directory) {
	zane_path_char *p = zane_file_path(path);
	if (!p) return ZANE_FILE_FAILED;
	errno = 0;
#ifdef _WIN32
	int failed = directory ? _wrmdir(p) : _wunlink(p);
#else
	int failed = directory ? rmdir(p) : unlink(p);
#endif
	int error = errno;
	free(p);
	if (!failed) return ZANE_FILE_OK;
	/* Systems differ on what removing a directory as a file reports
	   (Windows' `_wunlink` reports EACCES), and one reports a full
	   directory as existing. */
	if (!directory && (error == EACCES || error == EPERM || error == EISDIR) && zane_file_kind_now(path) == 2)
		return ZANE_FILE_WRONG_KIND;
	if (directory && error == EEXIST) return ZANE_FILE_NOT_EMPTY;
	return zane_file_code(error);
}

/* `makeDirectory`: a new, empty directory. */
static int64_t zane_dir_make_now(const zane_text *path) {
	zane_path_char *p = zane_file_path(path);
	if (!p) return ZANE_FILE_FAILED;
	errno = 0;
#ifdef _WIN32
	int failed = _wmkdir(p);
#else
	int failed = mkdir(p, 0777);
#endif
	int error = errno;
	free(p);
	return failed ? zane_file_code(error) : ZANE_FILE_OK;
}

/* `rename`: the file or directory at `from` moved to `to`, replacing a
   file there. */
static int64_t zane_file_rename_now(const zane_text *from, const zane_text *to) {
	zane_path_char *f = zane_file_path(from);
	zane_path_char *t = zane_file_path(to);
	int64_t code = ZANE_FILE_OK;
	if (!f || !t) code = ZANE_FILE_FAILED;
#ifdef _WIN32
	else if (!MoveFileExW(f, t, MOVEFILE_REPLACE_EXISTING)) code = zane_file_win_code(GetLastError());
#else
	else if (rename(f, t) != 0) code = zane_file_code(errno);
#endif
	free(f);
	free(t);
	return code;
}

/* The names a directory listing gathers before it makes its list. */
typedef struct {
	char *bytes;
	int64_t length;
} zane_name;

typedef struct {
	zane_name *names;
	int64_t count, room;
} zane_names;

static void zane_names_add(zane_names *n, const char *name, int64_t length) {
	if (n->count == n->room) {
		n->room = n->room ? n->room * 2 : 16;
		n->names = realloc(n->names, (size_t)n->room * sizeof *n->names);
		if (!n->names) zane_broken("listing a directory");
	}
	char *copy = malloc((size_t)length + 1);
	if (!copy) zane_broken("listing a directory");
	memcpy(copy, name, (size_t)length);
	n->names[n->count++] = (zane_name){ copy, length };
}

static void zane_names_free(zane_names *n) {
	for (int64_t i = 0; i < n->count; i++) free(n->names[i].bytes);
	free(n->names);
}

/* Bytewise order, a shorter name first where one starts the other. */
static int zane_names_order(const void *a, const void *b) {
	const zane_name *x = a, *y = b;
	int c = memcmp(x->bytes, y->bytes, (size_t)(x->length < y->length ? x->length : y->length));
	return c ? c : (x->length > y->length) - (x->length < y->length);
}

/* `listDirectory`: the names in the directory, without `.` and `..`, in
   bytewise order, so a listing is the same on every system and in every
   run. Each name is UTF-8 where the system names files in UTF-16. */
static void zane_dir_list_now(zane_list *out, const zane_text *path, int64_t *status) {
	*out = ZL_MAKE(NULL, 0, 0);
	zane_names n = { NULL, 0, 0 };
#ifdef _WIN32
	zane_text pattern_text;
	int64_t length = path->length;
	/* An empty path names no directory, as on other systems, rather than
	   the pattern `*`, which lists the current directory. */
	if (length <= 0) {
		*status = ZANE_FILE_NOT_FOUND;
		return;
	}
	char *pattern = malloc((size_t)length + 3);
	if (!pattern) zane_broken("listing a directory");
	memcpy(pattern, path->bytes, (size_t)length);
	if (length && pattern[length - 1] != '/' && pattern[length - 1] != '\\') pattern[length++] = '/';
	pattern[length++] = '*';
	pattern_text = (zane_text){ pattern, length, 0 };
	wchar_t *p = zane_file_path(&pattern_text);
	free(pattern);
	if (!p) {
		*status = ZANE_FILE_FAILED;
		return;
	}
	WIN32_FIND_DATAW found;
	HANDLE h = FindFirstFileW(p, &found);
	free(p);
	if (h == INVALID_HANDLE_VALUE) {
		DWORD error = GetLastError();
		/* An empty directory has no entry at all, not even `.`. */
		if (error != ERROR_FILE_NOT_FOUND) {
			*status = error == ERROR_DIRECTORY || error == ERROR_INVALID_NAME ? ZANE_FILE_WRONG_KIND
			                                                                   : zane_file_win_code(error);
			return;
		}
	} else {
		do {
			const wchar_t *w = found.cFileName;
			if (w[0] == L'.' && (w[1] == 0 || (w[1] == L'.' && w[2] == 0))) continue;
			int size = WideCharToMultiByte(CP_UTF8, 0, w, -1, NULL, 0, NULL, NULL);
			char *name = malloc(size > 0 ? (size_t)size : 1);
			if (!name || size <= 0 || !WideCharToMultiByte(CP_UTF8, 0, w, -1, name, size, NULL, NULL))
				zane_broken("listing a directory");
			zane_names_add(&n, name, (int64_t)size - 1);
			free(name);
		} while (FindNextFileW(h, &found));
		DWORD error = GetLastError();
		FindClose(h);
		if (error != ERROR_NO_MORE_FILES) {
			zane_names_free(&n);
			*status = zane_file_win_code(error);
			return;
		}
	}
#else
	char *p = zane_file_path(path);
	if (!p) {
		*status = ZANE_FILE_FAILED;
		return;
	}
	errno = 0;
	DIR *d = opendir(p);
	free(p);
	if (!d) {
		*status = zane_file_code(errno);
		return;
	}
	/* `readdir` gives NULL both at the end and on a failure, which sets
	   errno. */
	struct dirent *e;
	for (;;) {
		errno = 0;
		e = readdir(d);
		if (!e) break;
		const char *name = e->d_name;
		if (name[0] == '.' && (name[1] == 0 || (name[1] == '.' && name[2] == 0))) continue;
		zane_names_add(&n, name, (int64_t)strlen(name));
	}
	int error = errno;
	closedir(d);
	if (error) {
		zane_names_free(&n);
		*status = zane_file_code(error);
		return;
	}
#endif
	/* A directory's names come in no order the program can rely on. */
	if (n.count) {
		qsort(n.names, (size_t)n.count, sizeof *n.names, zane_names_order);
		int64_t stride = (int64_t)sizeof(zane_text);
		int64_t room = 128;
		while (room < n.count * stride) room *= 2;
		int64_t units = room / zl_unit(stride);
		zane_text *items = (zane_text *)zane_alloc(zane_files_here(), zl_block_bytes(units, stride), ZANE_LIST_ALIGN);
		for (int64_t i = 0; i < n.count; i++) {
			items[i] = zane_files_text(n.names[i].bytes, n.names[i].length);
			free(n.names[i].bytes);
		}
		*out = ZL_MAKE((char *)items, n.count, units);
	}
	free(n.names);
	*status = ZANE_FILE_OK;
}

/* The filesystem is one state (effects.md §6.7), so each of its functions
   is one access to it (access.c): a write runs alone, and reads run
   together. */
#define ZANE_FILES_ACCESS(write, call) \
	do { \
		zane_access access; \
		int made = zane_files_begin(&access, write); \
		call; \
		if (made) zane_access_end(&access); \
	} while (0)

void zane_file_read(zane_text *out, const zane_text *path, int64_t *status) {
	ZANE_FILES_ACCESS(0, zane_file_read_now(out, path, status));
}

int64_t zane_file_write(const zane_text *path, const zane_text *bytes, int64_t append) {
	int64_t code;
	ZANE_FILES_ACCESS(1, code = zane_file_write_now(path, bytes, append));
	return code;
}

int64_t zane_file_kind(const zane_text *path) {
	int64_t kind;
	ZANE_FILES_ACCESS(0, kind = zane_file_kind_now(path));
	return kind;
}

int64_t zane_file_remove(const zane_text *path, int64_t directory) {
	int64_t code;
	ZANE_FILES_ACCESS(1, code = zane_file_remove_now(path, directory));
	return code;
}

int64_t zane_dir_make(const zane_text *path) {
	int64_t code;
	ZANE_FILES_ACCESS(1, code = zane_dir_make_now(path));
	return code;
}

int64_t zane_file_rename(const zane_text *from, const zane_text *to) {
	int64_t code;
	ZANE_FILES_ACCESS(1, code = zane_file_rename_now(from, to));
	return code;
}

void zane_dir_list(zane_list *out, const zane_text *path, int64_t *status) {
	ZANE_FILES_ACCESS(0, zane_dir_list_now(out, path, status));
}
