#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Claude Code PreToolUse hook: refuse a call that holds the agent's turn
open while long work runs, which locks the owner out of the conversation.
Yield waits inside the turn, and so does a foreground Bash call allowed more
than two minutes. A background task's own notification wakes the agent, so
the agent ends its turn instead. Exit status 2 refuses the call and hands
stderr back to the agent."""

import json
import sys

LIMIT_MS = 120_000


def main():
    try:
        call = json.load(sys.stdin)
        tool = call["tool_name"]
        args = call.get("tool_input") or {}
    except (ValueError, KeyError, TypeError, AttributeError):
        return 0
    if tool == "Yield":
        print("Refused: Yield holds the turn open. Write one line saying what "
              "is running and end the turn; its notification wakes you.",
              file=sys.stderr)
        return 2
    if tool == "Bash" and not args.get("run_in_background"):
        timeout = args.get("timeout")
        if isinstance(timeout, (int, float)) and timeout > LIMIT_MS:
            print("Refused: a foreground command allowed over two minutes "
                  "holds the turn open. Run it with run_in_background: true, "
                  "say what is running in one line, and end the turn.",
                  file=sys.stderr)
            return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
