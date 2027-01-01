/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The menu bar: every menu in it, built from item data with `SvalMenu` into
 * the `<menubar id="main-menubar">` each window's markup holds.
 *
 * `sval-menu-bar.js` builds it as the document parses, in a browser window
 * and in every other window that includes the menu bar on macOS: the hidden
 * window, which shows its menu bar when no other window is open, About,
 * Page Info and the rest. macOS draws that bar natively from the element once
 * the window's chrome has loaded and its strings are ready
 * (`AppWindow::OnChromeLoaded`), so each window's bar holds the same menus
 * from the start.
 *
 * Gecko and Firefox reach into the bar by element id, so every item of
 * Firefox's keeps its id:
 * - `nsMenuBarX::AquifyMenuBar` hides About, Quit and its separator,
 *   Settings, Services and the Hide and Show items, and builds the
 *   application menu from them;
 * - `nsMenuItemX` gives the Edit items, by id, the native actions;
 * - `CustomKeysParent.getKeys` lists the keys the bar's items name, under
 *   each menu's label, and reads `menu_openLocation` and the Sidebar,
 *   Browser Tools and History menus by id;
 * - DevTools fills Browser Tools beside Task Manager and Page Source
 *   (`browser-menus.js`), extensions' `tools_menu` items go in
 *   `menu_ToolsPopup` (`ext-menus.js`), `webrtcUI` adds the tabs sharing
 *   devices to View, and
 *   `SharingUtils` puts Share after Save Page As;
 * - Firefox shows Reader View, the direction items and the full screen items
 *   where they apply (`AboutReaderParent`, `gBidiUI`, `FullScreen`).
 * A menu is drawn once, and an update as it opens changes its items in
 * place, so what those modules put in it stays.
 *
 * In a window that is not a browser window, `nonbrowser-mac.js` disables
 * Firefox's commands that need a page. Sval's items that act on a window's
 * page, tabs or Workspaces are disabled where the window has none of them,
 * and Sval's menus name no tab there.
 *
 * Items take the `hidden` attribute, because macOS reads only that
 * (`nsMenuUtilsX::NodeIsHiddenOrCollapsed`).
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import {
  COPY_ADDRESS_MENU_ITEM_ID,
  COPY_CLEAN_ADDRESS_KEY,
  COPY_CLEAN_ADDRESS_MENU_ITEM_ID,
  LAUNCHER_KEY,
  MODE_KEYS,
  MODE_MENU_LABELS,
  NEW_PEEK_KEY,
  NEW_PEEK_MENU_ITEM_ID,
  NEW_WORKSPACE_KEY,
  PANEL_MENU_ITEM_ID,
  PANEL_TOGGLE_KEY,
  REOPEN_TAB_COMMAND,
  REOPEN_TAB_KEY,
  MARKUP_KEY,
  STEP_WORKSPACE_KEYS,
  STYLE_KEY,
  ZERO_G_KEY,
  ZERO_G_MENU_ITEM_ID,
} from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";
import {
  MENU_ID_ATTR,
  SvalMenu,
  tidySeparators,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import {
  HISTORY_SIDEBAR,
  SIDEBAR_CHANGED,
} from "moz-src:///browser/components/sval/SvalSidebar.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  FAVORITES_ROOT:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  PlacesUIUtils: "moz-src:///browser/components/places/PlacesUIUtils.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  ScreenshotsUtils:
    "moz-src:///browser/components/screenshots/ScreenshotsUtils.sys.mjs",
  SharingUtils: "resource:///modules/SharingUtils.sys.mjs",
  SvalBackups: "moz-src:///browser/components/sval/SvalBackups.sys.mjs",
  SvalBatterySaver:
    "moz-src:///browser/components/sval/SvalBatterySaver.sys.mjs",
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  SvalFavoritesView:
    "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
  SvalFeedbackForm:
    "moz-src:///browser/components/sval/SvalFeedbackForm.sys.mjs",
  SvalHistorySidebar:
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalProfiler: "moz-src:///browser/components/sval/SvalProfiler.sys.mjs",
  SvalSiteControls:
    "moz-src:///browser/components/sval/SvalSiteControls.sys.mjs",
  SvalSiteStylePanel:
    "moz-src:///browser/components/sval/SvalSiteStylePanel.sys.mjs",
  SvalMarkupUI: "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  copyAddress: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  copySelectedCleanAddresses:
    "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  newWorkspace: "moz-src:///browser/components/sval/SvalShortcuts.sys.mjs",
  openCardDialog: "moz-src:///browser/components/sval/SvalCardArt.sys.mjs",
  setZeroG: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
  tabMenuItems: "moz-src:///browser/components/sval/SvalPanelRowMenu.sys.mjs",
  userPanel: "moz-src:///browser/components/sval/SvalLauncherCommands.sys.mjs",
  zeroG: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
});
ChromeUtils.defineLazyGetter(
  lazy,
  "recentlyClosedL10n",
  () => new Localization(["browser/recentlyClosed.ftl"], true)
);

export const WORKSPACES_MENU_ID = "sval-workspaces-menu";
const FAVORITES_MENU_ID = "sval-favorites-menubar";
const TAB_MENU_ID = "sval-tab-menu";

/** The Workspaces menu's New Workspace item. */
export const NEW_WORKSPACE_MENU_ITEM_ID = "sval-menu-new-workspace";

/** The Favorites menu's item that adds or removes the page. */
export const FAVORITE_PAGE_MENU_ITEM_ID = "sval-menu-favorite-page";

/** The Tab menu's items for the element picker's modes. */
export const MODE_MENU_ITEMS = [
  { mode: "remove", id: "sval-menu-element-picker" },
  { mode: "snip", id: "sval-menu-snip" },
];

/** The Tab menu's item that opens the site style editor. */
export const STYLE_MENU_ITEM_ID = "sval-menu-site-style";

/** The Tab menu's Markup item, which enters or leaves the mode. */
export const MARKUP_MENU_ITEM_ID = "sval-menu-markup";

/** The Tab menu's item that reopens the tab closed last. */
export const REOPEN_TAB_MENU_ITEM_ID = "sval-menu-reopen-tab";

/** The Tab menu's item that opens Firefox's screenshot tool. */
export const SCREENSHOT_MENU_ITEM_ID = "sval-menu-screenshot";

/** File's item for the Launcher, on Firefox's Open Location key. */
export const LAUNCHER_MENU_ITEM_ID = "menu_openLocation";

/** View's item for Your Sval Card. */
export const CARD_MENU_ITEM_ID = "svalCardMenu";

/** Tools' Battery Saver item. */
export const BATTERY_SAVER_MENU_ITEM_ID = "sval-menu-battery-saver";

