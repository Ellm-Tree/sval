/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * The page menu and the toolbar's menu show one line between groups of
 * items, whichever items Sval hides or adds once Firefox has shown its own.
 */

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;
const { EXTENSION_BUTTON_MENU_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionButtonMenu.sys.mjs"
);

const LINKS_PAGE = ROOT + "sval_quick_peek_links.html";

/**
 * The menu's children the person sees, in order.
 *
 * @param {Element} menu
 * @returns {Element[]}
 */
function shownChildren(menu) {
  return [...menu.children].filter(
    child => !child.hidden && getComputedStyle(child).display !== "none"
  );
}

/**
 * Checks that `menu` starts and ends with an item and never shows two lines
 * together.
 *
 * @param {Element} menu
 * @param {string} what Where the menu was opened, for the messages.
 */
function checkShownLines(menu, what) {
  const items = shownChildren(menu);
  const isLine = item => item.localName === "menuseparator";
  Assert.ok(!isLine(items[0]), `the menu on ${what} starts with an item`);
  Assert.ok(!isLine(items.at(-1)), `the menu on ${what} ends with an item`);
  const doubled = items
    .slice(1)
    .filter((item, i) => isLine(item) && isLine(items[i]))
    .map(item => item.id);
  Assert.deepEqual(doubled, [], `no two lines together on ${what}`);
}

/**
 * Opens the page menu on `selector`, checks its lines, and closes it.
 *
 * @param {Element} browser
 * @param {string} selector
 */
async function checkLines(browser, selector) {
  const menu = document.getElementById("contentAreaContextMenu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    selector,
    { type: "contextmenu", button: 2 },
    browser
  );
  await within(shown, 10_000, `the menu on ${selector} showing`);

  checkShownLines(menu, selector);

  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, `the menu on ${selector} hiding`);
}

add_task(async function one_line_between_groups() {
  const tab = await openPage(LINKS_PAGE);
  const browser = tab.linkedBrowser;
  for (const selector of ["h1", "#link", "#mail"]) {
    await checkLines(browser, selector);
  }
});

add_task(async function one_line_between_groups_on_an_extensions_button() {
  const id = "lines@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: "navbar" },
      permissions: ["menus"],
    },
    background() {
      this.browser.menus.create(
        { id: "own", title: "Own item", contexts: ["browser_action"] },
        () => this.browser.test.sendMessage("created")
      );
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  await within(extension.awaitMessage("created"), 10_000, "the item made");
  const widgetId = `${makeWidgetId(id)}-browser-action`;
  // The part of the button that runs its action, which a click reaches.
  const actionButton = () =>
    document
      .getElementById(widgetId)
      ?.querySelector(".unified-extensions-item-action-button");
  atTaskEnd(async () => {
    await extension.unload();
    // Firefox keeps a removed extension's placement for its return.
    CustomizableUI.removeWidgetFromArea(widgetId);
  });
  await within(
    TestUtils.waitForCondition(
      () => actionButton()?.getBoundingClientRect().width,
      "the extension's button is drawn"
    ),
    10_000,
    "the extension's button drawing"
  );

  const menu = document.getElementById(EXTENSION_BUTTON_MENU_ID);
  const own = `#${CSS.escape(`${makeWidgetId(id)}-menuitem-_own`)}`;
  // The second opening finds the menu as the first left it, as a person's
  // next right-click does.
  for (const time of ["first", "second"]) {
    await rightClickOpens(actionButton(), menu);
    Assert.ok(menu.querySelector(own), `the extension's item, a ${time} time`);
    checkShownLines(menu, `the extension's button, a ${time} time`);
    const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
    menu.hidePopup();
    await within(hidden, 10_000, "the extension's menu hiding");
  }
});
