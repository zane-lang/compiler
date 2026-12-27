#!/usr/bin/env bash
# Build one variant: build.sh NAME OUT [zanec options]. STD names a checkout of
# zane-lang/std (v0.29).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
name=$1 out=$2
shift 2
"$root/_build/default/bin/zanec/zanec.exe" --build "$out" --optimize \
	--package "$name=$here/$name" --package "stars=$here/stars" \
	--package "core=${CORE:-$STD/lib/core}" --package "encoding=$STD/lib/encoding" --package "math=$STD/lib/math" "$@"
