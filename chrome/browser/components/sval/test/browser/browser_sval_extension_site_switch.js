/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * What an extension sees of a site the user turned it off on, from its own
 * APIs. Off for the selected tab's site, its button shows off and neither
 * the button nor its shortcut runs its action there
 * (extension-off-shows-off.patch, extension-off-shortcut.patch). A switch
 * for one port of a host holds
 * back requests, navigations and the tab's address on that port alone
 * (extension-sites-by-port.patch).
 */

const { SvalExtensionSites } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs"
);
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);
const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;

const ID = "site-switch@sval.invalid";

const page = (origin, text) =>
  `${origin}/document-builder.sjs?html=${encodeURIComponent(
    `<title>${text}</title><p>${text}</p>`
  )}`;
const COM = page("https://example.com", "com");
const ORG = page("https://example.org", "org");
/**
 * A page on a port of example.org other than the scheme's own. The test
 * server answers that port over plain HTTP alone.
 */
// eslint-disable-next-line sdl/no-insecure-url
const ORG_PORTED = page("http://example.org:8000", "ported");

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Loads the extension under test and unloads it when the task ends.
 *
 * @param {object} manifest Its manifest, less its id.
 * @param {Function} background
 * @returns {Promise<object>}
 */
async function loadExtension(manifest, background) {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { ...manifest, browser_specific_settings: { gecko: { id: ID } } },
    background,
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  await within(extension.awaitMessage("ready"), 10_000, "its background");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));
  return extension;
}

/**
 * Turns the extension off on `name` until the task ends.
 *
 * @param {string} name A host, with a port where the rule is for one.
 */
async function turnOff(name) {
  atTaskEnd(() => SvalExtensionSites.setOff(ID, name, false));
  await within(
    SvalExtensionSites.setOff(ID, name, true),
    10_000,
    "the switch reaching every process"
  );
}

/**
 * Opens `url` in a new tab of this window and waits for its page.
 *
 * @param {string} url
 * @returns {Promise<Element>} The tab.
 */
async function openLoaded(url) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "the page loading"
  );
  await pageReady(tab.linkedBrowser, url);
  return tab;
}

/** @returns {Element} the part of the extension's button that runs it. */
function actionButton() {
  return document
    .getElementById(`${makeWidgetId(ID)}-browser-action`)
    ?.querySelector(".unified-extensions-item-action-button");
}

/**
 * Presses the extension's shortcut with the focus in the window's chrome.
 * A key pressed in a page goes to the page's process first and reaches the
 * shortcut on that process's answer, by when the test may have selected
 * another tab; pressed in the chrome, the shortcut runs on the press.
 */
async function pressShortcut() {
  Services.focus.clearFocus(window);
  await keyOn(window, "6", "this window", { altKey: true, shiftKey: true });
}

/**
 * Off on example.com, the extension's button shows off and disabled in a
 * tab of the site, and its shortcut runs nothing there. In a tab of
 * example.org its shortcut and its button run its action, and the first
 * run the extension hears of is example.org's.
 */
add_task(async function off_on_a_site_its_button_and_shortcut_do_nothing() {
  const extension = await loadExtension(
    {
      browser_action: { default_area: "navbar" },
      commands: {
        _execute_browser_action: { suggested_key: { default: "Alt+Shift+6" } },
      },
    },
    () => {
      browser.browserAction.onClicked.addListener(tab =>
        browser.test.sendMessage("clicked", tab.id)
      );
      browser.test.sendMessage("ready");
    }
  );
  atTaskEnd(() =>
    CustomizableUI.removeWidgetFromArea(`${makeWidgetId(ID)}-browser-action`)
  );
  await turnOff("example.com");
  const { tabTracker } = ExtensionParent.apiManager.global;

  await openLoaded(COM);
  await TestUtils.waitForCondition(
    () => actionButton()?.disabled,
    "the button shows off on the site"
  );
  Assert.ok(
    actionButton().closest("toolbaritem").hasAttribute("sval-site-off"),
    "marked off for the site"
  );
  await pressShortcut();

  const org = await openLoaded(ORG);
  await TestUtils.waitForCondition(
    () => actionButton() && !actionButton().disabled,
    "the button shows on elsewhere"
  );
  await pressShortcut();
  Assert.equal(
    await within(extension.awaitMessage("clicked"), 10_000, "a run"),
    tabTracker.getId(org),
    "the first run is the shortcut's on the other site"
  );
  await clickOn(actionButton(), "the extension's button");
  Assert.equal(
    await within(extension.awaitMessage("clicked"), 10_000, "a click"),
    tabTracker.getId(org),
    "and its button runs it there"
  );
});

/**
 * Off on port 8000 of example.org alone, the extension hears no request or
 * navigation of a tab on that port and gets no address for the tab, and
 * gets each for example.org on the scheme's own port. The page on the port
 * loads first, so the first request and navigation it reports would be
 * that page's had it seen them.
 */
add_task(async function a_port_switch_holds_back_that_ports_tab_alone() {
  const extension = await loadExtension(
    {
      permissions: [
        "<all_urls>",
        "webRequest",
        "webRequestBlocking",
        "webNavigation",
      ],
    },
    () => {
      const ours = url => new URL(url).hostname === "example.org";
      browser.webRequest.onBeforeRequest.addListener(
        details => {
          if (ours(details.url)) {
            browser.test.sendMessage("request", details.url);
          }
          return {};
        },
        { urls: ["<all_urls>"], types: ["main_frame"] },
        ["blocking"]
      );
      browser.webNavigation.onCompleted.addListener(details => {
        if (details.frameId === 0 && ours(details.url)) {
          browser.test.sendMessage("navigated", details.url);
        }
      });
      browser.test.onMessage.addListener(async (question, tabId) => {
        const tab = await browser.tabs.get(tabId);
        browser.test.sendMessage("url", tab.url ?? null);
      });
      browser.test.sendMessage("ready");
    }
  );
  await turnOff("example.org:8000");
  const { tabTracker } = ExtensionParent.apiManager.global;
  const urlOf = async tab => {
    extension.sendMessage("url", tabTracker.getId(tab));
    return within(extension.awaitMessage("url"), 10_000, "the tab's address");
  };

  const ported = await openLoaded(ORG_PORTED);
  const org = await openLoaded(ORG);
  Assert.equal(
    await within(extension.awaitMessage("request"), 10_000, "a request"),
    ORG,
    "the first request it sees is on the scheme's own port"
  );
  Assert.equal(
    await within(extension.awaitMessage("navigated"), 10_000, "a navigation"),
    ORG,
    "the first navigation it hears of is on the scheme's own port"
  );
  Assert.strictEqual(
    await urlOf(ported),
    null,
    "no address for the tab on the port"
  );
  Assert.equal(await urlOf(org), ORG, "the address on the scheme's own port");
});
