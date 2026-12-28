#!/usr/bin/env bash
# Build programs/edges and programs/passes plain and widened for three processors, and compare what
# they print: STD=/path/to/std check_edges.sh, in the pixi environment.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
"$here/programs/build.sh" edges "$tmp/plain"
"$tmp/plain" 1 2 > "$tmp/expected"
for cpu in x86-64 x86-64-v3 x86-64-v4; do
	ZANE_TARGET_CPU=$cpu ZANE_SIMD_MAP=1 ZANE_VERBOSE=1 "$here/programs/build.sh" edges "$tmp/$cpu" 2> "$tmp/report"
	"$tmp/$cpu" 1 2 | cmp - "$tmp/expected"
	echo "$cpu: same output; $(grep -c 'loop widened' "$tmp/report") loops widened"
done
# programs/passes: plain loops, without memoized calls, whose table lookups
# would leave most of its loops scalar.
"$here/programs/build.sh" passes "$tmp/plain" --no-memoize
"$tmp/plain" 1 2 > "$tmp/expected"
for cpu in x86-64 x86-64-v3 x86-64-v4; do
	ZANE_TARGET_CPU=$cpu ZANE_SIMD_MAP=1 ZANE_SIMD_LOOPS=1 ZANE_VERBOSE=1 "$here/programs/build.sh" passes "$tmp/$cpu" --no-memoize 2> "$tmp/report"
	"$tmp/$cpu" 1 2 | cmp - "$tmp/expected"
	echo "passes, $cpu: same output; $(grep -c 'loop widened' "$tmp/report") loops widened"
done
