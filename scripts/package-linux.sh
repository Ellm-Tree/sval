#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Repackage a Linux build's tarball as a .deb and an .rpm, with Mozilla's own
# repackagers (`mach repackage deb|rpm`) and Sval's templates in
# packaging/linux. Run it in the patched tree's checkout, on Linux, with
# dpkg-buildpackage, debhelper and rpmbuild installed.
#
# The repackagers name the package after application.ini's RemotingName and
# look for the application under its Name, lowercased, both "sval", which is
# also the tarball's top directory, MOZ_APP_NAME (mozconfig).
#
# Each package adds Sval's signed repository when it is installed, from
# packaging/linux/repository, so a downloaded package gets updates.
#
# Usage: ./scripts/package-linux.sh <tarball> <version> <build-number> <channel> <out-dir>
#
# <version> is the package version, a plain X.Y.Z, and <build-number> tells
# apart two packages of one version. <channel> is release or beta
# (scripts/release-channel.sh), and names the repository the packages add.

set -euo pipefail

if [[ $# -ne 5 ]]; then
  echo "usage: $0 <tarball> <version> <build-number> <channel> <out-dir>" >&2
  exit 1
fi
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tarball="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
version="$2"
build_number="$3"
case "$4" in
  release) suite=stable id=sval path="" ;;
  beta) suite=beta id=sval-beta path=beta/ ;;
  *) echo "error: the channel is release or beta, not $4" >&2; exit 1 ;;
esac
mkdir -p "$5"
out="$(cd "$5" && pwd)"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cp -R "$REPO_ROOT/packaging/linux/debian" "$REPO_ROOT/packaging/linux/rpm" "$work/"
repository="$REPO_ROOT/packaging/linux/repository"
cp "$repository/sval-archive-keyring.asc" "$work/debian/"
cp "$repository/sval-archive-keyring.asc" "$work/rpm/"
sed "s|@SUITE@|$suite|" "$repository/sval.sources.in" > "$work/debian/sval.sources"
sed -e "s|@ID@|$id|" -e "s|@PATH@|$path|" "$repository/sval.repo.in" > "$work/rpm/sval.repo"

cd "$REPO_ROOT/build/firefox"
./mach --no-interactive repackage deb \
  --input "$tarball" --output "$out/sval.deb" --arch x86_64 \
  --version "$version" --build-number "$build_number" \
  --templates "$work/debian" \
  --product sval --release-type release

# rpm.py copies any locale's langpack RPM into UPLOAD_DIR. Sval ships none.
mkdir -p "$work/langpacks" "$work/upload"
UPLOAD_DIR="$work/upload" ./mach --no-interactive repackage rpm \
  --input "$tarball" --input-xpi-dir "$work/langpacks" \
  --output "$out/sval.rpm" --arch x86_64 \
  --version "$version" --build-number "$build_number" \
  --templates "$work/rpm" \
  --product sval --release-type release

ls -la "$out/sval.deb" "$out/sval.rpm"
