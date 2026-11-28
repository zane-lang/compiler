#!/usr/bin/env python3
"""Check the branch predictor of a Valgrind build: VALGRIND, the path of
its `valgrind`, runs check.c under Callgrind, and this script holds what it
counts to the bounds the patched predictor must meet (dev/valgrind/README.md).

    dev/valgrind/check.py VALGRIND

check.c is built with ${CC:-cc}, -O0 and -fno-toplevel-reorder, once for
each amount of padding in PADS. Every count below is a function's own
cost in the program's own object, with N = 100000 passes of its loop:

- `always`, `alternating`, `rival_taken` and `rival_skipped`: at most
  WARM_UP mispredicted branches. Each branch's outcome there follows from
  the 7 outcomes before it, so once each of its counters has seen its
  outcome twice it predicts every pass. A branch meets at most 2^7
  histories, and each counter warms up in at most 2 mispredictions, so a
  branch costs at most 256, and each of these functions has a few
  branches. A predictor that keeps no state per branch and history
  mispredicts tens of thousands: stock Callgrind does so in the rivals,
  whose `if (go)`s it gives one counter.
- `random_bits`: between 45% and 55% of N mispredicted branches, plus
  WARM_UP for the loop's own branch, since the bit it tests is
  pseudo-random.
- `same_target`: N indirect branches, of which exactly 1, the first, is
  mispredicted, since the predictor starts with no target.
- `two_targets`: N indirect branches, every one mispredicted, since the
  predictor's prediction for each branch is the target it jumped to last.
- every build counts the same in the program's own code, whatever its
  padding: moving `high` relative to `low` moves no count.

Prints what each build counted, and exits with 1 on the first expectation
a build misses.
"""

import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
N = 100000
WARM_UP = 1000
PADS = [0, 1, 7, 64, 100, 4093]
COUNTED = ["Ir", "Bc", "Bcm", "Bi", "Bim"]


def costs(profile, own):
    """Each function's own cost in the object *own*, by event, from a
    Callgrind profile. Callgrind names a file, object or function once,
    as `(ID) NAME`, and by `(ID)` after that, on its own line or as a
    call's callee; with --compress-strings=no it writes NAME alone each
    time. The cost line after a `calls=` line is the call's
    inclusive cost, which belongs to the callee."""
    names = {}
    events, sums = [], {}
    obj = fn = None
    inclusive = False
    for line in profile.read_text().splitlines():
        if line.startswith("events:"):
            events = line.split()[1:]
            continue
        key, sep, value = line.partition("=")
        if sep and key in ("ob", "cob", "fn", "cfn"):
            kind = key.lstrip("c")
            if value.startswith("("):
                ident, _, name = value.partition(" ")
            else:
                ident = name = value
            if name:
                names[kind, ident] = name
            if key == "ob":
                obj = names[kind, ident]
            elif key == "fn":
                fn = names[kind, ident]
            continue
        if key == "calls":
            inclusive = True
            continue
        if line[:1].isdigit() or line[:1] in "+-*":
            if inclusive:
                inclusive = False
            elif obj == own:
                counts = sums.setdefault(fn, dict.fromkeys(events, 0))
                for event, count in zip(events, line.split()[1:]):
                    counts[event] += int(count)
    return sums


def measure(valgrind, work, pad):
    exe = work / f"check-{pad}"
    # CC may name a wrapper or carry flags, as make reads it: split it into words.
    compiler = shlex.split(os.environ.get("CC") or "cc")
    subprocess.run([*compiler, "-O0", "-fno-toplevel-reorder", f"-DPAD={pad}",
                    "-o", exe, HERE / "check.c"], check=True)
    profile = work / f"check-{pad}.callgrind"
    subprocess.run([valgrind, "-q", "--tool=callgrind", "--branch-sim=yes",
                    f"--callgrind-out-file={profile}", exe], check=True, stdout=subprocess.DEVNULL)
    return costs(profile, str(exe))


def expectations(f):
    """Each failed expectation on the functions' costs *f*."""
    def at_most(name, event, bound):
        return [] if f[name][event] <= bound else [f"{name}: {f[name][event]} {event}, more than {bound}"]

    def exactly(name, event, count):
        return [] if f[name][event] == count else [f"{name}: {f[name][event]} {event}, not {count}"]

    failed = []
    for name in ("always", "alternating", "rival_taken", "rival_skipped"):
        failed += at_most(name, "Bcm", WARM_UP)
    low, high = 0.45 * N, 0.55 * N + WARM_UP
    if not low <= f["random_bits"]["Bcm"] <= high:
        failed.append(f"random_bits: {f['random_bits']['Bcm']} Bcm, outside {low:.0f} to {high:.0f}")
    failed += exactly("same_target", "Bi", N) + exactly("same_target", "Bim", 1)
    failed += exactly("two_targets", "Bi", N) + exactly("two_targets", "Bim", N)
    return failed


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: dev/valgrind/check.py VALGRIND")
    valgrind = sys.argv[1]
    with tempfile.TemporaryDirectory() as work:
        first = measure(valgrind, Path(work), PADS[0])
        for name in ("always", "alternating", "random_bits", "same_target", "two_targets",
                     "rival_taken", "rival_skipped", "low", "high"):
            print(f"{name:14}" + "".join(f" {e}={first[name][e]}" for e in COUNTED))
        failed = expectations(first)
        for pad in PADS[1:]:
            padded = measure(valgrind, Path(work), pad)
            moved = [n for n in first if first[n] != padded.get(n)]
            if moved:
                failed.append(f"with {pad} bytes of padding, {', '.join(sorted(moved))} counted otherwise:"
                              + "".join(f"\n  {n}: {padded.get(n)}, not {first[n]}" for n in sorted(moved)))
                break
    for failure in failed:
        print(f"error: {failure}")
    if failed:
        sys.exit(1)
    print(f"every expectation holds, and the {len(PADS)} paddings count the same")


if __name__ == "__main__":
    main()
