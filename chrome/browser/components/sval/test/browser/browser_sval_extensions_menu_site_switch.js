/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* globals browser */

/**
 * Each extension's row in the toolbar's extensions menu has an "Enabled on"
 * checkbox for the site in the current tab (`SvalExtensionsMenu`), which
 * replaces Firefox's site access items in the row's menu, and the row's menu
 * disables the extension everywhere once the user confirms.
 */

const { SvalExtensionSites } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs"
);

const { ExtensionPermissions } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionPermissions.sys.mjs"
);

const ID = "site-switch@sval.invalid";
const COM = `https://example.com/document-builder.sjs?html=${encodeURIComponent(
  "<p>com</p>"
)}`;

async function loadExtension({
  incognitoOverride,
  manifestVersion = 2,
  permissions = [],
  background,
} = {}) {
  const manifest = {
    manifest_version: manifestVersion,
    name: "Site switch test extension",
    browser_specific_settings: { gecko: { id: ID } },
    content_scripts: [
      { matches: ["<all_urls>"], js: ["cs.js"], run_at: "document_end" },
    ],
  };
  if (manifestVersion >= 3) {
    manifest.host_permissions = ["<all_urls>"];
    manifest.action = { default_area: "menupanel" };
  } else {
    manifest.permissions = [...permissions, "<all_urls>"];
    manifest.browser_action = { default_area: "menupanel" };
  }
  const extension = ExtensionTestUtils.loadExtension({
    manifest,
    files: {
      "cs.js": () => {
        document.documentElement.setAttribute("data-sval-cs", "ran");
      },
    },
    incognitoOverride,
    background,
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(async () => {
    await SvalExtensionSites.setOff(ID, "example.com", false);
    await extension.unload();
  });
  return extension;
}

function openLoaded(url, win = window) {
  return within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, url),
    10_000,
    "the page loading"
  );
}

async function openMenu(win = window) {
  const panel = win.document.getElementById("unified-extensions-panel");
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  win.gUnifiedExtensions.openPanel();
  await within(shown, 10_000, "the extensions menu opening");
  atTaskEnd(async () => {
    if (panel.state !== "closed") {
      const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
      win.PanelMultiView.hidePopup(panel);
      await within(hidden, 10_000, "the extensions menu closing");
    }
  });
  return panel;
}

/**
 * @param {Element} panel
 * @returns {Element|null} The extension's row in the open menu.
 */
function rowOf(panel) {
  return [
    ...panel.querySelectorAll(
      ".unified-extensions-list > .unified-extensions-item"
    ),
  ].find(row => row.getAttribute("extension-id") === ID);
}

function switchOf(panel) {
  return rowOf(panel)?.querySelector("sval-checkbox.sval-site-enabled") ?? null;
}

/**
 * @param {Element} panel
 * @returns {Element|null} The scope dropdown on the extension's row.
 */
function scopeOf(panel) {
  return rowOf(panel)?.querySelector(".sval-site-line .sval-scope") ?? null;
}

add_task(async function test_switch_shows_state() {
  await loadExtension();
  await openLoaded(COM);
  let panel = await openMenu();
  Assert.ok(switchOf(panel), "the row has a checkbox");
  Assert.ok(switchOf(panel).checked, "ticked by default");
  Assert.ok(!rowOf(panel).hasAttribute("data-sval-site-off"));
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  PanelMultiView.hidePopup(panel);
  await within(hidden, 10_000, "the extensions menu closing");

  await SvalExtensionSites.setOff(ID, "example.com", true);
  panel = await openMenu();
  Assert.ok(!switchOf(panel).checked, "unticked once turned off");
  Assert.ok(rowOf(panel).hasAttribute("data-sval-site-off"));
});

