#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Vendors the sync engine a release shipped into tools/engine-fleet/old-engine,
# as the package `sval-core-old`, so the fleet tests run that engine beside
# this checkout's. Only the crate's manifest and sources are kept: the tests
# and the lockfile belong to the release, and tools/engine-fleet/Cargo.lock
# holds the versions both engines build with.
#
#     scripts/vendor-old-engine.sh v0.1.0-rc.14

set -euo pipefail

tag="${1:?usage: vendor-old-engine.sh <tag>}"
root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
dest="$root/tools/engine-fleet/old-engine"

git -C "$root" rev-parse --verify --quiet "$tag^{commit}" >/dev/null ||
    { echo "vendor-old-engine: no tag $tag" >&2; exit 1; }

rm -rf "$dest"
mkdir -p "$dest"
git -C "$root" archive "$tag" engine/Cargo.toml engine/src |
    tar -x -C "$dest" --strip-components=1

find "$dest/src" -name '*_tests.rs' -delete

python3 -I - "$dest/Cargo.toml" <<'PY'
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
old = 'name = "sval-core"\n'
if text.count(old) != 1:
    sys.exit("vendor-old-engine: Cargo.toml has no single package name to rename")
open(path, "w", encoding="utf-8").write(text.replace(old, 'name = "sval-core-old"\n'))
PY

echo "vendored $tag into tools/engine-fleet/old-engine"
