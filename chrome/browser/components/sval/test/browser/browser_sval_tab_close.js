/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Closing a tab writes its node's delete to the Workspace tree first, and
 * the tab closes once the delete lands (`SvalTabBrowser.closeTabs`). The
 * user's own close shows at once: the tab is hidden while the delete waits.
 * These tasks hold the delete in the engine to see the window while it
 * waits.
 */

const { holdEngineCalls, failEngineCalls } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestFault.sys.mjs"
);
const { PromptTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PromptTestUtils.sys.mjs"
);

/** The workspace the window shows between tasks. */
let home = null;

add_setup(async function () {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  home = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Home",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();
  Assert.ok(
    await within(
      SvalWindowWorkspace.of(window).switchTo(home),
      10_000,
      "the switch to Home"
    ),
    "the window shows this file's workspace"
  );
  await settledNodes();
});

/**
 * @param {object} [win]
 * @returns {Promise<object>} the tree's nodes once `win`'s observer is quiet.
 */
async function settledNodes(win = window) {
  await within(
    win.SvalPanel.observer.settled(),
    10_000,
    "the observer settling"
  );
  return (await win.SvalPanel.engine.tree()).nodes ?? {};
}

/**
 * Opens `count` tabs on test pages, the last one selected, and deletes
 * whichever nodes are left of them when the task ends.
 *
 * @param {number} count
 * @param {object} [win]
 * @returns {Promise<{tabs: object[], ids: string[]}>}
 */
async function openTabs(count, win = window) {
  const tabs = [];
  for (let i = 0; i < count; i++) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(win.gBrowser, `${PAGE}?tab=${i}`),
        10_000,
        "a tab opening"
      )
    );
  }
  await settledNodes(win);
  const ids = tabs.map(tab => win.SvalPanel.observer.nodeIdFor(tab));
  Assert.ok(ids.every(Boolean), "every tab is filed");
  const engine = win.SvalPanel.engine;
  atTaskEnd(async () => {
    const nodes = (await engine.tree()).nodes ?? {};
    const ops = ids.filter(id => nodes[id]).map(id => ({ kind: "remove", id }));
    if (ops.length) {
      await engine.mutate({ kind: "batch", ops, now: Date.now() });
    }
  });
  return { tabs, ids };
}

/**
 * Holds the delete of `id` in `win`'s engine until the returned hold is
 * released, which the task's end does if the task has not.
 *
 * @param {string} id
 * @param {object} [win]
 */
function holdDeleteOf(id, win = window) {
  const hold = holdEngineCalls(win.SvalPanel.engine, "mutate", {
    when: ([op]) =>
      op.kind === "batch" &&
      op.ops.some(each => each.kind === "remove" && each.id === id),
  });
  atTaskEnd(() => {
    try {
      hold.release();
    } catch {}
  });
  return hold;
}

/**
 * Closes `id`'s row from the keyboard: Delete on the focused row.
 *
 * @param {string} id
 */
async function deleteRow(id) {
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  SvalPanel._focusRow(id);
  await keyOn(SvalPanel._rowElementFor(id), "KEY_Delete", "Delete on the row");
}

/** Cmd/Ctrl+Shift+T's command. */
function undoCloseTab() {
  document
    .getElementById("History:RestoreLastClosedTabOrWindowOrSession")
    .doCommand();
}

/** @returns {number} the closed tabs Firefox keeps for this window. */
function closedCount() {
  return SvalSessionStore.getClosedTabCountForWindow(window);
}

add_task(async function close_tab_hides_the_tab_until_its_delete_lands() {
  const { tabs, ids } = await openTabs(2);
  const [first, second] = tabs;
  const hold = holdDeleteOf(ids[1]);
  const before = closedCount();

  // Cmd/Ctrl+W (`cmd_close`) on the tab on screen.
  BrowserCommands.closeTabOrWindow();
  Assert.ok(second.hidden, "the closed tab is hidden at once");
  Assert.equal(gBrowser.selectedTab, first, "and the tab before it shows");
  await within(hold.held, 10_000, "the delete being written");
  Assert.ok(gBrowser.tabs.includes(second), "the tab is open while it waits");
  Assert.ok(
    !SvalPanel._rowElementFor(ids[1]),
    "and the panel draws no row for it"
  );

  hold.release();
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(second),
    "the tab closing once its delete lands"
  );
  const nodes = await settledNodes();
  Assert.ok(!nodes[ids[1]], "its node is gone");
  // Kept once the page has sent its last state, which can come after the
  // tab has gone (`SvalSessionStore.settleClosed`).
  await TestUtils.waitForCondition(
    () => closedCount() === before + 1,
    "Firefox keeping the closed tab"
  );
});

