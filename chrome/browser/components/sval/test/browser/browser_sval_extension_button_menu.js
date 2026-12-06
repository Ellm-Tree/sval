/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * An extension's button in the toolbar opens Sval's menu for it
 * (`SvalExtensionButtonMenu`): from a right-click or the keyboard, with the
 * extension's own items for its button, and Pin to Toolbar unpins it. A
 * button the toolbar sends to the extensions menu keeps its row's menu
 * there.
 */

/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  CustomizableUI:
    "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs",
  EXTENSION_BUTTON_MENU_ID:
    "moz-src:///browser/components/sval/SvalExtensionButtonMenu.sys.mjs",
});

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);

/**
 * Loads an extension with a button pinned to the toolbar and one item of
 * its own for that button, which reports what its menus events are given.
 * It is unloaded and its button's place forgotten when the task ends.
 *
 * @param {string} name What sets the extension apart, since CustomizableUI
 *   places an id it has seen where it last stood.
 * @returns {Promise<{extension: object, id: string, widgetId: string}>}
 */
async function pinnedExtension(name) {
  const id = `button-menu-${name}@sval.invalid`;
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: `Button menu ${name}`,
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: "navbar", default_title: name },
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
      browser.menus.create(
        { id: "own", title: "Own item", contexts: ["browser_action"] },
        () => browser.test.sendMessage("created")
      );
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  await within(extension.awaitMessage("created"), 10_000, "the item made");
  const widgetId = `${makeWidgetId(id)}-browser-action`;
  atTaskEnd(async () => {
    await extension.unload();
    // Firefox keeps a removed extension's placement for its return.
    CustomizableUI.removeWidgetFromArea(widgetId);
  });
  await within(
    TestUtils.waitForCondition(
      () => actionButtonOf(widgetId)?.checkVisibility(),
      "the extension's button is drawn"
    ),
    10_000,
    "the extension's button drawing"
  );
  await toolbarFitted(window);
  return { extension, id, widgetId };
}

/**
 * @param {string} widgetId
 * @returns {Element|null} the part of the button that runs its action.
 */
function actionButtonOf(widgetId) {
  return document
    .getElementById(widgetId)
    ?.querySelector(".unified-extensions-item-action-button");
}

/** @returns {Element} the menu of an extension's button. */
function buttonMenu() {
  return document.getElementById(EXTENSION_BUTTON_MENU_ID);
}

/**
 * Closes `menu` if it is open, and waits for it to hide.
 *
 * @param {Element} menu
 */
async function closeMenu(menu) {
  if (menu.state === "closed") {
    return;
  }
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, `${menu.id} hiding`);
}

add_task(async function an_extensions_own_item_shows_and_runs() {
  const { extension, id, widgetId } = await pinnedExtension("own");
  const menu = buttonMenu();
  atTaskEnd(() => closeMenu(menu));
  await rightClickOpens(actionButtonOf(widgetId), menu);
  Assert.deepEqual(
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
    ["browser_action", "all"],
    "the extension hears its button's menu show"
  );
  const item = menu.querySelector(
    `#${CSS.escape(`${makeWidgetId(id)}-menuitem-_own`)}`
  );
  Assert.ok(item, "the menu holds the extension's item");
  Assert.equal(
    menu.firstElementChild,
    item,
    "first, above Sval's items, as Firefox put it"
  );

  await chooseMenuItem(item, menu, "the extension's item");
  Assert.deepEqual(
    await within(extension.awaitMessage("clicked"), 10_000, "menus.onClicked"),
    {
      menuItemId: "own",
      tabId: ExtensionParent.apiManager.global.tabTracker.getId(
        gBrowser.selectedTab
      ),
    },
    "choosing it hands the extension the selected tab"
  );
  Assert.ok(!item.isConnected, "the item goes with the closed menu");
});

add_task(async function pin_to_toolbar_unpins_the_button() {
  const { extension, widgetId } = await pinnedExtension("unpin");
  const menu = buttonMenu();
  await rightClickOpens(actionButtonOf(widgetId), menu);
  await within(extension.awaitMessage("shown"), 10_000, "menus.onShown");
  const pin = menuItem({ popup: menu }, "pin");
  Assert.equal(pin.getAttribute("checked"), "true", "Pin to Toolbar is ticked");
  await chooseMenuItem(pin, menu, "Pin to Toolbar");
  Assert.equal(
    CustomizableUI.getPlacementOfWidget(widgetId)?.area,
    CustomizableUI.AREA_ADDONS,
    "the button goes to the extensions menu"
  );
});

add_task(async function the_keyboard_opens_the_menu_under_the_button() {
  const { extension, widgetId } = await pinnedExtension("keys");
  const menu = buttonMenu();
  const button = actionButtonOf(widgetId);
  for (const [key, options] of [
    ["KEY_F10", { shiftKey: true }],
    ["KEY_ContextMenu", {}],
  ]) {
    // Where the toolbar's arrow keys put the focus.
    ToolbarKeyboardNavigator._focusButton(button);
    const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
    await keyOn(button, key, "the extension's button", options);
    await within(shown, 10_000, `the menu showing on ${key}`);
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown");
    Assert.equal(menu.anchorNode, button, `${key} opens it under the button`);
    assertTidySeparators(menu, `the menu from ${key}`);
    await closeMenu(menu);
  }
});

add_task(async function an_overflowed_button_keeps_its_rows_menu() {
  const width = window.outerWidth;
  const { extension, id, widgetId } = await pinnedExtension("overflow");
  atTaskEnd(async () => {
    window.resizeTo(width, window.outerHeight);
    await windowStill(window);
    await toolbarFitted(window);
  });
  const node = document.getElementById(widgetId);
  window.resizeTo(500, window.outerHeight);
  await windowStill(window);
  await toolbarFitted(window);
  await TestUtils.waitForCondition(
    () => node.getAttribute("overflowedItem") === "true",
    "the narrow window sending the button to the extensions menu"
  );
  Assert.ok(
    !document.getElementById("nav-bar").contains(node),
    "the button leaves the toolbar"
  );

  const panel = document.getElementById("unified-extensions-panel");
  const panelShown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  gUnifiedExtensions.togglePanel();
  await within(panelShown, 10_000, "the extensions menu opening");
  atTaskEnd(() => closeMenu(panel));
  const row = [...panel.querySelectorAll(".unified-extensions-item")].find(
    each =>
      each.checkVisibility() &&
      (each.getAttribute("extension-id") === id ||
        each.querySelector(`[data-extensionid="${id}"]`))
  );
  Assert.ok(row, "the extensions menu shows the button's row");
  const rowsMenu = document.getElementById("unified-extensions-context-menu");
  atTaskEnd(() => closeMenu(rowsMenu));
  await rightClickOpens(
    row.querySelector(".unified-extensions-item-action-button") ?? row,
    rowsMenu
  );
  Assert.equal(buttonMenu().state, "closed", "the button's menu stays shut");
  Assert.deepEqual(
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
    ["browser_action", "all"],
    "the row's menu holds the extension's items for its button"
  );
});
