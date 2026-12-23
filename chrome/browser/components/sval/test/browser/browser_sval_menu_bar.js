/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * The menu bar's Workspaces, Favorites and Tab menus (`SvalMenuBar`), each
 * running the panel's commands, and the tabs sharing devices in View.
 *
 * A menu's popup is shown here with a `popupshowing` that does not bubble:
 * the menu bar's autohide takes a real one there as the menu bar opening
 * (`AutoHideMenubar`), and macOS draws these menus natively, where a test
 * cannot open them.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

const { MODE_KEYS, NEW_WORKSPACE_KEY, PANEL_MENU_ITEM_ID } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
  );

const { SvalArchive } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
);

add_setup(pinsSetup);

// The Tab menu's Archive and Never Archive act through the profile's own
// Archive, which startup starts (`SvalSession`).
add_setup(async function the_profiles_archive_runs() {
  await within(
    SvalArchive.startFor(SvalPanel.engine),
    10_000,
    "the profile's Archive"
  );
});

/**
 * @param {string} id A popup's id.
 * @returns {Element} the popup, filled as it is about to show.
 */
function showing(id) {
  const popup = document.getElementById(id);
  popup.dispatchEvent(new Event("popupshowing"));
  return popup;
}

/**
 * @param {Element} popup
 * @returns {string[]} the entries it shows: an entry's id, else a command's
 *   id in the menu, else its label, which names a page or a workspace, and
 *   "-" for a separator.
 */
function entries(popup) {
  return Array.from(popup.children)
    .filter(el => !el.hidden)
    .map(el => {
      if (el.localName === "menuseparator") {
        return "-";
      }
      // A workspace's, a page's and a favorite's entries are named by what
      // they hold.
      const command = el.dataset.guid
        ? null
        : el.getAttribute("data-sval-menu-id");
      return el.id || (command && !command.includes(":") ? command : el.label);
    });
}

/** @returns {Promise<object>} a tab of the workspace, selected. */
async function aTab() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE),
    10_000,
    "a tab opening"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  return tab;
}

add_task(async function workspaces_lists_and_switches() {
  const { home, work } = pinsFixture;
  const popup = showing("sval-workspaces-menu-popup");
  const fresh = popup.firstElementChild;
  Assert.equal(fresh.id, "sval-menu-new-workspace", "New Workspace first");
  Assert.equal(fresh.getAttribute("key"), NEW_WORKSPACE_KEY, "on its key");
  Assert.ok(!fresh.hasAttribute("disabled"), "offered");
  const toggle = document.getElementById(PANEL_MENU_ITEM_ID);
  Assert.equal(toggle.parentNode, popup, "the panel's toggle is here");
  const container = document.getElementById("sval-panel-container");
  Assert.equal(
    toggle.dataset.panel,
    container.hasAttribute("sval-collapsed") ? "hidden" : "shown",
    "named for what it will do"
  );
  const entry = id => menuItem({ popup }, `workspace:${id}`);
  const nameOf = id => SvalPanel.nodes[id].content.name;
  Assert.equal(entry(home)?.label, nameOf(home), "each workspace by name");
  Assert.equal(entry(work)?.label, nameOf(work));
  Assert.equal(entry(home).getAttribute("checked"), "true", "this window's");
  Assert.ok(!entry(work).hasAttribute("checked"));
  Assert.ok(
    entries(popup).includes("edit"),
    "with the workspace menu's commands"
  );

  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(home);
  });
  entry(work).doCommand();
  await TestUtils.waitForCondition(
    () => SvalWindowWorkspace.of(window).id === work,
    "choosing Work shows it"
  );
  showing("sval-workspaces-menu-popup");
  Assert.equal(
    entry(work).getAttribute("checked"),
    "true",
    "and checks it the next time"
  );
});

/**
 * Agents' workspaces follow the user's under a caption, in a menu for each
 * app, each entry named for its task, as the switcher lists them.
 */
