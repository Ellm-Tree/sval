/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * Extensions in the windows that hold one page, a site's popup, such as a
 * sign-in, and a Peek: the row shows the extensions button and no pinned
 * button, and an extension's popup, such as a password manager's unlock,
 * opens from the extensions button over that window's page.
 */

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

const PAGE_URL = "https://example.com/?sign-in";
const ID = "small-windows@sval.invalid";

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 40_000, "the panel's startup");
});

/**
 * Loads an extension with a popup, which it opens on "open" as a password
 * manager opens its own to be unlocked. The popup reports the page it would
 * fill.
 *
 * @param {boolean} pinned Whether its button is on the toolbar.
 * @returns {Promise<object>}
 */
async function loadExtension(pinned) {
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      name: "Small windows test extension",
      browser_specific_settings: { gecko: { id: ID } },
      permissions: ["tabs"],
      browser_action: {
        default_popup: "popup.html",
        default_area: pinned ? "navbar" : "menupanel",
      },
    },
    background() {
      browser.test.onMessage.addListener(async () => {
        try {
          await browser.browserAction.openPopup();
          browser.test.sendMessage("asked", null);
        } catch (err) {
          browser.test.sendMessage("asked", err.message);
        }
      });
    },
    files: {
      "popup.html":
        '<!DOCTYPE html><meta charset="utf-8"><script src="popup.js"></script><p>Unlock</p>',
      "popup.js": async () => {
        const [tab] = await browser.tabs.query({
          active: true,
          currentWindow: true,
        });
        browser.test.sendMessage("popup", tab.url);
      },
    },
  });
  await within(extension.startup(), 20_000, "the extension starting");
  // CustomizableUI keeps a button's place by its widget id after the
  // extension goes, so each task sets its own.
  gUnifiedExtensions.pinToToolbar(widgetId(), pinned);
  atTaskEnd(async () => {
    gUnifiedExtensions.pinToToolbar(widgetId(), false);
    await within(extension.unload(), 10_000, "the extension unloading");
  });
  return extension;
}

/** @returns {string} The id of the extension's toolbar button. */
function widgetId() {
  return gUnifiedExtensions.browserActionFor(WebExtensionPolicy.getByID(ID))
    .widget.id;
}

/** @returns {Promise<Window>} A popup a page opened on PAGE_URL. */
async function openPagePopup() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.com/"),
    10_000,
    "a page opening"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const popup = await newWindowAfter(() =>
    SpecialPowers.spawn(tab.linkedBrowser, [PAGE_URL], url => {
      content.window.open(url, "", "popup,width=500,height=600");
    })
  );
  Assert.ok(!popup.toolbar.visible, "the page opened a popup");
  return ready(popup);
}

/** @returns {Promise<Window>} A Peek on PAGE_URL. */
async function openPeek() {
  // A Peek has no panel for `newWindowAfter` to wait for.
  const opened = BrowserTestUtils.waitForNewWindow({
    url: BROWSER_NEW_TAB_URL,
  });
  SvalPeek.openEmpty(window);
  const peek = await within(opened, 20_000, "the Peek opening");
  Assert.ok(SvalPeek.isPeek(peek), "a Peek opened");
  BrowserTestUtils.startLoadingURIString(
    peek.gBrowser.selectedBrowser,
    PAGE_URL
  );
  return ready(peek);
}

/**
 * @param {Window} win
 * @returns {Promise<Window>} `win`, focused with its page loaded.
 */
async function ready(win) {
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await pageReady(win.gBrowser.selectedBrowser, PAGE_URL);
  await within(SimpleTest.promiseFocus(win), 10_000, "the window's focus");
  return win;
}

/**
 * Checks `win`'s row shows the extensions button and no extension's own.
 *
 * @param {Window} win
 */
async function checkRow(win) {
  const button = win.document.getElementById("unified-extensions-button");
  await TestUtils.waitForCondition(
    () => button.checkVisibility(),
    "the extensions button shows"
  );
  const pinned = CustomizableUI.getWidget(widgetId()).forWindow(win).node;
  Assert.ok(!pinned?.checkVisibility(), "no pinned button shows");
  const box = button.getBoundingClientRect();
  Assert.greaterOrEqual(box.left, 0, "the button starts inside the window");
  Assert.lessOrEqual(box.right, win.innerWidth, "and ends inside the window");
  const address = win.document.getElementById("sval-popup-address");
  if (address?.checkVisibility()) {
    Assert.greater(
      address.getBoundingClientRect().width,
      win.innerWidth / 2,
      "the address takes the room the button leaves"
    );
  }
}

/**
 * Runs `open` and checks the extension's popup opens in `win`, from the
 * extensions button, for `win`'s page.
 *
 * @param {object} extension
 * @param {Window} win
 * @param {Function} open
 */
async function checkPopup(extension, win, open) {
  const shown = BrowserTestUtils.waitForEvent(
    win.document,
    "popupshown",
    false,
    event =>
      event.target.localName === "panel" &&
      !!event.target.querySelector(".webextension-popup-browser")
  );
  await open();
  const panel = (await within(shown, 10_000, "the extension's popup")).target;
  Assert.equal(
    await within(extension.awaitMessage("popup"), 10_000, "the popup's page"),
    PAGE_URL,
    "the popup acts on this window's page"
  );
  const button = win.document.getElementById("unified-extensions-button");
  Assert.ok(
    button.contains(panel.anchorNode),
    "the popup opens from the extensions button"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  win.PanelMultiView.hidePopup(panel);
  await within(hidden, 10_000, "the extension's popup closing");
}

/**
 * Checks the row, then the popup opened by the extension and by the user
 * from the extensions menu.
 *
 * @param {Function} openWindow
 * @param {boolean} pinned
 */
async function checkWindow(openWindow, pinned) {
  const extension = await loadExtension(pinned);
  const win = await openWindow();
  await checkPopup(extension, win, async () => {
    extension.sendMessage("open");
    Assert.equal(
      await within(extension.awaitMessage("asked"), 10_000, "the answer"),
      null,
      "the extension may open its popup"
    );
  });

  await checkRow(win);

  const menu = win.gUnifiedExtensions.panel;
  const menuShown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(
    win.document.getElementById("unified-extensions-button"),
    "the extensions button"
  );
  await within(menuShown, 10_000, "the extensions menu opening");
  const row = menu.querySelector(
    `.unified-extensions-list > [data-widget-id="${widgetId()}"]`
  );
  Assert.ok(
    !row.querySelector(".sval-pin-button"),
    "the row offers no pin, which this window would not show"
  );
  await checkPopup(extension, win, () =>
    clickOn(
      row.querySelector(".unified-extensions-item-action-button"),
      "the extension's row"
    )
  );
}

add_task(async function a_site_popup_with_the_extension_pinned() {
  await checkWindow(openPagePopup, true);
});

add_task(async function a_site_popup_with_the_extension_unpinned() {
  await checkWindow(openPagePopup, false);
});

add_task(async function a_peek_with_the_extension_pinned() {
  await checkWindow(openPeek, true);
});

add_task(async function a_peek_with_the_extension_unpinned() {
  await checkWindow(openPeek, false);
});
