/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * An extension's `sessions.restore` reopens a closed tab as undo close
 * tab's key does: only into a window that shows the workspace the tab
 * closed in, straight into that workspace's jar. A tab closed in an
 * isolated workspace never loads in another workspace's window, so the
 * isolated workspace's cookies never reach a page shown there. A closed
 * window comes back showing its own workspace, its tabs in its jar.
 */

const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);
const SvalTree = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { CURRENT_WORKSPACE_KEY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);

const CLOSED_URL =
  "https://example.com/browser/browser/components/sval/test/browser/sval_agent_page2.html";
const KEPT_URL =
  "https://example.com/browser/browser/components/sval/test/browser/sval_quick_peek_links.html?kept";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Loads an extension with the `sessions` and `tabs` permissions, which
 * lists and restores closed tabs and windows when the test asks.
 *
 * @returns {Promise<object>}
 */
async function loadExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: "sessions@sval.invalid" } },
      permissions: ["sessions", "tabs"],
    },
    background() {
      browser.test.onMessage.addListener(async (message, sessionId) => {
        try {
          if (message === "recent") {
            const closed = await browser.sessions.getRecentlyClosed();
            browser.test.sendMessage(
              "recent",
              closed.map(({ tab, window }) =>
                tab
                  ? { sessionId: tab.sessionId, url: tab.url }
                  : {
                      sessionId: window.sessionId,
                      // A window closed with no page in it has no `tabs`.
                      urls: (window.tabs ?? []).map(each => each.url),
                    }
              )
            );
            return;
          }
          const restored = await browser.sessions.restore(sessionId);
          browser.test.sendMessage("restored", {
            tab: restored.tab?.id ?? null,
            window: restored.window?.id ?? null,
          });
        } catch (err) {
          browser.test.sendMessage(
            message === "recent" ? "recent" : "restored",
            {
              error: err.message,
            }
          );
        }
      });
    },
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "the extension's unload"));
  return extension;
}

/**
 * @param {object} extension
 * @returns {Promise<object[]>} what `sessions.getRecentlyClosed` lists.
 */
async function recentlyClosed(extension) {
  extension.sendMessage("recent");
  return within(
    extension.awaitMessage("recent"),
    10_000,
    "the recently closed list"
  );
}

/**
 * @param {object} extension
 * @param {string} [sessionId]
 * @returns {Promise<object>} what `sessions.restore` gave the extension:
 *   `{ tab, window }` or `{ error }`.
 */
async function restore(extension, sessionId) {
  extension.sendMessage("restore", sessionId);
  return within(extension.awaitMessage("restored"), 20_000, "the restore");
}

/**
 * Records the jar of every request for `url` until the task ends.
 *
 * @param {string} url
 * @returns {number[]} the requests' `userContextId`s, in order.
 */
function jarsOfRequests(url) {
  const jars = [];
  const observer = {
    observe(subject) {
      const channel = subject.QueryInterface(Ci.nsIHttpChannel);
      if (channel.URI.spec === url) {
        jars.push(channel.loadInfo.originAttributes.userContextId);
      }
    },
  };
  Services.obs.addObserver(observer, "http-on-modify-request");
  atTaskEnd(() =>
    Services.obs.removeObserver(observer, "http-on-modify-request")
  );
  return jars;
}

/**
 * @param {string} url
 * @returns {object[]} every open tab whose node is at `url`, as
 *   `{ tab, workspace, jar }`, `workspace` from the tree.
 */
function tabsAt(url) {
  const found = [];
  for (const win of BrowserWindowTracker.orderedWindows) {
    const nodes = win.SvalPanel?.nodes ?? {};
    for (const tab of win.gBrowser.tabs) {
      const id = win.SvalPanel?.observer?.nodeIdFor(tab);
      const at = nodes[id]?.content?.url ?? tab.linkedBrowser.currentURI.spec;
      if (at === url) {
        found.push({
          tab,
          workspace: id ? SvalTree.workspaceOfNode(nodes, id) : null,
          jar: tab.userContextId,
        });
      }
    }
  }
  return found;
}

/**
 * Opens `url` in `win` and closes it, and waits for Firefox to keep it.
 *
 * @param {Window} win
 * @param {string} url
 */
async function openAndClose(win, url) {
  const before = SvalSessionStore.getClosedTabCountForWindow(win);
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, url),
    10_000,
    "a tab opening"
  );
  BrowserTestUtils.removeTab(tab);
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(win) === before + 1,
    "Firefox keeps the closed tab"
  );
}

