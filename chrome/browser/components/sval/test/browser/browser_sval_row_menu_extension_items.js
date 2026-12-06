/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * An extension's items for a tab, the menus API's `tab` context, show in a
 * tab row's menu in the Workspace panel, and choosing one hands the
 * extension that row's tab.
 */

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);

const EXTENSION_ID = "row-menu@sval.invalid";

/**
 * Loads an extension that adds one item for a tab and reports what its
 * menus events are given.
 *
 * @returns {Promise<object>} the started extension.
 */
async function tabItemExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: EXTENSION_ID } },
      permissions: ["menus", "tabs"],
    },
    background() {
      const { browser } = this;
      browser.menus.onShown.addListener((info, tab) => {
        browser.test.sendMessage("shown", {
          contexts: info.contexts,
          tabId: tab.id,
        });
      });
      browser.menus.onClicked.addListener((info, tab) => {
        browser.test.sendMessage("clicked", {
          menuItemId: info.menuItemId,
          pageUrl: info.pageUrl,
          tabId: tab.id,
        });
      });
      browser.menus.create(
        { id: "on-tab", title: "Tab item", contexts: ["tab"] },
        () => browser.test.sendMessage("created")
      );
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  await within(extension.awaitMessage("created"), 10_000, "the item made");
  return extension;
}

add_task(async function a_tab_rows_menu_offers_an_extensions_tab_item() {
  const extension = await tabItemExtension();
  const rowTab = await openPage(PAGE);
  // The row's tab is in the background, so the tab the extension is handed
  // is the row's and never the selected one.
  await openPage(PAGE2);
  await within(SvalPanel.observer.settled(), 10_000, "the tabs' rows");
  const row = SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(rowTab));
  const tabId = ExtensionParent.apiManager.global.tabTracker.getId(rowTab);

  const menu = SvalPanel._els.contextMenu;
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(row, "the tab's row", { type: "contextmenu", button: 2 });
  await within(shown, 10_000, "the row menu showing");
  Assert.deepEqual(
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
    { contexts: ["tab"], tabId },
    "the extension hears the menu show for the row's tab"
  );
  const item = menu.querySelector(
    `#${CSS.escape(`${makeWidgetId(EXTENSION_ID)}-menuitem-_on-tab`)}`
  );
  Assert.ok(item, "the row menu holds the extension's item");

  await chooseMenuItem(item, menu, "the extension's item");
  Assert.deepEqual(
    await within(extension.awaitMessage("clicked"), 10_000, "menus.onClicked"),
    { menuItemId: "on-tab", pageUrl: PAGE, tabId },
    "choosing it hands the extension the row's tab"
  );
  Assert.ok(!item.isConnected, "the item goes with the closed menu");
});

add_task(async function a_groups_menu_offers_no_tab_item() {
  await tabItemExtension();
  await within(SvalPanel.started, 10_000, "the panel's startup");
  const { engine } = SvalPanel;
  const group = await engine.mutate({
    kind: "addGroup",
    parent: SvalPanel._workspace.id,
    name: "Reading",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    await engine.mutate({ kind: "remove", id: group });
    await SvalPanel.refresh();
  });
  await within(SvalPanel.refresh(), 10_000, "the panel drawing the group");
  const row = await within(
    TestUtils.waitForCondition(
      () => SvalPanel._rowElementFor(group),
      "the group's row"
    ),
    10_000,
    "the group's row drawing"
  );

  const menu = SvalPanel._els.contextMenu;
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(row, "the group's row", { type: "contextmenu", button: 2 });
  await within(shown, 10_000, "the row menu showing");
  Assert.ok(
    !menu.querySelector(`[id^="${makeWidgetId(EXTENSION_ID)}-menuitem-"]`),
    "a group's menu holds no item for a tab"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the row menu hiding");
});
