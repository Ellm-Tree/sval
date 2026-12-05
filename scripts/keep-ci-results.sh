#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Keep a failed job's results in Forgejo's generic package registry, as a
# file of version <run number>-<time> of the package ci-results. Forgejo
# deletes every artifact of a run when one of its jobs is re-run, so a first
# attempt's results, the ones that show a flaky failure, are gone by the time
# anyone reads them. The registry keeps a file until
# scripts/prune-ci-results.sh deletes it.
#
# The time in the version makes each attempt's its own, since the registry
# refuses to overwrite a file.
#
# A failure here is reported and exits 0: the job has already failed for its
# own reason, which a second failure would hide in the run's summary.
#
# Usage: ./scripts/keep-ci-results.sh <file>
#   RUN_NUMBER           the run's number, as its web address has it
#   SVAL_PACKAGES_TOKEN  a token with write:package on the Sval organisation
#   SVAL_PACKAGES_URL    default https://git.ellmtree.ai/api/packages/Sval/generic

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <file>" >&2
  exit 1
fi
FILE="$1"
: "${RUN_NUMBER:?RUN_NUMBER is not set}"
[[ -f "$FILE" ]] || { echo "error: no file $FILE" >&2; exit 1; }
# shellcheck source=scripts/lib/registry.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/registry.sh"
registry_open sval-ci required

url="$REGISTRY/ci-results/$RUN_NUMBER-$(date -u +%Y%m%dT%H%M%SZ)/$(basename "$FILE")"
code="$(api -o /dev/null -w '%{http_code}' --upload-file "$FILE" "$url")" || code="none ($?)"
if [[ "$code" != 201 ]]; then
  echo "::warning::keeping $FILE in the registry returned $code, so a re-run deletes this attempt's results"
  exit 0
fi
echo "==> Kept $FILE ($(du -h "$FILE" | cut -f1)) past a re-run:"
echo "    $url"