/** History's Archive item. */
export const ARCHIVE_MENU_ITEM_ID = "sval-history-archive";

/** Help's Send Feedback… item. */
export const FEEDBACK_MENU_ITEM_ID = "sval-help-send-feedback";

/** File's Restore Workspaces from Backup…. */
export const RESTORE_BACKUP_MENU_ITEM_ID = "sval-file-restore-backup";

/** Help's Record Performance item. */
export const RECORD_MENU_ITEM_ID = "sval-help-record-performance";

/** How many pages History lists, as many as Firefox's History menu. */
const RECENT_PAGES = 15;

/** The attribute a recent page's item carries its address in. */
const PAGE_ATTR = "data-page";

/** The class of an extension's sidebar's item in View › Sidebar. */
export const EXTENSION_ITEM_CLASS = "webextension-menuitem";

const IS_MAC = AppConstants.platform == "macosx";
const IS_WIN = AppConstants.platform == "win";

/**
 * @param {Window} win
 * @returns {boolean} Whether `win` is a browser window, with tabs and a page.
 */
function isBrowserWindow(win) {
  return (
    win.document.documentElement.getAttribute("windowtype") ==
    "navigator:browser"
  );
}

/**
 * @param {Window} win
 * @returns {?Window} `win` when it is a browser window, else the browser
 *   window most recently used.
 */
function browserWindowFor(win) {
  return isBrowserWindow(win) ? win : lazy.BrowserWindowTracker.getTopWindow();
}

/**
 * The Workspace whose pages History lists: the one `win` shows, or in a
 * window without the panel, the one the browser window with the panel used
 * last shows, as the History sidebar lists a Workspace's pages and those
 * made in none. A private window's lists every page, as its sidebar does.
 *
 * @param {Window} win
 * @returns {{workspace: ?string}|null} `workspace` null for every page, or
 *   null for none to list.
 */
function historyScope(win) {
  const shown = win.SvalPanel
    ? win
    : lazy.BrowserWindowTracker.orderedWindows.find(w => w.SvalPanel);
  if (!shown) {
    return null;
  }
  if (lazy.PrivateBrowsingUtils.isWindowPrivate(shown)) {
    return { workspace: null };
  }
  const id = lazy.SvalWindowWorkspace.of(shown).id;
  return id ? { workspace: id } : null;
}

/**
 * The most recently visited pages of a Workspace, newest first.
 *
 * @param {{workspace: ?string}} scope
 * @returns {Array<{uri: string, title: string}>}
 */
function recentPages({ workspace }) {
  const history = lazy.PlacesUtils.history;
  const query = history.getNewQuery();
  query.svalWorkspace = workspace;
  const options = history.getNewQueryOptions();
  options.sortingMode = options.SORT_BY_DATE_DESCENDING;
  options.resultType = options.RESULTS_AS_URI;
  options.maxResults = RECENT_PAGES;
  const root = history.executeQuery(query, options).root;
  root.containerOpen = true;
  try {
    const pages = [];
    for (let i = 0; i < root.childCount; i++) {
      const node = root.getChild(i);
      pages.push({ uri: node.uri, title: node.title || node.uri });
    }
    return pages;
  } finally {
    root.containerOpen = false;
  }
}

/**
 * An item whose element id is also the id `SvalMenu` and this module know it
 * by.
 *
 * @param {string} id The element's id.
 * @param {object} [item] The rest of the item.
 * @returns {object}
 */
function withId(id, item = {}) {
  return {
    ...item,
    id,
    attributes: { ...item.attributes, id },
  };
}

/**
 * @param {string} id
 * @param {string} l10n A Fluent id.
 * @param {object} [item]
 * @returns {object} an item worded by Fluent.
 */
function worded(id, l10n, item = {}) {
  return withId(id, { ...item, l10n: { id: l10n } });
}

/**
 * @param {string} id A separator's element id.
 * @param {object} [item]
 * @returns {object}
 */
function line(id, item = {}) {
  return { ...withId(id, item), type: "separator" };
}

/**
 * The File menu.
 *
 * @param {Window} win
 * @returns {object} its menu, items and what runs as it opens.
 */
function fileMenu(win) {
  return {
    menu: "file-menu",
    popup: "menu_FilePopup",
    l10n: "menu-file",
    items: [
      worded("menu_newNavigatorTab", "menu-file-new-tab", {
        attributes: {
          command: "cmd_newNavigatorTab",
          key: "key_newNavigatorTab",
        },
      }),
      worded("menu_newNavigator", "menu-file-new-window", {
        attributes: { command: "cmd_newNavigator", key: "key_newNavigator" },
      }),
      worded("menu_newPrivateWindow", "menu-file-new-private-window", {
        attributes: {
          command: "Tools:PrivateBrowsing",
          key: "key_privatebrowsing",
        },
      }),
      withId(NEW_PEEK_MENU_ITEM_ID, {
        label: () => text("menubar-new-peek-window"),
        key: { id: NEW_PEEK_KEY },
        needs: "browser",
        run: () => lazy.SvalPeek.openEmpty(win),
      }),
      line("menu_newSeparator"),
      withId(LAUNCHER_MENU_ITEM_ID, {
        label: () => text("menubar-launcher"),
        key: { id: LAUNCHER_KEY },
        attributes: { command: "Browser:OpenLocation" },
      }),
      worded("menu_openFile", "menu-file-open-file", {
        attributes: { command: "Browser:OpenFile", key: "openFileKb" },
      }),
      worded("menu_close", "menu-file-close-tab", {
        l10nArgs: { tabCount: 1 },
        attributes: { command: "cmd_close", key: "key_close" },
      }),
      line("menu_saveSeparator"),
      worded("menu_savePage", "menu-file-save-page", {
        attributes: { command: "Browser:SavePage", key: "key_savePage" },
      }),
      // Firefox offers the system's share sheet on macOS in place of it.
      IS_MAC
        ? null
        : worded("menu_sendLink", "menu-file-email-link", {
            attributes: { command: "Browser:SendLink" },
          }),
      line("menu_printSeparator"),
      worded("menu_print", "menu-file-print", {
        attributes: { command: "cmd_print", key: "printKb" },
      }),
      line("menu_importSeparator"),
      worded(
        "menu_importFromAnotherBrowser",
        "menu-file-import-from-another-browser",
        { attributes: { command: "cmd_file_importFromAnotherBrowser" } }
      ),
      withId(RESTORE_BACKUP_MENU_ITEM_ID, {
        label: () => text("menubar-restore-backup"),
        needs: "browser",
        run: () => lazy.SvalBackups.open(win),
      }),
      line("menu_FileQuitSeparator"),
      worded("menu_FileQuitItem", IS_MAC ? "menu-quit-mac" : "menu-quit", {
        attributes: {
          command: "cmd_quitApplication",
          key: "key_quitApplication",
        },
      }),
    ],
    showing(popup) {
      const doc = win.document;
      // A policy can turn import off (`DisableProfileImport`).
      doc
        .getElementById("cmd_file_importFromAnotherBrowser")
        ?.toggleAttribute(
          "disabled",
          !Services.policies.isAllowed("profileImport")
        );
      if (!isBrowserWindow(win)) {
        return;
      }
      lazy.SharingUtils.ensureShareMenu(
        lazy.SvalTabBrowser.of(win).selectedBrowser,
        null,
        doc.getElementById("menu_savePage")
      );
      tidySeparators(popup);
    },
  };
}

