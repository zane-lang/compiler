"""Time gravity.c at each lane count and target: `python3 measure.py [CLANG]`.

Every variant runs once per round, in a new order each round, and the table
gives the median and quartiles of the rounds. Every checksum must match.
"""
import random, statistics, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).parent
CLANG = sys.argv[1] if len(sys.argv) > 1 else "clang"
ROUNDS, STEPS = 15, "10"
# "llvm" is the scalar source, whose inner loop LLVM's own vectorizer widens
# once it may keep the additions in order.
FLAGS = {False: [], True: ["-DORDERED"], "llvm": ["-mllvm", "-force-ordered-reductions=true"]}
OVER = {False: "elements", True: "inner loop, ordered adds, by hand", "llvm": "inner loop, ordered adds, by LLVM"}
TARGETS = {"x86-64": [1, 2, 4], "x86-64-v3": [1, 2, 4, 8], "x86-64-v4": [1, 2, 4, 8]}

with tempfile.TemporaryDirectory() as tmp:
    programs = {}
    for march, widths in TARGETS.items():
        for w in widths:
            for ordered in [False, True] if w > 1 else [False, "llvm"]:
                out = Path(tmp) / f"{march}-{w}-{ordered}"
                subprocess.run(
                    [CLANG, "-O2", f"-march={march}", "-mprefer-vector-width=512", "-ffp-contract=off", "-Wno-psabi", f"-DW={w}",
                     *FLAGS[ordered], str(HERE / "gravity.c"), "-o", str(out), "-lm"],
                    check=True)
                programs[march, w, ordered] = out
    times, sums = {k: [] for k in programs}, set()
    for _ in range(ROUNDS):
        for key in random.sample(list(programs), len(programs)):
            run = subprocess.run([programs[key], STEPS], check=True, capture_output=True, text=True)
            sums.add(run.stdout)
            times[key].append(float(run.stderr))
assert len(sums) == 1, sums
print("checksum, the same for every variant:", *sums, end="")
base = statistics.median(times["x86-64", 1, False])
print("| target | lanes | lanes over | ms per step | quartiles | against scalar x86-64 |\n| --- | ---: | --- | ---: | --- | ---: |")
for (march, w, ordered), ts in times.items():
    q = [t * 1000 / int(STEPS) for t in statistics.quantiles(ts, n=4)]
    over = "none (scalar)" if w == 1 and not ordered else OVER[ordered]
    lanes = "LLVM's choice" if ordered == "llvm" else w
    print(f"| {march} | {lanes} | {over} | {q[1]:.2f} | {q[0]:.2f}-{q[2]:.2f} | {base / statistics.median(ts):.2f}x |")
