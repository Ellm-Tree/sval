#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Check that the Windows installer and uninstaller post nothing to Mozilla.

    python3 scripts/check-installer-network.py

Firefox's NSIS installer posts an install ping to Mozilla's telemetry server
through nsJSON's HTTP request, and its uninstaller posts an uninstall ping
through the HttpPostFile plugin. Sval's patches remove both. The
network-contact test launches the browser and never runs the installer, so a
rebase that brings either back would pass it. This reads the patched tree in
build/firefox, as lint.sh's other checks of Firefox's code do, and fails on
any line under the installer directories that names Mozilla's telemetry host,
makes an nsJSON HTTP request or names HttpPostFile, the plugin's build entry
included.

scripts/lint.sh runs it, and scripts/check-installer-network-test.py tests it.
"""

import pathlib
import re
import sys

REPO = pathlib.Path(__file__).resolve().parent.parent
INSTALLER_DIRS = [
    "browser/installer/windows",
    "toolkit/mozapps/installer/windows",
]

PATTERNS = [
    (re.compile(r"incoming\.telemetry\.mozilla\.org", re.I), "names Mozilla's telemetry host"),
    (re.compile(r"nsJSON::Set\s+/http\b", re.I), "sends an HTTP request through nsJSON"),
    (re.compile(r"\bHttpPostFile\b", re.I), "names the HttpPostFile plugin"),
]


def find_problems(tree):
    """Each (path, line number, reason) under the installer directories of `tree`.

    Raises FileNotFoundError when a directory is missing, because a check
    that reads nothing passes everything.
    """
    found = []
    for name in INSTALLER_DIRS:
        directory = tree / name
        if not directory.is_dir():
            raise FileNotFoundError(f"{directory} does not exist")
        for path in sorted(directory.rglob("*")):
            if not path.is_file():
                continue
            try:
                text = path.read_text(encoding="utf-8", errors="strict")
            except UnicodeDecodeError:
                text = path.read_bytes().decode("latin-1")
            for number, line in enumerate(text.splitlines(), 1):
                for pattern, reason in PATTERNS:
                    if pattern.search(line):
                        found.append((path.relative_to(tree), number, reason))
    return found


def main():
    tree = REPO / "build" / "firefox"
    try:
        problems = find_problems(tree)
    except FileNotFoundError as error:
        print(f"error: {error}; scripts/build-worktree.sh makes the tree", file=sys.stderr)
        return 1
    for path, number, reason in problems:
        print(f"{path}:{number}: {reason}", file=sys.stderr)
    if problems:
        print(
            "error: the Windows installer would contact Mozilla. Remove the call in "
            "patches/installer-no-pings.patch (CONTRIBUTING.md hard rules 4 and 11).",
            file=sys.stderr,
        )
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