/**
 * The Edit menu. Its items keep Firefox's ids, which macOS maps to the
 * native editing actions (`nsMenuItemX`).
 *
 * @param {Window} win
 * @returns {object}
 */
function editMenu(win) {
  const edit = (id, command, key, l10n) =>
    worded(id, l10n, { attributes: { command, key } });
  // While the menu is open, Firefox fits the editing commands to the focus
  // (`updateEditUIVisibility`, which does nothing on macOS).
  const fit = () => win.updateEditUIVisibility?.();
  return {
    menu: "edit-menu",
    popup: "menu_EditPopup",
    l10n: "menu-edit",
    items: [
      edit("menu_undo", "cmd_undo", "key_undo", "text-action-undo"),
      edit("menu_redo", "cmd_redo", "key_redo", "text-action-redo"),
      line("menu_undoSeparator"),
      edit("menu_cut", "cmd_cut", "key_cut", "text-action-cut"),
      edit("menu_copy", "cmd_copy", "key_copy", "text-action-copy"),
      edit("menu_paste", "cmd_paste", "key_paste", "text-action-paste"),
      edit("menu_delete", "cmd_delete", "key_delete", "text-action-delete"),
      line("menu_selectSeparator"),
      edit(
        "menu_selectAll",
        "cmd_selectAll",
        "key_selectAll",
        "text-action-select-all"
      ),
      line("menu_findSeparator"),
      edit("menu_find", "cmd_find", "key_find", "menu-edit-find-in-page"),
      edit(
        "menu_findAgain",
        "cmd_findAgain",
        "key_findAgain",
        "menu-edit-find-again"
      ),
      // Firefox shows both in a right-to-left setup (`gBidiUI`).
      line("textfieldDirection-separator", { hidden: true }),
      worded(
        "textfieldDirection-swap",
        "menu-edit-bidi-switch-text-direction",
        {
          hidden: true,
          attributes: {
            command: "cmd_switchTextDirection",
            key: "key_switchTextDirection",
          },
        }
      ),
      ...(IS_MAC || IS_WIN
        ? []
        : [
            line("menu_preferencesSeparator"),
            worded("menu_preferences", "menu-settings", {
              run: () => win.openPreferences(undefined),
            }),
          ]),
    ],
    showing: fit,
    onHidden: fit,
  };
}

/**
 * The View menu.
 *
 * @param {Window} win
 * @returns {object}
 */
function viewMenu(win) {
  const zoom = (id, l10n, command, key) =>
    worded(id, l10n, { attributes: { command, key } });
  return {
    menu: "view-menu",
    popup: "menu_viewPopup",
    l10n: "menu-view",
    items: [
      // Shows while an extension has a sidebar: the History menu and the
      // toolbar's button open History. Each extension's sidebar follows
      // History's item (`fillSidebarMenu`).
      worded("viewSidebarMenuMenu", "menu-view-sidebar", {
        items: [
          worded("menu_historySidebar", "menu-view-history-button", {
            type: "checkbox",
            autocheck: false,
            attributes: { key: "key_gotoHistory" },
            run: () => win.SvalSidebar?.toggle(HISTORY_SIDEBAR),
          }),
        ],
        popupAttributes: { id: "viewSidebarMenu" },
      }),
      line("menu_sidebarSeparator"),
      worded("viewFullZoomMenu", "menu-view-full-zoom", {
        items: [
          zoom(
            "menu_zoomEnlarge",
            "menu-view-full-zoom-enlarge",
            "cmd_fullZoomEnlarge",
            "key_fullZoomEnlarge"
          ),
          zoom(
            "menu_zoomReduce",
            "menu-view-full-zoom-reduce",
            "cmd_fullZoomReduce",
            "key_fullZoomReduce"
          ),
          line("menu_zoomResetSeparator"),
          zoom(
            "menu_zoomReset",
            "menu-view-full-zoom-actual-size",
            "cmd_fullZoomReset",
            "key_fullZoomReset"
          ),
        ],
      }),
      // Firefox enables it where the page's encoding can be detected again.
      worded("repair-text-encoding", "menu-view-repair-text-encoding", {
        disabled: true,
        run: () => win.BrowserCommands.forceEncodingDetection(),
      }),
      line("menu_fullScreenSeparator"),
      // macOS names the step full screen takes next, and Firefox swaps the
      // two as the window enters and leaves it (`FullScreen`).
      ...(IS_MAC
        ? [
            worded("enterFullScreenItem", "menu-view-enter-full-screen", {
              attributes: { key: "key_enterFullScreen" },
              run: () => win.BrowserCommands.fullScreen(),
            }),
            worded("exitFullScreenItem", "menu-view-exit-full-screen", {
              hidden: true,
              attributes: { key: "key_exitFullScreen" },
              run: () => win.BrowserCommands.fullScreen(),
            }),
          ]
        : [
            worded("fullScreenItem", "menu-view-full-screen", {
              type: "checkbox",
              attributes: {
                key: "key_enterFullScreen",
                command: "View:FullScreen",
                observes: "View:FullScreen",
              },
            }),
          ]),
      withId(ZERO_G_MENU_ITEM_ID, {
        label: () => text("menubar-enter-zero-g"),
        key: { id: ZERO_G_KEY },
        run: () => lazy.setZeroG(!lazy.zeroG()),
      }),
      // Shown on a page Reader View can show (`AboutReaderParent`).
      worded("menu_readerModeItem", "menu-view-enter-readerview", {
        hidden: true,
        attributes: { command: "View:ReaderView", key: "key_toggleReaderMode" },
      }),
      // Firefox shows both in a right-to-left setup (`gBidiUI`).
      line("documentDirection-separator", { hidden: true }),
      worded("documentDirection-swap", "menu-view-bidi-switch-page-direction", {
        hidden: true,
        run: () =>
          lazy.SvalTabBrowser.of(win).selectedBrowser.sendMessageToActor(
            "SwitchDocumentDirection",
            {},
            "SwitchDocumentDirection",
            "roots"
          ),
      }),
      line("menu_cardSeparator"),
      withId(CARD_MENU_ITEM_ID, {
        label: () => text("menubar-card"),
        needs: "browser",
        run: () => lazy.openCardDialog(win),
      }),
    ],
    built() {
      win.addEventListener(SIDEBAR_CHANGED, () => fillSidebarMenu(win));
    },
    submenuShowing(event) {
      if (event.target.id === "viewSidebarMenu") {
        fillSidebarMenu(win);
      }
    },
    showing(popup) {
      const doc = win.document;
      doc.getElementById("viewSidebarMenuMenu").hidden =
        !win.SvalSidebar?.extensionSidebars.length;
      doc
        .getElementById(ZERO_G_MENU_ITEM_ID)
        .setAttribute(
          "label",
          text(lazy.zeroG() ? "menubar-exit-zero-g" : "menubar-enter-zero-g")
        );
      // Hidden, the line under a hidden item would open the menu, and the
      // tabs sharing devices `webrtcUI` lists last come under a line of
      // their own.
      tidySeparators(popup);
    },
  };
}

