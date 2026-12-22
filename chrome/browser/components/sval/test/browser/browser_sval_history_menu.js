/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * A History row's menu, Sval's own (`SvalMenu`): where to open the page,
 * its address, and taking it away, in that order. Under All Workspaces,
 * "Open in <Workspace>" names the Workspace of the page's latest visit, and
 * a page of this Workspace or none, or any page under This Workspace, has
 * no such item. A right click on an item runs nothing. Open in Quick Peek is
 * unavailable where Sval would open none. A private window offers no Peek
 * and no Forget. The menu stays inside a small window, and a click on a
 * row opens its page as Firefox's sidebar did.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { MENU_IDS, PANEL_URL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);
const { SvalVisitWorkspaces } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalVisitWorkspaces.sys.mjs"
);
const { QUICK_PEEK_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs"
);

const VISITED = "https://example.com/menu-page?utm_source=news&id=7";
const CLEAN = "https://example.com/menu-page?id=7";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await hideHistory();
    await PlacesUtils.history.clear();
    // Firefox notes the first Split.
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed");
  });
});

/**
 * Opens the row menu of `url`'s row.
 *
 * @param {Element} panel
 * @param {string} url
 * @returns {Promise<Element>} the open menu.
 */
async function rowMenu(panel, url) {
  const row = await rowElement(panel, `p:${url}`);
  await untilClickable(row, `${url}'s row`);
  return popupOpened(panel, "sval-history-row-menu", () => {
    for (const type of ["mousedown", "contextmenu"]) {
      EventUtils.synthesizeMouseAtCenter(
        row,
        { type, button: 2 },
        panel.documentGlobal
      );
    }
  });
}

/**
 * @param {Element} menu
 * @returns {string[]} The items shown, `-` for a divider.
 */
function shownItems(menu) {
  return [...menu.children]
    .filter(el => !el.hidden)
    .map(el =>
      el.localName === "menuseparator"
        ? "-"
        : el.getAttribute("data-sval-menu-id")
    );
}

/**
 * @param {Element} menu
 * @param {string} id
 * @returns {Element}
 */
function itemOf(menu, id) {
  return menu.querySelector(`[data-sval-menu-id="${id}"]`);
}

/**
 * A Workspace no window shows, removed when the task ends.
 *
 * @param {string} name
 * @returns {Promise<string>}
 */
async function otherWorkspace(name) {
  const id = crypto.randomUUID();
  await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    id,
    name,
    icon: null,
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (SvalPanel.nodes[id]) {
      await removeWorkspace(id);
    }
  });
  await SvalPanel.refresh();
  return id;
}

add_task(async function the_menu_lists_its_items_in_order() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  Assert.deepEqual(shownItems(menu), [
    MENU_IDS.openHere,
    MENU_IDS.peek,
    MENU_IDS.quickPeek,
    MENU_IDS.split,
    MENU_IDS.markup,
    "-",
    MENU_IDS.copy,
    MENU_IDS.copyClean,
    "-",
    MENU_IDS.delete,
    MENU_IDS.forget,
  ]);
  Assert.ok(
    !window.SvalSidebar.browser.contentDocument.getElementById("placesContext"),
    "Firefox's Places menu is not in the page"
  );
  await closePopup(menu);
});

