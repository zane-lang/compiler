"""An optimized build keeps the work a program times between the two clock
readings around it (spec effects.md §6.6): no work is moved across a
reading. The compiler adds no barrier of its own, so this test holds LLVM's
optimizations to the rule. Each program times a loop no optimization can
compute in closed form, once and inside an outer loop, and the optimized IR
of `main` must hold a loop between every reading and the next."""

from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())

# `{body}` is `main`'s timing code; `n` comes from the arguments, so no build
# knows it.
PROGRAM = """\
package timed;

alias Int = @primitives$I64;
alias Unit = @primitives$Unit;
alias String = @primitives$String;

Int mix(n Int) {{
	x Int(1);
	@controlflow$repeat(n, {{
		x = @operators$add(@operators$multiply(x, Int(6364136223846793005)), Int(1442695040888963407));
	}});
	return x;
}}

Unit main(console @capabilities$Console, clock @capabilities$Clock, arguments @capabilities$Arguments) {{
	n Int = @operators$multiply(arguments:arguments():size(), Int(1000));
{body}
	return Unit();
}}
"""

TIMED = """\
	start Int = clock:monotonicNanoseconds();
	total Int = mix(n);
	end Int = clock:monotonicNanoseconds();
	console!print(String(@operators$add(@operators$negate(start), end)));
	console!print(String(total));"""

REPEATED = """\
	@controlflow$repeat(Int(3), {
		start Int = clock:monotonicNanoseconds();
		total Int = mix(n);
		end Int = clock:monotonicNanoseconds();
		console!print(String(@operators$add(@operators$negate(start), end)));
		console!print(String(total));
	});"""

# A reading as the IR spells it: the runtime's call, or the system call it
# inlines to.
READING = re.compile(r"call [^@]*@(zane_monotonic_ns|clock_gettime)\(")
LABEL = re.compile(r"^(\"[^\"]+\"|[\w.$%]+):")
BRANCH = re.compile(r"label %(\"[^\"]+\"|[\w.$%]+)")


def main_ir(ir):
    """The lines of `zane_main`'s definition in `ir`."""
    lines = ir.splitlines()
    start = next(i for i, line in enumerate(lines) if line.startswith("define") and "@zane_main(" in line)
    end = next(i for i in range(start, len(lines)) if lines[i] == "}")
    return lines[start:end]


def has_loop(lines):
    """Whether `lines` hold a branch back to a block they also hold."""
    seen = set()
    for line in lines:
        label = LABEL.match(line)
        if label:
            seen.add(label.group(1))
        if line.lstrip().startswith("br ") and any(target in seen for target in BRANCH.findall(line)):
            return True
    return False


class ClockOrderTests(unittest.TestCase):
    def ir(self, body):
        with tempfile.TemporaryDirectory() as directory:
            package = Path(directory) / "timed"
            package.mkdir()
            (package / "main.zn").write_text(PROGRAM.format(body=body), encoding="utf-8")
            result = subprocess.run(
                [ZANEC, "--target", "x86_64-unknown-linux-gnu", "--ll", "--optimize", "--package", package],
                capture_output=True, text=True, encoding="utf-8", timeout=300)
        self.assertEqual(result.returncode, 0, result.stderr)
        return main_ir(result.stdout)

    def assert_work_between_readings(self, lines):
        readings = [i for i, line in enumerate(lines) if READING.search(line)]
        self.assertGreaterEqual(len(readings), 2, "no two readings in main")
        self.assertEqual(len(readings) % 2, 0, "readings do not pair up")
        for first, second in zip(readings[::2], readings[1::2]):
            self.assertTrue(has_loop(lines[first:second]), f"no loop between the readings at lines {first} and {second}")

    def test_the_timed_work_stays_between_its_readings(self):
        self.assert_work_between_readings(self.ir(TIMED))

    def test_work_timed_in_a_loop_stays_between_each_pair_of_readings(self):
        self.assert_work_between_readings(self.ir(REPEATED))


if __name__ == "__main__":
    unittest.main()
