/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * The sidebar's frame (`SvalSidebar`): its edge, the one width this device
 * keeps for it, the windows it comes back in and the ones it stays out of,
 * and View › Sidebar.
 */

const WIDTH_PREF = "browser.sval.sidebar.width";
const HISTORY = "viewHistorySidebar";

function box(win = window) {
  return win.document.getElementById("sval-sidebar");
}

function edge(win = window) {
  return box(win).querySelector(":scope > .sval-sidebar-resizer");
}

function drawnWidth(win = window) {
  return Math.round(box(win).getBoundingClientRect().width);
}

/**
 * Shows History in `win`, slid in.
 *
 * @param {Window} [win]
 */
async function showHistory(win = window) {
  await within(win.SvalSidebar.show(HISTORY), 10_000, "History showing");
  await TestUtils.waitForCondition(
    () => !box(win).hasAttribute("sval-overlay"),
    "History sliding in"
  );
}

add_task(async function the_edge_resizes_the_sidebar_for_every_window() {
  atTaskEnd(() => Services.prefs.clearUserPref(WIDTH_PREF));
  await showHistory();
  atTaskEnd(() => within(window.SvalSidebar.hide(), 10_000, "History closing"));
  const start = drawnWidth();
  edge().focus();
  Assert.equal(
    edge().getAttribute("aria-valuenow"),
    String(start),
    "the edge says the sidebar's width"
  );
  // The sidebar stands right of the page, so Left widens it.
  await keyOn(edge(), "KEY_ArrowLeft", "the sidebar's edge");
  await TestUtils.waitForCondition(
    () => Services.prefs.getIntPref(WIDTH_PREF, 0) === start + 16,
    "Left widens a right-hand sidebar, and the width is kept"
  );
  Assert.equal(drawnWidth(), start + 16, "the sidebar is drawn 16px wider");

  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window"
  );
  await showHistory(win);
  Assert.equal(drawnWidth(win), start + 16, "another window takes the width");
  await within(win.SvalSidebar.hide(), 10_000, "its History closing");
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  await within(SimpleTest.promiseFocus(window), 10_000, "this window active");

  edge().focus();
  await keyOn(edge(), "KEY_Enter", "the sidebar's edge");
  await TestUtils.waitForCondition(
    () => !Services.prefs.prefHasUserValue(WIDTH_PREF),
    "Enter forgets the width"
  );
  Assert.equal(drawnWidth(), start, "and the sidebar takes its default");
});

add_task(async function a_double_click_puts_back_the_default_width() {
  atTaskEnd(() => Services.prefs.clearUserPref(WIDTH_PREF));
  await showHistory();
  atTaskEnd(() => within(window.SvalSidebar.hide(), 10_000, "History closing"));
  const start = drawnWidth();
  Services.prefs.setIntPref(WIDTH_PREF, start + 40);
  Assert.equal(drawnWidth(), start + 40, "the sidebar takes the kept width");
  // The edge is a focusable separator the arrow keys move, which the
  // checker does not count among interactive roles.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  try {
    await clickOn(edge(), "the sidebar's edge", { clickCount: 2 });
  } finally {
    AccessibilityUtils.resetEnv();
  }
  await TestUtils.waitForCondition(
    () => !Services.prefs.prefHasUserValue(WIDTH_PREF),
    "a double-click forgets the width"
  );
  Assert.equal(drawnWidth(), start, "and the sidebar takes its default");
});

/**
 * A sidebar shown again as it starts to close stays in the window, and
 * closes when asked next. A close waits for the page's color before it
 * slides, so a show in that moment comes before the box has moved.
 */