add_task(async function open_in_names_the_pages_workspace() {
  const research = await otherWorkspace("Research");
  const at = Date.now() - 1000;
  await visit([{ uri: VISITED, title: "Menu page", visitDate: at }]);
  await SvalVisitWorkspaces.record([
    { url: VISITED, visitedAt: at, workspace: research },
  ]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  await choiceDrawn(panel.querySelector("#sval-history-scope"));
  await clickIn(
    panel.querySelector('#sval-history-scope > sval-choice-option[value="all"]')
  );
  await TestUtils.waitForCondition(() => panel.scope === "all", "All");
  let menu = await rowMenu(panel, VISITED);
  const there = itemOf(menu, MENU_IDS.openThere);
  Assert.ok(
    shownItems(menu).includes(MENU_IDS.openThere) && !there.disabled,
    "under All Workspaces a page of another Workspace can open there"
  );
  Assert.ok(
    there.getAttribute("label").includes("Research"),
    "naming the Workspace of its latest visit"
  );
  await closePopup(menu);

  const here = SvalWindowWorkspace.of(window).id;
  await visit([{ uri: VISITED, title: "Menu page", visitDate: at + 1 }]);
  await SvalVisitWorkspaces.record([
    { url: VISITED, visitedAt: at + 1, workspace: here },
  ]);
  menu = await rowMenu(panel, VISITED);
  Assert.ok(
    !shownItems(menu).includes(MENU_IDS.openThere),
    "a page of the window's Workspace has no other to open in"
  );
  await closePopup(menu);
});

add_task(async function this_workspace_offers_no_other_workspace() {
  // A page this Workspace visited, then Research last.
  const research = await otherWorkspace("Research");
  const here = SvalWindowWorkspace.of(window).id;
  const at = Date.now() - 1000;
  await visit([
    { uri: VISITED, title: "Menu page", visitDate: at },
    { uri: VISITED, title: "Menu page", visitDate: at + 1 },
  ]);
  await SvalVisitWorkspaces.record([
    { url: VISITED, visitedAt: at, workspace: here },
    { url: VISITED, visitedAt: at + 1, workspace: research },
  ]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  Assert.equal(panel.scope, "here", "the list shows This Workspace");
  const menu = await rowMenu(panel, VISITED);
  Assert.ok(
    !shownItems(menu).includes(MENU_IDS.openThere),
    "no Open in <Workspace> under This Workspace"
  );
  await closePopup(menu);
});

add_task(async function quick_peek_follows_its_setting() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.com/"),
    10_000,
    "a page to Quick Peek over"
  );
  Assert.ok(tab, "a page shows");
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  let menu = await rowMenu(panel, VISITED);
  Assert.ok(
    !itemOf(menu, MENU_IDS.quickPeek).disabled,
    "Quick Peek can open over the page"
  );
  await closePopup(menu);
  await SpecialPowers.pushPrefEnv({ set: [[QUICK_PEEK_PREF, false]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  menu = await rowMenu(panel, VISITED);
  const item = itemOf(menu, MENU_IDS.quickPeek);
  Assert.ok(!item.hidden, "with Quick Peek turned off, the item stays");
  Assert.ok(item.disabled, "and is unavailable");
  await closePopup(menu);
});

add_task(async function markup_opens_the_page_in_the_mode() {
  const { SvalMarkupUI } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs"
  );
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  const before = gBrowser.selectedTab;
  await chooseMenuItem(itemOf(menu, MENU_IDS.markup), menu, "Create Markup");
  await TestUtils.waitForCondition(
    () =>
      gBrowser.selectedTab !== before &&
      SvalMarkupUI.isOn(gBrowser.selectedBrowser),
    "the page opens in a tab of its own, in Markup"
  );
  is(
    gBrowser.selectedBrowser.currentURI.spec,
    VISITED,
    "the tab shows the row's page"
  );
  const opened = gBrowser.selectedTab;
  SvalMarkupUI.exit(gBrowser.selectedBrowser);
  await TestUtils.waitForCondition(
    () => !SvalMarkupUI.isOn(opened.linkedBrowser),
    "leaving Markup"
  );
  BrowserTestUtils.removeTab(opened);
});

add_task(async function copy_and_clean_copy_take_the_address() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  let menu = await rowMenu(panel, VISITED);
  await chooseMenuItem(itemOf(menu, MENU_IDS.copy), menu, "Copy Address");
  await TestUtils.waitForCondition(
    () => SpecialPowers.getClipboardData("text/plain") === VISITED,
    "the address is copied"
  );
  menu = await rowMenu(panel, VISITED);
  await chooseMenuItem(
    itemOf(menu, MENU_IDS.copyClean),
    menu,
    "Copy Clean Address"
  );
  await TestUtils.waitForCondition(
    () => SpecialPowers.getClipboardData("text/plain") === CLEAN,
    "the address is copied without its tracking parameters"
  );
});

add_task(async function delete_page_takes_it_out_of_history() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  await chooseMenuItem(itemOf(menu, MENU_IDS.delete), menu, "Delete Page");
  await TestUtils.waitForCondition(
    async () => !(await PlacesUtils.history.hasVisits(VISITED)),
    "the page is gone from history"
  );
  await TestUtils.waitForCondition(
    () => !panel.rows.some(row => row.url === VISITED),
    "and from the list"
  );
});

add_task(async function open_in_this_workspace_opens_a_tab() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, VISITED);
  await chooseMenuItem(
    itemOf(menu, MENU_IDS.openHere),
    menu,
    "Open in This Workspace"
  );
  const tab = await within(opened, 10_000, "a tab on the page");
  BrowserTestUtils.removeTab(tab);
});

add_task(async function split_with_this_tab_makes_a_split() {
  const viewed = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.org/"),
    10_000,
    "a tab on screen"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the tab filed");
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, VISITED);
  await chooseMenuItem(
    itemOf(menu, MENU_IDS.split),
    menu,
    "Split with This Tab"
  );
  const tab = await within(opened, 10_000, "a tab on the page");
  expectOpened(tab);
  await TestUtils.waitForCondition(
    () => tab.splitview && tab.splitview === viewed.splitview,
    "the page splits with the tab on screen"
  );
  Assert.ok(viewed, "the tab on screen stays");
});

