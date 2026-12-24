/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Opening and closing a tab through the window's tab model (`gBrowser`), as
 * its callers rely on. BrowserDOMWindow, URILoadingHelper, ext-tabs.js's
 * `tabs.create` and SessionStore use the tab an opener returns straight
 * away, so an opener returns the tab, its browser and its `TabOpen` before
 * it returns. Toolkit's `<browser>` finds its tab model through
 * `getTabBrowser()`, and the actors that call it use the answer with no
 * null check.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

const SYSTEM = Services.scriptSecurityManager.getSystemPrincipal();

/**
 * Asserts that `tab` is a whole tab of this window's tab model.
 *
 * @param {object} gBrowser The tab model.
 * @param {Element} tab
 * @param {string} how How the tab was opened.
 */
function assertWholeTab(gBrowser, tab, how) {
  const win = gBrowser.documentGlobal;
  Assert.ok(gBrowser.isTab(tab), `${how}: returns a tab`);
  Assert.ok(gBrowser.tabs.includes(tab), `${how}: listed in tabs`);
  const browser = tab.linkedBrowser;
  Assert.equal(browser?.localName, "browser", `${how}: with a browser`);
  Assert.ok(gBrowser.browsers.includes(browser), `${how}: listed in browsers`);
  Assert.equal(
    gBrowser.getTabForBrowser(browser),
    tab,
    `${how}: getTabForBrowser finds the tab`
  );
  Assert.equal(
    gBrowser.getBrowserForTab(tab),
    browser,
    `${how}: getBrowserForTab finds the browser`
  );
  Assert.equal(
    browser.getTabBrowser(),
    gBrowser,
    `${how}: the browser's getTabBrowser is the window's tab model`
  );
  Assert.equal(tab.documentGlobal, win, `${how}: in this window`);
  Assert.equal(tab.ownerDocument, win.document, `${how}: and its document`);
  const panel = gBrowser.getPanel(browser);
  Assert.equal(panel?.parentNode, gBrowser.tabpanels, `${how}: in tabpanels`);
  Assert.equal(tab.linkedPanel, panel.id, `${how}: linkedPanel names it`);
  Assert.ok(!tab.closing, `${how}: not closing`);
}

tabModelTask(
  async function each_opener_returns_its_tab_with_TabOpen_already_fired({
    win,
    gBrowser,
  }) {
    const opened = recordTabEvents(win, ["TabOpen"]);
    const openers = {
      addTab: () =>
        gBrowser.addTab(PAGE, {
          triggeringPrincipal: SYSTEM,
          skipAnimation: true,
        }),
      addTrustedTab: () =>
        gBrowser.addTrustedTab(PAGE, { skipAnimation: true }),
      addWebTab: () => gBrowser.addWebTab(PAGE, { skipAnimation: true }),
    };
    for (const [how, open] of Object.entries(openers)) {
      const before = opened.length;
      const tab = expectOpened(open());
      assertWholeTab(gBrowser, tab, how);
      Assert.equal(opened.length, before + 1, `${how}: fired one TabOpen`);
      const event = opened.at(-1);
      Assert.equal(event.target, tab, `${how}: on the tab`);
      Assert.equal(event.originalTarget, tab, `${how}: as its original target`);
      Assert.ok(event.bubbles, `${how}: TabOpen bubbles to the window`);
      Assert.equal(
        typeof event.detail,
        "object",
        `${how}: with a detail object`
      );
      Assert.ok(!event.detail.adoptedTab, `${how}: adopting no tab`);
      await pageReady(tab.linkedBrowser, PAGE);
      BrowserTestUtils.removeTab(tab);
    }
    await observerSettled(win);
  }
);

tabModelTask(async function a_tab_opened_from_another_names_its_opener({
  win,
  gBrowser,
}) {
  const opener = await openLoaded(PAGE, win);
  const tab = expectOpened(
    gBrowser.addTab(PAGE2, {
      triggeringPrincipal: SYSTEM,
      openerBrowser: opener.linkedBrowser,
    })
  );
  // ext-browser.js's `openerTabId` reads it.
  Assert.equal(tab.openerTab, opener, "openerTab is the tab it came from");
  await pageReady(tab.linkedBrowser, PAGE2);
  BrowserTestUtils.removeTab(tab);
  await observerSettled(win);
});

