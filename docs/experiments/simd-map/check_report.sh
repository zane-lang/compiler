#!/usr/bin/env bash
# Build programs/edges and programs/passes with ZANE_SIMD_REPORT=1 and compare the reports with
# results/report-*.txt, and the programs with ones built without the report, which must hold the
# same code: STD=/path/to/std check_report.sh [--update], in the pixi environment.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
export ZANE_SIMD_MAP=1 ZANE_SIMD_LOOPS=1
code() { objdump -d "$1" | tail -n +4; }
for name in edges passes; do
	ZANE_SIMD_REPORT=1 "$here/programs/build.sh" "$name" "$tmp/reported" --no-memoize 2>&1 | sed "s|$here/programs/||g" > "$tmp/report"
	"$here/programs/build.sh" "$name" "$tmp/plain" --no-memoize 2> /dev/null
	cmp <(code "$tmp/reported") <(code "$tmp/plain")
	if [ "${1-}" = --update ]; then cp "$tmp/report" "$here/results/report-$name.txt"; fi
	diff "$here/results/report-$name.txt" "$tmp/report"
	echo "$name: same report, same code; $(grep -c ': SIMD' "$tmp/report") loops run several passes at once"
done
