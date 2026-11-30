#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Checks that scripts/check-push-in-queue.py refuses a push to a pull
request in a merge queue batch, and lets every other push through.

    python3 scripts/check-push-in-queue-test.py

scripts/lint.sh runs it.
"""

import importlib.util
import os
import unittest
from pathlib import Path
from unittest import mock

SCRIPT = Path(__file__).resolve().parent / "check-push-in-queue.py"
spec = importlib.util.spec_from_file_location("check_push_in_queue", SCRIPT)
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)

URL = "ssh://git@git.ellmtree.ai/Sval/sval.git"
SHA = "a" * 40
PUSH = [f"refs/heads/topic {SHA} refs/heads/topic {'b' * 40}"]


def lookup(queued):
    return lambda branch, auth: queued.get(branch)


@mock.patch.dict(os.environ, {"SVAL_PUSH_IN_QUEUE": ""})
class Push(unittest.TestCase):
    def test_a_push_to_a_pull_request_in_a_batch_is_refused(self):
        message = guard.check(URL, PUSH, "t", lookup({"topic": 2787}))
        self.assertIn("#2787", message)
        self.assertIn("hold", message)

    def test_other_pushes_go_through(self):
        self.assertIsNone(guard.check(URL, PUSH, "t", lookup({})))
        self.assertIsNone(guard.check("ssh://git@git.ellmtree.ai/Sval/sval-release.git", PUSH, "t", lookup({"topic": 1})))
        self.assertIsNone(guard.check(URL, [f"refs/tags/v1 {SHA} refs/tags/v1 {'0' * 40}"], "t", lookup({"v1": 1})))
        self.assertIsNone(guard.check(URL, PUSH, None, lookup({"topic": 1})))

    def test_the_override_pushes_anyway(self):
        with mock.patch.dict(os.environ, {"SVAL_PUSH_IN_QUEUE": "1"}):
            self.assertIsNone(guard.check(URL, PUSH, "t", lookup({"topic": 1})))

    def test_an_unreachable_forgejo_lets_the_push_through(self):
        def down(branch, auth):
            raise OSError("no route")
        self.assertIsNone(guard.check(URL, PUSH, "t", down))

    def test_the_token_is_found_in_the_mcp_config(self):
        config = {"projects": {"x": {"mcpServers": {"forgejo": {"env": {"FORGEJO_TOKEN": "secret"}}}}}}
        self.assertEqual(guard.find_token(config), "secret")
        self.assertIsNone(guard.find_token({"mcpServers": {}}))

    def test_remote_urls(self):
        for url in (URL, "https://git.ellmtree.ai/Sval/sval", "git@git.ellmtree.ai:Sval/sval.git"):
            self.assertTrue(guard.is_sval(url), url)
        for url in ("https://git.ellmtree.ai/Sval/sval-mobile.git", "https://gitlab.com/sval-browser/sval.git"):
            self.assertFalse(guard.is_sval(url), url)


if __name__ == "__main__":
    unittest.main()
