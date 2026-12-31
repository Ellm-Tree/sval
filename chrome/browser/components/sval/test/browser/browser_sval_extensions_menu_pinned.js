/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The toolbar's extensions menu lists every extension, a pinned one too, in
 * one list by name that a pin leaves in place, and a pinned one unpins from
 * its row's menu (`SvalExtensionsMenu`, extensions-menu-lists-pinned.patch).
 */

const ID = "pinned@sval.invalid";

async function loadExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Pinned test extension",
      browser_specific_settings: { gecko: { id: ID } },
      browser_action: { default_area: "menupanel" },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  // CustomizableUI keeps a button's place by its widget id after the
  // extension goes, so each task starts unpinned and ends unpinned.
  gUnifiedExtensions.pinToToolbar(widgetIdOf(), false);
  atTaskEnd(async () => {
    gUnifiedExtensions.pinToToolbar(widgetIdOf(), false);
    await extension.unload();
  });
  return extension;
}

function widgetIdOf() {
  return gUnifiedExtensions.browserActionFor(WebExtensionPolicy.getByID(ID))
    .widget.id;
}

async function openMenu() {
  const panel = document.getElementById("unified-extensions-panel");
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  gUnifiedExtensions.openPanel();
  await within(shown, 10_000, "the extensions menu opening");
  atTaskEnd(async () => {
    if (panel.state !== "closed") {
      await closeMenu(panel);
    }
  });
  return panel;
}

async function closeMenu(panel) {
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  PanelMultiView.hidePopup(panel);
  await within(hidden, 10_000, "the extensions menu closing");
}

/**
 * Closes the popup an extension's row opened. The extensions menu can't open
 * while the popup is up. The popup's page can load before its panel shows,
 * since a press on the row preloads it.
 */