add_task(async function test_switch_has_its_own_labelled_line() {
  await loadExtension();
  await openLoaded(COM);
  const panel = await openMenu();
  const box = switchOf(panel);
  const lead = rowOf(panel).querySelector(".sval-site-enabled-lead");
  Assert.equal(lead.control, box, "its label names the checkbox");
  await TestUtils.waitForCondition(
    () => lead.getBoundingClientRect().width > 0,
    "the label showing"
  );
  const line = box.closest(".sval-site-line");
  Assert.ok(line, "the checkbox has a line of its own");
  const wrapper = rowOf(panel).querySelector(
    ".unified-extensions-item-row-wrapper"
  );
  Assert.greaterOrEqual(
    line.getBoundingClientRect().top,
    wrapper.getBoundingClientRect().bottom - 0.5,
    "under the extension's name and message"
  );
  const name = rowOf(panel).querySelector(".unified-extensions-item-name");
  const nameStyle = getComputedStyle(name);
  const nameStart =
    name.getBoundingClientRect().left + parseFloat(nameStyle.paddingLeft);
  sameLength(
    box.getBoundingClientRect().left,
    nameStart,
    "and lined up with the extension's name"
  );
});

/**
 * @param {Element} panel
 * @returns {Element} The extension's row's message.
 */
function messageOf(panel) {
  return rowOf(panel).querySelector(".sval-site-message");
}

/**
 * @param {Element} panel
 * @returns {boolean} Whether Firefox's message in the extension's row shows.
 */
function firefoxMessageShows(panel) {
  return rowOf(panel)
    .querySelector(".unified-extensions-item-message-deck")
    .checkVisibility();
}

add_task(async function test_message_says_what_it_can_do() {
  await loadExtension({
    permissions: [
      "webRequest",
      "webRequestBlocking",
      "cookies",
      "webNavigation",
    ],
  });
  await openLoaded(COM);
  const panel = await openMenu();
  const message = messageOf(panel);
  Assert.equal(
    message.dataset.svalCan,
    "pages block cookies navigation",
    "the message lists what the extension can do on the site"
  );
  Assert.ok(message.checkVisibility(), "and says it");
  Assert.ok(!firefoxMessageShows(panel), "in place of Firefox's message");
  await clickOn(switchOf(panel), "the checkbox");
  await TestUtils.waitForCondition(
    () => message.dataset.svalCan === "",
    "the message saying it can't reach the site once off"
  );
});

add_task(async function test_message_stays_when_the_button_changes() {
  const extension = await loadExtension({
    background() {
      browser.test.onMessage.addListener(async () => {
        await browser.browserAction.setBadgeText({ text: "7" });
        browser.test.sendMessage("badged");
      });
    },
  });
  await openLoaded(COM);
  const panel = await openMenu();
  extension.sendMessage("badge");
  await within(extension.awaitMessage("badged"), 10_000, "the badge set");
  // The badge reaching the row is the row's redraw done.
  await within(
    TestUtils.waitForCondition(
      () =>
        rowOf(panel).querySelector(".sval-extension-badge")?.textContent ===
        "7",
      "the row redrawn with the badge"
    ),
    10_000,
    "the row's redraw"
  );
  Assert.ok(messageOf(panel).checkVisibility(), "Sval's message still shows");
  Assert.ok(!firefoxMessageShows(panel), "and Firefox's does not");
});

add_task(async function test_message_lists_only_what_it_declares() {
  await loadExtension();
  await openLoaded(COM);
  const panel = await openMenu();
  Assert.equal(messageOf(panel).dataset.svalCan, "pages");
});

add_task(async function test_label_ticks_the_checkbox() {
  await loadExtension();
  await openLoaded(COM);
  const panel = await openMenu();
  await clickOn(
    rowOf(panel).querySelector(".sval-site-enabled-lead"),
    "the checkbox's label"
  );
  await TestUtils.waitForCondition(
    () => SvalExtensionSites.isOff(ID, "example.com"),
    "a click on the label turning it off"
  );
  Assert.ok(!switchOf(panel).checked, "the checkbox shows off");
});

add_task(async function test_switch_turns_off_and_reloads() {
  await loadExtension();
  const tab = await openLoaded(COM);
  const panel = await openMenu();
  const reloaded = BrowserTestUtils.browserLoaded(tab.linkedBrowser);
  await clickOn(switchOf(panel), "the checkbox");
  await within(reloaded, 10_000, "the site's tab reloading");
  Assert.ok(SvalExtensionSites.isOff(ID, "example.com"), "stored as off");
  Assert.ok(!switchOf(panel).checked, "the checkbox shows off");
  Assert.ok(
    !(await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
      content.document.documentElement.hasAttribute("data-sval-cs")
    )),
    "and the reloaded page has none of its scripts"
  );
  Assert.ok(rowOf(panel).hasAttribute("data-sval-site-off"), "the row says so");
});

