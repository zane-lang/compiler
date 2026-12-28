"""GPU kernels (docs/experiments/gpu-kernels). A build writes a kernel's shader
into the program, and the program stops at bytes that hold no value. No test
here needs a GPU, because none runs a shader."""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())
FIXTURE = Path(__file__).resolve().parent / "fixtures/kernels"
BUILDS = {"plain": [], "optimized": ["--optimize"]}
INVALID = "the bytes hold no value of the type\n"
SHORT = "index out of range\n"
# For each value the fixture reads, the output for a byte of 0, 1 and 9, or the
# message the program stops with.
READ = {
    "an enum": ("1", ["1", "2", INVALID]),
    "a variant's tag": ("2", ["0", "0", INVALID]),
    "an array of enums": ("3", ["2", "2", INVALID]),
    "a Bool": ("4", ["0", "1", INVALID]),
    "one byte of a wide enum": ("5", [SHORT, SHORT, SHORT]),
    "values without bytes": ("6", ["2", "2", "2"]),
    "a list's count": ("7", ["0", "1", INVALID]),
}
# An exported verb whose parameter reaches a kernel, in an object of its own.
LIBRARY = """package library;

type Slot = struct { at @primitives$I64; }
implicit Slot(at @primitives$I64) => init{ at; }
@primitives$String shader(make [@primitives$I64|Slot]) => @primitives$String.kernel(make);
"""
# A library with a kernel of its own function, and a generic verb whose parameter
# reaches a kernel, which each object that calls it makes again.
SHARED = """package shared;

type Slot = struct { at @primitives$I64; }
implicit Slot(at @primitives$I64) => init{ at; }
@primitives$String own() => @primitives$String.kernel(@primitives$I64(slot Slot) => slot.at);
@primitives$String shader(like S Type, make [R Type|Slot, S]) => @primitives$String.kernel(make);
"""
USER = """package user;

import shared$;

type Pair = struct { left @primitives$F32; right @primitives$F32; }
Pair(left @primitives$F32, right @primitives$F32) => init{ left; right; }

Unit main(console @capabilities$Console) {
	pair Pair(@primitives$F32(1.0), @primitives$F32(2.0));
	console!@capabilities$print(own());
	console!@capabilities$print(shader(pair, @primitives$F32(slot Slot, pair Pair) => pair.right));
	return Unit();
}
alias Unit = @primitives$Unit;
"""
STAMP = "v1.0%0123456789abcdef%"
# Values of each layout with a byte that holds no part of the value. For each,
# the program stores a large value in a list and overwrites it with a small
# value. It prints "same" when the small value's bytes do not depend on which
# large value was there before. `Many` has more cases than a byte has values.
CLEARED = """package cleared;

alias I64 = @primitives$I64;
alias Bool = @primitives$Bool;
alias String = @primitives$String;
alias Unit = @primitives$Unit;
alias Six = @primitives$Array[I64, 6];

type Shape = variant { small I64; large Six; none Unit; }
type Marked = struct { items Six; on Bool; }
Marked(items Six, on Bool) => init{ items; on; }
type Maybe = variant { none Unit; some Marked; }
type Nested = struct { on Bool; shapes @primitives$Array[Shape, 2]; }
Nested(on Bool, shapes @primitives$Array[Shape, 2]) => init{ on; shapes; }
type Holder = struct { shape Shape; list @primitives$List[Shape]; }
Holder(shape Shape, list @primitives$List[Shape]) => init{ shape; list; }
type Many = variant { %s large Six; }

Six six(n I64) => @primitives$Array([n, n, n, n, n, n]);

@primitives$List[T] overwritten(before T Type, after T) {
	list @primitives$List[T] = @primitives$List(T);
	list!push(before);
	list[I64(1)] = after;
	return list;
}
String shown(same Bool) {
	text String("differs ");
	@controlflow$branch(same, { text = String("same "); });
	return text;
}
String compared(one T Type, other T, small T) =>
	shown(@operators$equal(@primitives$toBytes(overwritten(one, small)), @primitives$toBytes(overwritten(other, small))));
Holder holder(n I64) => Holder(overwritten(Shape.large(six(n)), Shape.none(Unit()))[I64(1)], overwritten(Shape.large(six(n)), Shape.small(I64(1))));

Unit main(console @capabilities$Console) {
	a I64(6148914691236517205);
	b I64(2459565876494606882);
	yes Bool = @operators$equal(a, a);
	console!print(compared(Shape.large(six(a)), Shape.large(six(b)), Shape.small(I64(1))));
	console!print(compared(Shape.large(six(a)), Shape.large(six(b)), Shape.none(Unit())));
	console!print(compared(Maybe.some(Marked(six(a), yes)), Maybe.some(Marked(six(b), yes)), Maybe.none(Unit())));
	console!print(compared(
		Nested(yes, @primitives$Array([Shape.large(six(a)), Shape.large(six(a))])),
		Nested(yes, @primitives$Array([Shape.large(six(b)), Shape.large(six(b))])),
		Nested(yes, @primitives$Array([Shape.small(I64(1)), Shape.none(Unit())]))));
	console!print(compared(Many.large(six(a)), Many.large(six(b)), Many.c7(I64(1))));
	console!print(shown(@operators$equal(@primitives$toBytes(holder(a)), @primitives$toBytes(holder(b)))));
	return Unit();
}
""" % " ".join(f"c{i} I64;" for i in range(300))


