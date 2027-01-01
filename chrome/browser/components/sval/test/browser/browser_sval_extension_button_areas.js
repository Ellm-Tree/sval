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
  EXTENSION_BUTTON_MENU_ID:
    "moz-src:///browser/components/sval/SvalExtensionButtonMenu.sys.mjs",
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
  const menu = document.getElementById(EXTENSION_BUTTON_MENU_ID);
  await rightClickOpens(node, menu);
  atTaskEnd(async () => {
    const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
    menu.hidePopup();
    await within(hidden, 10_000, "the menu closing");
  });
  const items = [...menu.querySelectorAll(":scope > menuitem")].filter(item =>
    item.checkVisibility()
  );
  Assert.deepEqual(
    items.map(item => item.dataset.svalMenuId),
    ["manage", "disable", "remove", "pin"],
    "the menu offers Manage, Disable, Remove and Pin"
  );
  for (const item of items) {
    Assert.ok(
      item.getAttribute("label")?.trim(),
      `${item.dataset.svalMenuId} shows its words`
    );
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

add_task(async function an_old_layout_keeps_pinned_buttons_in_new_windows() {
  // A saved layout may place Back in the navigation toolbar, and Sval's
  // header holds it outside every toolbar.
  const widgetId = await loadExtensionAskingFor("navbar", "old-layout");
  const placements = CustomizableUI.getTestOnlyInternalProp("gPlacements").get(
    CustomizableUI.AREA_NAVBAR
  );
  placements.splice(placements.indexOf(widgetId), 0, "back-button");
  atTaskEnd(() => placements.splice(placements.indexOf("back-button"), 1));
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "the new window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the new window closing")
  );
  await TestUtils.waitForCondition(
    () => shownInHeader(win, widgetId),
    "the pinned button showing in the new window"
  );
  Assert.ok(
    inHeader(win, win.document.getElementById("back-button")),
    "and Back where the header puts it"
  );
});

add_task(async function buttons_look_the_same_when_the_window_loses_focus() {
  const widgetId = await loadExtensionAskingFor("navbar", "inactive");
  await TestUtils.waitForCondition(
    () => shownInHeader(window, widgetId),
    "the pinned button showing"
  );
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "another window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "that window closing")
  );
  await within(SimpleTest.promiseFocus(win), 10_000, "that window's focus");
  await TestUtils.waitForCondition(
    () => document.documentElement.matches(":-moz-window-inactive"),
    "the first window losing the focus"
  );
  for (const button of [
    CustomizableUI.getWidget(widgetId).forWindow(window).node,
    document.getElementById("unified-extensions-button"),
  ]) {
    for (let el = button; el; el = el.parentElement) {
      Assert.equal(
        getComputedStyle(el).opacity,
        "1",
        `${button.id} is not faded by ${el.id || el.localName}`
      );
    }
  }
});