add_task(async function test_a_host_switch_leaves_its_site_and_siblings() {
  await loadExtension();
  atTaskEnd(() => SvalExtensionSites.removeAll("test1.example.com"));
  const tab = await openLoaded(COM.replace("example.com", "test1.example.com"));
  const panel = await openMenu();
  const scope = scopeOf(panel);
  Assert.equal(
    scope?.dataset.scope,
    "test1.example.com",
    "it opens at the host"
  );
  const reloaded = BrowserTestUtils.browserLoaded(tab.linkedBrowser);
  await clickOn(switchOf(panel), "the checkbox");
  await within(reloaded, 10_000, "the host's tab reloading");
  Assert.ok(
    SvalExtensionSites.isOff(ID, "test1.example.com"),
    "off on the host"
  );
  Assert.ok(!SvalExtensionSites.isOff(ID, "example.com"), "on for the site");
  Assert.ok(
    !SvalExtensionSites.isOff(ID, "test2.example.com"),
    "on for another host"
  );

  const rowBefore = rowOf(panel).getBoundingClientRect();
  await clickOn(scopeOf(panel).querySelector(".sval-scope-button"), "scope");
  const menu = scopeOf(panel).querySelector(".sval-scope-menu");
  const open = menu.getBoundingClientRect();
  const view = rowOf(panel).closest("panelview").getBoundingClientRect();
  const rowAfter = rowOf(panel).getBoundingClientRect();
  Assert.lessOrEqual(
    open.right,
    view.right,
    "the open menu ends inside the extensions menu"
  );
  Assert.greaterOrEqual(open.left, view.left, "and starts inside it");
  Assert.lessOrEqual(open.bottom, view.bottom, "and above its bottom");
  sameLength(
    rowAfter.height,
    rowBefore.height,
    "the open menu floats over the row without growing it"
  );
  Assert.equal(
    getComputedStyle(menu).position,
    "absolute",
    "drawn over the menu's content"
  );
  await clickOn(
    scopeOf(panel).querySelector("[data-scope='example.com']"),
    "the site's choice"
  );
  Assert.equal(
    scopeOf(panel).dataset.scope,
    "example.com",
    "picking the site moves the row's checkbox there"
  );
  Assert.ok(switchOf(panel).checked, "which shows the site's state");
  Assert.ok(
    rowOf(panel).querySelector(".sval-site-line > .sval-scope-keeps"),
    "and that the host keeps its own"
  );
});

add_task(async function test_no_scope_on_a_plain_site() {
  await loadExtension();
  await SvalExtensionSites.setOff(ID, "example.com", true);
  await openLoaded(COM);
  const panel = await openMenu();
  Assert.ok(switchOf(panel), "the row has a checkbox");
  Assert.ok(!scopeOf(panel), "and no scope dropdown");
  Assert.ok(
    !rowOf(panel).querySelector(".sval-scope-keeps"),
    "nor a note that the site keeps its own choice"
  );
});

add_task(async function test_no_switch_without_site() {
  await loadExtension();
  await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
    10_000,
    "a blank tab"
  );
  const panel = await openMenu();
  Assert.ok(!switchOf(panel), "no checkbox where the tab has no site");
});

add_task(async function test_no_switch_in_private_window() {
  await loadExtension({ incognitoOverride: "spanning" });
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    10_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await openLoaded(COM, win);
  const panel = await openMenu(win);
  Assert.ok(rowOf(panel), "the extension is listed");
  Assert.ok(!switchOf(panel), "with no checkbox in a private window");
});

/**
 * An MV3 extension without the site access it asks for puts a dot on the
 * extensions button and its row (`OriginControls.getAttentionState`), and
 * neither while it is off for the site.
 */