/**
 * A window of the task's own on its own home workspace, and an isolated
 * workspace with a tab of its own, so a switch to it opens no blank tab.
 * Both go when the task ends.
 *
 * @returns {Promise<object>} `{ win, panel, home, isolated, jar, show }`.
 */
async function windowAndIsolatedWorkspace() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  const panel = win.SvalPanel;
  await within(panel.started, 10_000, "its panel's startup");
  const home = SvalWindowWorkspace.of(win).id;
  const isolated = await panel.engine.mutate({
    kind: "addWorkspace",
    name: "Isolated sessions",
    isolated: true,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await panel.engine.mutate({
    kind: "addTab",
    parent: isolated,
    name: "Kept",
    url: KEPT_URL,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the window closing"
      );
    }
    await removeWorkspace(isolated);
  });
  await panel.refresh();
  const jar = SvalWorkspaceJar.userContextIdFor(panel.nodes, isolated);
  Assert.notEqual(jar, 0, "the isolated workspace has a jar of its own");
  const show = async id => {
    await within(
      SvalWindowWorkspace.of(win).switchTo(id),
      10_000,
      "the switch"
    );
    await within(panel.observer.settled(), 10_000, "the observer settling");
  };
  while (SvalSessionStore.getClosedTabCountForWindow(win)) {
    SvalSessionStore.forgetClosedTab(win, 0);
  }
  return { win, panel, home, isolated, jar, show };
}

/**
 * @param {Window} win
 * @param {string} url
 * @returns {boolean} whether `win` keeps a closed tab last at `url`.
 */
function keepsClosed(win, url) {
  return SvalSessionStore.getClosedTabDataForWindow(win).some(
    ({ state }) => state.entries.at(-1)?.url === url
  );
}

/**
 * Waits for each window's observer to file what it has.
 */
async function settleAll() {
  for (const win of BrowserWindowTracker.orderedWindows) {
    if (win.SvalPanel?.observer) {
      await within(
        win.SvalPanel.observer.settled(),
        10_000,
        "an observer settling"
      );
    }
  }
}

add_task(async function a_tab_restored_by_id_waits_for_its_workspace() {
  const extension = await loadExtension();
  const { win, panel, home, isolated, jar, show } =
    await windowAndIsolatedWorkspace();
  await show(isolated);
  await openAndClose(win, CLOSED_URL);
  await show(home);

  const listed = (await recentlyClosed(extension)).find(
    each => each.url === CLOSED_URL
  );
  Assert.ok(listed, "the extension lists the closed tab");

  const requests = jarsOfRequests(CLOSED_URL);
  const answer = await restore(extension, listed.sessionId);
  await settleAll();
  // A tab that opened sends its request as it loads.
  for (const { tab } of tabsAt(CLOSED_URL)) {
    await pageReady(tab.linkedBrowser, CLOSED_URL);
  }
  Assert.deepEqual(
    requests,
    [],
    "nothing loads the tab while its window shows another workspace"
  );
  Assert.deepEqual(tabsAt(CLOSED_URL), [], "no tab opens for it");
  Assert.ok("error" in answer, "the extension is told it stays closed");
  Assert.ok(
    keepsClosed(win, CLOSED_URL),
    "and the closed tab waits for its workspace"
  );

  await show(isolated);
  await pageReady(win.gBrowser.selectedBrowser, KEPT_URL);
  const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, CLOSED_URL);
  const again = await restore(extension, listed.sessionId);
  const reopened = await within(opened, 10_000, "the isolated tab back");
  await within(panel.observer.settled(), 10_000, "the observer settling");
  Assert.ok(!("error" in again), "shown its workspace, the window takes it");
  Assert.equal(reopened.userContextId, jar, "straight into the jar");
  Assert.equal(
    SvalTree.workspaceOfNode(panel.nodes, panel.observer.nodeIdFor(reopened)),
    isolated,
    "in the workspace it closed in"
  );
  Assert.ok(
    requests.length && requests.every(each => each === jar),
    `every request for it went out in the isolated jar: ${requests}`
  );
  await show(home);
});

