#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Proves that Sval launched with its shared folder dropped draws everything
# at once, and that an edit made with the folder dropped survives a quit and
# a relaunch (local-copy spec §4.4 and §6, tests 1 to 3).
#
# "Draws everything at once" means: after a relaunch with the share dropped,
# the Workspace panel shows every Workspace and tab of the device's local
# copy without waiting on the share. The panel is complete before any share
# operation has answered or timed out.
#
# For each share, on one profile, through Marionette:
#
#  1. Launch, choose a folder on the share as Settings does, open two tabs,
#     make a second Workspace with a tab, sync, quit.
#  2. Drop the share. Launch. The panel must hold every Workspace and tab
#     made in step 1, list each Workspace and have drawn a row for each tab
#     of the Workspace the window shows. Its `sval-panel-ready` mark must come
#     before the profile first heard that a shared step did not reach the
#     folder (`SvalSyncState.unreachableSince`), and less than a shared
#     step's limit (`SHARED_STEP_TIMEOUT_MS`) into the window: on a mount that
#     hangs, a launch that waited on the share would take at least that.
#  3. With the folder unreachable, make a Workspace and open a tab. Quit.
#  4. Launch again, the share still dropped. The same must hold, with the
#     Workspace and the tab of step 3 there.
#  5. Restore the share. Once the folder answers, its files, opened with the
#     profile's keys, must hold the Workspace and the tab of step 3.
#
# Each launch made with the share dropped counts only when its first shared
# step found the folder unreachable and the fault was still in force
# afterwards. Otherwise the run fails, because it proved nothing.
#
# A browser-chrome test starts its browser once, which is why this exists.
#
#   scripts/dropped-share-test.sh           the shares the environment names
#   scripts/dropped-share-test.sh --local   a folder on this machine
#
# Without --local it needs the share environment of
# test/shares/SvalSharesTestUtils.sys.mjs (SVAL_CI_SHARES and the rest), and
# drops each share through the runner's fault switch. It never reads or
# writes a share itself while the share is dropped: on a hard NFS mount that
# call would not return.
#
# --local is for a developer's machine, which has no fault switch. The drop
# moves the shared folder aside, so the helper finds its path missing and
# says so at once. That exercises the launch order and the edit's survival.
# It proves nothing about a network mount that refuses or hangs.
#
# SVAL_DROPPED_SHARE_KEEP=1 keeps the run's profiles and browser logs.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRIVE="$REPO_ROOT/scripts/dropped-share/drive.py"
WORK="$(mktemp -d)"
STATUS=0

cleanup() {
  if [[ "${SVAL_DROPPED_SHARE_KEEP:-}" == "1" ]]; then
    echo "dropped-share: kept $WORK"
  else
    rm -rf "$WORK"
  fi
}
trap cleanup EXIT

# shellcheck source=scripts/lib/launch.sh
source "$REPO_ROOT/scripts/lib/launch.sh"

# run_share <name> <the driver's arguments for the share>
run_share() {
  local name="$1" dir="$WORK/$1" port
  shift
  mkdir -p "$dir/profile"
  port="$(free_port)"
  base_prefs "$port" >"$dir/profile/prefs.js"
  if ! python3 -I "$DRIVE" --share "$name" --profile "$dir/profile" --port "$port" \
    --log "$dir/browser.log" --opened "$dir/opened" "$@"; then
    STATUS=1
    echo "dropped-share: $name: the end of the browser's output:"
    tail -n 40 "$dir/browser.log" 2>/dev/null || true
  fi
}

if [[ "${1:-}" == "--local" ]]; then
  echo "dropped-share: local stand-in: the drop moves the folder aside, and no network mount is tested"
  run_share local --local --folder "$WORK/local/shared"
  exit "$STATUS"
fi

if [[ "${SVAL_CI_SHARES:-}" != "1" ]]; then
  echo "dropped-share: SVAL_CI_SHARES is not 1: pass --local to run against a folder on this machine" >&2
  exit 2
fi
: "${SVAL_CI_SHARE_CONTROL:?}"
# One path component, so a run directory is never outside its share.
if [[ ! "${SVAL_CI_SHARES_RUN:-}" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]]; then
  echo "dropped-share: SVAL_CI_SHARES_RUN is not a plain directory name" >&2
  exit 2
fi
ran=""
for name in nfs smb; do
  var="SVAL_CI_SHARE_$(tr '[:lower:]' '[:upper:]' <<<"$name")"
  root="${!var:-}"
  [[ -n "$root" ]] || continue
  ran=1
  run_share "$name" --control "$SVAL_CI_SHARE_CONTROL" --folder "$root/$SVAL_CI_SHARES_RUN"
done
if [[ -z "$ran" ]]; then
  echo "dropped-share: neither SVAL_CI_SHARE_NFS nor SVAL_CI_SHARE_SMB is set, so nothing was tested" >&2
  exit 2
fi
exit "$STATUS"
