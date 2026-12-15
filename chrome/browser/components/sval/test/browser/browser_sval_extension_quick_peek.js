/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * What an extension, such as a password manager, sees of a Quick Peek and a
 * Peek. A Quick Peek's page is the page on screen, so the tabs API reports
 * it as its window's active tab while it shows, and an extension that
 * selects it leaves it open. A tab an extension opens with only a Peek
 * open lands in an ordinary window.
 */

const { SvalQuickPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs"
);
const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);

/** A page of links, among them `#link` to QUICK_PEEKED. */
const LINKS_PAGE = ROOT + "sval_quick_peek_links.html";
const QUICK_PEEKED = PAGE2;

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const home = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Home",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();
  Assert.ok(
    await within(
      SvalWindowWorkspace.of(window).switchTo(home),
      10_000,
      "the switch to Home"
    ),
    "the window shows this file's workspace"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "the observer filing the switch's tabs"
  );
});

/**
 * Loads an extension that answers "active" with the URL of the active tab
 * in the current window, as a password manager finds the page to fill,
 * "select" by making a tab active and highlighted, as Bitwarden does after
 * a passkey, and "open" by opening a tab. Between "watch" and "unwatch" it
 * reports each `onActivated`, so no report outlives the task.
 *
 * @returns {Promise<object>}
 */
async function loadExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    // The extensions menu lists it, as it lists an installed extension.
    useAddonManager: "temporary",
    manifest: { permissions: ["tabs"] },
    background() {
      let watching = false;
      browser.tabs.onActivated.addListener(({ tabId }) => {
        if (watching) {
          browser.test.sendMessage("activated", tabId);
        }
      });
      browser.test.onMessage.addListener(async (message, arg) => {
        if (message === "watch" || message === "unwatch") {
          watching = message === "watch";
          browser.test.sendMessage("watching");
        } else if (message === "active") {
          const [tab] = await browser.tabs.query({
            active: true,
            currentWindow: true,
          });
          browser.test.sendMessage("active", { id: tab.id, url: tab.url });
        } else if (message === "select") {
          await browser.tabs.update(arg, { active: true, highlighted: true });
          browser.test.sendMessage("selected");
        } else if (message === "open") {
          const tab = await browser.tabs.create({ url: arg });
          browser.test.sendMessage("opened", tab.windowId);
        }
      });
    },
  });
  await within(extension.startup(), 20_000, "the extension starting");
  atTaskEnd(() =>
    within(extension.unload(), 10_000, "the extension unloading")
  );
  return extension;
}

/**
 * @param {object} extension
 * @returns {Promise<{id: number, url: string}>} the tab the extension sees
 *   as active in the current window.
 */
async function activeSeenBy(extension) {
  extension.sendMessage("active");
  return within(extension.awaitMessage("active"), 10_000, "the answer");
}

/**
 * @param {object} extension
 * @param {boolean} on Whether it reports `onActivated` from here on.
 */
async function watch(extension, on) {
  extension.sendMessage(on ? "watch" : "unwatch");
  await within(extension.awaitMessage("watching"), 10_000, "the answer");
}

/**
 * @param {object} extension
 * @param {string} what
 * @returns {Promise<number>} the id of the tab `onActivated` next reports.
 */
function activated(extension, what) {
  return within(extension.awaitMessage("activated"), 10_000, what);
}

/** @returns {Promise<object>} a new tab on LINKS_PAGE, selected. */
async function openLinks() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, LINKS_PAGE),
    10_000,
    "the page of links opening"
  );
  atTaskEnd(() => {
    if (!tab.closing) {
      BrowserTestUtils.removeTab(tab);
    }
  });
  return tab;
}

/**
 * Alt-clicks `#link` in `tab`'s page, as a person does, and waits for the
 * Quick Peek to show QUICK_PEEKED loaded.
 *
 * @param {object} tab
 * @returns {Promise<object>} the Quick Peek's tab.
 */
async function quickPeekFrom(tab) {
  for (const type of ["mousedown", "mouseup"]) {
    await BrowserTestUtils.synthesizeMouseAtCenter(
      "#link",
      { type, altKey: true },
      tab.linkedBrowser
    );
  }
  await TestUtils.waitForCondition(
    () => SvalQuickPeek.tabOf(window),
    "a Quick Peek opens"
  );
  const quickPeek = SvalQuickPeek.tabOf(window);
  await TestUtils.waitForCondition(
    () =>
      quickPeek.linkedBrowser?.currentURI.spec === QUICK_PEEKED &&
      !quickPeek.hasAttribute("busy"),
    "the Quick Peek's page loads"
  );
  return quickPeek;
}

