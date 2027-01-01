/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Puts the workspace panel into every browser window, from Sval's own files.
 *
 * Firefox calls the window category hooks `sval.manifest` registers: one before
 * the window's first layout, which mounts the panel's container, stylesheet and
 * script, and one at the end of delayed startup, which starts it. Mounting
 * this way costs no patch against `browser.xhtml`, `browser-box.inc.xhtml` or
 * `browser-init.js`, three of the files Mozilla changes most.
 */

import { titleOrigin } from "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs";
import { SvalTabBrowser } from "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs";
import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { PrivateBrowsingUtils } from "resource://gre/modules/PrivateBrowsingUtils.sys.mjs";
import { SvalMarkupUI } from "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs";
import { SvalDirectPlaces } from "moz-src:///browser/components/sval/SvalDirectPlaces.sys.mjs";
import { SvalExtensionButtonMenu } from "moz-src:///browser/components/sval/SvalExtensionButtonMenu.sys.mjs";
import { SvalFullScreen } from "moz-src:///browser/components/sval/SvalFullScreen.sys.mjs";
import { SvalFavorites } from "moz-src:///browser/components/sval/SvalFavorites.sys.mjs";
import { SvalFirefox } from "moz-src:///browser/components/sval/SvalFirefox.sys.mjs";
import { SvalHeader } from "moz-src:///browser/components/sval/SvalHeader.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalLauncher } from "moz-src:///browser/components/sval/SvalLauncher.sys.mjs";
import { LAUNCHER_FTL } from "moz-src:///browser/components/sval/SvalLauncherTabs.sys.mjs";
import {
  MENU_ID_ATTR,
  SvalMenu,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { splitMenuItems } from "moz-src:///browser/components/sval/SvalPanelRowMenu.sys.mjs";
import { onLanguageChange } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import { SvalPanelReveal } from "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs";
import { SvalToolbar } from "moz-src:///browser/components/sval/SvalToolbar.sys.mjs";
import { SvalCritical } from "moz-src:///browser/components/sval/SvalCritical.sys.mjs";
import { SvalRestore } from "moz-src:///browser/components/sval/SvalRestore.sys.mjs";
import { SvalPeek } from "moz-src:///browser/components/sval/SvalPeek.sys.mjs";
import { SvalPagePopup } from "moz-src:///browser/components/sval/SvalPagePopup.sys.mjs";
import { SvalShortcuts } from "moz-src:///browser/components/sval/SvalShortcuts.sys.mjs";
import { SvalSidebar } from "moz-src:///browser/components/sval/SvalSidebar.sys.mjs";
import { SvalTabs } from "moz-src:///browser/components/sval/SvalTabs.sys.mjs";
import { SvalTabSwitcher } from "moz-src:///browser/components/sval/SvalTabSwitcher.sys.mjs";
import { SvalCtrlTab } from "moz-src:///browser/components/sval/SvalCtrlTab.sys.mjs";
import { SvalTextSize } from "moz-src:///browser/components/sval/SvalTextSize.sys.mjs";
import { SvalTabHoverPreview } from "moz-src:///browser/components/sval/SvalTabHoverPreview.sys.mjs";
import {
  isHandedToAgent,
  pendingHandOffs,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import { SvalWindowEdges } from "moz-src:///browser/components/sval/SvalWindowEdges.sys.mjs";
import { SvalWindowWorkspace } from "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs";

const HTML_NS = "http://www.w3.org/1999/xhtml";
const PANEL_CSS = "chrome://browser/content/sval/sval-panel.css";
const ROLES_CSS = "chrome://browser/content/sval/sval-roles.css";
const ELEMENTS_URL = "chrome://browser/content/sval/elements/sval-elements.mjs";
/** The panel's side on its container, which `sval-panel.css` places it by. */
const PLACEMENT_ATTR = "sval-placement";
/**
 * The xulStore key of the panel's width as the last window drew it
 * (`SvalPanel._applyPanelWidth`), a `style.width` value or empty for the
 * stylesheet's default.
 */
export const PANEL_WIDTH_KEY = "sval-width";
/**
 * The window class an agent's window, a Peek and a Picture-in-Picture window
 * carry on Linux. A video's names its own (`player.xhtml`). Gecko gives
 * a window's `windowclass` to Wayland as its app id and to X11 as its
 * `WM_CLASS` (`nsWindow::SetWindowClass`), reading it as the window's first
 * layout starts (`AppWindow::BeforeStartLayout`), before it shows. A tiling window
 * manager such as Hyprland places a window by its class as it maps, so a
 * user's rule can send agents' windows to a desktop of their own and float
 * Peeks. Each class has a hidden desktop entry of its name in the Linux
 * packages, which docks match to give the window Sval's icon.
 */
export const WINDOW_CLASSES = Object.freeze({
  agent: "sval-agent",
  peek: "sval-peek",
  pip: "sval-pip",
});

/**
 * What an agent's window adds to Sval's AppUserModelID for its taskbar
 * group on Windows, as Firefox adds `;PrivateBrowsingAUMID` for a private
 * window's (`WinTaskbar::GetAppUserModelID`).
 */
const AGENT_TASKBAR_SUFFIX = ";SvalAgentAUMID";

/**
 * Gives an agent's window a taskbar group of its own on Windows, so Sval's
 * pinned icon stands for the user's windows alone: with only an agent's
 * window open, a click on it starts Sval again, which opens one of the
 * user's in the Sval already running. The window's handle exists before its
 * first layout, as `setGroupIdForWindow` needs (`WinTaskbar::
 * SetWindowAppUserModelProp`).
 *
 * @param {Window} win An agent's window.
 */
export function groupAgentWindow(win) {
  if (AppConstants.platform != "win") {
    return;
  }
  try {
    const taskbar = Cc["@mozilla.org/windows-taskbar;1"].getService(
      Ci.nsIWinTaskbar
    );
    taskbar.setGroupIdForWindow(
      win,
      `${taskbar.defaultGroupId}${AGENT_TASKBAR_SUFFIX}`
    );
  } catch (err) {
    SvalLog.warn(
      `an agent's window kept Sval's taskbar group: ${SvalLog.errorName(err)}`
    );
  }
}
/**
 * The panel's scripts. `sval-panel.js` declares `SvalPanel`, and each of the
 * others adds the methods of one part of the panel to it, so it comes first.
 */
const PANEL_SCRIPTS = [
  "chrome://browser/content/sval/sval-panel.js",
  "chrome://browser/content/sval/sval-panel-input.js",
  "chrome://browser/content/sval/sval-panel-rows.js",
  "chrome://browser/content/sval/sval-panel-refresh.js",
  "chrome://browser/content/sval/sval-panel-switcher.js",
  "chrome://browser/content/sval/sval-panel-appearance.js",
  "chrome://browser/content/sval/sval-panel-workspace.js",
  "chrome://browser/content/sval/sval-panel-activation.js",
  "chrome://browser/content/sval/sval-panel-edits.js",
  "chrome://browser/content/sval/sval-panel-splits.js",
  "chrome://browser/content/sval/sval-panel-start.js",
  "chrome://browser/content/sval/sval-panel-first-run.js",
  "chrome://browser/content/sval/sval-panel-layout.js",
  "chrome://browser/content/sval/sval-panel-sync.js",
  "chrome://browser/content/sval/sval-panel-folder.js",
  "chrome://browser/content/sval/sval-panel-pages.js",
  "chrome://browser/content/sval/sval-panel-undo.js",
];
const NOTIFICATION_BAR_CSS =
  "chrome://browser/content/sval/notification-bar.css";

const BOOKMARKS_TOOLBAR_PREF = "browser.toolbars.bookmarks.visibility";

/**
 * Firefox's bookmarks toolbar has no place in Sval: Favorites are reached
 * from the panel, under the workspace (import spec §6), and a second, global
 * row above the page would show the same links twice. Its pref is locked to
 * "never". Its name (`toolbarname`) goes, with the Fluent id that sets it
 * again when the language changes, and its keyboard shortcut is
 * disabled. Its entries in the bookmarks button's menu and the app
 * menu are hidden in `sval-panel.css`, because the app menu's is cloned from a
 * template later than this runs.
 *
 * @param {Document} doc A browser window's document.
 */
function removeBookmarksToolbar(doc) {
  // Set here, outside the branding directory: every branding file is part of
  // the Gecko key, and changing the key means compiling Gecko again.
  Services.prefs
    .getDefaultBranch("")
    .setCharPref(BOOKMARKS_TOOLBAR_PREF, "never");
  Services.prefs.lockPref(BOOKMARKS_TOOLBAR_PREF);
  const bar = doc.getElementById("PersonalToolbar");
  for (const name of [
    "data-l10n-id",
    "data-l10n-attrs",
    "toolbarname",
    "aria-label",
  ]) {
    bar?.removeAttribute(name);
  }
  doc
    .getElementById("viewBookmarksToolbarKb")
    ?.setAttribute("disabled", "true");
}

/**
 * Sval's default for Firefox's add-split shortcut, `key_addTabSplitView`,
 * which Firefox ships with no key: Control+Plus on macOS, Control+Shift+Plus
 * on Windows and Linux (split-view spec §8). Set before the window's first
 * layout, so it is on the element before `CustomKeys` saves the element's own
 * key as its default at the window's load, and Settings' Keyboard shortcuts
 * pane shows the platform's key as the default and resets to it
 * (`CustomKeys:GetDefaultKey`). Gecko reads a keyset's keys at its first key
 * event (`XULKeySetGlobalKeyListener::EnsureHandlers`), which comes later.
 *
 * On macOS the key matches Plus with Shift ignored
 * (`WidgetKeyboardEvent::GetShortcutKeyCandidates`), as `key_fullZoomEnlarge`
 * does for Command+Plus, so it is Control+Shift+= on a US layout and Control
 * with the Plus key on a German or Spanish one, which type Plus unshifted.
 * Zoom is Command there, and no other `<key>` in the window takes
 * Control+Plus.
 *
 * On Windows and Linux, Control+Plus is zoom. Plus is what the = key types
 * with Shift, so the press matches this key exactly and before
 * `key_fullZoomEnlarge`, which matches it only with Shift ignored; Control+=
 * and the keypad's + still zoom.
 *
 * @param {Document} doc A browser window's document.
 */
function bindSplitViewKey(doc) {
  const key = doc.getElementById("key_addTabSplitView");
  key?.setAttribute("key", "+");
  key?.setAttribute(
    "modifiers",
    AppConstants.platform === "macosx" ? "control" : "control,shift"
  );
}

/**
 * Makes the new-window command, Accel+N and File > New Window, open the new
 * window on the next workspace down from this window's (launcher spec §3).
 * Firefox's command opens a window and leaves it to take the first workspace
 * no window shows (`SvalWindowWorkspace.adoptOrCreate`), so the command is
 * answered here, on the command element, before `mainCommandSet`'s listener.
 * A window with no panel, a Peek, keeps Firefox's. Sval turns the AI
 * window off (`browser_sval_no_ai.js`), so Firefox's branch for it never runs.
 *
 * @param {Document} doc A browser window's document.
 */
function openNewWindowOnNextWorkspace(doc) {
  const win = doc.defaultView;
  doc.getElementById("cmd_newNavigator")?.addEventListener("command", event => {
    if (!win.SvalPanel) {
      return;
    }
    event.stopImmediatePropagation();
    SvalWindowWorkspace.of(win).openWindowOnNext();
  });
}

/**
 * Answers the add-split command, the shortcut's, with the panel's own
 * (`SvalPanel.openSplitPicker`), which writes the split to the tree before
 * the window shows it: a pane showing the picker beside the selected tab,
 * joining its split while the split has room (split-view spec §6.3). It runs
 * on the command element, before `mainCommandSet`'s listener runs
 * `BrowserCommands.addTabSplitView`. A window with no panel, a Peek, keeps
 * Firefox's command.
 *
 * @param {Document} doc A browser window's document.
 */
function addPaneToSplitOnCommand(doc) {
  const win = doc.defaultView;
  doc
    .getElementById("Browser:AddTabSplitView")
    ?.addEventListener("command", event => {
      const panel = win.SvalPanel;
      if (!panel?.observer) {
        return;
      }
      event.stopImmediatePropagation();
      panel.openSplitPicker();
    });
}

/**
 * Has Close Both Tabs and Close All Tabs in the header's split menu offer
 * Undo, as the panel's own Close All does (`SvalPanel.closeSplitOf`).
 * Answered on the command element, before the listener Firefox closes the
 * tabs from (`splitViewCommandSet`).
 *
 * @param {Document} doc A browser window's document.
 */
function closeSplitOnCommand(doc) {
  const win = doc.defaultView;
  doc
    .getElementById("splitViewCmd_closeTabs")
    ?.addEventListener("command", event => {
      const tab = SvalTabBrowser.of(win)?.selectedTab;
      if (tab?.splitview && win.SvalPanel) {
        event.stopImmediatePropagation();
        win.SvalPanel.closeSplitOf(tab);
      }
    });
}

/**
 * Fills Firefox's split-view menu, which the toolbar's split button and each
 * pane's footer open, with the entries a pane's row menu has for its split,
 * and Reverse Tabs (split-view spec §6.4). From a footer they act on that
 * pane, and Close closes it alone, leaving the others split. The toolbar's
 * button is no one pane's, so its menu moves no pane, and its Close reads
 * "Close Both Tabs" for two and "Close All Tabs" for more.
 *
 * @param {Document} doc A browser window's document.
 */
function fitSplitViewMenu(doc) {
  const menu = doc.getElementById("split-view-menu");
  if (!menu) {
    return;
  }
  const commands = Object.keys(splitMenuItems());
  const fill = () => {
    const items = splitMenuItems();
    SvalMenu.fill(
      menu,
      [
        items.addTabToSplit,
        items.separate,
        items.movePaneLeft,
        items.movePaneRight,
        {
          id: "reverseTabs",
          l10n: { id: "split-view-menuitem-reverse-tabs" },
          attributes: { command: "splitViewCmd_reverseTabs" },
        },
        items.renameSplit,
        "separator",
        {
          id: "closeTabs",
          l10n: { id: "split-view-menuitem-close-both-tabs" },
          attributes: { command: "splitViewCmd_closeTabs" },
        },
        {
          id: "closeTab",
          l10n: { id: "split-view-menuitem-close-tab" },
          attributes: { id: "sval-split-view-close-tab" },
        },
      ],
      { look: null }
    );
  };
  fill();
  const itemOf = id => menu.querySelector(`[${MENU_ID_ATTR}="${id}"]`);

  const win = doc.defaultView;
  // The row menu's items are worded as they are read, so they are read
  // again in the language Sval changes to.
  onLanguageChange(win, () => {
    if (menu.state === "closed") {
      fill();
    }
  });
  // The pane whose footer opened the menu, or null for the toolbar's
  // button, as the menu shows.
  let pane = null;
  menu.addEventListener("popupshowing", event => {
    if (event.target !== menu) {
      return;
    }
    const { anchorNode } = menu;
    const split = SvalTabBrowser.of(win).activeSplitView;
    pane = anchorNode?.closest("split-view-footer")
      ? (split?.tabs.find(tab =>
          doc.getElementById(tab.linkedPanel)?.contains(anchorNode)
        ) ?? null)
      : null;
    win.SvalPanel?.rowMenu.syncSplitMenu(
      menu,
      pane ?? SvalTabBrowser.of(win).selectedTab
    );
    for (const id of ["movePaneLeft", "movePaneRight"]) {
      itemOf(id).hidden = !pane;
    }
    const closeAll = itemOf("closeTabs");
    closeAll.hidden = !!pane;
    itemOf("closeTab").hidden = !pane;
    doc.l10n.setAttributes(
      closeAll,
      (split?.tabs.length ?? 0) > 2
        ? "split-view-menuitem-close-all-tabs"
        : "split-view-menuitem-close-both-tabs"
    );
  });
  menu.addEventListener("command", event => {
    const id = event.target.getAttribute(MENU_ID_ATTR);
    if (id === "closeTab") {
      if (pane && !pane.closing) {
        SvalTabBrowser.of(win).closeTabs([pane]);
      }
    } else if (commands.includes(id)) {
      win.SvalPanel?.rowMenu.runSplitCommand(
        id,
        pane ?? SvalTabBrowser.of(win).selectedTab
      );
    }
  });
}

/**
 * Draws the title {@link mountPopupTitle} gives a popup: whose page it is,
 * then the page's own title.
 *
 * @param {Window} win A browser window.
 */
function drawPopupTitle(win) {
  const doc = win.document;
  const tabs = SvalTabBrowser.of(win);
  const uri = tabs.currentURI;
  const from = titleOrigin(win, uri);
  const origin = doc.getElementById("sval-popup-origin");
  origin.firstChild.textContent = from;
  origin.toggleAttribute(
    "data-site",
    uri.schemeIs("https") || uri.schemeIs("http")
  );
  const { label } = tabs.selectedTab;
  doc.getElementById("sval-popup-page-title").textContent = from
    ? `- ${label}`
    : label;
}

/**
 * Keeps the titles of a popup with no address on the page it shows: a page
 * with the last one's title changes no label.
 *
 * @param {Window} win A browser window.
 */
function followPopupTitle(win) {
  if (win.toolbar.visible) {
    return;
  }
  const tabs = SvalTabBrowser.of(win);
  tabs.addTabsProgressListener({
    onLocationChange(browser) {
      if (browser === tabs.selectedBrowser) {
        tabs.updateTitlebar();
        drawPopupTitle(win);
      }
    },
  });
}

/**
 * Gives a popup with no address, such as an extension's prompt
 * (`windows.create`), its page's title in the row its window buttons sit
 * in, where a page's popup shows its address (`sval-panel.css`).
 *
 * @param {Window} win A browser window.
 */
function mountPopupTitle(win) {
  if (win.toolbar.visible) {
    return;
  }
  const doc = win.document;
  const title = doc.createElement("div");
  title.id = "sval-popup-title";
  const origin = doc.createElement("span");
  origin.id = "sval-popup-origin";
  const text = doc.createElement("bdi");
  text.dir = "ltr";
  origin.append(text);
  const pageTitle = doc.createElement("span");
  pageTitle.id = "sval-popup-page-title";
  title.append(origin, pageTitle);
  doc.getElementById("nav-bar-customization-target").after(title);
  win.addEventListener("TabAttrModified", event => {
    if (event.target.selected) {
      drawPopupTitle(win);
    }
  });
}

/**
 * Puts the window's notification bars across the web view pane, under the
 * header and right of the panel, with Sval's stylesheet. Firefox keeps both
 * its boxes in `#notifications-toolbar`: the tab box's deck
 * (`gBrowser.getTabNotificationDeck`) and the window's (`gNotificationBox`,
 * prepended). Both find the toolbar by id, so moving it into the tab box,
 * above the panels, moves every bar and changes nothing that shows one.
 *
 * @param {Window} win A browser window.
 */
function mountNotificationBars(win) {
  win.windowUtils.loadSheetUsingURIString(
    NOTIFICATION_BAR_CSS,
    win.windowUtils.AUTHOR_SHEET
  );
  const doc = win.document;
  const toolbar = doc.getElementById("notifications-toolbar");
  doc.getElementById("tabbrowser-tabbox")?.prepend(toolbar);
}

/**
 * Puts the workspace panel in the window's F6 cycle, which Gecko moves
 * between documents (`nsFocusManager`, `MOVEFOCUS_FORWARDDOC`): the panel is
 * part of the chrome document, whose stop is only the address bar
 * (`retargetdocumentfocus`). The panel's stop comes after the address bar's:
 * F6 from the chrome document goes to the tree, at the row its roving
 * `tabindex` keeps, and on from there as from the address bar. Shift+F6 runs
 * the other way: from the page to the tree, and from the tree to the address
 * bar. A hidden panel is no stop.
 *
 * @param {Window} win A browser window.
 */
function addPanelToF6(win) {
  const doc = win.document;
  win.addEventListener(
    "keydown",
    event => {
      if (
        event.key !== "F6" ||
        event.defaultPrevented ||
        event.ctrlKey ||
        event.altKey ||
        event.metaKey
      ) {
        return;
      }
      const panel = doc.getElementById("sval-panel-container");
      const row = panel?.querySelector('[role="tree"] [tabindex="0"]');
      if (!row?.checkVisibility({ visibilityProperty: true })) {
        return;
      }
      const focused = doc.activeElement;
      const inPanel = panel.contains(focused);
      // Focus in a page or a sidebar is on its `<browser>` here.
      const inChrome =
        !inPanel &&
        focused &&
        focused !== doc.documentElement &&
        focused.localName !== "browser";
      if (
        event.shiftKey &&
        focused === SvalTabBrowser.of(win).selectedBrowser
      ) {
        Services.focus.setFocus(row, Services.focus.FLAG_BYKEY);
      } else if (event.shiftKey && inPanel) {
        const urlbar = doc.getElementById(
          doc.documentElement.getAttribute("retargetdocumentfocus")
        );
        if (!urlbar) {
          return;
        }
        Services.focus.setFocus(urlbar, Services.focus.FLAG_BYKEY);
      } else if (!event.shiftKey && inChrome) {
        Services.focus.setFocus(row, Services.focus.FLAG_BYKEY);
      } else {
        return;
      }
      event.preventDefault();
      event.stopPropagation();
    },
    true
  );
}

/**
 * The windows whose panel draws as they load (`SvalPanel.drawBeforeFirstPaint`):
 * new windows beside another of the user's.
 */
const drawnAtLoad = new WeakSet();

/**
 * The root attribute of a window kept hidden until its panel has drawn,
 * which `gBrowserInit.onLoad` reads to start the window without waiting for
 * a paint that a hidden window never makes.
 */
const HELD_ATTRIBUTE = "svalheld";

/**
 * Keeps `win` from showing when its document has loaded: `AppWindow`
 * shows a window at chrome load only when nothing has set its visibility
 * before then (`AppWindow::SetVisibility`, `mShowAfterLoad`).
 *
 * @param {Window} win A window being mounted.
 */
function holdWindow(win) {
  win.document.documentElement.setAttribute(HELD_ATTRIBUTE, "");
  win.docShell.treeOwner.QueryInterface(Ci.nsIBaseWindow).visibility = false;
}

/** The id of the splash a launch's window shows ({@link showLaunchSplash}). */
const SPLASH_ID = "sval-launch-splash";

/** How long the splash takes to fade once the panel has drawn. */
const SPLASH_FADE_MS = 150;

/**
 * Covers a launch's window with Sval's night sky and mark from its first
 * paint. Its panel waits on the launch's first read of the Workspaces and
 * draws nothing until then, and the splash stands in for it
 * ({@link endLaunchSplash}).
 *
 * @param {Window} win A window being mounted.
 */
export function showLaunchSplash(win) {
  const doc = win.document;
  const splash = doc.createElementNS(HTML_NS, "div");
  splash.id = SPLASH_ID;
  splash.setAttribute("aria-hidden", "true");
  const mark = doc.createElementNS(HTML_NS, "img");
  mark.src = "chrome://browser/content/sval/home/mark.svg";
  mark.alt = "";
  splash.append(mark);
  doc.body.append(splash);
}

/**
 * Fades away the splash {@link showLaunchSplash} put up, and removes it. A
 * window without one is left as it is.
 *
 * @param {Window} win
 * @returns {Promise<void>} Settles once the splash is gone.
 */
export async function endLaunchSplash(win) {
  const splash = win.closed ? null : win.document.getElementById(SPLASH_ID);
  if (!splash || splash.hasAttribute("data-leaving")) {
    return;
  }
  splash.setAttribute("data-leaving", "");
  if (!win.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    try {
      await splash.animate([{ opacity: 1 }, { opacity: 0 }], {
        duration: SPLASH_FADE_MS,
        easing: "ease-out",
        fill: "forwards",
      }).finished;
    } catch {
      // The window closed mid-fade, which cancels it.
    }
  }
  splash.remove();
}

/**
 * Shows a window {@link holdWindow} kept hidden, and fades a launch's
 * window's splash ({@link showLaunchSplash}) once its panel's start has
 * ended. First run's dialog fades the splash earlier, at the step whose
 * choices change the window (`first-run.js`). A window that is neither is
 * left as it is.
 *
 * @param {Window} win
 */
function showHeldWindow(win) {
  endLaunchSplash(win);
  if (
    win.closed ||
    !win.document.documentElement.hasAttribute(HELD_ATTRIBUTE)
  ) {
    return;
  }
  win.document.documentElement.removeAttribute(HELD_ATTRIBUTE);
  // Raising a window shows it (`nsFocusManager::WindowRaised`). Showing one
  // again would put it back on top of the window order
  // (`nsIWindowMediator.updateWindowTimeStamp`) after the user went to
  // another.
  if (!win.windowUtils.isParentWindowMainWidgetVisible) {
    win.docShell.treeOwner.QueryInterface(Ci.nsIBaseWindow).visibility = true;
  }
}

/**
 * @param {Window} win A window being mounted.
 * @returns {boolean} whether another of the user's own windows is open: a
 *   full browser window, neither private nor a Peek.
 */
function usersWindowOpen(win) {
  for (const other of Services.wm.getEnumerator("navigator:browser")) {
    if (
      other !== win &&
      !other.closed &&
      other.toolbar.visible &&
      !PrivateBrowsingUtils.isWindowPrivate(other) &&
      !SvalPeek.isPeek(other)
    ) {
      return true;
    }
  }
  return false;
}

export const SvalWindow = {
  /**
   * `browser-window-before-initial-xul-layout`: loads the panel's stylesheet,
   * adds its container as the first child of `#browser`, and loads its
   * script into the window, and the sidebar's box after the page
   * (`SvalSidebar`). Before the first layout, so the window never draws
   * without the panel's space.
   *
   * The stylesheet is an additional author sheet. Gecko loads one
   * synchronously (`Document::LoadAdditionalStyleSheet`), where a `<link>`
   * added at this point loads asynchronously in a session's first window, and
   * orders it after the document's own sheets
   * (`Document::FillStyleSetDocumentSheets`), so Sval's rules win the ties
   * they would as the last sheet in `<head>`.
   *
   * A Peek (`SvalPeek`) belongs to no workspace, so it gets
   * no panel and no tab watching, and nothing it shows reaches the tree. It
   * keeps the header, the notification bars and the window's keys.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    const doc = win.document;
    // First, so the roles `sval-header.css` sets for the window win over the
    // shared ones.
    win.windowUtils.loadSheetUsingURIString(
      ROLES_CSS,
      win.windowUtils.AUTHOR_SHEET
    );
    win.windowUtils.loadSheetUsingURIString(
      PANEL_CSS,
      win.windowUtils.AUTHOR_SHEET
    );
    // Through the window's own `ChromeUtils`, so "current" is the window and
    // the tags register in its `customElements`.
    win.ChromeUtils.importESModule(ELEMENTS_URL, { global: "current" });
    // Every window shows its tabs in Sval's panel or holds one page, as a
    // Peek does, so none draws Firefox's strip.
    SvalFirefox.hideTabStrip(win);

    SvalTextSize.mount(win);

    const quick = SvalPeek.isOpening(win);
    if (quick) {
      doc.documentElement.setAttribute("windowclass", WINDOW_CLASSES.peek);
      SvalPeek.mount(win);
    } else {
      if (isHandedToAgent(win)) {
        doc.documentElement.setAttribute("windowclass", WINDOW_CLASSES.agent);
        groupAgentWindow(win);
      } else if (win.browsingContext.isDocumentPiP) {
        doc.documentElement.setAttribute("windowclass", WINDOW_CLASSES.pip);
      }
      // Before the window's first tab exists, so every tab opened after it is
      // told from the one it was created with.
      SvalRestore.watchWindow(win);

      // Before the session store can have put a tab in the window, so a tab
      // closed before the window's observer attaches still loses its node.
      SvalTabs.watchWindow(win);

      const container = doc.createXULElement("vbox");
      container.id = "sval-panel-container";
      // The side the panel stood on last and its width, kept for the
      // window's first paint: this device's settings arrive later
      // (`SvalPanel._applyPlacement`, `SvalPanel._applyPanelWidth`).
      const side = Services.xulStore.getValue(
        doc.documentURI,
        container.id,
        PLACEMENT_ATTR
      );
      if (side) {
        container.setAttribute(PLACEMENT_ATTR, side);
      }
      const width = Services.xulStore.getValue(
        doc.documentURI,
        container.id,
        PANEL_WIDTH_KEY
      );
      if (width) {
        container.style.width = width;
      }
      doc.getElementById("browser").prepend(container);

      for (const url of PANEL_SCRIPTS) {
        Services.scriptloader.loadSubScript(url, win);
      }
      // A launch's window paints the look the user's last window wore, as its
      // panel's side above, until its panel draws its own Workspace's: its
      // panel waits on the launch's first read of the Workspaces and on the
      // session store reopening the last session's windows, so every window
      // that reopening brings back is a launch's. Another of
      // the user's windows draws its panel as it loads (`load`). A private
      // window's Workspace and its first tab's row are made once it has
      // opened, so it stays hidden until its panel has drawn.
      const isPrivate = PrivateBrowsingUtils.isWindowPrivate(win);
      if (
        !isPrivate &&
        !pendingHandOffs().some(([handed]) => handed === win) &&
        (SvalWindowWorkspace.reopeningSession || !usersWindowOpen(win))
      ) {
        win.SvalPanel.paintKeptLook();
        showLaunchSplash(win);
      } else if (!isPrivate) {
        drawnAtLoad.add(win);
      } else if (
        !win.gBrowserInit.isAdoptingTab() &&
        AppConstants.platform != "linux"
      ) {
        // A window opened with a tab to adopt swaps that tab's remote browser
        // in on its first paint (`gBrowserInit.onLoad`), which its panel
        // files, so it shows as it opens. On Linux, GTK drops a request to
        // raise a window that is not shown yet (`nsWindow::SetFocus` asks
        // for activation only of a shown window), so a window asked to come
        // forward while held would show behind the others.
        holdWindow(win);
      }
      SvalTabHoverPreview.mount(win);
    }
    mountNotificationBars(win);
    mountPopupTitle(win);
    SvalPagePopup.mount(win);

    removeBookmarksToolbar(doc);
    bindSplitViewKey(doc);
    openNewWindowOnNextWorkspace(doc);
    addPaneToSplitOnCommand(doc);
    closeSplitOnCommand(doc);
    fitSplitViewMenu(doc);
    SvalFavorites.mount(win);
    SvalFullScreen.mount(win);
    // The address bar's view words Sval's rows from the window's own
    // localization (`SvalLauncherView`'s `L10nCache` on `document.l10n`).
    win.MozXULElement.insertFTLIfNeeded(LAUNCHER_FTL);
    SvalSidebar.mount(win);
    SvalHeader.mount(win);
    SvalExtensionButtonMenu.mount(win);
    SvalLauncher.mount(win);
    SvalTabSwitcher.mount(win);
    SvalShortcuts.startWindow(win);
    SvalWindowEdges.mount(win);
    if (!quick) {
      addPanelToF6(win);
      SvalPanelReveal.mount(win);
    }
  },

  /**
   * `browser-window-load`: what a Peek does once the session store
   * tracks it, and the panel of a window that draws as it loads.
   *
   * @param {Window} win A browser window.
   */
  load(win) {
    if (SvalPeek.isPeek(win)) {
      SvalPeek.loadWindow(win);
    } else if (drawnAtLoad.delete(win)) {
      // `gBrowserInit.onLoad` runs this in the chrome's load event, which
      // the window's first paint follows.
      win.SvalPanel.drawBeforeFirstPaint();
    }
  },

  /**
   * `browser-window-delayed-startup`: starts Ctrl+Tab, then the panel, or a
   * Peek's own parts, once the window's delayed startup has finished, the
   * point every module it reaches for has initialised by.
   *
   * @param {Window} win A browser window.
   */
  delayedStartup(win) {
    SvalCtrlTab.start(win);
    const started = subject => {
      if (subject !== win) {
        return;
      }
      Services.obs.removeObserver(started, "browser-delayed-startup-finished");
      if (SvalPeek.isPeek(win)) {
        SvalPeek.startWindow(win);
      } else {
        // However the panel's start ends, drawn or failed, a held window
        // shows then.
        win.SvalPanel.init().finally(() => showHeldWindow(win));
        win.SvalPanel.drawn.then(() => SvalToolbar.startPanel(win));
        // A restore of the sync data from before the update runs as Sval
        // starts, with no window to answer in, so a window says when it
        // failed.
        win.SvalPanel.drawn.then(() =>
          SvalCritical.reportRestoreFromBeforeUpdate(win)
        );
        SvalDirectPlaces.startWindow(win);
      }
      SvalFirefox.announceTabStripHidden(win);
      SvalHeader.startWindow(win);
      SvalPagePopup.startWindow(win);
      followPopupTitle(win);
      SvalMarkupUI.initWindow(win);
    };
    Services.obs.addObserver(started, "browser-delayed-startup-finished");
  },
};
