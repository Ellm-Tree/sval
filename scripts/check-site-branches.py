#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Check that the iPhone app and the desktop agree on which synced settings
are named for a site.

A setting under one of those branches is deleted from the settings document
when it is removed, so no copy keeps the site's name (settings-sync spec
§4.4). Each app holds the list in its own language:
`SvalSettingsRegistry.SITE_BRANCHES` and `SiteRules.siteBranches`. An app
missing a branch would write that branch's removals as a reset, which keeps
the name in every copy, so the check fails when the two lists differ.

Each list names constants, which are followed to the string they hold: the
desktop's through its modules' imports, the iPhone's by name among the
app's `static let`s.

scripts/lint.sh runs it.
"""

import pathlib
import re
import sys

REPO = pathlib.Path(__file__).resolve().parent.parent
DESKTOP = REPO / "chrome/browser/components/sval"
REGISTRY = DESKTOP / "SvalSettingsRegistry.sys.mjs"
IOS = REPO / "mobile/ios/Sval"
RULES = IOS / "SiteRules.swift"

IMPORT_RE = re.compile(r"import\s*\{([^}]*)\}\s*from\s*\"moz-src:///browser/components/sval/([^\"]+)\"")


def desktop_value(module, name, seen=()):
    """The string the constant `name` of `module` holds, through the
    modules it is imported from."""
    text = module.read_text(encoding="utf-8")
    held = re.search(rf"^(?:export )?const {name} =\s*\"([^\"]+)\";", text, flags=re.M)
    if held:
        return held.group(1)
    for names, source in IMPORT_RE.findall(text):
        for part in names.split(","):
            original, _, alias = part.strip().partition(" as ")
            if (alias or original).strip() == name and (source, original) not in seen:
                return desktop_value(DESKTOP / source, original.strip(), (*seen, (source, original)))
    raise ValueError(f"{module.relative_to(REPO)}: no string constant {name}")


def desktop_branches():
    text = REGISTRY.read_text(encoding="utf-8")
    block = re.search(r"SITE_BRANCHES: Object\.freeze\(\[(.*?)\]\)", text, flags=re.S)
    if not block:
        raise ValueError(f"{REGISTRY.relative_to(REPO)}: no SITE_BRANCHES")
    return {desktop_value(REGISTRY, name) for name in re.findall(r"\w+", block.group(1))}


def ios_branches():
    block = re.search(r"static let siteBranches = \[(.*?)\]", RULES.read_text(encoding="utf-8"), flags=re.S)
    if not block:
        raise ValueError(f"{RULES.relative_to(REPO)}: no siteBranches")
    constants = {}
    for source in sorted(IOS.glob("*.swift")):
        for name, value in re.findall(r"static let (\w+) = \"([^\"]+)\"", source.read_text(encoding="utf-8")):
            constants.setdefault(name, set()).add(value)
    branches = set()
    for entry in re.findall(r"[\w.]+", block.group(1)):
        values = constants.get(entry.rsplit(".", 1)[-1], set())
        if len(values) != 1:
            raise ValueError(f"{RULES.relative_to(REPO)}: {entry} names {len(values)} string constants, not one")
        branches |= values
    return branches


def main():
    try:
        desktop, ios = desktop_branches(), ios_branches()
    except ValueError as error:
        print(error, file=sys.stderr)
        return 1
    for branch in sorted(desktop - ios):
        print(f"{RULES.relative_to(REPO)}: siteBranches lacks {branch}", file=sys.stderr)
    for branch in sorted(ios - desktop):
        print(f"{REGISTRY.relative_to(REPO)}: SITE_BRANCHES lacks {branch}", file=sys.stderr)
    return 1 if desktop != ios else 0


if __name__ == "__main__":
    sys.exit(main())
