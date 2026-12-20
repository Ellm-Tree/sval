/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * What the menu bar holds (`SvalMenuBar`): the items Sval keeps, by the ids
 * macOS, Settings' Keyboard shortcuts, DevTools and extensions reach for,
 * each on its key; the items Sval drops; the items Sval names itself;
 * History's pages of the window's Workspace alone; and, on macOS, the same
 * bar in a window that is not a browser window.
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

ChromeUtils.defineESModuleGetters(this, {
  PlacesTestUtils: "resource://testing-common/PlacesTestUtils.sys.mjs",
});

const { SvalVisitWorkspaces } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalVisitWorkspaces.sys.mjs"
);
const { NEW_WORKSPACE_MENU_ITEM_ID, FAVORITE_PAGE_MENU_ITEM_ID } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalMenuBar.sys.mjs"
  );
const { MENU_BAR_OVERFLOW_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBarOverflow.sys.mjs"
);
const {
  COPY_ADDRESS_MENU_ITEM_ID,
  COPY_CLEAN_ADDRESS_MENU_ITEM_ID,
  NEW_PEEK_MENU_ITEM_ID,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
);

const IS_MAC = AppConstants.platform == "macosx";

/** The menus, in the order the bar shows them. */
const MENUS = [
  "file-menu",
  "edit-menu",
  "view-menu",
  "sval-workspaces-menu",
  "sval-favorites-menubar",
  "history-menu",
  "sval-tab-menu",
  "tools-menu",
  ...(IS_MAC ? ["windowMenu"] : []),
  "helpMenu",
];

/**
 * Items of Firefox's the bar keeps, by the ids Gecko and Firefox find them
 * by, each with the `<key>` it names, or null.
 */
const KEPT = {
  menu_newNavigatorTab: "key_newNavigatorTab",
  menu_newNavigator: "key_newNavigator",
  menu_newPrivateWindow: "key_privatebrowsing",
  menu_openLocation: "focusURLBar",
  menu_openFile: "openFileKb",
  menu_close: "key_close",
  menu_savePage: "key_savePage",
  menu_print: "printKb",
  menu_importFromAnotherBrowser: null,
  menu_FileQuitItem: "key_quitApplication",
  menu_undo: "key_undo",
  menu_redo: "key_redo",
  menu_cut: "key_cut",
  menu_copy: "key_copy",
  menu_paste: "key_paste",
  menu_delete: "key_delete",
  menu_selectAll: "key_selectAll",
  menu_find: "key_find",
  menu_findAgain: "key_findAgain",
  "textfieldDirection-swap": "key_switchTextDirection",
  viewSidebarMenuMenu: null,
  viewFullZoomMenu: null,
  menu_zoomEnlarge: "key_fullZoomEnlarge",
  menu_zoomReduce: "key_fullZoomReduce",
  menu_zoomReset: "key_fullZoomReset",
  "repair-text-encoding": null,
  menu_readerModeItem: "key_toggleReaderMode",
  "documentDirection-swap": null,
  menu_showAllHistory: "showAllHistoryKb",
  sanitizeItem: "key_sanitize",
  historyUndoMenu: null,
  menu_openDownloads: "key_openDownloads",
  menu_openAddons: "key_openAddons",
  browserToolsMenu: null,
  menu_taskManager: "key_aboutProcesses",
  menu_pageSource: "key_viewSource",
  menu_openHelp: null,
  helpSafeMode: null,
  aboutName: null,
  helpPolicySupport: null,
  ...(IS_MAC
    ? {
        enterFullScreenItem: "key_enterFullScreen",
        exitFullScreenItem: "key_exitFullScreen",
        menu_preferences: "key_preferencesCmdMac",
        menu_settings: "key_preferencesCmdMac",
        menu_mac_services: null,
        menu_mac_hide_app: "key_hideThisAppCmdMac",
        menu_mac_hide_others: "key_hideOtherAppsCmdMac",
        menu_mac_show_all: null,
      }
    : {
        fullScreenItem: "key_enterFullScreen",
        menu_sendLink: null,
        menu_preferences: null,
      }),
};

