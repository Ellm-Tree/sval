#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Build sval-window, which opens Sval's windows on Linux, and stage it for
# packaging. It does nothing on other systems. The work is
# scripts/stage-program.py, run through mach for the build's configuration.
#
# Usage: ./scripts/stage-sval-window.sh

set -euo pipefail

[[ "$(uname -s)" == Linux ]] || exit 0
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT/build/firefox"
exec ./mach python "$REPO_ROOT/scripts/stage-program.py" sval-window
