# shellcheck shell=bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Choose the Gecko an artifact build runs on. scripts/build.sh sources this in
# artifact mode only, after writing the tree's mozconfig, with REPO_ROOT, SRC,
# TARGET and GECKO_SOURCE_FILE set. Nothing here reaches a compiled Gecko, so
# scripts/gecko-key.sh leaves this file out of the key.
#
# An artifact build runs on Sval's Gecko, and on no other: Sval's front end
# calls native code that only Sval's Gecko has, and Sval deletes modules that
# Mozilla's Gecko loads at startup.
#
# It takes the package published under this tree's key (scripts/gecko-key.sh).
# A tree whose key is unpublished changes something native, and its Gecko does
# not exist until a CI run compiles it. Such a tree runs on the Gecko of the
# commit where it leaves origin/main, which CI published when that commit
# merged, without this tree's native changes. SVAL_GECKO_SOURCE=tree fails
# instead, as CI's builds do. SVAL_GECKO_KEY names a published Gecko to use in
# place of this tree's own, for bisecting or for trying another package.
# Linux and Windows x86_64 and macOS on Apple silicon and Intel are published.
# SVAL_GECKO_DIR names a directory to take the packages from, laid out as
# scripts/stage-gecko.sh leaves one, which is how a build without access to
# Sval's registry runs on a Gecko it compiled itself (SVAL_MODE=gecko).
#
# The choice is written to GECKO_SOURCE_FILE as the key used, then this
# tree's own key.

want="${SVAL_GECKO_SOURCE:-auto}"
case "$want" in
  auto | tree) ;;
  *)
    echo "error: unknown SVAL_GECKO_SOURCE '$want' (expected auto or tree)" >&2
    exit 1
    ;;
esac
state="${MOZBUILD_STATE_PATH:-$HOME/.mozbuild}"
sep=":"
case "$TARGET" in
  host)
    case "$(uname -s):$(uname -m)" in
      Linux:x86_64) platform=linux64 ;;
      MSYS_NT*:x86_64 | MINGW*:x86_64)
        # mach is a Windows Python here: it splits MOZ_ARTIFACT_FILE on ";"
        # and reads C:/ paths, which MozillaBuild's bash reads too.
        platform=win64
        sep=";"
        ;;
      Darwin:arm64) platform=macos-aarch64 ;;
      Darwin:x86_64) platform=macos-x86_64 ;;
      *)
        echo "error: Sval publishes no Gecko for $(uname -s) $(uname -m); build one with SVAL_MODE=gecko" >&2
        exit 1
        ;;
    esac
    ;;
  *) platform="$TARGET" ;;
esac

# fetch_key <key>: fetch the packages for <key> into dir, and set dir. Exits
# with fetch-gecko.sh's status 3 when they are not published.
fetch_key() {
  dir="${SVAL_GECKO_DIR:-$state/sval-gecko/$platform/$1}"
  if [[ "$platform" == win64 && "$sep" == ";" ]]; then
    dir="$(cygpath -m "$dir")"
  fi
  "$REPO_ROOT/scripts/fetch-gecko.sh" "$platform" "$1" "$dir"
}

own="$("$REPO_ROOT/scripts/gecko-key.sh")"
key="${SVAL_GECKO_KEY:-$own}"
status=0
fetch_key "$key" || status=$?
if [[ "$status" == 3 ]]; then
  base=""
  if [[ "$want" == auto && -z "${SVAL_GECKO_KEY:-}" ]]; then
    echo "==> No Sval Gecko is published for $platform under this tree's key $key" >&2
    base="$(git -C "$REPO_ROOT" merge-base HEAD origin/main 2>/dev/null || true)"
  fi
  if [[ -n "$base" ]]; then
    key="$("$REPO_ROOT/scripts/gecko-key.sh" "$base")"
    status=0
    fetch_key "$key" || status=$?
    if [[ "$status" == 0 ]]; then
      echo "==> warning: building on origin/main's Gecko at ${base:0:12}, key $key, which lacks this tree's native changes" >&2
    fi
  fi
fi
case "$status" in
  0) ;;
  3)
    echo "error: no Sval Gecko is published for $platform under key $key." >&2
    if [[ "$want" == tree ]]; then
      echo "       SVAL_GECKO_SOURCE=tree needs this tree's own Gecko, which a CI run publishes." >&2
    else
      echo "       Wait for CI to publish it, or set SVAL_GECKO_KEY to a published key." >&2
      echo "       Without access to Sval's registry, build one with SVAL_MODE=gecko and" >&2
      echo "       scripts/stage-gecko.sh, and name it in SVAL_GECKO_DIR." >&2
    fi
    exit 1
    ;;
  *) exit "$status" ;;
esac

# A key changes with every native change, so fetched keys fill a disk unless
# capped. Each use marks its key recent; the four used last stay, and so does
# any used in the last six hours, which covers a build still running beside
# this one. fetch-gecko.sh fetches any other on demand.
if [[ -z "${SVAL_GECKO_DIR:-}" ]]; then
  touch "$dir"
  cache="$(dirname "$dir")"
  ls -t "$cache" | tail -n +5 | while read -r old; do
    if [[ -n "$(find "$cache/$old" -maxdepth 0 -mmin +360)" ]]; then
      rm -rf "${cache:?}/$old"
    fi
  done
fi

# mach installs the symbols in dist/crashreporter-symbols
# (--enable-artifact-build-symbols in mozconfig.artifact), where the test
# harnesses read a crash's stack from by default.
files="$dir/target.common.tests.tar.zst$sep$dir/target.xpt_artifacts.zip$sep$dir/target.crashreporter-symbols.zip"
case "$platform" in
  linux64) files="$dir/target.tar.xz$sep$files" ;;
  win64) files="$dir/target.zip$sep$files" ;;
  # A macOS package carries the updater framework in an archive of its own.
  macos-*) files="$dir/target.dmg$sep$files$sep$dir/target.update_framework_artifacts.zip" ;;
esac
export MOZ_ARTIFACT_FILE="$files"
echo "==> Gecko: sval (key $key)"
printf 'sval %s %s\n' "$key" "$own" > "$GECKO_SOURCE_FILE"

# mach installs the Gecko binaries only in a full build. A fast build
# (SVAL_FASTER) keeps the ones the object directory has, while mach still
# reconfigures when the mozconfig changed, so the front end follows the Gecko
# chosen here. A front end built for one Gecko can abort the browser at startup
# on another Gecko's binaries. So a fast build on a Gecko other than the last
# full build's builds in full, and a full build that succeeds records its Gecko
# in the object directory.
gecko="sval $key"
objdir="$SRC/$(sed -n 's|^mk_add_options MOZ_OBJDIR=@TOPSRCDIR@/||p' "$SRC/mozconfig" | tail -n 1)"
if [[ "${SVAL_FASTER:-0}" == 1 && "$(cat "$objdir/.sval-gecko-installed" 2>/dev/null)" != "$gecko" ]]; then
  echo "==> The Gecko differs from this object directory's last full build: building in full"
  SVAL_FASTER=0
fi
if [[ "${SVAL_FASTER:-0}" != 1 ]]; then
  rm -f "$objdir/.sval-gecko-installed"
  trap '[[ $? -eq 0 ]] && printf "%s\n" "$gecko" > "$objdir/.sval-gecko-installed"' EXIT
fi
