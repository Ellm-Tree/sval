#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Package the built tree with `mach package` and check that the package holds
# Sval's own files.
#
# The package manifest (browser/installer/package-manifest.in) copies only the
# files it names, so a file Sval adds that the manifest does not name is left
# out of the package without an error. A package missing app-sval-prefs.js is
# Firefox with Firefox's defaults: telemetry and everything else Sval switches
# off comes back on. Artifact and full builds both package, so this runs
# against whatever `scripts/build.sh` produced.
#
# Usage: ./scripts/check-package.sh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=scripts/lib/launch.sh
source "$REPO_ROOT/scripts/lib/launch.sh"
SRC="$REPO_ROOT/build/firefox"
cd "$SRC"

# A package needs the Gecko compiled from its own tree. An artifact build on
# origin/main's Gecko (scripts/artifact-gecko.sh) runs this tree's front end
# without its native changes, and front-end code that calls them throws. A
# full build leaves no .sval-gecko-source.
if [[ -f .sval-gecko-source ]]; then
  read -r _ gecko_key own_key < .sval-gecko-source
  if [[ "$gecko_key" != "$own_key" ]]; then
    echo "error: this build runs on Gecko key $gecko_key, and a package needs this tree's own, $own_key." >&2
    echo "       Rebuild with SVAL_GECKO_SOURCE=tree ./scripts/build.sh; it says why it cannot." >&2
    exit 1
  fi
fi

log="$(mktemp)"
work="$(mktemp -d)"
trap 'rm -f "$log"; rm -rf "$work"' EXIT

"$REPO_ROOT/scripts/stage-sval-mcp.sh"
"$REPO_ROOT/scripts/stage-sval-folder.sh"
"$REPO_ROOT/scripts/stage-sval-direct.sh"
"$REPO_ROOT/scripts/stage-sval-tailnet.sh"
"$REPO_ROOT/scripts/stage-sval-window.sh"

echo "==> Packaging"
./mach package 2>&1 | tee "$log"

failed=0
if grep -q 'Missing file(s)' "$log"; then
  echo "error: the package manifest names files the build did not produce:" >&2
  grep 'Missing file(s)' "$log" | sed 's/^/  /' >&2
  failed=1
fi

dist="$(./mach environment --format=json | python3 -c 'import json,sys; print(json.load(sys.stdin)["topobjdir"])')/dist"
pkg="$(ls -t "$dist"/*.tar.xz "$dist"/*.dmg "$dist"/*.zip 2>/dev/null \
  | grep -v -e xpt_artifacts -e update_framework_artifacts -e crashreporter-symbols -e '\.tests\.' | head -1 || true)"
if [[ -z "$pkg" ]]; then
  echo "error: mach package left no package in $dist" >&2
  exit 1
fi
echo "==> Checking $pkg"

# Unpack the package's app directory into $work, whatever the platform's format.
case "$pkg" in
  *.tar.xz) tar -xJf "$pkg" -C "$work" ;;
  *.zip) unzip -q "$pkg" -d "$work" ;;
  *.dmg) copy_app_from_dmg "$pkg" "$work" ;;
esac

omni="$(find "$work" -path '*/browser/omni.ja' | head -1)"
if [[ -z "$omni" ]]; then
  echo "error: no browser/omni.ja in $pkg" >&2
  exit 1
fi
# A PGO build preloads the entries its profile run read, ahead of the jar's
# central directory, which unzip reports as a damaged zip. mozpack reads it.
entries="$(./mach python -c 'import sys; from mozpack.mozjar import JarReader; print("\n".join(JarReader(sys.argv[1]).entries))' "$omni")"
files="$(cd "$work" && find . -type f)"

# A PGO compile packages each jar with the entries its profile run read first,
# preloaded, from the jar log (mozconfig.gecko). The packager skips a jar log
# it cannot find (packager.mk), so a jar that preloads nothing means the jar
# log never reached the packager.
profile_use="$(./mach python -c 'import buildconfig; print(buildconfig.substs.get("MOZ_PROFILE_USE") or "")' | tail -1)"
if [[ -n "$profile_use" ]]; then
  for jar in "$omni" "$(dirname "$(dirname "$omni")")/omni.ja"; do
    if ! ./mach python -c 'import sys; from mozpack.mozjar import JarReader; sys.exit(0 if JarReader(sys.argv[1]).last_preloaded else 1)' "$jar"; then
      echo "error: ${jar#"$work"/} preloads nothing: the compile had no jar log" >&2
      failed=1
    fi
  done
fi