add_task(async function an_extension_acts_on_the_quick_peeks_page() {
  const extension = await loadExtension();
  const tab = await openLinks();
  const under = await activeSeenBy(extension);
  Assert.equal(
    under.url,
    LINKS_PAGE,
    "before the Quick Peek, the extension sees the tab"
  );

  await watch(extension, true);
  const quickPeek = await quickPeekFrom(tab);
  const shown = await activated(
    extension,
    "the extension hears the Quick Peek's page come to the front"
  );
  const seen = await activeSeenBy(extension);
  Assert.equal(seen.url, QUICK_PEEKED, "it sees the Quick Peek's page");
  Assert.equal(shown, seen.id, "which is the tab it heard about");
  Assert.equal(gBrowser.selectedTab, tab, "the tab under it stays selected");

  extension.sendMessage("select", seen.id);
  await within(extension.awaitMessage("selected"), 10_000, "the selection");
  Assert.equal(
    SvalQuickPeek.tabOf(window),
    quickPeek,
    "selecting the Quick Peek's page leaves the Quick Peek open"
  );
  Assert.ok(!quickPeek.multiselected, "and adds no tab to a selection");

  const panel = document.getElementById("unified-extensions-panel");
  const panelShown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  await clickOn(
    document.getElementById("unified-extensions-button"),
    "the Extensions button"
  );
  await within(panelShown, 10_000, "the extensions menu opening");
  Assert.equal(
    SvalQuickPeek.tabOf(window),
    quickPeek,
    "opening the extensions menu leaves the Quick Peek open"
  );
  const panelHidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(panelHidden, 10_000, "the extensions menu closing");

  await keyOn(quickPeek.linkedBrowser, "KEY_Escape", "Escape");
  await TestUtils.waitForCondition(
    () => !SvalQuickPeek.tabOf(window),
    "Escape closes the Quick Peek"
  );
  Assert.equal(
    await activated(
      extension,
      "the extension hears the tab come back to the front"
    ),
    under.id,
    "the tab under the Quick Peek comes back"
  );
  Assert.equal(
    (await activeSeenBy(extension)).url,
    LINKS_PAGE,
    "and the extension sees it as active"
  );
  await watch(extension, false);
});

add_task(async function an_extension_selecting_the_tab_under_closes_it() {
  const extension = await loadExtension();
  const tab = await openLinks();
  const under = await activeSeenBy(extension);
  await quickPeekFrom(tab);
  await watch(extension, true);

  extension.sendMessage("select", under.id);
  await within(extension.awaitMessage("selected"), 10_000, "the selection");
  await TestUtils.waitForCondition(
    () => !SvalQuickPeek.tabOf(window),
    "making the tab under it active closes the Quick Peek"
  );
  Assert.equal(gBrowser.selectedTab, tab, "and shows the tab");
  Assert.equal(
    await activated(extension, "the extension hearing of it"),
    under.id,
    "the extension hears the tab come to the front"
  );
  await watch(extension, false);
  Assert.equal(
    (await activeSeenBy(extension)).url,
    LINKS_PAGE,
    "which the extension sees as active"
  );
});

add_task(async function with_only_a_peek_open_a_new_tab_opens_a_window() {
  const extension = await loadExtension();
  const peekOpened = BrowserTestUtils.waitForNewWindow({
    url: BROWSER_NEW_TAB_URL,
  });
  SvalPeek.openEmpty(window);
  const peek = await within(peekOpened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  // The harness's window stays open, so the window tracker is told to leave
  // it out, which is what it sees once every ordinary window is closed.
  BrowserWindowTracker.untrackForTestsOnly(window);
  atTaskEnd(() => BrowserWindowTracker.track(window));

  let windowId;
  const opened = await newWindowAfter(async () => {
    extension.sendMessage("open", PAGE2);
    windowId = await within(
      extension.awaitMessage("opened"),
      20_000,
      "the extension's tab opening"
    );
  });
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(opened), 10_000, "the window closing")
  );
  Assert.ok(!SvalPeek.windows().includes(opened), "an ordinary window opens");
  await TestUtils.waitForCondition(
    () =>
      opened.gBrowser.tabs.some(t => t.linkedBrowser.currentURI.spec === PAGE2),
    "the extension's tab is in it"
  );
  Assert.equal(
    windowId,
    ExtensionParent.apiManager.global.windowTracker.getId(opened),
    "which the extension is told"
  );
});
