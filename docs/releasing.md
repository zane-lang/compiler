# Compiler releases

How a compiler release is packaged, installed by hand, and published. Most
users install compilers with `zane toolchain install`
([`zane`](https://github.com/zane-lang/zane)); this page is for installing an
archive without it and for maintainers.

## What a release holds

A release publishes toolchain archives for Linux
x86_64, macOS on both Apple Silicon and Intel, and Windows x86_64, each with
`zanec`, the libraries it loads, and Zig (the version in the archive's
`share/zig.json`, pinned by the platform's `dev/toolchains/zig-*.json`). The
macOS archives are added after the release is published, so a release can lack
them ([below](#publishing-a-compiler-release)). Each archive
builds Zane programs for Linux, Windows and macOS, and apps for WebAssembly,
without installing OCaml, LLVM or a C compiler.

Download the `.tar.gz` and `SHA256SUMS` from a
[compiler release](https://github.com/zane-lang/compiler/releases), then verify
and extract the archive. For example, for `v0.28`:

```sh
version=v0.28
archive="zane-compiler-$version-linux-x86_64.tar.gz"
base="https://github.com/zane-lang/compiler/releases/download/$version"
curl -fSLO "$base/$archive"
curl -fSLO "$base/SHA256SUMS"
grep " $archive\$" SHA256SUMS | sha256sum --check --strict &&
  mkdir -p "$HOME/.zane/toolchains/$version" &&
  tar -xzf "$archive" --strip-components=1 -C "$HOME/.zane/toolchains/$version" &&
  export PATH="$HOME/.zane/toolchains/$version/bin:$PATH"
```

On Windows, take `zane-compiler-$version-windows-x86_64.tar.gz`, check it
against `SHA256SUMS` with `certutil -hashfile ARCHIVE SHA256` (or
`Get-FileHash`), and extract it with `tar -xzf`, which Windows carries; its
compiler is `bin\zanec.exe`.

Keep the whole extracted directory together: `bin/zanec` loads its bundled
libraries, links with its bundled runtimes and link files, and uses its
bundled Zig for any other target. It finds them itself, from the
`toolchain.coda` one directory above it.
The archive includes `toolchain.coda`, so the `zane` CLI recognizes it under
`~/.zane/toolchains/<version>/`, where `zane toolchain install` puts it. A
different extraction directory also works
by setting `ZANE_COMPILER` to its `bin/zanec`.

```sh
zanec --target x86_64-linux-gnu --build hello --root --package hello=path/to/hello --package core=path/to/std/lib/core
zanec --target x86_64-windows-gnu --build hello.exe --root --package hello=path/to/hello --package core=path/to/std/lib/core
```

Name every package the program imports with its own `--package`, as `core`
is here.

The archive bundles the C runtime compiled by its Zig for x86-64 and AArch64
Linux, Windows and macOS, optimized and not, with the linker command and
files that link a program with it, so a build for one of those runs no C
compiler: `zanec` links it with the LLD built into it. A program
whose packages name one of the system's own libraries is the exception, since only the C
compiler knows where this machine keeps them. For WebAssembly the archive holds a
C library, `wasm-opt` and `wasm-tools` in `share/wasm/`, and `dev/toolchains/`
pins the releases of both tools
([`design/lowering.md`](design/lowering.md) §7). Set `ZANE_CC` to use
another C compiler wrapper, or `ZIG` to use another Zig executable; either
way the bundled runtime is not used, and the runtime that compiler compiles
and the linker command it gives are cached under `~/.cache/zane` (or
`$XDG_CACHE_HOME/zane`); set `ZANE_CACHE_DIR` to keep them elsewhere. Each
archive is built on the platform it is for, and the compiler runs natively
there; Zig cross-compiles the runtime for any other target.

## Publishing a compiler release

Compiler versions have the form `vMAJOR.MINOR`, the same as every Zane
project's. The workflow works out the next version from the tags that exist
(`.github/scripts/next-version`), so a release cannot skip one.

- **Actions → Release minor → Run workflow**, on `main`, releases the next
  minor: `v0.72` after `v0.71`. The run fails when `main` has no commit since
  the last release.
- **Actions → Release major → Run workflow**, on `main`, releases the next
  major: `v1.0` after `v0.71`. You type that tag to confirm, and the run fails
  unless it matches the version that the workflow worked out.

`main` always carries the newest major. To fix a bug in an older one, make
a branch from its last tag, named after the major, such as `v1` from `v1.8`,
commit the fix there and push it. **Release minor** on that branch releases
`v1.9`, which does not become the latest release. The branch runs the workflows
as they were at the tag it began from. A tag from before `release-minor.yml`
existed needs the release workflows and scripts of `main` committed to the
branch first.

The workflow tests the compiler and, on each platform, builds, packages and
checks it by the same steps: the archive is extracted, moved to a path with
spaces, builds and runs a program plain, optimized and tiered, and builds a
WebAssembly app, outside the build environment (on Linux in a clean Ubuntu 22.04 container). Only
after the Linux and Windows checks pass does it create a tag at the tested commit
and publish their archives and SHA-256 checksums. Build jobs
have read-only repository access; only the jobs that publish the release and add
archives to it can write.

The release does not wait for macOS, because GitHub is often short of macOS
runners. When the build for Apple Silicon or for Intel passes its checks, the
workflow adds that archive to the published release and its checksum to
`SHA256SUMS` (`.github/scripts/attach-assets`). When a build fails or never gets
a runner, the release stays without that archive, and the run is marked as
failed. To build it again, use **Re-run failed jobs**. `zane toolchain install` takes the
newest release that has an archive for its platform.

Of two runs started at once, the run that comes to publish first releases its
commit. The other run stops, because its version is taken or no longer the next.

If publication fails after tagging, use **Re-run failed jobs** on the same
run: its original commit and artifacts are retained, and a tag at that commit
is safe to reuse. A new run on the same commit takes the same tag again. If a
draft release was already created, delete the draft before retrying, and keep the
tag. Publishing the draft by hand leaves out the macOS archives, because the jobs
that add them run only after the job that publishes. Existing releases and tags at another commit are
always rejected. No newer version is released while the newest tag has no
published release.
