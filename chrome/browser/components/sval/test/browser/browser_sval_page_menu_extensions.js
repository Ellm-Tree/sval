/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * An extension's `menus` items show in the page menu for what a right-click
 * lands on: a page, a link, an image, a video, selected text, a text field,
 * a password field and a frame. Each sits after a line at the menu's end,
 * and choosing it tells the extension.
 */

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;
const { PAGE_MENU_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPageMenu.sys.mjs"
);

const MENU_PAGE = ROOT + "sval_page_menu.html";
const ID = "page-menu@sval.invalid";

/** The contexts the extension adds an item for, one item each. */
const CONTEXTS = [
  "page",
  "link",
  "image",
  "video",
  "selection",
  "editable",
  "password",
  "frame",
];

add_setup(function () {
  failOnConsoleErrors();
});

/**
 * Loads an extension with an item for each of `CONTEXTS`, unloaded when the
 * task ends.
 *
 * @returns {Promise<object>} the extension.
 */
async function extensionWithItems() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: ID } },
      permissions: ["menus"],
    },
    background() {
      const contexts = [
        "page",
        "link",
        "image",
        "video",
        "selection",
        "editable",
        "password",
        "frame",
      ];
      for (const context of contexts) {
        this.browser.menus.create({
          id: context,
          title: `Item for ${context}`,
          contexts: [context],
        });
      }
      const clicked = info =>
        this.browser.test.sendMessage("clicked", info.menuItemId);
      // The listener goes before the extension unloads, which would remove
      // it over a conduit already closed.
      this.browser.test.onMessage.addListener(message => {
        if (message == "listen") {
          this.browser.menus.onClicked.addListener(clicked);
        } else {
          this.browser.menus.onClicked.removeListener(clicked);
        }
        this.browser.test.sendMessage(message);
      });
      this.browser.test.sendMessage("ready");
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  await within(extension.awaitMessage("ready"), 10_000, "the items made");
  atTaskEnd(() => extension.unload());
  return extension;
}

/**
 * @param {string} context
 * @returns {?Element} the extension's item for `context`, at any depth.
 */
function itemFor(context) {
  return document.getElementById(`${makeWidgetId(ID)}-menuitem-_${context}`);
}

/**
 * Opens the page menu with a right-click on `selector` in `target`.
 *
 * @param {Element|BrowsingContext} target
 * @param {string} selector
 * @returns {Promise<Element>}
 */
async function menuOn(target, selector) {
  const menu = document.getElementById(PAGE_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    selector,
    { type: "contextmenu", button: 2 },
    target
  );
  await within(shown, 10_000, `the page menu on ${selector} showing`);
  // A task that fails with the menu open leaves the next one a closed menu.
  atTaskEnd(() => {
    if (menu.state != "closed") {
      menu.hidePopup();
    }
  });
  return menu;
}

/** @param {Element} menu */
async function menuClosed(menu) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the page menu hiding");
}

/**
 * Checks the extension's items in the open menu: `expected` show, the rest
 * are not there, and each top-level one comes after a line at the end.
 *
 * @param {Element} menu
 * @param {string[]} expected
 * @param {string} where
 */
function checkExtensionItems(menu, expected, where) {
  Assert.deepEqual(
    CONTEXTS.filter(context => itemFor(context)),
    expected,
    `on ${where}, the extension offers its items for ${expected}`
  );
  const shown = [...menu.children].filter(child => child.checkVisibility());
  const first = shown.findIndex(child => child.id.startsWith(makeWidgetId(ID)));
  Assert.greater(first, 0, `on ${where}, the extension's items show`);
  Assert.equal(
    shown[first - 1].localName,
    "menuseparator",
    `on ${where}, a line comes before them`
  );
  Assert.ok(
    shown.slice(first).every(child => child.id.startsWith(makeWidgetId(ID))),
    `on ${where}, they end the menu`
  );
}

add_task(async function an_extensions_items_follow_what_is_clicked() {
  await extensionWithItems();
  const tab = await openPage(MENU_PAGE);
  const browser = tab.linkedBrowser;
  await SpecialPowers.spawn(browser, [], async () => {
    const video = content.document.getElementById("video");
    await ContentTaskUtils.waitForCondition(
      () => video.readyState > 0,
      "the video has data"
    );
  });

  for (const [selector, expected] of [
    ["#text", ["page"]],
    ["#link", ["link"]],
    ["#image", ["image"]],
    ["#video", ["video"]],
    ["#field", ["editable"]],
    ["#password", ["editable", "password"]],
  ]) {
    const menu = await menuOn(browser, selector);
    checkExtensionItems(menu, expected, selector);
    await menuClosed(menu);
  }

  await SpecialPowers.spawn(browser, [], () => {
    content
      .getSelection()
      .selectAllChildren(content.document.getElementById("text"));
  });
  let menu = await menuOn(browser, "#text");
  checkExtensionItems(menu, ["selection"], "selected text");
  await menuClosed(menu);

  const frame = await SpecialPowers.spawn(
    browser,
    [],
    () => content.document.getElementById("frame").browsingContext
  );
  menu = await menuOn(frame, "#inner");
  checkExtensionItems(menu, ["frame"], "a frame");
  await menuClosed(menu);
});