add_task(async function a_refused_close_shows_the_tab_again() {
  const { tabs, ids } = await openTabs(2);
  const [, second] = tabs;
  const fault = failEngineCalls(SvalPanel.engine, "mutate", {
    when: ([op]) =>
      op.kind === "batch" &&
      op.ops.some(each => each.kind === "remove" && each.id === ids[1]),
    times: 1,
  });

  BrowserCommands.closeTabOrWindow();
  Assert.ok(second.hidden, "the closed tab is hidden at once");
  await TestUtils.waitForCondition(
    () => !second.hidden && gBrowser.selectedTab === second,
    "the tab showing again, on screen, once the delete is refused"
  );
  fault.mend();
  const nodes = await settledNodes();
  Assert.ok(gBrowser.tabs.includes(second), "the tab is open");
  Assert.ok(nodes[ids[1]], "with its node");
});

/**
 * The panel's close shows at once too: it does not wait for the observer
 * to settle, which can run a sync pass first.
 */
add_task(async function closing_a_row_hides_its_tab_at_once() {
  const { tabs, ids } = await openTabs(2);
  const hold = holdDeleteOf(ids[0]);

  await deleteRow(ids[0]);
  Assert.ok(tabs[0].hidden, "the tab is hidden at once");

  await within(hold.held, 10_000, "the delete being written");
  hold.release();
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tabs[0]),
    "the tab closing once its delete lands"
  );
  Assert.ok(!(await settledNodes())[ids[0]], "and its node is gone");
});

/**
 * A page that asks before it is left asks before its node is deleted, so
 * Stay keeps the tab in its Workspace.
 */
add_task(async function stay_on_a_leave_prompt_keeps_the_tab_and_its_node() {
  await SpecialPowers.pushPrefEnv({
    set: [["dom.require_user_interaction_for_beforeunload", false]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const { tabs, ids } = await openTabs(2);
  const browser = tabs[0].linkedBrowser;
  await SpecialPowers.spawn(browser, [], () => {
    content.onbeforeunload = event => event.preventDefault();
  });
  atTaskEnd(() =>
    SpecialPowers.spawn(browser, [], () => {
      content.onbeforeunload = null;
    })
  );

  const asked = PromptTestUtils.waitForPrompt(browser, {
    modalType: Services.prompt.MODAL_TYPE_CONTENT,
    promptType: "confirmEx",
  });
  await deleteRow(ids[0]);
  const dialog = await within(asked, 10_000, "the page asking to stay");
  // The page's dialog is Firefox's own, whose buttons a headless window
  // leaves unfocusable to the accessibility API.
  AccessibilityUtils.setEnv({ focusableRule: false });
  await within(
    PromptTestUtils.handlePrompt(dialog, { buttonNumClick: 1 }),
    10_000,
    "the dialog closing on Stay"
  );
  AccessibilityUtils.resetEnv();

  const nodes = await settledNodes();
  Assert.ok(
    gBrowser.tabs.includes(tabs[0]) && !tabs[0].hidden,
    "the tab stays"
  );
  Assert.ok(nodes[ids[0]], "with its node");
  Assert.ok(SvalPanel._rowElementFor(ids[0]), "and its row");
});

/**
 * A page in the main process, such as Settings, hears `beforeunload` however
 * its tab closes. about:webauthn stops listening for a security key only
 * then.
 */
add_task(async function a_page_in_this_process_hears_its_close() {
  const closes = {
    closeTabs: tab => gBrowser.closeTabs([tab]),
    removeTab: tab => BrowserTestUtils.removeTab(tab),
  };
  for (const [name, close] of Object.entries(closes)) {
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(gBrowser, "about:preferences"),
      20_000,
      "Settings opening"
    );
    await settledNodes();
    Assert.ok(
      !tab.linkedBrowser.isRemoteBrowser,
      "Settings runs in the main process"
    );
    let heard = 0;
    tab.linkedBrowser.contentWindow.addEventListener(
      "beforeunload",
      () => heard++
    );
    await within(Promise.resolve(close(tab)), 10_000, `${name} closing it`);
    await TestUtils.waitForCondition(() => !tab.isConnected, "the tab closed");
    Assert.equal(heard, 1, `the page heard ${name} once`);
  }
});

/**
 * Undo Close Tab while a close waits for its write: a close not yet being
 * written is taken back, and one being written comes back once it lands.
 */
add_task(async function undo_close_tab_while_a_close_waits() {
  const { tabs, ids } = await openTabs(3);
  const hold = holdDeleteOf(ids[2]);
  BrowserCommands.closeTabOrWindow();
  await within(hold.held, 10_000, "the first close being written");
  Assert.equal(gBrowser.selectedTab, tabs[1], "the tab before it shows");
  BrowserCommands.closeTabOrWindow();
  Assert.ok(tabs[1].hidden, "the second close is hidden at once");

  // Cmd/Ctrl+Shift+T.
  undoCloseTab();
  Assert.ok(!tabs[1].hidden, "Undo takes back the close still waiting");
  Assert.equal(gBrowser.selectedTab, tabs[1], "and shows its tab");

  // Cmd/Ctrl+Shift+T.
  undoCloseTab();
  hold.release();
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tabs[2]),
    "the close being written landing"
  );
  const reopened = await TestUtils.waitForCondition(
    () =>
      gBrowser.tabs.find(
        tab =>
          !tabs.includes(tab) &&
          tab.linkedBrowser.currentURI?.spec === `${PAGE}?tab=2`
      ),
    "and its tab coming back"
  );
  expectOpened(reopened);
  const nodes = await settledNodes();
  Assert.ok(nodes[ids[1]], "the taken-back tab keeps its node");
  Assert.equal(
    SvalPanel.observer.nodeIdFor(reopened),
    ids[2],
    "and the reopened tab comes back under its own node"
  );
  Assert.ok(nodes[ids[2]], "in the Workspace");
});

