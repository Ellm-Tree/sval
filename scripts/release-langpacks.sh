#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Build a release's language packs: one for each directory of l10n/, with the
# list of them that the release signs. scripts/release-build.sh runs it in
# the build image for linux64, from a checkout whose upstream is fetched and
# patches applied, before the compile: a language that lacks a message, or
# holds a translation of English that has since changed, fails here, hours
# before a compile would end.
#
# A pack carries Mozilla's translations beside Sval's
# (scripts/build-langpack.py). They come from Mozilla's firefox-l10n
# repository at the revision the tree's browser/locales/l10n-changesets.json
# pins for the languages. The languages must share one revision, which a
# single shallow fetch brings, with only those languages' files.
#
# Usage: ./scripts/release-langpacks.sh OUT
#   SVAL_RELEASE_VERSION  the version each pack and the list are for
#   SVAL_L10N_REMOTE      a repository to fetch Mozilla's translations from
#                         in place of GitHub's, such as a clone on this
#                         machine; scripts/release-langpacks-test.py sets it
#
# OUT gets langpacks/, holding <locale>.xpi for each language and packs.json
# and no other file. Without l10n/, or with no language in it, OUT gets no
# langpacks/: whoever publishes the release tells a release without
# translations from a build that lost its packs by that directory.
set -euo pipefail

OUT="${1:?usage: $0 OUT}"
: "${SVAL_RELEASE_VERSION:?}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
cd "$REPO_ROOT"

TREE="$REPO_ROOT/build/firefox"
REMOTE="${SVAL_L10N_REMOTE:-https://github.com/mozilla-l10n/firefox-l10n.git}"
# Under build/, which git ignores, and outside the tree, which
# scripts/fetch-upstream.sh cleans.
MOZILLA="$REPO_ROOT/build/firefox-l10n"
PACKS="$OUT/langpacks"
build_langpack=(python3 -I "$REPO_ROOT/scripts/build-langpack.py" --tree "$TREE")

# A pack an earlier run left would be listed with this run's.
rm -rf "$PACKS"

# The directories of l10n/, as build-langpack.py --check lists them.
locales=()
if [[ -d l10n ]]; then
  shopt -s nullglob dotglob
  for dir in l10n/*/; do
    locales+=("$(basename "$dir")")
  done
  shopt -u nullglob dotglob
fi
if ((${#locales[@]} == 0)); then
  echo "==> No language packs: l10n/ holds no translations"
  exit 0
fi
echo "==> Language packs for ${locales[*]}"

revision="$(python3 -I -c '
import json, sys

with open(sys.argv[1]) as file:
    pinned = json.load(file)
revisions = {}
for locale in sys.argv[2:]:
    if locale not in pinned:
        sys.exit(
            f"error: l10n/{locale} is a language Mozilla does not ship for this Firefox "
            f"({sys.argv[1]} does not list it), so there are no translations of "
            "Firefox to build its pack from"
        )
    revisions.setdefault(pinned[locale]["revision"], []).append(locale)
if len(revisions) != 1:
    found = "; ".join(
        revision + " for " + " ".join(names) for revision, names in revisions.items()
    )
    sys.exit(f"error: {sys.argv[1]} gives the languages different revisions: {found}")
print(*revisions)
' "$TREE/browser/locales/l10n-changesets.json" "${locales[@]}")"

echo "==> Fetching Mozilla's translations at $revision from $REMOTE"
rm -rf "$MOZILLA"
git -c core.autocrlf=false init -q "$MOZILLA"
git -C "$MOZILLA" remote add origin "$REMOTE"
git -C "$MOZILLA" sparse-checkout set --cone "${locales[@]}"
# The repository holds every language Mozilla ships. Without blobs, the fetch
# brings the commit's trees, and the checkout asks for the files of the
# directories above alone.
git -C "$MOZILLA" fetch -q --depth 1 --filter=blob:none origin "$revision"
git -C "$MOZILLA" checkout -q FETCH_HEAD
actual="$(git -C "$MOZILLA" rev-parse HEAD)"
if [[ "$actual" != "$revision" ]]; then
  echo "error: fetched $actual from $REMOTE, and the tree pins $revision" >&2
  exit 1
fi
for locale in "${locales[@]}"; do
  if [[ ! -d "$MOZILLA/$locale" ]]; then
    echo "error: $REMOTE has no $locale at $revision" >&2
    exit 1
  fi
done

echo "==> Checking every translation is there and current"
"${build_langpack[@]}" --check --strict --l10n-base "$MOZILLA"

for locale in "${locales[@]}"; do
  "${build_langpack[@]}" --locale "$locale" --l10n-base "$MOZILLA" \
    --version "$SVAL_RELEASE_VERSION" --out "$PACKS"
done
"${build_langpack[@]}" --list "$PACKS/packs.json"

python3 -I -c '
import json, os, sys

packs, version, *locales = sys.argv[1:]
want = sorted(["packs.json", *(f"{locale}.xpi" for locale in locales)])
have = sorted(os.listdir(packs))
if have != want:
    sys.exit("error: %s holds %s and should hold %s" % (packs, " ".join(have), " ".join(want)))
with open(os.path.join(packs, "packs.json")) as file:
    listing = json.load(file)
if listing["version"] != version:
    sys.exit("error: packs.json is for %s, and the release is %s" % (listing["version"], version))
listed = sorted((pack["locale"], pack["file"]) for pack in listing["packs"])
if listed != sorted((locale, f"{locale}.xpi") for locale in locales):
    sys.exit("error: packs.json lists %s, and l10n/ holds %s" % (listed, " ".join(locales)))
' "$PACKS" "$SVAL_RELEASE_VERSION" "${locales[@]}"
echo "==> $PACKS holds ${#locales[@]} language packs for $SVAL_RELEASE_VERSION"