/**
 * View › Sidebar's items after History's: each extension's sidebar in the
 * window, by its own title and icon, ticked while it shows, as History's is.
 *
 * @param {Window} win
 */
function fillSidebarMenu(win) {
  const doc = win.document;
  const popup = doc.getElementById("viewSidebarMenu");
  const sidebar = win.SvalSidebar;
  if (!popup || !sidebar) {
    return;
  }
  const current = sidebar.currentID;
  doc
    .getElementById("menu_historySidebar")
    ?.toggleAttribute("checked", current === HISTORY_SIDEBAR);
  for (const item of [...popup.getElementsByClassName(EXTENSION_ITEM_CLASS)]) {
    item.remove();
  }
  for (const [id, each] of sidebar.extensionSidebars) {
    const item = doc.createXULElement("menuitem");
    item.className = `menuitem-iconic ${EXTENSION_ITEM_CLASS}`;
    item.setAttribute("type", "checkbox");
    item.setAttribute("autocheck", "false");
    item.setAttribute("label", each.title);
    item.setAttribute("image", each.iconUrl);
    item.toggleAttribute("checked", id === current);
    item.addEventListener("command", () => sidebar.toggle(id));
    popup.append(item);
  }
}

/**
 * The Workspaces menu: New Workspace, the panel's toggle, Previous and Next
 * Workspace, then every
 * workspace and the workspace menu's commands
 * (`SvalPanelSwitcher.fillMenuBar`).
 *
 * @param {Window} win
 * @returns {object}
 */
function workspacesMenu(win) {
  // The items ahead of the workspaces, as they stand as the menu opens.
  const fixed = () => {
    // What `SvalPanel.toggleFromKey` toggles, and when it does nothing.
    const container = win.document.getElementById("sval-panel-container");
    const usable = !!container && !container.hidden;
    const shown = usable && !container.hasAttribute("sval-collapsed");
    const canStep = !!lazy.userPanel(win)?.switcher.canStep;
    const [previous, next] = STEP_WORKSPACE_KEYS;
    return [
      {
        id: "newWorkspace",
        label: () => text("menubar-new-workspace"),
        key: { id: NEW_WORKSPACE_KEY },
        disabled: !win.SvalPanel || !lazy.userPanel(win),
        attributes: { id: NEW_WORKSPACE_MENU_ITEM_ID },
      },
      {
        id: "panelToggle",
        label: () => text(shown ? "menubar-hide-panel" : "menubar-show-panel"),
        key: { id: PANEL_TOGGLE_KEY },
        disabled: !usable,
        attributes: {
          id: PANEL_MENU_ITEM_ID,
          "data-panel": shown ? "shown" : "hidden",
        },
      },
      "separator",
      {
        id: "previousWorkspace",
        label: () => text("menubar-previous-workspace"),
        key: { id: previous.id },
        disabled: !canStep,
      },
      {
        id: "nextWorkspace",
        label: () => text("menubar-next-workspace"),
        key: { id: next.id },
        disabled: !canStep,
      },
    ];
  };
  return {
    menu: WORKSPACES_MENU_ID,
    label: () => text("menubar-workspaces"),
    accesskey: () => text("menubar-workspaces-accesskey"),
    items: fixed,
    showing(popup) {
      if (win.SvalPanel) {
        win.SvalPanel.switcher.fillMenuBar(popup, fixed().map(forSvalMenu));
      } else {
        SvalMenu.fill(popup, fixed().map(forSvalMenu), { look: null });
      }
    },
    command(event) {
      const id = event.target.getAttribute(MENU_ID_ATTR);
      if (id === "newWorkspace") {
        lazy.newWorkspace(win);
      } else if (id === "panelToggle") {
        win.SvalPanel?.toggleFromKey();
      } else if (id === "previousWorkspace" || id === "nextWorkspace") {
        lazy.userPanel(win)?.switcher.step(id === "nextWorkspace" ? 1 : -1);
      } else {
        win.SvalPanel?.switcher.runMenuBarCommand(event);
      }
    },
  };
}

/**
 * The Favorites menu: Add to Favorites, then Favorites as the panel's
 * Favorites menu draws them (`SvalFavoritesView`), without the pins. It has
 * no context menu: `SvalFavoritesMenu` keeps one per window, on the panel's
 * Favorites menu, and a native menu bar shows none.
 *
 * @param {Window} win
 * @returns {object}
 */
function favoritesMenu(win) {
  return {
    menu: FAVORITES_MENU_ID,
    label: () => text("menubar-favorites"),
    accesskey: () => text("menubar-favorites-accesskey"),
    // Kept ahead of the favorites `SvalFavoritesView` draws (`data-fixed`).
    items: () => [
      {
        id: "favoritePage",
        label: () => text("menubar-add-to-favorites"),
        attributes: { id: FAVORITE_PAGE_MENU_ITEM_ID, "data-fixed": "" },
      },
      { type: "separator", attributes: { "data-fixed": "" } },
    ],
    built(popup) {
      // The view reads the favorites store only as the menu opens, which the
      // hidden window's bar, built before Sval starts, cannot read yet.
      new lazy.SvalFavoritesView(popup, lazy.FAVORITES_ROOT, {
        onPick: (row, event) =>
          lazy.SvalFavorites.open(browserWindowFor(win) ?? win, row, {
            event,
          }),
        // A native menu bar takes no drag.
        dragAndDrop: false,
      });
    },
    showing() {
      const page = win.document.getElementById(FAVORITE_PAGE_MENU_ITEM_ID);
      const offered = !!win.SvalPanel;
      // As the favorite button reads (`SvalFavorites.startWindow`): the key
      // only adds, so only adding names it.
      const starred = offered && lazy.SvalFavorites.isCurrentFavorite(win);
      page.setAttribute(
        "label",
        text(
          starred ? "menubar-remove-from-favorites" : "menubar-add-to-favorites"
        )
      );
      if (starred) {
        page.removeAttribute("key");
      } else {
        page.setAttribute("key", "addBookmarkAsKb");
      }
      page.toggleAttribute("disabled", !offered);
    },
    command(event) {
      if (event.target.id !== FAVORITE_PAGE_MENU_ITEM_ID) {
        return;
      }
      lazy.SvalFavorites.toggle(win).catch(err =>
        lazy.SvalLog.error(
          `could not change a favorite: ${lazy.SvalLog.errorName(err)}`
        )
      );
    },
  };
}

