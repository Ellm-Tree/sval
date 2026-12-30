#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Checks scripts/sync-webcompat.py on a small add-on, without the network.

A wrong merge ships a site fix with a part missing, or brings back what Sval
removes, and nothing else would say so.

    python3 scripts/sync-webcompat-test.py

scripts/lint.sh runs it.
"""

import contextlib
import importlib.util
import io
import json
import os
import pathlib
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parent / "sync-webcompat.py"
spec = importlib.util.spec_from_file_location("sync_webcompat", SCRIPT)
sync = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sync)

ESR, OLD, NEW = "e" * 40, "a" * 40, "b" * 40
FIX = f"{sync.FIXES}/1-example.com.json"


def fix(label="example.com", issue="broken-login", **part):
    return json.dumps({"label": label, "bugs": {"1": {"issue": issue, "matches": ["*://example.com/*"]}},
                       "interventions": [{"platforms": ["all"], **part}]}, indent=2) + "\n"


def addon(version="164.1.0", shims="a\nb\nc\nd\ne\n", resources=(), **files):
    manifest = {"version": version, "web_accessible_resources": list(resources), "background": {"scripts": ["run.js"]}}
    text = {"manifest.json": json.dumps(manifest, indent=2) + "\n", "data/shims.js": shims, **files}
    return {f"{sync.ADDON}/{path}": body.encode() for path, body in text.items()}


class Sync(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory(prefix="sync-webcompat-test-")
        self.addCleanup(folder.cleanup)
        self.addCleanup(os.chdir, os.getcwd())
        os.chdir(folder.name)
        self.commits = {}
        commits = self.commits

        class Fake:
            def __init__(self, remote):
                pass

            def files(self, commit):
                return dict(commits[commit])

        real, sync.Mozilla = sync.Mozilla, Fake
        self.addCleanup(setattr, sync, "Mozilla", real)
        os.mkdir("patches")
        self.write("upstream.txt", f"UPSTREAM_REMOTE=https://github.com/x/y.git\nUPSTREAM_REF={ESR}\n")
        self.write("patches/series", "backport-webcompat.patch\nbackport-webcompat.delete\n")
        self.write("patches/backport-webcompat.delete", "")
        self.write("patches/backport-webcompat.patch", "Sval: a header\n\n")

    def write(self, path, text):
        pathlib.Path(path).write_text(text, encoding="utf-8")

    def pin(self, new, old):
        self.write("webcompat-upstream.txt", f"# renovate: x\nWEBCOMPAT_REF={new}\nWEBCOMPAT_MERGED={old}\n")

    def start(self, esr, ours):
        """A repository whose patch turns the ESR's add-on into ours."""
        self.commits[ESR] = esr
        with tempfile.TemporaryDirectory() as folder:
            diff, deleted = sync.write_patch(folder, esr, ours)
        self.write("patches/backport-webcompat.patch", "Sval: a header\n\n" + diff)
        self.write("patches/backport-webcompat.delete", "".join(f"{p}\n" for p in deleted))

    def result(self):
        """The add-on that the patch on disk gives."""
        with tempfile.TemporaryDirectory() as folder:
            root = pathlib.Path(folder)
            sync.run("git", "init", "-q", ".", cwd=root)
            sync.write_tree(root, self.commits[ESR])
            sync.apply_entries(root, sync.series())
            return sync.read_tree(root)

    def sync(self):
        with contextlib.redirect_stdout(io.StringIO()):
            sync.sync()

    def test_a_new_fix_arrives_as_mozilla_wrote_it_and_raises_the_version(self):
        self.start(addon("153.1.0"), addon("153.1.1"))
        self.commits.update({OLD: addon("164.1.0"), NEW: addon("164.2.0", **{"data/interventions/1-example.com.json": fix()})})
        self.pin(NEW, OLD)
        self.sync()
        got = self.result()
        self.assertEqual(got[FIX].decode(), fix())
        self.assertIn(b'"version": "153.1.2"', got[f"{sync.ADDON}/manifest.json"])
        self.assertIn(f"WEBCOMPAT_MERGED={NEW}", pathlib.Path("webcompat-upstream.txt").read_text())
        self.assertTrue(pathlib.Path("patches/backport-webcompat.patch").read_text().startswith("Sval: a header\n\ndiff --git "))
        sync.check_pin()

    def test_a_fix_mozilla_drops_goes(self):
        path = {"data/interventions/1-example.com.json": fix()}
        self.start(addon("153.1.0", **path), addon("153.1.1", **path))
        self.commits.update({OLD: addon(**path), NEW: addon()})
        self.pin(NEW, OLD)
        self.sync()
        self.assertNotIn(FIX, self.result())
        self.assertEqual(pathlib.Path("patches/backport-webcompat.delete").read_text(), f"{FIX}\n")

    def test_svals_change_stays_beside_mozillas(self):
        self.start(addon("153.1.0"), addon("153.1.1", shims="a\nc\nd\ne\n"))
        self.commits.update({OLD: addon(), NEW: addon(shims="a\nb\nc\nd\nE\n")})
        self.pin(NEW, OLD)
        self.sync()
        self.assertEqual(self.result()[f"{sync.ADDON}/data/shims.js"], b"a\nc\nd\nE\n")

    def test_a_file_sval_removes_stays_removed(self):
        embed = {"shims/x-embed.js": "one\n"}
        self.start(addon("153.1.0", **embed), addon("153.1.1"))
        self.commits.update({OLD: addon(**embed), NEW: addon(**{"shims/x-embed.js": "two\n"})})
        self.pin(NEW, OLD)
        self.sync()
        self.assertNotIn(f"{sync.ADDON}/shims/x-embed.js", self.result())

    def stops(self, words):
        before = {p: p.read_text() for p in pathlib.Path(".").rglob("*") if p.is_file()}
        with self.assertRaisesRegex(sync.Stop, words):
            self.sync()
        self.assertEqual(before, {p: p.read_text() for p in pathlib.Path(".").rglob("*") if p.is_file()})

    def test_a_change_to_the_same_lines_stops_and_writes_nothing(self):
        self.start(addon("153.1.0"), addon("153.1.1", shims="a\nb\nSval\nd\ne\n"))
        self.commits.update({OLD: addon(), NEW: addon(shims="a\nb\nMozilla\nd\ne\n")})
        self.pin(NEW, OLD)
        self.stops("data/shims.js")

    def test_a_new_embed_placeholder_stops(self):
        self.start(addon("153.1.0"), addon("153.1.1"))
        self.commits.update({OLD: addon(), NEW: addon(shims="a\nb\nc\nd\ne\nisSmartblockEmbedShim: true\n")})
        self.pin(NEW, OLD)
        self.stops("social embed")

    def test_a_manifest_that_names_a_missing_file_stops(self):
        self.start(addon("153.1.0"), addon("153.1.1"))
        self.commits.update({OLD: addon(), NEW: addon(resources=["shims/gone.js"])})
        self.pin(NEW, OLD)
        self.stops("shims/gone.js")

    def test_check_fails_when_the_pin_moved_and_the_patch_did_not(self):
        self.pin(OLD, OLD)
        sync.check_pin()
        self.pin(NEW, OLD)
        with self.assertRaises(sync.Stop):
            sync.check_pin()

    def test_a_second_run_changes_nothing(self):
        self.start(addon("153.1.0"), addon("153.1.1"))
        self.commits[OLD] = addon()
        self.pin(OLD, OLD)
        before = pathlib.Path("patches/backport-webcompat.patch").read_text()
        self.sync()
        self.assertEqual(pathlib.Path("patches/backport-webcompat.patch").read_text(), before)

    def test_the_report_names_what_runs_in_sval(self):
        name = "data/interventions/%d-x.json"
        self.commits.update({
            OLD: addon(**{name % 1: fix("dropped.com"), name % 2: fix("same.com")}),
            NEW: addon(**{name % 2: fix("same.com"), name % 3: fix("new.com", "broken-videos"),
                          name % 4: fix("phone.com", platforms=["android"]),
                          name % 5: fix("nightly.com", only_channels=["nightly"])}),
        })
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            sync.report(OLD, NEW)
        self.assertEqual([(r["site"], r["change"], r["issues"]) for r in json.loads(out.getvalue())],
                         [("dropped.com", "removed", ["broken-login"]), ("new.com", "added", ["broken-videos"])])


if __name__ == "__main__":
    unittest.main()
