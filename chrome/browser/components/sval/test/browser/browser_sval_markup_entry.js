/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Markup's entry points (markup spec §2): the page's context menu, the Tab
 * menu on its key, which has none until the user gives it one
 * (`browser_sval_history_menu.js` covers History's row menu).
 */

const { SvalMarkupUI } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs"
);
const { SvalMarkupParent } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupParent.sys.mjs"
);
const { MARKUP_KEY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
);
const { MARKUP_MENU_ITEM_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBar.sys.mjs"
);

const ENTRY_PAGE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_markup.html";

async function hello(browser) {
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.page === ENTRY_PAGE,
    "the page says hello"
  );
}

async function modeIs(browser, on) {
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser) === on,
    on ? "the tab enters Markup" : "the tab leaves Markup"
  );
  await BrowserTestUtils.waitForCondition(
    () => window.SvalSidebar.isOpen === on,
    on ? "the Markup sidebar shows" : "the Markup sidebar goes"
  );
}

/**
 * Opens the page's context menu on `browser`'s page and activates Markup's
 * item.
 *
 * @param {Element} browser
 */
async function chooseFromPageMenu(browser) {
  const menu = document.getElementById("contentAreaContextMenu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#claim",
    { type: "contextmenu", button: 2 },
    browser
  );
  await within(shown, 10_000, "the page's context menu showing");
  const item = document.getElementById("sval-context-markup");
  ok(!item.hidden, "the page's menu offers Markup");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.activateItem(item);
  await within(hidden, 10_000, "the context menu hiding");
}

add_task(async function the_page_menu_enters_and_leaves_the_mode() {
  const tab = await openPage(ENTRY_PAGE);
  const browser = tab.linkedBrowser;
  await hello(browser);
  await chooseFromPageMenu(browser);
  await modeIs(browser, true);
  await chooseFromPageMenu(browser);
  await modeIs(browser, false);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function the_tab_menu_offers_markup_on_its_key() {
  const tab = await openPage(ENTRY_PAGE);
  const browser = tab.linkedBrowser;
  await hello(browser);
  const key = document.getElementById(MARKUP_KEY);
  ok(key, "Markup has a key to assign");
  ok(!key.getAttribute("key"), "with none until the user gives it one");
  is(
    document.getElementById(MARKUP_MENU_ITEM_ID)?.getAttribute("key"),
    MARKUP_KEY,
    "the Tab menu offers Markup on its key"
  );
  key.doCommand();
  await modeIs(browser, true);
  key.doCommand();
  await modeIs(browser, false);
  BrowserTestUtils.removeTab(tab);
});
