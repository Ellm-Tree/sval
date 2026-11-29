#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Claude Code PreToolUse hook: check the title an agent is about to give a
pull request through the Forgejo MCP with scripts/check-commit-msg.py, the
check pr-meta runs once the title is set. Exit status 2 refuses the call and
hands stderr back to the agent."""

import importlib.util
import json
import sys
from pathlib import Path

_spec = importlib.util.spec_from_file_location(
    "check_commit_msg", Path(__file__).resolve().parent / "check-commit-msg.py")
check_commit_msg = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(check_commit_msg)


def main():
    try:
        title = json.load(sys.stdin)["tool_input"]["title"]
    except (ValueError, KeyError, TypeError):
        return 0
    if not isinstance(title, str):
        return 0
    found = check_commit_msg.problems(title, title=True)
    if not found:
        return 0
    for problem in found:
        print(f"pull request title {title!r}: {problem}", file=sys.stderr)
    print("pr-meta fails this title. See CONTRIBUTING.md, \"Commit messages\".",
          file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
