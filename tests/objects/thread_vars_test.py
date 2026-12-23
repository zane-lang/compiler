"""The per-thread variables of a plugin's dynamic library
(docs/design/ffi.md ffi-F21): many different libraries load into one
process, and each thread of it has its own variables of each library.
"""

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
import unittest

ZANEC = pathlib.Path(sys.argv.pop(1)).resolve()

# See optimization_test.py: a first build compiles its runtime.
BUILD_TIMEOUT = 300

# More libraries than the reserve holds that the libraries of a process share
# on Linux: four plugins that draw with tessera filled it.
COPIES = 40

# A library built into an object of its own, which makes a list in its
# scope's region and reads the runtime's per-thread variables for it.
LISTS = """package lists;

alias I64 = @primitives$I64;

I64 twice(x I64) {
	list @primitives$List[I64] = @primitives$List([x, x]);
	return @operators$add(list[I64(1)], list[I64(2)]);
}
"""

PLUGIN = """package plug;

import lists;

alias I64 = @primitives$I64;

I64 counted() foreign "plug_counted";
I64 assembled(x I64) foreign "plug_assembled";

step I64(x I64) => @operators$add(@operators$add(lists$twice(x), counted()), assembled(x)) export "plug_step";
"""

HEADER = """#include <zane_ffi.h>

int64_t plug_counted(void);
int64_t plug_assembled(int64_t x);
"""

# How often the calling thread called it before: 100 for each time.
COUNTED = """#include "api.h"

static _Thread_local int64_t calls;

int64_t plug_counted(void) { return 100 * calls++; }
"""

# A source holding assembly is an object that the C compiler makes itself.
ASSEMBLED = """#include "api.h"

static _Thread_local int64_t seven = 7;

int64_t plug_assembled(int64_t x) {
	__asm__ volatile("" : "+r"(x), "+m"(seven));
	return x - x + seven++;
}
"""

# Loads each library it is given, and calls each one three times on the
# process's thread and on one of its own. A thread's first call of a library
# finds the library's variables as they start.
HOST = """import ctypes, sys, threading
steps = [ctypes.CDLL(path).plug_step for path in sys.argv[1:]]
for step in steps:
    step.argtypes, step.restype = [ctypes.c_int64], ctypes.c_int64
def call():
    for time in range(3):
        for i, step in enumerate(steps):
            got, expected = step(i), 2 * i + 100 * time + 7 + time
            if got != expected:
                raise ValueError((i, time, got, expected))
call()
thread = threading.Thread(target=call)
failed = []
threading.excepthook = lambda why: failed.append(why)
thread.start()
thread.join()
print(len(steps) if not failed else failed[0].exc_value)
"""

# A thread that never calls a plugin faults, and the plugins' handlers pass the
# fault on to the host's own. None may allocate on the way: the fault may be
# one inside `malloc`, whose lock the thread then holds.
FAULT = """#include <dlfcn.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

extern void *__libc_malloc(size_t size);
extern void *__libc_calloc(size_t count, size_t size);
static volatile int faulting, allocations;

void *malloc(size_t size) {
	allocations += faulting;
	return __libc_malloc(size);
}

void *calloc(size_t count, size_t size) {
	allocations += faulting;
	return __libc_calloc(count, size);
}

static void crashed(int signal) {
	(void)signal;
	_exit(allocations ? 2 : 0);
}

static void *fault(void *address) {
	faulting = 1;
	*(volatile int *)address = 1;
	return NULL;
}

int main(int argc, char **argv) {
	signal(SIGSEGV, crashed);
	for (int i = 1; i < argc; i++) {
		if (dlopen(argv[i], RTLD_NOW)) continue;
		fprintf(stderr, "%s\\n", dlerror());
		return 3;
	}
	pthread_t thread;
	pthread_create(&thread, NULL, fault, (void *)16);
	pthread_join(thread, NULL);
	return 4;
}
"""


def run(*args, check=None):
    environment = os.environ if check is None else {**os.environ, "ZANE_CHECK": check}
    result = subprocess.run([str(a) for a in args], capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT,
                            env=environment)
    if result.returncode:
        raise AssertionError(f"{args}\n{result.stdout}{result.stderr}")
    return result.stdout


class ThreadVariableTests(unittest.TestCase):
    def test_many_plugins_load_into_one_process(self):
        with tempfile.TemporaryDirectory() as directory:
            out = pathlib.Path(directory)
            for name, source in [("lists/lists.zn", LISTS), ("plug/plug.zn", PLUGIN), ("plug/api.h", HEADER),
                                 ("plug/counted.c", COUNTED), ("plug/assembled.c", ASSEMBLED)]:
                (out / name).parent.mkdir(exist_ok=True)
                (out / name).write_text(source, encoding="utf-8")
            for mode, optimize in [("plain", []), ("optimized", ["--optimize"])]:
                with self.subTest(mode=mode):
                    lists = f"lists={out / 'lists'}"
                    code, library = out / f"{mode}.o", out / f"{mode}.dll"
                    run(ZANEC, "--no-root", "--object", code, "--for-library", *optimize, "--package", lists)
                    run(ZANEC, "--library", library, *optimize, "--root", "--package", f"plug={out / 'plug'}",
                        "--package", lists, "--import", "plug:lists=lists", "--link", code)
                    if sys.platform == "linux":
                        self.assertNotIn("STATIC_TLS", run("llvm-readelf", "--dynamic", library))
                    copies = [out / f"{mode}{i}.dll" for i in range(COPIES)]
                    for copy in copies:
                        shutil.copyfile(library, copy)
                    for check in "1", "0":
                        self.assertEqual(run(sys.executable, "-c", HOST, *copies, check=check), f"{COPIES}\n")
                    if sys.platform == "linux":
                        (out / "fault.c").write_text(FAULT, encoding="utf-8")
                        cc = os.environ.get("ZANE_CC") or "clang"
                        run(cc, "-rdynamic", "-o", out / "fault", out / "fault.c", "-ldl", "-lpthread")
                        run(out / "fault", *copies)


if __name__ == "__main__":
    unittest.main()