tabModelTask(async function TabClose_comes_while_the_tab_can_still_be_read({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const browser = tab.linkedBrowser;
  const seen = [];
  tab.addEventListener(
    "TabClose",
    event => {
      // Listeners read the closing tab during the event: SessionStore
      // takes its state, PopupNotifications its browser's notifications.
      seen.push({
        closing: tab.closing,
        listed: gBrowser.tabs.includes(tab),
        browser: tab.linkedBrowser,
        found: gBrowser.getTabForBrowser(browser),
        url: tab.linkedBrowser?.currentURI?.spec,
        bubbles: event.bubbles,
        adoptedBy: event.detail.adoptedBy,
        skipSessionStore: event.detail.skipSessionStore,
      });
    },
    { once: true }
  );
  const closed = recordTabEvents(win, ["TabClose"]);
  gBrowser.removeTab(tab, { animate: false });
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tab),
    "the tab leaving the window"
  );
  Assert.equal(seen.length, 1, "one TabClose");
  Assert.deepEqual(
    seen[0],
    {
      closing: true,
      listed: true,
      browser,
      found: tab,
      url: PAGE,
      bubbles: true,
      adoptedBy: undefined,
      skipSessionStore: false,
    },
    "the tab is closing, still listed, with its browser and page"
  );
  Assert.equal(closed.length, 1, "TabClose reached the window");
  Assert.ok(!gBrowser.getTabForBrowser(browser), "the browser has no tab");
  Assert.ok(!gBrowser.browsers.includes(browser), "nor is it listed");
  await observerSettled(win);
});

tabModelTask(async function removeTabs_closes_every_tab_it_is_given({
  win,
  gBrowser,
}) {
  const tabs = [await openLoaded(PAGE, win), await openLoaded(PAGE2, win)];
  const closed = recordTabEvents(win, ["TabClose"]);
  gBrowser.removeTabs(tabs, { animate: false });
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !gBrowser.tabs.includes(tab)),
    "both tabs leaving the window"
  );
  Assert.deepEqual(
    closed.map(event => event.target),
    tabs,
    "a TabClose for each, in order"
  );
  await observerSettled(win);
});

tabModelTask(async function removeCurrentTab_closes_the_selected_tab({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  gBrowser.removeCurrentTab({ animate: false });
  await TestUtils.waitForCondition(
    () => !gBrowser.tabs.includes(tab),
    "the selected tab leaving the window"
  );
  Assert.notEqual(gBrowser.selectedTab, tab, "another tab is selected");
  await switchDone(win);
  await observerSettled(win);
});

tabModelTask(async function duplicateTab_opens_the_same_page_at_once({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const opened = recordTabEvents(win, ["TabOpen"]);
  const copy = expectOpened(await gBrowser.duplicateTab(tab));
  assertWholeTab(gBrowser, copy, "duplicateTab");
  Assert.deepEqual(
    opened.map(event => event.target),
    [copy],
    "fired TabOpen for the copy"
  );
  await pageReady(copy.linkedBrowser, PAGE);
  BrowserTestUtils.removeTab(copy);
  await observerSettled(win);
});

tabModelTask(async function a_new_tab_takes_the_preloaded_new_tab_page({
  openWindow,
}) {
  const win = await openWindow();
  const { gBrowser } = win;
  await within(
    win.gBrowserInit.idleTasksFinished.promise,
    20_000,
    "the window's startup tasks"
  );
  const preloaded = gBrowser.preloadedBrowser;
  Assert.ok(preloaded, "the window preloads the new tab page");
  Assert.ok(!gBrowser.browsers.includes(preloaded), "in no tab");
  Assert.ok(!gBrowser.getTabForBrowser(preloaded), "which no tab owns");
  await within(
    TestUtils.waitForCondition(
      () =>
        preloaded.currentURI.spec == win.BROWSER_NEW_TAB_URL &&
        !preloaded.webProgress.isLoadingDocument,
      "the preloaded page loaded"
    ),
    10_000,
    "the preloaded page loaded"
  );

  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  await keyOn(win, "t", "the window", { accelKey: true });
  const { target: tab } = await within(opened, 10_000, "the new tab");
  expectOpened(tab);
  Assert.equal(tab.linkedBrowser, preloaded, "the new tab takes that page");
  Assert.equal(
    tab.linkedBrowser.currentURI.spec,
    win.BROWSER_NEW_TAB_URL,
    "already on the new tab page"
  );
  Assert.ok(
    !preloaded.hasAttribute("preloadedState"),
    "and no longer waits for a tab"
  );
  await within(
    TestUtils.waitForCondition(
      () => gBrowser.preloadedBrowser,
      "the next new tab page preloading"
    ),
    10_000,
    "the next new tab page preloading"
  );
  Assert.notEqual(gBrowser.preloadedBrowser, preloaded, "a page of its own");
  Assert.ok(
    !gBrowser.browsers.includes(gBrowser.preloadedBrowser),
    "in no tab either"
  );
  await observerSettled(win);
});
