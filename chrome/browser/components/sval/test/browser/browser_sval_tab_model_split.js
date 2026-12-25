/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */
/* globals browser */

/**
 * Splits in the window's tab model (`gBrowser`), as Firefox's split view
 * code calls them: the add-split command, the split picker
 * (`about:opentabs`), the split view menu, the extensions' tab moves and
 * Sval's own `SvalFirefox`, through which the tab observer shows the
 * Workspace tree's splits. A split's tabs show side by side while one of
 * them is selected, and callers hear of a split coming and going through
 * `SplitViewCreated`, `SplitViewRemoved`, `TabSplitViewActivate`,
 * `TabSplitViewDeactivate` and each tab's `TabMove`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

const SvalTree = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);

// Firefox's split view remembers that it has been used.
registerCleanupFunction(() =>
  Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
);

/**
 * @param {Window} win
 * @returns {Element[]} the panels drawn side by side, left to right.
 */
function panesOnScreen(win) {
  return Array.from(
    win.gBrowser.tabpanels.querySelectorAll(".split-view-panel-active")
  ).sort(
    (a, b) => a.getBoundingClientRect().left - b.getBoundingClientRect().left
  );
}

/**
 * @param {Window} win
 * @param {Element[]} tabs
 * @returns {boolean} whether exactly `tabs`' pages are on screen, in order.
 */
function showsPanes(win, tabs) {
  const panels = panesOnScreen(win);
  return (
    panels.length == tabs.length &&
    tabs.every((tab, i) => panels[i].id == tab.linkedPanel)
  );
}

/**
 * @param {Window} win
 * @returns {Promise<string[][]>} the Workspace tree's splits holding a tab
 *   of `win`, each as its tabs' ids in pane order.
 */
async function treeSplitsOf(win) {
  const { observer, engine } = win.SvalPanel;
  await observerSettled(win);
  const nodes = (await engine.tree()).nodes ?? {};
  const held = new Set(win.gBrowser.tabs.map(tab => observer.nodeIdFor(tab)));
  const byParent = SvalTree.childrenByParent(nodes);
  return Object.keys(nodes)
    .filter(id => nodes[id].kind === SvalTree.SPLIT)
    .map(id => byParent.get(id) ?? [])
    .filter(panes => panes.some(id => held.has(id)));
}

/**
 * Asks `win`'s tab model to split `tabs`, and waits for the window to show
 * the split once the Workspace holds it.
 *
 * @param {Window} win
 * @param {Element[]} tabs
 * @param {object} [options] As `addTabSplitView` takes them.
 * @returns {Promise<Element>} the split.
 */
async function splitTabs(win, tabs, options) {
  win.gBrowser.addTabSplitView(tabs, options);
  await TestUtils.waitForCondition(
    () =>
      tabs[0].splitview &&
      tabs[0].splitview.tabs.length == tabs.length &&
      tabs.every((tab, i) => tabs[0].splitview.tabs[i] == tab),
    "the window splitting the tabs"
  );
  return tabs[0].splitview;
}