add_task(async function workspaces_groups_agents_by_app() {
  const add = async (task, app) => {
    const id = await SvalPanel.engine.mutate({
      kind: "addAgentWorkspace",
      name: task,
      agentLabel: app,
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    atTaskEnd(() => removeWorkspace(id));
    return id;
  };
  const first = await add("Fix the login page", "Agent One");
  const second = await add("Compare laptop prices", "Agent One");
  const other = await add("Read the docs", "Agent Two");
  await SvalPanel.refresh();

  const popup = showing("sval-workspaces-menu-popup");
  const caption = popup.querySelector(":scope > [data-agents-caption]");
  Assert.ok(caption?.hasAttribute("disabled"), "a caption no one can choose");
  const apps = Array.from(
    popup.querySelectorAll(":scope > menu[data-agent-app]")
  );
  Assert.deepEqual(
    apps.map(el => el.dataset.agentApp),
    ["Agent One", "Agent Two"],
    "a menu for each app"
  );
  Assert.ok(
    apps.every(
      el =>
        el.compareDocumentPosition(caption) & Node.DOCUMENT_POSITION_PRECEDING
    ),
    "under the caption"
  );
  const inApp = (app, id) =>
    menuItem({ popup: app.menupopup }, `workspace:${id}`);
  Assert.ok(inApp(apps[0], first) && inApp(apps[0], second), "the app's own");
  Assert.ok(inApp(apps[1], other), "and the other app's in its menu");
  Assert.ok(
    inApp(apps[0], second).label.startsWith("Compare laptop prices"),
    "each named for its task"
  );
  Assert.notStrictEqual(
    menuItem({ popup }, `workspace:${first}`)?.parentNode,
    popup,
    "none listed outside its app"
  );
});

/** Favorites lists no pin, of this workspace or another (pins spec §8.2). */
add_task(async function favorites_lists_favorites_without_pins() {
  const { store, work } = pinsFixture;
  const pinned = await pinFavorite(PAGE, "Pinned page");
  const elsewhere = await pinFavorite(PAGE2, "Work pin");
  await store.setPinScope(elsewhere, [work]);
  await pinFavorite(LINKS_PAGE, "Plain favorite", { pin: false });
  await untilPinShows(pinned);

  const popup = showing("sval-favorites-menubar-popup");
  Assert.deepEqual(
    entries(popup),
    ["sval-menu-favorite-page", "-", "Plain favorite"],
    "the page's item, then Favorites without the pins"
  );
});

add_task(async function tab_acts_on_the_selected_tab() {
  forgetFavorites();
  const tab = await aTab();
  const popup = showing("sval-tab-menu-popup");
  Assert.deepEqual(
    entries(popup),
    [
      "sval-menu-reopen-tab",
      "-",
      "sval-menu-copy-address",
      "sval-menu-copy-clean-address",
      "duplicate",
      "rename",
      "pin",
      "pinHere",
      "moveBefore",
      "moveAfter",
      "moveToGroup",
      "moveToWorkspace",
      "moveToPeek",
      "copyMarkdownLink",
      "-",
      "isolateTab",
      "unload",
      "keepLoaded",
      "-",
      "createSplit",
      "addToSplit",
      "-",
      "archive",
      "neverArchive",
      "-",
      "sval-menu-element-picker",
      "sval-menu-snip",
      "sval-menu-site-style",
      "sval-menu-markup",
      "sval-menu-screenshot",
    ],
    "Copy Address and Copy Clean Address, the row menu's entries for one tab, then the page's tools"
  );
  for (const id of Object.values(MODE_KEYS)) {
    Assert.ok(
      popup.querySelector(`menuitem[key="${id}"]`),
      `a mode's item names ${id}`
    );
  }

  Assert.equal(
    menuItem({ popup }, "pin").dataset.pinned,
    "false",
    "a tab is offered Pin Tab"
  );
  menuItem({ popup }, "pin").doCommand();
  await TestUtils.waitForCondition(
    () => rowGuids().length === 1 && selectedPinGuid() === rowGuids()[0],
    "Pin Tab pins it, selected"
  );
  Assert.ok(isPin(tab), "the tab is the pin's page");

  showing("sval-tab-menu-popup");
  Assert.deepEqual(
    entries(popup),
    [
      "sval-menu-reopen-tab",
      "-",
      "sval-menu-copy-address",
      "sval-menu-copy-clean-address",
      "pin",
      "unpin",
      "-",
      "sval-menu-element-picker",
      "sval-menu-snip",
      "sval-menu-site-style",
      "sval-menu-markup",
      "sval-menu-screenshot",
    ],
    "a selected pin is offered Copy Address, Move Pin to Favorites and Unpin"
  );
  Assert.equal(
    menuItem({ popup }, "pin").dataset.pinned,
    "true",
    "Pin Tab's item moves the pin to Favorites"
  );
  menuItem({ popup }, "unpin").doCommand();
  // The tab takes its node id before the engine holds its node, and the Tab
  // menu acts on the selected tab's drawn row, so Pin Tab waits for the row.
  await TestUtils.waitForCondition(
    () =>
      !rowGuids().length &&
      drawnIds().includes(SvalPanel.observer.nodeIdFor(tab)),
    "Unpin makes the pin's page a tab again, drawn in the tree"
  );
  Assert.ok(!isPin(tab), "no pin's page");

  showing("sval-tab-menu-popup");
  Assert.ok(menuItem({ popup }, "unpin").hidden, "a tab has no Unpin");
  menuItem({ popup }, "pin").doCommand();
  await TestUtils.waitForCondition(
    () => rowGuids().length === 1 && selectedPinGuid() === rowGuids()[0],
    "Pin Tab pins it again"
  );
  showing("sval-tab-menu-popup");
  menuItem({ popup }, "pin").doCommand();
  await TestUtils.waitForCondition(
    () => !rowGuids().length,
    "Move Pin to Favorites takes the pin from the row"
  );
});

add_task(async function tab_reopens_the_tab_closed_last() {
  const { SvalHistorySidebar } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
  );
  for (const { closedId } of SvalHistorySidebar.closedTabs(window)) {
    SvalHistorySidebar.deleteClosed(window, closedId);
  }
  Assert.equal(
    SvalHistorySidebar.closedTabs(window).length,
    0,
    "no tab is closed"
  );
  const popup = showing("sval-tab-menu-popup");
  const item = popup.querySelector("#sval-menu-reopen-tab");
  Assert.ok(
    !item.hasAttribute("command"),
    "the item has no command element, whose enabled state macOS would show"
  );
  Assert.equal(
    item.getAttribute("key"),
    "key_restoreLastClosedTabOrWindowOrSession"
  );
  Assert.ok(item.disabled, "the item is disabled while no tab is closed");

  const tab = await aTab();
  BrowserTestUtils.removeTab(tab);
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  showing("sval-tab-menu-popup");
  Assert.ok(!item.disabled, "the item is enabled once a tab is closed");

  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  item.doCommand();
  const { target: reopened } = await within(
    opened,
    10_000,
    "the tab reopening"
  );
  await pageReady(reopened.linkedBrowser, PAGE);
  Assert.equal(gBrowser.selectedTab, reopened, "the reopened tab is selected");
  BrowserTestUtils.removeTab(reopened);
});

add_task(async function tab_takes_a_screenshot() {
  const { ScreenshotsUtils, UIPhases } = ChromeUtils.importESModule(
    "moz-src:///browser/components/screenshots/ScreenshotsUtils.sys.mjs"
  );
  const tab = await aTab();
  const popup = showing("sval-tab-menu-popup");
  const item = popup.querySelector("#sval-menu-screenshot");
  Assert.equal(item.getAttribute("command"), "Browser:Screenshot");
  Assert.equal(item.getAttribute("key"), "key_screenshot");

  const browser = tab.linkedBrowser;
  item.doCommand();
  await within(
    TestUtils.waitForCondition(
      () => ScreenshotsUtils.getUIPhase(browser) !== UIPhases.CLOSED,
      "the screenshot tool opens"
    ),
    10_000,
    "the screenshot tool opening"
  );
  ScreenshotsUtils.exit(browser);
  await within(
    TestUtils.waitForCondition(
      () => ScreenshotsUtils.getUIPhase(browser) === UIPhases.CLOSED,
      "the screenshot tool closes"
    ),
    10_000,
    "the screenshot tool closing"
  );

  await SpecialPowers.pushPrefEnv({
    set: [["screenshots.browser.component.enabled", false]],
  });
  showing("sval-tab-menu-popup");
  Assert.ok(item.hidden, "the item hides where screenshots are turned off");
  await SpecialPowers.popPrefEnv();
});

/**
 * The Tab menu's Archive and Never Archive are the row menu's, named and
 * checked alike for the tab on screen.
 */
add_task(async function tab_archives_and_marks_the_selected_tab() {
  const tab = await aTab();
  const id = taggedId(tab);
  const popup = showing("sval-tab-menu-popup");
  const archive = menuItem({ popup }, "archive");
  const never = menuItem({ popup }, "neverArchive");
  Assert.equal(archive.dataset.takes, "tab", "Archive is named for a tab");
  Assert.ok(!never.hasAttribute("checked"), "Never Archive is clear");

  const rowMenu = await rightClickOpens(
    SvalPanel._rowElementFor(id),
    SvalPanel._els.contextMenu
  );
  Assert.equal(
    menuItem({ popup: rowMenu }, "archive").getAttribute("label"),
    archive.getAttribute("label"),
    "with the row menu's label"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(rowMenu, "hidden");
  rowMenu.hidePopup();
  await within(hidden, 10_000, "the row menu hiding");

  // The menu reads the panel's copy of the tree, which its next redraw
  // brings up to the engine's.
  const marked = async () => {
    const holds = nodes => nodes[id]?.lifecycle?.never_archive === true;
    const inTree = holds((await SvalPanel.engine.tree()).nodes);
    return inTree === holds(SvalPanel.nodes) ? inTree : undefined;
  };
  never.doCommand();
  await TestUtils.waitForCondition(
    async () => (await marked()) === true,
    "Never Archive marks the tab"
  );
  showing("sval-tab-menu-popup");
  Assert.ok(never.hasAttribute("checked"), "and then shows checked");
  never.doCommand();
  await TestUtils.waitForCondition(
    async () => (await marked()) === false,
    "choosing it again clears the mark"
  );
});

/**
 * The tabs using a camera, microphone or screen are listed in View on every
 * platform (`webrtcUI.updateGlobalIndicator`), under a line that shows only
 * with them.
 */
add_task(async function view_lists_the_tabs_sharing_devices() {
  const { webrtcUI } = ChromeUtils.importESModule(
    "resource:///modules/webrtcUI.sys.mjs"
  );
  const view = document.getElementById("menu_viewPopup");
  // As webrtcUI records a tab capturing its microphone.
  const browser = gBrowser.selectedBrowser;
  webrtcUI.perTabIndicators.set(browser, { showMicrophoneIndicator: true });
  try {
    webrtcUI.updateGlobalIndicator();
    const menu = document.getElementById("tabSharingMenu");
    Assert.equal(menu.parentNode, view, "the menu is in View");
    showing("menu_viewPopup");
    Assert.ok(!menu.hidden, "it shows while a tab shares");
    Assert.ok(
      !menu.previousElementSibling.hidden,
      "a line sets it apart from View's own items"
    );
  } finally {
    webrtcUI.perTabIndicators.delete(browser);
    webrtcUI.updateGlobalIndicator();
  }
  showing("menu_viewPopup");
  Assert.ok(
    document.getElementById("tabSharingMenu").hidden,
    "it goes once nothing shares"
  );
  Assert.equal(
    [...view.children].findLast(child => !child.hidden).localName,
    "menuitem",
    "View ends on an item"
  );
});