async function closeExtensionPopup() {
  const popup = () => document.getElementById("customizationui-widget-panel");
  await TestUtils.waitForCondition(
    () => popup()?.state === "open",
    "the extension's popup shows"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(popup(), "hidden");
  popup().hidePopup();
  await within(hidden, 10_000, "the extension's popup closing");
}

/**
 * @param {Element} panel
 * @returns {Element[]} The rows the menu shows, which leave out the buttons
 *   it holds out of sight.
 */
function shownRows(panel) {
  return [...panel.querySelectorAll(".unified-extensions-item")].filter(
    row => !row.closest("#unified-extensions-area, #overflowed-extensions-list")
  );
}

/**
 * The extension's rows the menu shows.
 *
 * @param {Element} panel
 * @returns {Element[]}
 */
function rowsOf(panel) {
  const widgetId = widgetIdOf();
  return shownRows(panel).filter(
    row =>
      row.id === widgetId ||
      row.dataset.widgetId === widgetId ||
      row.getAttribute("extension-id") === ID
  );
}

/**
 * @param {Element} panel
 * @returns {string[]} The names of the extensions the menu shows, in its
 *   order.
 */
function shownNames(panel) {
  return shownRows(panel).map(
    row => row.querySelector(".unified-extensions-item-name")?.textContent ?? ""
  );
}

add_task(async function test_pinned_listed() {
  await loadExtension();
  gUnifiedExtensions.pinToToolbar(widgetIdOf(), true);
  const panel = await openMenu();
  const rows = rowsOf(panel);
  Assert.equal(rows.length, 1, "the pinned extension has one row");
  Assert.equal(rows[0].dataset.widgetId, widgetIdOf(), "naming its button");
  Assert.ok(
    panel.querySelector("#unified-extensions-empty-state").hidden,
    "the menu is not empty"
  );
});

add_task(async function test_unpin_from_menu() {
  await loadExtension();
  const widgetId = widgetIdOf();
  gUnifiedExtensions.pinToToolbar(widgetId, true);
  const panel = await openMenu();
  const button = rowsOf(panel)[0].querySelector(
    ".unified-extensions-item-menu-button"
  );
  const menu = document.getElementById("unified-extensions-context-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(button, "the button");
  await within(shown, 10_000, "the row's menu opening");
  const pin = menu.querySelector(
    ".unified-extensions-context-menu-pin-to-toolbar"
  );
  Assert.ok(!pin.hidden, "Pin to Toolbar shows");
  Assert.ok(pin.hasAttribute("checked"), "checked, as it is pinned");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.activateItem(pin);
  await within(hidden, 10_000, "the row's menu closing");
  await TestUtils.waitForCondition(
    () =>
      CustomizableUI.getPlacementOfWidget(widgetId)?.area ===
      CustomizableUI.AREA_ADDONS,
    "the extension is unpinned"
  );
  if (panel.state !== "closed") {
    await closeMenu(panel);
  }
  await openMenu();
  Assert.equal(rowsOf(panel).length, 1, "and still listed once");
});

add_task(async function test_unpinned_listed_once() {
  await loadExtension();
  const panel = await openMenu();
  Assert.equal(rowsOf(panel).length, 1, "an unpinned extension has one row");
});

add_task(async function test_button_opens_menu_with_every_extension_pinned() {
  await loadExtension();
  gUnifiedExtensions.pinToToolbar(widgetIdOf(), true);
  // The harness's own extensions sit in the menu; a profile whose one
  // extension is pinned has none there.
  const { getActivePolicies } = gUnifiedExtensions;
  gUnifiedExtensions.getActivePolicies = (...args) =>
    getActivePolicies
      .apply(gUnifiedExtensions, args)
      .filter(policy => policy.id === ID);
  atTaskEnd(() => {
    gUnifiedExtensions.getActivePolicies = getActivePolicies;
  });
  Assert.ok(
    !gUnifiedExtensions.hasExtensionsInPanel(),
    "every extension is pinned"
  );
  const panel = document.getElementById("unified-extensions-panel");
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  const tabs = gBrowser.tabs.length;
  EventUtils.synthesizeMouseAtCenter(gUnifiedExtensions.button, {
    type: "mousedown",
  });
  await within(shown, 10_000, "the extensions menu opening");
  atTaskEnd(() => closeMenu(panel));
  Assert.equal(gBrowser.tabs.length, tabs, "no Settings tab opens");
  Assert.equal(rowsOf(panel).length, 1, "and the pinned extension is listed");
});

add_task(async function test_pinned_row_opens_its_popup() {
  const id = "pinned-popup@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Pinned popup test extension",
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: "navbar", default_popup: "popup.html" },
    },
    files: {
      "popup.html": `<!DOCTYPE html><meta charset="utf-8"><script src="popup.js"></script>`,
      "popup.js": () => {
        // eslint-disable-next-line no-undef -- the extension page's API
        browser.test.sendMessage("popup-opened");
      },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  const widgetId = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID(id)
  ).widget.id;
  atTaskEnd(async () => {
    gUnifiedExtensions.pinToToolbar(widgetId, false);
    await extension.unload();
  });
  const panel = await openMenu();
  const row = panel.querySelector(`[data-widget-id="${widgetId}"]`);
  const action = row.querySelector(".unified-extensions-item-action-button");
  Assert.ok(!action.disabled, "the pinned extension's row can be clicked");
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  action.doCommand();
  await within(hidden, 10_000, "the extensions menu closing");
  await within(
    extension.awaitMessage("popup-opened"),
    10_000,
    "the extension's popup opening"
  );
  await closeExtensionPopup();
});

add_task(async function test_pin_button_pins_and_unpins() {
  await loadExtension();
  const panel = await openMenu();
  const pinOf = () => rowsOf(panel)[0]?.querySelector(".sval-pin-button");
  // The menu's stem grows from the pill the extensions button stands alone
  // in, and from the button's circle once a pinned button shares the pill.
  const button = document.getElementById("unified-extensions-button");
  const face = () => document.querySelector("[sval-stem-anchor]");
  Assert.equal(rowsOf(panel).length, 1, "the extension has one row");
  Assert.equal(pinOf().getAttribute("aria-pressed"), "false", "unpinned");
  Assert.ok(
    face()?.contains(button),
    "the menu grows from the pill the button stands alone in"
  );
  pinOf().click();
  await TestUtils.waitForCondition(
    () =>
      CustomizableUI.getPlacementOfWidget(widgetIdOf())?.area ===
      CustomizableUI.AREA_NAVBAR,
    "the extension pinned to the toolbar"
  );
  await TestUtils.waitForCondition(
    () => pinOf()?.getAttribute("aria-pressed") === "true",
    "its row in the menu showing it pinned"
  );
  Assert.equal(rowsOf(panel).length, 1, "with one row still");
  Assert.ok(
    face() !== button && button.contains(face()),
    "the open menu grows from the button's circle in the shared pill"
  );
  Assert.ok(
    !document
      .getElementById(widgetIdOf())
      .querySelector(".sval-pin-button")
      ?.checkVisibility(),
    "the toolbar button shows no pin"
  );
  pinOf().click();
  await TestUtils.waitForCondition(
    () =>
      CustomizableUI.getPlacementOfWidget(widgetIdOf())?.area ===
      CustomizableUI.AREA_ADDONS,
    "the extension unpinned"
  );
  await TestUtils.waitForCondition(
    () => pinOf()?.getAttribute("aria-pressed") === "false",
    "its row showing it unpinned"
  );
  Assert.ok(
    face()?.contains(button),
    "and from the pill it stands alone in again"
  );
});

