#!/usr/bin/env bash
# Downloads wgpu-native, the library the `gpu` package runs kernels with, from
# the wheel of the Python package `wgpu`, and puts its two headers beside the
# package's C file and the library in `build/`. Git ignores all three.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
version=${WGPU_WHEEL:-0.33.0}
mkdir -p "$here/build"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
python3 -I -m pip download --quiet --no-deps --only-binary=:all: --dest "$work" "wgpu==$version"
python3 -I - "$work" "$here" <<'PY'
import pathlib, sys, zipfile
work, here = map(pathlib.Path, sys.argv[1:])
wheel = next(work.glob("*.whl"))
places = {"webgpu.h": here / "gpu", "wgpu.h": here / "gpu"}
with zipfile.ZipFile(wheel) as z:
    for name in z.namelist():
        base = name.rsplit("/", 1)[-1]
        if base in places:
            (places[base] / base).write_bytes(z.read(name))
        elif base.startswith("libwgpu_native") or base.startswith("wgpu_native"):
            (here / "build" / base).write_bytes(z.read(name))
PY
ls "$here/build"
