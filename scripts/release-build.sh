#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Build a release's Linux or Windows packages on a Docker host, a clean
# machine reset before every build. It builds the
# image from .forgejo/docker, the engine from engine/, then the platform with
# scripts/release-compile.sh, and checks the packages before handing them on.
# Each platform is a build of its own, so one platform's failure costs no other
# platform's build.
#
# Usage: ./scripts/release-build.sh PLATFORM OUT
#   PLATFORM is linux64 or win64,
#   with the environment release-compile.sh documents, and
#   SVAL_PACKAGES_TOKEN  write:package on the Sval organisation, which
#                        publishes each platform's symbols
#   SVAL_RELEASE_TAG     the tag being built, which the checkout holds
#   SVAL_PGO_PROFRAW     for win64, the tag's release run's artifact
#                        pgo-win64-profile, unzipped: its raw PGO profiles
#                        and jar log as one .tar.gz, in a directory mounted where it is
#   SVAL_SIGNING_TOKEN_COMMAND
#                        for win64, a command that prints a Google Cloud access
#                        token for scripts/sign-windows.sh, with
#                        WINDOWS_SIGNING_KEY, WINDOWS_SIGNING_CERTS,
#                        EVS_ACCOUNT_NAME and EVS_PASSWORD; without it the
#                        Windows files are unsigned
#
# OUT gets PLATFORM/, as release-compile.sh fills it, and linux64/ also gets
# source-mpl.tar.xz, the source of the MPL 2.0 files (scripts/mpl-source.py),
# and langpacks/, the release's language packs, when the checkout has
# translations (scripts/release-langpacks.sh).
set -euo pipefail

PLATFORM="${1:?usage: $0 PLATFORM OUT}"
OUT="${2:?usage: $0 PLATFORM OUT}"
case "$PLATFORM" in
  linux64 | win64) ;;
  *) echo "error: PLATFORM is linux64 or win64, not $PLATFORM" >&2; exit 2 ;;
esac
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PARENT="$(dirname "$REPO_ROOT")"
cd "$REPO_ROOT"
mkdir -p "$OUT" "$PARENT/mozbuild"
OUT="$(cd "$OUT" && pwd)"
image="sval-release-build:$$"
TREE=/builds/sval
# One build id for every step: each `mach build` otherwise writes a new one
# into buildid.h (build/variables.py), which relinks libxul after the package
# is made, so the .ini files' BuildID and the symbols would describe a build
# other than the one that ships. It comes from the tag, so macOS's compile
# carries the same one.
MOZ_BUILD_DATE="$(./scripts/release-build-date.sh "${SVAL_RELEASE_TAG:?}")"
export MOZ_BUILD_DATE

echo "==> Building the image"
docker build --pull \
  --platform linux/amd64 --provenance=false --sbom=false \
  --build-context repo=. \
  -t "$image" .forgejo/docker

# The checkout is mounted in the container at /builds/sval, and the key file
# and OUT are mounted where the environment names them. win64's compile reads
# a profile its instrumented build wrote in Sval/sval's release workflow, and
# a profile names each file-local function by its source's path, so both
# compile at that one path. clang-cl parses an argument starting with "/" as
# an option where it can, so a tree under, say, /w is taken for the /w flag
# when midl.py preprocesses an IDL file from it; Mozilla's own win64
# compiles build under /builds.
#
# Every step shares one mozbuild state directory, beside the checkout, for the
# toolchains configure downloads: signing rebuilds the installer and
# staging makes the update with them. A compile job needs about 2 GB. Only the signing step's container is given the signing
# credentials, and only the symbols step's the registry token, as extra
# arguments to run. The container runs as root over
# checkouts the runner's user owns, which git refuses unless it is told the
# directories are safe.
run() {
  local script="$1"
  shift
  docker run --rm \
    -v "$REPO_ROOT:$TREE" -w "$TREE" \
    -e GIT_CONFIG_COUNT=1 -e GIT_CONFIG_KEY_0=safe.directory -e GIT_CONFIG_VALUE_0='*' \
    -v "$OUT:$OUT" \
    -v "$SVAL_SAFEBROWSING_KEYFILE:$SVAL_SAFEBROWSING_KEYFILE:ro" \
    -v "$SVAL_GOOGLE_DRIVE_SECRET_FILE:$SVAL_GOOGLE_DRIVE_SECRET_FILE:ro" \
    ${SVAL_PGO_PROFRAW:+-v "$SVAL_PGO_PROFRAW:$SVAL_PGO_PROFRAW:ro"} \
    -e SVAL_RELEASE_VERSION -e SVAL_BUILD_NUMBER -e SVAL_SAFEBROWSING_KEYFILE -e MOZ_BUILD_DATE \
    -e SVAL_GOOGLE_DRIVE_SECRET_FILE \
    -e SVAL_PGO_PROFRAW \
    -v "$PARENT/mozbuild:/mozbuild" \
    -e SVAL_GECKO_JOBS=14 \
    "$@" "$image" bash -c "$script"
}

