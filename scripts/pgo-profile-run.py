#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Run a PGO profile run and fail it when it trained too little.

build/pgo/profileserver.py succeeds whenever the browser exits cleanly, so a
browser that quits at startup leaves a profile of startup alone, and the
compile that uses it treats the page engine as cold code. The training page,
build/pgo/index.html, waits `extendedTimeout` on Speedometer 3 alone, so a
run shorter than that never reached it.

An instrumented process that cannot write its raw profile prints an
"LLVM Profile Error" line and exits as usual, so its data is lost without
the run failing. profileserver.py looks for that line only when it writes
its logs to UPLOAD_PATH, which keeps the browser's output out of the job's
log, so this script relays the output and looks for it itself.

Usage: pgo-profile-run.py <index.html> <command> [args...]
"""

import os
import re
import subprocess
import sys
import threading
import time

PROFILE_ERROR = b"LLVM Profile Error"


def floor_seconds(index_html):
    with open(index_html, encoding="utf-8") as f:
        found = re.search(r"var extendedTimeout = ([\d\s*]+);", f.read())
    if not found:
        sys.exit(f"error: {index_html} sets no extendedTimeout to check the run against")
    milliseconds = 1
    for factor in found.group(1).split("*"):
        milliseconds *= int(factor)
    return milliseconds / 1000


class Relay:
    """Copies the command's output to ours and counts its profile errors."""

    def __init__(self, fd):
        self.fd = fd
        self.last = time.monotonic()
        self.errors = 0
        self.partial = b""
        self.thread = threading.Thread(target=self.run, daemon=True)
        self.thread.start()

    def run(self):
        out = sys.stdout.buffer
        while True:
            data = os.read(self.fd, 65536)
            if not data:
                return
            self.last = time.monotonic()
            lines = (self.partial + data).split(b"\n")
            self.partial = lines.pop()
            self.errors += sum(PROFILE_ERROR in line for line in lines)
            out.write(data)
            out.flush()

    def finish(self):
        # A process the browser left running can hold the pipe open, so the
        # copy stops once nothing has come for two seconds.
        while self.thread.is_alive() and time.monotonic() - self.last < 2:
            self.thread.join(0.2)
        return self.errors + (PROFILE_ERROR in self.partial)


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__.strip().splitlines()[-1])
    floor = floor_seconds(sys.argv[1])
    start = time.monotonic()
    proc = subprocess.Popen(sys.argv[2:], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    relay = Relay(proc.stdout.fileno())
    code = proc.wait()
    elapsed = time.monotonic() - start
    errors = relay.finish()
    if code:
        sys.exit(code)
    if elapsed < floor:
        sys.exit(
            f"error: the profile run took {elapsed:.0f} s, less than the "
            f"{floor:.0f} s its training page waits on Speedometer 3: the "
            "browser quit before it trained"
        )
    if errors:
        sys.exit(
            f"error: the profile run printed {errors} \"LLVM Profile Error\" "
            "lines above: a process's profile data is missing from the training"
        )
    print(f"==> The profile run trained for {elapsed:.0f} s")


if __name__ == "__main__":
    main()
