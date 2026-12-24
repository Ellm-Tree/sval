/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Selecting a tab through the window's tab model (`gBrowser`), and the page
 * shortcuts that follow the selected tab. ext-browser.js turns `TabSelect`
 * and its `previousTab` into `tabs.onActivated`, PopupNotifications and
 * full screen act on it, and `SvalBackToOpener` and ext-tabs.js's
 * `moveInSuccession` set who follows a tab that closes.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

tabModelTask(async function selecting_fires_TabSelect_naming_the_tab_left({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  await selectTab(first);
  const events = recordTabEvents(win, ["TabSelect", "TabAttrModified"]);
  await selectTab(second);

  const selects = events.filter(e => e.type == "TabSelect");
  Assert.equal(selects.length, 1, "one TabSelect");
  Assert.equal(selects[0].target, second, "on the tab selected");
  Assert.equal(selects[0].detail.previousTab, first, "naming the tab left");
  Assert.ok(selects[0].bubbles, "bubbling to the window");
  const modified = events
    .filter(e => e.type == "TabAttrModified")
    .filter(e => e.detail.changed.includes("selected"))
    .map(e => e.target);
  Assert.deepEqual(
    modified,
    [first, second],
    "TabAttrModified names `selected` on the tab left, then the tab selected"
  );

  Assert.equal(gBrowser.selectedTab, second, "selectedTab is the tab");
  Assert.equal(
    gBrowser.selectedBrowser,
    second.linkedBrowser,
    "selectedBrowser is its browser"
  );
  Assert.ok(second.selected, "the tab says it is selected");
  Assert.ok(!first.selected, "the tab left says it is not");
  await observerSettled(win);
});

tabModelTask(async function selectTabAtIndex_selects_by_place({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  gBrowser.selectTabAtIndex(gBrowser.tabs.indexOf(tab));
  await switchDone(win);
  Assert.equal(gBrowser.selectedTab, tab, "the tab at the index is selected");
  await observerSettled(win);
});

tabModelTask(async function a_closing_tab_hands_over_to_its_successor({
  win,
  gBrowser,
}) {
  const [a, b, c] = [
    await openLoaded(PAGE, win),
    await openLoaded(PAGE2, win),
    await openLoaded(PAGE, win),
  ];
  gBrowser.setSuccessor(a, b);
  Assert.equal(a.successor, b, "the successor is set");
  Assert.ok(b.predecessors.has(a), "and the successor knows its predecessor");
  // ext-tabs.js's `moveInSuccession` hands one tab's predecessors to another.
  gBrowser.replaceInSuccession(b, c);
  Assert.equal(a.successor, c, "replaceInSuccession moves the predecessors");
  Assert.ok(!b.predecessors.has(a), "away from the tab replaced");

  await selectTab(a);
  BrowserTestUtils.removeTab(a);
  await switchDone(win);
  Assert.equal(gBrowser.selectedTab, c, "closing a selects its successor");
  await observerSettled(win);
});

tabModelTask(
  async function closing_the_selected_tab_returns_to_the_tab_seen_last({
    win,
    gBrowser,
  }) {
    const [a, b, c] = [
      await openLoaded(PAGE, win),
      await openLoaded(PAGE2, win),
      await openLoaded(PAGE, win),
    ];
    // The neighbour of b is c, so landing on a shows the tab seen last won.
    await selectTab(c);
    await selectTab(a);
    await selectTab(b);
    BrowserTestUtils.removeTab(b);
    await switchDone(win);
    Assert.equal(gBrowser.selectedTab, a, "the tab seen before b is selected");
    await observerSettled(win);
  }
);

tabModelTask(async function page_shortcuts_follow_the_selected_browser({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  for (const tab of [first, second]) {
    await selectTab(tab);
    const browser = tab.linkedBrowser;
    Assert.equal(gBrowser.currentURI, browser.currentURI, "currentURI");
    Assert.equal(gBrowser.contentTitle, browser.contentTitle, "contentTitle");
    Assert.ok(
      gBrowser.contentPrincipal.equals(browser.contentPrincipal),
      "contentPrincipal"
    );
    Assert.equal(
      gBrowser.webNavigation,
      browser.webNavigation,
      "webNavigation"
    );
    Assert.equal(gBrowser.webProgress, browser.webProgress, "webProgress");
    Assert.equal(gBrowser.securityUI, browser.securityUI, "securityUI");
  }
  Assert.equal(gBrowser.contentTitle, PAGE2_TITLE, "the page's own title");

  // URILoadingHelper and the Launcher load through the tab model.
  gBrowser.loadURI(Services.io.newURI(PAGE), {
    triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
  });
  await pageReady(second.linkedBrowser, PAGE);
  await TestUtils.waitForCondition(
    () => gBrowser.webNavigation.canGoBack,
    "the load reaching session history"
  );
  gBrowser.goBack();
  await pageReady(second.linkedBrowser, PAGE2);
  Assert.ok(gBrowser.webNavigation.canGoForward, "goBack went back");
  await observerSettled(win);
});

tabModelTask(async function reloadTab_loads_the_page_again({ win, gBrowser }) {
  const tab = await openLoaded(PAGE, win);
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.wrappedJSObject.svalMark = true;
  });
  const loaded = BrowserTestUtils.browserLoaded(tab.linkedBrowser, false, PAGE);
  gBrowser.reloadTab(tab);
  await within(loaded, 10_000, "the page loading again");
  await pageReady(tab.linkedBrowser, PAGE);
  Assert.ok(
    await SpecialPowers.spawn(
      tab.linkedBrowser,
      [],
      () => !content.wrappedJSObject.svalMark
    ),
    "the page is a new document"
  );
  await observerSettled(win);
});
