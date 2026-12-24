/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Closed tabs belong to their workspace: History's list and the undo close tab
 * key offer the tabs closed in the workspace the window shows, whichever
 * window they closed in, and after that window has closed. A tab closed in
 * another workspace, which may have a jar of its own, waits for a window to
 * show it. The key opens the tab straight into its workspace's jar and never
 * reopens a closed window. In a private window the key reopens nothing from
 * any other window.
 */

const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);

const { SvalHistorySidebar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);
const { workspaceOfNode } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);

const CLOSED_URL =
  "https://example.com/browser/browser/components/sval/test/browser/sval_agent_page2.html";
const OWN_URL =
  "https://example.com/browser/browser/components/sval/test/browser/sval_quick_peek_links.html";
const KEPT_URL = OWN_URL + "?kept";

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
 * Forgets the tabs `win` keeps as closed, so the key can reach only what
 * the task closes.
 *
 * @param {Window} [win]
 */
function forgetClosedTabs(win = window) {
  while (SvalSessionStore.getClosedTabCountForWindow(win)) {
    SvalSessionStore.forgetClosedTab(win, 0);
  }
}

/**
 * Forgets every closed window now and when the task ends. The session keeps
 * at most `browser.sessionstore.max_windows_undo` of them, and a window
 * closed into a full list leaves its count where it was.
 */
function forgetClosedWindows() {
  const forget = () => {
    for (const { closedId } of SvalSessionStore.getClosedWindowData()) {
      SvalSessionStore.forgetClosedWindowById(closedId);
    }
  };
  forget();
  atTaskEnd(forget);
}

/**
 * @param {Window} win
 * @returns {number} the closed tabs History's menu offers in `win`.
 */
function offered(win) {
  const popup = win.document.getElementById("historyUndoPopup");
  popup.dispatchEvent(new win.Event("popupshowing", { bubbles: true }));
  return popup.querySelectorAll("menuitem[targetURI]").length;
}

/**
 * Presses undo close tab's key (Ctrl+Shift+T, Cmd+Shift+T on macOS) in
 * `win`, after making it the focused window, which takes the key.
 *
 * @param {Window} [win]
 */
async function pressUndoKey(win = window) {
  await within(SimpleTest.promiseFocus(win), 10_000, "the window's focus");
  EventUtils.synthesizeKey("t", { accelKey: true, shiftKey: true }, win);
}

add_task(async function history_offers_only_the_shown_workspaces_tabs() {
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "another window opening"
  );
  try {
    const here = offered(window);
    const there = offered(other);
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(other.gBrowser, CLOSED_URL),
      10_000,
      "a tab opening in the other window"
    );
    BrowserTestUtils.removeTab(tab);
    await TestUtils.waitForCondition(
      () => offered(other) === there + 1,
      "the other window offers its closed tab"
    );
    Assert.equal(offered(window), here, "and this window does not");
  } finally {
    await within(
      BrowserTestUtils.closeWindow(other),
      10_000,
      "the other window closing"
    );
  }
});

/**
 * Closing a selection of tabs is one close, which the key undoes whole:
 * every tab it took comes back at once, whatever closed in another
 * Workspace since.
 */
add_task(async function the_undo_key_reopens_a_closed_selection_whole() {
  forgetClosedTabs();
  const tabs = [];
  for (const url of [OWN_URL, CLOSED_URL]) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(gBrowser, url),
        10_000,
        "a tab opening"
      )
    );
  }
  await within(SvalPanel.observer.settled(), 10_000, "the tabs filed");
  const ids = tabs.map(tab => SvalPanel.observer.nodeIdFor(tab));
  const before = SvalSessionStore.getClosedTabCountForWindow(window);
  await within(SvalPanel._close(ids), 10_000, "the selection closing");
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(window) === before + 2,
    "Firefox keeps both closed tabs"
  );
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "another window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 10_000, "its closing")
  );
  await openAndClose(other, KEPT_URL);

  // The tab not on screen comes back unloaded, as a closed tab does.
  const back = () =>
    [OWN_URL, CLOSED_URL].map(url =>
      gBrowser.tabs.find(tab => tab.linkedBrowser.currentURI.spec === url)
    );
  await pressUndoKey();
  await TestUtils.waitForCondition(
    () => back().every(Boolean),
    "both tabs back from one press"
  );
  Assert.ok(
    keepsClosed(other, KEPT_URL),
    "and the other Workspace's tab stays closed"
  );
  for (const tab of back()) {
    BrowserTestUtils.removeTab(tab);
  }
});

