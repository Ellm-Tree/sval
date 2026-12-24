# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""A tab's history and the closed tabs survive a quit, a killed process and
the launches after them.

Firefox's Sanitizer clears the new tab page's jar as the browser quits,
after the windows close, and again as each launch after the first restores
its windows. `SvalSessionStore` hears both, and neither may take a page, the
session file's backup or the files an upgrade keeps. Only a harness that
restarts the browser runs them.
"""

import signal

from marionette_harness import MarionetteTestCase

# Runs in the chrome scope of the front window. `done` is the async
# script's callback.
PRELUDE = """
const done = arguments[arguments.length - 1];
const win = Services.wm.getMostRecentWindow("navigator:browser");
const { SvalTabBrowser } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs"
);
const { SvalSessionStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs"
);
const { SvalSessionFile } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionFile.sys.mjs"
);
const until = async (test, what, ms = 30000) => {
  const end = Date.now() + ms;
  for (;;) {
    const value = await test();
    if (value) {
      return value;
    }
    if (Date.now() > end) {
      throw new Error("timed out: " + what);
    }
    await new Promise(resolve => win.setTimeout(resolve, 100));
  }
};
const run = body =>
  body().then(done, err => done({ error: String(err) + "\\n" + err.stack }));
const ready = async () => {
  await until(() => win.SvalPanel?.engine, "the panel's engine");
  await win.SvalPanel.started;
  await SvalSessionStore.promiseAllWindowsRestored;
};
const tabs = () => SvalTabBrowser.of(win);
const nodeOf = tab => win.SvalPanel.observer?.nodeIdFor(tab) ?? null;
const tabFor = id => tabs().tabs.find(tab => nodeOf(tab) === id);
const entriesOf = tab =>
  JSON.parse(SvalSessionStore.getTabState(tab)).entries?.length ?? 0;
