#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Check that Sval's PDF viewer sheets are built from the tree's viewer.css.

    python3 scripts/check-pdf-viewer-css.py

Sval draws the PDF viewer with sheets of its own and does not ship Mozilla's
viewer.css. pdf-document.css holds the rules pdf.js's scripts measure and
position against, so a change to them in an ESR update has to be carried
over, and nothing else would show that one was missed. This fails when
viewer.css is another file than the one the sheets were last compared with.

To carry a change: compare the two versions of viewer.css, bring what the
document's layout needs into pdf-document.css and what a new control needs
into pdf-viewer.css, then set COMPARED_WITH to the hash this prints.

scripts/lint.sh runs it.
"""

import hashlib
import pathlib
import sys

REPO = pathlib.Path(__file__).resolve().parent.parent
VIEWER_CSS = REPO / "build/firefox/toolkit/components/pdfjs/content/web/viewer.css"
COMPARED_WITH = "1db149a8cfbc99a0776d537344d317dc4e7e2f0266bdcb855bc2c6835e460f5b"


def main():
    try:
        found = hashlib.sha256(VIEWER_CSS.read_bytes()).hexdigest()
    except FileNotFoundError:
        print(f"error: {VIEWER_CSS} does not exist; scripts/build-worktree.sh makes the tree", file=sys.stderr)
        return 1
    if found != COMPARED_WITH:
        print(
            f"error: Mozilla's viewer.css changed (sha256 {found}). Carry the change into Sval's "
            "PDF viewer sheets, as this script's first lines describe.",
            file=sys.stderr,
        )
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
