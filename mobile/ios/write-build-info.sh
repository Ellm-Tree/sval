#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

# Writes Generated/BuildInfo.swift: the commit the app is built from, which
# the app logs at each launch, since every build carries one version and
# build number until the upload numbers it. A tree with changes not
# committed is marked "+changes". XcodeGen runs it before it writes the
# project (project.yml, preGenCommand).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
commit=$(git -C "$here" rev-parse --short=12 HEAD 2>/dev/null || echo unknown)
if [ "$commit" != unknown ] && [ -n "$(git -C "$here/../.." status --porcelain 2>/dev/null)" ]; then
  commit="$commit+changes"
fi
mkdir -p "$here/Generated"
cat > "$here/Generated/BuildInfo.swift" <<SWIFT
// Written by write-build-info.sh. Never edit.
enum BuildInfo {
    /// The commit this app was built from.
    static let commit = "$commit"
}
SWIFT
