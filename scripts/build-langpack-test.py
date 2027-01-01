#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Checks scripts/build-langpack.py against a small tree made for the test.

The tree is a git checkout with a commit standing for Mozilla's and one for
Sval's patches, beside a locale of Mozilla's translations and one of Sval's.
A pack that carries Mozilla's translation of a message Sval reworded says
something Sval no longer means, in a language nobody on the project may read.

The script runs on Mozilla's own Python, so the test borrows it from a real
tree: SVAL_GECKO_TREE, or this checkout's build/firefox. It reads nothing
else there.

    python3 scripts/build-langpack-test.py

scripts/lint.sh runs it.
"""

import hashlib
import json
import os
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
SCRIPT = REPO / "scripts/build-langpack.py"
GECKO = Path(os.environ.get("SVAL_GECKO_TREE", REPO / "build/firefox"))
LICENSE = (
    "# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store\n"
    "# Copyright 2026 Ellm Tree, Inc.\n"
)

L10N_TOML = """\
basepath = "../.."
[env]
    l = "{l10n_base}/{locale}/"
[[paths]]
    reference = "browser/locales/en-US/**"
    l10n = "{l}browser/**"
[[paths]]
    reference = "browser/branding/official/locales/en-US/**"
    l10n = "{l}browser/branding/official/**"
[[paths]]
    reference = "toolkit/locales/en-US/**"
    l10n = "{l}toolkit/**"
"""
BROWSER_JAR = """\
#filter substitution
[localization] @AB_CD@.jar:
  browser                               (%browser/**/*.ftl)

@AB_CD@.jar:
% locale browser @AB_CD@ %locale/browser/
    locale/browser/browser.properties   (%chrome/browser/browser.properties)
"""
TOOLKIT_JAR = """\
#filter substitution
[localization] @AB_CD@.jar:
  toolkit                               (%toolkit/**/*.ftl)
"""
BRANDING_JAR = """\
#filter substitution
[localization] @AB_CD@.jar:
  branding                              (en-US/**/*.ftl)

@AB_CD@.jar:
% locale branding @AB_CD@ %locale/branding/
  locale/branding/brand.properties      (en-US/brand.properties)
