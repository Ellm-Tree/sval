#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Rewrite UBO_PIN's file hashes for the commit it names.

Renovate moves the pin's tag and commit to a new uBlock Origin release and
then runs this, because it can't compute the hashes itself. The files are
uBlock Origin's scriptlets.js and every module it imports, directly or not:
a release whose import closure differs from the pinned file list fails
here, because adding or dropping a file is a change for a person to review.

Run from the repository's root, as Renovate's postUpgradeTasks do.
"""

import hashlib
import pathlib
import posixpath
import re
import sys
import urllib.request

PIN_FILE = pathlib.Path("chrome/browser/components/sval/SvalScriptlets.sys.mjs")
ENTRY = "src/js/resources/scriptlets.js"
IMPORT_RE = re.compile(r"^import\s*(?:\{[^}]*\}\s*from\s*)?'([^']+)';?[ \t]*$", re.M)
ENTRY_RE = re.compile(r'"(src/js/[^"]+)":\s*"[0-9a-f]{64}"')


def fetch(base, commit, path):
    with urllib.request.urlopen(f"{base}{commit}/{path}", timeout=60) as response:
        return response.read()


def main():
    text = PIN_FILE.read_text(encoding="utf-8")
    block_start = text.index("export const UBO_PIN = Object.freeze({")
    block_end = text.index("\n});", block_start)
    block = text[block_start:block_end]
    base = re.search(r'base: "([^"]+)"', block).group(1)
    commit = re.search(r'commit: "([0-9a-f]{40})"', block).group(1)
    pinned = set(ENTRY_RE.findall(block))

    contents = {}
    pending = [ENTRY]
    while pending:
        path = pending.pop()
        if path in contents:
            continue
        contents[path] = fetch(base, commit, path)
        for specifier in IMPORT_RE.findall(contents[path].decode("utf-8")):
            pending.append(posixpath.normpath(posixpath.join(posixpath.dirname(path), specifier)))

    found = set(contents)
    if found != pinned:
        for path in sorted(found - pinned):
            print(f"update-ubo-pin: {path} is imported at {commit} and not pinned", file=sys.stderr)
        for path in sorted(pinned - found):
            print(f"update-ubo-pin: {path} is pinned and no longer imported at {commit}", file=sys.stderr)
        return 1

    def rehash(match):
        digest = hashlib.sha256(contents[match.group(1)]).hexdigest()
        return f'"{match.group(1)}":\n      "{digest}"'

    new_block = re.sub(r'"(src/js/[^"]+)":\s*"[0-9a-f]{64}"', rehash, block)
    PIN_FILE.write_text(text[:block_start] + new_block + text[block_end:], encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
