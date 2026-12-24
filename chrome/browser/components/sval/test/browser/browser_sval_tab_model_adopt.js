/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Moving a tab to another window through the receiving window's tab model
 * (`adoptTab`), as ext-tabs.js's `tabs.move({windowId})`, tearing a tab off
 * and Sval's moves between windows do (spec §10.7). The page moves whole:
 * the same browsing context, the same document. ext-browser.js carries the
 * tab's extension id across through `TabOpen`'s `adoptedTab` and
 * `TabClose`'s `adoptedBy`, and SvalTabs refiles the tab by them.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

// A find bar opened to find flashes, and counts down the flashes it has left
// in this pref (`findbar.startFind`).
keepPrefs("accessibility.typeaheadfind.flashBar");

tabModelTask(async function adoptTab_moves_the_page_whole({
  win,
  gBrowser,
  openWindow,
}) {
  const other = await openWindow();
  const tab = await openLoaded(PAGE, win);
  const browser = tab.linkedBrowser;
  const contextId = browser.browsingContext.id;
  await SpecialPowers.spawn(browser, [], () => {
    content.wrappedJSObject.svalMark = true;
  });
  const closed = recordTabEvents(win, ["TabClose"]);
  const opened = recordTabEvents(other, ["TabOpen"]);

  const moved = other.gBrowser.adoptTab(tab, { tabIndex: 0 });
  Assert.ok(moved, "the tab was adopted");
  Assert.equal(other.gBrowser.tabs[0], moved, "at the index asked for");
  Assert.equal(moved.documentGlobal, other, "in the other window");
  Assert.equal(
    moved.linkedBrowser.getTabBrowser(),
    other.gBrowser,
    "its browser answers to the other window's tab model"
  );
  Assert.equal(
    moved.linkedBrowser.getAttribute("messagemanagergroup"),
    "browsers",
    "and is in the group the desktop actors reach"
  );
  Assert.deepEqual(
    opened.map(e => [e.target, e.detail.adoptedTab]),
    [[moved, tab]],
    "TabOpen names the tab adopted"
  );
  Assert.deepEqual(
    closed.map(e => [e.target, e.detail.adoptedBy]),
    [[tab, moved]],
    "TabClose names the tab that adopted it"
  );
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tab),
    "the tab leaving this window"
  );

  Assert.equal(
    moved.linkedBrowser.browsingContext.id,
    contextId,
    "the page kept its browsing context"
  );
  await pageReady(moved.linkedBrowser, PAGE);
  Assert.ok(
    await SpecialPowers.spawn(
      moved.linkedBrowser,
      [],
      () => content.wrappedJSObject.svalMark
    ),
    "and its document"
  );
  await observerSettled(win);
  await observerSettled(other);
});

tabModelTask(async function adoptTab_can_select_the_tab_it_adopts({
  win,
  openWindow,
}) {
  const other = await openWindow();
  const tab = await openLoaded(PAGE, win);
  const moved = other.gBrowser.adoptTab(tab, { selectTab: true });
  await switchDone(other);
  Assert.equal(
    other.gBrowser.selectedTab,
    moved,
    "the adopted tab is selected"
  );
  await pageReady(moved.linkedBrowser, PAGE);
  await observerSettled(win);
  await observerSettled(other);
});

tabModelTask(async function replaceTabWithWindow_shows_the_page_it_moves({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const contextId = tab.linkedBrowser.browsingContext.id;
  const opened = BrowserTestUtils.waitForNewWindow();
  const other = gBrowser.replaceTabWithWindow(tab);
  Assert.ok(other, "a window opens for the tab");
  await within(opened, 20_000, "the new window");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 10_000, "the window closing")
  );
  const browser = other.gBrowser.selectedBrowser;
  await pageReady(browser, PAGE);
  Assert.equal(
    browser.browsingContext.id,
    contextId,
    "the window took the page whole"
  );
  await selectedPageShown(other);
  await observerSettled(win);
  await observerSettled(other);
});

tabModelTask(async function an_adopted_tab_keeps_its_open_find_bar({
  win,
  openWindow,
}) {
  const other = await openWindow();
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const findBar = await within(
    win.gBrowser.getFindBar(tab),
    10_000,
    "the tab's find bar"
  );
  const opened = BrowserTestUtils.waitForEvent(findBar, "findbaropen");
  findBar.open();
  await within(opened, 10_000, "the find bar opening");
  findBar._findField.value = "sval-needle";

  const moved = other.gBrowser.adoptTab(tab, { selectTab: true });
  await switchDone(other);
  const movedBar = await within(
    TestUtils.waitForCondition(
      () => other.gBrowser.getCachedFindBar(moved),
      "the moved tab's find bar"
    ),
    10_000,
    "the moved tab's find bar"
  );
  await within(
    TestUtils.waitForCondition(() => !movedBar.hidden, "the find bar open"),
    10_000,
    "the find bar open"
  );
  Assert.equal(movedBar._findField.value, "sval-needle", "with its text");
  Assert.equal(movedBar.browser, moved.linkedBrowser, "on the moved page");
  await observerSettled(win);
  await observerSettled(other);
});

tabModelTask(async function an_adopted_lazy_tab_stays_lazy({
  win,
  gBrowser,
  openWindow,
}) {
  const other = await openWindow();
  const tab = expectOpened(
    gBrowser.addTrustedTab(PAGE2, {
      createLazyBrowser: true,
      lazyTabTitle: PAGE2_TITLE,
      skipAnimation: true,
    })
  );
  const moved = other.gBrowser.adoptTab(tab);
  Assert.ok(moved, "the tab was adopted");
  Assert.ok(!moved.linkedPanel, "still lazy");
  Assert.equal(
    moved.linkedBrowser.currentURI.spec,
    PAGE2,
    "and still for its page"
  );
  await observerSettled(win);
  await observerSettled(other);
});

tabModelTask(async function an_extensions_move_leaves_the_shown_tab({
  win,
  openWindow,
}) {
  const other = await openWindow();
  const shown = other.gBrowser.selectedTab;
  const [moving, dragged] = [
    await openLoaded(PAGE, win),
    await openLoaded(PAGE2, win),
  ];
  const { observer } = other.SvalPanel;

  // As ext-tabs.js's `tabs.move({ windowId })` asks for a move.
  const moved = await within(
    observer.adoptTab(moving, { index: 1 }),
    10_000,
    "an extension's move"
  );
  Assert.equal(other.gBrowser.tabs[1], moved, "the tab is where it was asked");
  Assert.equal(
    other.gBrowser.selectedTab,
    shown,
    "and the window still shows the tab it showed"
  );

  const taken = await within(observer.adoptTab(dragged), 10_000, "a drag");
  Assert.equal(
    other.gBrowser.selectedTab,
    taken,
    "a tab the user brings to the window is shown"
  );
  await switchDone(other);
  await observerSettled(win);
  await observerSettled(other);
});
