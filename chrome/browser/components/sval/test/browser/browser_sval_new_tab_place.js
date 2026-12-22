/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * Where a new tab goes, whatever opened it: beside the tab whose page opened
 * it, and at the end of the Workspace, outside every group, otherwise. The
 * row the panel has selected has no say. And Home, which opens a new tab from
 * a pin, is disabled while the home page shows.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

add_setup(pinsSetup);

/**
 * @param {Function} open Opens a tab in this window.
 * @param {string} what
 * @returns {Promise<object>} the tab, closed when the task ends.
 */
async function tabFrom(open, what) {
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  await open();
  const tab = expectOpened(
    (await within(opened, 10_000, `a tab opening from ${what}`)).target
  );
  atTaskEnd(async () => {
    BrowserTestUtils.removeTab(tab);
    await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  });
  return tab;
}

/** Held for a click that opens a link in a new tab. */
const NEW_TAB_CLICK = { accelKey: true };

/**
 * Clicks a link to another site, on the page of links, to open it in a new
 * tab.
 *
 * @param {Element} browser The tab's `<browser>`, its page ready.
 */
async function openLinkInTab(browser) {
  await untilClickable(browser, "the page");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#elsewhere",
    NEW_TAB_CLICK,
    browser
  );
}

/** Presses the toolbar's Home button. */
const pressHome = () => clickOn(document.getElementById("home-button"), "Home");

add_task(async function home_on_a_pin_opens_at_the_end_and_in_view() {
  const { workspace } = await viewingAGroupedTab();
  const grouped = gBrowser.selectedTab;
  const before = new Set(gBrowser.tabs);
  const tree = await scrollingTree();
  const filler = gBrowser.tabs.filter(tab => !before.has(tab));
  expectOpened(...filler);
  atTaskEnd(() => filler.forEach(tab => BrowserTestUtils.removeTab(tab)));
  await selectTab(grouped);
  tree.scrollTop = 0;

  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);
  const tab = await tabFrom(pressHome, "Home");
  Assert.deepEqual(
    await filedAt(tab),
    { parent: workspace, last: true },
    "the tab is at the end of the Workspace, outside the group"
  );
  await switchDone(window);
  Assert.equal(gBrowser.selectedTab, tab, "the tab is in front");
  Assert.equal(
    page.linkedBrowser.currentURI.spec,
    LINKS_PAGE,
    "the pin stays on its page"
  );
  const id = SvalPanel.observer.nodeIdFor(tab);
  await TestUtils.waitForCondition(() => {
    const row = SvalPanel._rowElementFor(id);
    return row && holds(tree, row);
  }, "the tab's row is scrolled into view");
});

add_task(async function a_tab_no_page_opened_goes_at_the_end() {
  const { workspace } = await viewingAGroupedTab();
  const grouped = gBrowser.selectedTab;
  const openers = {
    "the keyboard": () => keyOn(window, "t", "New Tab", { accelKey: true }),
    "the panel's New tab": () => SvalPanel.observer.openNewTab(),
    "an address typed for a new tab": () => openTrustedLinkIn(PAGE, "tab"),
    "another app": () =>
      window.browserDOMWindow.openURI(
        Services.io.newURI(PAGE),
        null,
        Ci.nsIBrowserDOMWindow.OPEN_NEWTAB,
        Ci.nsIBrowserDOMWindow.OPEN_EXTERNAL,
        Services.scriptSecurityManager.getSystemPrincipal()
      ),
    Settings: () => SvalPanel.openSettingsPage(),
  };
  for (const [what, open] of Object.entries(openers)) {
    await selectTab(grouped);
    const tab = await tabFrom(open, what);
    Assert.deepEqual(
      await filedAt(tab),
      { parent: workspace, last: true },
      `a tab from ${what} is at the end of the Workspace`
    );
  }
});

add_task(async function a_links_tab_follows_its_page_into_the_group() {
  const { group } = await viewingAGroupedTab();
  const grouped = gBrowser.selectedTab;
  BrowserTestUtils.startLoadingURIString(grouped.linkedBrowser, LINKS_PAGE);
  await pageReady(grouped.linkedBrowser, LINKS_PAGE);
  const tab = await tabFrom(
    () => openLinkInTab(grouped.linkedBrowser),
    "a link"
  );
  Assert.equal((await filedAt(tab)).parent, group, "the tab is in the group");
  const { childrenByParent } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTree.sys.mjs"
  );
  Assert.deepEqual(
    childrenByParent(await nodes(SvalPanel.engine)).get(group),
    [grouped, tab].map(each => SvalPanel.observer.nodeIdFor(each)),
    "right after the tab the link is in"
  );
});

add_task(async function each_link_from_a_pin_goes_at_the_end() {
  const { workspace } = await viewingAGroupedTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);
  const fromLink = () =>
    tabFrom(() => openLinkInTab(page.linkedBrowser), "a pin's link");
  await filedAt(await fromLink());
  // Another tab after the first link's, so the end is not beside it.
  await filedAt(
    await tabFrom(
      () => openTrustedLinkIn(PAGE, "tab", { inBackground: true }),
      "elsewhere"
    )
  );
  Assert.deepEqual(
    await filedAt(await fromLink()),
    { parent: workspace, last: true },
    "the second link's tab is at the end too"
  );
});

add_task(async function home_is_disabled_on_the_home_page() {
  const button = document.getElementById("home-button");
  const key = document.getElementById("goHome");
  await openPage(PAGE);
  await TestUtils.waitForCondition(
    () => !button.hasAttribute("disabled") && !key.hasAttribute("disabled"),
    "Home is enabled on a page"
  );
  await pressHome();
  await TestUtils.waitForCondition(
    () => button.hasAttribute("disabled") && key.hasAttribute("disabled"),
    "Home is disabled once the home page shows"
  );
  await openPage(PAGE2);
  Assert.ok(!button.hasAttribute("disabled"), "and enabled on another tab");
});