/**
 * A workspace with a tab of its own, so a switch to it opens no blank tab,
 * and a window that shows it. Both go when the task ends.
 *
 * @returns {Promise<{win: Window, id: string}>}
 */
async function aWorkspaceInItsOwnWindow() {
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Followed",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await SvalPanel.engine.mutate({
    kind: "addTab",
    parent: id,
    name: "Kept",
    url: KEPT_URL,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "its closing");
    }
    await removeWorkspace(id);
  });
  await within(win.SvalPanel.started, 20_000, "its panel's startup");
  await SvalWindowWorkspace.of(win).switchTo(id);
  await within(win.SvalPanel.observer.settled(), 10_000, "the tabs filed");
  return { win, id };
}

add_task(async function a_closed_tab_outlives_its_window() {
  forgetClosedTabs();
  const home = SvalWindowWorkspace.of(window).id;
  const here = offered(window);
  // The window shows the workspace first, and closes a tab of it.
  const { win, id } = await aWorkspaceInItsOwnWindow();
  await openAndClose(win, CLOSED_URL);
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  Assert.equal(
    offered(window),
    here,
    "another workspace does not offer the tab"
  );

  await SvalWindowWorkspace.of(window).switchTo(id);
  await within(SvalPanel.observer.settled(), 10_000, "the switch filed");
  Assert.equal(offered(window), 1, "its own workspace does, in this window");
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, CLOSED_URL);
  await pressUndoKey();
  const reopened = await within(opened, 10_000, "the closed tab back");
  Assert.equal(offered(window), 0, "and it is closed no longer");
  BrowserTestUtils.removeTab(reopened);
  await SvalWindowWorkspace.of(window).switchTo(home);
  await within(SvalPanel.observer.settled(), 10_000, "the switch back");
});

add_task(async function a_closed_tab_reopens_in_its_own_workspace() {
  forgetClosedTabs();
  const { win, id } = await aWorkspaceInItsOwnWindow();
  await openAndClose(win, CLOSED_URL);
  const [{ closedId }] = SvalHistorySidebar.closedTabs(window, {
    workspace: null,
  });

  // As a click in the History panel's All Workspaces list, in a window that
  // shows another workspace.
  const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, CLOSED_URL);
  await within(
    SvalHistorySidebar.reopenClosed(window, closedId),
    10_000,
    "the reopening"
  );
  const reopened = await within(opened, 10_000, "the closed tab back");
  await within(win.SvalPanel.observer.settled(), 10_000, "the tab filed");
  Assert.equal(
    workspaceOfNode(
      win.SvalPanel.nodes,
      win.SvalPanel.observer.nodeIdFor(reopened)
    ),
    id,
    "in the workspace it closed in"
  );
});

add_task(async function the_undo_key_reopens_only_the_shown_workspaces_tab() {
  forgetClosedTabs();
  await openAndClose(window, OWN_URL);
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "another window opening"
  );
  try {
    await openAndClose(other, CLOSED_URL);
    const opened = BrowserTestUtils.waitForNewTab(gBrowser, OWN_URL);
    await pressUndoKey();
    const reopened = await within(opened, 10_000, "this window's tab back");
    BrowserTestUtils.removeTab(reopened);
    Assert.ok(
      keepsClosed(other, CLOSED_URL),
      "and the other workspace's tab, closed last, stays closed"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(other),
      10_000,
      "the other window closing"
    );
  }
});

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

