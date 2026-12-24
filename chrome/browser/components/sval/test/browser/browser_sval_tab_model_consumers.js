/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Firefox code that does less, with no error, when the window's tab model
 * (`gBrowser`) lacks what it reads. Each task asserts the behaviour a user
 * would lose:
 * - PromptParent opens a page's prompt in the tab's dialog box only when
 *   `gBrowser.getTabDialogBox` exists, and otherwise in a window-modal
 *   window over the whole browser.
 * - PopupNotifications follows the selected tab only through `TabSelect`
 *   and `TabClose` on `gBrowser.tabContainer`, which it treats as optional.
 * - The desktop actors registered for the "browsers" message manager group
 *   (`DesktopActorRegistry.sys.mjs`) reach only a page whose browser
 *   carries `messagemanagergroup="browsers"`, which tabbrowser sets on each
 *   browser it makes.
 * - SelectParent and AutoCompleteParent open a page's dropdown only for the
 *   browser `getTabBrowser()` reports selected, and the actors that call
 *   `getTabBrowser()` use its answer with no null check.
 * - The address bar offers Switch to Tab only for a page in the open-tab
 *   list (`UrlbarProviderOpenTabs`), which `UrlbarProviderPlaces` joins to
 *   history. Tabbrowser registers each tab's page there, a lazy tab's
 *   included, and unregisters it when the tab navigates or closes.
 * - Reader View checks a page again after a same-document navigation only
 *   when browser.js's `TabsProgressListener` hears it from
 *   `addTabsProgressListener` and sends `Reader:PushState`.
 * - Responsive Design Mode draws its viewport in the tab's page box
 *   (`getBrowserContainer`) and lets go of the page only on `TabClose` or
 *   `TabBrowserDiscarded` at the tab. Without them it keeps holding a page
 *   whose tab closed, unloaded or left the window.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

const { UrlbarProviderOpenTabs } = ChromeUtils.importESModule(
  "moz-src:///browser/components/urlbar/UrlbarProviderOpenTabs.sys.mjs"
);
const { require } = ChromeUtils.importESModule(
  "resource://devtools/shared/loader/Loader.sys.mjs"
);
const ResponsiveUIManager = require("devtools/client/responsive/manager");

// Responsive Design Mode records that DevTools were opened, and that it has
// shown its one-time notice about reloads.
keepPrefs(
  "devtools.everOpened",
  "devtools.responsive.reloadNotification.enabled"
);

/**
 * The desktop actors restricted to the "browsers" group whose child side a
 * web page reaches with Sval's defaults. RefreshBlocker is the ninth, and
 * is registered only with `accessibility.blockautorefresh` on, which is off
 * by default; the group attribute asserted beside this list covers it.
 */
const BROWSERS_GROUP_ACTORS = [
  "AboutReader",
  "BrowserTab",
  "DecoderDoctor",
  "DOMFullscreen",
  "EncryptedMedia",
  "LinkHandler",
  "PointerLock",
  "SpeechDispatcher",
];

/**
 * The actors of {@link BROWSERS_GROUP_ACTORS} the page in `browser` can
 * reach.
 *
 * @param {Element} browser
 * @returns {Promise<string[]>}
 */
function actorsReached(browser) {
  return within(
    SpecialPowers.spawn(browser, [BROWSERS_GROUP_ACTORS], names =>
      names.filter(name => {
        try {
          return !!content.windowGlobalChild.getActor(name);
        } catch {
          return false;
        }
      })
    ),
    10_000,
    "asking the page for its actors"
  );
}

/**
 * Asserts that `browser` is one the "browsers" actors reach.
 *
 * @param {Element} browser
 * @param {string} which
 */
async function assertInBrowsersGroup(browser, which) {
  Assert.equal(
    browser.getAttribute("messagemanagergroup"),
    "browsers",
    `${which}: the browser is in the "browsers" group`
  );
  Assert.deepEqual(
    await actorsReached(browser),
    BROWSERS_GROUP_ACTORS,
    `${which}: its page reaches every desktop actor of the group`
  );
}