/** Popups and separators other code finds by id. */
const KEPT_ELEMENTS = [
  "menu_FilePopup",
  "menu_FileQuitSeparator",
  "menu_EditPopup",
  "menu_viewPopup",
  "viewSidebarMenu",
  "historyMenuPopup",
  "historyUndoPopup",
  "menu_ToolsPopup",
  "devToolsSeparator",
  "menuWebDeveloperPopup",
  "menu_HelpPopup",
  "aboutSeparator",
  ...(IS_MAC ? ["windowPopup", "sep-window-list"] : []),
];

/** Firefox's items Sval leaves out of the bar. */
const DROPPED = [
  "menu_newUserContext",
  "menu_closeWindow",
  "menu_printSetup",
  "goOfflineMenuitem",
  "menu_FileRestartItem",
  "viewToolbarsMenu",
  "pageStyleMenu",
  "toggle_zoom",
  "menu_showAllTabs",
  "menu_searchHistory",
  "sync-tabs-menuitem",
  "historyRestoreLastSession",
  "hiddenTabsMenu",
  "historyUndoWindowMenu",
  "hiddenUndoCloseWindow",
  "bookmarksMenu",
  "sync-setup",
  "sync-syncnowitem",
  "menu_openFirefoxView",
  "menu_pageInfo",
  "menu_setAsDefault",
  "feedbackPage",
  "troubleShooting",
  "menu_HelpPopup_reportPhishingtoolmenu",
  "menu_HelpPopup_reportPhishingErrortoolmenu",
  "helpSwitchDevice",
];

add_setup(pinsSetup);

/**
 * @param {string} id A popup's id.
 * @param {Document} [doc]
 * @returns {Element} the popup, filled as it is about to show.
 */
function showing(id, doc = document) {
  const popup = doc.getElementById(id);
  popup.dispatchEvent(new Event("popupshowing"));
  return popup;
}

/**
 * @param {Document} doc
 * @returns {string[]} the ids of the bar's menus, less the » that holds the
 *   ones a narrow window has no room for (`SvalMenuBarOverflow`).
 */
function menusOf(doc) {
  return Array.from(doc.getElementById("main-menubar").children)
    .filter(el => el.localName === "menu" && el.id !== MENU_BAR_OVERFLOW_ID)
    .map(el => el.id);
}

/**
 * The items the bar drew in a menu, by their ids, at any depth, leaving out
 * what other code adds and History's pages.
 *
 * @param {Element} popup
 * @returns {string[]}
 */
function drawnItems(popup) {
  return Array.from(popup.querySelectorAll("[data-sval-menu-id]"))
    .map(el => el.getAttribute("data-sval-menu-id"))
    .filter(id => !id.startsWith("page:"));
}

add_task(function the_bar_holds_its_menus_in_order() {
  const bar = document.getElementById("main-menubar");
  Assert.deepEqual(menusOf(document), MENUS, "the bar's menus, in order");
  for (const id of MENUS) {
    Assert.ok(!document.getElementById(id).hidden, `${id} shows`);
  }
  Assert.equal(
    document.getElementById("menu_FileQuitItem").previousElementSibling.id,
    "menu_FileQuitSeparator",
    "macOS takes the line above Quit with Quit (`AquifyMenuBar`)"
  );
  Assert.ok(
    bar.querySelector("menu:not([hidden]) > menupopup[sval-menu]"),
    "its menus wear Sval's menu look"
  );
});

