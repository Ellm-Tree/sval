/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A page deleted from history goes from each tab's own history, Back and
 * Forward with it, and from the closed tabs and windows the session store
 * can reopen (`SvalSessionPages`), so no tab writes it back into its node's
 * trail. `test_sval_history_sync.js` covers which deletes reach it.
 */

/* import-globals-from head.js */

const { SvalSessionPages } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionPages.sys.mjs"
);
const { SvalFirefox } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFirefox.sys.mjs"
);
const { SvalPeek, isPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const { SvalQuickPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs"
);
const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

const pageAt = n => `https://example.com/?deleted-${n}`;

/**
 * Loads `url` in `tab` as a link would, and waits for its page.
 *
 * @param {object} tab
 * @param {string} url
 */
async function go(tab, url) {
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, url);
  await pageReady(tab.linkedBrowser, url);
}

/**
 * A loaded tab's history, as its addresses and the index of its current
 * one.
 *
 * @param {object} tab
 * @returns {{urls: string[], index: number}}
 */
function historyOf(tab) {
  const history = tab.linkedBrowser.browsingContext.sessionHistory;
  const urls = [];
  for (let i = 0; i < history.count; i++) {
    urls.push(history.getEntryAtIndex(i).URI.spec);
  }
  return { urls, index: history.index };
}

/**
 * The history the session store holds for `tab`.
 *
 * @param {object} tab
 * @returns {{urls: string[], index: number}}
 */
function storedHistoryOf(tab) {
  const state = JSON.parse(SvalSessionStore.getTabState(tab));
  return { urls: state.entries.map(entry => entry.url), index: state.index };
}

/**
 * The trail `tab`'s node holds, as `{back, forward}` lists of addresses.
 *
 * @param {object} tab
 * @returns {Promise<{back: string[], forward: string[]}>}
 */
async function trailOf(tab) {
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const node = (await nodes(SvalPanel.engine))[
    SvalPanel.observer.nodeIdFor(tab)
  ];
  const trail = node?.content?.trail;
  const urls = steps => (steps ?? []).map(step => step.url);
  return trail?.url === node?.content?.url
    ? { back: urls(trail.back), forward: urls(trail.forward) }
    : { back: [], forward: [] };
}

/**
 * A lazy tab whose history is `urls`, at the entry `index` counts from one,
 * made the way `SvalRestore` makes one.
 *
 * @param {string[]} urls
 * @param {number} index
 * @returns {object}
 */
function lazyTab(urls, index) {
  const tab = gBrowser.addTrustedTab(null, {
    createLazyBrowser: true,
    skipLoad: true,
  });
  SvalSessionStore.setTabState(tab, {
    entries: urls.map(url => ({
      url,
      title: url,
      triggeringPrincipal_base64: E10SUtils.SERIALIZED_SYSTEMPRINCIPAL,
    })),
    index,
  });
  return tab;
}

add_task(async function the_tab_in_front_keeps_its_page_and_loses_the_rest() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  for (const n of [2, 3, 4]) {
    await go(tab, pageAt(n));
  }
  const back = BrowserTestUtils.waitForLocationChange(gBrowser, pageAt(3));
  gBrowser.goBack();
  await within(back, 10_000, "going back");
  await TestUtils.waitForCondition(
    async () => (await trailOf(tab)).forward.length === 1,
    "the node holds the tab's pages"
  );

  // The tab is on page 3, which is deleted too, and stays on it.
  const restored = BrowserTestUtils.waitForEvent(tab, "SSTabRestored");
  await within(
    SvalSessionPages.forget([pageAt(1), pageAt(3), pageAt(4)]),
    15_000,
    "the tabs letting go of the pages"
  );
  await within(restored, 15_000, "the tab loading its page again");
  Assert.deepEqual(
    historyOf(tab),
    { urls: [pageAt(2), pageAt(3)], index: 1 },
    "the tab keeps its own page and the page not deleted"
  );
  await TestUtils.waitForCondition(async () => {
    const trail = await trailOf(tab);
    return trail.back.length === 1 && !trail.forward.length;
  }, "the node takes the tab's history");
  Assert.deepEqual(
    await trailOf(tab),
    { back: [pageAt(2)], forward: [] },
    "the node's trail holds no deleted page"
  );
});