tabModelTask(
  async function a_page_prompt_opens_in_its_tab_never_over_the_window({
    win,
    gBrowser,
  }) {
    const tab = await openLoaded(PAGE, win);
    await selectTab(tab);
    const browser = tab.linkedBrowser;
    const windows = [...Services.wm.getEnumerator(null)].length;

    const prompt = await pagePrompt(browser);
    Assert.equal(
      prompt.Dialog.args.modalType,
      Services.prompt.MODAL_TYPE_CONTENT,
      "the prompt is the page's own"
    );
    Assert.ok(
      gBrowser
        .getPanel(browser)
        .contains(prompt.browsingContext.embedderElement),
      "inside the tab's panel"
    );
    Assert.equal(
      [...Services.wm.getEnumerator(null)].length,
      windows,
      "with no window of its own"
    );
    Assert.ok(
      browser.hasAttribute("tabDialogShowing"),
      "and the browser knows a dialog covers it"
    );
    await answerPrompt(prompt);
    Assert.ok(
      !browser.hasAttribute("tabDialogShowing"),
      "which it forgets once the prompt is answered"
    );
    await observerSettled(win);
  }
);

tabModelTask(async function popup_notifications_follow_the_selected_tab({
  win,
}) {
  const tab = await openLoaded(PAGE, win);
  const other = await openLoaded(PAGE2, win);
  await selectTab(tab);
  const browser = tab.linkedBrowser;
  const { panel } = win.PopupNotifications;
  const removed = [];

  const shown = BrowserTestUtils.waitForEvent(panel, "popupshown");
  // As PermissionUI shows a site's notifications prompt.
  win.PopupNotifications.show(
    browser,
    "web-notifications",
    "tab model",
    "web-notifications-notification-icon",
    { label: "Allow", accessKey: "A", callback() {} },
    [{ label: "Block", accessKey: "B", callback() {} }],
    {
      eventCallback(topic) {
        if (topic == "removed") {
          removed.push(topic);
        }
      },
    }
  );
  await within(shown, 10_000, "the notification showing");

  const hidden = BrowserTestUtils.waitForEvent(panel, "popuphidden");
  await selectTab(other);
  await within(hidden, 10_000, "the notification hiding with its tab");
  Assert.ok(
    win.PopupNotifications.getNotification("web-notifications", browser),
    "the notification is kept for its tab"
  );
  Assert.ok(
    !win.PopupNotifications.getNotification("web-notifications"),
    "and the selected tab has none"
  );

  // A switch away dismisses the panel, and the notification waits behind
  // its anchor for the user to open it again.
  await selectTab(tab);
  const notification =
    win.PopupNotifications.getNotification("web-notifications");
  Assert.ok(notification, "back on its tab, the notification is the tab's");
  Assert.ok(notification.dismissed, "dismissed by the switch");

  BrowserTestUtils.removeTab(tab);
  await TestUtils.waitForCondition(
    () => removed.length,
    "the notification going with its tab"
  );
  Assert.deepEqual(removed, ["removed"], "it is removed with the tab");
  await switchDone(win);
  await observerSettled(win);
});

tabModelTask(async function every_page_browser_reaches_the_browsers_actors({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await assertInBrowsersGroup(tab.linkedBrowser, "an opened tab");

  const unloaded = expectOpened(
    gBrowser.addTrustedTab(PAGE2, {
      createLazyBrowser: true,
      skipAnimation: true,
    })
  );
  await selectTab(unloaded);
  await pageReady(unloaded.linkedBrowser, PAGE2);
  await assertInBrowsersGroup(unloaded.linkedBrowser, "a lazy tab once loaded");

  const copy = expectOpened(await gBrowser.duplicateTab(tab));
  await pageReady(copy.linkedBrowser, PAGE);
  await assertInBrowsersGroup(copy.linkedBrowser, "a duplicated tab");
  await observerSettled(win);
});

tabModelTask(async function every_tabs_browser_answers_getTabBrowser({
  win,
  gBrowser,
}) {
  const loaded = await openLoaded(PAGE, win);
  const unloaded = expectOpened(
    gBrowser.addTrustedTab(PAGE2, {
      createLazyBrowser: true,
      skipAnimation: true,
    })
  );
  for (const tab of gBrowser.tabs) {
    Assert.equal(
      tab.linkedBrowser.getTabBrowser(),
      gBrowser,
      `the tab at ${tab._tPos} answers with the window's tab model`
    );
  }
  Assert.ok(
    gBrowser.tabs.includes(loaded) && gBrowser.tabs.includes(unloaded),
    "a loaded tab and a lazy one among them"
  );
  await observerSettled(win);
});

tabModelTask(async function a_pages_dropdown_opens_in_the_selected_tab({
  win,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const shown = BrowserTestUtils.waitForSelectPopupShown(win);
  // As a click on it would, with the user's activation the picker needs.
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    SpecialPowers.wrap(content.document).notifyUserGestureActivation();
    content.document.getElementById("plan").showPicker();
  });
  const popup = await within(shown, 10_000, "the page's dropdown opening");
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  popup.hidePopup();
  await within(hidden, 10_000, "the dropdown closing");
  await observerSettled(win);
});