add_task(async function the_undo_key_reopens_the_shown_workspaces_tab() {
  // A window of the task's own, so switching it leaves this one as it is.
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  const panel = win.SvalPanel;
  await within(panel._started.promise, 10_000, "its panel's startup");
  const home = SvalWindowWorkspace.of(win).id;
  const isolated = await panel._engine.mutate({
    kind: "addWorkspace",
    name: "Isolated undo",
    isolated: true,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  // A tab of its own, so the switch to it opens no blank tab.
  await panel._engine.mutate({
    kind: "addTab",
    parent: isolated,
    name: "Kept",
    url: KEPT_URL,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const show = async id => {
    await SvalWindowWorkspace.of(win).switchTo(id);
    await within(panel._observer.settled(), 10_000, "panel._observer settling");
  };
  try {
    forgetClosedTabs(win);
    await openAndClose(win, OWN_URL);
    await show(isolated);
    await openAndClose(win, CLOSED_URL);
    await show(home);

    let opened = BrowserTestUtils.waitForNewTab(win.gBrowser, OWN_URL);
    await pressUndoKey(win);
    BrowserTestUtils.removeTab(await within(opened, 10_000, "home's tab back"));
    await within(panel._observer.settled(), 10_000, "panel._observer settling");
    Assert.ok(
      keepsClosed(win, CLOSED_URL),
      "the isolated workspace's closed tab waits for its workspace"
    );

    await show(isolated);
    // A press sent while the focused tab was starting its first load never
    // reached the key's command here, so the workspace's own tab loads first.
    await pageReady(win.gBrowser.selectedBrowser, KEPT_URL);
    opened = BrowserTestUtils.waitForNewTab(win.gBrowser, CLOSED_URL);
    await pressUndoKey(win);
    const reopened = await within(opened, 10_000, "the isolated tab back");
    const jar = SvalWorkspaceJar.userContextIdFor(panel._nodes, isolated);
    Assert.notEqual(jar, 0, "the isolated workspace has a jar of its own");
    Assert.equal(
      reopened.userContextId,
      jar,
      "and the tab opened straight into it"
    );
    await show(home);
  } finally {
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the window closing"
    );
    await removeWorkspace(isolated);
  }
});

add_task(
  async function a_tab_reopened_into_a_new_jar_closes_back_to_its_opener() {
    const win = await within(
      BrowserTestUtils.openNewBrowserWindow(),
      15_000,
      "a window opening"
    );
    const panel = win.SvalPanel;
    await within(panel._started.promise, 10_000, "its panel's startup");
    const home = SvalWindowWorkspace.of(win).id;
    const id = await panel._engine.mutate({
      kind: "addWorkspace",
      name: "Reopen",
      isolated: false,
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    const kept = crypto.randomUUID();
    const other = crypto.randomUUID();
    for (const [tabId, url] of [
      [kept, KEPT_URL],
      [other, OWN_URL],
    ]) {
      await panel._engine.mutate({
        kind: "addTab",
        parent: id,
        name: url,
        url,
        id: tabId,
        now: Date.now(),
      });
    }
    const settled = () =>
      within(panel._observer.settled(), 10_000, "panel._observer settling");
    try {
      forgetClosedTabs(win);
      await SvalWindowWorkspace.of(win).switchTo(id);
      await settled();
      await openAndClose(win, CLOSED_URL);
      // The workspace has a jar of its own since the tab closed, so the key
      // reopens it afresh in that one (`SvalTabs`' `reopenClosedTab`).
      await panel._engine.mutate({
        kind: "setIsolation",
        id,
        isolated: true,
        now: Date.now(),
      });
      await panel.refresh();
      await settled();

      const opener = panel._observer.tabFor(kept);
      await selectTab(opener);
      await pageReady(opener.linkedBrowser, KEPT_URL);
      const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, CLOSED_URL);
      await pressUndoKey(win);
      const reopened = await within(opened, 10_000, "the closed tab back");
      await switchDone(win);
      Assert.notEqual(reopened.userContextId, 0, "in the workspace's own jar");
      Assert.equal(win.gBrowser.selectedTab, reopened, "it is selected");
      Assert.equal(
        win.gBrowser.visibleTabs.at(-1),
        reopened,
        "after the workspace's other tab, which a close with no opener selects"
      );

      const closed = BrowserTestUtils.waitForTabClosing(reopened);
      EventUtils.synthesizeKey("w", { accelKey: true }, win);
      await within(closed, 10_000, "the reopened tab closing");
      await switchDone(win);
      Assert.equal(
        win.gBrowser.selectedTab,
        opener,
        "closing it returns to the tab it was reopened over"
      );
      await SvalWindowWorkspace.of(win).switchTo(home);
      await settled();
    } finally {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the window closing"
      );
      await removeWorkspace(id);
    }
  }
);

add_task(async function the_undo_key_leaves_a_closed_window_closed() {
  forgetClosedTabs();
  forgetClosedWindows();
  await openAndClose(window, OWN_URL);
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "another window opening"
  );
  // A window closed before its panel shows a Workspace is never kept.
  await within(other.SvalPanel.started, 20_000, "the other window's panel");
  await within(
    BrowserTestUtils.openNewForegroundTab(other.gBrowser, CLOSED_URL),
    10_000,
    "a tab opening in the other window"
  );
  const closedWindows = SvalSessionStore.getClosedWindowCount();
  await within(
    BrowserTestUtils.closeWindow(other),
    10_000,
    "the other window closing"
  );
  // The window closes last, so Firefox's last closed action is a window.
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedWindowCount() === closedWindows + 1,
    "Firefox keeps the closed window"
  );
  const windows = BrowserWindowTracker.orderedWindows.length;

  const opened = BrowserTestUtils.waitForNewTab(gBrowser, OWN_URL);
  await pressUndoKey();
  const reopened = await within(opened, 10_000, "this window's tab back");
  BrowserTestUtils.removeTab(reopened);
  Assert.equal(
    BrowserWindowTracker.orderedWindows.length,
    windows,
    "no window opened"
  );
  Assert.equal(
    SvalSessionStore.getClosedWindowCount(),
    closedWindows + 1,
    "and the closed window stays closed"
  );
});

add_task(async function a_private_windows_key_reaches_no_other_window() {
  forgetClosedWindows();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a normal window opening"
  );
  // A window closed before its panel shows a Workspace is never kept.
  await within(other.SvalPanel.started, 20_000, "the normal window's panel");
  try {
    await openAndClose(win, OWN_URL);
    // The normal window closes last, so Firefox's last closed action is a
    // window the private window must not reach.
    await within(
      BrowserTestUtils.openNewForegroundTab(other.gBrowser, CLOSED_URL),
      10_000,
      "a tab opening in the normal window"
    );
    const closedWindows = SvalSessionStore.getClosedWindowCount();
    await within(
      BrowserTestUtils.closeWindow(other),
      10_000,
      "the normal window closing"
    );
    await TestUtils.waitForCondition(
      () => SvalSessionStore.getClosedWindowCount() === closedWindows + 1,
      "Firefox keeps the closed window"
    );

    const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, OWN_URL);
    await pressUndoKey(win);
    await within(opened, 10_000, "the private window's own tab back");
    Assert.equal(
      SvalSessionStore.getClosedWindowCount(),
      closedWindows + 1,
      "and the normal window stays closed"
    );
  } finally {
    if (!other.closed) {
      await within(
        BrowserTestUtils.closeWindow(other),
        10_000,
        "the normal window closing"
      );
    }
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the private window closing"
    );
  }
});
