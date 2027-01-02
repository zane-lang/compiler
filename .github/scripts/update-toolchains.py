#!/usr/bin/env python3
"""Refresh non-Dependabot tool pins; changes are proposed in a pull request."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
from urllib.request import Request, urlopen


def fetch(url):
    """Read upstream JSON, authenticating only requests to the GitHub API."""
    headers = {"User-Agent": "zane-toolchain-updater"}
    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    if url.startswith("https://api.github.com/") and token:
        headers["Authorization"] = "Bearer " + token
    with urlopen(Request(url, headers=headers), timeout=60) as response:
        return json.load(response)


def update_valgrind(root):
    """Pin the newest Valgrind release in dev/valgrind/release, with its
    tarball's sha256, for dev/bin/patched-valgrind. gpgv checks the tarball
    against its detached signature and the release keys in
    dev/valgrind/signing-keys.asc before the hash is written. The merge
    queue's perf run builds the release, so a release the patch no longer
    applies to fails there."""
    release = root / "dev/valgrind/release"
    content = release.read_text()
    request = Request("https://sourceware.org/pub/valgrind/", headers={"User-Agent": "zane-toolchain-updater"})
    with urlopen(request, timeout=60) as response:
        listing = response.read().decode()
    version = stable_latest(re.findall(r'href="valgrind-([0-9.]+)\.tar\.bz2"', listing))
    if f"\nversion={version}\n" in content:
        return
    url = f"https://sourceware.org/pub/valgrind/valgrind-{version}.tar.bz2"
    with tempfile.TemporaryDirectory() as work:
        tarball, signature, keyring = Path(work, "valgrind.tar.bz2"), Path(work, "valgrind.tar.bz2.asc"), Path(work, "keys.gpg")
        for source, target in ((url, tarball), (url + ".asc", signature)):
            with urlopen(Request(source, headers={"User-Agent": "zane-toolchain-updater"}), timeout=300) as response:
                target.write_bytes(response.read())
        # gpgv reads a binary keyring, which gpg writes from the armored keys.
        subprocess.run(["gpg", "--batch", "--dearmor", "--output", keyring, root / "dev/valgrind/signing-keys.asc"],
                       check=True)
        subprocess.run(["gpgv", "--keyring", keyring, signature, tarball], check=True)
        digest = hashlib.sha256(tarball.read_bytes())
    content = re.sub(r"^version=.*$", f"version={version}", content, flags=re.MULTILINE)
    content = re.sub(r"^sha256=.*$", f"sha256={digest.hexdigest()}", content, flags=re.MULTILINE)
    release.write_text(content)


def update_wasm(root):
    """Pin the newest Binaryen, wasm-tools and Wasmtime for WebAssembly builds
    (.github/scripts/install-wasm), each release's archives with the hashes that
    GitHub lists for them. Packaging a release builds and runs an app with
    them. Emscripten, which dev/wasm/pixi.toml pins, stays at the release
    whose clang is the LLVM version the compiler links."""
    everywhere = {target: target for target in ("x86_64-linux", "aarch64-macos", "x86_64-macos", "x86_64-windows")}
    tools = [
        ("binaryen", "WebAssembly/binaryen", r"version_([0-9]+)",
         everywhere | {"aarch64-macos": "arm64-macos"}),
        ("wasm-tools", "bytecodealliance/wasm-tools", r"v([0-9]+\.[0-9]+\.[0-9]+)", everywhere),
        ("wasmtime", "bytecodealliance/wasmtime", r"v([0-9]+\.[0-9]+\.[0-9]+)", {"x86_64-linux": "x86_64-linux"}),
    ]
    for tool, repository, tag, targets in tools:
        release = fetch(f"https://api.github.com/repos/{repository}/releases/latest")
        version = re.fullmatch(tag, release["tag_name"])
        if not version:
            raise ValueError(f"Unexpected {tool} release tag")
        for target, platform in targets.items():
            named = [asset for asset in release["assets"] if re.search(rf"-{platform}\.(tar\.gz|tar\.xz|zip)$", asset["name"])]
            if len(named) != 1 or not re.fullmatch(r"sha256:[0-9a-f]{64}", named[0]["digest"] or ""):
                raise ValueError(f"{tool} {version[1]} has no single archive with a hash for {platform}")
            data = {
                "version": version[1],
                "url": f"https://github.com/{repository}/releases/download/{release['tag_name']}/{named[0]['name']}",
                "sha256": named[0]["digest"].removeprefix("sha256:"),
            }
            (root / f"dev/toolchains/{tool}-{target}.json").write_text(json.dumps(data, indent=2) + "\n")


def stable_latest(versions):
    """Select the newest numeric release and ignore prerelease names."""
    return max((v for v in versions if re.fullmatch(r"[0-9]+(?:\.[0-9]+)*", v)),
               key=lambda v: tuple(map(int, v.split("."))))


def main():
    """Refresh stable release pins for the scheduled update pull request."""
    root = Path(__file__).resolve().parents[2]
    bootstrap = root / "dev/setup/bootstrap-toolchain"
    content = bootstrap.read_text()
    def releases(name):
        packages = fetch(f"https://api.github.com/repos/ocaml/opam-repository/contents/packages/{name}")
        return [p["name"].removeprefix(name + ".") for p in packages]

    versions = {name: stable_latest(releases(name)) for name in ("dune", "menhir", "sedlex", "uuseg", "yojson")}
    # uuseg requires the uucp of its own Unicode version, the same major.
    major = versions["uuseg"].split(".")[0]
    versions["uucp"] = stable_latest(v for v in releases("uucp") if v.split(".")[0] == major)
    for name, version in versions.items():
        content = re.sub(rf'{name.upper()}_VERSION="[^"\n]+"',
                         f'{name.upper()}_VERSION="{version}"', content)
    bootstrap.write_text(content)
    lean = fetch("https://api.github.com/repos/leanprover/lean4/releases/latest")["tag_name"]
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", lean):
        raise ValueError("Unexpected Lean release tag")
    (root / "formal/lean-toolchain").write_text(f"leanprover/lean4:{lean}\n")
    # Zig stays at the release pixi.toml pins, whose clang is the LLVM the
    # compiler links; a newer one can write bitcode that LLVM cannot read.
    # The standalone archives a release bundles are written for that version.
    pinned = re.search(r'^zig = "([0-9]+\.[0-9]+\.[0-9]+)\.\*"$', (root / "pixi.toml").read_text(), re.MULTILINE)
    if not pinned:
        raise ValueError("pixi.toml pins no zig release")
    version = pinned[1]
    index = fetch("https://ziglang.org/download/index.json")
    # One manifest for each platform a release is packaged on
    # (compiler-package.yml); Windows' archive is a zip.
    for target in ("x86_64-linux", "aarch64-macos", "x86_64-macos", "x86_64-windows"):
        manifest = f"zig-{target}.json"
        extension = "zip" if target.endswith("-windows") else "tar.xz"
        source = index[version][target]
        if not re.fullmatch(r"[0-9a-f]{64}", source["shasum"]):
            raise ValueError("Invalid Zig checksum")
        if source["tarball"] != f"https://ziglang.org/download/{version}/zig-{target}-{version}.{extension}":
            raise ValueError("Unexpected Zig distribution URL")
        data = {"version": version, "url": source["tarball"], "sha256": source["shasum"]}
        (root / "dev/toolchains" / manifest).write_text(json.dumps(data, indent=2) + "\n")
    update_wasm(root)
    # The other pins are written by now; a Valgrind release that cannot be
    # fetched or verified leaves dev/valgrind/release as it is and is reported,
    # so it does not hold back their pull request.
    try:
        update_valgrind(root)
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        print(f"::warning::the Valgrind pin was not updated: {error}")

if __name__ == "__main__":
    main()
