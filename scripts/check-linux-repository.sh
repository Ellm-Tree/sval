#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Check that an installed Sval .deb or .rpm added Sval's repository, that the
# package manager can read it, that installing Sval again doesn't add back a
# repository the user deleted, that uninstalling Sval removes the one the
# package added, and that installing leaves alone one the user added.
# scripts/release-build.sh runs it in a clean container, as root, after
# installing the package. It uninstalls Sval.
#
# Usage: check-linux-repository.sh <package> <published>
#
# <published> is yes when download.sval.app has the repository the package
# adds. The regular release repository is empty until its first release.
set -eu

package="$1"
published="$2"
key=/usr/share/sval/sval-archive-keyring.asc

fail() {
  echo "error: $*" >&2
  exit 1
}

case "$package" in
  *.deb)
    file=/etc/apt/sources.list.d/sval.sources
    url=https://download.sval.app/apt
    refresh() {
      # A clean Debian has no certificates to check download.sval.app's with.
      apt-get install -y -qq ca-certificates > /dev/null &&
        apt-get update -qq -o APT::Update::Error-Mode=any &&
        apt-cache policy sval | grep -F "$url"
    }
    install() { dpkg -i "$package" > /dev/null; }
    reinstall() { install; }
    uninstall() { apt-get remove -y -qq sval > /dev/null; }
    ;;
  *.rpm)
    url=https://download.sval.app/rpm
    if rpm -q --provides sval | grep -E '^lib.*\.so'; then
      fail "the package provides its own copies of libraries to other apps"
    fi
    install() { rpm -i --nosignature "$package"; }
    reinstall() { rpm -U --nosignature --replacepkgs "$package"; }
    uninstall() { rpm -e sval; }
    if [ -d /etc/zypp/repos.d ]; then
      file=/etc/zypp/repos.d/sval.repo
      refresh() { zypper --non-interactive --gpg-auto-import-keys refresh "$(sed -n 's/^name=//p' "$file")"; }
    else
      file=/etc/yum.repos.d/sval.repo
      # skip_if_unavailable would pass a repository dnf can't read.
      refresh() {
        id="$(sed -n 's/^name=//p' "$file")"
        dnf -y --setopt="$id.skip_if_unavailable=0" --repo="$id" makecache &&
          dnf --repo="$id" repoquery sval | grep sval
      }
    fi
    ;;
  *) fail "$package is no .deb or .rpm" ;;
esac

grep -qsF "$key" "$file" || fail "installing Sval added no $file"
[ -s "$key" ] || fail "the package carries no $key"
if [ "$published" = yes ]; then
  refresh || fail "the package manager can't read the repository in $file"
fi

rm "$file"
reinstall
[ ! -e "$file" ] || fail "installing Sval again added back the deleted $file"

uninstall
install
[ -e "$file" ] || fail "installing Sval after uninstalling it added no $file"
uninstall
[ ! -e "$file" ] || fail "uninstalling Sval left $file"

echo "# $url" > "$file"
install
[ "$(cat "$file")" = "# $url" ] || fail "installing Sval changed the user's own $file"
uninstall
[ -e "$file" ] || fail "uninstalling Sval removed the user's own $file"
echo "==> $(basename "$package") adds and removes Sval's repository"