/**
 * Whether the address bar's open-tab list holds `url`, in the registry and
 * in the table `UrlbarProviderPlaces` joins to history.
 *
 * @param {string} url
 * @returns {Promise<boolean>}
 */
async function inOpenTabList(url) {
  const registered = UrlbarProviderOpenTabs.getOpenTabUrls(false).has(url);
  const rows =
    await UrlbarProviderOpenTabs.getDatabaseRegisteredOpenTabsForTests();
  const stored = rows.some(row => row.url == url);
  return registered && stored;
}

tabModelTask(async function the_open_tab_list_follows_each_tabs_page({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await TestUtils.waitForCondition(
    () => inOpenTabList(PAGE),
    "a loaded tab's page is in the open-tab list"
  );

  await loadIn(tab.linkedBrowser, ORG_PAGE);
  await TestUtils.waitForCondition(
    async () => (await inOpenTabList(ORG_PAGE)) && !(await inOpenTabList(PAGE)),
    "a navigation swaps the old page for the new one"
  );

  const lazyTab = expectOpened(
    gBrowser.addTrustedTab(NET_PAGE, {
      createLazyBrowser: true,
      skipAnimation: true,
    })
  );
  Assert.ok(!lazyTab.linkedPanel, "the second tab holds no browser yet");
  await TestUtils.waitForCondition(
    () => inOpenTabList(NET_PAGE),
    "a lazy tab's page is in the open-tab list"
  );

  BrowserTestUtils.removeTab(tab);
  BrowserTestUtils.removeTab(lazyTab);
  await TestUtils.waitForCondition(
    async () =>
      !(await inOpenTabList(ORG_PAGE)) && !(await inOpenTabList(NET_PAGE)),
    "closing the tabs takes their pages out"
  );
  await observerSettled(win);
});

tabModelTask(async function a_page_that_moves_on_in_place_updates_reader_view({
  win,
  gBrowser,
}) {
  const article = ROOT + "sval_reader_article.html";
  const tab = await openLoaded(article, win);
  await selectTab(tab);
  const button = win.document.getElementById("reader-mode-button");
  await TestUtils.waitForCondition(
    () => !button.hidden,
    "the reader button showing on the article"
  );

  // As a single-page app leaves an article for a page that is none,
  // without loading a document.
  await within(
    SpecialPowers.spawn(tab.linkedBrowser, [], () => {
      const { body } = content.document;
      body.textContent = "";
      content.history.pushState({}, "", "?list");
      // Reader View checks the page at its next paint after the parent hears
      // of the move (`AboutReaderChild.scheduleReadabilityCheckPostPaint`),
      // which can come after the emptied page's only paint. The page goes on
      // painting, as one that fills in its list does.
      let paints = 0;
      content.setInterval(() => {
        body.style.backgroundColor = paints++ % 2 ? "white" : "ivory";
      }, 50);
    }),
    10_000,
    "the page moving on"
  );
  await TestUtils.waitForCondition(
    () => button.hidden,
    "the reader button going with the article"
  );
  Assert.ok(!gBrowser.selectedBrowser.isArticle, "the page is no article");
  await observerSettled(win);
});

/**
 * Opens Responsive Design Mode on `tab` and resolves once its viewport shows.
 *
 * @param {Element} tab
 * @returns {Promise<object>} RDM's `ResponsiveUI` for the tab.
 */
async function openRDM(tab) {
  const ui = await within(
    ResponsiveUIManager.openIfNeeded(tab.documentGlobal, tab, {
      trigger: "test",
    }),
    20_000,
    "RDM opening"
  );
  await within(ui.initialized, 20_000, "RDM's viewport");
  return ui;
}

/**
 * @param {Element} tab
 * @returns {boolean} Whether `tab`'s page shows in RDM: its page box holds
 *   RDM's toolbar, and the page is told it is in RDM's pane.
 */
function inRDM(tab) {
  const browser = tab.linkedBrowser;
  const box = tab.documentGlobal.gBrowser.getBrowserContainer(browser);
  return (
    box.classList.contains("responsive-mode") &&
    !!box.querySelector(".rdm-toolbar") &&
    browser.browsingContext.inRDMPane
  );
}

tabModelTask(async function rdm_stays_with_its_tab_across_a_switch({ win }) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const ui = await openRDM(tab);
  Assert.ok(inRDM(tab), "the tab's page shows in RDM");
  Assert.equal(ui.getViewportBrowser(), tab.linkedBrowser, "its own page");

  const other = await openLoaded(ORG_PAGE, win);
  await selectTab(other);
  Assert.ok(!inRDM(other), "another tab's page keeps the window's size");
  Assert.ok(!ResponsiveUIManager.isActiveForTab(other), "with no RDM");

  await selectTab(tab);
  Assert.ok(inRDM(tab), "the first tab's page still shows in RDM");

  await within(
    ResponsiveUIManager.closeIfNeeded(win, tab),
    20_000,
    "RDM closing"
  );
  Assert.ok(ui.destroyed, "RDM closes");
  Assert.ok(!inRDM(tab), "and the page takes the window's size again");
  BrowserTestUtils.removeTab(other);
  BrowserTestUtils.removeTab(tab);
  await observerSettled(win);
});