/** The attribute that holds a closed tab's id on its item. */
const CLOSED_ATTR = "data-closed-id";

/**
 * @param {Window} win
 * @returns {object[]} Recently Closed Tabs' items: the closed tabs of the
 *   Workspace the window shows, the latest first, then Reopen All Tabs.
 */
function closedTabItems(win) {
  const tabs = lazy.SvalHistorySidebar.closedTabs(win);
  if (!tabs.length) {
    return [];
  }
  return [
    ...tabs.map(({ closedId, title, url, icon }, index) => ({
      id: `closed:${closedId}`,
      label: title,
      icon: icon ? lazy.PlacesUIUtils.getImageURL(icon) : null,
      attributes: {
        [CLOSED_ATTR]: closedId,
        targetURI: url,
        ...(index ? {} : { key: "key_restoreLastClosedTabOrWindowOrSession" }),
      },
    })),
    "separator",
    {
      id: "reopen-all",
      label: lazy.recentlyClosedL10n.formatValueSync(
        "recently-closed-menu-reopen-all-tabs"
      ),
      attributes: { [CLOSED_ATTR]: "all" },
    },
  ];
}

/**
 * The History menu: Firefox's history commands, Recently Closed Tabs and
 * Sval's Archive, then the Workspace's most recent pages (`historyScope`).
 *
 * @param {Window} win
 * @returns {object}
 */
function historyMenu(win) {
  const fixed = [
    worded("menu_showAllHistory", "menu-history-show-all-history", {
      attributes: {
        command: "Browser:ShowAllHistory",
        key: "showAllHistoryKb",
      },
    }),
    worded("sanitizeItem", "menu-history-clear-recent-history", {
      attributes: { command: "Tools:Sanitize", key: "key_sanitize" },
    }),
    line("sanitizeSeparator"),
    worded("historyUndoMenu", "menu-history-undo-menu", {
      items: [],
      popupAttributes: { id: "historyUndoPopup" },
    }),
    withId(ARCHIVE_MENU_ITEM_ID, {
      label: () => text("menubar-archive"),
      // A private window has no Archive (`SvalHistorySidebar.showArchived`).
      hidden: lazy.PrivateBrowsingUtils.isWindowPrivate(win),
      needs: "browser",
      run: () => lazy.SvalHistorySidebar.showArchived(win),
    }),
    line("startHistorySeparator"),
  ];
  const pages = () => {
    const scope = historyScope(win);
    return (scope ? recentPages(scope) : []).map(({ uri, title }) => ({
      id: `page:${uri}`,
      label: title,
      icon: `page-icon:${uri}`,
      attributes: { [PAGE_ATTR]: uri },
    }));
  };
  return {
    menu: "history-menu",
    popup: "historyMenuPopup",
    l10n: "menu-history",
    items: fixed,
    showing(popup) {
      SvalMenu.fill(popup, [...fixed, ...pages()].map(forSvalMenu), {
        look: null,
      });
      const undo = win.document.getElementById("historyUndoMenu");
      undo.toggleAttribute(
        "disabled",
        !lazy.SvalHistorySidebar.closedTabs(win).length
      );
    },
    submenuShowing(event) {
      if (event.target.id !== "historyUndoPopup") {
        return;
      }
      SvalMenu.fill(event.target, closedTabItems(win).map(forSvalMenu), {
        look: null,
      });
    },
    async command(event) {
      const closed = event.target.getAttribute(CLOSED_ATTR);
      if (closed) {
        const ids =
          closed === "all"
            ? lazy.SvalHistorySidebar.closedTabs(win).map(tab => tab.closedId)
            : [Number(closed)];
        for (const id of ids) {
          await lazy.SvalHistorySidebar.reopenClosed(win, id);
        }
        return;
      }
      const uri = event.target.getAttribute(PAGE_ATTR);
      if (!uri) {
        return;
      }
      if (!lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
        lazy.PlacesUIUtils.markPageAsTyped(uri);
      }
      win.openUILink(uri, event, {
        ignoreAlt: true,
        triggeringPrincipal:
          Services.scriptSecurityManager.getSystemPrincipal(),
      });
    },
  };
}

/**
 * The Tab menu: Reopen Last Closed Tab, which runs the command of the key
 * Firefox gives undo close tab, disabled while there is none to reopen
 * (`SvalPanel.canReopenTab`), then Copy Address, which copies the selected
 * page's address whether or not a row stands for it, so it shows for a pin's
 * page too, then the row menu's entries for the selected tab (`SvalPanelRowMenu.syncBar`),
 * then the element picker's modes and the site style editor, each disabled
 * where the selected tab does not offer it, then Firefox's screenshot tool,
 * shown where its context menu item shows
 * (`ScreenshotsUtils.screenshotsEnabled`). A window without the panel has no
 * row, and offers none of them.
 *
 * @param {Window} win
 * @returns {object}
 */