/**
 * A close waiting for its write when the window closes still deletes the
 * node, so the tab does not come back with the window's Workspace.
 */
add_task(async function a_close_waiting_as_its_window_closes_still_lands() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening"
  );
  await within(win.SvalPanel.started, 20_000, "the window's panel");
  const { ids } = await openTabs(2, win);
  const hold = holdDeleteOf(ids[1], win);
  win.BrowserCommands.closeTabOrWindow();
  await within(hold.held, 10_000, "the delete being written");
  const engine = win.SvalPanel.engine;
  await within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing");
  hold.release();
  await TestUtils.waitForCondition(
    async () => !((await engine.tree()).nodes ?? {})[ids[1]],
    "the closed tab's node going"
  );
  Assert.ok(
    ((await engine.tree()).nodes ?? {})[ids[0]],
    "and the window's other tab keeps its node"
  );
});

add_task(async function a_private_window_closes_a_tab_once_written() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  await within(win.SvalPanel.started, 20_000, "the private panel");
  const { tabs, ids } = await openTabs(2, win);
  win.BrowserCommands.closeTabOrWindow();
  Assert.ok(tabs[1].hidden, "the closed tab is hidden at once");
  await TestUtils.waitForCondition(
    () => !win.gBrowser.tabs.includes(tabs[1]),
    "the tab closing"
  );
  Assert.ok(!(await settledNodes(win))[ids[1]], "and its node is gone");
});

/**
 * An extension's close waits for the delete with the tab as it was.
 */
add_task(async function a_close_that_waits_leaves_the_tab_on_screen() {
  const { tabs, ids } = await openTabs(2);
  const hold = holdDeleteOf(ids[1]);
  const closed = gBrowser.closeTabs([tabs[1]], { pending: false });
  await within(hold.held, 10_000, "the delete being written");
  Assert.ok(!tabs[1].hidden, "the tab is not hidden");
  Assert.equal(gBrowser.selectedTab, tabs[1], "and stays on screen");
  hold.release();
  Assert.ok(await within(closed, 10_000, "the close"), "the close lands");
  Assert.ok(!gBrowser.tabs.includes(tabs[1]), "and the tab is gone");
});