tabModelTask(async function closing_or_unloading_the_tab_closes_rdm({
  win,
  gBrowser,
}) {
  const closing = await openLoaded(PAGE, win);
  await selectTab(closing);
  const closingUI = await openRDM(closing);
  BrowserTestUtils.removeTab(closing);
  Assert.ok(closingUI.destroyed, "RDM closes with its tab");

  const unloading = await openLoaded(PAGE, win);
  await selectTab(unloading);
  const unloadingUI = await openRDM(unloading);
  const other = await openLoaded(ORG_PAGE, win);
  await selectTab(other);
  Assert.ok(gBrowser.discardBrowser(unloading, true), "the page unloads");
  Assert.ok(unloadingUI.destroyed, "RDM closes with its tab's page");
  BrowserTestUtils.removeTab(other);
  BrowserTestUtils.removeTab(unloading);
  await observerSettled(win);
});

/**
 * Drags `tab`'s row out of every window and lets go, as a drag over the
 * desktop ends (`browser_sval_tab_drag_out.js`).
 *
 * @param {Element} tab
 */
function dragOutOfEveryWindow(tab) {
  const row = SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(tab));
  const wins = [...Services.wm.getEnumerator("navigator:browser")];
  const x = Math.max(...wins.map(w => w.screenX + w.outerWidth)) + 60;
  const dataTransfer = new DataTransfer();
  const send = (target, type, init) =>
    target.dispatchEvent(
      new DragEvent(type, {
        bubbles: true,
        cancelable: true,
        dataTransfer,
        ...init,
      })
    );
  send(row, "dragstart", {});
  send(document.documentElement, "dragleave", {
    clientX: -10,
    clientY: 40,
    screenX: window.mozInnerScreenX - 10,
    screenY: window.mozInnerScreenY + 40,
  });
  send(row, "dragend", { screenX: x, screenY: window.screenY + 60 });
}

tabModelTask(async function a_tab_dragged_out_leaves_rdm_behind({ win }) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const ui = await openRDM(tab);
  const opened = BrowserTestUtils.waitForNewWindow();
  dragOutOfEveryWindow(tab);
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  await selectedPageShown(peek);
  Assert.ok(ui.destroyed, "RDM closes as its tab leaves");
  const moved = peek.gBrowser.selectedTab;
  Assert.equal(
    moved.linkedBrowser.currentURI.spec,
    PAGE,
    "the Peek shows the page"
  );
  Assert.ok(!inRDM(moved), "at the Peek's own size");
  await observerSettled(win);
});
