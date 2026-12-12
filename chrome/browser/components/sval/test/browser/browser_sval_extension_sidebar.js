/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * An extension's sidebar stays shut when the extension installs
 * (extension-sidebar-not-at-install.patch), and the extension's menus
 * offer View in Sidebar, which shows the sidebar and is ticked while it
 * shows (`SvalExtensionsMenu.sidebarItem`): the menu of its button in the
 * toolbar, and the menu of its row in the extensions menu.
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
const { sinon } = ChromeUtils.importESModule(
  "resource://testing-common/Sinon.sys.mjs"
);

/**
 * Installs an extension with a button pinned to the toolbar, and a
 * sidebar when `sidebar` is set, whose page reports each load. It is
 * unloaded and its button's place forgotten when the task ends.
 *
 * @param {string} name What sets the extension apart, since CustomizableUI
 *   places an id it has seen where it last stood.
 * @param {{sidebar: boolean}} options
 * @returns {Promise<{extension: object, id: string, widgetId: string,
 *   sidebarId: string}>}
 */
async function installExtension(name, { sidebar }) {
  const id = `sidebar-${name}@sval.invalid`;
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: `Sidebar ${name}`,
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: "navbar", default_title: name },
      ...(sidebar ? { sidebar_action: { default_panel: "sidebar.html" } } : {}),
    },
    files: {
      "sidebar.html":
        '<!DOCTYPE html><meta charset="utf-8"><script src="sidebar.js"></script>',
      "sidebar.js": function () {
        window.onload = () => this.browser.test.sendMessage("sidebar");
      },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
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
  return {
    extension,
    id,
    widgetId,
    sidebarId: `${makeWidgetId(id)}-sidebar-action`,
  };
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

/** @returns {Element} the menu of a row in the extensions menu. */
function rowMenu() {
  return document.getElementById("unified-extensions-context-menu");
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
  if (menu.localName === "panel") {
    PanelMultiView.hidePopup(menu);
  } else {
    menu.hidePopup();
  }
  await within(hidden, 10_000, `${menu.id} hiding`);
}

/**
 * Opens the menu of the extension `widgetId`'s button.
 *
 * @param {string} widgetId
 * @returns {Promise<Element>} the View in Sidebar item, in the open menu.
 */
async function openButtonMenu(widgetId) {
  const menu = buttonMenu();
  atTaskEnd(() => closeMenu(menu));
  await rightClickOpens(actionButtonOf(widgetId), menu);
  return menu.querySelector('[data-sval-menu-id="sidebar"]');
}

/**
 * Opens the extensions menu, then the menu of extension `id`'s row.
 *
 * @param {string} id
 * @returns {Promise<Element>} the View in Sidebar item, in the open menu.
 */
async function openRowMenu(id) {
  const panel = document.getElementById("unified-extensions-panel");
  const panelShown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  gUnifiedExtensions.openPanel();
  await within(panelShown, 10_000, "the extensions menu opening");
  atTaskEnd(() => closeMenu(panel));
  const row = [
    ...panel.querySelectorAll(
      ".unified-extensions-list > .unified-extensions-item"
    ),
  ].find(each => each.getAttribute("extension-id") === id);
  Assert.ok(row, "the extensions menu shows the extension's row");
  const menu = rowMenu();
  atTaskEnd(() => closeMenu(menu));
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(
    row.querySelector(".unified-extensions-item-menu-button"),
    "the row's menu button"
  );
  await within(shown, 10_000, "the row's menu opening");
  assertTidySeparators(menu, "the row's menu");
  return menu.querySelector(":scope > .sval-extension-sidebar");
}

/**
 * Waits for the sidebar `sidebarId` to show, or for no sidebar to show.
 *
 * @param {?string} sidebarId
 */
async function sidebarShowing(sidebarId) {
  await within(
    TestUtils.waitForCondition(
      () =>
        sidebarId
          ? window.SvalSidebar.currentID === sidebarId
          : !window.SvalSidebar.isOpen,
      sidebarId ? "the extension's sidebar showing" : "the sidebar closing"
    ),
    10_000,
    sidebarId ? "the extension's sidebar showing" : "the sidebar closing"
  );
}

add_task(async function a_sidebar_stays_shut_at_install() {
  Assert.ok(!window.SvalSidebar.isOpen, "no sidebar shows to start with");
  const show = sinon.spy(window.SvalSidebar, "show");
  atTaskEnd(() => show.restore());
  const { sidebarId } = await installExtension("install", { sidebar: true });
  Assert.ok(
    window.SvalSidebar.sidebars.has(sidebarId),
    "the extension's sidebar is there to open"
  );
  Assert.ok(show.notCalled, "installing the extension opens no sidebar");
  Assert.ok(!window.SvalSidebar.isOpen, "and no sidebar shows");
});

add_task(async function no_sidebar_no_item() {
  const { id, widgetId } = await installExtension("none", { sidebar: false });
  const fromButton = await openButtonMenu(widgetId);
  Assert.ok(fromButton.hidden, "the button's menu leaves the item out");
  await closeMenu(buttonMenu());
  const fromRow = await openRowMenu(id);
  Assert.ok(fromRow.hidden, "the row's menu leaves the item out");
});

add_task(async function the_buttons_menu_shows_and_closes_the_sidebar() {
  const { extension, widgetId, sidebarId } = await installExtension("button", {
    sidebar: true,
  });
  atTaskEnd(() => window.SvalSidebar.hide());
  let item = await openButtonMenu(widgetId);
  Assert.ok(!item.hidden, "the button's menu offers View in Sidebar");
  Assert.ok(
    !item.hasAttribute("checked"),
    "unticked while the sidebar is shut"
  );
  await chooseMenuItem(item, buttonMenu(), "View in Sidebar");
  await sidebarShowing(sidebarId);
  await within(extension.awaitMessage("sidebar"), 10_000, "its page loading");

  item = await openButtonMenu(widgetId);
  Assert.equal(item.getAttribute("checked"), "true", "ticked while it shows");
  await chooseMenuItem(item, buttonMenu(), "View in Sidebar, ticked");
  await sidebarShowing(null);
});

add_task(async function the_rows_menu_shows_and_closes_the_sidebar() {
  const { extension, id, sidebarId } = await installExtension("row", {
    sidebar: true,
  });
  atTaskEnd(() => window.SvalSidebar.hide());
  let item = await openRowMenu(id);
  Assert.ok(!item.hidden, "the row's menu offers View in Sidebar");
  Assert.ok(
    !item.hasAttribute("checked"),
    "unticked while the sidebar is shut"
  );
  await chooseMenuItem(item, rowMenu(), "View in Sidebar");
  await sidebarShowing(sidebarId);
  await within(extension.awaitMessage("sidebar"), 10_000, "its page loading");

  await closeMenu(document.getElementById("unified-extensions-panel"));
  item = await openRowMenu(id);
  Assert.ok(item.hasAttribute("checked"), "ticked while it shows");
  await chooseMenuItem(item, rowMenu(), "View in Sidebar, ticked");
  await sidebarShowing(null);
});