def build(exe, *flags):
    return compiled("--build", str(exe), *flags, "--package", str(FIXTURE))


def compiled(*args):
    command = [ZANEC, *args]
    return subprocess.run(command, capture_output=True, text=True, encoding="utf-8", timeout=300)


def run(exe, check, *args):
    return subprocess.run([str(exe), *args], capture_output=True, text=True, encoding="utf-8", timeout=60,
                          env={**os.environ, "ZANE_CHECK": check})


class KernelTests(unittest.TestCase):
    def test_a_library_exports_no_verb_that_makes_a_kernel(self):
        with tempfile.TemporaryDirectory() as out:
            library = Path(out) / "library"
            library.mkdir()
            (library / "main.zn").write_text(LIBRARY, encoding="utf-8")
            result = compiled("--no-root", "--object", str(Path(out) / "library.o"), "--package", str(library))
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("build its package together with the program that calls it", result.stderr)

    def test_a_program_and_a_library_in_objects_of_their_own(self):
        with tempfile.TemporaryDirectory() as out:
            for package, text in (("shared", SHARED), ("user", USER)):
                (Path(out) / package).mkdir()
                (Path(out) / package / "main.zn").write_text(text, encoding="utf-8")
            library = ["--package", f"{STAMP}shared={Path(out) / 'shared'}"]
            for name, flags in BUILDS.items():
                with self.subTest(build=name):
                    obj, exe = Path(out) / f"shared.{name}.o", Path(out) / f"user.{name}"
                    result = compiled("--no-root", "--object", str(obj), *flags, *library)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    result = compiled("--build", str(exe), *flags, "--link", str(obj),
                                      "--package", str(Path(out) / "user"), *library)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    result = run(exe, "1")
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertIn("// zane kernel stride=8 each=0 inputs=0 float64=0\n", result.stdout)
                    self.assertIn("// zane kernel stride=4 each=0 inputs=1 float64=0\n", result.stdout)

    def test_bytes_beside_a_value_are_zero(self):
        with tempfile.TemporaryDirectory() as out:
            package = Path(out) / "cleared"
            package.mkdir()
            (package / "main.zn").write_text(CLEARED, encoding="utf-8")
            for name, flags in BUILDS.items():
                with self.subTest(build=name):
                    exe = Path(out) / f"cleared.{name}"
                    result = compiled("--build", str(exe), *flags, "--package", str(package))
                    self.assertEqual(result.returncode, 0, result.stderr)
                    result = run(exe, "1")
                    self.assertEqual((result.returncode, result.stdout), (0, "same " * 6), result.stderr)

    def test_the_program(self):
        with tempfile.TemporaryDirectory() as out:
            for name, flags in BUILDS.items():
                exe = Path(out) / f"kernels.{name}"
                result = build(exe, *flags)
                self.assertEqual(result.returncode, 0, result.stderr)
                for check in ("1", "0"):
                    with self.subTest(build=name, check=check):
                        self.shader(exe, check)
                        self.bytes(exe, check)

    def shader(self, exe, check):
        result = run(exe, check)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(result.stdout.startswith("// zane kernel stride=8 each=0 inputs=1 float64=0\n"), result.stdout)
        self.assertIn("@compute", result.stdout)

    def bytes(self, exe, check):
        for value, (number, outputs) in READ.items():
            for byte, output in zip(("0", "1", "9"), outputs):
                with self.subTest(value=value, byte=byte):
                    result = run(exe, check, number, byte)
                    if output in (INVALID, SHORT):
                        self.assertEqual((result.returncode, result.stderr), (1, output))
                    else:
                        self.assertEqual((result.returncode, result.stdout), (0, output), result.stderr)


if __name__ == "__main__":
    unittest.main()
