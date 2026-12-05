#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Record what loads a Mac every few seconds, until stopped: the time, the
# load average, free memory, swap in use and the processes using the most
# CPU. A simulator's processes are the Mac's own, so they are listed too.
#
# A test that times out because the whole machine stalled looks the same in
# the app's log as one the app stalled. This record tells them apart, and
# names what was busy.
#
# Usage: ./scripts/record-load.sh <file> &
#   SVAL_LOAD_EVERY  seconds between records, default 5

set -uo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <file>" >&2
  exit 1
fi
exec >> "$1" 2>&1

while :; do
  echo "== $(date '+%Y-%m-%d %H:%M:%S') load$(sysctl -n vm.loadavg)"
  memory_pressure -Q | tail -1
  sysctl -n vm.swapusage
  # ps sorts by CPU with -r. Its %CPU is a decaying average, which a process
  # that has just started under-reports.
  ps -Ao pcpu,rss,etime,comm -r | head -13
  sleep "${SVAL_LOAD_EVERY:-5}"
done