add_task(async function a_sidebar_shown_again_as_it_closes_stays_shown() {
  await showHistory();
  atTaskEnd(() => within(window.SvalSidebar.hide(), 10_000, "History closing"));

  // The slide a close starts, and every slide after it, ends with the box
  // at rest, which only a mutation can tell from one that never started.
  const atRest = new Promise(resolve => {
    const watch = new MutationObserver(() => {
      if (!box().hasAttribute("sval-sliding")) {
        watch.disconnect();
        resolve();
      }
    });
    watch.observe(box(), { attributeFilter: ["sval-sliding"] });
  });
  window.SvalSidebar.hide();
  await within(window.SvalSidebar.show(HISTORY), 10_000, "History again");
  await within(atRest, 10_000, "the sidebar at rest");
  Assert.ok(window.SvalSidebar.isOpen, "History is showing");
  Assert.ok(
    !box().hidden && !box().hasAttribute("sval-collapsed"),
    "and stands in the window"
  );

  window.SvalSidebar.hide();
  window.SvalSidebar.show(HISTORY);
  await within(window.SvalSidebar.hide(), 10_000, "History closing at last");
  Assert.ok(box().hidden, "the sidebar is out of the window");
});

/**
 * A person who leaves Markup for History before Markup's page has loaded
 * gets History's page, and keeps it.
 */
add_task(async function history_stays_after_a_sidebar_left_as_it_loads() {
  await openPage(PAGE);
  await showHistory();
  atTaskEnd(() => within(window.SvalSidebar.hide(), 10_000, "History closing"));
  const { browser } = window.SvalSidebar;
  const pages = [];
  const heard = () => pages.push(browser.contentDocument.location.href);
  browser.addEventListener("load", heard, true);
  atTaskEnd(() => browser.removeEventListener("load", heard, true));

  // Markup's page is still on its way when the person goes back to History.
  const markup = window.SvalSidebar.show("viewMarkupSidebar");
  window.SvalSidebar.hide();
  await showHistory();
  await within(markup, 10_000, "Markup's show ending");
  await TestUtils.waitForCondition(
    () => pages.at(-1) === "chrome://browser/content/sval/history-panel.html",
    "History's own page is the last to load"
  );
  Assert.equal(window.SvalSidebar.currentID, HISTORY, "History shows");
});

add_task(async function a_new_window_opens_with_the_sidebar_closed() {
  await showHistory();
  atTaskEnd(() => within(window.SvalSidebar.hide(), 10_000, "History closing"));
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ opener: window }),
    20_000,
    "a window opened from this one"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  Assert.ok(!win.SvalSidebar.isOpen, "it opens with no sidebar");
  Assert.ok(box(win).hidden, "and shows none");
});

add_task(async function a_restored_window_shows_the_sidebar_it_had() {
  await showHistory();
  Assert.deepEqual(
    window.SvalSidebar.sessionState(),
    { command: HISTORY },
    "the session keeps the sidebar showing"
  );
  await within(window.SvalSidebar.hide(), 10_000, "History closing");
  Assert.equal(
    window.SvalSidebar.sessionState(),
    null,
    "and nothing once it closes"
  );

  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  win.SvalSidebar.restore({ command: HISTORY });
  await TestUtils.waitForCondition(
    () =>
      win.SvalSidebar.currentID === HISTORY &&
      win.SvalSidebar.browser.contentDocument?.querySelector(
        "sval-history-panel"
      ),
    "restoring it shows History"
  );
  Assert.ok(!box(win).hasAttribute("sval-overlay"), "in place, with no slide");
  await within(win.SvalSidebar.hide(), 10_000, "its History closing");
});

add_task(async function view_sidebar_lists_history_and_extensions_sidebars() {
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      browser_specific_settings: { gecko: { id: "view-sidebar@sval.invalid" } },
      name: "Notes",
      sidebar_action: {
        default_panel: "panel.html",
        open_at_install: false,
      },
    },
    files: { "panel.html": "<!doctype html><title>Notes</title>" },
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  const menu = document.getElementById("viewSidebarMenu");
  menu.dispatchEvent(new Event("popupshowing", { bubbles: true }));
  const items = [...menu.children].filter(item => !item.hidden);
  Assert.deepEqual(
    items.map(item => item.getAttribute("label")),
    ["History", "Notes"],
    "it lists History and the extension's sidebar, and nothing blank"
  );
  // macOS checks an item that has the attribute, even one set to "false".
  Assert.ok(
    items.every(item => !item.hasAttribute("checked")),
    "neither is checked while no sidebar shows"
  );
});