add_task(function the_bar_keeps_firefoxs_ids_and_keys() {
  const bar = document.getElementById("main-menubar");
  for (const [id, key] of Object.entries(KEPT)) {
    const item = bar.querySelector(`#${CSS.escape(id)}`);
    Assert.ok(item, `the bar holds ${id}`);
    if (key) {
      Assert.equal(item?.getAttribute("key"), key, `${id} names ${key}`);
    }
  }
  for (const id of KEPT_ELEMENTS) {
    Assert.ok(bar.querySelector(`#${CSS.escape(id)}`), `the bar holds ${id}`);
  }
  for (const item of bar.querySelectorAll("menuitem[key]")) {
    const key = item.getAttribute("key");
    Assert.equal(
      document.getElementById(key)?.localName,
      "key",
      `${item.id || item.getAttribute("data-sval-menu-id")}'s ${key} is a key`
    );
  }
  Assert.equal(
    document.getElementById("key_privatebrowsing").getAttribute("key"),
    "N",
    "New Private Window names Accel+Shift+N"
  );
});

add_task(function the_bar_drops_firefoxs_other_items() {
  const bar = document.getElementById("main-menubar");
  for (const id of DROPPED) {
    Assert.ok(!bar.querySelector(`#${CSS.escape(id)}`), `no ${id}`);
  }
  for (const id of ["key_viewInfo", "key_quickRestart"]) {
    Assert.ok(!document.getElementById(id), `no ${id}`);
  }
  for (const id of ["cmd_pageSetup", "cmd_fullZoomToggle"]) {
    Assert.ok(!document.getElementById(id), `no ${id} command`);
  }
});

/**
 * @param {string} menuId A `<menu>`'s id.
 * @returns {Promise<Element>} its popup, open: a closed popup slots none of
 *   its items, which then have no style.
 */
async function openBarMenu(menuId) {
  const menu = document.getElementById(menuId);
  const shown = BrowserTestUtils.waitForPopupEvent(menu.menupopup, "shown");
  menu.openMenu(true);
  await within(shown, 10_000, `${menuId} opening`);
  return menu.menupopup;
}

/**
 * Where Gecko draws the menu bar, on Windows and Linux, it wears Sval's
 * look (`sval-menu.css`) in place of Firefox's: the row's open menu has an
 * item's corners, the header's wash and Sval's font, and in its menus, a
 * submenu's too, an item's corners and a separator's line are Sval's. macOS
 * draws the bar natively.
 */
add_task(
  { skip_if: () => IS_MAC },
  async function the_bars_menus_wear_svals_look() {
    const view = await openBarMenu("view-menu");
    const name = document.getElementById("view-menu");
    const nameStyle = getComputedStyle(name);
    const probe = document.createElementNS(
      "http://www.w3.org/1999/xhtml",
      "div"
    );
    probe.style.backgroundColor = "var(--sval-wash-strong)";
    document.documentElement.append(probe);
    const wash = getComputedStyle(probe).backgroundColor;
    probe.remove();
    Assert.equal(
      nameStyle.borderTopLeftRadius,
      getComputedStyle(name.parentNode).getPropertyValue(
        "--sval-menu-item-radius"
      ),
      "the row's menu takes an item's corners"
    );
    Assert.equal(
      nameStyle.backgroundColor,
      wash,
      "and the header's wash while open"
    );
    Assert.equal(
      nameStyle.fontFamily,
      getComputedStyle(document.documentElement).fontFamily,
      "in Sval's font"
    );
    const zoom = await openBarMenu("viewFullZoomMenu");
    for (const [popup, itemId] of [
      [view, "repair-text-encoding"],
      [zoom, "menu_zoomEnlarge"],
    ]) {
      Assert.ok(popup.hasAttribute("sval-menu"), `${itemId}'s menu is Sval's`);
      Assert.equal(
        getComputedStyle(document.getElementById(itemId)).borderTopLeftRadius,
        getComputedStyle(popup).getPropertyValue("--sval-menu-item-radius"),
        `${itemId} takes Sval's corners`
      );
      const line = getComputedStyle(
        popup.querySelector(":scope > menuseparator:not([hidden])"),
        "::before"
      );
      Assert.equal(
        line.borderTopStyle,
        "solid",
        "a separator draws Sval's line"
      );
      Assert.equal(line.borderTopWidth, "1px", "one pixel thick");
    }
    const hidden = BrowserTestUtils.waitForPopupEvent(view, "hidden");
    view.hidePopup();
    await within(hidden, 10_000, "View closing");
  }
);