function tabMenu(win) {
  const tools = [
    "separator",
    ...MODE_MENU_ITEMS.map(({ mode, id }) => ({
      id: `mode:${mode}`,
      label: () => MODE_MENU_LABELS[mode],
      key: { id: MODE_KEYS[mode] },
      data: mode,
      attributes: { id },
    })),
    {
      id: "styleSiteEditor",
      label: () => lazy.SvalSiteStylePanel.STYLE_MENU_LABEL,
      key: { id: STYLE_KEY },
      attributes: { id: STYLE_MENU_ITEM_ID },
    },
    {
      id: "markup",
      label: () => text("menubar-create-markup"),
      key: { id: MARKUP_KEY },
      attributes: { id: MARKUP_MENU_ITEM_ID },
    },
    {
      id: "screenshot",
      // Worded by Sval: a window other than a browser window has none of
      // the page menu's strings.
      label: () => text("menubar-take-screenshot"),
      key: { id: "key_screenshot" },
      attributes: {
        id: SCREENSHOT_MENU_ITEM_ID,
        command: "Browser:Screenshot",
      },
    },
  ];
  const reopen = [
    {
      id: "reopenTab",
      label: () => text("menubar-reopen-last-closed-tab"),
      key: { id: REOPEN_TAB_KEY },
      // No `command` attribute: macOS's menu bar takes an item's enabled
      // state from its command element (`nsMenuItemX::SetEnabled`), which
      // is never disabled.
      attributes: { id: REOPEN_TAB_MENU_ITEM_ID },
    },
    "separator",
  ];
  const copies = [
    {
      id: "copyAddress",
      label: () => text("menubar-copy-address"),
      attributes: { id: COPY_ADDRESS_MENU_ITEM_ID },
    },
    {
      id: "copyCleanAddress",
      label: () => text("menubar-copy-clean-address"),
      key: { id: COPY_CLEAN_ADDRESS_KEY },
      attributes: { id: COPY_CLEAN_ADDRESS_MENU_ITEM_ID },
    },
  ];
  let rows = false;
  return {
    menu: TAB_MENU_ID,
    label: () => text("menubar-tab"),
    accesskey: () => text("menubar-tab-accesskey"),
    items: () => [...reopen, ...copies, ...tools],
    showing(popup) {
      const panel = win.SvalPanel;
      const item = id =>
        popup.querySelector(`:scope > [${MENU_ID_ATTR}="${id}"]`);
      if (panel) {
        // The row menu's entries, put in once the panel can give them.
        if (!rows) {
          rows = true;
          SvalMenu.fill(
            popup,
            [
              ...reopen.map(forSvalMenu),
              ...copies.map(forSvalMenu),
              ...lazy.tabMenuItems(),
              ...tools.map(forSvalMenu),
            ],
            { look: null }
          );
        }
        // Hides every entry it does not name, the modes among them.
        panel.rowMenu.syncBar(popup);
      }
      const reopenTab = item("reopenTab");
      reopenTab.hidden = false;
      reopenTab.toggleAttribute("disabled", !panel?.canReopenTab());
      const page = panel ? lazy.SvalTabBrowser.of(win).currentURI?.spec : null;
      for (const id of ["copyAddress", "copyCleanAddress"]) {
        const copy = item(id);
        copy.hidden = false;
        copy.toggleAttribute("disabled", !page);
      }
      for (const { mode } of MODE_MENU_ITEMS) {
        const el = item(`mode:${mode}`);
        el.hidden = false;
        el.toggleAttribute(
          "disabled",
          !panel || !lazy.SvalSiteControls.offered(win, mode)
        );
      }
      const style = item("styleSiteEditor");
      style.hidden = false;
      style.toggleAttribute(
        "disabled",
        !panel || !lazy.SvalSiteStylePanel.offered(win)
      );
      const markup = item("markup");
      const browser = panel
        ? lazy.SvalTabBrowser.of(win).selectedBrowser
        : null;
      markup.hidden = false;
      markup.setAttribute(
        "label",
        text(
          browser && lazy.SvalMarkupUI.isOn(browser)
            ? "menubar-exit-markup"
            : "menubar-create-markup"
        )
      );
      markup.toggleAttribute(
        "disabled",
        !browser || !lazy.SvalMarkupUI.offered(browser)
      );
      const screenshot = item("screenshot");
      screenshot.hidden = !lazy.ScreenshotsUtils.screenshotsEnabled;
      screenshot.toggleAttribute("disabled", !panel);
      tidySeparators(popup);
    },
    // The row menu's entries are worded as they are put in, so they go in
    // again, fitted to the selected tab as the menu's opening fits them.
    languageChanged(popup) {
      if (rows) {
        rows = false;
        this.showing(popup);
      }
    },
    command(event) {
      const id = event.target.getAttribute(MENU_ID_ATTR) ?? "";
      if (id === "copyAddress") {
        lazy.copyAddress(win);
      } else if (id === "copyCleanAddress") {
        lazy.copySelectedCleanAddresses(win);
      } else if (id.startsWith("mode:")) {
        lazy.SvalSiteControls.toggleMode(
          win,
          SvalMenu.dataOf(event.target),
          false
        );
      } else if (id === "styleSiteEditor") {
        lazy.SvalSiteStylePanel.open(win, { focus: true });
      } else if (id === "markup") {
        lazy.SvalMarkupUI.toggle(win);
      } else if (id === "reopenTab") {
        win.document.getElementById(REOPEN_TAB_COMMAND)?.doCommand();
      } else if (id !== "screenshot") {
        win.SvalPanel?.rowMenu.runBarCommand(event);
      }
    },
  };
}

/**
 * The Tools menu. On macOS it also holds, hidden, the items
 * `nsMenuBarX::AquifyMenuBar` moves into the application menu.
 *
 * @param {Window} win
 * @returns {object}
 */
function toolsMenu(win) {
  const settings = () => win.openPreferences(undefined);
  const appMenu = (id, l10n, key, run) =>
    worded(id, l10n, { hidden: true, attributes: { key }, run });
  return {
    menu: "tools-menu",
    popup: "menu_ToolsPopup",
    l10n: "menu-tools",
    items: [
      worded("menu_openDownloads", "menu-tools-downloads", {
        attributes: { command: "Tools:Downloads", key: "key_openDownloads" },
      }),
      withId("menu_openAddons", {
        label: () => text("menubar-extensions"),
        accesskey: () => text("menubar-extensions-accesskey"),
        attributes: { command: "Tools:Addons", key: "key_openAddons" },
      }),
      withId(BATTERY_SAVER_MENU_ITEM_ID, {
        label: () => text("menubar-battery-saver"),
        type: "checkbox",
        // The item's state is Battery Saver's: the menu's own toggle of
        // `checked` is put back from it as the menu opens.
        autocheck: false,
        run: () => lazy.SvalBatterySaver.toggleForNow(),
      }),
      line("devToolsSeparator"),
      worded("browserToolsMenu", "menu-tools-browser-tools", {
        popupAttributes: { id: "menuWebDeveloperPopup" },
        items: [
          worded("menu_taskManager", "menu-tools-task-manager", {
            attributes: {
              command: "View:AboutProcesses",
              key: "key_aboutProcesses",
            },
          }),
          worded("menu_pageSource", "menu-tools-page-source", {
            attributes: { command: "View:PageSource", key: "key_viewSource" },
          }),
        ],
      }),
      ...(IS_WIN
        ? [
            line("prefSep"),
            worded("menu_preferences", "menu-settings", { run: settings }),
          ]
        : []),
      // macOS 13 named Preferences Settings, and `AquifyMenuBar` takes the
      // one its version names.
      ...(IS_MAC
        ? [
            appMenu(
              "menu_preferences",
              "menu-application-preferences",
              "key_preferencesCmdMac",
              settings
            ),
            appMenu(
              "menu_settings",
              "menu-application-settings",
              "key_preferencesCmdMac",
              settings
            ),
            appMenu("menu_mac_services", "menu-application-services"),
            appMenu(
              "menu_mac_hide_app",
              "menu-application-hide-this",
              "key_hideThisAppCmdMac"
            ),
            appMenu(
              "menu_mac_hide_others",
              "menu-application-hide-other",
              "key_hideOtherAppsCmdMac"
            ),
            appMenu("menu_mac_show_all", "menu-application-show-all"),
          ]
        : []),
    ],
    showing() {
      // A native menu bar checks an item that has the attribute, whatever its
      // value (`nsMenuItemX::SetChecked`).
      win.document
        .getElementById(BATTERY_SAVER_MENU_ITEM_ID)
        .toggleAttribute("checked", lazy.SvalBatterySaver.active);
    },
  };
}

