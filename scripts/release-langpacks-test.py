#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Checks scripts/release-langpacks.sh against a small checkout made for the test.

The checkout holds the script, scripts/build-langpack.py and a tree as
scripts/build-langpack-test.py makes one, and SVAL_L10N_REMOTE names a
repository on this machine that stands for Mozilla's firefox-l10n, so the
test reaches no network. Whoever publishes a release takes the output
directory as it is: a pack too many, a list for another version, or a
directory left behind by a checkout without translations would each stop a
release after its compile.

build-langpack.py runs on Mozilla's own Python, so the test borrows it from a
real tree: SVAL_GECKO_TREE, or this checkout's build/firefox. It reads nothing
else there.

    python3 scripts/release-langpacks-test.py

scripts/lint.sh runs it.
"""

import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
GECKO = Path(os.environ.get("SVAL_GECKO_TREE", REPO / "build/firefox"))

spec = importlib.util.spec_from_file_location("fixtures", REPO / "scripts/build-langpack-test.py")
fixtures = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fixtures)
write, git, LICENSE = fixtures.write, fixtures.git, fixtures.LICENSE

# Mozilla's translations: of every message of the tree's, naming Firefox
# only where the English does, so Sval has none of Firefox's to translate.
FIREFOX_L10N = {
    f"{locale}/browser/browser/browser.ftl": "kept = Behalten\nhome = Startseite\n"
    for locale in ("de", "fr")
}
# Sval's translations of every message of its own files.
SVAL_L10N = {
    "brand.ftl": LICENSE + "-brand-short-name = Sval\n",
    "panel.ftl": LICENSE + "panel-title = Seitenleiste\npanel-stale = Alte Worte\n",
    "tabs.ftl": LICENSE + "tabs-close = Tab schließen\n",
}


class ReleaseLangpacks(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        root = Path(scratch.name)
        self.repo, self.out = root / "sval", root / "out"
        self.tree = self.repo / "build/firefox"
        for name in ("release-langpacks.sh", "build-langpack.py"):
            (self.repo / "scripts").mkdir(parents=True, exist_ok=True)
            shutil.copy(REPO / "scripts" / name, self.repo / "scripts" / name)

        self.tree.mkdir(parents=True)
        git(self.tree, "init", "-q")
        write(self.tree, fixtures.MOZILLA)
        git(self.tree, "add", "-A")
        git(self.tree, "commit", "-q", "-m", "tree")
        (self.repo / "upstream.txt").write_text(f"UPSTREAM_REF={git(self.tree, 'rev-parse', 'HEAD')}\n")
        write(self.tree, fixtures.SVAL)
        for directory in ("python", "third_party/python", "testing/mozbase"):
            (self.tree / directory).parent.mkdir(parents=True, exist_ok=True)
            (self.tree / directory).symlink_to(GECKO / directory)

        # A fetch names the commit by its hash and asks for no blobs, both of
        # which a repository refuses until it is told otherwise.
        self.mozilla = root / "firefox-l10n"
        self.mozilla.mkdir()
        git(self.mozilla, "init", "-q")
        git(self.mozilla, "config", "uploadpack.allowAnySHA1InWant", "true")
        git(self.mozilla, "config", "uploadpack.allowFilter", "true")
        write(self.mozilla, FIREFOX_L10N)
        git(self.mozilla, "add", "-A")
        git(self.mozilla, "commit", "-q", "-m", "translations")
        self.revision = git(self.mozilla, "rev-parse", "HEAD")
        self.pin(de=self.revision, fr=self.revision)

    def pin(self, **revisions):
        """Write the tree's l10n-changesets.json, as Mozilla lays it out."""
        pinned = {
            locale: {"pin": False, "platforms": ["linux64"], "revision": revision}
            for locale, revision in revisions.items()
        }
        (self.tree / "browser/locales/l10n-changesets.json").write_text(json.dumps(pinned))

    def translate(self, locale):
        write(self.repo / "l10n" / locale, SVAL_L10N)
        subprocess.run(
            [sys.executable, "-I", str(self.repo / "scripts/build-langpack.py")]
            + ["--tree", str(self.tree), "--stamp", "--locale", locale],
            check=True,
        )

    def run_script(self, version="0.1.0-rc.18", status=0):
        env = {
            **os.environ,
            "SVAL_RELEASE_VERSION": version,
            "SVAL_L10N_REMOTE": str(self.mozilla),
        }
        result = subprocess.run(
            [str(self.repo / "scripts/release-langpacks.sh"), str(self.out)],
            env=env,
            capture_output=True,
            text=True,
        )
        output = result.stdout + result.stderr
        self.assertEqual(result.returncode, status, output)
        return output

    def packs(self):
        return sorted(path.name for path in (self.out / "langpacks").iterdir())

    def test_no_translations_make_no_directory(self):
        self.run_script()
        self.assertFalse((self.out / "langpacks").exists())
        # A file in l10n/ is no language.
        write(self.repo / "l10n", {"README.md": "Translations.\n"})
        self.run_script()
        self.assertFalse((self.out / "langpacks").exists())
        self.assertFalse((self.repo / "build/firefox-l10n").exists())

    def test_one_language_makes_its_pack_and_the_list(self):
        self.translate("de")
        write(self.repo / "l10n", {"README.md": "Translations.\n"})
        write(self.out / "langpacks", {"fr.xpi": "left by an earlier run"})
        self.run_script()
        self.assertEqual(self.packs(), ["de.xpi", "packs.json"])
        listing = json.loads((self.out / "langpacks/packs.json").read_text())
        self.assertEqual(listing["version"], "0.1.0-rc.18")
        self.assertEqual([pack["locale"] for pack in listing["packs"]], ["de"])
        with zipfile.ZipFile(self.out / "langpacks/de.xpi") as archive:
            manifest = json.loads(archive.read("manifest.json"))
            browser = archive.read("browser/localization/de/browser/browser.ftl").decode()
        self.assertEqual(manifest["languages"]["de"]["version"], "0.1.0-rc.18")
        self.assertIn("kept = Behalten\n", browser)
        # Only the languages l10n/ holds are checked out.
        fetched = self.repo / "build/firefox-l10n"
        self.assertEqual(git(fetched, "rev-parse", "HEAD"), self.revision)
        self.assertTrue((fetched / "de").is_dir())
        self.assertFalse((fetched / "fr").exists())

    def test_a_dry_run_builds_for_its_version(self):
        self.translate("de")
        self.translate("fr")
        self.run_script(version="0.0.0")
        self.assertEqual(self.packs(), ["de.xpi", "fr.xpi", "packs.json"])
        listing = json.loads((self.out / "langpacks/packs.json").read_text())
        self.assertEqual(listing["version"], "0.0.0")
        self.assertEqual([pack["locale"] for pack in listing["packs"]], ["de", "fr"])

    def test_a_stale_translation_fails(self):
        self.translate("de")
        panel = self.tree / "browser/components/sval/locales/en-US/panel.ftl"
        panel.write_text(panel.read_text().replace("Old words", "New words"))
        output = self.run_script(status=1)
        self.assertIn("de: 1 stale\n  panel.ftl: panel-stale\n", output)
        self.assertFalse((self.out / "langpacks").exists())

    def test_a_missing_translation_fails(self):
        self.translate("de")
        (self.repo / "l10n/de/tabs.ftl").unlink()
        output = self.run_script(status=1)
        self.assertIn("de: 1 missing\n  tabs.ftl: tabs-close\n", output)
        self.assertFalse((self.out / "langpacks").exists())

    def test_languages_pinned_to_different_revisions_fail(self):
        self.translate("de")
        self.translate("fr")
        self.pin(de=self.revision, fr="0" * 40)
        output = self.run_script(status=1)
        self.assertIn("different revisions", output)
        self.assertFalse((self.out / "langpacks").exists())

    def test_a_language_mozilla_does_not_ship_fails(self):
        self.translate("tlh")
        output = self.run_script(status=1)
        self.assertIn("l10n/tlh is a language Mozilla does not ship", output)
        self.assertFalse((self.out / "langpacks").exists())


if __name__ == "__main__":
    if not (GECKO / "python/mozbuild").is_dir():
        sys.exit(f"error: no Gecko tree at {GECKO}; set SVAL_GECKO_TREE to one")
    unittest.main()
