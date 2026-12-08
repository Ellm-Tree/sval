/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Ctrl+Tab goes in order of use while `browser.ctrlTab.sortByRecentlyUsed`
 * is on and `browser.ctrlTab.disallowForScreenReaders` is not
 * (`SvalCtrlTab`), and by place otherwise, as the tab box answers it. A
 * window follows the setting as it opens and as it changes. Ctrl+Page Down
 * and Ctrl+Page Up go by place either way.
 */

const { SvalCtrlTab } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCtrlTab.sys.mjs"
);

const RECENT_PREF = "browser.ctrlTab.sortByRecentlyUsed";
const SCREEN_READER_PREF = "browser.ctrlTab.disallowForScreenReaders";

// The tab box records that Ctrl+Tab was used (`MozTabbox.handleEvent`).
registerCleanupFunction(() =>
  Services.prefs.clearUserPref("browser.engagement.ctrlTab.has-used")
);

/**
 * Opens a browser window and waits for its panel to start.
 *
 * @returns {Promise<Window>}
 */
async function openWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening"
  );
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the window closing"
      );
    }
  });
  await TestUtils.waitForCondition(
    () => win.SvalPanel?.initialized,
    "its panel starting"
  );
  await within(win.SvalPanel.started, 40_000, "its panel's startup");
  return win;
}

/**
 * Opens three tabs after the window's first, in that order, then shows the
 * first of them and then the second, so the tab used before the second is
 * the first.
 *
 * @param {Window} [win]
 * @returns {Promise<Element[]>} the three tabs.
 */
async function threeTabsUsed(win = window) {
  const tabs = [];
  for (let i = 0; i < 3; i++) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(win.gBrowser, "about:blank"),
        10_000,
        "a tab opening"
      )
    );
  }
  await selectTab(tabs[0]);
  await selectTab(tabs[1]);
  return tabs;
}

/**
 * @param {Element} tab
 * @returns {Element} the shown tab after `tab` by place, around the end.
 */
function nextByPlace(tab) {
  const tabs = tab.documentGlobal.gBrowser.visibleTabs;
  return tabs[(tabs.indexOf(tab) + 1) % tabs.length];
}

/**
 * Presses Ctrl+Tab in `win` and lets Ctrl go at once.
 *
 * @param {Window} win
 */
async function quickCtrlTab(win) {
  await keyOn(win, "KEY_Tab", "the window", { ctrlKey: true });
  await keyOn(win, "KEY_Control", "the window", { type: "keyup" });
  await switchDone(win);
}

add_task(async function a_window_follows_the_order_as_it_opens_and_changes() {
  await SpecialPowers.pushPrefEnv({ set: [[RECENT_PREF, false]] });
  const win = await openWindow();
  const ctrlTab = SvalCtrlTab.of(win);
  Assert.ok(!ctrlTab.inOrderOfUse, "a window opened with it off goes by place");
  const [first, second] = await threeTabsUsed(win);
  Assert.notEqual(nextByPlace(second), first, "the tabs stand apart");
  await quickCtrlTab(win);
  Assert.equal(
    win.gBrowser.selectedTab,
    nextByPlace(second),
    "Ctrl+Tab goes to the next tab by place"
  );

  await selectTab(first);
  await selectTab(second);
  await SpecialPowers.popPrefEnv();
  Assert.ok(ctrlTab.inOrderOfUse, "turned on, the open window goes by use");
  await quickCtrlTab(win);
  Assert.equal(
    win.gBrowser.selectedTab,
    first,
    "Ctrl+Tab goes back to the tab used before"
  );
});

add_task(async function the_screen_reader_setting_keeps_ctrl_tab_by_place() {
  await SpecialPowers.pushPrefEnv({ set: [[SCREEN_READER_PREF, true]] });
  const win = await openWindow();
  Assert.ok(
    !SvalCtrlTab.of(win).inOrderOfUse,
    "a window opened with it set goes by place"
  );
  const [first, second] = await threeTabsUsed(win);
  Assert.notEqual(nextByPlace(second), first, "the tabs stand apart");
  await quickCtrlTab(win);
  Assert.equal(
    win.gBrowser.selectedTab,
    nextByPlace(second),
    "Ctrl+Tab goes to the next tab by place"
  );

  // The window open before it was set reads it with the order's own
  // setting, as that changes.
  const ctrlTab = SvalCtrlTab.of(window);
  await SpecialPowers.pushPrefEnv({ set: [[RECENT_PREF, false]] });
  await SpecialPowers.popPrefEnv();
  Assert.ok(!ctrlTab.inOrderOfUse, "an open window goes by place too");
  await SpecialPowers.popPrefEnv();
  await SpecialPowers.pushPrefEnv({ set: [[RECENT_PREF, false]] });
  await SpecialPowers.popPrefEnv();
  Assert.ok(ctrlTab.inOrderOfUse, "and by use again once it is cleared");
});

add_task(async function ctrl_page_down_and_up_go_by_place() {
  Assert.ok(
    SvalCtrlTab.of(window).inOrderOfUse,
    "Ctrl+Tab goes by use to begin with"
  );
  const [, second] = await threeTabsUsed();
  const next = nextByPlace(second);

  await keyOn(window, "KEY_PageDown", "the window", { ctrlKey: true });
  await switchDone();
  Assert.equal(gBrowser.selectedTab, next, "Ctrl+Page Down selects the next");
  await keyOn(window, "KEY_PageUp", "the window", { ctrlKey: true });
  await switchDone();
  Assert.equal(gBrowser.selectedTab, second, "Ctrl+Page Up the previous");
  Assert.ok(!SvalCtrlTab.of(window).isOpen, "and no switcher opens");
});
