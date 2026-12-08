/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * An extension's items for its page action, the menus API's `page_action`
 * context, show in its row's menu in the extensions menu while the row shows
 * the action (`SvalExtensionsMenu.addActionItems`): on a right-click on the
 * action, and from anywhere in the row of an extension with no browser
 * action. An extension with both keeps each button's items to that button's
 * menu, as Firefox does.
 */

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);

const ID = "page-action-items@sval.invalid";

/**
 * Loads an extension with a page action on example.com's pages and an item
 * for each entry of `items`, which reports what its menus events are given.
 *
 * @param {object} options
 * @param {Array<{id: string, contexts: string[]}>} options.items
 * @param {boolean} [options.browserAction] Whether it has a browser action
 *   too.
 * @returns {Promise<object>} the started extension.
 */
async function loadExtension({ items, browserAction = false }) {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Page action items",
      browser_specific_settings: { gecko: { id: ID } },
      page_action: {
        default_title: "Page action items",
        show_matches: ["https://example.com/*"],
      },
      ...(browserAction ? { browser_action: { default_title: "Items" } } : {}),
      permissions: ["menus"],
    },
    background() {
      const { browser } = this;
      browser.menus.onShown.addListener(info => {
        browser.test.sendMessage("shown", info.contexts);
      });
      browser.menus.onClicked.addListener((info, tab) => {
        browser.test.sendMessage("clicked", {
          menuItemId: info.menuItemId,
          tabId: tab.id,
        });
      });
      browser.test.onMessage.addListener(async entries => {
        for (const { id, contexts } of entries) {
          await new Promise(resolve =>
            browser.menus.create({ id, title: id, contexts }, resolve)
          );
        }
        browser.test.sendMessage("created");
      });
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  extension.sendMessage(items);
  await within(extension.awaitMessage("created"), 10_000, "the items made");
  return extension;
}

/**
 * Opens the extensions menu, then the extension's row's menu: from the row's
 * menu button, or with a right-click on the row's page action.
 *
 * @param {object} [options]
 * @param {boolean} [options.onPageAction] Whether to right-click the page
 *   action.
 * @returns {Promise<Element>} the row's menu, shown.
 */
async function openRowMenu({ onPageAction = false } = {}) {
  const panel = document.getElementById("unified-extensions-panel");
  if (panel.state !== "open") {
    const panelShown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
    gUnifiedExtensions.openPanel();
    await within(panelShown, 10_000, "the extensions menu opening");
    atTaskEnd(async () => {
      if (panel.state !== "closed") {
        const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
        PanelMultiView.hidePopup(panel);
        await within(hidden, 10_000, "the extensions menu closing");
      }
    });
  }
  // A row with a browser action is its button's widget, which names the
  // extension on the button alone.
  const row = [...panel.querySelectorAll(".unified-extensions-item")].find(
    each =>
      each.checkVisibility() &&
      (each.getAttribute("extension-id") === ID ||
        each.querySelector(`[data-extensionid="${ID}"]`))
  );
  Assert.ok(row, "the extension has its row");
  const menu = document.getElementById("unified-extensions-context-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  if (onPageAction) {
    await clickOn(row.querySelector(".sval-page-action"), "the page action", {
      type: "contextmenu",
      button: 2,
    });
  } else {
    await clickOn(
      row.querySelector(".unified-extensions-item-menu-button"),
      "the row's menu button"
    );
  }
  await within(shown, 10_000, "the row's menu opening");
  atTaskEnd(async () => {
    if (menu.state !== "closed") {
      const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
      menu.hidePopup();
      await within(hidden, 10_000, "the row's menu closing");
    }
  });
  return menu;
}

/**
 * @param {Element} menu
 * @param {string} id An item's id, as the extension made it.
 * @returns {?Element} that item in the menu.
 */
function itemIn(menu, id) {
  return menu.querySelector(
    `#${CSS.escape(`${makeWidgetId(ID)}-menuitem-_${id}`)}`
  );
}

/** @returns {Promise<void>} once the extensions button shows the dot. */
function actionShown() {
  return within(
    TestUtils.waitForCondition(() =>
      document
        .getElementById("unified-extensions-button")
        .hasAttribute("sval-page-action")
    ),
    10_000,
    "the page action showing"
  );
}

add_task(async function a_rows_menu_offers_the_page_actions_item() {
  const extension = await loadExtension({
    items: [{ id: "on-page-action", contexts: ["page_action"] }],
  });
  await BrowserTestUtils.withNewTab("https://example.com/", async browser => {
    await actionShown();
    const tabId = ExtensionParent.apiManager.global.tabTracker.getId(
      gBrowser.getTabForBrowser(browser)
    );
    const menu = await openRowMenu();
    Assert.deepEqual(
      await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
      ["page_action", "all"],
      "the extension hears its page action's menu show"
    );
    const item = itemIn(menu, "on-page-action");
    Assert.ok(item, "the row's menu holds the extension's item");
    await chooseMenuItem(item, menu, "the extension's item");
    Assert.deepEqual(
      await within(
        extension.awaitMessage("clicked"),
        10_000,
        "menus.onClicked"
      ),
      { menuItemId: "on-page-action", tabId },
      "choosing it hands the extension the selected tab"
    );
    Assert.ok(!item.isConnected, "the item goes with the closed menu");
  });
});

add_task(async function a_page_without_the_action_offers_none() {
  await loadExtension({
    items: [{ id: "on-page-action", contexts: ["page_action"] }],
  });
  await BrowserTestUtils.withNewTab("https://example.org/", async () => {
    const menu = await openRowMenu();
    Assert.equal(
      itemIn(menu, "on-page-action"),
      null,
      "the row's menu holds no item for an action the page lacks"
    );
  });
});

add_task(async function an_item_for_pages_stays_out_of_the_rows_menu() {
  const extension = await loadExtension({
    items: [{ id: "on-page", contexts: ["page"] }],
  });
  await BrowserTestUtils.withNewTab("https://example.com/", async () => {
    await actionShown();
    const menu = await openRowMenu();
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown");
    Assert.equal(itemIn(menu, "on-page"), null, "the row's menu holds none");
  });
});

add_task(async function each_action_keeps_its_own_items() {
  const extension = await loadExtension({
    items: [
      { id: "on-browser-action", contexts: ["browser_action"] },
      { id: "on-page-action", contexts: ["page_action"] },
    ],
    browserAction: true,
  });
  await BrowserTestUtils.withNewTab("https://example.com/", async () => {
    await actionShown();
    let menu = await openRowMenu({ onPageAction: true });
    Assert.deepEqual(
      await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
      ["page_action", "all"],
      "a right-click on the page action is its menu"
    );
    Assert.ok(itemIn(menu, "on-page-action"), "holding its item");
    Assert.equal(
      itemIn(menu, "on-browser-action"),
      null,
      "and none of the browser action's"
    );
    const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
    menu.hidePopup();
    await within(hidden, 10_000, "the row's menu closing");

    menu = await openRowMenu();
    Assert.deepEqual(
      await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
      ["browser_action", "all"],
      "the row's menu button opens the browser action's menu"
    );
    Assert.ok(itemIn(menu, "on-browser-action"), "holding its item");
    Assert.equal(
      itemIn(menu, "on-page-action"),
      null,
      "and none of the page action's"
    );
  });
});
