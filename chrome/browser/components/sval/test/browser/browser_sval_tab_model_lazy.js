/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Lazy and discarded tabs in the window's tab model (`gBrowser`). A
 * restored Workspace opens its tabs lazily (`SvalRestore`), the tab
 * unloader and ext-tabs.js's `tabs.discard` call `discardBrowser`, and
 * ext-browser.js reports a tab with no `linkedPanel` as `discarded`.
 * ext-tabs.js turns `TabBrowserInserted` and `TabBrowserDiscarded` into
 * `tabs.onUpdated`'s `discarded`, and `tabs.warmup` calls `warmupTab`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

/**
 * Opens a lazy tab for PAGE2, as a restore opens one.
 *
 * @param {object} gBrowser The tab model.
 * @returns {Element}
 */
function openLazy(gBrowser) {
  return expectOpened(
    gBrowser.addTrustedTab(PAGE2, {
      createLazyBrowser: true,
      lazyTabTitle: PAGE2_TITLE,
      skipAnimation: true,
    })
  );
}

tabModelTask(async function a_lazy_tab_answers_for_the_page_it_will_load({
  win,
  gBrowser,
}) {
  const tab = openLazy(gBrowser);
  const browser = tab.linkedBrowser;
  Assert.ok(!tab.linkedPanel, "a lazy tab has no panel");
  Assert.ok(gBrowser.tabs.includes(tab), "it is one of the window's tabs");
  Assert.equal(gBrowser.getTabForBrowser(browser), tab, "found by browser");
  Assert.equal(browser.getTabBrowser(), gBrowser, "its browser's tab model");
  Assert.equal(browser.currentURI.spec, PAGE2, "it reports its page");
  Assert.equal(browser.contentTitle, PAGE2_TITLE, "and its page's title");
  await observerSettled(win);
});

tabModelTask(async function selecting_a_lazy_tab_inserts_its_browser_and_loads({
  win,
  gBrowser,
}) {
  const tab = openLazy(gBrowser);
  const inserted = recordTabEvents(win, ["TabBrowserInserted"]);
  await selectTab(tab);
  Assert.ok(tab.linkedPanel, "the tab has a panel");
  Assert.deepEqual(
    inserted.map(e => [e.target, !!e.detail.insertedOnTabCreation]),
    [[tab, false]],
    "TabBrowserInserted came on the tab, after its creation"
  );
  Assert.ok(tab.linkedBrowser.isRemoteBrowser, "with a content browser");
  await pageReady(tab.linkedBrowser, PAGE2);
  await observerSettled(win);
});

tabModelTask(async function discardBrowser_unloads_a_background_tab({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const discarded = recordTabEvents(win, ["TabBrowserDiscarded"]);
  // The tab unloader and ext-tabs.js's `tabs.discard` flush the tab's state
  // first, so its page comes back when it is selected.
  await within(
    gBrowser.prepareDiscardBrowser(tab),
    10_000,
    "the tab's state flushing"
  );
  Assert.ok(gBrowser.discardBrowser(tab), "the tab is discarded");
  Assert.ok(!tab.linkedPanel, "it has no panel");
  Assert.ok(gBrowser.tabs.includes(tab), "and is still one of the tabs");
  Assert.equal(
    gBrowser.getTabForBrowser(tab.linkedBrowser),
    tab,
    "its browser still finds it"
  );
  Assert.equal(
    tab.linkedBrowser.currentURI.spec,
    PAGE,
    "and it still reports its page"
  );
  Assert.deepEqual(
    discarded.map(e => e.target),
    [tab],
    "TabBrowserDiscarded came on the tab"
  );

  await selectTab(tab);
  await pageReady(tab.linkedBrowser, PAGE);
  Assert.ok(tab.linkedPanel, "selecting it loads it again");
  await observerSettled(win);
});

tabModelTask(async function discardBrowser_refuses_the_selected_tab({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  Assert.ok(!gBrowser.discardBrowser(tab), "the selected tab stays");
  Assert.ok(tab.linkedPanel, "loaded");
  await observerSettled(win);
});

tabModelTask(async function warmupTab_draws_a_background_tab_ahead_of_a_switch({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  gBrowser.warmupTab(tab);
  await TestUtils.waitForCondition(
    () => tab.linkedBrowser.renderLayers,
    "the warmed tab rendering"
  );
  Assert.ok(!tab.selected, "without being selected");
  await switchDone(win);
  await observerSettled(win);
});