add_task(async function an_extensions_submenu_wears_svals_look() {
  await extensionWithItems();
  const tab = await openPage(MENU_PAGE);
  // A password field matches two of the extension's items, which the menus
  // API puts in a submenu named for the extension.
  const menu = await menuOn(tab.linkedBrowser, "#password");
  const submenu = [...menu.children].find(
    child => child.getAttribute("ext-type") === "top-level-menu"
  );
  Assert.ok(submenu?.checkVisibility(), "the extension's submenu shows");
  const list = submenu.menupopup;
  const shown = BrowserTestUtils.waitForPopupEvent(list, "shown");
  submenu.openMenu(true);
  await within(shown, 10_000, "the extension's submenu showing");
  const content = list.shadowRoot.querySelector('[part~="content"]');
  Assert.equal(
    getComputedStyle(content).borderTopLeftRadius,
    getComputedStyle(list).getPropertyValue("--sval-menu-radius").trim(),
    "the submenu takes Sval's corner"
  );
  await menuClosed(menu);
});

add_task(async function choosing_an_item_tells_the_extension() {
  const extension = await extensionWithItems();
  extension.sendMessage("listen");
  await within(extension.awaitMessage("listen"), 10_000, "the listener added");
  atTaskEnd(async () => {
    extension.sendMessage("stop");
    await within(extension.awaitMessage("stop"), 10_000, "the listener gone");
  });
  const tab = await openPage(MENU_PAGE);
  const menu = await menuOn(tab.linkedBrowser, "#link");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.activateItem(itemFor("link"));
  await within(hidden, 10_000, "the page menu closing");
  Assert.equal(
    await within(extension.awaitMessage("clicked"), 10_000, "the click"),
    "link",
    "the extension hears its link item chosen"
  );
});

add_task(async function an_extensions_sidebar_has_the_page_menu() {
  const id = "page-menu-sidebar@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id } },
      permissions: ["menus"],
      sidebar_action: { default_panel: "sidebar.html" },
    },
    files: {
      "sidebar.html":
        '<!DOCTYPE html><meta charset="utf-8"><p id="text">Sidebar words</p><script src="sidebar.js"></script>',
      "sidebar.js": function () {
        window.onload = () => this.browser.test.sendMessage("sidebar");
      },
    },
    background() {
      this.browser.menus.create(
        { id: "page", title: "Item for page", contexts: ["page"] },
        () => this.browser.test.sendMessage("ready")
      );
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  await within(extension.awaitMessage("ready"), 10_000, "the item made");
  atTaskEnd(() =>
    within(window.SvalSidebar.hide(), 10_000, "the sidebar closing")
  );
  await window.SvalSidebar.show(`${makeWidgetId(id)}-sidebar-action`);
  await within(extension.awaitMessage("sidebar"), 10_000, "the sidebar page");

  const doc = window.SvalSidebar.browser.contentDocument;
  const menu = doc.getElementById(PAGE_MENU_ID);
  const browser = doc.getElementById("webext-panels-browser");
  // The sidebar's page lays out in a 0 by 0 view until the parent process
  // sends it the sidebar's size, and its load can come first. A right-click
  // on a page with no size finds no element under it and goes to the
  // document (`GetFrameToHandleNonTouchEvent`), so no menu opens.
  await within(
    TestUtils.waitForCondition(async () => {
      const [width, height] = await SpecialPowers.spawn(browser, [], () => [
        content.innerWidth,
        content.innerHeight,
      ]);
      const box = browser.getBoundingClientRect();
      return lengthsMatch(width, box.width) && lengthsMatch(height, box.height);
    }, "the sidebar's page taking the sidebar's size"),
    10_000,
    "the sidebar's page taking the sidebar's size"
  );
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#text",
    { type: "contextmenu", button: 2 },
    browser
  );
  await within(shown, 10_000, "the sidebar's page menu showing");
  const visible = itemId => !!doc.getElementById(itemId)?.checkVisibility();
  Assert.ok(
    visible(`${makeWidgetId(id)}-menuitem-_page`),
    "the extension's item shows in its sidebar's menu"
  );
  Assert.ok(visible("context-selectall"), "and the page's own items");
  Assert.ok(
    !visible("context-navigation") && !visible("context-back"),
    "a sidebar's menu has no Back or Forward"
  );
  Assert.ok(!visible("context-inspect"), "nor Inspect");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the sidebar's page menu hiding");
});
