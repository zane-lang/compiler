#!/usr/bin/env python3
"""The steps of fetch-tool that must work alike on every runner:

- `fields MANIFEST`: print the manifest's version, url and sha256, a line each.
- `check ARCHIVE SHA256`: fail unless the archive's SHA-256 is that one.
- `unpack ARCHIVE DESTINATION`: unpack a zip or a tarball into DESTINATION
  without its top directory, as `tar --strip-components=1` does.
"""
import hashlib
import json
from pathlib import Path, PurePosixPath
import shutil
import sys
import tarfile
import zipfile


def fields(manifest):
    with open(manifest, encoding="utf-8") as source:
        description = json.load(source)
    for key in ("version", "url", "sha256"):
        if key not in description:
            raise SystemExit(f"{manifest} is missing {key!r}")
        print(description[key])


def check(archive, expected):
    digest = hashlib.sha256()
    with open(archive, "rb") as source:
        for block in iter(lambda: source.read(1 << 20), b""):
            digest.update(block)
    if digest.hexdigest() != expected:
        raise SystemExit(f"the archive's SHA-256 is {digest.hexdigest()}, not the manifest's {expected}")


def target(name, destination):
    """Where the member `name` goes, or None for the top directory itself."""
    # A name is read as Windows reads it, where `\\` separates too
    # and a drive roots it, so no name leaves the directory there.
    path = PurePosixPath(name.replace("\\", "/"))
    parts = path.parts[1:]
    if not parts:
        return None
    if ".." in parts or path.is_absolute() or any(":" in part for part in parts):
        raise SystemExit(f"the archive names {name!r}, outside its directory")
    return destination.joinpath(*parts)


def write(path, contents, executable):
    path.parent.mkdir(parents=True, exist_ok=True)
    with contents, open(path, "wb") as out:
        shutil.copyfileobj(contents, out, 1 << 20)
    if executable:
        path.chmod(0o755)


def unpack(archive, destination):
    destination = Path(destination)
    if archive.endswith(".zip"):
        with zipfile.ZipFile(archive) as source:
            for member in source.infolist():
                path = target(member.filename, destination)
                if path is not None and not member.is_dir():
                    write(path, source.open(member), False)
        return
    with tarfile.open(archive) as source:
        for member in source:
            path = target(member.name, destination)
            if path is None or member.isdir():
                continue
            if not member.isfile():
                raise SystemExit(f"the archive's {member.name!r} is no file")
            write(path, source.extractfile(member), bool(member.mode & 0o100))


if __name__ == "__main__":
    command, *arguments = sys.argv[1:]
    {"fields": fields, "check": check, "unpack": unpack}[command](*arguments)
