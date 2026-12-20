#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Test Sval's Linux window from both ends of its conversation with the engine.
#
#   engine  The built Sval with a script for its window. It needs no desktop
#           and no GPU.
#   window  sval-window with a script for its engine, on a desktop made for the
#           test. It needs GTK 4.14, sway, wtype, grim and wl-clipboard, and
#           wayland-protocols where there is no build/firefox.
#
# Sval's other suites make their keys and clicks inside the engine, so they
# test neither.
#
# Usage: ./scripts/window-test.sh engine|window [unittest arguments]

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
suite="${1:-}"
[[ $# -gt 0 ]] && shift
export PYTHONDONTWRITEBYTECODE=1

# What Gecko's tree holds of a Wayland protocol, for a checkout without one.
make_protocol() {
  local name="${1##*/}" source
  source="$(pkg-config --variable=pkgdatadir wayland-protocols)/$1.xml"
  wayland-scanner client-header "$source" "$built/$name-client-protocol.h"
  wayland-scanner private-code "$source" "$built/$name-protocol.c"
}

case "$suite" in
  engine)
    if [[ -z "${SVAL_PROGRAM:-}" ]]; then
      cd "$REPO_ROOT/build/firefox"
      objdir="$(./mach environment --format json |
        python3 -c 'import json, sys; print(json.load(sys.stdin)["topobjdir"])')"
      export SVAL_PROGRAM="$objdir/dist/bin/sval"
    fi
    ;;
  window)
    for program in sway wtype grim wl-copy; do
      command -v "$program" >/dev/null || {
        echo "$program is not installed" >&2
        exit 1
      }
    done
    if [[ -z "${SVAL_WINDOW:-}" ]]; then
      built="$(mktemp -d)"
      trap 'rm -rf "$built"' EXIT
      protocols="$REPO_ROOT/build/firefox/widget/gtk/wayland"
      if [[ ! -d "$protocols" ]]; then
        protocols="$built"
        make_protocol unstable/pointer-constraints/pointer-constraints-unstable-v1
        make_protocol unstable/relative-pointer/relative-pointer-unstable-v1
        make_protocol staging/xdg-activation/xdg-activation-v1
      fi
      make -C "$REPO_ROOT/tools/sval-window" OUT="$built" WAYLAND="$protocols"
      export SVAL_WINDOW="$built/sval-window"
    fi
    ;;
  *)
    echo "usage: $0 engine|window [unittest arguments]" >&2
    exit 1
    ;;
esac

cd "$REPO_ROOT/tools/sval-window/test"
if [[ $# -eq 0 ]]; then
  set -- -v "test_$suite"
fi
python3 -m unittest "$@"