/**
 * Takes the pages at `urls` out of every tab's history and waits for `tab`,
 * loaded, to load its page again.
 *
 * @param {object} tab
 * @param {string[]} urls
 */
async function forgetIn(tab, urls) {
  const restored = BrowserTestUtils.waitForEvent(tab, "SSTabRestored");
  await within(
    SvalSessionPages.forget(urls),
    15_000,
    "the tabs letting go of the pages"
  );
  await within(restored, 15_000, "the tab loading its page again");
}

add_task(async function a_tab_behind_loads_its_page_again() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, pageAt(2));
  const front = await openPage(pageAt(9));
  Assert.equal(gBrowser.selectedTab, front, "the other tab is in front");

  await forgetIn(tab, [pageAt(1)]);
  Assert.deepEqual(
    historyOf(tab),
    { urls: [pageAt(2)], index: 0 },
    "the tab behind holds its own page alone, loaded"
  );
  Assert.deepEqual(
    historyOf(front),
    { urls: [pageAt(9)], index: 0 },
    "a tab that held no deleted page is left as it was"
  );
});

/**
 * A tab of a Workspace the window doesn't show is hidden, as a pin's page
 * is (`SvalPinPages`), and is a tab of the window all the same.
 */
add_task(async function a_hidden_tab_loses_the_page_and_stays_hidden() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, pageAt(2));
  await openPage(pageAt(9));
  gBrowser.hideTab(tab);
  Assert.ok(tab.hidden, "the tab is hidden");

  await forgetIn(tab, [pageAt(1)]);
  Assert.deepEqual(historyOf(tab), { urls: [pageAt(2)], index: 0 });
  Assert.ok(tab.hidden, "and stays hidden");
  gBrowser.showTab(tab);
});

add_task(async function a_quick_peek_loses_the_page_and_stays_open() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await SpecialPowers.spawn(tab.linkedBrowser, [pageAt(2)], url => {
    const link = content.document.createElement("a");
    link.id = "quick-peek-link";
    link.href = url;
    link.textContent = "Quick Peek here";
    content.document.body.prepend(link);
  });
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#quick-peek-link",
    { altKey: true },
    tab.linkedBrowser
  );
  const quickPeek = await TestUtils.waitForCondition(
    () => SvalQuickPeek.tabOf(window),
    "a Quick Peek opens"
  );
  atTaskEnd(() => SvalQuickPeek.close(window));
  await pageReady(quickPeek.linkedBrowser, pageAt(2));
  await go(quickPeek, pageAt(3));

  await forgetIn(quickPeek, [pageAt(2)]);
  Assert.deepEqual(historyOf(quickPeek), { urls: [pageAt(3)], index: 0 });
  Assert.equal(
    SvalQuickPeek.tabOf(window),
    quickPeek,
    "the Quick Peek stays open on its tab"
  );
});

add_task(async function a_peeks_tab_loses_the_page() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const opened = BrowserTestUtils.waitForNewWindow({
    url: BROWSER_NEW_TAB_URL,
  });
  SvalPeek.openEmpty(window);
  const win = await within(opened, 20_000, "the Peek");
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the Peek closing"
      );
    }
  });
  Assert.ok(isPeek(win), "the window is a Peek");
  const tab = win.gBrowser.selectedTab;
  await go(tab, pageAt(1));
  await go(tab, pageAt(2));

  await forgetIn(tab, [pageAt(1)]);
  const urls = historyOf(tab).urls;
  Assert.ok(!urls.includes(pageAt(1)), "the Peek's tab let go of the page");
  Assert.equal(urls.at(-1), pageAt(2), "and stays on its own page");
});

