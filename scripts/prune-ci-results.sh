#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Delete the registry's kept job results (the package ci-results, which
# scripts/keep-ci-results.sh publishes) created over 14 days ago. They are
# there to diagnose a failure, and a failure nobody has read in two weeks is
# filed again, with fresh results, the next time it happens.
#
# Usage: ./scripts/prune-ci-results.sh [--dry-run]
#
# Reads a write:package token from SVAL_PACKAGES_TOKEN.
set -euo pipefail

API=https://git.ellmtree.ai/api/v1
OWNER=Sval
NAME=ci-results

dry_run=0
case "${1:-}" in
  "") ;;
  --dry-run) dry_run=1 ;;
  *)
    echo "usage: $0 [--dry-run]" >&2
    exit 2
    ;;
esac

: "${SVAL_PACKAGES_TOKEN:?SVAL_PACKAGES_TOKEN is not set}"

# The token goes to curl in a config file, so it is never on a command line.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
printf 'header = "Authorization: token %s"\n' "$SVAL_PACKAGES_TOKEN" > "$tmp/auth"
api() { curl -fsS -K "$tmp/auth" "$@"; }

cutoff="$(jq -n 'now - 14 * 86400')"

# Collect every page before deleting, so a deletion never shifts a later page.
page=1
: > "$tmp/versions"
while :; do
  versions="$(api "$API/packages/$OWNER?type=generic&q=$NAME&limit=50&page=$page")"
  [[ "$(jq length <<<"$versions")" -gt 0 ]] || break
  # Forgejo writes created_at with the server's UTC offset, which jq's
  # fromdateiso8601 rejects, so the offset is applied by hand.
  jq -r --arg name "$NAME" --argjson cutoff "$cutoff" '
    def epoch: capture("^(?<t>.{19})(?<s>[-+])(?<h>..):(?<m>..)$")
      | (.t + "Z" | fromdateiso8601)
        - (if .s == "+" then 1 else -1 end)
          * ((.h | tonumber) * 3600 + (.m | tonumber) * 60);
    .[] | select(.name == $name)
    | select((.created_at | epoch) < $cutoff)
    | .version' <<<"$versions" >> "$tmp/versions"
  page=$((page + 1))
done

echo "$(wc -l < "$tmp/versions" | tr -d ' ') kept results are over 14 days old"
while read -r version; do
  if ((dry_run)); then
    echo "would delete $NAME $version"
  else
    echo "deleting $NAME $version"
    api -X DELETE "$API/packages/$OWNER/generic/$NAME/$version"
  fi
done < "$tmp/versions"