add_task(async function test_no_dot_while_off() {
  await loadExtension({ manifestVersion: 3 });
  // The running extension gives up the access only where it is passed too.
  await ExtensionPermissions.remove(
    ID,
    { permissions: [], origins: ["<all_urls>"] },
    WebExtensionPolicy.getByID(ID).extension
  );
  await openLoaded(COM);
  const button = document.getElementById("unified-extensions-button");
  await TestUtils.waitForCondition(
    () => button.hasAttribute("attention"),
    "the button's dot while the extension is on without access"
  );
  const panel = await openMenu();
  Assert.ok(rowOf(panel).hasAttribute("attention"), "and its row's");

  await clickOn(switchOf(panel), "the checkbox");
  await TestUtils.waitForCondition(
    () => !button.hasAttribute("attention"),
    "the button's dot going once the extension is off"
  );
  Assert.ok(!rowOf(panel).hasAttribute("attention"), "and its row's");

  await clickOn(switchOf(panel), "the checkbox again");
  await TestUtils.waitForCondition(
    () => button.hasAttribute("attention"),
    "the button's dot back once the extension is on"
  );
  Assert.ok(rowOf(panel).hasAttribute("attention"), "and its row's");
});

add_task(async function test_no_origin_controls_items() {
  // Firefox gives an MV3 extension's row site access items.
  await loadExtension({ manifestVersion: 3 });
  await openLoaded(COM);
  const panel = await openMenu();
  const menu = document.getElementById("unified-extensions-context-menu");
  // Firefox's items, without Sval's own, which the menu's first opening
  // adds (`SvalExtensionsMenu`'s `update…` methods).
  const firefoxItems = () =>
    [...menu.children].filter(
      el => ![...el.classList].some(name => name.startsWith("sval-extension-"))
    ).length;
  const before = firefoxItems();
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(
    rowOf(panel).querySelector(".unified-extensions-item-menu-button"),
    ".unified-extensions-item-menu-button"
  );
  await within(shown, 10_000, "the row's menu opening");
  Assert.equal(firefoxItems(), before, "no site access items added");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the row's menu closing");
});

add_task(async function test_pinned_row_takes_no_switch_to_toolbar() {
  await loadExtension();
  await openLoaded(COM);
  await openMenu();
  const widgetId = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID(ID)
  ).widget.id;
  atTaskEnd(() => gUnifiedExtensions.pinToToolbar(widgetId, false));
  gUnifiedExtensions.pinToToolbar(widgetId, true);
  const box = document
    .getElementById(widgetId)
    .querySelector("sval-checkbox.sval-site-enabled");
  Assert.ok(
    !box?.checkVisibility(),
    "the toolbar shows no checkbox on the pinned button"
  );
});

/**
 * Opens the extension's row menu in the open extensions menu and picks
 * Disable Extension….
 *
 * @param {Element} panel
 */
async function pickDisable(panel) {
  const menu = document.getElementById("unified-extensions-context-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(
    rowOf(panel).querySelector(".unified-extensions-item-menu-button"),
    ".unified-extensions-item-menu-button"
  );
  await within(shown, 10_000, "the row's menu opening");
  const item = menu.querySelector(".sval-extension-disable");
  await TestUtils.waitForCondition(
    () => !item.disabled,
    "Disable Extension… enabled"
  );
  menu.activateItem(item);
}

add_task(async function test_disable_asks_then_disables() {
  await loadExtension();
  await openLoaded(COM);
  let panel = await openMenu();
  await pickDisable(panel);
  let asked = await svalDialogAsking(window, "disable-extension");
  asked.cancel.click();
  await svalDialogClosed(window, asked, "the dialog closing on Cancel");
  let addon = await AddonManager.getAddonByID(ID);
  Assert.ok(addon.isActive, "Cancel leaves it enabled");

  panel = await openMenu();
  await pickDisable(panel);
  asked = await svalDialogAsking(window, "disable-extension");
  const disabled = new Promise(resolve => {
    const listener = {
      onDisabled(each) {
        if (each.id === ID) {
          AddonManager.removeAddonListener(listener);
          resolve();
        }
      },
    };
    AddonManager.addAddonListener(listener);
  });
  asked.ok.click();
  await within(disabled, 10_000, "the extension disabling");
  addon = await AddonManager.getAddonByID(ID);
  Assert.ok(addon.userDisabled, "Disable turns it off everywhere");
  if (panel.state !== "closed") {
    const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
    PanelMultiView.hidePopup(panel);
    await within(hidden, 10_000, "the extensions menu closing");
  }
  panel = await openMenu();
  Assert.ok(!rowOf(panel), "and it leaves the extensions menu");
});
