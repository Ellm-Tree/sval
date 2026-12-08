/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Ctrl+Tab goes to the tab used before this one (`SvalCtrlTab`, on by default
 * in Sval), and Ctrl+Shift+Tab, which in Firefox's order of use would open a
 * list of all tabs that Sval has no strip to open from, goes to the previous
 * tab.
 */

const { SvalCtrlTab } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCtrlTab.sys.mjs"
);

// Firefox records that Ctrl+Tab was used (the tab box's CYCLE_TABS
// handling, `MozTabbox.handleEvent`).
registerCleanupFunction(() =>
  Services.prefs.clearUserPref("browser.engagement.ctrlTab.has-used")
);

/**
 * @returns {Promise<object[]>} three tabs after the first, opened in order, so
 *   the last is selected.
 */
async function threeTabs() {
  const tabs = [];
  for (let i = 0; i < 3; i++) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
        10_000,
        "a tab opening"
      )
    );
  }
  return tabs;
}

add_task(async function ctrl_tab_goes_to_the_tab_used_last() {
  Assert.ok(
    Services.prefs.getBoolPref("browser.ctrlTab.sortByRecentlyUsed"),
    "Sval orders Ctrl+Tab by use"
  );
  const [a, b, c] = await threeTabs();
  await selectTab(a);
  await selectTab(c);

  // The switcher marks the window's root while it shows.
  const marks = new MutationObserver(() => {});
  marks.observe(document.documentElement, {
    attributeFilter: ["sval-tab-switcher-open"],
  });
  EventUtils.synthesizeKey("KEY_Tab", { ctrlKey: true });
  EventUtils.synthesizeKey("KEY_Control", { type: "keyup" });
  await switchDone(window);
  Assert.equal(
    marks.takeRecords().length,
    0,
    "a quick press flips back without showing the switcher"
  );
  marks.disconnect();
  Assert.equal(gBrowser.selectedTab, a, "Ctrl+Tab goes back to the last used");
  Assert.notEqual(gBrowser.selectedTab, b, "past the tab beside it");
  Assert.ok(!SvalCtrlTab.of(window).isOpen, "and its list is closed");
});

add_task(async function ctrl_shift_tab_goes_to_the_previous_tab() {
  const [a, b, c] = await threeTabs();
  await selectTab(a);
  await selectTab(c);

  EventUtils.synthesizeKey("KEY_Tab", { ctrlKey: true, shiftKey: true });
  await switchDone(window);
  Assert.equal(gBrowser.selectedTab, b, "Ctrl+Shift+Tab goes one tab back");
  Assert.ok(!SvalCtrlTab.of(window).isOpen, "and opens no list");
});