/**
 * A tab using the camera hides at once as any closed tab does, and its call
 * ends once its delete lands.
 */
add_task(async function a_tab_using_the_camera_hides_until_its_delete_lands() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["media.navigator.streams.fake", true],
      ["media.navigator.permission.fake", true],
    ],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const { tabs, ids } = await openTabs(2);
  const tab = tabs[1];
  // A call needs a secure page: `getUserMedia` refuses a `data:` one.
  const page = ROOT + "sval_call_page.html";
  const loaded = BrowserTestUtils.browserLoaded(tab.linkedBrowser, false, page);
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, page);
  await within(loaded, 10_000, "the call's page loading");
  const principal = tab.linkedBrowser.contentPrincipal;
  SitePermissions.setForPrincipal(principal, "camera", SitePermissions.ALLOW);
  atTaskEnd(() => SitePermissions.removeFromPrincipal(principal, "camera"));
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    content.wrappedJSObject.call =
      await content.navigator.mediaDevices.getUserMedia({ video: true });
  });
  await TestUtils.waitForCondition(
    () => tab.getAttribute("sharing") === "camera",
    "the tab shows the camera in use"
  );
  // The camera's indicator is a window that opens on a later turn, and has no
  // document element until it loads.
  await TestUtils.waitForCondition(
    () =>
      Services.wm.getMostRecentWindow("Browser:WebRTCGlobalIndicator")?.document
        .readyState === "complete",
    "the camera's indicator opening"
  );

  const hold = holdDeleteOf(ids[1]);
  BrowserCommands.closeTabOrWindow();
  await within(hold.held, 10_000, "the delete being written");
  Assert.ok(tab.hidden, "the tab using the camera is hidden at once");
  Assert.equal(gBrowser.selectedTab, tabs[0], "another tab is on screen");
  hold.release();
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tab),
    "the tab closing once its delete lands"
  );
  // The camera's indicator goes with the call.
  await TestUtils.waitForCondition(
    () => !Services.wm.getMostRecentWindow("Browser:WebRTCGlobalIndicator"),
    "the camera's indicator closing"
  );
});

/**
 * Undo Close Tab writes the tab's node back under the id it closed with
 * before the tab reopens, and a refused write opens nothing.
 */
add_task(async function undo_close_tab_writes_the_tab_back_first() {
  const { tabs, ids } = await openTabs(2);
  const before = closedCount();
  BrowserCommands.closeTabOrWindow();
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tabs[1]),
    "the tab closing"
  );
  await TestUtils.waitForCondition(
    () => closedCount() === before + 1,
    "Firefox keeping the closed tab"
  );

  const fault = failEngineCalls(SvalPanel.engine, "mutate", {
    when: ([op]) => op.kind === "addTab" && op.id === ids[1],
    times: 1,
  });
  const count = gBrowser.tabs.length;
  Assert.equal(
    await within(SvalPanel.observer.reopenClosedTab(), 10_000, "the reopen"),
    null,
    "a refused write reopens nothing"
  );
  fault.mend();
  Assert.equal(gBrowser.tabs.length, count, "no tab opens");
  Assert.equal(closedCount(), before + 1, "and Firefox keeps the closed tab");

  const reopened = await within(
    SvalPanel.observer.reopenClosedTab(),
    10_000,
    "the reopen"
  );
  expectOpened(reopened);
  Assert.equal(
    SvalPanel.observer.nodeIdFor(reopened),
    ids[1],
    "the tab comes back under the node it closed with"
  );
  Assert.ok((await settledNodes())[ids[1]], "which the tree holds");
});

add_task(async function a_private_windows_closed_tab_comes_back_filed() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  await within(win.SvalPanel.started, 20_000, "the private panel");
  const { tabs } = await openTabs(2, win);
  win.BrowserCommands.closeTabOrWindow();
  await TestUtils.waitForCondition(
    () => !win.gBrowser.tabs.includes(tabs[1]),
    "the tab closing"
  );
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(win) > 0,
    "the private window keeping the closed tab"
  );
  const reopened = await within(
    win.SvalPanel.observer.reopenClosedTab(),
    10_000,
    "the reopen"
  );
  Assert.ok(reopened, "the tab comes back");
  const id = win.SvalPanel.observer.nodeIdFor(reopened);
  const nodes = await settledNodes(win);
  Assert.ok(id && nodes[id], "filed in the private window's Workspace");
  const url = nodes[id].content.url;
  Assert.equal(
    Object.values(nodes).filter(node => node.content?.url === url).length,
    1,
    "under one node"
  );
});