add_task(async function a_tab_closed_as_its_window_opens_comes_back_there() {
  const extension = await loadExtension();
  const url = `${CLOSED_URL}?early`;

  const starting = TestUtils.topicObserved("browser-window-before-show");
  const opening = BrowserTestUtils.openNewBrowserWindow();
  const [win] = await within(starting, 15_000, "a window starting");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  // Closed before the window's panel has chosen a Workspace, so the closed
  // tab has none on record.
  const tab = win.gBrowser.addTrustedTab(null, { skipLoad: true });
  SvalSessionStore.setTabState(tab, {
    entries: [
      { url, triggeringPrincipal_base64: E10SUtils.SERIALIZED_SYSTEMPRINCIPAL },
    ],
    index: 1,
  });
  const shown = SvalSessionStore.getCustomWindowValue(
    win,
    CURRENT_WORKSPACE_KEY
  );
  win.gBrowser.removeTab(tab);
  await within(opening, 15_000, "the window opening");
  Assert.ok(!shown, "the tab closed before its window had a Workspace");
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  Assert.ok(
    SvalSessionStore.getCustomWindowValue(win, CURRENT_WORKSPACE_KEY),
    "the window has one since"
  );

  const listed = (await recentlyClosed(extension)).find(
    each => each.url === url
  );
  Assert.ok(listed, "the extension lists the closed tab");
  const answer = await restore(extension, listed.sessionId);
  await settleAll();
  Assert.ok(!("error" in answer), "the tab comes back");
  const back = tabsAt(url).map(found => found.tab);
  const windows = back.map(each => each.documentGlobal);
  for (const each of back) {
    BrowserTestUtils.removeTab(each);
  }
  await settleAll();
  Assert.equal(windows.length, 1, "once");
  Assert.equal(windows[0], win, "in the window it closed in");
});

add_task(async function the_latest_closed_tab_waits_for_its_workspace() {
  const extension = await loadExtension();
  const { win, home, isolated, show } = await windowAndIsolatedWorkspace();
  await show(isolated);
  await openAndClose(win, CLOSED_URL);
  await show(home);

  const requests = jarsOfRequests(CLOSED_URL);
  const answer = await restore(extension);
  await settleAll();
  for (const { tab } of tabsAt(CLOSED_URL)) {
    await pageReady(tab.linkedBrowser, CLOSED_URL);
  }
  Assert.deepEqual(
    requests,
    [],
    "nothing loads the tab while its window shows another workspace"
  );
  Assert.deepEqual(tabsAt(CLOSED_URL), [], "no tab opens for it");
  Assert.ok("error" in answer, "the extension is told it stays closed");
  Assert.ok(keepsClosed(win, CLOSED_URL), "and the closed tab waits");
});

add_task(async function a_restored_window_shows_its_isolated_workspace() {
  const extension = await loadExtension();
  const { win, isolated, jar, show } = await windowAndIsolatedWorkspace();
  await show(isolated);
  await pageReady(win.gBrowser.selectedBrowser, KEPT_URL);
  const closedWindows = SvalSessionStore.getClosedWindowCount();
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedWindowCount() === closedWindows + 1,
    "Firefox keeps the closed window"
  );

  const listed = (await recentlyClosed(extension)).find(each =>
    each.urls?.includes(KEPT_URL)
  );
  Assert.ok(listed, "the extension lists the closed window");

  const requests = jarsOfRequests(KEPT_URL);
  const opening = BrowserTestUtils.domWindowOpenedAndLoaded();
  const answer = await restore(extension, listed.sessionId);
  const reopened = await within(opening, 20_000, "the window reopening");
  atTaskEnd(async () => {
    if (!reopened.closed) {
      await within(
        BrowserTestUtils.closeWindow(reopened),
        10_000,
        "the reopened window closing"
      );
    }
  });
  Assert.ok(!("error" in answer), "the window comes back");
  await within(reopened.SvalPanel.started, 20_000, "its panel's startup");
  await within(
    reopened.SvalPanel.observer.settled(),
    10_000,
    "its observer settling"
  );
  Assert.equal(
    SvalWindowWorkspace.of(reopened).id,
    isolated,
    "it shows the workspace it closed on"
  );
  // The window's first tab, a blank page in no workspace, comes back with
  // it and loads nothing.
  const filed = reopened.gBrowser.tabs.filter(tab =>
    reopened.SvalPanel.observer.nodeIdFor(tab)
  );
  Assert.ok(filed.length, "the workspace's tab comes back");
  for (const tab of filed) {
    Assert.equal(tab.userContextId, jar, "each tab of it is in the jar");
  }
  await pageReady(filed[0].linkedBrowser, KEPT_URL);
  Assert.ok(
    requests.length && requests.every(each => each === jar),
    `every request for its page went out in the jar: ${requests}`
  );
});