echo "==> Engine, upstream and patches"
run './scripts/build-core-wasm.sh && ./scripts/fetch-upstream.sh && ./scripts/apply-patches.sh'
# The language packs are the same for every platform, so one build makes
# them, and before its compile: a missing or stale translation fails the
# release here.
if [[ "$PLATFORM" == linux64 ]]; then
  echo "==> Language packs"
  run "./scripts/release-langpacks.sh $OUT/$PLATFORM"
fi
# The machine's memory, swap and disk in use through the compile, sampled
# every 5 seconds, printed every 5 minutes and as peaks at the end: a full-LTO
# link holds the most memory of any step, and the machine is sized by it.
watch_resources() {
  local peak_ram=0 peak_swap=0 peak_disk=0 ram swap disk i=0
  trap 'echo "==> Peak while compiling: $peak_ram MB of RAM, $peak_swap MB of swap, $peak_disk MB of disk"; exit 0' TERM
  while true; do
    read -r ram swap < <(awk '/^MemTotal:/ {t = $2} /^MemAvailable:/ {a = $2}
      /^SwapTotal:/ {st = $2} /^SwapFree:/ {sf = $2}
      END {print int((t - a) / 1024), int((st - sf) / 1024)}' /proc/meminfo)
    disk="$(df -Pm "$REPO_ROOT" | awk 'NR == 2 {print $3}')"
    ((ram > peak_ram)) && peak_ram=$ram
    ((swap > peak_swap)) && peak_swap=$swap
    ((disk > peak_disk)) && peak_disk=$disk
    if ((i % 60 == 0)); then
      echo "resources: $ram MB of RAM, $swap MB of swap, $disk MB of disk in use"
    fi
    i=$((i + 1))
    sleep 5 &
    wait $!
  done
}
watch_resources &
watcher=$!
status=0
run "./scripts/release-compile.sh build $PLATFORM $OUT/$PLATFORM" || status=$?
kill -TERM "$watcher"
wait "$watcher" || true
((status == 0)) || exit "$status"
run "./scripts/release-compile.sh symbols $PLATFORM $OUT/$PLATFORM" -e SVAL_PACKAGES_TOKEN
# The token is made after the compile, which outlasts its hour.
if [[ "$PLATFORM" == win64 && -n "${SVAL_SIGNING_TOKEN_COMMAND:-}" ]]; then
  GOOGLE_CLOUD_ACCESS_TOKEN="$(bash -c "$SVAL_SIGNING_TOKEN_COMMAND")"
  export GOOGLE_CLOUD_ACCESS_TOKEN
fi
run "./scripts/release-compile.sh sign $PLATFORM $OUT/$PLATFORM" \
  -e GOOGLE_CLOUD_ACCESS_TOKEN -e WINDOWS_SIGNING_KEY -e WINDOWS_SIGNING_CERTS \
  -e EVS_ACCOUNT_NAME -e EVS_PASSWORD
run "./scripts/release-compile.sh stage $PLATFORM $OUT/$PLATFORM"
if [[ "$PLATFORM" == linux64 ]]; then
  run "python3 scripts/mpl-source.py \"\$SVAL_RELEASE_VERSION\" $OUT/$PLATFORM/source-mpl.tar.xz"
fi
docker image rm "$image" > /dev/null

# sync-files.sh stands an empty module in for a missing engine, and a release
# carrying it would install and then never sync.
echo "==> Checking the package carries the engine"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
if [[ "$PLATFORM" == linux64 ]]; then
  omni="$(tar -tJf "$OUT/linux64/target.tar.xz" | grep '/browser/omni\.ja$')"
  tar -xJf "$OUT/linux64/target.tar.xz" -C "$work" "$omni"
  mv "$work/$omni" "$work/omni.ja"
else
  unzip -p "$OUT/win64/target.zip" '*/browser/omni.ja' > "$work/omni.ja"
fi
# A PGO build preloads the entries its profile run read, ahead of the jar's
# central directory, which unzip reports as a damaged zip. The tree's mozpack
# reads it.
size="$(python3 -I -c '
import sys
sys.path.insert(0, sys.argv[1])
from mozpack.mozjar import JarReader
entry = JarReader(sys.argv[2]).entries.get("chrome/browser/content/browser/sval/sval_core_bg.wasm")
print(entry["uncompressed_size"] if entry else "")
' "$REPO_ROOT/build/firefox/python/mozbuild" "$work/omni.ja")"
echo "sval_core_bg.wasm: ${size:-missing} bytes"
if [[ "${size:-0}" -le 100000 ]]; then
  echo "error: the package carries no real engine" >&2
  exit 1
fi
if [[ "$PLATFORM" == win64 ]]; then
  echo "==> $OUT holds the release's Windows packages"
  exit 0
fi

# Each Linux package on a clean system of its kind: the package manager
# resolves its dependencies, and the browser has to start. pacman's
# download sandbox switches to its own user, which a container can refuse.
echo "==> Checking the .deb, .rpm and Arch package install and start"
#
# The .deb and the .rpm add Sval's repository as they install, which
# check-linux-repository.sh checks. The regular release repository answers 404
# before the first release, and the package manager can't read it until then.
case "$(./scripts/release-channel.sh "$SVAL_RELEASE_VERSION")" in
  release) apt_suite=stable rpm_path="" ;;
  beta) apt_suite=beta rpm_path=beta/ ;;
