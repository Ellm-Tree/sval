/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What this device keeps of its browsing between launches, and what a
 * window keeps while it is open: the windows (place, size, stacking, the
 * Workspace each showed, its sidebar), the closed tabs, the closed windows,
 * and each tab node's page state, by the node's id.
 *
 * **The tree says which tabs exist** (spec §10.4). The store never brings a
 * tab back on its own: a window's panel opens its Workspace's tabs from the
 * tree (`SvalRestore`), and a tab it opens takes the page state the store
 * keeps for its node, history with principals, form data, scroll and
 * sessionStorage, which the tree's trail cannot carry. Nothing here is
 * synced, and a node's record goes with the next write once the tree no
 * longer holds the node.
 *
 * **Never written:** a private window, a popup, and a window marked
 * {@link UNSAVED_KEY} (a Peek, a WebDriver client's window). They are tracked
 * in memory, so Undo Close Tab works in them.
 *
 * One tab's half, Gecko's collection and the restore of a tab's page, is
 * `SvalTabRestore`. The profile file is `SvalSessionFile`.
 *
 * The calls keep the names Firefox's session store gave them where Firefox's
 * own code still makes them (the extension APIs, the undo-close key, the
 * History menu's lists), and the events and observer topics keep Firefox's
 * names, which Gecko and the extension code observe.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { SvalTabRestore } from "moz-src:///browser/components/sval/SvalTabRestore.sys.mjs";

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  SvalAlwaysPrivate:
    "moz-src:///browser/components/sval/SvalAlwaysPrivate.sys.mjs",
  AGENT_WINDOW_KEY: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  CURRENT_WORKSPACE_KEY:
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  ContextualIdentityService:
    "resource://gre/modules/ContextualIdentityService.sys.mjs",
  DevToolsShim: "chrome://devtools-startup/content/DevToolsShim.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SessionCookies: "resource:///modules/sessionstore/SessionCookies.sys.mjs",
  SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalSessionFile: "moz-src:///browser/components/sval/SvalSessionFile.sys.mjs",
  SvalQuitFlush: "moz-src:///browser/components/sval/SvalQuitFlush.sys.mjs",
  TabStateFlusher: "resource:///modules/sessionstore/TabStateFlusher.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  readNodes: "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
});

ChromeUtils.defineLazyGetter(lazy, "screens", () =>
  Cc["@mozilla.org/gfx/screenmanager;1"].getService(Ci.nsIScreenManager)
);

/**
 * The window value that keeps a window out of every saved session. Sval
 * marks a Peek and a WebDriver client's window with it.
 */
export const UNSAVED_KEY = "sval-unsaved";

/** The tab value that names a tab's tree node (`SvalTabs.NODE_ID_KEY`). */
const NODE_ID_KEY = "sval-node-id";
/** The one that names the Workspace it closed in (`FORMER_WORKSPACE_KEY`). */
const FORMER_WORKSPACE_KEY = "sval-former-workspace";

/** The attribute that marks a pin's page, which a launch starts afresh. */
const PIN_ATTRIBUTE = "sval-pin";

const TOPIC_WINDOWS_RESTORED = "sessionstore-windows-restored";
const TOPIC_WINDOW_RESTORED = "sessionstore-single-window-restored";
const TOPIC_CLOSED_CHANGED = "sessionstore-closed-objects-changed";

const LAST_ACTION_CLOSED_TAB = "tab";
const LAST_ACTION_CLOSED_WINDOW = "window";

/**
 * How near a screen's edge a restored window may sit before it is moved in,
 * in CSS pixels, as Firefox's session store allows for a window snapped to an
 * edge with its border off screen.
 */
const MIN_SCREEN_EDGE_SLOP = 8;

const TAB_EVENTS = [
  "TabOpen",
  "TabBrowserInserted",
  "TabClose",
  "TabSelect",
  "TabShow",
  "TabHide",
  "TabSplitViewActivate",
];

const OBSERVING = [
  "browser-window-before-show",
  "domwindowclosed",
  "quit-application-granted",
  "browser:purge-session-history",
  "browser:purge-session-history-for-domain",
  "clear-origin-attributes-data",
  "browsing-context-did-set-embedder",
  "browsing-context-discarded",
  "browser-shutdown-tabstate-updated",
];

/**
 * The jar the new tab page fetches its images in. `Sanitizer` clears it at
 * every quit and launch. No tab is ever in it, so that clearing takes no page
 * state, and a rewrite for it would delete the session file's backup and the
 * session files an upgrade keeps. {@link clearsCookiesOnQuit} is the one case
 * that needs the rewrite.
 *
 * @returns {number|undefined}
 */
function newTabJar() {
  return lazy.ContextualIdentityService.getPrivateIdentity(
    "userContextIdInternal.thumbnail"
  )?.userContextId;
}

/**
 * Whether the user has cookies cleared at each quit. The quit writes the
 * session before `Sanitizer.onShutdown` clears them and then the new tab
 * page's jar, so the jar's clearing is when the file, its backup and an
 * upgrade's session files must lose the cookies they hold.
 */
function clearsCookiesOnQuit() {
  return (
    Services.prefs.getBoolPref("privacy.sanitize.sanitizeOnShutdown", false) &&
    Services.prefs.getBoolPref(
      "privacy.clearOnShutdown_v2.cookiesAndStorage",
      false
    )
  );
}

