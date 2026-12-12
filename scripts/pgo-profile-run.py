#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Run a PGO profile run and fail it when the browser quit before training.

build/pgo/profileserver.py succeeds whenever the browser exits cleanly, so a
browser that quits at startup leaves a profile of startup alone, and the
compile that uses it treats the page engine as cold code. The training page,
build/pgo/index.html, waits `extendedTimeout` on Speedometer 3 alone, so a
run shorter than that never reached it.

Usage: pgo-profile-run.py <index.html> <command> [args...]
"""

import re
import subprocess
import sys
import time


def floor_seconds(index_html):
    with open(index_html, encoding="utf-8") as f:
        found = re.search(r"var extendedTimeout = ([\d\s*]+);", f.read())
    if not found:
        sys.exit(f"error: {index_html} sets no extendedTimeout to check the run against")
    milliseconds = 1
    for factor in found.group(1).split("*"):
        milliseconds *= int(factor)
    return milliseconds / 1000


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__.strip().splitlines()[-1])
    floor = floor_seconds(sys.argv[1])
    start = time.monotonic()
    code = subprocess.call(sys.argv[2:])
    elapsed = time.monotonic() - start
    if code:
        sys.exit(code)
    if elapsed < floor:
        sys.exit(
            f"error: the profile run took {elapsed:.0f} s, less than the "
            f"{floor:.0f} s its training page waits on Speedometer 3: the "
            "browser quit before it trained"
        )
    print(f"==> The profile run trained for {elapsed:.0f} s")


if __name__ == "__main__":
    main()
