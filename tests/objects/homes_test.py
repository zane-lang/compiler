"""A program links the packages that declare the constructors, associated
functions and matches its calls find through their arguments (types.md §3.11,
generics.md §3.12), built each into an object of its own against only what it
reaches: packages the program never imports, and generic instances, are among
them. The program is tests/ffi's `argumentHomes`, which prints the same built
whole."""

from pathlib import Path
import os
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())
FFI = Path(__file__).resolve().parent.parent / "ffi"
FIXTURE = FFI / "fixtures/argumentHomes"
STAMP = "v1.0%0123456789abcdef%"
TARGET = "x86_64-unknown-linux-gnu"
# What each library package reaches, itself first.
REACHES = {
    "words": ["words"],
    "shapes": ["shapes"],
    "maps": ["maps"],
    "json": ["json", "words"],
    "printing": ["printing", "words"],
    "grid": ["grid", "maps", "shapes"],
    "feed": ["feed", "grid", "json", "maps", "shapes", "words"],
}
BUILD_TIMEOUT = 300


def run(*args, env=None):
    result = subprocess.run([str(a) for a in args], capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT, env=env)
    if result.returncode:
        raise AssertionError(f"{args}\n{result.stdout}{result.stderr}")
    return result.stdout


def packages(names):
    return [arg for name in names for arg in ("--package", FIXTURE / name)]


def stamps(names):
    return [arg for name in names for arg in ("--stamp", f"{name}={STAMP}")]


class ArgumentHomes(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.work = Path(directory.name)

    def test_each_package_built_alone(self):
        expected = (FFI / "golden/argumentHomes.out").read_text()
        for optimize in ([], ["--optimize"]):
            links = []
            for name, reached in REACHES.items():
                output = self.work / f"{name}.o"
                run(ZANEC, *optimize, "--no-root", *stamps(reached), "--object", output, *packages(reached))
                links += ["--link", output]
            program = self.work / "app.exe"
            run(ZANEC, *optimize, *stamps(REACHES), *links, "--build", program, *packages(["app", *REACHES]))
            for check in ("1", "0"):
                with self.subTest(optimize=optimize, check=check):
                    printed = run(program, env={**os.environ, "ZANE_CHECK": check})
                    self.assertEqual(printed, expected)

    def test_one_name_on_two_types(self):
        """`grid` declares `Point.at(Cell)` on `maps$Point` and on `shapes$Point`."""
        output = self.work / "grid.o"
        run(ZANEC, "--target", TARGET, "--no-root", "--object", output, *packages(REACHES["grid"]))
        symbols = [line.split(" ", 2)[2] for line in run("llvm-nm", "--defined-only", output).splitlines()]
        self.assertIn("!grid$maps$Point.at(!grid$Cell)", symbols)
        self.assertIn("!grid$shapes$Point.at(!grid$Cell)", symbols)


if __name__ == "__main__":
    unittest.main()