require_entry() {
  if ! grep -qx "$1" <<<"$entries"; then
    echo "error: browser/omni.ja lacks $1" >&2
    failed=1
  fi
}
require_entry defaults/preferences/app-sval-prefs.js
require_entry defaults/preferences/app-sval-firefox-ui.js
require_entry defaults/sval-permissions

# GTK draws a window's icon from these; macOS and Windows take theirs from the
# bundle and the executable.
if [[ "$pkg" == *.tar.xz ]]; then
  for size in 16 32 48 64 128 256 512; do
    if ! grep -q "/browser/chrome/icons/default/default$size.png\$" <<<"$files"; then
      echo "error: $pkg lacks browser/chrome/icons/default/default$size.png" >&2
      failed=1
    fi
  done
fi

# Sval's own programs sit beside the browser binary: the shim agents launch,
# where Sval's agent settings point them, and the shared-folder and Tailscale
# access helpers, which the browser starts from there. Each carries the
# package's build id, so Sval can tell which build it came from.
platform_ini="$(cd "$work" && find . -name platform.ini | head -1)"
build_id="$(sed -n 's/^BuildID=//p' "$work/$platform_ini" | head -1)"

# An instrumented build's package leaves Sval's programs out: its manifest
# names them only outside MOZ_PROFILE_GENERATE, and nothing ships that package.
profile_generate="$(./mach python -c 'import buildconfig; print(buildconfig.substs.get("MOZ_PROFILE_GENERATE") or "")' | tail -1)"

# `mach buildsymbols` runs after this and dumps the symbols from the library in
# the objdir, which make links again when buildid.h changed since the last
# link. A library linked with another build id than the .ini files carry, which
# the package holds as gToolkitBuildID, therefore means symbols for a library
# other than the packaged one. An artifact build takes its library from a
# package built earlier, with a build id of its own, and an instrumented
# build publishes no symbols.
if [[ -z "$profile_generate" && ! -f .sval-gecko-source ]]; then
  xul="$(cd "$work" && find . -type f \( -name libxul.so -o -name xul.dll -o -name XUL \) | head -1)"
  if [[ -z "$xul" ]]; then
    echo "error: $pkg lacks libxul" >&2
    failed=1
  elif [[ -z "$build_id" ]] || ! LC_ALL=C grep -aqF "$build_id" "$work/$xul"; then
    echo "error: $xul does not carry the package's build id ${build_id:-(none)}" >&2
    failed=1
  fi
fi

if [[ -z "$profile_generate" ]]; then
  programs=(sval-mcp sval-folder sval-direct sval-tailnet)
  # sval-window itself carries no build id: the library beside it does.
  case "$pkg" in *linux*) programs+=(libsval-window.so) ;; esac
  for program in "${programs[@]}"; do
    found="$(cd "$work" && find . -type f \( -name "$program" -o -name "$program.exe" \) | head -1)"
    if [[ -z "$found" ]]; then
      echo "error: $pkg lacks $program" >&2
      failed=1
      continue
    fi
    case "$pkg" in
      *.dmg) beside="*.app/Contents/MacOS/$program" ;;
      *) beside="$(dirname "$platform_ini")/$program*" ;;
    esac
    # shellcheck disable=SC2053 # $beside is a glob on purpose.
    if [[ "$found" != $beside ]]; then
      echo "error: $program is at $found, away from the browser binary" >&2
      failed=1
    fi
    if [[ -z "$build_id" ]] || ! LC_ALL=C grep -aqF "$build_id" "$work/$found"; then
      echo "error: $found does not carry the package's build id ${build_id:-(none)}" >&2
      failed=1
    fi
    # Built without the ts_omit_logtail tag, the helper carries tsnet's log
    # uploader, whose failure message is the marker. The host name alone is
    # no marker: on Linux and Windows tlsdial names it in a check that dials
    # nothing.
    if [[ "$program" == sval-tailnet ]] && LC_ALL=C grep -aqF 'log upload of %d bytes' "$work/$found"; then
      echo "error: $found carries tsnet's log upload: it was built without ts_omit_logtail" >&2
      failed=1
    fi
  done
fi

# A compiled Windows Gecko carries the MSVC runtime beside its own DLLs; without
# it, nothing in the package starts on a machine lacking Microsoft's
# redistributable.
if [[ "$pkg" == *.zip ]]; then
  for dll in vcruntime140.dll vcruntime140_1.dll msvcp140.dll; do
    if ! grep -q "/$dll\$" <<<"$files"; then
      echo "error: $pkg lacks $dll" >&2
      failed=1
    fi
  done
fi

if [[ "$failed" != 0 ]]; then
  exit 1
fi
echo "==> The package holds Sval's files"