esac
published() {
  if curl -fsSI -o /dev/null "https://download.sval.app/$1"; then echo yes; else echo no; fi
}
apt_published="$(published "apt/dists/$apt_suite/InRelease")"
rpm_published="$(published "rpm/${rpm_path}x86_64/repodata/repomd.xml")"
start='sval --version && timeout 120 sval --headless --screenshot /tmp/s.png about:blank && test -s /tmp/s.png'
tar -c -C "$OUT/linux64" sval.deb -C "$REPO_ROOT/scripts" check-linux-repository.sh | docker run --rm -i debian:bookworm sh -c "mkdir /p && tar -x -C /p &&
  apt-get update -qq && apt-get install -y -qq /p/sval.deb > /dev/null && $start &&
  /p/check-linux-repository.sh /p/sval.deb $apt_published"
tar -c -C "$OUT/linux64" sval.rpm -C "$REPO_ROOT/scripts" check-linux-repository.sh | docker run --rm -i fedora:latest sh -c "mkdir /p && tar -x -C /p &&
  dnf install -y -q /p/sval.rpm > /dev/null && $start &&
  /p/check-linux-repository.sh /p/sval.rpm $rpm_published"
(cd "$OUT/linux64" && tar -c sval.pkg.tar.zst) | docker run --rm -i archlinux:latest sh -c "mkdir /p && tar -x -C /p &&
  pacman -Sy --noconfirm --disable-sandbox > /dev/null &&
  pacman -U --noconfirm --disable-sandbox /p/sval.pkg.tar.zst > /dev/null && $start"
echo "==> $OUT holds the release's Linux packages"
