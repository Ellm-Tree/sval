#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Fails on a commit subject or pull request title CONTRIBUTING.md's "Commit
messages" section rules out.

A subject is an optional prefix, then a sentence of at most MAX_LENGTH
characters that opens on an imperative verb from VERBS, with no trailing
period and no em dash. The prefix is a
type from TYPES with an optional scope ("fix(sync): ", "ci: "), or an area
("Settings: "). A pull request title must carry a type, because its merge
commit's type sorts the change in scripts/release-notes-draft.py. A subject
that opens on a noun ("The installer keeps...", "Pins are left out...") fails
on its first word, and a feat, improve, fix or perf title that opens on a
verb from MECHANISM_VERBS fails too. Whether the body says why is for review.

    python3 scripts/check-commit-msg.py                 # the branch's commits
    python3 scripts/check-commit-msg.py --base <rev>    # against another base
    python3 scripts/check-commit-msg.py --title <text>  # a pull request title
    python3 scripts/check-commit-msg.py --file <path>   # a commit-msg hook's file

The branch's commits are the ones after its merge base with origin/main, merges
left out, so history before a branch is never read. .githooks/commit-msg runs
the --file form, CI's `checks` job the other two, and scripts/lint.sh the first.
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# The limit counts the sentence alone, after any prefix: counting a long
# type and scope pushed writers to drop words until the sentence no longer
# read as English.
MAX_LENGTH = 72

# Git writes these subjects itself, or a tool does from another subject.
EXEMPT = re.compile(r"^(Merge |Revert \"|fixup! |squash! |amend! )")

# The work-in-progress prefix on a pull request title, which builds nothing
# and which a title drops when the work is done.
WIP = re.compile(r"^WIP:\s*")

# One token naming the area a change is in: a component, a file or a tool.
AREA = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._/+-]*: ")

# A Conventional Commits prefix: a type, then an area as its scope.
TYPED = re.compile(r"^(?P<type>[a-z]+)(?:\((?P<scope>[A-Za-z0-9][A-Za-z0-9._/+-]*)\))?: ")

# The types a prefix may carry, in the order the release notes draft lists
# them. CONTRIBUTING.md's "Commit messages" section says which to use.
TYPES = (
    "security", "feat", "improve", "perf", "fix",
    "docs", "refactor", "test", "build", "ci", "chore",
)

# Imperative verbs a subject may open with. A real verb the list lacks goes in
# it; a noun or a third-person form ("Keeps", "Pins") never does.
VERBS = frozenset("""
    accept add adjust align allow apply archive assert avoid await backport bound bring
    build bump cache call cancel cap capitalize capture carry catch change check clean
    clear clip close collapse combine compile configure convert copy correct
    count cover create cut decide declare default defer delete deny describe
    detect disable discard document drag draw drop dedupe enable end enforce
    ensure escape exclude expand explain expose extend extract fail fetch file
    fill filter find finish fix flag focus fold follow force format free gate
    generate give group guard handle hide hold ignore implement import improve
    include inline install isolate keep kill label launch let lift limit link
    lint list load localise lock log lower make map mark match measure merge
    migrate mirror move mute name narrow note number offer omit open order
    package parse pass patch pause pick pin place point poll port prefer
    prepare preserve prevent print profile prune publish pull push put raise
    read rebase rebuild record recover redraw reduce refactor refresh refuse register
    reject release reload remove rename render reorder repair replace report
    request require rerun re-run reroute reset resize resolve restore restrict restyle
    retry return reuse revert review rewrite round route run save say scale scope scroll
    scrub seal search select send separate serve set share shorten show shrink sign
    simplify size skip sort speed split stage start stop store stream strip
    style submit support suppress switch sync tag teach test throttle tidy
    time toggle track translate trim try turn undo unify unpin unset update
    upgrade use validate verify wait warn watch widen wire wrap write
""".split())

# Verbs that name what code does. A title of a type a user notices names what
# the user sees instead ("Show", "Keep", "Cut"), and CONTRIBUTING.md's "Commit
# messages" section says why. Commit subjects inside a branch may use them.
MECHANISM_VERBS = frozenset(
    "cache call draw inline parse read redraw refactor render reuse rewrite wire".split()
)

# The types whose titles a user notices.
USER_TYPES = ("feat", "improve", "fix", "perf")


def problems(subject, title=False):
    """The rules subject breaks, as messages; empty when it passes. A pull
    request's title passes title=True, which requires a type."""
    subject = WIP.sub("", subject.strip())
    if not subject:
        return ["the subject is empty"]
    if EXEMPT.match(subject):
        return []
    found = []
    if subject.endswith("."):
        found.append("it ends with a period")
    if "—" in subject:
        found.append("it has an em dash")
    typed = TYPED.match(subject)
    if typed and typed["type"] in TYPES:
        rest = subject[typed.end():]
    else:
        if title:
            found.append(
                "it has no type; start it with one of " + ", ".join(TYPES)
                + ", as in \"fix(sync): Keep pinned tabs in their group\""
            )
        rest = AREA.sub("", subject, count=1)
    if len(rest) > MAX_LENGTH:
        found.append(
            f"its sentence after the prefix is {len(rest)} characters; "
            f"the limit is {MAX_LENGTH}"
        )
    word = re.split(r"[\s,:;]", rest, maxsplit=1)[0]
    if word.lower() not in VERBS:
        found.append(
            f"it opens on {word!r}, which is not an imperative verb in VERBS; "
            "name the change (\"Fix\", \"Add\", \"Remove\"), never the state it leaves"
        )
    elif title and typed and typed["type"] in USER_TYPES and word.lower() in MECHANISM_VERBS:
        found.append(
            f"it opens on {word!r}, which names what the code does; "
            "name what a user sees or feels change"
        )
    return found


def subject_of_file(path):
    """The first line git keeps from a commit message file."""
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        if line.startswith("#"):
            continue
        if line.strip():
            return line
    return ""


def branch_commits(base):
    """(sha, subject) for each non-merge commit after the merge base with base."""
    merge_base = subprocess.run(
        ["git", "-C", str(ROOT), "merge-base", base, "HEAD"],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    out = subprocess.run(
        ["git", "-C", str(ROOT), "log", "--no-merges", "--format=%h%x00%s",
         f"{merge_base}..HEAD"],
        capture_output=True, text=True, check=True,
    ).stdout
    return [tuple(line.split("\0", 1)) for line in out.splitlines() if line]


def report(label, subject, title=False):
    found = problems(subject, title)
    for problem in found:
        print(f"{label}: {subject!r}: {problem}", file=sys.stderr)
    return bool(found)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--base", default="origin/main")
    parser.add_argument("--title")
    parser.add_argument("--file")
    args = parser.parse_args()

    failed = False
    if args.file:
        failed = report("commit message", subject_of_file(args.file))
    elif args.title is not None:
        failed = report("pull request title", args.title, title=True)
    else:
        for sha, subject in branch_commits(args.base):
            failed |= report(f"commit {sha}", subject)
    if failed:
        print("See CONTRIBUTING.md, \"Commit messages\".", file=sys.stderr)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
