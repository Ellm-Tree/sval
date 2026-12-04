/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * An extension asks where its button goes first (`default_area`). Sval draws
 * no tab strip and no bookmarks toolbar, so a button asked for either shows
 * in the header with the other pinned buttons, and a button asked for the
 * extensions menu stays in the menu.
 */

/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  CustomizableUI:
    "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs",
});

/**
 * Loads an extension whose button asks for `area`, unloaded and its place
 * forgotten when the task ends.
 *
 * @param {string} area A `browser_action.default_area`.
 * @param {string} [name] What sets the extension apart, since
 *   CustomizableUI places an id it has seen where it last stood.
 * @returns {Promise<string>} The button's widget id.
 */
async function loadExtensionAskingFor(area, name = area) {
  const id = `area-${name}@sval.invalid`;
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: `Button in ${area}`,
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: area, default_title: area },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  const widgetId = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID(id)
  ).widget.id;
  atTaskEnd(async () => {
    // CustomizableUI keeps a button's place by its widget id after the
    // extension goes.
    CustomizableUI.removeWidgetFromArea(widgetId);
    await extension.unload();
  });
  return widgetId;
}

/**
 * Whether the user can see `widgetId`'s button in `win`'s header.
 *
 * @param {Window} win
 * @param {string} widgetId
 * @returns {boolean}
 */
function shownInHeader(win, widgetId) {
  const node = CustomizableUI.getWidget(widgetId)?.forWindow(win)?.node;
  return (
    !!node &&
    inHeader(win, node) &&
    BrowserTestUtils.isVisible(node) &&
    node.getBoundingClientRect().width > 0
  );
}

for (const area of ["tabstrip", "personaltoolbar", "navbar"]) {
  add_task(async function a_button_asked_for_a_toolbar_shows_in_the_header() {
    const widgetId = await loadExtensionAskingFor(area);
    await TestUtils.waitForCondition(
      () => shownInHeader(window, widgetId),
      `the button asked for ${area} shows in the header`
    );
    Assert.notEqual(
      CustomizableUI.getPlacementOfWidget(widgetId)?.area,
      CustomizableUI.AREA_ADDONS,
      "pinned, as the extensions menu says"
    );
  });
}

add_task(async function a_button_asked_for_the_menu_stays_in_the_menu() {
  const widgetId = await loadExtensionAskingFor("menupanel");
  Assert.equal(
    CustomizableUI.getPlacementOfWidget(widgetId)?.area,
    CustomizableUI.AREA_ADDONS,
    "the button is in the extensions menu"
  );
  Assert.ok(!shownInHeader(window, widgetId), "and not in the header");
});

add_task(async function a_pinned_buttons_menu_names_its_items() {
  const widgetId = await loadExtensionAskingFor("navbar", "menu-words");
  await TestUtils.waitForCondition(
    () => shownInHeader(window, widgetId),
    "the pinned button showing"
  );
  const node = CustomizableUI.getWidget(widgetId).forWindow(window).node;
  const menu = document.getElementById("toolbar-context-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  EventUtils.synthesizeMouseAtCenter(node, { type: "contextmenu", button: 2 });
  await within(shown, 10_000, "the button's menu opening");
  atTaskEnd(async () => {
    const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
    menu.hidePopup();
    await within(hidden, 10_000, "the menu closing");
  });
  const items = [...menu.querySelectorAll(":scope > menuitem")].filter(item =>
    item.checkVisibility()
  );
  await translated(...items);
  Assert.deepEqual(
    items.map(item => item.id),
    [
      "toolbar-context-manage-extension",
      "toolbar-context-remove-extension",
      "toolbar-context-pin-to-toolbar",
    ],
    "the menu offers Manage, Remove and Pin"
  );
  for (const item of items) {
    Assert.ok(item.getAttribute("label")?.trim(), `${item.id} shows its words`);
  }
});

/**
 * The rows of the extensions menu, by extension id.
 *
 * @param {Window} win
 * @returns {Promise<string[]>}
 */
async function menuRows(win) {
  const panel = win.document.getElementById("unified-extensions-panel");
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  win.gUnifiedExtensions.togglePanel();
  await within(shown, 10_000, "the extensions menu opening");
  const rows = [
    ...panel.querySelectorAll(".unified-extensions-item[extension-id]"),
  ]
    .filter(row => row.checkVisibility())
    .map(row => row.getAttribute("extension-id"));
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(hidden, 10_000, "the extensions menu closing");
  return rows;
}

add_task(async function a_pinned_button_comes_back_as_the_window_widens() {
  // A window narrowed until the pinned button goes to the extensions menu
  // and widened again shows the button in the header and one row for it
  // in the menu.
  const width = window.outerWidth;
  const widgetId = await loadExtensionAskingFor("navbar", "come-back");
  const extensionId = "area-come-back@sval.invalid";
  atTaskEnd(async () => {
    window.resizeTo(width, window.outerHeight);
    await windowStill(window);
    await toolbarFitted(window);
  });
  await TestUtils.waitForCondition(
    () => shownInHeader(window, widgetId),
    "the pinned button showing"
  );
  const node = CustomizableUI.getWidget(widgetId).forWindow(window).node;
  for (const to of [500, 1400]) {
    window.resizeTo(to, window.outerHeight);
    await windowStill(window);
    await toolbarFitted(window);
    if (to === 500) {
      await TestUtils.waitForCondition(
        () => node.getAttribute("overflowedItem") === "true",
        "the narrow window sending the button to the extensions menu"
      );
      Assert.deepEqual(
        (await menuRows(window)).filter(id => id === extensionId),
        [extensionId],
        "where the menu lists it once"
      );
    }
  }
  await TestUtils.waitForCondition(
    () => shownInHeader(window, widgetId),
    "the button back in the header"
  );
  Assert.deepEqual(
    (await menuRows(window)).filter(id => id === extensionId),
    [extensionId],
    "the extensions menu lists it once"
  );
});
