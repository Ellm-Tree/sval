#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Checks that scripts/check-installer-network.py still flags what it exists for.

A pattern that stops matching passes every file, so each case builds a small
tree and names the lines the check must flag and the near-misses it must pass.

    python3 scripts/check-installer-network-test.py

scripts/lint.sh runs it.
"""

import importlib.util
import pathlib
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parent / "check-installer-network.py"
spec = importlib.util.spec_from_file_location("check_installer_network", SCRIPT)
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)


def problems(files):
    """The (path, line) pairs the check flags in a tree holding `files`."""
    with tempfile.TemporaryDirectory() as tmp:
        root = pathlib.Path(tmp)
        for name in check.INSTALLER_DIRS:
            (root / name).mkdir(parents=True)
        for path, text in files.items():
            (root / path).parent.mkdir(parents=True, exist_ok=True)
            (root / path).write_text(text)
        return [(str(path), line) for path, line, _ in check.find_problems(root)]


NSIS = "browser/installer/windows/nsis"


class InstallerNetwork(unittest.TestCase):
    def test_flags_the_telemetry_host(self):
        text = "!define X 1\n!define TELEMETRY_BASE_URL https://incoming.telemetry.mozilla.org/submit\n"
        self.assertEqual(problems({f"{NSIS}/defines.nsi.in": text}), [(f"{NSIS}/defines.nsi.in", 2)])

    def test_flags_an_nsjson_http_request(self):
        for line in ("  nsJSON::Set /http ping", "nsjson::set  /HTTP ping"):
            with self.subTest(line):
                self.assertEqual(problems({f"{NSIS}/telemetry.nsh": line + "\n"}), [(f"{NSIS}/telemetry.nsh", 1)])

    def test_flags_httppostfile_calls_and_its_build_entry(self):
        call = 'HttpPostFile::Post $6 "Content-Type: application/json$\\r$\\n" $5\n'
        mk = "toolkit/mozapps/installer/windows/nsis/makensis.mk"
        self.assertEqual(
            problems({f"{NSIS}/uninstaller.nsi": call, mk: "\tHttpPostFile.dll \\\n"}),
            [(f"{NSIS}/uninstaller.nsi", 1), (mk, 1)],
        )

    def test_passes_the_near_misses(self):
        for text in (
            '  nsJSON::Set /tree ping "Url" /value "x"',
            '  nsJSON::Serialize /tree installation_data /file /unicode "a.json"',
            '  InetBgDL::Get "https://download.sval.app/x" "$PLUGINSDIR\\a"',
            "!define URLInfoAbout https://sval.app/",
            "; telemetry.mozilla.org docs",
        ):
            with self.subTest(text):
                self.assertEqual(problems({f"{NSIS}/installer.nsi": text + "\n"}), [])

    def test_a_missing_directory_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(FileNotFoundError):
                check.find_problems(pathlib.Path(tmp))


if __name__ == "__main__":
    unittest.main()
