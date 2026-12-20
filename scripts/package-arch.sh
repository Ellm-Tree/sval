#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Write the sval-bin package for Arch Linux: a PKGBUILD and the files it
# installs, from packaging/linux. The PKGBUILD names the release's Linux
# tarball on download.sval.app and pins the tarball's checksum.
#
# Usage: ./scripts/package-arch.sh <version> <out-dir> [<tarball>]
#
# <version> is the release's version, such as 0.1.0-rc.12. Given <tarball>,
# the release's own build before it is published, the checksum is the
# tarball's and the tarball is copied into <out-dir>, where makepkg takes it
# in place of downloading it. Without it, the checksum comes from the
# published release's SHA256SUMS, whose signature this script checks against
# Sval's release key first.

set -euo pipefail

if [[ $# -ne 2 && $# -ne 3 ]]; then
  echo "usage: $0 <version> <out-dir> [<tarball>]" >&2
  exit 1
fi
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="$1"
mkdir -p "$2"
out="$(cd "$2" && pwd)"

host="https://download.sval.app"
fingerprint="294F1F3783E6A345616DF757007BAE8150D98CEE"
tarball="sval-${version}-linux-x86_64.tar.xz"

if [[ $# -eq 3 ]]; then
  cp "$3" "$out/$tarball"
  tarball_sum="$(sha256sum "$out/$tarball" | cut -d' ' -f1)"
else
  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  export GNUPGHOME="$work/gnupg"
  mkdir -m 700 "$GNUPGHOME"
  curl -fsSL -o "$work/keyring.asc" "$host/sval-archive-keyring.asc"
  gpg --quiet --import "$work/keyring.asc"
  curl -fsSL -o "$work/SHA256SUMS" "$host/releases/$version/SHA256SUMS"
  curl -fsSL -o "$work/SHA256SUMS.asc" "$host/releases/$version/SHA256SUMS.asc"
  if ! gpg --status-fd 1 --verify "$work/SHA256SUMS.asc" "$work/SHA256SUMS" 2>/dev/null |
    grep -q "^\[GNUPG:\] VALIDSIG $fingerprint "; then
    echo "SHA256SUMS for $version is not signed by Sval's release key" >&2
    exit 1
  fi
  tarball_sum="$(awk -v name="$tarball" '$2 == name { print $1 }' "$work/SHA256SUMS")"
fi
if [[ ! $tarball_sum =~ ^[0-9a-f]{64}$ ]]; then
  echo "SHA256SUMS for $version lists no $tarball" >&2
  exit 1
fi

# pacman orders 0.1.0rc12 before 0.1.0, and allows no hyphen in a version.
pkgver="$(sed -E 's/-([a-z]+)\.?([0-9]+)$/\1\2/' <<<"$version")"
if [[ $pkgver == *-* ]]; then
  echo "can't make a pacman version of $version" >&2
  exit 1
fi

linux="$REPO_ROOT/packaging/linux"
cp "$linux/debian/sval.desktop" "$out/app.sval.sval.desktop"
cp "$linux/debian/sval-agent.desktop" "$linux/debian/sval-peek.desktop" \
  "$linux/debian/sval-pip.desktop" \
  "$linux/debian/app.sval.sval.xml" "$linux/debian/package-prefs.js" \
  "$linux/arch/distribution.ini" "$out/"
cp "$REPO_ROOT/LICENSES/AdditionRef-sval-app-store.txt" "$out/"

sums="'$tarball_sum'"
for file in app.sval.sval.desktop sval-agent.desktop sval-peek.desktop \
  sval-pip.desktop app.sval.sval.xml distribution.ini package-prefs.js \
  AdditionRef-sval-app-store.txt; do
  sums+=$'\n'"            '$(sha256sum "$out/$file" | cut -d' ' -f1)'"
done

python3 -I - "$linux/arch/PKGBUILD.in" "$out/PKGBUILD" "$version" "$pkgver" "$sums" <<'EOF'
import sys
template, target, srcver, pkgver, sums = sys.argv[1:]
text = open(template).read()
for key, value in (("@SRCVER@", srcver), ("@PKGVER@", pkgver), ("@SHA256SUMS@", sums)):
    if key not in text:
        sys.exit(f"{template} has no {key}")
    text = text.replace(key, value)
open(target, "w").write(text)
EOF

# Only the AUR reads .SRCINFO, and the AUR gets the published release's
# PKGBUILD. makepkg refuses to run as root, as a release build does.
if [[ $# -eq 2 ]] && command -v makepkg >/dev/null; then
  (cd "$out" && makepkg --printsrcinfo >.SRCINFO)
fi
ls -la "$out"