"""


class TestSvalSessionRestart(MarionetteTestCase):
    def setUp(self):
        super().setUp()
        self.marionette.set_context("chrome")
        self.first = self.marionette.absolute_url("empty.html")
        self.second = self.marionette.absolute_url("clicks.html")

    def tearDown(self):
        self.marionette.restart(in_app=False, clean=True)
        super().tearDown()

    def chrome(self, body, args=None):
        result = self.marionette.execute_async_script(
            PRELUDE + "run(async () => {" + body + "});",
            script_args=args or [],
            script_timeout=90000,
            new_sandbox=False,
        )
        if isinstance(result, dict) and result.get("error"):
            self.fail(result["error"])
        return result

    def open_with_history(self):
        """Opens a tab that went from one page to another, and closes a tab:
        returns the open tab's node id and the closed tab's address."""
        return self.chrome(
            """
            await ready();
            const [first, second] = arguments;
            const sys = Services.scriptSecurityManager.getSystemPrincipal();
            const load = async (tab, url) => {
              tab.linkedBrowser.loadURI(Services.io.newURI(url), {
                triggeringPrincipal: sys,
              });
              await until(
                () =>
                  tab.linkedBrowser.currentURI?.spec === url &&
                  !tab.linkedBrowser.webProgress?.isLoadingDocument,
                "the load of " + url
              );
            };
            const tab = tabs().addTrustedTab(first);
            await load(tab, first);
            await load(tab, second);
            const closing = tabs().addTrustedTab(first + "?closed");
            await load(closing, first + "?closed");
            await until(() => nodeOf(tab) && nodeOf(closing), "the tabs' nodes");
            await until(() => entriesOf(tab) == 2, "the tab's two entries");
            tabs().removeTab(closing);
            await until(
              () => SvalSessionStore.getClosedTabCountForWindow(win) > 0,
              "the closed tab"
            );
            return { id: nodeOf(tab), closed: first + "?closed" };
            """,
            [self.first, self.second],
        )

    def wait_for_written(self, opened):
        """Waits until the session file holds the tab's two entries and the
        closed tab, as a crash would leave it."""
        self.chrome(
            """
            const [id, closed] = arguments;
            await until(async () => {
              const read = await SvalSessionFile.read();
              const state = read?.state;
              const page = state?.pages?.[id];
              const closedTabs = state?.closedTabs ?? [];
              return (
                page?.entries?.length == 2 &&
                closedTabs.some(t => t.state?.entries?.[0]?.url == closed)
              );
            }, "the session file holding the tab and the closed tab", 60000);
            """,
            [opened["id"], opened["closed"]],
        )

    def assert_survived(self, opened, why, entries=2):
        result = self.chrome(
            """
            await ready();
            const [id, closed] = arguments;
            const tab = await until(() => tabFor(id), "the tab's return");
            // The launch clears the new tab page's jar as the windows finish
            // restoring: wait past it.
            await new Promise(resolve => win.setTimeout(resolve, 3000));
            const read = await SvalSessionFile.read();
            const closedTabs = SvalSessionStore.getClosedTabDataForWindow(
              win
            ).map(t => t.state?.entries?.[0]?.url);
            return {
              entries: entriesOf(tab),
              filed: read?.state?.pages?.[id]?.entries?.length ?? 0,
              closed: closedTabs.includes(closed),
            };
            """,
            [opened["id"], opened["closed"]],
        )
        self.assertEqual(
            result["entries"], entries, f"the tab keeps its history {why}"
        )
        self.assertEqual(
            result["filed"], entries, f"the session file keeps the tab's page {why}"
        )
        self.assertTrue(result["closed"], f"the closed tab can come back {why}")

    def test_a_quit_and_the_launch_after_keep_the_session(self):
        opened = self.open_with_history()
        self.marionette.restart(in_app=True)
        self.marionette.set_context("chrome")
        self.assert_survived(opened, "after a quit")
        # The second launch is the first whose start clears the jar.
        self.marionette.restart(in_app=True)
        self.marionette.set_context("chrome")
        self.assert_survived(opened, "after a second quit")

    def test_an_upgrade_from_firefoxs_session_keeps_it(self):
        # The first launch of this build on a profile Firefox's session
        # store wrote, as an update from a build with Firefox's session
        # store leaves it: the tab's history and the closed tab come from
        # Firefox's file, and stay through the quits after.
        opened = self.open_with_history()
        third = self.first + "?third"
        closed = self.first + "?closed-in-firefox"
        self.chrome(
            """
            const [id, first, second, third, closed] = arguments;
            const { SvalWindowWorkspace } = ChromeUtils.importESModule(
              "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs"
            );
            const { CURRENT_WORKSPACE_KEY } = ChromeUtils.importESModule(
              "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
            );
            const session = {
              windows: [
                {
                  extData: {
                    [CURRENT_WORKSPACE_KEY]: SvalWindowWorkspace.of(win).id,
                  },
                  tabs: [
                    {
                      // It ends on the tree's address, as a page the tree
                      // still points at does.
                      entries: [third, first, second].map(url => ({ url })),
                      index: 3,
                      extData: { "sval-node-id": id },
                    },
                  ],
                  _closedTabs: [
                    {
                      state: { entries: [{ url: closed }], index: 1 },
                      title: "Closed in Firefox",
                      closedAt: Date.now(),
                    },
                  ],
                  selected: 1,
                },
              ],
              _closedWindows: [],
              cookies: [],
            };
            const dir = PathUtils.profileDir;
            // Firefox's file is read when it is the newest session file.
            for (const name of ["sval-session.jsonlz4", "sval-session-backup.jsonlz4"]) {
              await IOUtils.remove(PathUtils.join(dir, name), { ignoreAbsent: true });
            }
            await IOUtils.writeJSON(
              PathUtils.join(dir, "sessionstore.jsonlz4"),
              session,
              { compress: true }
            );
            """,
            [opened["id"], self.first, self.second, third, closed],
        )
        # A killed process writes nothing more, so the launch reads the file
        # Firefox's session store would have left.
        self.marionette.instance.runner.stop(sig=signal.SIGKILL)
        self.marionette.delete_session(send_request=False)
        self.marionette.start_session()
        self.marionette.set_context("chrome")
        upgraded = {"id": opened["id"], "closed": closed}
        self.assert_survived(upgraded, "after the upgrade", entries=3)
        self.marionette.restart(in_app=True)
        self.marionette.set_context("chrome")
        self.assert_survived(upgraded, "after a quit since the upgrade", entries=3)
        self.assertTrue(
            self.chrome(
                """
                return IOUtils.exists(
                  PathUtils.join(PathUtils.profileDir, "sessionstore.jsonlz4")
                );
                """
            ),
            "the previous build's session stays for a return to it",
        )

    def test_cookies_cleared_at_a_quit_stay_out_of_the_session(self):
        opened = self.open_with_history()
        self.wait_for_written(opened)
        self.marionette.set_pref("privacy.sanitize.sanitizeOnShutdown", True)
        self.marionette.set_pref(
            "privacy.clearOnShutdown_v2.cookiesAndStorage", True
        )
        self.chrome(
            """
            Services.cookies.add(
              "example.com", "/", "sval-session-test", "signed-in", false,
              false, true, 0, {}, Ci.nsICookie.SAMESITE_LAX,
              Ci.nsICookie.SCHEME_HTTPS
            );
            // An upgrade's session files hold cookies too.
            await IOUtils.writeJSON(
              PathUtils.join(PathUtils.profileDir, "sessionstore.jsonlz4"),
              { windows: [], cookies: [{ name: "sval-session-test" }] },
              { compress: true }
            );
            """
        )
        self.marionette.restart(in_app=True)
        self.marionette.set_context("chrome")
        self.assert_survived(opened, "after a quit that clears cookies")
        found = self.chrome(
            """
            const found = Services.cookies.cookies
              .filter(cookie => cookie.name == "sval-session-test")
              .map(() => "the cookie service");
            for (const name of [
              "sval-session.jsonlz4",
              "sval-session-backup.jsonlz4",
              "sessionstore.jsonlz4",
            ]) {
              const path = PathUtils.join(PathUtils.profileDir, name);
              if (await IOUtils.exists(path)) {
                const held = await IOUtils.readJSON(path, { decompress: true });
                if (JSON.stringify(held).includes("sval-session-test")) {
                  found.push(name);
                }
              }
            }
            return found;
            """
        )
        self.assertEqual(found, [], "no copy of the cleared cookie is left")

    def test_the_launch_after_a_killed_process_keeps_the_session(self):
        # A launch after the first clears the jar as its windows restore.
        self.marionette.restart(in_app=True)
        self.marionette.set_context("chrome")
        opened = self.open_with_history()
        self.wait_for_written(opened)
        # The runner's stop is a SIGKILL: no shutdown code runs, as in a
        # crash. A session started on a binary that has exited starts it
        # again on the same profile.
        self.marionette.instance.runner.stop(sig=signal.SIGKILL)
        self.marionette.delete_session(send_request=False)
        self.marionette.start_session()
        self.marionette.set_context("chrome")
        self.assert_survived(opened, "after the process was killed")

    def test_a_session_starts_while_a_restore_closes_the_selected_tab(self):
        # A client that connects at launch waits for the selected tab's page,
        # and Sval's restore can close that tab meanwhile.
        slow = self.marionette.absolute_url("slow?delay=4")
        self.chrome(
            """
            await ready();
            const [slow] = arguments;
            const tab = tabs().addTrustedTab(slow);
            tabs().selectedTab = tab;
            await until(
              () => tab.linkedBrowser.webProgress?.isLoadingDocument,
              "the slow page's load"
            );
            const { setTimeout } = ChromeUtils.importESModule(
              "resource://gre/modules/Timer.sys.mjs"
            );
            const model = tabs();
            setTimeout(() => model.removeTab(tab), 1500);
            """,
            [slow],
        )
        self.marionette.delete_session()
        self.marionette.start_session()
        self.assertIn(
            self.marionette.current_window_handle,
            self.marionette.window_handles,
            "the session is on a tab that is still open",
        )