/** Extensions and Sval Documentation are named by Sval, not Firefox's Fluent. */
add_task(function sval_names_extensions_and_its_documentation() {
  for (const id of ["menu_openAddons", "menu_openHelp"]) {
    const item = document.getElementById(id);
    Assert.ok(!item.hasAttribute("data-l10n-id"), `${id} has Sval's name`);
    Assert.ok(item.getAttribute("label"), `${id} is named`);
    Assert.ok(item.getAttribute("accesskey"), `${id} has an access key`);
  }
});

/**
 * File offers New Peek and the Launcher, on Open Location's id, and Close
 * Tab whatever opened the menu.
 */
add_task(function file_offers_peek_the_launcher_and_close_tab() {
  const popup = showing("menu_FilePopup");
  const peek = document.getElementById(NEW_PEEK_MENU_ITEM_ID);
  Assert.equal(peek.parentNode, popup, "New Peek Window is in File");
  Assert.equal(
    peek.previousElementSibling.id,
    "menu_newPrivateWindow",
    "after New Private Window"
  );
  const launcher = document.getElementById("menu_openLocation");
  Assert.equal(launcher.getAttribute("command"), "Browser:OpenLocation");
  const close = document.getElementById("menu_close");
  Assert.ok(!close.hidden, "Close Tab shows");
  Assert.ok(
    !close.classList.contains("show-only-for-keyboard"),
    "however the menu opened"
  );
  Assert.deepEqual(
    document.l10n.getAttributes(close),
    { id: "menu-file-close-tab", args: { tabCount: 1 } },
    "named for the one tab selected"
  );
});

/**
 * View › Sidebar shows only while an extension adds a sidebar, and View
 * opens and ends on an item.
 */
add_task(function view_sidebar_shows_only_for_an_extensions_sidebar() {
  const view = showing("menu_viewPopup");
  Assert.ok(
    document.getElementById("viewSidebarMenuMenu").hidden,
    "no extension adds a sidebar"
  );
  const shown = [...view.children].filter(child => !child.hidden);
  Assert.notEqual(shown[0].localName, "menuseparator", "View opens on an item");
  Assert.notEqual(shown.at(-1).localName, "menuseparator", "and ends on one");
});

/**
 * History lists the most recent pages of the window's Workspace and those
 * made in none, as the History sidebar does, never another Workspace's.
 */
add_task(async function history_lists_this_workspaces_pages() {
  const { work } = pinsFixture;
  const here = SvalWindowWorkspace.of(window).id;
  // The menu lists the newest pages of the whole profile, and the files
  // before this one leave their own there.
  await PlacesUtils.history.clear();
  const at = Date.now() - 10_000;
  const pages = {
    here: "https://example.com/menu-here",
    none: "https://example.com/menu-none",
    work: "https://example.com/menu-work",
  };
  await PlacesTestUtils.addVisits([
    { uri: pages.here, title: "Here page", visitDate: at * 1000 },
    { uri: pages.none, title: "No Workspace page", visitDate: (at + 1) * 1000 },
    { uri: pages.work, title: "Work page", visitDate: (at + 2) * 1000 },
  ]);
  atTaskEnd(() => PlacesUtils.history.clear());
  await SvalVisitWorkspaces.record([
    { url: pages.here, visitedAt: at, workspace: here },
    { url: pages.work, visitedAt: at + 2, workspace: work },
  ]);

  const popup = showing("historyMenuPopup");
  const listed = () =>
    Array.from(popup.querySelectorAll(":scope > [data-page]")).map(el =>
      el.getAttribute("data-page")
    );
  Assert.deepEqual(
    listed(),
    [pages.none, pages.here],
    "this Workspace's page and the one of none, newest first"
  );
  const separator = document.getElementById("startHistorySeparator");
  Assert.ok(!separator.hidden, "under a line");

  // Chosen, a page opens in the tab on screen, as Firefox's History menu
  // opens it (`openUILink`).
  const tab = await openPage("https://example.com/");
  popup
    .querySelector(`:scope > [data-page="${pages.none}"]`)
    .dispatchEvent(new MouseEvent("command", { bubbles: true }));
  await pageReady(tab.linkedBrowser, pages.none);
});

