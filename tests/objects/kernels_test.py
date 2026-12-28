"""The GPU experiment (docs/experiments/gpu-kernels), whose switch `ZANE_GPU`
is off by default. A build with the switch on writes a kernel's shader into the
program and stops at bytes that hold no value. No test here needs a GPU,
because none runs a shader."""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())
FIXTURE = Path(__file__).resolve().parent / "fixtures/kernels"
BUILDS = {"plain": [], "optimized": ["--optimize"]}
STOPPED = "the bytes hold no value of the type\n"
# For each value the fixture reads, the output for a first byte of 0, 1 and 9.
# None is a stop.
READ = {
    "an enum": ("1", ["1", "2", None]),
    "a variant's tag": ("2", ["0", "0", None]),
    "an array of enums": ("3", ["2", "2", None]),
    "a Bool": ("4", ["0", "1", None]),
}


def build(exe, *flags, switch):
    command = [ZANEC, "--build", str(exe), *flags, "--package", str(FIXTURE)]
    return subprocess.run(command, capture_output=True, text=True, encoding="utf-8", timeout=300, env={**os.environ, "ZANE_GPU": switch})


def run(exe, check, *args):
    return subprocess.run([str(exe), *args], capture_output=True, text=True, encoding="utf-8", timeout=60,
                          env={**os.environ, "ZANE_CHECK": check})


class KernelTests(unittest.TestCase):
    def test_the_switch_is_needed(self):
        with tempfile.TemporaryDirectory() as out:
            result = build(Path(out) / "kernels", switch="0")
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("kernel", result.stderr)

    def test_a_build_with_the_switch(self):
        with tempfile.TemporaryDirectory() as out:
            for name, flags in BUILDS.items():
                exe = Path(out) / f"kernels.{name}"
                result = build(exe, *flags, switch="1")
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
                    if output is None:
                        self.assertEqual((result.returncode, result.stderr), (1, STOPPED))
                    else:
                        self.assertEqual((result.returncode, result.stdout), (0, output), result.stderr)


if __name__ == "__main__":
    unittest.main()