add_task(async function test_row_menu_button_is_more() {
  await loadExtension();
  const panel = await openMenu();
  const button = rowsOf(panel)[0].querySelector(
    ".unified-extensions-item-menu-button"
  );
  Assert.ok(
    getComputedStyle(button).listStyleImage.includes("icons/more.svg"),
    "the row's menu button shows the more icon"
  );
});

add_task(async function test_menu_button_hover_keeps_message() {
  await loadExtension();
  const panel = await openMenu();
  const row = rowsOf(panel)[0];
  const deck = row.querySelector(".unified-extensions-item-message-deck");
  const button = row.querySelector(".unified-extensions-item-menu-button");
  const before = deck.selectedIndex;
  button.dispatchEvent(new MouseEvent("mouseover", { bubbles: true }));
  button.focus();
  Assert.equal(
    deck.selectedIndex,
    before,
    "the row keeps its message while its menu button is hovered or focused"
  );
  const action = row.querySelector(".unified-extensions-item-action-button");
  action.dispatchEvent(new MouseEvent("mouseover", { bubbles: true }));
  action.focus();
  Assert.equal(
    deck.selectedIndex,
    before,
    "and while the extension's own button is hovered or focused"
  );
});

add_task(async function a_rows_menu_button_is_a_circle_as_its_pin_is() {
  await loadExtension();
  const panel = await openMenu();
  const row = rowsOf(panel)[0];
  const menuButton = row.querySelector(".unified-extensions-item-menu-button");
  const pin = row.querySelector(".sval-pin-button");
  const box = menuButton.getBoundingClientRect();
  const pinBox = pin.getBoundingClientRect();
  Assert.deepEqual(
    [Math.round(box.width), Math.round(box.height)],
    [Math.round(pinBox.width), Math.round(pinBox.height)],
    "the menu button is the pin's size"
  );
  Assert.greaterOrEqual(
    parseFloat(getComputedStyle(menuButton).borderTopLeftRadius),
    box.height / 2,
    "and as round"
  );
  // Its hover and pressed fills are drawn on its icon.
  const icon = menuButton.querySelector(".toolbarbutton-icon");
  const iconBox = icon.getBoundingClientRect();
  Assert.deepEqual(
    [Math.round(iconBox.width), Math.round(iconBox.height)],
    [Math.round(box.width), Math.round(box.height)],
    "its icon, which carries the hover fill, is the whole button"
  );
  Assert.greaterOrEqual(
    parseFloat(getComputedStyle(icon).borderTopLeftRadius),
    iconBox.height / 2,
    "and as round"
  );
});

add_task(async function test_a_pin_keeps_the_order_by_name() {
  await loadExtension();
  const other = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Another pinned test extension",
      browser_specific_settings: { gecko: { id: "other@sval.invalid" } },
      browser_action: { default_area: "menupanel" },
    },
    useAddonManager: "temporary",
  });
  await other.startup();
  const otherWidget = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID("other@sval.invalid")
  ).widget.id;
  atTaskEnd(async () => {
    gUnifiedExtensions.pinToToolbar(otherWidget, false);
    await other.unload();
  });
  const panel = await openMenu();
  const before = shownNames(panel);
  Assert.ok(
    before.includes("Pinned test extension") &&
      before.includes("Another pinned test extension"),
    "the menu shows both"
  );
  Assert.deepEqual(
    before,
    [...before].sort((a, b) => a.localeCompare(b)),
    "by name"
  );
  rowsOf(panel)[0].querySelector(".sval-pin-button").click();
  await TestUtils.waitForCondition(
    () =>
      rowsOf(panel)[0]
        ?.querySelector(".sval-pin-button")
        ?.getAttribute("aria-pressed") === "true",
    "its row showing it pinned"
  );
  Assert.deepEqual(shownNames(panel), before, "the pin moves no row");
});