/** An extension's `tools_menu` items go in Tools and run its handler. */
add_task(async function tools_holds_extensions_items() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { permissions: ["menus"] },
    background() {
      const { browser } = this;
      browser.menus.onClicked.addListener(info =>
        browser.test.sendMessage("clicked", info.menuItemId)
      );
      browser.menus.create(
        {
          id: "menu-bar-tools",
          title: "Menu bar tools item",
          contexts: ["tools_menu"],
        },
        () => browser.test.sendMessage("created")
      );
    },
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  await within(extension.awaitMessage("created"), 10_000, "the item made");

  const popup = showing("menu_ToolsPopup");
  const item = await within(
    TestUtils.waitForCondition(() =>
      popup.querySelector(':scope > menuitem[label="Menu bar tools item"]')
    ),
    10_000,
    "the extension's item in Tools"
  );
  item.doCommand();
  Assert.equal(
    await within(extension.awaitMessage("clicked"), 10_000, "the click"),
    "menu-bar-tools",
    "choosing it runs the extension's handler"
  );
  popup.dispatchEvent(new Event("popuphidden"));
});

/** DevTools fills Browser Tools around Task Manager and Page Source. */
add_task(async function browser_tools_holds_devtools_items() {
  const popup = document.getElementById("menuWebDeveloperPopup");
  popup.dispatchEvent(new Event("popupshowing", { bubbles: true }));
  await within(
    TestUtils.waitForCondition(() => popup.querySelector("#menu_devToolbox")),
    10_000,
    "DevTools filling Browser Tools"
  );
  const ids = Array.from(popup.children, el => el.id);
  for (const id of [
    "menu_devToolbox",
    "menu_devtools_remotedebugging",
    "menu_browserToolbox",
    "menu_browserConsole",
    "menu_responsiveUI",
    "menu_eyedropper",
    "extensionsForDevelopers",
  ]) {
    Assert.ok(ids.includes(id), `Browser Tools holds ${id}`);
  }
  Assert.equal(
    ids.indexOf("menu_taskManager") + 1,
    ids.indexOf("menu_devtools_remotedebugging"),
    "Task Manager stands where DevTools puts it"
  );
  Assert.equal(
    ids.indexOf("menu_pageSource") + 1,
    ids.indexOf("extensionsForDevelopers"),
    "and Page Source"
  );
  popup.dispatchEvent(new Event("popuphidden", { bubbles: true }));
});

/** Help's enterprise support link shows only where a policy sets one. */
add_task(function help_shows_no_policy_link_without_a_policy() {
  showing("menu_HelpPopup");
  Assert.ok(
    document.getElementById("helpPolicySupport").hidden,
    "no policy's support link"
  );
  Assert.ok(
    !document.getElementById("helpSafeMode").hasAttribute("disabled"),
    "Troubleshoot Mode is offered"
  );
});

