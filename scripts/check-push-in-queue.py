#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Refuses a push to a branch whose pull request a merge queue batch holds.

The batch is testing the pull request's head as it stood. A push to it
cancels the batch's run, and the queue builds the batch again without it,
so the other pull requests lose the time their run had. Labelling the pull
request `hold` takes it out of the batch at the queue's next sweep, which
takes `in-queue` off and lets the push through. SVAL_PUSH_IN_QUEUE=1 pushes
regardless.

Git runs it as .githooks/pre-push, with the remote's name and URL as
arguments and the refs on stdin. The Forgejo token comes from FORGEJO_TOKEN,
or else the forgejo MCP server's env in ~/.claude.json. Without a token, or
when Forgejo can't be reached, the push goes through: the hook guards
against a slip and never blocks work on its own failure.
"""

import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://git.ellmtree.ai/api/v1/repos/Sval/sval"
LABEL = "in-queue"


def branches(lines):
    """The branch names a pre-push hook's stdin lines push to."""
    for line in lines:
        parts = line.split()
        if len(parts) == 4 and parts[2].startswith("refs/heads/"):
            yield parts[2].removeprefix("refs/heads/")


def is_sval(url):
    return "git.ellmtree.ai" in url and re.search(r"[:/]Sval/sval(\.git)?/?$", url) is not None


def find_token(data):
    if isinstance(data, dict):
        forgejo = data.get("forgejo")
        if isinstance(forgejo, dict) and (forgejo.get("env") or {}).get("FORGEJO_TOKEN"):
            return forgejo["env"]["FORGEJO_TOKEN"]
        data = list(data.values())
    if isinstance(data, list):
        for item in data:
            if found := find_token(item):
                return found
    return None


def token():
    if os.environ.get("FORGEJO_TOKEN"):
        return os.environ["FORGEJO_TOKEN"]
    try:
        return find_token(json.loads((Path.home() / ".claude.json").read_text()))
    except (OSError, ValueError):
        return None


def queued(branch, auth):
    """The number of the open pull request from branch that carries the
    queue's label, or None."""
    request = urllib.request.Request(f"{API}/pulls/main/{urllib.parse.quote(branch, safe='')}",
                                     headers={"Authorization": f"token {auth}"})
    try:
        with urllib.request.urlopen(request, timeout=10) as response:
            pull = json.load(response)
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None
        raise
    if pull.get("state") == "open" and any(l.get("name") == LABEL for l in pull.get("labels") or []):
        return pull["number"]
    return None


def check(url, lines, auth, lookup=queued):
    """The message refusing the push, or None to let it through."""
    if os.environ.get("SVAL_PUSH_IN_QUEUE") == "1" or not is_sval(url) or not auth:
        return None
    for branch in branches(lines):
        try:
            number = lookup(branch, auth)
        except (OSError, ValueError) as e:
            print(f"warning: could not ask Forgejo whether {branch} is in the merge queue ({e}); pushing", file=sys.stderr)
            continue
        if number:
            return (f"error: pull request #{number} is in a merge queue batch, which is testing its head.\n"
                    "A push sends the whole batch back to be built again without it.\n"
                    "Commit locally and push once it merges or leaves the batch. To take it out now,\n"
                    "label it hold: the queue drops it within five minutes and this push goes through.\n"
                    "SVAL_PUSH_IN_QUEUE=1 pushes anyway.")
    return None


def main():
    url = sys.argv[2] if len(sys.argv) > 2 else ""
    message = check(url, sys.stdin.read().splitlines(), token())
    if message:
        print(message, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
