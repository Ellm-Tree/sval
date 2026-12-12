#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Print one half of Sval's browser-chrome suite, a test path per line, as
# scripts/test.sh takes them: every other browser_sval_*.js in the suite's
# directory, in byte order, starting from the first for half 1 and the second
# for half 2. Each file runs in exactly one half, and a new file needs nothing
# kept up to date. ci.yml's Linux and Windows jobs both split the suite here.
#
# Usage: ./scripts/browser-chrome-half.sh <1|2>
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
half="${1:-}"
case "$half" in
  1 | 2) ;;
  *)
    echo "usage: $0 <1|2>" >&2
    exit 2
    ;;
esac
dir=browser/components/sval/test/browser
files="$(cd "$REPO_ROOT/chrome/$dir" && printf '%s\n' browser_sval_*.js | LC_ALL=C sort \
  | awk -v half="$half" -v dir="$dir" 'NR % 2 == half % 2 { print dir "/" $0 }')"
[ -n "$files" ] || {
  echo "no browser_sval_*.js files for half $half" >&2
  exit 1
}
printf '%s\n' "$files"
