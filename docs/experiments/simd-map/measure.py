"""Build and time every Zane variant: `STD=/path/to/std python3 measure.py [run [KERNEL...]|build]`.

`run` prints a run-time table, `build` a table of build times. Run it in the
pixi environment. Variants run once per round in random order; the tables give
the median and quartiles. The checksums of one kernel must all match.
"""
import os, random, statistics, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).parent
BUILD = HERE / "programs" / "build.sh"
# Each kernel: its steps, and its programs. The first is the reference.
KERNELS = {
    "gravity": (10, ["loop", "map"]),
    "gravity-list": (10, ["listLoop", "listMap"]),
    "swing": (150, ["swingLoop", "swingMap"]),
    "pull": (15000, ["pullLoop", "pullEach", "pullMap"]),
    "drift": (80000, ["driftLoop", "driftEach"]),
}
MODES = {
    "plain": {},
    "ordered": {"ZANE_ORDERED_REDUCTIONS": "1"},
    "simd": {"ZANE_SIMD_MAP": "1"},
    "proved": {"ZANE_SIMD_LOOPS": "1"},
}
ROUNDS = 11


def build(program, mode, cpu, out):
    env = {**os.environ, "ZANE_LEND_HELD": "1", **MODES[mode], **({"ZANE_TARGET_CPU": cpu} if cpu != "x86-64" else {})}
    subprocess.run([BUILD, program, out], check=True, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def spread(values, scale):
    low, mid, high = (v * scale for v in statistics.quantiles(values, n=4))
    return mid, f"{low:.3g}-{high:.3g}"


def rounds(keys, once, times=ROUNDS):
    seen = {k: [] for k in keys}
    for _ in range(times):
        for key in random.sample(keys, len(keys)):
            seen[key].append(once(key))
    return seen


def run_times(tmp):
    keys = [(kernel, program, mode, cpu) for kernel, (_, programs) in KERNELS.items() if kernel in (sys.argv[2:] or KERNELS) for program in programs
            for mode in (["plain", "ordered", "proved"] if program.lower().endswith("loop") else ["plain", "simd"])
            for cpu in ["x86-64", "x86-64-v3", "x86-64-v4"]]
    out = {k: Path(tmp) / "-".join(k) for k in keys}
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda k: build(k[1], k[2], k[3], out[k]), keys))
    sums = {}

    def once(key):
        text = subprocess.run([out[key], str(KERNELS[key[0]][0])], check=True, capture_output=True, text=True).stdout.split()
        assert sums.setdefault(key[0], text[0]) == text[0], key
        return int(text[1])

    seen = rounds(keys, once)
    print("| kernel | program | mode | target | us per step | quartiles | against the plain loop, x86-64 |\n| --- | --- | --- | --- | ---: | --- | ---: |")
    for key in keys:
        kernel, program, mode, cpu = key
        steps, programs = KERNELS[kernel]
        mid, around = spread(seen[key], 1e-3 / steps)
        base = statistics.median(seen[kernel, programs[0], "plain", "x86-64"])
        print(f"| {kernel} | {program} | {mode} | {cpu} | {mid:.4g} | {around} | {base / statistics.median(seen[key]):.2f}x |")
    print("\nEvery variant of a kernel printed one checksum.")


def build_times(tmp):
    def once(key):
        start = time.monotonic()
        build(*key, "x86-64", Path(tmp) / "out")
        return time.monotonic() - start

    keys = [("loop", "plain"), ("loop", "ordered"), ("loop", "proved"), ("map", "plain"), ("map", "simd")]
    seen = rounds(keys, once, 5)
    print("| program | mode | build, s | quartiles |\n| --- | --- | ---: | --- |")
    for key in keys:
        mid, around = spread(seen[key], 1)
        print(f"| {key[0]} | {key[1]} | {mid:.3f} | {around} |")


with tempfile.TemporaryDirectory() as tmp:
    {"run": run_times, "build": build_times}[sys.argv[1]](tmp)
