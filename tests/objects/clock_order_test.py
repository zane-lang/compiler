"""An optimized build keeps the work a program times between the two clock
readings around it (spec effects.md §6.6): no work is moved across a
reading. The compiler adds no barrier of its own, so this test holds LLVM's
optimizations to the rule. Each program times a loop no optimization can
compute in closed form, once and inside an outer loop, and the optimized IR
of `main`, followed branch by branch, must run a loop between every reading
and the next."""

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
LABEL = re.compile(r'^("[^"]+"|[\w.$%-]+):')
TARGET = re.compile(r'label %("[^"]+"|[\w.$%-]+)')


def main_blocks(ir):
    """The blocks of `zane_main`'s definition in `ir`, in order, each as its
    label and its lines."""
    lines = ir.splitlines()
    start = next(i for i, line in enumerate(lines) if line.startswith("define") and "@zane_main(" in line)
    blocks = [("entry", [])]
    for line in lines[start + 1:]:
        if line == "}":
            break
        label = LABEL.match(line)
        if label and label.group(1) == "entry" and not blocks[0][1]:
            continue
        if label:
            blocks.append((label.group(1), []))
        elif line.strip():
            blocks[-1][1].append(line)
    return blocks


def successors(lines):
    """The blocks a block whose lines are `lines` branches to."""
    return [target for line in lines for target in TARGET.findall(line)]


def reached(graph, starts, stops):
    """The blocks reached from `starts` along branches without entering a
    block of `stops`, and the blocks of `stops` reached."""
    seen, met, todo = set(), set(), list(starts)
    while todo:
        block = todo.pop()
        if block in stops:
            met.add(block)
        elif block not in seen:
            seen.add(block)
            todo.extend(graph[block])
    return seen, met


def work_between_readings(blocks):
    """Problems with the work between `main`'s readings, an empty list when
    every reading is followed, on every path, by a loop and then the next
    reading, and that loop runs after no other reading."""
    graph = {label: successors(lines) for label, lines in blocks}
    readings = [label for label, lines in blocks if any(READING.search(line) for line in lines)]
    stops = set(readings)
    problems = []
    if len(readings) < 2 or len(readings) % 2:
        return [f"readings in {readings} do not pair up"]
    if any(sum(bool(READING.search(line)) for line in lines) > 1 for _, lines in blocks):
        return ["two readings in one block have no loop between them"]
    for first, second in zip(readings[::2], readings[1::2]):
        between, met = reached(graph, graph[first], stops)
        loop = {b for b in between if b in reached(graph, graph[b], stops)[0]}
        after, _ = reached(graph, graph[second], stops)
        if met != {second}:
            problems.append(f"after {first} the next reading is {sorted(met)}, not {second}")
        elif not loop:
            problems.append(f"no loop runs between {first} and {second}")
        elif loop & after:
            problems.append(f"the loop between {first} and {second} also runs after {second}")
    return problems


# Hand-written `main`s for the check itself. In both, the loop's blocks sit
# between the readings in the text; in MOVED the branches run it only after
# the second reading, which a check of the text's order would miss.
KEPT = """\
define void @zane_main() {
entry:
  %a = call i64 @zane_monotonic_ns()
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %j = add i64 %i, 1
  %done = icmp eq i64 %j, 100
  br i1 %done, label %end, label %loop
end:
  %b = call i64 @zane_monotonic_ns()
  ret void
}
"""

MOVED = """\
define void @zane_main() {
entry:
  %a = call i64 @zane_monotonic_ns()
  br label %end
loop:
  %i = phi i64 [ 0, %end ], [ %j, %loop ]
  %j = add i64 %i, 1
  %done = icmp eq i64 %j, 100
  br i1 %done, label %exit, label %loop
end:
  %b = call i64 @zane_monotonic_ns()
  br label %loop
exit:
  ret void
}
"""


class CheckTests(unittest.TestCase):
    def test_a_loop_run_between_the_readings_passes(self):
        self.assertEqual(work_between_readings(main_blocks(KEPT)), [])

    def test_a_loop_placed_between_but_run_after_the_readings_fails(self):
        self.assertNotEqual(work_between_readings(main_blocks(MOVED)), [])


class ClockOrderTests(unittest.TestCase):
    def ir(self, body):
        with tempfile.TemporaryDirectory() as directory:
            package = Path(directory) / "timed"
            package.mkdir()
            (package / "main.zn").write_text(PROGRAM.format(body=body), encoding="utf-8")
            try:
                result = subprocess.run(
                    [ZANEC, "--target", "x86_64-unknown-linux-gnu", "--ll", "--optimize", "--package", package],
                    capture_output=True, text=True, encoding="utf-8", timeout=300)
            except subprocess.TimeoutExpired as e:
                raise AssertionError(f"zanec timed out\nstdout:\n{e.stdout}\nstderr:\n{e.stderr}") from e
        self.assertEqual(result.returncode, 0, result.stderr)
        return main_blocks(result.stdout)

    def assert_work_between_readings(self, blocks):
        self.assertEqual(work_between_readings(blocks), [])

    def test_the_timed_work_stays_between_its_readings(self):
        self.assert_work_between_readings(self.ir(TIMED))

    def test_work_timed_in_a_loop_stays_between_each_pair_of_readings(self):
        self.assert_work_between_readings(self.ir(REPEATED))


if __name__ == "__main__":
    unittest.main()