/**
 * macOS's Window menu, which macOS fills with the open windows after
 * `sep-window-list` (`macWindowMenu.js`). Its items stay as built: macOS
 * adds to this menu, which changing it at run time breaks.
 *
 * @returns {object}
 */
function windowMenu() {
  return {
    menu: "windowMenu",
    popup: "windowPopup",
    l10n: "menu-window-menu",
    items: [
      line("window-minimizeSeparator"),
      withId("menu_minimizeWindow", {
        l10n: { id: "window-minimize-command" },
        attributes: {
          command: "cmd_minimizeWindow",
          key: "key_minimizeWindow",
        },
      }),
      // Its label is the command's.
      withId("menu_zoomWindow", { attributes: { command: "zoomWindow" } }),
      line("sep-window-list"),
    ],
  };
}

/**
 * The Help menu. macOS moves About into the application menu
 * (`nsMenuBarX::AquifyMenuBar`), and finds this menu by its id
 * (`nsMenuX`).
 *
 * @param {Window} win
 * @returns {object}
 */
function helpMenu(win) {
  return {
    menu: "helpMenu",
    popup: "menu_HelpPopup",
    l10n: "menu-help",
    items: [
      withId("menu_openHelp", {
        label: () => text("menubar-documentation"),
        accesskey: () => text("menubar-documentation-accesskey"),
        run: () => win.openHelpLink("firefox-help"),
      }),
      withId(FEEDBACK_MENU_ITEM_ID, {
        label: () => text("menubar-send-feedback"),
        run: () => lazy.SvalFeedbackForm.open(win),
      }),
      withId("sval-help-reddit", {
        label: () => text("menubar-reddit"),
        run: () =>
          win.openTrustedLinkIn("https://www.reddit.com/r/Sval/", "tab"),
      }),
      withId("sval-help-bluesky", {
        label: () => text("menubar-bluesky"),
        run: () =>
          win.openTrustedLinkIn(
            "https://bsky.app/profile/sval-browser.bsky.social",
            "tab"
          ),
      }),
      // Help › Record Performance, worded as the menu opens for what it does
      // next, and disabled while a private window is open
      // (`SvalProfiler.canRecord`).
      withId(RECORD_MENU_ITEM_ID, {
        label: () => lazy.SvalProfiler.label,
        run: () => lazy.SvalProfiler.toggle(),
      }),
      // Troubleshoot Mode lasts until Sval restarts, so its item names the
      // way out while it is on.
      worded(
        "helpSafeMode",
        Services.appinfo.inSafeMode
          ? "menu-help-exit-troubleshoot-mode"
          : "menu-help-enter-troubleshoot-mode2",
        { run: () => win.safeModeRestart() }
      ),
      line("aboutSeparator"),
      worded("aboutName", "menu-about", { run: () => win.openAboutDialog() }),
      // An enterprise policy's support link (`SupportMenu`), shown only
      // where a policy sets one.
      line("helpPolicySeparator", { hidden: true }),
      withId("helpPolicySupport", {
        hidden: true,
        run: () =>
          win.openTrustedLinkIn(
            Services.policies.getSupportMenu().URL.href,
            "tab"
          ),
      }),
    ],
    showing() {
      const doc = win.document;
      doc
        .getElementById("helpSafeMode")
        .toggleAttribute("disabled", !Services.policies.isAllowed("safeMode"));
      const record = doc.getElementById(RECORD_MENU_ITEM_ID);
      record.setAttribute("label", lazy.SvalProfiler.label);
      record.toggleAttribute("data-recording", lazy.SvalProfiler.recording);
      record.toggleAttribute("disabled", !lazy.SvalProfiler.canRecord);
      const support = Services.policies.getSupportMenu();
      if (support) {
        const item = doc.getElementById("helpPolicySupport");
        item.setAttribute("label", support.Title);
        if ("AccessKey" in support) {
          item.setAttribute("accesskey", support.AccessKey);
        }
        item.hidden = false;
        doc.getElementById("helpPolicySeparator").hidden = false;
      }
    },
  };
}

/**
 * @param {Window} win
 * @returns {object[]} the bar's menus, in order.
 */
function menusOf(win) {
  return [
    fileMenu(win),
    editMenu(win),
    viewMenu(win),
    workspacesMenu(win),
    favoritesMenu(win),
    historyMenu(win),
    tabMenu(win),
    toolsMenu(win),
    IS_MAC ? windowMenu() : null,
    helpMenu(win),
  ].filter(Boolean);
}

/**
 * Every item of `items` at any depth, submenus' included.
 *
 * @param {Array<object|string|null>} items
 * @returns {object[]}
 */
function allItems(items) {
  return items
    .filter(item => item && typeof item === "object")
    .flatMap(item => [item, ...allItems(item.items ?? [])]);
}

/**
 * Takes the fields `SvalMenu` does not read out of an item, its submenus'
 * included, gives its Fluent arguments to its `l10n`, and reads the text
 * Sval words it with: a `label` or an `accesskey` that is a function, which
 * `relabel` calls again when the language changes.
 *
 * @param {object|string|null} item
 * @returns {object|string|null}
 */
function forSvalMenu(item) {
  if (!item || typeof item !== "object") {
    return item;
  }
  const rest = { ...item };
  delete rest.run;
  delete rest.needs;
  delete rest.l10nArgs;
  delete rest.accesskey;
  if (typeof item.label === "function") {
    rest.label = item.label();
  }
  if (item.accesskey) {
    rest.attributes = { ...rest.attributes, accesskey: item.accesskey() };
  }
  if (item.l10nArgs) {
    rest.l10n = { ...rest.l10n, args: item.l10nArgs };
  }
  if (rest.items) {
    rest.items = rest.items.map(forSvalMenu);
  }
  return rest;
}