/**
 * Undo Close Tab reopens the closed tab it wrote back, even when another
 * tab closes while that write waits and comes first in the closed list.
 */
add_task(async function a_reopen_opens_the_tab_it_wrote_back() {
  const { tabs, ids } = await openTabs(3);
  const before = closedCount();
  await selectTab(tabs[1]);
  BrowserCommands.closeTabOrWindow();
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tabs[1]) && closedCount() === before + 1,
    "the first close kept"
  );

  const hold = holdEngineCalls(SvalPanel.engine, "mutate", {
    when: ([op]) => op.kind === "addTab" && op.id === ids[1],
  });
  atTaskEnd(() => {
    try {
      hold.release();
    } catch {}
  });
  const reopening = SvalPanel.observer.reopenClosedTab();
  await within(hold.held, 10_000, "the reopen's write");
  BrowserTestUtils.removeTab(tabs[2]);
  await TestUtils.waitForCondition(
    () => closedCount() === before + 2,
    "a second close kept first in the list"
  );
  hold.release();
  const reopened = await within(reopening, 10_000, "the reopen");
  expectOpened(reopened);
  await pageReady(reopened.linkedBrowser, `${PAGE}?tab=1`);
  Assert.equal(
    SvalPanel.observer.nodeIdFor(reopened),
    ids[1],
    "the tab written back is the one that opens"
  );
  Assert.ok(
    !gBrowser.tabs.some(
      tab => tab.linkedBrowser.currentURI?.spec === `${PAGE}?tab=2`
    ),
    "and the tab closed meanwhile stays closed"
  );
});

/**
 * @returns {string[]} the node ids of the rows the panel draws as selected.
 */
function selectedRows() {
  return Array.from(
    SvalPanel._els.tree.querySelectorAll(
      '.sval-row[aria-selected="true"], .sval-split-pane[aria-selected="true"]'
    ),
    element => element.dataset.nodeId
  );
}

/**
 * Waits until the panel draws one row as selected, the tab on screen's.
 *
 * @param {string} what
 */
async function untilShownTabSelected(what) {
  await TestUtils.waitForCondition(() => {
    const shown = SvalPanel.observer.nodeIdFor(gBrowser.selectedTab);
    const rows = selectedRows();
    return !!shown && rows.length === 1 && rows[0] === shown;
  }, what);
}

/**
 * The selected row is the tab on screen after each Undo Close Tab, a new
 * tab and a copy.
 */
add_task(async function the_selected_row_is_the_tab_on_screen() {
  const { tabs } = await openTabs(3);
  const before = closedCount();
  for (const tab of [tabs[2], tabs[1]]) {
    await selectTab(tab);
    BrowserCommands.closeTabOrWindow();
    await TestUtils.waitForCondition(
      () => !gBrowser.tabs.includes(tab),
      "the tab closing"
    );
  }
  await TestUtils.waitForCondition(
    () => closedCount() === before + 2,
    "Firefox keeping both closed tabs"
  );
  await selectTab(tabs[0]);
  await untilShownTabSelected("the first tab's row selected");

  for (const page of [`${PAGE}?tab=1`, `${PAGE}?tab=2`]) {
    undoCloseTab();
    await committed(
      () => gBrowser.selectedBrowser,
      page,
      "the closed tab coming back on screen"
    );
    expectOpened(gBrowser.selectedTab);
    await within(SvalPanel.observer.settled(), 10_000, "observer settling");
    await untilShownTabSelected("its row selected");
  }

  const fresh = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, `${PAGE}?tab=new`),
    10_000,
    "a new tab"
  );
  await within(SvalPanel.observer.settled(), 10_000, "observer settling");
  await untilShownTabSelected("a new tab's row selected");

  const copy = await within(
    gBrowser.duplicateTab(fresh, true, { inBackground: false }),
    10_000,
    "a copy"
  );
  expectOpened(copy);
  await within(SvalPanel.observer.settled(), 10_000, "observer settling");
  await untilShownTabSelected("the copy's row selected");
});
