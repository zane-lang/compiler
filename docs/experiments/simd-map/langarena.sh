#!/usr/bin/env bash
# Build LangArena's Zane port without the `zane` CLI: langarena.sh PORT OUT,
# where PORT is the `zane/` directory of the branch `zane` of
# TheLazyCat00/LangArena, STD names a checkout of zane-lang/std (v0.29), and
# the switches come from the environment. Run it in the pixi environment, and
# OUT from the directory above PORT: `OUT test.js`, `OUT run.js Spectral`.
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd)
out=$(realpath -m "$2")
work=$(mktemp -d)
trap 'rm -r "$work"' EXIT
cp -r "$1/bin" "$1/lib" "$work"
cd "$work"
# Without the driver's `--import` a package is imported by its own name.
find . -name '*.zn' -exec sed -i 's/^import std\./import /' {} +
packages=(--package zane=bin/zane)
for dir in lib/*/; do packages+=(--package "$(basename "$dir")=$dir"); done
while read -r dir; do packages+=(--package "${dir//\//.}=$STD/lib/$dir"); done \
	< <(cd "$STD/lib" && find . -name '*.zn' -printf '%P\n' | xargs -n1 dirname | sort -u)
"$root/_build/default/bin/zanec/zanec.exe" --build "$out" --optimize "${packages[@]}"