tabModelTask(async function addTabSplitView_shows_its_tabs_side_by_side({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  await selectTab(first);
  const events = recordTabEvents(gBrowser.tabContainer, [
    "SplitViewCreated",
    "TabSplitViewActivate",
    "TabMove",
  ]);

  // The split is written to the Workspace before the window shows it.
  let treeOnShow = null;
  gBrowser.tabContainer.addEventListener(
    "SplitViewCreated",
    () => (treeOnShow ??= treeSplitsOf(win)),
    { once: true }
  );
  Assert.equal(
    gBrowser.addTabSplitView([first, second], { insertBefore: first }),
    null,
    "the window shows no split until the Workspace holds it"
  );
  Assert.equal(first.splitview, null, "so no tab is split yet");
  await TestUtils.waitForCondition(
    () => first.splitview,
    "the window showing the split"
  );
  const split = first.splitview;
  Assert.ok(gBrowser.isSplitViewWrapper(split), "a split of the window");
  Assert.deepEqual(
    await treeOnShow,
    [[first, second].map(tab => win.SvalPanel.observer.nodeIdFor(tab))],
    "which the Workspace held as it showed"
  );
  Assert.deepEqual(split.tabs, [first, second], "holding the tabs in order");
  Assert.equal(first.splitview, split, "each tab names its split");
  Assert.equal(second.splitview, split, "the second too");
  Assert.ok(gBrowser.splitViews.includes(split), "the window lists it");
  Assert.equal(gBrowser.activeSplitView, split, "it shows with its tab");
  Assert.deepEqual(
    gBrowser.selectedBrowsers,
    [first.linkedBrowser, second.linkedBrowser],
    "both its pages are the window's selected pages"
  );
  Assert.ok(
    events.some(e => e.type == "SplitViewCreated"),
    "the split view picker hears it come"
  );
  Assert.ok(
    events.some(
      e => e.type == "TabSplitViewActivate" && e.detail.splitview == split
    ),
    "and the tab observer and session store hear it show"
  );
  Assert.ok(
    events.some(
      e =>
        e.type == "TabMove" &&
        e.target == second &&
        e.detail.currentTabState.splitViewId == split.splitViewId &&
        e.detail.previousTabState.splitViewId === undefined
    ),
    "a tab joining a split says so in its TabMove"
  );
  await TestUtils.waitForCondition(
    () => showsPanes(win, [first, second]),
    "both pages on screen, side by side"
  );
  Assert.deepEqual(
    await treeSplitsOf(win),
    [[first, second].map(tab => win.SvalPanel.observer.nodeIdFor(tab))],
    "and the Workspace holds the split"
  );
});

// Picture-in-Picture asks as its window closes, and puts the page to sleep on
// a no.
tabModelTask(async function each_page_of_the_split_on_screen_stays_awake({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  const other = await openLoaded(PAGE, win);
  await selectTab(first);
  await splitTabs(win, [first, second]);
  await selectTab(second);
  // While a tab switch runs, its switcher answers.
  await switchDone(win);
  Assert.deepEqual(
    [first, second, other].map(tab =>
      gBrowser.shouldActivateDocShell(tab.linkedBrowser)
    ),
    [true, true, false],
    "both pages on screen stay awake, and a background tab's doesn't"
  );
});

tabModelTask(async function a_split_shows_while_one_of_its_tabs_is_selected({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  const other = await openLoaded(PAGE, win);
  await selectTab(first);
  const split = await splitTabs(win, [first, second]);
  const button = win.document.getElementById("split-view-button");
  await TestUtils.waitForCondition(
    () => !button.hidden && button.dataset.activeIndex == "0",
    "the split button showing, naming the first pane"
  );
  const events = recordTabEvents(gBrowser.tabContainer, [
    "TabSplitViewActivate",
    "TabSplitViewDeactivate",
  ]);

  await selectTab(other);
  Assert.equal(gBrowser.activeSplitView, null, "another tab puts it away");
  Assert.deepEqual(
    gBrowser.selectedBrowsers,
    [other.linkedBrowser],
    "leaving that tab's page alone selected"
  );
  await TestUtils.waitForCondition(
    () => button.hidden,
    "and the split button with it"
  );
  Assert.ok(
    events.some(
      e => e.type == "TabSplitViewDeactivate" && e.detail.splitview == split
    ),
    "callers hear it go"
  );

  await selectTab(second);
  Assert.equal(gBrowser.activeSplitView, split, "its other tab shows it");
  await TestUtils.waitForCondition(
    () => button.dataset.activeIndex == "1",
    "the button naming that pane"
  );
  await TestUtils.waitForCondition(
    () => showsPanes(win, [first, second]),
    "both pages back on screen"
  );
  await observerSettled(win);
});

tabModelTask(async function a_click_on_a_pane_selects_its_tab({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  await selectTab(first);
  await splitTabs(win, [first, second]);
  await TestUtils.waitForCondition(
    () => showsPanes(win, [first, second]),
    "both pages on screen"
  );
  // The click lands on the page's <browser>, which is no control and has
  // no accessible of its own; from the keyboard, a pane's row in the
  // Workspace panel selects it.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  await clickOn(second.linkedBrowser, "the second pane's page");
  AccessibilityUtils.resetEnv();
  await TestUtils.waitForCondition(
    () => gBrowser.selectedTab == second,
    "the pane's tab selected"
  );
  await switchDone(win);
  Assert.equal(gBrowser.activeSplitView, second.splitview, "the split stays");
  await observerSettled(win);
});

tabModelTask(async function a_split_left_with_one_tab_ends({ win, gBrowser }) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  await selectTab(first);
  const split = await splitTabs(win, [first, second]);
  await observerSettled(win);
  const events = recordTabEvents(gBrowser.tabContainer, [
    "SplitViewRemoved",
    "TabMove",
  ]);

  BrowserTestUtils.removeTab(second);
  await TestUtils.waitForCondition(
    () => !split.isConnected,
    "the split going once one tab is left"
  );
  Assert.equal(first.splitview, null, "the tab left is in no split");
  Assert.equal(gBrowser.activeSplitView, null, "none shows");
  Assert.ok(
    events.some(e => e.type == "SplitViewRemoved"),
    "the split view picker hears it go"
  );
  Assert.ok(
    events.some(
      e =>
        e.target == first &&
        e.detail.previousTabState.splitViewId == split.splitViewId &&
        e.detail.currentTabState.splitViewId === undefined
    ),
    "the tab left says it left in its TabMove"
  );
  Assert.deepEqual(await treeSplitsOf(win), [], "the Workspace holds none");
});

tabModelTask(async function moving_a_pane_moves_its_split({ win, gBrowser }) {
  const loose = await openLoaded(PAGE, win);
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  const split = await splitTabs(win, [first, second]);
  await observerSettled(win);
  await within(
    gBrowser.moveTabTo(second, { tabIndex: 0 }),
    10_000,
    "the split's move"
  );
  Assert.deepEqual(
    gBrowser.tabs.slice(0, 2),
    [first, second],
    "the split moves whole, its panes in their order"
  );
  Assert.equal(second.splitview, split, "and still split");
  Assert.greater(loose._tPos, second._tPos, "the tab before it now after it");

  const opened = BrowserTestUtils.addTab(gBrowser, PAGE, {
    tabIndex: second._tPos,
  });
  Assert.equal(opened.splitview, null, "a tab opened among panes joins none");
  Assert.greater(opened._tPos, second._tPos, "it opens after the split");
  await observerSettled(win);
});

tabModelTask(async function an_extension_moves_a_split_whole({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  const others = [];
  for (let i = 0; i < 3; i++) {
    others.push(await openLoaded(PAGE, win));
  }
  const split = await splitTabs(win, [first, second]);
  await observerSettled(win);

  const extension = ExtensionTestUtils.loadExtension({
    background() {
      const moves = [];
      browser.tabs.onMoved.addListener((id, { fromIndex, toIndex }) =>
        moves.push({ id, fromIndex, toIndex })
      );
      browser.test.onMessage.addListener(async (ids, index) => {
        const moved = await browser.tabs.move(ids, { index });
        browser.test.sendMessage("moved", {
          moved: moved.map(tab => tab.id),
          moves: moves.splice(0),
        });
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  const { tabTracker } = ChromeUtils.importESModule(
    "resource://gre/modules/Extension.sys.mjs"
  ).Management.global;
  const ids = [first, second].map(tab => tabTracker.getId(tab));
  const order = () => gBrowser.tabs.map(tab => tabTracker.getId(tab));

  for (const [asked, by, name] of [
    [ids, 2, "both panes forward"],
    [ids, -2, "both panes back"],
    [[ids[0]], 2, "one pane forward"],
  ]) {
    const from = first._tPos;
    const replayed = order();
    extension.sendMessage(asked, from + by);
    const { moved, moves } = await within(
      extension.awaitMessage("moved"),
      15_000,
      name
    );
    Assert.deepEqual(moved, asked, `${name}: the tabs asked for are answered`);
    Assert.equal(first._tPos, from + by, `${name}: the split is there`);
    Assert.equal(second._tPos, first._tPos + 1, `${name}: its panes adjoin`);
    Assert.equal(first.splitview, split, `${name}: and still split`);
    Assert.equal(second.splitview, split, `${name}: both of them`);
    for (const { id, fromIndex, toIndex } of moves) {
      Assert.equal(
        replayed[fromIndex],
        id,
        `${name}: a tab moves from its place`
      );
      replayed.splice(toIndex, 0, ...replayed.splice(fromIndex, 1));
    }
    Assert.deepEqual(
      replayed,
      order(),
      `${name}: the moves told lead to the window's order`
    );
    Assert.equal((await treeSplitsOf(win)).length, 1, `${name}: the tree too`);
  }
  await within(extension.unload(), 10_000, "its unloading");
});

tabModelTask(async function a_tab_picked_in_the_picker_takes_its_pane({
  win,
  gBrowser,
}) {
  const shown = await openLoaded(PAGE, win);
  const other = await openLoaded(PAGE2, win);
  await selectTab(shown);
  win.document.getElementById("Browser:AddTabSplitView").doCommand();
  // The split is written to the Workspace first, and the picker's pane is
  // shown once the window shows it.
  await TestUtils.waitForCondition(
    () => shown.splitview && gBrowser.selectedTab != shown,
    "the window showing the split"
  );
  const picker = gBrowser.selectedTab;
  expectOpened(picker);
  Assert.deepEqual(
    shown.splitview?.tabs,
    [shown, picker],
    "the add-split command splits the tab with the picker"
  );
  await committed(picker.linkedBrowser, "about:opentabs");

  const rowOf = () =>
    Array.from(
      picker.linkedBrowser.contentDocument?.querySelector("splitview-opentabs")
        ?.sidebarTabList?.rowEls ?? []
    ).find(row => row.tabElement == other);
  await TestUtils.waitForCondition(rowOf, "the picker lists the other tab");
  const closed = BrowserTestUtils.waitForEvent(picker, "TabClose");
  // The list's rows take the focus one at a time, by the arrow keys, and
  // Enter picks the row that has it.
  const row = rowOf();
  row.focus();
  await keyOn(row, "KEY_Enter", "Enter on the other tab's row");
  await within(closed, 10_000, "the picker closing");
  Assert.deepEqual(
    shown.splitview?.tabs,
    [shown, other],
    "the tab picked takes the picker's pane"
  );
  await TestUtils.waitForCondition(
    () => showsPanes(win, [shown, other]),
    "both pages on screen"
  );
  await observerSettled(win);
});

tabModelTask(async function a_split_of_the_workspace_shows_in_the_window({
  win,
}) {
  const { observer, engine } = win.SvalPanel;
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  await selectTab(first);
  const ids = [first, second].map(tab => observer.nodeIdFor(tab));
  const nodes = (await engine.tree()).nodes;
  const parent = nodes[ids[0]].placement.parent;
  const siblings = SvalTree.childrenByParent(nodes).get(parent);
  const split = crypto.randomUUID();
  await engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      {
        kind: "addSplit",
        parent,
        id: split,
        before: siblings[siblings.indexOf(ids[0]) - 1] ?? null,
        after: ids[0],
      },
      {
        kind: "moveNode",
        id: ids[0],
        newParent: split,
        before: null,
        after: null,
      },
      {
        kind: "moveNode",
        id: ids[1],
        newParent: split,
        before: ids[0],
        after: null,
      },
    ],
  });
  await win.SvalPanel.refresh();
  await TestUtils.waitForCondition(
    () => first.splitview && first.splitview == second.splitview,
    "the window splitting the two tabs"
  );
  await TestUtils.waitForCondition(
    () => showsPanes(win, [first, second]),
    "side by side"
  );

  win.document.getElementById("splitViewCmd_separateTabs").doCommand();
  await TestUtils.waitForCondition(
    () => !first.splitview && !second.splitview,
    "Separate taking the tabs apart"
  );
  await TestUtils.waitForCondition(
    async () => !(await treeSplitsOf(win)).length,
    "and the Workspace with them"
  );
});

/**
 * Two tabs split in `win`, the first selected, with the divider between them
 * on screen.
 *
 * @param {Window} win
 * @param {string[]} [urls]
 * @returns {Promise<{first: Element, second: Element, splitter: Element}>}
 */
async function shownSplit(win, urls = [PAGE, PAGE2]) {
  const first = await openLoaded(urls[0], win);
  const second = await openLoaded(urls[1], win);
  await selectTab(first);
  await splitTabs(win, [first, second], { insertBefore: first });
  const splitter = win.gBrowser.tabpanels.splitViewSplitter;
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(splitter),
    "the divider on screen"
  );
  await observerSettled(win);
  return { first, second, splitter };
}

/**
 * Drags `splitter` `deltaX` pixels across, as a person drags it, and waits
 * for the panes to take the move.
 *
 * @param {Element} splitter
 * @param {number} deltaX
 */
async function dragDivider(splitter, deltaX) {
  const before = splitter.getAttribute("aria-valuenow");
  const moved = BrowserTestUtils.waitForMutationCondition(
    splitter,
    { attributeFilter: ["aria-valuenow"] },
    () => splitter.getAttribute("aria-valuenow") != before
  );
  // The divider is a separator, which the checker counts among no
  // interactive roles; from the keyboard it takes the arrow keys.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  EventUtils.synthesizeMouseAtCenter(splitter, { type: "mousedown" });
  EventUtils.synthesizeMouse(splitter, deltaX, 0, { type: "mousemove" });
  EventUtils.synthesizeMouse(splitter, 0, 0, { type: "mouseup" });
  AccessibilityUtils.resetEnv();
  await within(moved, 10_000, "the divider moving");
  await atRest(panesOnScreen(splitter.documentGlobal));
}

/**
 * Drops `url` on `browser`'s page, as a link dragged from elsewhere is.
 *
 * @param {Element} browser
 * @param {string} url
 */
async function dropLinkOn(browser, url) {
  const loaded = pageReady(browser, url);
  browser.dropLinks(
    [url, "", ""],
    Services.scriptSecurityManager.getSystemPrincipal()
  );
  await loaded;
}

tabModelTask(async function a_link_dropped_on_a_pane_loads_in_that_pane({
  win,
  gBrowser,
}) {
  const { first, second } = await shownSplit(win);
  const there = `${PAGE}?dropped=1`;
  await dropLinkOn(second.linkedBrowser, there);
  Assert.equal(
    second.linkedBrowser.currentURI.spec,
    there,
    "a link dropped on the pane not selected loads there"
  );
  Assert.equal(gBrowser.selectedTab, first, "the selected pane stays so");
  Assert.notEqual(
    first.linkedBrowser.currentURI.spec,
    there,
    "and keeps its page"
  );

  const here = `${PAGE}?dropped=2`;
  await dropLinkOn(first.linkedBrowser, here);
  Assert.equal(
    first.linkedBrowser.currentURI.spec,
    here,
    "a link dropped on the selected pane loads there"
  );
  Assert.equal(second.linkedBrowser.currentURI.spec, there, "the other stays");
  await observerSettled(win);
});

tabModelTask(async function a_dragged_divider_resizes_its_panes({
  win,
  gBrowser,
}) {
  const { first, second, splitter } = await shownSplit(win);
  const left = win.document.getElementById(first.linkedPanel);
  const right = win.document.getElementById(second.linkedPanel);
  const leftWas = left.getBoundingClientRect().width;
  const rightWas = right.getBoundingClientRect().width;
  await dragDivider(splitter, -100);
  Assert.less(left.getBoundingClientRect().width, leftWas, "left narrower");
  Assert.greater(right.getBoundingClientRect().width, rightWas, "right wider");
  const narrowed = left.getBoundingClientRect().width;

  const other = await openLoaded(PAGE, win);
  await selectTab(other);
  await selectTab(first);
  await TestUtils.waitForCondition(
    () => showsPanes(win, [first, second]),
    "the split back on screen"
  );
  sameLength(
    left.getBoundingClientRect().width,
    narrowed,
    "the left pane keeps its width after a switch"
  );

  // The last pane takes the room the others leave.
  first.splitview.reverseTabs();
  await TestUtils.waitForCondition(
    () => showsPanes(win, [second, first]),
    "the panes turned round"
  );
  // The panes take the split's widths in their new order, so the divider
  // moves a pane that holds a width.
  await observerSettled(win);
  Assert.ok(right.hasAttribute("width"), "the first pane holds a width");
  await dragDivider(splitter, -100);
  const dropped = right.getBoundingClientRect().width;
  await observerSettled(win);
  await win.SvalPanel.observer.arranged();
  await atRest(panesOnScreen(win));
  sameLength(
    right.getBoundingClientRect().width,
    dropped,
    "the divider stays where it was let go"
  );
  await TestUtils.waitForCondition(
    () => !left.hasAttribute("width"),
    "the last pane holding no width"
  );

  first.splitview.unsplitTabs();
  await TestUtils.waitForCondition(
    () => !first.splitview,
    "Separate taking the tabs apart"
  );
  Assert.ok(
    [left, right].every(panel => !panel.hasAttribute("width")),
    "and their pages fill the window again"
  );
  await observerSettled(win);
  Assert.equal(gBrowser.selectedTab, first, "the tab shown stays shown");
});

tabModelTask(async function a_divider_dragged_past_the_edge_stops_short({
  win,
}) {
  const { first, splitter } = await shownSplit(win);
  await dragDivider(splitter, 9000);
  const left = win.document.getElementById(first.linkedPanel);
  Assert.lessOrEqual(
    Number(left.getAttribute("width")),
    Number(splitter.getAttribute("aria-valuemax")),
    "the pane is no wider than the divider allows"
  );
  await observerSettled(win);
});

tabModelTask(async function resizing_one_split_leaves_another_alone({ win }) {
  const one = await shownSplit(win);
  const two = await shownSplit(win);
  const panel = tab => win.document.getElementById(tab.linkedPanel);
  await dragDivider(two.splitter, -100);
  Assert.ok(
    !panel(one.first).hasAttribute("width") &&
      !panel(one.second).hasAttribute("width"),
    "the split not on screen keeps its widths"
  );
  const kept = panel(two.first).getAttribute("width");

  await selectTab(one.first);
  await TestUtils.waitForCondition(
    () => showsPanes(win, [one.first, one.second]),
    "the first split on screen"
  );
  const leftWas = panel(one.first).getBoundingClientRect().width;
  await dragDivider(one.splitter, -100);
  Assert.less(
    panel(one.first).getBoundingClientRect().width,
    leftWas,
    "its divider resizes it"
  );
  Assert.equal(
    panel(two.first).getAttribute("width"),
    kept,
    "and the other split keeps the width it was given"
  );
  await observerSettled(win);
});

tabModelTask(async function the_divider_takes_the_keyboard({ win }) {
  // Pages with nothing to focus, so Tab goes from a page to the divider.
  const { first, second, splitter } = await shownSplit(win, [
    "data:text/html,<title>One</title>",
    "data:text/html,<title>Two</title>",
  ]);
  const left = win.document.getElementById(first.linkedPanel);
  Assert.equal(splitter.getAttribute("role"), "separator", "a separator");
  await TestUtils.waitForCondition(
    () => splitter.getAttribute("aria-controls") == left.id,
    "naming the pane it resizes"
  );

  // From the first page, Tab reaches the divider, then the second page.
  Services.focus.setFocus(first.linkedBrowser, Services.focus.FLAG_BYKEY);
  await keyOn(first.linkedBrowser, "KEY_Tab", "the first page");
  await TestUtils.waitForCondition(
    () => win.document.activeElement == splitter,
    "the divider focused"
  );
  const switched = BrowserTestUtils.waitForEvent(win.gBrowser, "TabSwitchDone");
  await keyOn(splitter, "KEY_Tab", "the divider");
  await TestUtils.waitForCondition(
    () => win.document.activeElement == second.linkedBrowser,
    "the second page focused"
  );
  await within(switched, 10_000, "the second pane selected");
  await keyOn(second.linkedBrowser, "KEY_Tab", "the second page", {
    shiftKey: true,
  });
  await TestUtils.waitForCondition(
    () => win.document.activeElement == splitter,
    "Shift+Tab back on the divider"
  );

  const widthWas = left.getBoundingClientRect().width;
  const valueWas = splitter.getAttribute("aria-valuenow");
  const command = BrowserTestUtils.waitForEvent(splitter, "command");
  await keyOn(splitter, "KEY_ArrowLeft", "the divider");
  await within(command, 10_000, "the divider moving");
  await TestUtils.waitForCondition(
    () => splitter.getAttribute("aria-valuenow") != valueWas,
    "the divider reporting its place"
  );
  const width = left.getBoundingClientRect().width;
  Assert.less(width, widthWas, "the left arrow narrows the left pane");
  sameLength(
    Number(splitter.ariaValueNow),
    width,
    "the divider reports the pane's width"
  );
  Assert.ok(
    splitter.ariaValueMin && splitter.ariaValueMax,
    "and the range it moves in"
  );

  const other = await shownSplit(win);
  await TestUtils.waitForCondition(
    () =>
      splitter.getAttribute("aria-controls") ==
      win.document.getElementById(other.first.linkedPanel).id,
    "another split's divider names its own pane"
  );
  await selectTab(first);
  await TestUtils.waitForCondition(
    () => splitter.getAttribute("aria-controls") == left.id,
    "and the first split's again once it shows"
  );
  await observerSettled(win);
});

/**
 * Waits until `panes` have come to rest at the widths the divider gave them.
 * A pane the divider has sized eases to its width (`.split-view-panel[width]`
 * in `content-area.css`), so a read before then measures one in between.
 *
 * @param {Element[]} panes
 */
async function atRest(panes) {
  await within(
    Promise.allSettled(
      panes.flatMap(pane => pane.getAnimations()).map(each => each.finished)
    ),
    10_000,
    "the panes coming to rest"
  );
}

/**
 * Presses `key` on `splitter`, and waits for the panes to come to rest.
 *
 * @param {Element} splitter
 * @param {string} key
 * @param {Element[]} panes
 */
async function pressOn(splitter, key, panes) {
  const command = BrowserTestUtils.waitForEvent(splitter, "command");
  await keyOn(splitter, key, "the divider");
  await within(command, 10_000, "the divider taking the key");
  await atRest(panes);
}

/**
 * Presses `key` on `splitter` until the pane `panel` stops changing width.
 *
 * @param {Element} splitter
 * @param {Element} panel
 * @param {string} key
 * @param {Element[]} panes
 */
async function pressToTheEnd(splitter, panel, key, panes) {
  let was;
  do {
    was = panel.getBoundingClientRect().width;
    await pressOn(splitter, key, panes);
  } while (panel.getBoundingClientRect().width != was);
}

/**
 * The divider's arrow keys move it to each end of the window and back,
 * whichever way the window's text runs.
 *
 * @param {Window} win
 */
async function checkDividerEnds(win) {
  const { splitter } = await shownSplit(win);
  const panes = panesOnScreen(win);
  const [left, right] = panes;
  Services.focus.setFocus(splitter, Services.focus.FLAG_BYKEY);

  await pressToTheEnd(splitter, left, "KEY_ArrowRight", panes);
  let was = left.getBoundingClientRect().width;
  await pressOn(splitter, "KEY_ArrowLeft", panes);
  Assert.less(
    left.getBoundingClientRect().width,
    was,
    "from its right end the divider moves back left"
  );

  await pressToTheEnd(splitter, right, "KEY_ArrowLeft", panes);
  was = right.getBoundingClientRect().width;
  await pressOn(splitter, "KEY_ArrowRight", panes);
  Assert.less(
    right.getBoundingClientRect().width,
    was,
    "and from its left end back right"
  );
  await observerSettled(win);
}

tabModelTask(async function the_divider_stops_at_each_end_and_comes_back({
  win,
}) {
  await checkDividerEnds(win);
});

tabModelTask(async function the_divider_stops_at_each_end_right_to_left({
  win,
}) {
  await SpecialPowers.pushPrefEnv({ set: [["intl.l10n.pseudo", "bidi"]] });
  await checkDividerEnds(win);
  await SpecialPowers.popPrefEnv();
});

tabModelTask(async function tab_moves_through_each_pane_and_the_divider({
  win,
}) {
  const { first, second, splitter } = await shownSplit(win, [
    "data:text/html,<title>Field</title>Text, and <input>",
    "data:text/html,<title>Link</title>Text, and <a href='https://example.org/'>a link</a>",
  ]);
  const focusedIn = (browser, selector, what) =>
    SpecialPowers.spawn(browser, [selector, what], async (sel, msg) => {
      await ContentTaskUtils.waitForCondition(
        () =>
          content.document.activeElement == content.document.querySelector(sel),
        msg
      );
    });
  const focusedOn = (element, what) =>
    TestUtils.waitForCondition(
      () => win.document.activeElement == element,
      what
    );

  Services.focus.setFocus(first.linkedBrowser, Services.focus.FLAG_BYKEY);
  await keyOn(first.linkedBrowser, "KEY_Tab", "the first page");
  await focusedIn(first.linkedBrowser, "input", "the first page's field");
  await keyOn(first.linkedBrowser, "KEY_Tab", "the first page's field");
  await focusedOn(splitter, "then the divider");
  const switched = BrowserTestUtils.waitForEvent(win.gBrowser, "TabSwitchDone");
  await keyOn(splitter, "KEY_Tab", "the divider");
  await focusedIn(second.linkedBrowser, "a", "then the second page's link");
  await within(switched, 10_000, "the second pane selected");

  await keyOn(second.linkedBrowser, "KEY_Tab", "the second page's link", {
    shiftKey: true,
  });
  await focusedOn(splitter, "Shift+Tab goes back to the divider");
  await keyOn(splitter, "KEY_Tab", "the divider", { shiftKey: true });
  await focusedIn(first.linkedBrowser, "input", "and to the first field");
  await observerSettled(win);
});

tabModelTask(async function a_split_moved_to_another_window_moves_whole({
  win,
  openWindow,
}) {
  const other = await openWindow();
  const { first, second } = await shownSplit(win);
  const { observer, engine } = win.SvalPanel;
  const ids = [first, second].map(tab => observer.nodeIdFor(tab));
  const before = (await engine.tree()).nodes;
  const node = before[ids[0]].placement.parent;
  Assert.equal(before[node].kind, SvalTree.SPLIT, "the Workspace splits them");

  // As an extension's `tabs.move` to another window moves a split.
  const moved = other.gBrowser.adoptSplitView(first.splitview, {
    tabIndex: 0,
  });
  Assert.ok(moved, "the other window shows the split as it arrives");
  Assert.equal(moved.tabs.length, 2, "with both its panes");
  const workspace = SvalWindowWorkspace.of(other).id;
  await TestUtils.waitForCondition(async () => {
    await observerSettled(other);
    const nodes = (await engine.tree()).nodes;
    return (
      nodes[node]?.placement.parent == workspace &&
      ids.every(id => nodes[id]?.placement.parent == node)
    );
  }, "the split's node moving to the other window's Workspace, whole");
  Assert.deepEqual(
    moved.tabs.map(tab => other.SvalPanel.observer.nodeIdFor(tab)),
    ids,
    "its panes in their order"
  );
  await observerSettled(win);
});
