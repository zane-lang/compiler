"""A build links one copy of each instance of a parameterized package
(packages.md §2.6): each object that needs the instance emits it under one
name, and the linker keeps one of the copies. The name carries the stamp of
the parameterized package and of each package that an argument names
(dependencies.md §6.1), so an instance at a type of the library being built
has the `!` placeholder within its brackets, which fetching rewrites."""

from collections import Counter
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())
FIXTURE = Path(__file__).resolve().parent / "fixtures/instances"
TONE = "v1.0%0123456789abcdef%"
RACK = "v2.0%fedcba9876543210%"
MIXER = "v3.0%00112233445566ff%"
TARGET = "x86_64-unknown-linux-gnu"
BUILD_TIMEOUT = 300


def run(*args):
    result = subprocess.run([str(a) for a in args], capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
    if result.returncode:
        raise AssertionError(f"{args}\n{result.stdout}{result.stderr}")
    return result.stdout


def packages(*names):
    return [arg for name in names for arg in ("--package", FIXTURE / name)]


def stamps(**given):
    return [arg for name, stamp in given.items() for arg in ("--stamp", f"{name}={stamp}")]


def symbols(path):
    """The type letter and the name of each symbol that the ELF file at `path` defines."""
    return [tuple(line.split(" ", 2)[1:]) for line in run("llvm-nm", "--defined-only", path).splitlines()]


class Instances(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.work = Path(directory.name)

    def library(self, output, given, *names, flags=()):
        run(ZANEC, *flags, "--no-root", *stamps(**given), "--object", output, *packages(*names))
        return output

    def test_an_argument_carries_its_own_prefix(self):
        """`mixer` is the library being built, and `tone` and `rack` are dependencies."""
        output = self.library(self.work / "mixer.o", {"tone": TONE, "rack": RACK}, "mixer", "tone", "rack", flags=("--target", TARGET))
        defined = symbols(output)
        for argument in (f"{TONE}tone$Tone", "!mixer$Knob"):
            instance = f"{RACK}rack[{argument}, 2]"
            for letter, member in (("W", "doubled"), ("W", "shelf"), ("V", "shelf.state"), ("V", "shelf.value")):
                with self.subTest(instance=instance, member=member):
                    self.assertIn((letter, f"{instance}${member}"), defined)

    def test_a_library_that_makes_its_own_instance(self):
        """An instance of a package of the library itself is shared too, and its home has the `!`."""
        output = self.library(self.work / "whole.o", {}, "mixer", "tone", "rack", flags=("--target", TARGET))
        self.assertIn(("W", "!rack[!mixer$Knob, 2]$doubled"), symbols(output))
        self.assertIn(("W", "!rack[!tone$Tone, 2]$shelf"), symbols(output))

    def test_a_program_links_one_copy(self):
        """`mixer`'s object and the program's own each hold both instances."""
        for optimize in ([], ["--optimize"]):
            with self.subTest(optimize=optimize):
                tone = self.library(self.work / "tone.o", {"tone": TONE}, "tone", flags=optimize)
                rack = self.library(self.work / "rack.o", {"rack": RACK}, "rack", flags=optimize)
                built = self.library(self.work / "mixer.o", {"tone": TONE, "rack": RACK}, "mixer", "tone", "rack", flags=optimize)
                mixer = self.work / "mixer.stamped.o"
                run(ZANEC, "--rewrite", MIXER, built, mixer)
                program = self.work / "player.exe"
                run(ZANEC, *optimize, "--build", program, "--link", tone, "--link", rack, "--link", mixer,
                    *stamps(tone=TONE, rack=RACK, mixer=MIXER), *packages("player", "mixer", "tone", "rack"))
                self.assertEqual(run(program), "mixed\nturned\n32\n")
                if sys.platform != "linux":
                    continue
                counts = Counter(name for _, name in symbols(program))
                for argument in (f"{TONE}tone$Tone", f"{MIXER}mixer$Knob"):
                    # An optimized build inlines the functions, and keeps the
                    # constant's variables.
                    members = ["shelf.state", "shelf.value"] + ([] if optimize else ["doubled", "shelf"])
                    for member in members:
                        self.assertEqual(counts[f"{RACK}rack[{argument}, 2]${member}"], 1, member)


if __name__ == "__main__":
    unittest.main()
