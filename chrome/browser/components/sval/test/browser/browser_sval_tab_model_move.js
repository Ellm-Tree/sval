/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * A tab's place among its window's tabs, and moving it there through the
 * window's tab model (`gBrowser`). ext-tabs.js's `tabs.move` calls the
 * movers and turns `TabMove`'s `previousTabState` and `currentTabState`
 * into `tabs.onMoved`, and `tabs.create({index})` opens a tab at a place.
 * A move is written to the Workspace tree first, and its promise settles
 * once the window shows the tree's order.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

/**
 * Asserts each tab's `_tPos` is its place in `gBrowser.tabs`. `_tPos` is
 * part of what callers read: ext-browser.js reports it as a tab's `index`,
 * and ext-tabs.js's `tabs.move` and SessionStore read it to place a tab.
 *
 * @param {object} gBrowser The tab model.
 * @param {string} when
 */
function assertPlaces(gBrowser, when) {
  Assert.deepEqual(
    gBrowser.tabs.map(tab => tab._tPos),
    gBrowser.tabs.map((tab, i) => i),
    `${when}: every tab's _tPos is its place`
  );
}

/**
 * Opens three loaded tabs after the window's own.
 *
 * @param {Window} win
 * @returns {Promise<Element[]>}
 */
async function threeTabs(win) {
  const tabs = [
    await openLoaded(PAGE, win),
    await openLoaded(PAGE2, win),
    await openLoaded(PAGE, win),
  ];
  assertPlaces(win.gBrowser, "three tabs opened");
  return tabs;
}

tabModelTask(async function moveTabTo_moves_a_tab_and_fires_TabMove({
  win,
  gBrowser,
}) {
  const [a, b, c] = await threeTabs(win);
  const from = c._tPos;
  const to = a._tPos;
  const moves = recordTabEvents(win, ["TabMove"]);
  Assert.ok(
    await within(gBrowser.moveTabTo(c, { tabIndex: to }), 10_000, "the move"),
    "the move lands"
  );
  Assert.deepEqual(
    gBrowser.tabs.slice(to, to + 3),
    [c, a, b],
    "the tab moved before a"
  );
  assertPlaces(gBrowser, "after moveTabTo");
  Assert.equal(moves.length, 1, "one TabMove");
  Assert.equal(moves[0].target, c, "on the tab moved");
  Assert.ok(moves[0].bubbles, "bubbling to the window");
  Assert.ok(moves[0].detail.byTree, "made as the window shows the tree");
  Assert.equal(
    moves[0].detail.previousTabState.tabIndex,
    from,
    "previousTabState names where it was"
  );
  Assert.equal(
    moves[0].detail.currentTabState.tabIndex,
    to,
    "currentTabState names where it is"
  );
  await observerSettled(win);
});

tabModelTask(async function a_tab_moves_past_a_blank_one({ openWindow }) {
  const win = await openWindow();
  const { gBrowser } = win;
  const { observer } = win.SvalPanel;
  // The tab a window opens with, while it shows nothing.
  const blank = gBrowser.selectedTab;
  const tab = await openLoaded(PAGE, win);
  await observerSettled(win);
  Assert.ok(!observer.nodeIdFor(blank), "the blank tab is in no Workspace");
  for (const to of [blank._tPos, tab._tPos]) {
    Assert.ok(
      await within(gBrowser.moveTabTo(tab, { tabIndex: to }), 10_000, "a move"),
      "the move lands"
    );
    Assert.equal(tab._tPos, to, "the tab is where it was asked to go");
  }
  assertPlaces(gBrowser, "after both moves");
  await observerSettled(win);
});

tabModelTask(async function a_move_in_the_panel_fires_TabMove_for_that_tab({
  win,
  gBrowser,
}) {
  const [, b, c] = await threeTabs(win);
  const from = c._tPos;
  const moves = recordTabEvents(win, ["TabMove"]);
  // Move up, which writes the Workspace tree; the window then shows the
  // tree's order, which shifts b as it moves c.
  await win.SvalPanel._move(win.SvalPanel.observer.nodeIdFor(c), "moveBefore");
  await TestUtils.waitForCondition(
    () => c._tPos == from - 1,
    "the window showing the tree's order"
  );
  assertPlaces(gBrowser, "after the tree's move");
  Assert.equal(b._tPos, from, "b shifted along");
  Assert.deepEqual(
    moves.map(event => [
      event.target,
      event.detail.previousTabState.tabIndex,
      event.detail.currentTabState.tabIndex,
    ]),
    [[c, from, from - 1]],
    "one TabMove, for the tab moved, as moveTabTo fires it"
  );
  Assert.ok(moves[0].detail.byTree, "marked as the tree's");
  await observerSettled(win);
});

tabModelTask(async function moving_next_to_a_tab_and_to_either_end({
  win,
  gBrowser,
}) {
  const [a, b, c] = await threeTabs(win);
  await within(gBrowser.moveTabBefore(c, a), 10_000, "moving before");
  Assert.equal(
    gBrowser.tabs.indexOf(c) + 1,
    gBrowser.tabs.indexOf(a),
    "before"
  );
  await within(gBrowser.moveTabAfter(c, b), 10_000, "moving after");
  Assert.equal(gBrowser.tabs.indexOf(c) - 1, gBrowser.tabs.indexOf(b), "after");
  await within(gBrowser.moveTabToStart(b), 10_000, "moving to the start");
  Assert.equal(gBrowser.tabs[0], b, "to the start");
  await within(gBrowser.moveTabToEnd(b), 10_000, "moving to the end");
  Assert.equal(gBrowser.tabs.at(-1), b, "to the end");
  assertPlaces(gBrowser, "after the moves");
  await observerSettled(win);
});

tabModelTask(async function a_tab_opens_at_the_place_asked_for({
  win,
  gBrowser,
}) {
  const [a] = await threeTabs(win);
  const at = a._tPos;
  const tab = expectOpened(
    gBrowser.addTrustedTab(PAGE2, { tabIndex: at, skipAnimation: true })
  );
  Assert.equal(gBrowser.tabs[at], tab, "the tab is at the index");
  Assert.equal(gBrowser.tabs[at + 1], a, "and a moved along");
  assertPlaces(gBrowser, "after an open at an index");
  await pageReady(tab.linkedBrowser, PAGE2);
  BrowserTestUtils.removeTab(tab);
  await observerSettled(win);
});

tabModelTask(async function closing_a_tab_closes_the_gap({ win, gBrowser }) {
  const [a, b, c] = await threeTabs(win);
  BrowserTestUtils.removeTab(b);
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(b),
    "the tab leaving the window"
  );
  Assert.equal(c._tPos, a._tPos + 1, "the tab after moved up");
  assertPlaces(gBrowser, "after a close");
  await observerSettled(win);
});