function prefInt(name, fallback) {
  return Services.prefs.getIntPref(name, fallback);
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win` may take a launch's saved session. An
 *   agent's window holds the agent's Workspace, and a Sval an agent started
 *   opens it first, so the session waits for the user's first window, as it
 *   does after a Peek or a private window.
 */
function isRegular(win) {
  const root = win.document.documentElement;
  return (
    !lazy.PrivateBrowsingUtils.isWindowPrivate(win) &&
    !!win.toolbar?.visible &&
    !root.hasAttribute("svalpeek") &&
    root.getAttribute("windowclass") != "sval-agent"
  );
}

/**
 * Leaves out of `windows`, saved windows as the file holds them, every
 * window marked as an agent's ({@link AGENT_WINDOW_KEY}). The agent had a
 * session that a restart ended, so its window would come back holding the
 * user's input under its overlay with no agent behind it. Its Workspace and
 * tabs stay in the tree, and the agent's next call opens the window again.
 *
 * @param {object[]} windows
 * @returns {object[]} The windows the launch brings back, in their order.
 */
export function leaveOutAgentWindows(windows) {
  return windows.filter(record => !record.values?.[lazy.AGENT_WINDOW_KEY]);
}

/**
 * Takes the tabs `holds` accepts out of a closed window's record.
 *
 * @param {object} closed Changed in place.
 * @param {Function} holds Takes a tab's state.
 * @returns {boolean} Whether the record stays: it held no tab, or still does.
 */
function leaveOutTabs(closed, holds) {
  const tabs = closed.tabs ?? [];
  closed.tabs = tabs.filter(tab => !holds(tab));
  return !tabs.length || !!closed.tabs.length;
}

/**
 * A list of closed tabs, the latest first. Every window the session saves
 * shares one, so a closed tab outlives its window, and each reader takes the
 * tabs of the Workspace it shows (`FORMER_WORKSPACE_KEY`). A private window,
 * a Peek, a popup and a window marked unsaved each have a list of their own,
 * which goes with them.
 */
class ClosedTabs {
  tabs = [];
  /**
   * How many tabs the last close in a Workspace took, by the Workspace, when
   * it took them as one. They are the Workspace's first in `tabs`.
   *
   * @type {Map<string|undefined, number>}
   */
  groupCounts = new Map();

  /**
   * @param {string|undefined} workspace
   * @returns {number} the index of the tab closed last in `workspace`, or -1.
   */
  lastIn(workspace) {
    return this.tabs.findIndex(tab => formerWorkspaceOf(tab) == workspace);
  }

  /**
   * Keeps the latest `max` tabs closed in each Workspace, so closing many in
   * one never pushes out another's.
   *
   * @param {number} max
   */
  trim(max) {
    const kept = new Map();
    this.tabs = this.tabs.filter(tab => {
      const workspace = formerWorkspaceOf(tab);
      const count = (kept.get(workspace) ?? 0) + 1;
      kept.set(workspace, count);
      return count <= max;
    });
  }
}

/**
 * Files a closed tab that names no Workspace in `workspace`, the one its
 * window showed. A tab closed before its window's panel had started, or
 * read from Firefox's session file, names none.
 *
 * @param {object} tab A closed tab's record.
 * @param {string|undefined} workspace
 */
function fileInWorkspace(tab, workspace) {
  if (workspace && !formerWorkspaceOf(tab)) {
    tab.state.extData = {
      ...tab.state.extData,
      [FORMER_WORKSPACE_KEY]: workspace,
    };
  }
}

/**
 * @param {object} tab A closed tab's record.
 * @returns {string|undefined} the Workspace it closed in.
 */
function formerWorkspaceOf(tab) {
  return tab.state?.extData?.[FORMER_WORKSPACE_KEY];
}

/**
 * Takes every page state `holds` accepts out of `state`, a session as
 * `collectState` builds it: the closed tabs, the closed windows' tabs, and
 * the kept pages. A closed window all of whose tabs go goes with them, as
 * `forgetWhere` drops one from the store.
 *
 * @param {object} state Changed in place.
 * @param {Function} holds Takes a tab's state.
 */
export function forgetInState(state, holds) {
  state.closedTabs = (state.closedTabs ?? []).filter(tab => !holds(tab.state));
  state.closedWindows = state.closedWindows.filter(closed =>
    leaveOutTabs(closed, holds)
  );
  for (const [id, page] of Object.entries(state.pages)) {
    if (holds(page)) {
      delete state.pages[id];
    }
  }
}

/**
 * A window's dimension as the store keeps it: the size and place in the
 * normal state, so a maximised window restores to where it was before,
 * read from the root element's persisted attributes while it is not normal.
 *
 * @param {Window} win
 * @param {string} name `width`, `height`, `screenX`, `screenY` or `sizemode`.
 * @returns {number|string}
 */
function dimension(win, name) {
  if (name == "sizemode") {
    switch (win.windowState) {
      case win.STATE_FULLSCREEN:
      case win.STATE_MAXIMIZED:
        return "maximized";
      case win.STATE_MINIMIZED:
        return "minimized";
      default:
        return "normal";
    }
  }
  if (win.windowState != win.STATE_NORMAL) {
    const attr = parseInt(win.document.documentElement.getAttribute(name), 10);
    if (attr) {
      if (name != "width" && name != "height") {
        return attr;
      }
      // The attributes hold the inner size, and the store the outer.
      const appWin = win.docShell.treeOwner
        .QueryInterface(Ci.nsIInterfaceRequestor)
        .getInterface(Ci.nsIAppWindow);
      return (
        attr +
        (name == "width"
          ? appWin.outerToInnerWidthDifferenceInCSSPixels
          : appWin.outerToInnerHeightDifferenceInCSSPixels)
      );
    }
  }
  switch (name) {
    case "width":
      return win.outerWidth;
    case "height":
      return win.outerHeight;
    default: {
      // Desktop pixels, which keep a place on a screen whatever its scale.
      const value = name == "screenX" ? win.screenX : win.screenY;
      return Math.round(
        (value * win.devicePixelRatio) / win.desktopToDeviceScale
      );
    }
  }
}

/**
 * Puts a window where its record says, pulled onto the screen it was on if
 * that screen has since shrunk or gone, as Firefox's session store does
 * (`restoreDimensions`).
 *
 * @param {Window} win
 * @param {object} record A saved window.
 */
function place(win, record) {
  let { width = 0, height = 0, sizemode = "" } = record;
  let left = "screenX" in record ? +record.screenX : NaN;
  let top = "screenY" in record ? +record.screenY : NaN;
  const screen = lazy.screens.screenForRect(left, top, width, height);
  if (screen) {
    const sl = {},
      st = {},
      sw = {},
      sh = {};
    screen.GetAvailRectDisplayPix(sl, st, sw, sh);
    const right = sl.value + sw.value;
    const bottom = st.value + sh.value;
    const scale = screen.defaultCSSScaleFactor / screen.contentsScaleFactor;
    const slopX = Math.max(MIN_SCREEN_EDGE_SLOP, win.screenEdgeSlopX) * scale;
    const slopY = Math.max(MIN_SCREEN_EDGE_SLOP, win.screenEdgeSlopY) * scale;
    if (left < sl.value - slopX) {
      left = sl.value - win.screenEdgeSlopX * scale;
    }
    let r = left + width * scale;
    if (r > right + slopX) {
      r = right + win.screenEdgeSlopX * scale;
      if (left > sl.value) {
        left = Math.max(
          r - width * scale,
          sl.value - win.screenEdgeSlopX * scale
        );
      }
    }
    width = (r - left) / scale;
    if (top < st.value - slopY) {
      top = st.value - win.screenEdgeSlopY * scale;
    }
    let b = top + height * scale;
    if (b > bottom + slopY) {
      b = bottom + win.screenEdgeSlopY * scale;
      if (top > st.value) {
        top = Math.max(
          b - height * scale,
          st.value - win.screenEdgeSlopY * scale
        );
      }
    }
    height = (b - top) / scale;
  }
  const utils = win.windowUtils;
  utils.suppressAnimation(true);
  try {
    if (!isNaN(left) && !isNaN(top)) {
      const toCss = win.desktopToDeviceScale / win.devicePixelRatio;
      win.moveTo(left * toCss, top * toCss);
    }
    if (width && height && sizemode != "maximized") {
      win.resizeTo(width, height);
    }
    switch (sizemode) {
      case "maximized":
        win.maximize();
        break;
      case "minimized":
        if (record.sizemodeBeforeMinimized == "maximized") {
          win.maximize();
        }
        win.minimize();
        break;
    }
  } finally {
    utils.suppressAnimation(false);
  }
}

function dispatchWindowEvent(win, type) {
  const event = win.document.createEvent("Events");
  event.initEvent(type, true, false);
  win.dispatchEvent(event);
}

function urlOfState(state) {
  const entries = state?.entries;
  if (!entries?.length) {
    return "";
  }
  const index = Number.isInteger(state.index) ? state.index : entries.length;
  return entries[Math.min(Math.max(index, 1), entries.length) - 1]?.url ?? "";
}

/** The store's state, behind {@link SvalSessionStore}. */
class Store {
  /** @type {Map<Window, object>} the record of each tracked window. */
  windows = new Map();
  /** Records of windows that are closing, read during their unload. */
  dying = new WeakMap();
  /** Values to give a window the store opens, before its startup reads them. */
  handedValues = new WeakMap();
  /** Windows marked unsaved before the store tracked them (`markUnsaved`). */
  unsavedFromStart = new WeakSet();
  /** The window that took the saved session, and what it took. */
  claim = null;
  closedWindows = [];
  /** The closed tabs of every window the session saves. */
  closedTabs = new ClosedTabs();
  closedActions = [];
  nextClosedId = 0;
  nextSplitViewId = 0;
  nextWindowId = 0;
  /**
   * Closed tabs whose page has still to send its last update, the closed
   * list holding them or not yet (`settleClosed`).
   *
   * @type {Set<object>}
   */
  settling = new Set();
  /** @type {Map<string, object>} page state of tab nodes no open tab holds. */
  pages = new Map();
  /** What the file held at launch, until a regular window claims it. */
  saved = null;
  claimed = false;
  /** Whether the file held a window to bring back, as the launch began. */
  hadWindows = false;
  announced = false;
  quitting = false;
  /**
   * The session as the quit wrote it. The windows close after the quit
   * write, so a purge from then on, such as `Sanitizer.onShutdown`'s
   * clearing of history, writes this with the purge applied.
   * Collected again, it would hold no window and none of their tabs' pages.
   */
  final = null;
  /** The latest write, which shutdown waits for. */
  writing = Promise.resolve();
  initialized = Promise.withResolvers();
  allRestored = Promise.withResolvers();
  ready = false;
  saveTimer = null;
  closedChanged = false;

  get maxTabsUndo() {
    return prefInt("browser.sessionstore.max_tabs_undo", 25);
  }

  get maxWindowsUndo() {
    return prefInt("browser.sessionstore.max_windows_undo", 3);
  }

  init() {
    for (const topic of OBSERVING) {
      Services.obs.addObserver(this, topic, true);
    }
    SvalTabRestore.connect({
      saveSoon: () => this.saveSoon(),
      settleClosed: (closing, keep) => this.settleClosed(closing, keep),
    });
    Services.obs.notifyObservers(null, "sessionstore-init-started");
    this.read().finally(() => {
      this.ready = true;
      for (const win of this.windows.keys()) {
        this.maybeClaim(win);
      }
      this.initialized.resolve();
    });
  }

  async read() {
    let found = null;
    try {
      found = await lazy.SvalSessionFile.read();
    } catch (err) {
      lazy.SvalLog.error(
        `session: the saved session could not be read: ${lazy.SvalLog.errorName(err)}`
      );
    }
    if (!found) {
      return;
    }
    if (found.from == "backup") {
      lazy.SvalLog.warn("session: restored from the backup file");
    }
    const { state } = found;
    for (const [id, page] of Object.entries(state.pages ?? {})) {
      this.pages.set(id, page);
    }
    this.takeClosed(state);
    this.saved = { windows: leaveOutAgentWindows(state.windows ?? []) };
    this.hadWindows = !!this.saved.windows.length;
    try {
      // Before any tab loads, so a page asks with the cookies it had.
      lazy.SessionCookies.restore(state.cookies ?? []);
    } catch (err) {
      lazy.SvalLog.warn(
        `session: session cookies were not restored: ${lazy.SvalLog.errorName(err)}`
      );
    }
    lazy.DevToolsShim.restoreDevToolsSession(state.devtools ?? {});
  }

  /**
   * Takes a saved session's closed windows and closed tabs. A file written
   * when each window had closed tabs of its own keeps them in the windows'
   * records, and a session read from Firefox's file does too.
   *
   * @param {object} state As the file holds it.
   */
  takeClosed(state) {
    const tabs = [...(state.closedTabs ?? [])];
    for (const record of [
      ...(state.windows ?? []),
      ...(state.closedWindows ?? []),
    ]) {
      const shown = record.values?.[lazy.CURRENT_WORKSPACE_KEY];
      for (const tab of record.closedTabs ?? []) {
        fileInWorkspace(tab, shown);
        tabs.push(tab);
      }
      delete record.closedTabs;
    }
    for (const record of state.closedWindows ?? []) {
      record.closedId = this.nextClosedId++;
      this.closedWindows.push(record);
    }
    for (const tab of tabs) {
      tab.closedId = this.nextClosedId++;
      // A window's id names it for one run of Sval alone.
      delete tab.sourceWindowId;
    }
    const list = this.closedTabs;
    list.tabs = [...list.tabs, ...tabs].sort((a, b) => b.closedAt - a.closedAt);
    list.trim(this.maxTabsUndo);
  }

  // -------------------------------------------------------------- observers

  observe(subject, topic, data) {
    switch (topic) {
      case "browser-window-before-show":
        this.track(subject);
        break;
      case "domwindowclosed":
        if (this.windows.has(subject)) {
          this.closeWindow(subject);
        }
        break;
      case "quit-application-granted":
        this.quit(data == "syncShutdown");
        break;
      case "browser:purge-session-history":
        this.purgeAll();
        break;
      case "browser:purge-session-history-for-domain":
        this.purgeDomain(data);
        break;
      case "clear-origin-attributes-data": {
        let userContextId = 0;
        try {
          userContextId = JSON.parse(data).userContextId;
        } catch {
          // Not a pattern with a jar.
        }
        if (userContextId && userContextId != newTabJar()) {
          this.forgetJar(userContextId);
        } else if (userContextId && this.final && clearsCookiesOnQuit()) {
          this.rewriteSoon();
        }
        break;
      }
      case "browsing-context-did-set-embedder":
        SvalTabRestore.contextAttached(subject);
        break;
      case "browsing-context-discarded":
        SvalTabRestore.contextDiscarded(subject);
        break;
      case "browser-shutdown-tabstate-updated":
        SvalTabRestore.finalUpdate(subject);
        this.notifyClosedChanged();
        break;
    }
  }

  handleEvent(event) {
    const win = event.currentTarget.documentGlobal;
    const tab = event.originalTarget;
    switch (event.type) {
      case "TabOpen":
        if (event.detail?.adoptedTab) {
          SvalTabRestore.moveCustomTabValues(event.detail.adoptedTab, tab);
        }
        this.saveSoon(win);
        break;
      case "TabBrowserInserted":
        this.watchBrowser(tab);
        SvalTabRestore.browserInserted(tab);
        break;
      case "TabClose":
        if (event.detail?.adoptedBy) {
          SvalTabRestore.moveCustomTabValues(tab, event.detail.adoptedBy);
        } else if (event.detail?.skipSessionStore) {
          this.release(win, tab);
        } else {
          this.tabClosed(win, tab);
        }
        this.unwatchBrowser(tab);
        SvalTabRestore.browserRemoved(tab);
        this.saveSoon(win);
        this.notifyClosedChanged();
        break;
      case "TabSelect":
        SvalTabRestore.maybeRestoreTabContent(
          lazy.SvalTabBrowser.of(win).selectedTab
        );
        this.saveSoon(win);
        break;
      case "TabSplitViewActivate":
        for (const splitTab of event.detail.tabs) {
          SvalTabRestore.maybeRestoreTabContent(splitTab);
        }
        this.saveSoon(win);
        break;
      case "TabShow":
      case "TabHide":
        this.saveSoon(win);
        break;
      case "oop-browser-crashed":
      case "oop-browser-buildid-mismatch":
        if (event.isTopFrame) {
          SvalTabRestore.browserCrashed(event.originalTarget);
        }
        return;
      case "XULFrameLoaderCreated":
        if (tab.localName == "browser" && tab.frameLoader && tab.permanentKey) {
          SvalTabRestore.resetEpoch(tab);
        }
        return;
    }
    // Any tab event in between ends a series of windows closed to quit.
    for (const record of this.closedWindows) {
      delete record.shouldRestore;
    }
  }

  watchBrowser(tab) {
    const browser = tab.linkedBrowser;
    browser.addEventListener("oop-browser-crashed", this);
    browser.addEventListener("oop-browser-buildid-mismatch", this);
  }

  unwatchBrowser(tab) {
    const browser = tab.linkedBrowser;
    browser.removeEventListener("oop-browser-crashed", this);
    browser.removeEventListener("oop-browser-buildid-mismatch", this);
  }

  // --------------------------------------------------------------- windows

  track(win) {
    if (this.windows.has(win) || this.quitting) {
      return;
    }
    // A Document Picture-in-Picture window lives and dies with its tab.
    if (win.browsingContext.isDocumentPiP) {
      return;
    }
    const record = {
      id: `window${this.nextWindowId++}`,
      values: {},
      isPrivate: lazy.PrivateBrowsingUtils.isWindowPrivate(win),
      isPopup: !win.toolbar.visible,
      isPeek: win.document.documentElement.hasAttribute("svalpeek"),
    };
    if (this.unsavedFromStart.has(win)) {
      record.values[UNSAVED_KEY] = "1";
    }
    const handed = this.handedValues.get(win);
    if (handed) {
      this.handedValues.delete(win);
      Object.assign(record.values, handed.values);
      record.sidebar = handed.sidebar;
    }
    record.closed = this.saves(record) ? this.closedTabs : new ClosedTabs();
    this.windows.set(win, record);
    for (const tab of lazy.SvalTabBrowser.of(win).tabs) {
      if (tab.linkedPanel) {
        this.watchBrowser(tab);
        SvalTabRestore.browserInserted(tab);
      }
    }
    for (const type of TAB_EVENTS) {
      lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
        type,
        this,
        true
      );
    }
    lazy.SvalTabBrowser.of(win).addEventListener("XULFrameLoaderCreated", this);
    if (handed) {
      this.whenStarted(win).then(() => this.finishOpened(win, handed));
    } else {
      this.maybeClaim(win);
    }
  }

  /**
   * @param {Window} win A browser window.
   * @returns {Promise<void>} resolves once its delayed startup has finished.
   */
  whenStarted(win) {
    if (win.gBrowserInit?.delayedStartupFinished) {
      return Promise.resolve();
    }
    return new Promise(resolve => {
      const started = subject => {
        if (subject == win) {
          Services.obs.removeObserver(
            started,
            "browser-delayed-startup-finished"
          );
          resolve();
        }
      };
      Services.obs.addObserver(started, "browser-delayed-startup-finished");
    });
  }

  /**
   * The first regular window of a launch takes the saved session: the front
   * window's values and place are its own, and the store opens a window for
   * every other saved window. A Peek or a private window does not: the
   * session waits for the user's first regular window, and launch is over
   * for every other waiter.
   *
   * @param {Window} win A window the store has just tracked.
   */
  maybeClaim(win) {
    if (this.claimed || !this.ready || !this.windows.has(win)) {
      return;
    }
    if (!isRegular(win) || !this.saves(this.windows.get(win))) {
      this.whenStarted(win).then(() => this.announceRestored());
      return;
    }
    this.claimed = true;
    const saved = this.saved?.windows ?? [];
    this.saved = null;
    this.claim = { win, front: saved[0], rest: saved.slice(1) };
    if (!saved.length) {
      this.whenStarted(win).then(() => this.announceRestored());
      return;
    }
    const [front, ...rest] = saved;
    const record = this.windows.get(win);
    Object.assign(record.values, front.values);
    record.sidebar = front.sidebar;
    lazy.setTimeout(() => {
      if (!win.closed) {
        place(win, front);
      }
    }, 0);
    this.whenStarted(win).then(async () => {
      if (!win.closed) {
        win.SvalSidebar?.restore(record.sidebar);
        delete record.sidebar;
      }
      if (this.claim?.win !== win) {
        return;
      }
      this.claim.rest = [];
      const opened = rest.map(other => this.openWindow(other));
      await Promise.all(opened.map(each => this.whenStarted(each)));
      if (!win.closed) {
        win.focus();
      }
      for (const each of [win, ...opened]) {
        if (!each.closed) {
          dispatchWindowEvent(each, "SSWindowRestored");
        }
      }
      this.announceRestored();
    });
  }

  /**
   * A window that took the saved session and is then marked unsaved gives it
   * back: the front window's record, and the other saved windows if the
   * store has not opened them yet, wait for the next regular window.
   *
   * @param {Window} win
   */
  giveBack(win) {
    if (this.claim?.win !== win) {
      return;
    }
    const { front, rest } = this.claim;
    this.claim = null;
    this.claimed = false;
    this.saved = { windows: [front, ...rest] };
  }

  announceRestored() {
    if (this.announced) {
      return;
    }
    this.announced = true;
    Services.obs.notifyObservers(null, TOPIC_WINDOWS_RESTORED);
    Services.obs.notifyObservers(null, "sessionstore-one-or-no-tab-restored");
    this.allRestored.resolve();
  }

  /**
   * Opens a browser window for a saved or closed window's record, which the
   * window takes before its own startup reads its values.
   *
   * @param {object} record
   * @returns {Window}
   */
  openWindow(record) {
    // The window comes back as it was, whatever new windows open as
    // (`SvalAlwaysPrivate`).
    const features = [
      "chrome",
      "all",
      "dialog=no",
      "suppressanimation",
      record.isPrivate ? "private" : "non-private",
    ];
    for (const name of ["width", "height", "screenX", "screenY"]) {
      if (name in record && !isNaN(record[name])) {
        features.push(`${name}=${record[name]}`);
      }
    }
    const args = Cc["@mozilla.org/supports-string;1"].createInstance(
      Ci.nsISupportsString
    );
    args.data = "";
    const win = Services.ww.openWindow(
      null,
      AppConstants.BROWSER_CHROME_URL,
      "_blank",
      features.join(","),
      args
    );
    this.handedValues.set(win, record);
    return win;
  }

  finishOpened(win, record) {
    if (win.closed) {
      return;
    }
    place(win, record);
    win.SvalSidebar?.restore(record.sidebar);
    delete this.windows.get(win)?.sidebar;
    Services.obs.notifyObservers(win, TOPIC_WINDOW_RESTORED);
  }

  /**
   * The record a window's state is written as, with its place now.
   *
   * @param {Window} win
   * @param {object} record The window's record in the store.
   * @returns {object}
   */
  windowState(win, record) {
    const state = { values: { ...record.values } };
    for (const name of ["width", "height", "screenX", "screenY", "sizemode"]) {
      state[name] = dimension(win, name);
    }
    if (state.sizemode != "minimized") {
      record.sizemodeBeforeMinimized = state.sizemode;
    }
    state.sizemodeBeforeMinimized = record.sizemodeBeforeMinimized;
    const sidebar = win.SvalSidebar?.sessionState?.() ?? record.sidebar;
    if (sidebar) {
      state.sidebar = structuredClone(sidebar);
    }
    return state;
  }

  /**
   * @param {object} record A window's record.
   * @returns {boolean} whether the window is one the session writes.
   */
  saves(record) {
    return !record.isPrivate && !record.isPopup && this.reachable(record);
  }

  /**
   * Whether another window may reopen this window's closed tabs. A Peek and
   * a window marked unsaved, such as a WebDriver client's, keep theirs to
   * themselves: a page an agent closed is no tab of the user's to reopen.
   *
   * @param {object} record A window's record.
   * @returns {boolean}
   */
  reachable(record) {
    return !record.isPeek && !record.values[UNSAVED_KEY];
  }

  /**
   * Keeps the page state of `tab`'s node, for a tab Sval lets go while its
   * node stays in the tree: a Workspace's tabs the window leaves, a tab moved
   * to another window, a window closing.
   *
   * @param {object} record The record of the tab's window.
   * @param {object} tab
   * @returns {?object} the page state kept.
   */
  keepPage(record, tab) {
    const id = SvalTabRestore.getCustomTabValue(tab, NODE_ID_KEY);
    if (!id || !this.saves(record) || tab.hasAttribute(PIN_ATTRIBUTE)) {
      return null;
    }
    const page = SvalTabRestore.collect(tab);
    this.pages.set(id, page);
    return page;
  }

  release(win, tab) {
    const record = this.windows.get(win);
    if (!record) {
      return;
    }
    const page = this.keepPage(record, tab);
    if (page) {
      SvalTabRestore.trackClosing(tab.linkedBrowser.permanentKey, {
        entry: { state: page },
        kind: "page",
      });
    }
  }

  closeWindow(win) {
    const record = this.windows.get(win);
    // Extensions and Sval keep what they need of the window from this event,
    // while the window's values and tabs are still the store's.
    dispatchWindowEvent(win, "SSWindowClosing");
    for (const type of TAB_EVENTS) {
      lazy.SvalTabBrowser.of(win).tabContainer.removeEventListener(
        type,
        this,
        true
      );
    }
    lazy.SvalTabBrowser.of(win).removeEventListener(
      "XULFrameLoaderCreated",
      this
    );
    this.windows.delete(win);
    this.dying.set(win, record);
    if (this.quitting) {
      return;
    }
    const tabs = [];
    let selected = 0;
    for (const tab of lazy.SvalTabBrowser.of(win).tabs) {
      this.unwatchBrowser(tab);
      const page = this.keepPage(record, tab);
      if (page) {
        tabs.push(page);
        if (tab.selected) {
          selected = tabs.length;
        }
        SvalTabRestore.trackClosing(tab.linkedBrowser.permanentKey, {
          entry: { state: page },
          kind: "page",
        });
      }
    }
    if (!this.saves(record)) {
      this.saveSoon();
      return;
    }
    const state = this.windowState(win, record);
    state.closedAt = Date.now();
    state.closedId = this.nextClosedId++;
    state.title =
      lazy.SvalTabBrowser.of(win).selectedBrowser?.contentTitle ||
      lazy.SvalTabBrowser.of(win).selectedTab?.label;
    state.tabs = tabs;
    state.selected = selected || 1;
    // Windows closed one after another until Sval quits come back at the
    // next launch, as Firefox's do. A macOS app outlives its last window, and
    // a window closed there is one the user meant to close.
    if (AppConstants.platform != "macosx") {
      state.shouldRestore = true;
    }
    // A window reopens on the Workspace it showed, so one closed before its
    // panel showed a Workspace has nothing to reopen.
    if (state.values[lazy.CURRENT_WORKSPACE_KEY]) {
      this.closedWindows.unshift(state);
      this.closedWindows.splice(this.maxWindowsUndo);
      this.addClosedAction(LAST_ACTION_CLOSED_WINDOW, state.closedId);
      this.closedChanged = true;
    }
    lazy.TabStateFlusher.flushWindow(win).finally(() => {
      this.dying.delete(win);
      this.saveSoon();
    });
    this.notifyClosedChanged();
  }

  // ----------------------------------------------------------- closed tabs

  tabClosed(win, tab) {
    const record = this.windows.get(win);
    if (!record || !this.maxTabsUndo || tab.hasAttribute(PIN_ATTRIBUTE)) {
      return;
    }
    const state = SvalTabRestore.collect(tab);
    if (!record.isPrivate && state.isPrivate) {
      return;
    }
    const entry = {
      permanentKey: tab.linkedBrowser.permanentKey,
      state,
      title: tab.label,
      image: lazy.SvalTabBrowser.of(win).getIcon(tab),
      pos: tab._tPos,
      closedAt: Date.now(),
      closedInGroup: tab._closedInMultiselection,
      sourceWindowId: record.id,
    };
    fileInWorkspace(entry, record.values[lazy.CURRENT_WORKSPACE_KEY]);
    if (SvalTabRestore.worthKeeping(state)) {
      this.saveClosedTab(record.closed, entry);
    }
    const closing = { entry, kind: "tab", list: record.closed };
    this.settling.add(closing);
    SvalTabRestore.trackClosing(entry.permanentKey, closing);
  }

  saveClosedTab(list, entry) {
    let index = list.tabs.findIndex(other => other.closedAt < entry.closedAt);
    if (index == -1) {
      index = list.tabs.length;
    }
    entry.closedId = this.nextClosedId++;
    list.tabs.splice(index, 0, entry);
    const workspace = formerWorkspaceOf(entry);
    const together = list.groupCounts.get(workspace) ?? 0;
    if (!entry.closedInGroup) {
      list.groupCounts.delete(workspace);
    } else if (together < this.maxTabsUndo) {
      list.groupCounts.set(workspace, together + 1);
    }
    this.addClosedAction(LAST_ACTION_CLOSED_TAB, entry.closedId);
    list.trim(this.maxTabsUndo);
    this.closedChanged = true;
  }

  removeClosedTab(list, index) {
    const [entry] = list.tabs.splice(index, 1);
    const workspace = formerWorkspaceOf(entry);
    const together = list.groupCounts.get(workspace) ?? 0;
    const later = list.tabs
      .slice(0, index)
      .filter(tab => formerWorkspaceOf(tab) == workspace).length;
    if (later < together) {
      list.groupCounts.set(workspace, together - 1);
    }
    if (entry.permanentKey) {
      SvalTabRestore.untrackClosing(entry.permanentKey);
      delete entry.permanentKey;
    }
    for (const closing of this.settling) {
      if (closing.entry === entry) {
        this.settling.delete(closing);
      }
    }
    this.removeClosedAction(LAST_ACTION_CLOSED_TAB, entry.closedId);
    this.closedChanged = true;
    return entry;
  }

  /**
   * A closing page has sent its last update: a closed tab stays in its
   * window's list only if it holds something worth reopening, and a kept
   * page has its final state.
   *
   * @param {object} closing What `trackClosing` was given.
   * @param {boolean} keep Whether the closed tab is worth reopening.
   */
  settleClosed(closing, keep) {
    if (closing.kind != "tab" || !this.settling.delete(closing)) {
      return;
    }
    const { list, entry } = closing;
    const index = list.tabs.indexOf(entry);
    if (keep && index == -1) {
      this.saveClosedTab(list, entry);
    } else if (!keep && index > -1) {
      this.removeClosedTab(list, index);
    }
  }

  addClosedAction(type, closedId) {
    this.closedActions.push({ type, closedId });
    const max = this.maxTabsUndo * this.maxWindowsUndo;
    if (this.closedActions.length > max) {
      this.closedActions = this.closedActions.slice(-max);
    }
  }

  removeClosedAction(type, closedId) {
    const index = this.closedActions.findLastIndex(
      action => action.type == type && action.closedId == closedId
    );
    if (index > -1) {
      this.closedActions.splice(index, 1);
    }
  }

  notifyClosedChanged() {
    if (this.closedChanged) {
      this.closedChanged = false;
      Services.obs.notifyObservers(null, TOPIC_CLOSED_CHANGED);
    }
  }

  recordOf(win) {
    const record = this.windows.get(win) ?? this.dying.get(win);
    if (!record) {
      throw Components.Exception(
        "Window is not tracked",
        Cr.NS_ERROR_INVALID_ARG
      );
    }
    return record;
  }

  /**
   * @param {boolean} [isPrivate] Of one privateness, or of either.
   * @returns {?Window} the browser window in front, a popup or an agent's
   *   window included.
   */
  topWindow(isPrivate) {
    const options = { allowPopups: true, allowAgentWindows: true };
    if (isPrivate !== undefined) {
      options.private = isPrivate;
    }
    return lazy.BrowserWindowTracker.getTopWindow(options);
  }

  // ---------------------------------------------------------------- purges

  /**
   * Forgets every page state `holds` accepts, wherever the store keeps one:
   * the closed tabs, the closed windows' tabs, and the kept pages. A closed
   * window all of whose tabs go goes with them. The file and its backup are
   * written again without them.
   *
   * @param {Function} holds Takes a tab's state.
   */
  forgetWhere(holds) {
    for (const closing of this.settling) {
      if (holds(closing.entry.state)) {
        this.settling.delete(closing);
        SvalTabRestore.untrackClosing(closing.entry.permanentKey);
      }
    }
    for (const list of this.closedLists()) {
      for (let i = list.tabs.length - 1; i >= 0; i--) {
        if (holds(list.tabs[i].state)) {
          this.removeClosedTab(list, i);
        }
      }
    }
    for (let i = this.closedWindows.length - 1; i >= 0; i--) {
      if (!leaveOutTabs(this.closedWindows[i], holds)) {
        this.removeClosedWindow(i);
      }
    }
    for (const [id, page] of this.pages) {
      if (holds(page)) {
        this.pages.delete(id);
      }
    }
    if (this.final) {
      forgetInState(this.final, holds);
    }
    this.closedChanged = true;
    this.rewriteSoon();
    this.notifyClosedChanged();
  }

  forgetHolding(matches) {
    this.forgetWhere(state => !!state?.entries?.some(matches));
  }

  purgeDomain(domain) {
    const containsDomain = entry => {
      let host;
      try {
        host = Services.io.newURI(entry.url).host;
      } catch {
        // An address with no host.
      }
      if (host && Services.eTLD.hasRootDomain(host, domain)) {
        return true;
      }
      return !!entry.children?.some(containsDomain);
    };
    this.forgetHolding(containsDomain);
  }

  /**
   * Clearing all history: every closed tab and closed window, and every page
   * state the store keeps, goes. The saved windows a launch has still to
   * open keep their place and Workspace, which say nothing of what was
   * browsed.
   */
  purgeAll() {
    this.closedWindows = [];
    if (this.final) {
      this.final.closedWindows = [];
    }
    this.forgetWhere(() => true);
    this.closedActions = [];
  }

  /**
   * A jar's data is cleared, as when an isolated Workspace or tab is deleted:
   * every page state of the jar goes with it.
   *
   * @param {number} userContextId
   */
  forgetJar(userContextId) {
    this.forgetWhere(state => (state?.userContextId || 0) == userContextId);
  }

  /** @returns {Set<ClosedTabs>} the session's closed tabs, and each window's own. */
  closedLists() {
    return new Set([
      this.closedTabs,
      ...[...this.windows.values()].map(record => record.closed),
    ]);
  }

  removeClosedWindow(index) {
    const [record] = this.closedWindows.splice(index, 1);
    this.removeClosedAction(LAST_ACTION_CLOSED_WINDOW, record.closedId);
    this.closedChanged = true;
    return record;
  }

  // ---------------------------------------------------------------- saving

  saveSoon() {
    if (this.quitting || this.saveTimer || !this.ready) {
      return;
    }
    this.saveTimer = lazy.setTimeout(
      () => {
        this.saveTimer = null;
        this.save();
      },
      prefInt("browser.sessionstore.interval", 15000)
    );
  }

  /**
   * After a purge, the file and its backup both lose what went: the backup
   * is the file before the last write, so it is removed with the file before
   * the next write.
   */
  rewriteSoon() {
    lazy.clearTimeout(this.saveTimer);
    this.saveTimer = null;
    this.save({ dropBackup: true });
  }

  /**
   * The state to write: every saved window, front-most first, with the
   * windows a series of closes before quitting took; the page state of every
   * node a saved window holds a tab for, and of nodes Sval let go of, while
   * the profile's tree still holds them.
   */
  collectState() {
    const pages = new Map(this.pages);
    const windows = [];
    const ordered = lazy.BrowserWindowTracker.orderedWindows.filter(win =>
      this.windows.has(win)
    );
    for (const win of this.windows.keys()) {
      if (!ordered.includes(win)) {
        ordered.push(win);
      }
    }
    for (const win of ordered) {
      const record = this.windows.get(win);
      if (!this.saves(record) || win.closed) {
        continue;
      }
      windows.push(this.windowState(win, record));
      for (const tab of lazy.SvalTabBrowser.of(win).tabs) {
        const id = SvalTabRestore.getCustomTabValue(tab, NODE_ID_KEY);
        if (id && !tab.hasAttribute(PIN_ATTRIBUTE)) {
          pages.set(id, SvalTabRestore.collect(tab));
        }
      }
    }
    // A launch whose only windows were Peeks or private ones has not given
    // the saved windows to anyone, and keeps them for the next launch.
    if (!this.claimed) {
      windows.push(...(this.saved?.windows ?? []));
    }
    const closedWindows = [];
    for (const record of this.closedWindows) {
      if (record.shouldRestore) {
        const open = { ...record };
        for (const key of [
          "closedAt",
          "closedId",
          "title",
          "tabs",
          "selected",
          "shouldRestore",
        ]) {
          delete open[key];
        }
        windows.push(open);
      } else {
        closedWindows.push(record);
      }
    }
    // The profile's tree, as last read after a pass read this device's copy.
    // A node it does not hold is a tab the user deleted, whose page state
    // goes. A tree read before that pass can hold nothing yet, so until one
    // is read, nothing can be told gone and every record stays.
    const engine = lazy.SvalEngine.sharedInstance;
    const nodes = engine && lazy.readNodes(engine);
    if (nodes) {
      for (const id of pages.keys()) {
        if (!nodes[id]) {
          pages.delete(id);
          this.pages.delete(id);
        }
      }
      // A closed tab reopens in its Workspace alone, so it goes with it.
      this.closedTabs.tabs = this.closedTabs.tabs.filter(tab => {
        const workspace = formerWorkspaceOf(tab);
        return !workspace || nodes[workspace];
      });
    }
    const state = {
      windows,
      closedTabs: this.closedTabs.tabs.slice(),
      closedWindows,
      pages: Object.fromEntries(pages),
      cookies: lazy.SessionCookies.collect(),
      devtools: {},
    };
    lazy.DevToolsShim.saveDevToolsSession(state.devtools);
    return state;
  }

  /**
   * Writes the session as it is now, after any write already under way.
   *
   * @param {object} [options]
   * @param {boolean} [options.dropBackup] As `SvalSessionFile.write` takes it.
   * @returns {Promise<void>}
   */
  save({ dropBackup = false } = {}) {
    let state;
    try {
      if (this.final) {
        // The purge that asked for this write has cleared its cookies from
        // the cookie service already.
        this.final.cookies = lazy.SessionCookies.collect();
      }
      state = this.final ?? this.collectState();
      if (this.quitting) {
        this.final = state;
      }
    } catch (err) {
      lazy.SvalLog.error(
        `session: the session could not be collected: ${lazy.SvalLog.errorName(err)}`
      );
      return Promise.resolve();
    }
    this.writing = lazy.SvalSessionFile.write(state, { dropBackup }).catch(
      err =>
        lazy.SvalLog.error(
          `session: the session could not be written: ${lazy.SvalLog.errorName(err)}`
        )
    );
    return this.writing;
  }

  /**
   * `quit-application-granted`: every loaded page is asked for its latest
   * state, the event loop spun until they answer or `SvalQuitFlush`'s limit
   * runs out, and the session written once more before the profile closes.
   * Windows that close from here on are part of the session.
   *
   * @param {boolean} syncShutdown A shutdown with no time to wait for pages.
   */
  quit(syncShutdown) {
    lazy.clearTimeout(this.saveTimer);
    this.saveTimer = null;
    if (!syncShutdown) {
      let done = false;
      const quitFlush = new lazy.SvalQuitFlush();
      const windows = [...this.windows.keys()].filter(win => !win.closed);
      quitFlush
        .withinLimit(
          Promise.allSettled(
            windows.map(win => {
              const tabs = lazy.SvalTabBrowser.of(win);
              return quitFlush.flush(
                tabs.browsers.filter(
                  browser => tabs.getTabForBrowser(browser)?.linkedPanel
                )
              );
            })
          )
        )
        .then(() => {
          quitFlush.end();
          done = true;
        });
      Services.tm.spinEventLoopUntil(
        "SvalSessionStore: flushing all windows",
        () => done
      );
    }
    this.quitting = true;
    // CrashMonitor holds profile-before-change until it hears the topic,
    // once a launch has restored its windows.
    const written = this.save().then(() =>
      Services.obs.notifyObservers(
        null,
        "sessionstore-final-state-write-complete"
      )
    );
    // Called as profile-before-change begins, so it also waits for a purge's
    // write made after the windows closed.
    IOUtils.profileBeforeChange.addBlocker(
      "SvalSessionStore: writing the session",
      () => written.then(() => this.writing)
    );
  }

  // -------------------------------------------------------- tab page state

  /**
   * The page state this device keeps for tab node `id` when it may reopen a
   * tab at `url` in jar `userContextId`, or null. A record whose page is not
   * the node's address is older than the tree's: another device navigated
   * the tab since.
   *
   * @param {string} id
   * @param {string} url The node's address.
   * @param {number} userContextId
   * @returns {?object} a copy, as `restoreTab` takes it.
   */
  pageFor(id, url, userContextId) {
    const page = this.pages.get(id);
    if (
      !page ||
      urlOfState(page) !== url ||
      (page.userContextId || 0) !== (userContextId || 0)
    ) {
      return null;
    }
    // As the file holds it, so a page kept this session restores as one
    // read at launch does.
    const copy = JSON.parse(JSON.stringify(page));
    // Where the tab shows is the tree's and the window's to say.
    delete copy.hidden;
    delete copy.pinned;
    if (copy.extData) {
      delete copy.extData.hiddenBy;
    }
    return copy;
  }

  /**
   * Drops the page state kept for tab nodes `ids`, so a tab made again from
   * one of them comes back at its node's address with the node's trail.
   *
   * @param {Iterable<string>} ids
   */
  forgetPages(ids) {
    for (const id of ids) {
      this.pages.delete(id);
    }
    this.saveSoon();
  }
}

const store = new Store();
store.QueryInterface = ChromeUtils.generateQI([
  "nsIObserver",
  "nsISupportsWeakReference",
]);

export const SvalSessionStore = {
  LAST_ACTION_CLOSED_TAB,
  LAST_ACTION_CLOSED_WINDOW,

  /** `browser-before-ui-startup`: reads the saved session. */
  init() {
    store.init();
  },

  /** Resolves once the saved session has been read. */
  get promiseInitialized() {
    return store.initialized.promise;
  },

  /**
   * Resolves once the windows a launch brings back are open and placed, or at
   * once for a launch that brings none back.
   */
  get promiseAllWindowsRestored() {
    return store.allRestored.promise;
  },

  /**
   * Whether a window asking now is the one the saved session's front window
   * comes back in, whose home page its Workspace's tabs replace: a boolean
   * once the session has been read, a promise of one before. A window asking
   * once a window has taken the session opens its home page.
   *
   * @returns {boolean|Promise<boolean>}
   */
  get willOverrideHomepage() {
    const unclaimed = !store.claimed;
    const answer = () => unclaimed && store.hadWindows;
    return store.ready ? answer() : store.initialized.promise.then(answer);
  },

  /** Sval always resumes, so there is never a last session to offer. */
  canRestoreLastSession: false,

  restoreLastSession() {},

  // -- page state

  /**
   * @param {string} id
   * @param {string} url
   * @param {number} userContextId
   * @returns {?object} as `Store.pageFor` answers.
   */
  pageFor(id, url, userContextId) {
    return store.pageFor(id, url, userContextId);
  },

  /** @param {Iterable<string>} ids As `Store.forgetPages` takes them. */
  forgetPages(ids) {
    store.forgetPages(ids);
  },

  getTabState(tab) {
    if (!tab?.documentGlobal) {
      throw Components.Exception("Need a valid tab", Cr.NS_ERROR_INVALID_ARG);
    }
    return JSON.stringify(SvalTabRestore.collect(tab));
  },

  setTabState(tab, state, options) {
    const tabData = typeof state == "string" ? JSON.parse(state) : state;
    if (!tabData || typeof tabData != "object" || !("entries" in tabData)) {
      throw Components.Exception(
        "Invalid state object: no entries",
        Cr.NS_ERROR_INVALID_ARG
      );
    }
    SvalTabRestore.restoreTab(tab, tabData, options);
    store.notifyClosedChanged();
  },

  isTabRestoring(tab) {
    return SvalTabRestore.isTabRestoring(tab);
  },

  getLazyTabValue(tab, key) {
    return SvalTabRestore.getLazyTabValue(tab, key);
  },

  resetBrowserToLazyState(tab) {
    SvalTabRestore.resetBrowserToLazyState(tab);
  },

  getCustomTabValue(tab, key) {
    return SvalTabRestore.getCustomTabValue(tab, key);
  },

  setCustomTabValue(tab, key, value) {
    SvalTabRestore.setCustomTabValue(tab, key, value);
  },

  deleteCustomTabValue(tab, key) {
    SvalTabRestore.deleteCustomTabValue(tab, key);
  },

  copyStateOf(tab, delta) {
    return SvalTabRestore.copyStateOf(tab, delta);
  },

  openCopy(win, original, tabData, options) {
    return SvalTabRestore.openCopy(win, original, tabData, options);
  },

  /**
   * A copy of `tab` in `win`, as `SvalTabBrowser.duplicateTab` makes it.
   *
   * @param {Window} win
   * @param {object} tab
   * @param {number} [delta]
   * @param {boolean} [restoreImmediately]
   * @param {object} [options]
   * @returns {Promise<object|null>} the copy, or null when none opened.
   */
  duplicateTab(win, tab, delta = 0, restoreImmediately = true, options = {}) {
    return lazy.SvalTabBrowser.of(win).duplicateTab(tab, restoreImmediately, {
      ...options,
      delta,
    });
  },

  getSessionHistory(tab, updated) {
    return SvalTabRestore.getSessionHistory(tab, updated);
  },

  speculativeConnectOnTabHover(tab) {
    SvalTabRestore.speculativeConnectOnTabHover(tab);
  },

  reviveCrashedTab(tab) {
    if (!tab) {
      throw new Error("reviveCrashedTab expected a tab");
    }
    SvalTabRestore.reviveCrashedTab(tab);
  },

  reviveAllCrashedTabs() {
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      for (const tab of lazy.SvalTabBrowser.of(win).tabs) {
        SvalTabRestore.reviveCrashedTab(tab);
      }
    }
  },

  maybeExitCrashedState(browser) {
    SvalTabRestore.maybeExitCrashedState(browser);
  },

  /** A split view's id, unique for the process. */
  getNextSplitViewId() {
    return ++store.nextSplitViewId;
  },

  /**
   * `nsISessionStoreFunctions`, as `SessionStoreFunctions.sys.mjs` forwards
   * it.
   *
   * @param {?object} browser
   * @param {BrowsingContext} browsingContext
   * @param {object} permanentKey
   * @param {object} update
   * @param {boolean} [forStorage]
   */
  updateSessionStoreFromTablistener(
    browser,
    browsingContext,
    permanentKey,
    update,
    forStorage = false
  ) {
    SvalTabRestore.updateFromGecko(
      browser,
      browsingContext,
      permanentKey,
      update,
      forStorage
    );
  },

  // -- window values

  getCustomWindowValue(win, key) {
    return store.recordOf(win).values[key] || "";
  },

  setCustomWindowValue(win, key, value) {
    if (typeof value != "string") {
      throw new TypeError("setCustomWindowValue only accepts string values");
    }
    store.recordOf(win).values[key] = value;
    if (key == UNSAVED_KEY) {
      store.recordOf(win).closed = new ClosedTabs();
      store.giveBack(win);
    }
    store.saveSoon(win);
  },

  /**
   * Marks a window the caller has just opened unsaved before the store
   * tracks it, so it never takes the saved session a launch brings back.
   *
   * @param {Window} win
   */
  markUnsaved(win) {
    const record = store.windows.get(win);
    if (record) {
      this.setCustomWindowValue(win, UNSAVED_KEY, "1");
    } else {
      store.unsavedFromStart.add(win);
    }
  },

  deleteCustomWindowValue(win, key) {
    const record = store.windows.get(win);
    if (record) {
      delete record.values[key];
      store.saveSoon(win);
    }
  },

  // -- closed tabs

  getClosedTabCountForWindow(win) {
    return store.recordOf(win).closed.tabs.length;
  },

  getClosedTabDataForWindow(win) {
    return Cu.cloneInto(
      store.recordOf(win).closed.tabs,
      {},
      {
        wrapReflectors: true,
      }
    );
  },

  /**
   * @param {Window|object} [options] A window, or `{sourceWindow, private}`:
   *   the closed tabs that window has. The window in front by default.
   */
  getClosedTabCount(options) {
    return this.getClosedTabData(options).length;
  },

  getClosedTabData(options = {}) {
    if (options instanceof Ci.nsIDOMWindow) {
      options = { sourceWindow: options };
    }
    const source = options.sourceWindow ?? store.topWindow(options.private);
    return source ? this.getClosedTabDataForWindow(source) : [];
  },

  /** @returns {object[]} the session's closed tabs, and every window's own. */
  getAllClosedTabData() {
    return [...store.closedLists()].flatMap(list =>
      Cu.cloneInto(list.tabs, {}, { wrapReflectors: true })
    );
  },

  /**
   * @param {Window} win
   * @returns {number} how many tabs the last close took in the Workspace
   *   `win` shows, or 0 when no tab closed in it is kept.
   */
  getLastClosedTabCount(win) {
    const { closed, values } = store.recordOf(win);
    const workspace = values[lazy.CURRENT_WORKSPACE_KEY];
    return closed.lastIn(workspace) < 0
      ? 0
      : Math.max(closed.groupCounts.get(workspace) ?? 0, 1);
  },

  resetLastClosedTabCount(win) {
    const { closed, values } = store.recordOf(win);
    closed.groupCounts.delete(values[lazy.CURRENT_WORKSPACE_KEY]);
  },

  /**
   * @param {Window} win
   * @returns {number} the index in {@link getClosedTabDataForWindow} of the
   *   tab closed last in the Workspace `win` shows, or -1.
   */
  lastClosedTabIndex(win) {
    const { closed, values } = store.recordOf(win);
    return closed.lastIn(values[lazy.CURRENT_WORKSPACE_KEY]);
  },

  /**
   * The window a closed tab comes back in. Windows share one list of closed
   * tabs, and a tab can close before its window has chosen a Workspace. Such
   * a tab has none filed and counts as any window's, so its own window is
   * the one that gets it back.
   *
   * @param {number} closedId
   * @param {boolean} includePrivate
   * @returns {Window|undefined} the window the tab closed in while it shows
   *   the tab's Workspace, else another that shows it, else any window that
   *   has the closed tab.
   */
  getWindowForTabClosedId(closedId, includePrivate) {
    let shows;
    let found;
    for (const [win, record] of store.windows) {
      if ((!includePrivate && record.isPrivate) || !store.reachable(record)) {
        continue;
      }
      const tab = record.closed.tabs.find(each => each.closedId == closedId);
      if (!tab) {
        continue;
      }
      found ??= win;
      const workspace = formerWorkspaceOf(tab);
      if (workspace && record.values[lazy.CURRENT_WORKSPACE_KEY] != workspace) {
        continue;
      }
      if (record.id == tab.sourceWindowId) {
        return win;
      }
      shows ??= win;
    }
    return shows ?? found;
  },

  /**
   * Reopens `source`'s closed tab at `index` in `target`, selected, with its
   * history, form data and scroll.
   *
   * @param {Window} source
   * @param {number} [index]
   * @param {Window} [target]
   * @returns {object} the tab.
   */
  undoCloseTab(source, index = 0, target = null) {
    const record = store.recordOf(source);
    target ??= store.topWindow(record.isPrivate);
    if (
      record.isPrivate !== lazy.PrivateBrowsingUtils.isWindowPrivate(target)
    ) {
      throw Components.Exception(
        "Target window doesn't have the same privateness as the source window",
        Cr.NS_ERROR_INVALID_ARG
      );
    }
    if (!(index in record.closed.tabs)) {
      throw Components.Exception(
        "Invalid index: not in the closed tabs",
        Cr.NS_ERROR_INVALID_ARG
      );
    }
    const { state, pos } = store.removeClosedTab(record.closed, index);
    const url = urlOfState(state);
    const tab = lazy.SvalTabBrowser.of(target).addTrustedTab(null, {
      tabIndex: source == target ? pos : Infinity,
      userContextId: state.userContextId,
      skipLoad: true,
      preferredRemoteType: ChromeUtils.predictRemoteTypeForURI(url, {
        window: target,
        userContextId: state.userContextId,
      }),
    });
    lazy.SvalTabBrowser.of(target).selectedTab = tab;
    SvalTabRestore.restoreTab(tab, state);
    store.notifyClosedChanged();
    return tab;
  },

  undoCloseById(closedId, includePrivate = true, target) {
    const index = store.closedWindows.findIndex(
      record => record.closedId == closedId
    );
    if (index > -1) {
      return this.undoCloseWindow(index);
    }
    for (const [win, record] of store.windows) {
      if (
        (!includePrivate && record.isPrivate) ||
        (win != target && !store.reachable(record))
      ) {
        continue;
      }
      const tabIndex = record.closed.tabs.findIndex(
        tab => tab.closedId == closedId
      );
      if (tabIndex > -1) {
        return this.undoCloseTab(win, tabIndex, target);
      }
    }
    return undefined;
  },

  forgetClosedTab(win, index) {
    const record = store.recordOf(win);
    if (!(index in record.closed.tabs)) {
      throw Components.Exception(
        "Invalid index: not in the closed tabs",
        Cr.NS_ERROR_INVALID_ARG
      );
    }
    store.removeClosedTab(record.closed, index);
    store.saveSoon();
    store.notifyClosedChanged();
  },

  forgetClosedTabById(closedId) {
    for (const list of store.closedLists()) {
      const index = list.tabs.findIndex(tab => tab.closedId == closedId);
      if (index > -1) {
        store.removeClosedTab(list, index);
        store.saveSoon();
        store.notifyClosedChanged();
        return;
      }
    }
  },

  /**
   * Forgets every closed tab, closed window's tab and kept page whose history
   * holds an entry `matches` accepts, as a site's data is forgotten.
   *
   * @param {Function} matches Takes a session history entry.
   */
  forgetClosedHolding(matches) {
    store.forgetHolding(matches);
  },

  // -- closed windows and the undo stack

  getClosedWindowCount() {
    return store.closedWindows.length;
  },

  getClosedWindowData() {
    return Cu.cloneInto(store.closedWindows, {});
  },

  /**
   * Reopens closed window `index` with its Workspace and place. Its tabs come
   * from the tree, as any window's do.
   *
   * @param {number} index
   * @returns {Window}
   */
  undoCloseWindow(index = 0) {
    if (!(index in store.closedWindows)) {
      return null;
    }
    const record = store.removeClosedWindow(index);
    store.notifyClosedChanged();
    return store.openWindow(record);
  },

  /**
   * The macOS app's reopen once its last window has closed, as from a click
   * on its Dock icon: the latest of the recently closed windows comes back on
   * its Workspace, in its place and size, as a launch brings back a saved
   * window, and leaves the recently closed windows. A launch whose saved
   * windows no window has taken yet gives them to the window opened instead
   * (`maybeClaim`).
   *
   * With every new window private, a new one opens: the closed window was a
   * normal one.
   *
   * @returns {?Window} the window, or null when a new window is to open.
   */
  reopenLastWindow() {
    if (!store.claimed || lazy.SvalAlwaysPrivate.on) {
      return null;
    }
    return this.undoCloseWindow(0);
  },

  forgetClosedWindow(index = 0) {
    if (!(index in store.closedWindows)) {
      throw Components.Exception(
        "Invalid index: not in the closed windows",
        Cr.NS_ERROR_INVALID_ARG
      );
    }
    store.removeClosedWindow(index);
    store.saveSoon();
    store.notifyClosedChanged();
  },

  forgetClosedWindowById(closedId) {
    const index = store.closedWindows.findIndex(
      record => record.closedId == closedId
    );
    if (index > -1) {
      this.forgetClosedWindow(index);
    }
  },

  getObjectTypeForClosedId(closedId) {
    return store.closedWindows.some(record => record.closedId == closedId)
      ? LAST_ACTION_CLOSED_WINDOW
      : LAST_ACTION_CLOSED_TAB;
  },

  /** "window" when a window closed after every open window's last tab. */
  get lastClosedObjectType() {
    if (store.closedWindows.length) {
      const latestTab = Math.max(
        0,
        ...[...store.closedLists()].map(list => list.tabs[0]?.closedAt ?? 0)
      );
      if (latestTab < store.closedWindows[0].closedAt) {
        return LAST_ACTION_CLOSED_WINDOW;
      }
    }
    return LAST_ACTION_CLOSED_TAB;
  },

  popLastClosedAction() {
    return store.closedActions.pop();
  },

  /**
   * @param {Window|object} [windowOrOptions] A window, whose privateness
   *   counts, or `{private}`.
   * @returns {Window[]} the tracked browser windows of one privateness.
   */
  getWindows(windowOrOptions = {}) {
    const isPrivate =
      windowOrOptions instanceof Ci.nsIDOMWindow
        ? lazy.PrivateBrowsingUtils.isWindowPrivate(windowOrOptions)
        : !!windowOrOptions.private;
    return [...store.windows]
      .filter(([, record]) => record.isPrivate == isPrivate)
      .map(([win]) => win);
  },

  /**
   * @param {Window} win
   * @returns {string} the id closed tabs name their window by.
   */
  getWindowId(win) {
    return store.recordOf(win).id;
  },

  /**
   * @param {string} id
   * @returns {?Window} the open window `getWindowId` named `id`.
   */
  getWindowById(id) {
    for (const [win, record] of store.windows) {
      if (record.id == id) {
        return win;
      }
    }
    return null;
  },

  // -- tests

  /**
   * Writes the session now, for a test that reads the file back.
   *
   * @returns {Promise<void>}
   */
  saveForTests() {
    return store.save();
  },

  /**
   * Opens a window for a record of the saved file's shape, as a launch opens
   * every saved window after the first.
   *
   * @param {object} record
   * @returns {Window}
   */
  openWindowForTests(record) {
    return store.openWindow(structuredClone(record));
  },

  /**
   * Puts the store back to a launch whose saved windows no window has taken,
   * as `read` leaves it, or, given no windows, to one already taken.
   *
   * @param {?object[]} windows Saved windows, as the file holds them.
   */
  relaunchForTests(windows) {
    store.claim = null;
    store.claimed = !windows;
    const state = windows ? { windows: structuredClone(windows) } : null;
    if (state) {
      store.takeClosed(state);
    }
    store.saved = state;
    store.hadWindows = !!windows?.length;
  },

  /**
   * Takes the page records and closed windows of a saved file as a launch
   * does.
   *
   * @param {object} state As `SvalSessionFile.read` gives it.
   */
  takeStateForTests(state) {
    for (const [id, page] of Object.entries(state.pages ?? {})) {
      store.pages.set(id, page);
    }
    store.takeClosed(structuredClone(state));
  },
};
