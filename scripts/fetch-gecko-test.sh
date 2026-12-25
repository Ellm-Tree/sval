#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Checks that scripts/fetch-gecko.sh fails on a credential the registry
# refuses, and reports a version as not published only when there is no
# credential at all. A refused credential reported that way would hide the
# misconfiguration behind a search for another key. This runs fetch-gecko.sh
# against a local registry that refuses every request for a version it does
# not hold.
#
# It also checks that a fetch never writes a package under its final name: the
# directory is shared, and a build may be reading the file that is there.
#
# Needs bash, curl and python3. It runs from scripts/lint.sh.
set -euo pipefail

FETCH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/fetch-gecko.sh"

work="$(mktemp -d)"
server=""
cleanup() {
  if [[ -n "$server" ]]; then
    kill "$server" 2>/dev/null || true
    wait "$server" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT

# The registry records each request's credential, so a check can tell a
# refusal from a failure that never reached it, which also exits 1.
python3 -I -c '
import base64, http.server, os, sys

class Refuse(http.server.BaseHTTPRequestHandler):
    def answer(self):
        held = os.path.join(sys.argv[3], *self.path.split("/generic/")[1].split("/"))
        if os.path.isfile(held):
            with open(held, "rb") as f:
                body = f.read()
            self.send_response(200)
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            if self.command == "GET":
                self.wfile.write(body)
            return
        sent = self.headers.get("Authorization", "")
        if sent.startswith("Basic "):
            with open(sys.argv[2], "a") as f:
                f.write(base64.b64decode(sent[6:]).decode() + "\n")
        self.send_response(401)
        self.send_header("Content-Length", "0")
        self.end_headers()

    do_GET = do_HEAD = answer

    def log_message(self, *args):
        pass

httpd = http.server.HTTPServer(("127.0.0.1", 0), Refuse)
with open(sys.argv[1], "w") as f:
    f.write(str(httpd.server_port))
httpd.serve_forever()
' "$work/port" "$work/sent" "$work/registry" &
server=$!
for _ in $(seq 100); do
  [[ -s "$work/port" ]] && break
  sleep 0.1
done
[[ -s "$work/port" ]] || { echo "fetch-gecko-test: the local registry did not start" >&2; exit 1; }

port="$(cat "$work/port")"
export SVAL_PACKAGES_URL="http://127.0.0.1:$port/api/packages/Sval/generic"
mkdir -p "$work/bare" "$work/netrc"
printf 'machine 127.0.0.1 login sval password refused\n' > "$work/netrc/.netrc"

failed=0
# expect <exit status> <what> <credential the registry must have seen, or
# "-" for none> <env...>
expect() {
  local want="$1" what="$2" sent="$3" got=0
  shift 3
  rm -f "$work/sent"
  env "$@" "$FETCH" --check linux64 key >/dev/null 2>&1 || got=$?
  if [[ "$got" != "$want" ]]; then
    echo "fetch-gecko-test: $what exited $got, expected $want" >&2
    failed=1
  fi
  if [[ "$sent" == - ]]; then
    if [[ -s "$work/sent" ]]; then
      echo "fetch-gecko-test: $what sent a credential" >&2
      failed=1
    fi
  elif ! grep -qxF -- "$sent" "$work/sent" 2>/dev/null; then
    echo "fetch-gecko-test: $what never asked the registry with $sent" >&2
    failed=1
  fi
}
expect 3 "no credential" - -u SVAL_PACKAGES_TOKEN HOME="$work/bare"
expect 1 "a refused ~/.netrc entry" "sval:refused" -u SVAL_PACKAGES_TOKEN HOME="$work/netrc"
expect 1 "a refused SVAL_PACKAGES_TOKEN" "sval:refused" SVAL_PACKAGES_TOKEN=refused HOME="$work/bare"

# shellcheck source=scripts/lib/registry.sh
source "$(dirname "$FETCH")/lib/registry.sh"

# publish <key> <bytes>: a version of gecko-linux64 whose one package holds
# "published" and whose SHA256SUMS is the checksum of <bytes>.
publish() {
  local dir="$work/registry/gecko-linux64/$1"
  mkdir -p "$dir"
  printf '%s' "$2" > "$dir/target.tar.xz"
  (cd "$dir" && sha256 target.tar.xz) > "$dir/SHA256SUMS"
  printf 'published' > "$dir/target.tar.xz"
  printf '{"key": "%s"}' "$1" > "$dir/meta.json"
}
publish whole published
publish damaged other

# fetched <key> <exit status> <the package's bytes afterwards>. The directory
# starts with a package another fetch left and no meta.json. `open` is a
# second link to that file, so it holds what a build that had the package open
# goes on reading.
fetched() {
  local key="$1" want="$2" bytes="$3" dir="$work/dir-$1" got=0
  mkdir -p "$dir"
  printf 'earlier' > "$dir/target.tar.xz"
  ln "$dir/target.tar.xz" "$work/open-$key"
  env SVAL_PACKAGES_TOKEN=any HOME="$work/bare" "$FETCH" linux64 "$key" "$dir" >/dev/null 2>&1 || got=$?
  if [[ "$got" != "$want" ]]; then
    echo "fetch-gecko-test: fetching the $key version exited $got, expected $want" >&2
    failed=1
  fi
  if [[ "$(cat "$dir/target.tar.xz")" != "$bytes" ]]; then
    echo "fetch-gecko-test: fetching the $key version left a package holding '$(cat "$dir/target.tar.xz")', expected '$bytes'" >&2
    failed=1
  fi
  if [[ "$(cat "$work/open-$key")" != earlier ]]; then
    echo "fetch-gecko-test: fetching the $key version wrote over a package a build could be reading" >&2
    failed=1
  fi
  if [[ -n "$(find "$dir" -name '.part.*')" ]]; then
    echo "fetch-gecko-test: fetching the $key version left its downloads behind" >&2
    failed=1
  fi
}
fetched whole 0 published
[[ -f "$work/dir-whole/meta.json" ]] || { echo "fetch-gecko-test: a fetched version has no meta.json" >&2; failed=1; }
fetched damaged 1 earlier
[[ ! -e "$work/dir-damaged/meta.json" ]] || { echo "fetch-gecko-test: a version that failed its checksums has a meta.json" >&2; failed=1; }

# A directory holding another key's whole version takes the one asked for.
other="$work/dir-other"
mkdir -p "$other"
printf 'other' > "$other/target.tar.xz"
(cd "$other" && sha256 target.tar.xz) > "$other/SHA256SUMS"
printf '{"key": "other"}' > "$other/meta.json"
env SVAL_PACKAGES_TOKEN=any HOME="$work/bare" "$FETCH" linux64 whole "$other" >/dev/null 2>&1 || true
if [[ "$(cat "$other/target.tar.xz")" != published ]]; then
  echo "fetch-gecko-test: a fetch kept another key's version" >&2
  failed=1
fi

[[ "$failed" == 0 ]] && echo "fetch-gecko-test: ok"
exit "$failed"