add_task(async function forget_asks_sval_s_confirm() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  const opened = BrowserTestUtils.promiseAlertDialogOpen(
    null,
    "chrome://browser/content/sval/forget-site.xhtml",
    { isSubDialog: true }
  );
  await chooseMenuItem(
    itemOf(menu, MENU_IDS.forget),
    menu,
    "Forget About This Site…"
  );
  const dialog = await within(opened, 20_000, "the confirm showing");
  const doc = dialog.document;
  await TestUtils.waitForCondition(
    () => doc.querySelector('.sval-forget-row[data-part="history"]'),
    "it counts the site's history"
  );
  Assert.equal(
    doc.querySelector("sval-dialog").state,
    "forget",
    "Forget's confirm"
  );
  doc.querySelector('[data-button="cancel"]').click();
  await TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "Cancel closes it"
  );
  Assert.ok(
    await PlacesUtils.history.hasVisits(VISITED),
    "and forgets nothing"
  );
});

add_task(async function a_private_window_offers_no_peek_and_no_forget() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  const menu = await rowMenu(panel, VISITED);
  const shown = shownItems(menu);
  Assert.ok(!shown.includes(MENU_IDS.peek), "no Open in Peek");
  Assert.ok(!shown.includes(MENU_IDS.forget), "no Forget");
  Assert.ok(!shown.includes(MENU_IDS.openThere), "and no Workspace to open in");
  await closePopup(menu);
});

/**
 * Clicks `item` of the open `menu` as a person does: the pointer moves onto
 * it in steps, which highlights it, and a click runs it.
 *
 * @param {Element} item
 * @param {number} [button] The mouse button, the primary one by default.
 */
async function hoverAndClick(item, button = 0) {
  const box = item.getBoundingClientRect();
  const point = {
    screenX: item.screenX + box.width / 2,
    screenY: item.screenY + box.height / 2,
  };
  // Gecko lets the first move after a menu opens go by
  // (`gMenuJustOpenedOrClosedTime`). Each move waits for the item to hear
  // it: Linux and Windows hand over two moves sent together as one, the one
  // Gecko lets go by.
  await nativeMouse({
    type: "mousemove",
    screenX: point.screenX - 4,
    screenY: point.screenY,
    eventTargetToListen: item,
  });
  await nativeMouse({ type: "mousemove", ...point, eventTargetToListen: item });
  await TestUtils.waitForCondition(
    () => item.hasAttribute("_moz-menuactive"),
    "the hovered item is highlighted"
  );
  await nativeMouse({
    type: "click",
    button,
    ...point,
    eventTargetToListen: item,
    eventTypeToWait: "mouseup",
  });
}

add_task(async function a_menu_item_takes_a_hover_and_a_click() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  await moveWindowOnScreen(window);
  atTaskEnd(() => Services.xulStore.removeDocument(PANEL_URL));
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const groupBy = await popupOpened(panel, "sval-history-group-by-menu", () =>
    clickIn(panel.querySelector("#sval-history-group-by"))
  );
  await hoverAndClick(
    groupBy.querySelector('[data-sval-menu-id="group-none"]')
  );
  await TestUtils.waitForCondition(
    () => panel.groupBy === "none",
    "a click on a Group By item chooses it"
  );
  const menu = await rowMenu(panel, VISITED);
  await hoverAndClick(itemOf(menu, MENU_IDS.copy));
  await TestUtils.waitForCondition(
    () => SpecialPowers.getClipboardData("text/plain") === VISITED,
    "a click on a row's menu item runs it"
  );
});

add_task(async function a_right_click_on_a_menu_item_runs_nothing() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  await moveWindowOnScreen(window);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const menu = await rowMenu(panel, VISITED);
  await hoverAndClick(itemOf(menu, MENU_IDS.delete), 2);
  Assert.equal(menu.state, "open", "the menu stays open");
  Assert.ok(
    await PlacesUtils.history.hasVisits(VISITED),
    "and Delete Page did not run"
  );
  await closePopup(menu);
});

add_task(async function the_menu_stays_inside_a_small_window() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const win = await smallHistoryWindow();
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  const menu = await rowMenu(panel, VISITED);
  await checkInsideWindow(menu, win, "a row's menu");
  await closePopup(menu);
});

add_task(async function a_click_opens_the_page_in_a_new_tab() {
  await visit([{ uri: VISITED, title: "Menu page" }]);
  const page = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.org/"),
    10_000,
    "a page's tab loading"
  );
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, VISITED);
  await clickIn(row);
  const tab = await within(opened, 10_000, "the page opening");
  Assert.notEqual(tab, page, "in a new tab");
  BrowserTestUtils.removeTab(tab);
});