add_task(async function a_tab_waiting_to_restore_loses_the_page() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, pageAt(2));
  await openPage(pageAt(9));
  await within(
    TabStateFlusher.flush(tab.linkedBrowser),
    10_000,
    "the tab's state"
  );
  // Handed a state behind the selected tab, a tab waits to restore until
  // it is selected (`browser.sessionstore.restore_on_demand`).
  SvalSessionStore.setTabState(
    tab,
    JSON.parse(SvalSessionStore.getTabState(tab))
  );
  Assert.ok(SvalSessionStore.isTabRestoring(tab), "the tab waits to restore");
  Assert.ok(!SvalFirefox.isLazy(tab), "with its browser in place");

  await within(
    SvalSessionPages.forget([pageAt(1)]),
    15_000,
    "the tabs letting go of the page"
  );
  Assert.ok(SvalSessionStore.isTabRestoring(tab), "the tab still waits");
  Assert.deepEqual(
    storedHistoryOf(tab),
    { urls: [pageAt(2)], index: 1 },
    "and holds its own page alone"
  );
  const restored = BrowserTestUtils.waitForEvent(tab, "SSTabRestored");
  await selectTab(tab);
  await within(restored, 15_000, "the tab restoring once selected");
  Assert.deepEqual(historyOf(tab), { urls: [pageAt(2)], index: 0 });
});

add_task(async function a_lazy_tab_loses_the_page_and_stays_lazy() {
  const article = pageAt(5);
  const reader = `about:reader?url=${encodeURIComponent(article)}`;
  const tab = lazyTab([reader, pageAt(6), pageAt(7)], 3);
  try {
    await within(
      SvalSessionPages.forget([article]),
      15_000,
      "the tabs letting go of the page"
    );
    Assert.ok(SvalFirefox.isLazy(tab), "the tab loaded nothing");
    Assert.deepEqual(
      storedHistoryOf(tab),
      { urls: [pageAt(6), pageAt(7)], index: 2 },
      "the article in reader view went, and the tab stays on its page"
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
});

add_task(async function a_closed_tab_that_held_the_page_is_forgotten() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const closedIds = () =>
    SvalSessionStore.getClosedTabDataForWindow(window).map(c => c.closedId);
  const close = async tab => {
    await within(
      TabStateFlusher.flush(tab.linkedBrowser),
      10_000,
      "the tab's state"
    );
    const before = new Set(closedIds());
    BrowserTestUtils.removeTab(tab);
    return closedIds().find(id => !before.has(id));
  };
  const held = await openPage(pageAt(1));
  await go(held, pageAt(2));
  const heldId = await close(held);
  const kept = await close(await openPage(pageAt(3)));
  atTaskEnd(() => {
    for (const id of [heldId, kept]) {
      if (closedIds().includes(id)) {
        SvalSessionStore.forgetClosedTabById(id);
      }
    }
  });
  Assert.ok(heldId !== undefined && kept !== undefined, "both tabs closed");

  await within(
    SvalSessionPages.forget([pageAt(1)]),
    15_000,
    "the tabs letting go of the page"
  );
  Assert.ok(!closedIds().includes(heldId), "the tab that held it is gone");
  Assert.ok(closedIds().includes(kept), "the other closed tab stays");
});

add_task(async function a_closed_windows_tab_that_held_the_page_is_forgotten() {
  const forgetClosedWindows = () => {
    for (const { closedId } of SvalSessionStore.getClosedWindowData()) {
      SvalSessionStore.forgetClosedWindowById(closedId);
    }
  };
  forgetClosedWindows();
  atTaskEnd(forgetClosedWindows);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  expectWorkspaceTabs(win);
  await within(win.SvalPanel.started, 20_000, "the window's startup");
  for (const n of [1, 3]) {
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(win.gBrowser, pageAt(n)),
      10_000,
      "a page's load"
    );
    if (n === 1) {
      await go(tab, pageAt(2));
    }
  }
  await within(TabStateFlusher.flushWindow(win), 10_000, "the window's state");
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the window's closing"
  );
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedWindowCount() == 1,
    "the session keeps the closed window"
  );
  const pages = () =>
    SvalSessionStore.getClosedWindowData().flatMap(closed =>
      closed.tabs.flatMap(tab => tab.entries.map(entry => entry.url))
    );
  Assert.ok(pages().includes(pageAt(1)), "the closed window holds the page");

  await within(
    SvalSessionPages.forget([pageAt(1)]),
    15_000,
    "the tabs letting go of the page"
  );
  Assert.ok(!pages().includes(pageAt(1)), "its tab that held the page went");
  Assert.ok(pages().includes(pageAt(3)), "its other tab stays");
});