add_task(function help_opens_sval_on_reddit_and_bluesky() {
  const opened = [];
  const real = window.openTrustedLinkIn;
  window.openTrustedLinkIn = (url, where) => opened.push([url, where]);
  atTaskEnd(() => (window.openTrustedLinkIn = real));
  showing("menu_HelpPopup");
  for (const id of ["sval-help-reddit", "sval-help-bluesky"]) {
    const item = document.getElementById(id);
    Assert.equal(item.parentNode.id, "menu_HelpPopup", `Help holds ${id}`);
    item.doCommand();
  }
  Assert.deepEqual(
    opened,
    [
      ["https://www.reddit.com/r/Sval/", "tab"],
      ["https://bsky.app/profile/sval-browser.bsky.social", "tab"],
    ],
    "each opens its page in a new tab"
  );
});

/**
 * Every macOS window holds the same bar as a browser window: the hidden
 * window, whose bar macOS shows once every window is closed, and Page Info.
 * Sval's items that act on a window's page, tabs or Workspaces are disabled
 * there.
 */
add_task(
  { skip_if: () => !IS_MAC },
  async function every_macos_window_holds_the_same_bar() {
    await openPage("https://example.com/");
    const opened = BrowserTestUtils.domWindowOpenedAndLoaded(
      null,
      win =>
        win.document.documentURI ==
        "chrome://browser/content/pageinfo/pageInfo.xhtml"
    );
    BrowserCommands.pageInfo();
    const pageInfo = await within(opened, 10_000, "Page Info");
    atTaskEnd(() =>
      within(BrowserTestUtils.closeWindow(pageInfo), 10_000, "closing")
    );
    const hidden = Services.appShell.hiddenDOMWindow;
    for (const [win, what] of [
      [hidden, "the hidden window"],
      [pageInfo, "Page Info"],
    ]) {
      const doc = win.document;
      Assert.deepEqual(menusOf(doc), MENUS, `${what} has the same menus`);
      for (const id of MENUS) {
        Assert.ok(!doc.getElementById(id).hidden, `${what} shows ${id}`);
        // History lists a Workspace's pages, Workspaces the Workspaces and
        // Tab the selected tab's entries, which a window without the panel
        // has none of, and Favorites draws the favorites as it opens.
        if (
          [
            "history-menu",
            "sval-workspaces-menu",
            "sval-favorites-menubar",
            "sval-tab-menu",
          ].includes(id)
        ) {
          continue;
        }
        const popup = doc.getElementById(id).menupopup;
        Assert.deepEqual(
          drawnItems(popup),
          drawnItems(document.getElementById(id).menupopup),
          `${what}'s ${id} holds the same items`
        );
      }
      const bar = doc.getElementById("main-menubar");
      for (const id of DROPPED) {
        Assert.ok(
          !bar.querySelector(`#${CSS.escape(id)}`),
          `${what}: no ${id}`
        );
      }
      Assert.equal(
        doc.getElementById("key_privatebrowsing").getAttribute("key"),
        "N",
        `${what}'s New Private Window names Accel+Shift+N`
      );
    }

    const doc = pageInfo.document;
    showing("menu_FilePopup", doc);
    Assert.ok(
      doc.getElementById(NEW_PEEK_MENU_ITEM_ID).hasAttribute("disabled"),
      "New Peek Window needs a browser window"
    );
    showing("sval-workspaces-menu-popup", doc);
    Assert.ok(
      doc.getElementById(NEW_WORKSPACE_MENU_ITEM_ID).hasAttribute("disabled"),
      "New Workspace needs the panel"
    );
    showing("sval-favorites-menubar-popup", doc);
    Assert.ok(
      doc.getElementById(FAVORITE_PAGE_MENU_ITEM_ID).hasAttribute("disabled"),
      "Add to Favorites needs a page of the panel's"
    );
    showing("sval-tab-menu-popup", doc);
    for (const id of [
      COPY_ADDRESS_MENU_ITEM_ID,
      COPY_CLEAN_ADDRESS_MENU_ITEM_ID,
    ]) {
      Assert.ok(
        doc.getElementById(id).hasAttribute("disabled"),
        "the Tab menu names no tab"
      );
    }
  }
);
