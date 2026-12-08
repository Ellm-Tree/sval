#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Check that the docs' Markup Notes format page says what Sval tells agents.

    python3 scripts/check-markup-format.py           # check
    python3 scripts/check-markup-format.py --write   # regenerate the page

`markup-format.md` is what the `get_markup_note_format` tool returns. The
docs page `reference/markup-format.md` is the same text for people and for
agents that browse, so the page below its frontmatter is the source without
its license comment and its title, which the frontmatter gives. The check
fails when the two differ, and --write copies the source into the page.

scripts/lint.sh runs it.
"""

import pathlib
import re
import sys

REPO = pathlib.Path(__file__).resolve().parent.parent
SOURCE = REPO / "chrome/browser/components/sval/markup-format.md"
PAGE = REPO / "website/src/content/docs/docs/reference/markup-format.md"


def page_body(source):
    body = re.sub(r"\A<!--.*?-->\s*", "", source, flags=re.S)
    return re.sub(r"\A# [^\n]*\n\n", "", body)


def main(argv):
    page = PAGE.read_text()
    front = re.match(r"\A---\n.*?\n---\n\n", page, flags=re.S)
    if not front:
        print(f"{PAGE.relative_to(REPO)} has no frontmatter", file=sys.stderr)
        return 1
    wanted = front.group(0) + page_body(SOURCE.read_text())
    if page == wanted:
        return 0
    if "--write" in argv:
        PAGE.write_text(wanted)
        return 0
    print(
        f"{PAGE.relative_to(REPO)} differs from {SOURCE.relative_to(REPO)}. "
        "Run python3 scripts/check-markup-format.py --write.",
        file=sys.stderr,
    )
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