/**
 * Words a menu of the bar that Sval words itself.
 *
 * @param {Element} menu
 * @param {object} spec Its menu, as `menusOf` gives it.
 */
function labelMenu(menu, spec) {
  if (!spec.l10n) {
    menu.setAttribute("label", spec.label());
    menu.setAttribute("accesskey", spec.accesskey());
  }
}

/**
 * Reads again, in the language Sval runs in, the text Sval words the bar's
 * menus and items with. Fluent translates the rest again itself.
 *
 * Each element keeps its place and takes its new `label`, which macOS's
 * menu bar follows on a menu and on an item (`nsMenuX` and `nsMenuItemX`,
 * `ObserveAttributeChanged`). A menu taken out and put back would have
 * macOS build the bar again. An item's key stays on its `key` attribute.
 *
 * An item a menu words for its state as it opens (`showing`) takes the
 * wording it was built with until its menu next opens.
 *
 * @param {Window} win
 * @param {object[]} specs The bar's menus, as `menusOf` gave them.
 */
function relabel(win, specs) {
  const doc = win.document;
  for (const spec of specs) {
    // In a narrow window the menu may be inside the bar's ».
    const menu = doc.getElementById(spec.menu);
    const popup = menu?.querySelector(":scope > menupopup");
    if (!popup) {
      continue;
    }
    labelMenu(menu, spec);
    const items = typeof spec.items === "function" ? spec.items() : spec.items;
    for (const item of allItems(items)) {
      const el =
        typeof item.label === "function" || item.accesskey
          ? popup.querySelector(`[${MENU_ID_ATTR}="${CSS.escape(item.id)}"]`)
          : null;
      if (!el) {
        continue;
      }
      if (typeof item.label === "function") {
        el.setAttribute("label", item.label());
      }
      if (item.accesskey) {
        el.setAttribute("accesskey", item.accesskey());
      }
    }
    spec.languageChanged?.(popup);
  }
}

/**
 * Sval's default for Firefox's private-window shortcut: Accel+Shift+N, the
 * key Chrome and Safari use (launcher spec §3), in every window with the
 * menu bar, so New Private Window names it in each. Accel+Shift+P stays a
 * private-window key through a key of Sval's own, because
 * `key_privatebrowsing` holds one key.
 *
 * Set as the document parses, before the window's first layout, so the
 * element carries the key before `CustomKeys` saves it as the default. The
 * element loses `data-l10n-id`, as `CustomKeys` removes it from a key it
 * changes: Fluent would otherwise set `key` back to Firefox's letter.
 *
 * @param {Document} doc A document whose `#mainKeyset` has parsed.
 */
function bindPrivateWindowKey(doc) {
  const key = doc.getElementById("key_privatebrowsing");
  key?.removeAttribute("data-l10n-id");
  key?.setAttribute("key", "N");
  key?.setAttribute("modifiers", "accel,shift");

  // Firefox removes `key_privatebrowsing` where private browsing is off
  // (`gBrowserInit.onLoad`), and Accel+Shift+P goes with it.
  if (!lazy.PrivateBrowsingUtils.enabled) {
    return;
  }
  const alsoP = doc.createXULElement("key");
  alsoP.id = "sval-key-private-window-p";
  alsoP.setAttribute("command", "Tools:PrivateBrowsing");
  alsoP.setAttribute("key", "P");
  alsoP.setAttribute("modifiers", "accel,shift");
  alsoP.setAttribute("reserved", "true");
  const keyset = doc.createXULElement("keyset");
  keyset.append(alsoP);
  doc.getElementById("mainKeyset")?.after(keyset);
}

export const SvalMenuBar = {
  /**
   * Builds the menu bar in `win`'s `#main-menubar`, as its document parses.
   *
   * @param {Window} win A window whose markup holds `#main-menubar`.
   */
  build(win) {
    const doc = win.document;
    const bar = doc.getElementById("main-menubar");
    const browser = isBrowserWindow(win);
    const runs = new Map();
    const needsBrowser = new Set();
    bindPrivateWindowKey(doc);
    const specs = menusOf(win);
    // The window owns the redraw, so the hidden window's bar, which macOS
    // shows while no other window is open, changes language as well.
    onLanguageChange(win, () => relabel(win, specs));
    for (const spec of specs) {
      const menu = doc.createXULElement("menu");
      menu.id = spec.menu;
      if (spec.l10n) {
        doc.l10n.setAttributes(menu, spec.l10n);
      }
      labelMenu(menu, spec);
      const popup = doc.createXULElement("menupopup");
      popup.id = spec.popup ?? `${spec.menu}-popup`;
      // Styled as Sval's menus once `SvalHeader` loads `sval-menu.css` after
      // the header's sheet, whose palettes it reads. macOS draws them
      // natively.
      popup.setAttribute("sval-menu", "");
      menu.append(popup);
      bar.append(menu);
      const items =
        typeof spec.items === "function" ? spec.items() : spec.items;
      SvalMenu.fill(popup, items.map(forSvalMenu), { look: null });
      spec.built?.(popup);
      for (const item of allItems(items)) {
        if (item.run) {
          runs.set(item.id, item.run);
        }
        if (item.needs === "browser" && !browser) {
          needsBrowser.add(item.id);
        }
      }
      popup.addEventListener("popupshowing", event => {
        if (event.target === popup) {
          spec.showing?.(popup);
          for (const id of needsBrowser) {
            popup
              .querySelector(`[${MENU_ID_ATTR}="${CSS.escape(id)}"]`)
              ?.setAttribute("disabled", "true");
          }
        } else {
          spec.submenuShowing?.(event);
        }
      });
      if (spec.onHidden) {
        popup.addEventListener("popuphidden", event => {
          if (event.target === popup) {
            spec.onHidden();
          }
        });
      }
      if (spec.command) {
        popup.addEventListener("command", event => spec.command(event));
      }
    }
    bar.addEventListener("command", event => {
      const id = event.target.getAttribute?.(MENU_ID_ATTR);
      const run = id && !needsBrowser.has(id) && runs.get(id);
      if (!run) {
        return;
      }
      try {
        const result = run(event);
        result?.catch?.(err =>
          lazy.SvalLog.error(
            `menu bar: ${id} failed: ${lazy.SvalLog.errorName(err)}`
          )
        );
      } catch (err) {
        lazy.SvalLog.error(
          `menu bar: ${id} failed: ${lazy.SvalLog.errorName(err)}`
        );
      }
    });
  },
};
