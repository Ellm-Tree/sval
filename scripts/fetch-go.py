#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Put the pinned Go toolchain in <dir>/go and print its bin directory.

sval-tailnet is built with Go (tools/sval-tailnet/CLAUDE.md). CI's image and
its macOS and Windows jobs take Go from here, at one version, each archive
checked against the SHA-256 go.dev publishes for it, since the helper ships
in every package. Every run downloads and checks the archive again and
replaces <dir>/go, because a toolchain already on disk proves nothing about
who wrote it. <dir> is the caller's own: a job's RUNNER_TEMP, never a
directory another job shares.

    fetch-go.py <dir> [<os>-<arch>]

<os>-<arch> is Go's, such as linux-amd64, and defaults to this machine's.
"""

import hashlib
import pathlib
import platform
import shutil
import sys
import tarfile
import tempfile
import urllib.request
import zipfile

VERSION = "go1.27.4"
SHA256 = {
    "darwin-amd64": "2b799377704ef12db39bd254995d5c348c9cc8d86562ca817724390e56c38f43",
    "darwin-arm64": "91a44a2b8a716600ad94a4f143e156116620db8828086a6e3602291be9bd0bb4",
    "linux-amd64": "7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840",
    "linux-arm64": "3392582988a273a87ab5043ee1b2c9c17a2c3c00580bf9326c47a2e0aaaeac92",
    "windows-amd64": "178ab98950ac69ab25069307dc6ade79f3816e414cce95b4da166a115cde1e7e",
    "windows-arm64": "9e7a72565792b8ab370b37ac9ac109799237abacb39ff2f541c438b963c0cc64",
}


def host():
    system = {"Darwin": "darwin", "Linux": "linux", "Windows": "windows"}.get(platform.system())
    machine = platform.machine().lower()
    arch = {"x86_64": "amd64", "amd64": "amd64", "arm64": "arm64", "aarch64": "arm64"}.get(machine)
    if not system or not arch:
        sys.exit(f"error: no Go archive for {platform.system()} on {platform.machine()}")
    return f"{system}-{arch}"


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    root = pathlib.Path(sys.argv[1]).resolve()
    which = sys.argv[2] if len(sys.argv) == 3 else host()
    if which not in SHA256:
        sys.exit(f"error: no pinned Go archive for {which}")
    goroot = root / "go"
    ext = "zip" if which.startswith("windows") else "tar.gz"
    url = f"https://go.dev/dl/{VERSION}.{which}.{ext}"
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=root) as work:
        archive = pathlib.Path(work) / f"go.{ext}"
        digest = hashlib.sha256()
        with urllib.request.urlopen(url, timeout=60) as response, open(archive, "wb") as out:
            while chunk := response.read(1 << 20):
                digest.update(chunk)
                out.write(chunk)
        if digest.hexdigest() != SHA256[which]:
            sys.exit(
                f"error: {url} has SHA-256 {digest.hexdigest()}, "
                f"not the pinned {SHA256[which]}"
            )
        unpacked = pathlib.Path(work) / "unpacked"
        if ext == "zip":
            with zipfile.ZipFile(archive) as z:
                z.extractall(unpacked)
        else:
            # The archive is checked above. Python before 3.11.4, which
            # Debian bookworm's is, has no extraction filters.
            with tarfile.open(archive) as t:
                if hasattr(tarfile, "tar_filter"):
                    t.extractall(unpacked, filter="tar")
                else:
                    t.extractall(unpacked)
        shutil.rmtree(goroot, ignore_errors=True)
        (unpacked / "go").rename(goroot)
    print(goroot / "bin")


if __name__ == "__main__":
    main()