add_task(async function test_unpinned_row_opens_its_popup() {
  const id = "unpinned-popup@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Unpinned popup test extension",
      browser_specific_settings: { gecko: { id } },
      browser_action: {
        default_area: "menupanel",
        default_popup: "popup.html",
      },
    },
    files: {
      "popup.html": `<!DOCTYPE html><meta charset="utf-8"><script src="popup.js"></script>`,
      "popup.js": () => {
        // eslint-disable-next-line no-undef -- the extension page's API
        browser.test.sendMessage("popup-opened");
      },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  const widgetId = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID(id)
  ).widget.id;
  atTaskEnd(() => extension.unload());
  const panel = await openMenu();
  const row = panel.querySelector(`[data-widget-id="${widgetId}"]`);
  Assert.ok(
    shownRows(panel).includes(row),
    "the unpinned extension's row shows"
  );
  await clickOn(
    row.querySelector(".unified-extensions-item-action-button"),
    "the row"
  );
  await within(
    extension.awaitMessage("popup-opened"),
    10_000,
    "the extension's popup opening"
  );
  await closeExtensionPopup();
});

add_task(async function test_row_shows_what_the_button_shows() {
  const id = "row-state@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Row state test extension",
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: "menupanel" },
    },
    background() {
      /* eslint-disable no-undef -- the extension page's API */
      browser.test.onMessage.addListener(async kind => {
        if (kind === "badge") {
          await browser.browserAction.setBadgeText({ text: "3" });
        } else {
          await browser.browserAction.disable();
        }
        browser.test.sendMessage("done");
      });
      /* eslint-enable no-undef */
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  const panel = await openMenu();
  const row = panel.querySelector(
    `.unified-extensions-list > [extension-id="${id}"]`
  );
  const button = row.querySelector(".unified-extensions-item-action-button");
  Assert.ok(!button.disabled, "the row's button works");
  Assert.ok(!row.querySelector(".sval-extension-badge"), "with no badge");

  extension.sendMessage("badge");
  await within(extension.awaitMessage("done"), 10_000, "the badge set");
  await TestUtils.waitForCondition(
    () => row.querySelector(".sval-extension-badge")?.textContent === "3",
    "the row showing the badge"
  );
  // The badge sits on the icon's top corner, wherever the row's height puts
  // the icon.
  const badge = row
    .querySelector(".sval-extension-badge")
    .getBoundingClientRect();
  const icon = row
    .querySelector(".unified-extensions-item-icon")
    .getBoundingClientRect();
  Assert.ok(
    badge.bottom > icon.top && badge.top < icon.top + icon.height / 2,
    "the badge on the icon's top half"
  );
  extension.sendMessage("disable");
  await within(extension.awaitMessage("done"), 10_000, "the button turned off");
  await TestUtils.waitForCondition(
    () => button.disabled,
    "the row's button turned off with it"
  );
});

add_task(async function test_row_shows_the_actions_icon() {
  const id = "row-icon@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Row icon test extension",
      browser_specific_settings: { gecko: { id } },
      icons: { 32: "addon.png" },
      browser_action: { default_area: "menupanel", default_icon: "action.png" },
    },
    files: { "addon.png": "", "action.png": "" },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  const panel = await openMenu();
  const icon = panel.querySelector(
    `.unified-extensions-list > [extension-id="${id}"] .unified-extensions-item-icon`
  );
  // A row draws its add-on's own icon once the add-on is read.
  await within(AddonManager.getAddonByID(id), 10_000, "the add-on read");
  Assert.ok(
    icon.getAttribute("src").endsWith("action.png"),
    "the row shows the action's icon"
  );
});