"""
SVAL_JAR = """\
#filter substitution
[localization] @AB_CD@.jar:
  sval                                  (en-US/*.ftl)
"""
EMPTY_JARS = (
    "netwerk/locales",
    "dom/locales",
    "security/manager/locales",
    "devtools/shared/locales",
    "devtools/client/locales",
    "devtools/startup/locales",
    "devtools/server",
)

# Mozilla's commit, then what Sval's patches leave.
MOZILLA = {
    "browser/config/version.txt": "153.9.0\n",
    "browser/locales/l10n.toml": L10N_TOML,
    "browser/locales/jar.mn": BROWSER_JAR,
    "toolkit/locales/jar.mn": TOOLKIT_JAR,
    **{f"{directory}/jar.mn": "#filter substitution\n" for directory in EMPTY_JARS},
    "browser/locales/en-US/browser/browser.ftl": (
        "# A comment that moz.l10n trims.\n"
        "kept = Kept\n"
        "home = Home\n"
        "reworded = Firefox words\n"
        "reworded-too = More Firefox words\n"
        "attribute-changed = Label\n    .tooltiptext = Firefox tip\n"
        "removed = Removed\n"
        "-term-kept = Kept Term\n"
        "-term-changed = Firefox Thing\n"
    ),
    "browser/locales/en-US/chrome/browser/browser.properties": (
        "kept=Kept\nhome=Home\nreworded=Firefox words\nreworded.too=More Firefox words\n"
    ),
    "browser/branding/official/locales/en-US/brand.ftl": "-brand-short-name = Firefox\n",
    "toolkit/locales/en-US/toolkit/global.ftl": "about = About\n",
    "toolkit/locales/en-US/toolkit/deleted.ftl": "deleted = Deleted\n",
}
PATCHED = {
    "browser/locales/en-US/browser/browser.ftl": (
        "kept = Kept\n"
        "home = Home\n"
        "reworded = Sval words\n"
        "reworded-too = More Sval words\n"
        "attribute-changed = Label\n    .tooltiptext = Sval tip\n"
        "added = Added by Sval\n"
        "-term-kept = Kept Term\n"
        "-term-changed = Sval Thing\n"
    ),
    "browser/locales/en-US/chrome/browser/browser.properties": (
        "kept=Kept\nhome=Home\nreworded=Sval words\nreworded.too=More Sval words\n"
    ),
    "toolkit/locales/en-US/toolkit/deleted.ftl": None,
}
# What scripts/sync-files.sh adds, which the tree's git never holds.
SVAL = {
    "browser/branding/sval/locales/jar.mn": BRANDING_JAR,
    "browser/branding/sval/locales/en-US/brand.ftl": LICENSE + "-brand-short-name = Sval\n",
    "browser/branding/sval/locales/en-US/brand.properties": "brandShortName=Sval\n",
    "browser/components/sval/locales/jar.mn": SVAL_JAR,
    "browser/components/sval/locales/en-US/panel.ftl": (
        LICENSE + "panel-title = Panel\npanel-stale = Old words\n"
    ),
    "browser/components/sval/locales/en-US/tabs.ftl": LICENSE + "tabs-close = Close Tab\n",
}
FIREFOX_L10N = {
    "de/browser/browser/browser.ftl": (
        "kept = Behalten\n"
        "home = Firefox-Startseite\n"
        "reworded = Firefox-Worte\n"
        "reworded-too = Mehr Firefox-Worte\n"
        "attribute-changed = Beschriftung\n    .tooltiptext = Firefox-Tipp\n"
        "removed = Entfernt\n"
        "only-german = Nur hier\n"
        "-term-kept = Behaltener Begriff\n"
        "-term-changed = Firefox-Ding\n"
    ),
    "de/browser/chrome/browser/browser.properties": (
        "kept=Behalten\nhome=Firefox-Startseite\nreworded=Firefox-Worte\nreworded.too=Mehr Firefox-Worte\n"
    ),
    "de/browser/branding/official/brand.ftl": "-brand-short-name = Firefox\n",
    "de/toolkit/toolkit/deleted.ftl": "deleted = Entfernt\n",
}
SVAL_L10N = {
    "de/panel.ftl": (
        LICENSE + "panel-title = Seitenleiste\npanel-stale = Alte Worte\npanel-gone = Weg\n"
    ),
    "de/old.ftl": LICENSE + "old = Alt\n",
    "de/old.properties.source.json": "{}\n",
    "de/GLOSSARY.md": "# Terms\n",
    "de/firefox/notes.txt": "Notes\n",
    "de/firefox/browser/browser/browser.ftl": "reworded = Svals Worte\nremoved = Nicht mehr\n",
    "de/firefox/browser/chrome/browser/browser.properties": "reworded=Svals Worte\n",
}


def write(root, files):
    for name, text in files.items():
        path = root / name
        if text is None:
            path.unlink()
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")


def git(tree, *args):
    command = ["git", "-C", str(tree), "-c", "user.name=t", "-c", "user.email=t@t"]
    return subprocess.run(
        [*command, "-c", "commit.gpgsign=false", *args],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()


class BuildLangpack(unittest.TestCase):
    maxDiff = None

    @classmethod
    def setUpClass(cls):
        cls.scratch = tempfile.TemporaryDirectory()
        root = Path(cls.scratch.name)
        cls.tree, cls.mozilla, cls.l10n = root / "tree", root / "firefox-l10n", root / "l10n"
        cls.out = root / "out"
        cls.tree.mkdir()
        git(cls.tree, "init", "-q")
        for files in (MOZILLA, PATCHED):
            write(cls.tree, files)
            git(cls.tree, "add", "-A")
            git(cls.tree, "commit", "-q", "-m", "tree")
        cls.pristine = git(cls.tree, "rev-parse", "HEAD~1")
        write(cls.tree, SVAL)
        for directory in ("python", "third_party/python", "testing/mozbase"):
            (cls.tree / directory).parent.mkdir(parents=True, exist_ok=True)
            (cls.tree / directory).symlink_to(GECKO / directory)
        write(cls.mozilla, FIREFOX_L10N)
        write(cls.l10n, SVAL_L10N)
        # The stamps are of the English above. The English of one message
        # then changes under its translation.
        cls.run_script("--stamp", "--locale", "de")
        panel = cls.tree / "browser/components/sval/locales/en-US/panel.ftl"
        panel.write_text(panel.read_text().replace("Old words", "New words"))
        cls.pack = cls.build("de", "0.1.0-rc.18", cls.out)

    @classmethod
    def tearDownClass(cls):
        cls.scratch.cleanup()

    @classmethod
    def run_script(cls, *args, status=0):
        result = subprocess.run(
            [sys.executable, "-I", str(SCRIPT), "--tree", str(cls.tree)]
            + ["--pristine", cls.pristine, "--l10n", str(cls.l10n), *args],
            capture_output=True,
            text=True,
        )
        assert result.returncode == status, result.stdout + result.stderr
        return result.stdout + result.stderr

    @classmethod
    def build(cls, locale, version, out):
        cls.run_script(
            *("--locale", locale, "--version", version),
            *("--l10n-base", str(cls.mozilla), "--out", str(out)),
        )
        return out / f"{locale}.xpi"

    def read(self, name):
        with zipfile.ZipFile(self.pack) as archive:
            return archive.read(name).decode()

    def test_the_same_inputs_give_the_same_bytes(self):
        again = self.build("de", "0.1.0-rc.18", self.out / "again")
        self.assertEqual(self.pack.read_bytes(), again.read_bytes())
        with zipfile.ZipFile(self.pack) as archive:
            names = archive.namelist()
            self.assertEqual({info.date_time for info in archive.infolist()}, {(1980, 1, 1, 0, 0, 0)})
        self.assertEqual(names, sorted(names))

    def test_the_pack_holds_what_the_jar_manifests_name(self):
        with zipfile.ZipFile(self.pack) as archive:
            names = archive.namelist()
        self.assertEqual(
            names,
            [
                "browser/chrome/de/locale/branding/brand.properties",
                "browser/chrome/de/locale/browser/browser.properties",
                "browser/localization/de/branding/brand.ftl",
                "browser/localization/de/browser/browser.ftl",
                "browser/localization/de/sval/panel.ftl",
                "browser/localization/de/sval/tabs.ftl",
                "localization/de/toolkit/global.ftl",
                "manifest.json",
            ],
        )

    def test_a_fluent_message_sval_changed_takes_no_mozilla_translation(self):
        text = self.read("browser/localization/de/browser/browser.ftl")
        self.assertIn("kept = Behalten\n", text)
        self.assertIn("-term-kept = Behaltener Begriff\n", text)
        # Sval's translation of the first; none of the second, the changed
        # attribute or the message Sval added, so those show in English.
        self.assertIn("reworded = Svals Worte\n", text)
        for gone in ("reworded-too", "attribute-changed", "added", "removed", "only-german", "Firefox"):
            self.assertNotIn(gone, text)
        self.assertNotIn("Nicht mehr", text)

    def test_a_translation_naming_firefox_where_english_does_not_stays_out(self):
        self.assertNotIn("home", self.read("browser/localization/de/browser/browser.ftl"))
        self.assertIn("home = Home\n", self.read("browser/chrome/de/locale/browser/browser.properties"))

    def test_a_term_sval_changed_is_carried_in_english(self):
        text = self.read("browser/localization/de/browser/browser.ftl")
        self.assertIn("-term-changed = Sval Thing\n", text)

    def test_a_properties_key_sval_changed_is_carried_in_english(self):
        text = self.read("browser/chrome/de/locale/browser/browser.properties")
        self.assertIn("kept = Behalten\n", text)
        self.assertIn("reworded = Svals Worte\n", text)
        self.assertIn("reworded.too = More Sval words\n", text)
        self.assertNotIn("Firefox", text)

    def test_a_file_with_no_translation_is_there_and_empty(self):
        self.assertEqual(self.read("browser/localization/de/sval/tabs.ftl"), LICENSE)
        self.assertEqual(self.read("localization/de/toolkit/global.ftl"), "")

    def test_the_brand_is_svals(self):
        self.assertEqual(
            self.read("browser/localization/de/branding/brand.ftl"),
            LICENSE + "-brand-short-name = Sval\n",
        )
        with zipfile.ZipFile(self.pack) as archive:
            for name in archive.namelist():
                self.assertNotIn("Firefox", archive.read(name).decode(), name)

    def test_stale_and_obsolete_translations_stay_out(self):
        self.assertEqual(
            self.read("browser/localization/de/sval/panel.ftl"),
            LICENSE + "panel-title = Seitenleiste\n",
        )

    def test_the_manifest_is_svals(self):
        manifest = json.loads(self.read("manifest.json"))
        gecko = manifest["browser_specific_settings"]["gecko"]
        self.assertEqual(
            gecko,
            {
                "id": "langpack-de@sval.app",
                "strict_min_version": "153.0",
                "strict_max_version": "153.*",
            },
        )
        self.assertEqual(manifest["langpack_id"], "de")
        self.assertEqual(manifest["version"], "0.1.0.18")
        self.assertEqual(manifest["languages"]["de"]["version"], "0.1.0-rc.18")
        self.assertEqual(
            manifest["languages"]["de"]["chrome_resources"],
            {
                "branding": "browser/chrome/de/locale/branding/",
                "browser": "browser/chrome/de/locale/browser/",
            },
        )
        self.assertNotIn("update_url", json.dumps(manifest))
        self.assertNotIn("mozilla", json.dumps(manifest).lower())

    def test_a_release_follows_its_candidates(self):
        pack = self.build("de", "0.1.0", self.out / "release")
        with zipfile.ZipFile(pack) as archive:
            manifest = json.loads(archive.read("manifest.json"))
        self.assertEqual(manifest["version"], "0.1.0.999999999")
        self.run_script(
            *("--locale", "de", "--version", "0.1.0-beta", "--out", str(self.out)),
            *("--l10n-base", str(self.mozilla)),
            status=1,
        )

    def test_check_reports_each_locale(self):
        report = self.run_script("--check", "--l10n-base", str(self.mozilla))
        self.assertEqual(
            report.splitlines(),
            [
                "de: 9 missing",
                "  brand.ftl: -brand-short-name",
                "  firefox/browser/browser/browser.ftl: -term-changed",
                "  firefox/browser/browser/browser.ftl: added",
                "  firefox/browser/browser/browser.ftl: attribute-changed",
                "  firefox/browser/browser/browser.ftl: home",
                "  firefox/browser/browser/browser.ftl: reworded-too",
                "  firefox/browser/chrome/browser/browser.properties: home",
                "  firefox/browser/chrome/browser/browser.properties: reworded.too",
                "  tabs.ftl: tabs-close",
                "de: 1 stale",
                "  panel.ftl: panel-stale",
                "de: 4 obsolete",
                "  firefox/browser/browser/browser.ftl: removed",
                "  panel.ftl: panel-gone",
                "  old.ftl",
                "  old.properties.source.json",
            ],
        )
        self.run_script("--check", "--strict", status=1)

    def test_check_passes_over_what_is_not_a_translation(self):
        report = self.run_script("--check", "--l10n-base", str(self.mozilla))
        self.assertNotIn("GLOSSARY.md", report)
        self.assertNotIn("notes.txt", report)

    def test_list_names_each_pack(self):
        out = self.out / "list"
        packs = [self.build(locale, "0.1.0-rc.18", out) for locale in ("fr", "de")]
        self.run_script("--list", str(out / "packs.json"))
        first = (out / "packs.json").read_bytes()
        self.assertEqual(
            json.loads(first),
            {
                "version": "0.1.0-rc.18",
                "packs": [
                    {
                        "locale": pack.stem,
                        "file": pack.name,
                        "size": pack.stat().st_size,
                        "sha256": hashlib.sha256(pack.read_bytes()).hexdigest(),
                    }
                    for pack in sorted(packs)
                ],
            },
        )
        self.run_script("--list", str(out / "packs.json"))
        self.assertEqual((out / "packs.json").read_bytes(), first)
        self.build("fr", "0.1.0", out)
        self.run_script("--list", str(out / "packs.json"), status=1)


if __name__ == "__main__":
    if not (GECKO / "python/mozbuild").is_dir():
        sys.exit(f"error: no Gecko tree at {GECKO}; set SVAL_GECKO_TREE to one")
    unittest.main()
