"""The per-thread variables of a plugin's dynamic library
(docs/design/ffi.md ffi-F21): many different libraries load into one
process, and each thread of it has its own variables of each library.
"""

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
            assert step(i) == 2 * i + 100 * time + 7 + time, (i, time)
call()
thread = threading.Thread(target=call)
failed = []
threading.excepthook = lambda why: failed.append(why)
thread.start()
thread.join()
print(len(steps) if not failed else failed[0].exc_value)
"""


def run(*args):
    result = subprocess.run([str(a) for a in args], capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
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
                    self.assertEqual(run(sys.executable, "-c", HOST, *copies), f"{COPIES}\n")


if __name__ == "__main__":
    unittest.main()
