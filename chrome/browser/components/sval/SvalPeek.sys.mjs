/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Peek (link routing spec §4): a small browser window of its own for one
 * page, in no workspace, which the user reads and closes or opens in a
 * workspace. A link from another app opens one, and so does a page the user
 * opens with Shift ({@link SvalPeek.openLink}) and New Peek, empty, from a
 * window of Sval's. It is a separate thing from a Quick Peek
 * (`SvalQuickPeek`), which shows a link over a tab inside a window.
 *
 * It is a full browser window, so it carries the main window's address bar,
 * keys and titlebar. What sets it apart:
 *
 * - **No workspace.** It runs no panel and no tab observer (`SvalWindow`), so
 *   its page is never written to the tree. A link from another app's page is
 *   in the shared jar, the default one ordinary workspaces use
 *   (`SvalWorkspaceJar`), or in the jar of the workspace a Link Docking rule
 *   docked it in; New Peek's is in the jar of the window it was
 *   opened from, so the page is signed in as that window's workspace, and
 *   a page opened with Shift is in the jar of the page it came from.
 * - **No session.** It is marked unsaved (`SvalSessionStore.UNSAVED_KEY`),
 *   so no restart, crash or reopened closed window brings it back, and its
 *   closed page goes with it rather than into another window's undo-close
 *   list. The page stays in browsing history, as every visited page does.
 * - **Never the frontmost window** for Firefox's "open this in the top
 *   window" (`peek-not-top-window.patch`).
 *
 * **A private Peek** is New Peek's, or a page's opened with Shift, from a
 * private window. A private window's
 * session is what a Workspace is to a normal Peek, and the Peek is inside
 * it: a private window in that session's jar
 * (`SvalPrivateJars.joinSession`), which opens into the window it came from
 * and nowhere else, counts and
 * lists only the Peeks of its session, is reopened only within it, and
 * closes with the window it came from. A link from another app never opens
 * one.
 *
 * A tab that opens in it, from a link with `target=_blank`, a Ctrl/Cmd-click
 * or a page's `window.open` without features, is moved into another Peek,
 * so each holds one page. A popup with features is Firefox's own
 * window, so sign-in flows keep their opener.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalSession: "moz-src:///browser/components/sval/SvalSession.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  pageInUse: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  SessionHistory: "resource://gre/modules/sessionstore/SessionHistory.sys.mjs",
  SvalSessionStore:
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
  UNSAVED_KEY: "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
  SvalDownloadWorkspaces:
    "moz-src:///browser/components/sval/SvalDownloadWorkspaces.sys.mjs",
  SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
  SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  SvalLinkDownloads:
    "moz-src:///browser/components/sval/SvalLinkDownloads.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPopover: "moz-src:///browser/components/sval/SvalPopover.sys.mjs",
  SvalMacWindowOrder:
    "moz-src:///browser/components/sval/SvalMacWindowOrder.sys.mjs",
  SvalPrivateJars: "moz-src:///browser/components/sval/SvalPrivateJars.sys.mjs",
  SvalIsolatedTabs:
    "moz-src:///browser/components/sval/SvalIsolatedTabs.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  URILoadingHelper: "resource:///modules/URILoadingHelper.sys.mjs",
  workspaceIcon:
    "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  clickText: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  describeOpenKey: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  isOpenFileKeyCommand: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  isWorkspaceHeld:
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs",
  displayDomain:
    "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
  openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  showOverPage: "moz-src:///browser/components/sval/SvalUndoMessage.sys.mjs",
});
ChromeUtils.defineLazyGetter(lazy, "model", () =>
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
  )
);

export const ENABLED_PREF = "browser.sval.peek.enabled";
export const IDLE_PREF = "browser.sval.peek.autoArchiveMinutes";
/** Whether a Peek asks before its page reloads to open in another jar. */
export const WARN_RELOAD_PREF = "browser.sval.peek.warnOnReload";

/** The idle times Settings offers, in minutes; 0 is never. */
export const IDLE_CHOICES = Object.freeze([60, 360, 1440, 10080, 0]);

/** What `SvalSettingsSync` lets a synced value of the idle time be. */
export const SYNC_RULES = Object.freeze({
  [IDLE_PREF]: Object.freeze({
    accepts: value => IDLE_CHOICES.includes(value),
  }),
});

/**
 * The root attribute that marks a Peek, which Firefox's
 * `BrowserWindowTracker.getTopWindow` reads too, and the key of the window's
 * extra options that asks for one.
 */
export const PEEK_ATTRIBUTE = "svalpeek";

const STYLESHEET = "chrome://browser/content/sval/sval-peek.css";
const APP_ICON = "chrome://branding/content/about-logo.svg";

/** How far each new Peek opens from the newest one still open. */
const CASCADE_STEP = 28;

/**
 * How far below a dropped Peek's top edge the pointer holds it: on its
 * header, as a window is held by its title bar.
 */
const DROP_GRIP_Y = 20;

/**
 * Where xulStore keeps the size and place of the Peek closed last,
 * apart from the main window's own (`persist`, which {@link
 * SvalPeek.mount} removes).
 */
export const PLACE_STORE = Object.freeze({
  doc: AppConstants.BROWSER_CHROME_URL,
  id: "sval-peek",
});
export const PLACE_KEYS = Object.freeze(["left", "top", "width", "height"]);

/**
 * The Peeks this session opened, oldest first. A closed one leaves as
 * it closes (`domwindowclosed`, {@link SvalPeek.init}), which comes for a
 * window whose own setup never ran as for any other.
 *
 * @type {Window[]}
 */
const opened = [];

/**
 * When each Peek last had focus, in milliseconds since the epoch.
 * Wall-clock time, so a computer that slept counts the time it slept: the
 * idle close is about the person's absence, which a sleep is part of.
 *
 * @type {WeakMap<Window, number>}
 */
const lastFocused = new WeakMap();

/**
 * The place each Peek was asked to open at, which the next one
 * cascades from. A window manager may place a new window itself whatever it
 * was asked (mutter cascades new windows from the corner), so the window is
 * moved there once it is shown, and its own `screenX` and `screenY` can lag
 * that move.
 *
 * @type {WeakMap<Window, {left: number, top: number}>}
 */
const asked = new WeakMap();

/** @type {WeakMap<Window, number>} each window's pending idle check. */
const idleTimers = new WeakMap();

/**
 * Peeks whose page is going to the Archive, or went, so no second check
 * writes it again.
 *
 * @type {WeakSet<Window>}
 */
const archiving = new WeakSet();

/**
 * The private session each private Peek is in, as its jar
 * (`SvalPrivateJars`). A Peek with none here is a normal one.
 *
 * @type {WeakMap<Window, number>}
 */
const sessions = new WeakMap();

/**
 * The workspace a Link Docking rule docked each Peek's page in, by id
 * ({@link SvalPeek.openDocked}): the open button's default while the
 * workspace is still a destination. The tree is read for that each time.
 *
 * @type {WeakMap<Window, string>}
 */
const dockedIn = new WeakMap();

/**
 * @param {Window} win A Peek.
 * @returns {string[]} the workspace its page is docked in, as
 *   {@link destinations} takes a preference.
 */
function dockedOf(win) {
  return dockedIn.has(win) ? [dockedIn.get(win)] : [];
}

/**
 * The pages of the Peeks the user closed, newest last, for Reopen Closed Tab
 * in a Peek ({@link SvalPeek.reopenClosed}): each `state` as the session
 * store describes a tab (`SvalSessionStore.getTabState`), with the private
 * `session` its Peek was in, or null, and the `workspace` it was docked in,
 * or null ({@link dockedIn}). They live in memory alone, since a
 * Peek is in no saved session, and go as Firefox's own closed tabs go when
 * the user clears their history. A private Peek's goes when its session's
 * data is cleared, which names its jar.
 *
 * @type {Array<{session: ?number, workspace: ?string, homeJar: ?number,
 *   state: object}>}
 */
const closedPages = [];

/**
 * The jar of the window each Peek whose page is an isolated tab's came
 * from: the jar the tabs opened in that Peek take, since an isolated tab's
 * sign-ins stay with its own page (`SvalIsolatedTabs.jarOfNewTab`).
 *
 * @type {WeakMap<Window, number>}
 */
const homeJars = new WeakMap();

/**
 * Peeks closing because their page went on to a workspace or a
 * download, which the user did not close.
 *
 * @type {WeakSet<Window>}
 */
const handedOff = new WeakSet();

/**
 * The page each Peek opened with a history takes once it has started: a
 * closed Peek's, reopened, or a copy of a tab ({@link SvalPeek.openCopy}).
 *
 * @type {WeakMap<Window, object>}
 */
const reopening = new WeakMap();

/**
 * Peek -> `{menu, switcher}`, its "Open in another Workspace" menu and its
 * Peeks switcher, as `SvalPopover.create` gave them.
 *
 * @type {WeakMap<Window, object>}
 */
const peekPopovers = new WeakMap();

/**
 * @param {Window} win
 * @returns {boolean} whether `win` is a Peek.
 */
export function isPeek(win) {
  return !!win?.document?.documentElement?.hasAttribute(PEEK_ATTRIBUTE);
}

/**
 * Where the first Peek on a screen opens: 49.5% of the screen's
 * available width, between 792 and 1144 pixels, 73% as tall as it is wide,
 * centred across and 12% of the height down. It keeps within the available
 * area, with 8% of the height below it.
 *
 * @param {{left: number, top: number, width: number, height: number}} area
 *   The screen's available area, in CSS pixels.
 * @returns {{left: number, top: number, width: number, height: number}}
 */
export function firstPlace(area) {
  const width = Math.round(
    Math.min(area.width, 1144, Math.max(792, area.width * 0.495))
  );
  const height = Math.round(Math.min(area.height * 0.8, width * 0.73));
  return {
    left: Math.round(area.left + (area.width - width) / 2),
    top: Math.round(area.top + area.height * 0.12),
    width,
    height,
  };
}

/**
 * @param {{left: number, top: number, width: number, height: number}} place
 * @param {object} area As {@link firstPlace} takes it.
 * @returns {boolean} whether `place` lies wholly within `area`.
 */
function fitsIn(place, area) {
  return (
    place.width > 0 &&
    place.height > 0 &&
    place.left >= area.left &&
    place.top >= area.top &&
    place.left + place.width <= area.left + area.width &&
    place.top + place.height <= area.top + area.height
  );
}

/**
 * Where the next Peek opens: a step down and right of the newest one
 * still open, or at the first place when there is none or the step would
 * cross the screen's available area. The first place is where the Peek
 * closed last was, when that lies within the area, so a Peek the
 * user moved and sized opens there again; otherwise {@link firstPlace}.
 *
 * @param {object} area As {@link firstPlace} takes it.
 * @param {{left: number, top: number}|null} newest
 * @param {object|null} [remembered] As {@link firstPlace} returns it.
 * @returns {{left: number, top: number, width: number, height: number}}
 */
export function nextPlace(area, newest, remembered = null) {
  const first =
    remembered && fitsIn(remembered, area)
      ? { ...remembered }
      : firstPlace(area);
  if (!newest) {
    return first;
  }
  const left = newest.left + CASCADE_STEP;
  const top = newest.top + CASCADE_STEP;
  if (
    left + first.width > area.left + area.width ||
    top + first.height > area.top + area.height
  ) {
    return first;
  }
  return { ...first, left, top };
}

/**
 * Where a Peek opens for a tab dropped outside every window (`openTab`):
 * the size {@link nextPlace} gives, placed so the pointer at `point` holds
 * the window at `grip`, its top edge's middle, and kept on `area`.
 *
 * @param {{left: number, top: number, width: number, height: number}} area
 *   The available area of the screen under the pointer.
 * @param {{width: number, height: number}} size
 * @param {{x: number, y: number}} point The pointer, in screen pixels.
 * @returns {{left: number, top: number, width: number, height: number}}
 */
export function dropPlace(area, size, point) {
  const width = Math.min(size.width, area.width);
  const height = Math.min(size.height, area.height);
  const clamp = (value, start, length, span) =>
    Math.round(Math.min(Math.max(value, start), start + length - span));
  return {
    left: clamp(point.x - width / 2, area.left, area.width, width),
    top: clamp(point.y - DROP_GRIP_Y, area.top, area.height, height),
    width,
    height,
  };
}

/**
 * How the idle time reads in the Peek tag's tooltip.
 *
 * @param {number} minutes
 * @returns {string}
 */
export function idleText(minutes) {
  const units = [
    [10080, "peek-idle-weeks"],
    [1440, "peek-idle-days"],
    [60, "peek-idle-hours"],
  ];
  for (const [size, unit] of units) {
    if (minutes % size === 0) {
      return text(unit, { count: minutes / size });
    }
  }
  return text("peek-idle-minutes", { count: minutes });
}

/**
 * How a workspace is named on the open button and in its menu: "Home
 * Workspace", or a name that already begins or ends with the word the
 * language adds (`peek-workspace-word`) as it is. A language that puts the
 * word first names its Workspaces "Workspace par défaut".
 *
 * @param {string} name
 * @returns {string}
 */
export function workspaceTitle(name) {
  const locale = Services.locale.appLocaleAsBCP47;
  const word = text("peek-workspace-word").toLocaleLowerCase(locale);
  const lower = name.trim().toLocaleLowerCase(locale);
  return lower.endsWith(word) || lower.startsWith(word)
    ? name
    : text("peek-workspace-title", { name });
}

/**
 * @param {Window} win
 * @returns {boolean} whether `win` shows an agent's workspace.
 */
function showsAgent(win) {
  const id = win.SvalPanel ? lazy.SvalWindowWorkspace.of(win).id : null;
  return (
    !!id && lazy.model.agentLabelOf(win.SvalPanel.nodes ?? {}, id) !== null
  );
}

/**
 * @returns {Window[]} the Peeks open, oldest first.
 */
function openPeeks() {
  return opened.filter(win => !win.closed);
}

/**
 * @param {Window} win A Peek.
 * @returns {?number} the private session `win` is in, as its jar, or null
 *   for a normal Peek.
 */
function sessionOf(win) {
  return sessions.get(win) ?? null;
}

/**
 * The Peeks `win` counts and lists: the normal ones for a normal Peek, and
 * for a private Peek those of its own session.
 *
 * @param {Window} win A Peek.
 * @returns {Window[]} oldest first, `win` among them.
 */
function peersOf(win) {
  const session = sessionOf(win);
  return openPeeks().filter(other => sessionOf(other) === session);
}

/**
 * @param {Window} win A private Peek.
 * @returns {?Window} the private window `win` was opened from, whose
 *   session it is in, while that window is open.
 */
function hostOf(win) {
  return sessionHost(sessionOf(win));
}

/**
 * @param {number} session A private session, as its jar.
 * @returns {?Window} the private window the session is, while it is open:
 *   the one place a private Peek of the session opens its page.
 */
function sessionHost(session) {
  const host = lazy.SvalPrivateJars.windowOf(session);
  return host && !isPeek(host) ? host : null;
}

/**
 * Closes the private Peeks of `session`, as the window they were opened
 * from closes: the session is that window's, and ends with it. No page of
 * theirs is kept to reopen.
 *
 * @param {number} session
 */
function closeSession(session) {
  for (const win of openPeeks()) {
    if (sessionOf(win) === session) {
      handedOff.add(win);
      win.close();
    }
  }
}

/**
 * @returns {Window[]} the user's ordinary windows, frontmost first: full,
 *   non-private browser windows with a workspace panel on the user's tree.
 */
function normalWindows() {
  return lazy.BrowserWindowTracker.getOrderedWindows({ private: false }).filter(
    win =>
      !win.closed &&
      win.toolbar.visible &&
      !isPeek(win) &&
      !lazy.PrivateBrowsingUtils.isWindowPrivate(win) &&
      win.SvalPanel &&
      // A WebDriver window shows a tree in memory, not the user's.
      !win.SvalPanel.inMemory
  );
}

/**
 * The available area of the screen a Peek opens on, in CSS pixels:
 * the screen of the newest Peek, or of the window the user used
 * last, which is where they are looking.
 *
 * @param {Window|null} near
 * @returns {{left: number, top: number, width: number, height: number}}
 */
function availableArea(near) {
  const win = near ?? Services.wm.getMostRecentWindow("navigator:browser");
  if (win) {
    const { screen } = win;
    return {
      left: screen.availLeft,
      top: screen.availTop,
      width: screen.availWidth,
      height: screen.availHeight,
    };
  }
  // A link from another app can start Sval, before it has a window to
  // measure, and only macOS keeps a hidden window. The screen manager
  // reports desktop pixels, scaled to CSS pixels as `SessionStore` does.
  const screen = Cc["@mozilla.org/gfx/screenmanager;1"].getService(
    Ci.nsIScreenManager
  ).primaryScreen;
  const scale = screen.defaultCSSScaleFactor / screen.contentsScaleFactor;
  const [left, top, width, height] = [{}, {}, {}, {}];
  screen.GetAvailRectDisplayPix(left, top, width, height);
  return {
    left: left.value / scale,
    top: top.value / scale,
    width: width.value / scale,
    height: height.value / scale,
  };
}

/**
 * @returns {object|null} the size and place of the Peek closed
 *   last, as {@link firstPlace} returns one, or null when none is kept.
 */
function rememberedPlace() {
  const { doc, id } = PLACE_STORE;
  const place = {};
  for (const key of PLACE_KEYS) {
    const value = parseInt(Services.xulStore.getValue(doc, id, key), 10);
    if (!Number.isFinite(value)) {
      return null;
    }
    place[key] = value;
  }
  return place;
}

/**
 * Keeps `win`'s size and place for the next Peek to open at, in
 * the units the window's `screenX`, `screenY`, `width` and `height`
 * attributes take (`AppWindow::SavePersistentAttributes`): CSS pixels, its
 * size inside the frame. A full-screen or minimized window's would be
 * no place to open at, so neither is kept.
 *
 * @param {Window} win A Peek.
 */
function rememberPlace(win) {
  if (win.windowState !== win.STATE_NORMAL) {
    return;
  }
  const { doc, id } = PLACE_STORE;
  const place = {
    left: win.screenX,
    top: win.screenY,
    width: win.innerWidth,
    height: win.innerHeight,
  };
  for (const key of PLACE_KEYS) {
    Services.xulStore.setValue(doc, id, key, String(Math.round(place[key])));
  }
}

/**
 * `SSWindowClosing`, while the session store still tracks the window: keeps
 * its page for Reopen Closed Tab, as Firefox keeps a closed tab
 * (`browser.sessionstore.max_tabs_undo` of them). A page never left the new
 * tab page is nothing to reopen.
 *
 * @param {Window} win A Peek.
 */
function keepClosedPage(win) {
  const tab = lazy.SvalTabBrowser.of(win).selectedTab;
  if (
    handedOff.has(win) ||
    !tab?.linkedBrowser ||
    (win.isBlankPageURL(tab.linkedBrowser.currentURI.spec) &&
      lazy.SvalFirefox.hasNoHistory(tab))
  ) {
    return;
  }
  // The session store's copy of the history catches up on a timer
  // (`SHistoryListener.collectFrom`), so the history is read from the
  // parent's own, as that listener reads it.
  const state = JSON.parse(lazy.SvalSessionStore.getTabState(tab));
  const context = tab.linkedBrowser.browsingContext;
  const { entries, index } = lazy.SessionHistory.collectFromParent(
    context.currentURI?.spec,
    true,
    context.sessionHistory
  );
  closedPages.push({
    session: sessionOf(win),
    workspace: dockedIn.get(win) ?? null,
    homeJar: homeJars.get(win) ?? null,
    state: { ...state, entries, index },
  });
  const max = Services.prefs.getIntPref("browser.sessionstore.max_tabs_undo");
  closedPages.splice(0, Math.max(0, closedPages.length - max));
}

/**
 * Drops the closed pages that `keep` answers false for.
 *
 * @param {function(object): boolean} keep
 */
function filterClosedPages(keep) {
  const kept = closedPages.filter(keep);
  closedPages.splice(0, closedPages.length, ...kept);
}

/**
 * Opens a Peek, in front and focused, for a page from another app,
 * a tab a Peek's page opened, New Peek's page, a page opened with Shift, or
 * a tab dragged out of a window.
 *
 * @param {object} what
 * @param {nsIURI} [what.uri] The page to load, none for a reopened page.
 * @param {string} [what.url] The page to load as an address, which the
 *   window fixes up as `openLinkIn` does, in place of `uri`.
 * @param {nsIPrincipal} [what.triggeringPrincipal]
 * @param {Element} [what.tab] A tab to move into the new window as it is.
 * @param {number} [what.userContextId] The jar `uri` loads in, the shared
 *   one unless given.
 * @param {boolean} [what.fromExternal] Whether `uri` is a link from another
 *   app, which Firefox loads as one (`gBrowserInit._handleURIToLoad`).
 * @param {?number} [what.session] The private session the Peek is in, as its
 *   jar, which is then the jar `uri` loads in. None for a normal Peek.
 * @param {object} [what.place] Where the Peek goes, instead of the next
 *   place in the cascade.
 * @param {?string} [what.workspace] The workspace the page is docked in
 *   ({@link dockedIn}), none unless a rule docked it.
 * @param {?number} [what.homeJar] For an isolated tab's page, the jar of
 *   the window it came from ({@link homeJars}).
 * @param {object} [what.load] The rest of an `openLinkIn` load, which the
 *   window's first load takes as a new window's does (`openInWindow`):
 *   `referrerInfo`, `postData`, `allowThirdPartyFixup`, `originPrincipal`,
 *   `originStoragePrincipal`, `policyContainer`, `forceAllowDataURI`,
 *   `hasValidUserGestureActivation`, `textDirectiveUserActivation` and
 *   `triggeringRemoteType`.
 * @returns {Window}
 */
function openPeek({
  uri,
  url: address = uri?.spec,
  triggeringPrincipal,
  tab,
  userContextId = Services.scriptSecurityManager.DEFAULT_USER_CONTEXT_ID,
  fromExternal = !tab,
  session = null,
  place: given = null,
  workspace = null,
  homeJar = null,
  load = {},
}) {
  const place = given ?? cascadePlace();
  const options = Cc["@mozilla.org/hash-property-bag;1"].createInstance(
    Ci.nsIWritablePropertyBag2
  );
  options.setPropertyAsBool(PEEK_ATTRIBUTE, true);
  options.setPropertyAsBool("fromExternal", fromExternal);
  for (const [key, value] of Object.entries(place)) {
    options.setPropertyAsInt32(`${PEEK_ATTRIBUTE}.${key}`, Math.round(value));
  }
  for (const key of [
    "forceAllowDataURI",
    "hasValidUserGestureActivation",
    "textDirectiveUserActivation",
  ]) {
    if (load[key] !== undefined) {
      options.setPropertyAsBool(key, load[key]);
    }
  }
  if (load.triggeringRemoteType) {
    options.setPropertyAsACString(
      "triggeringRemoteType",
      load.triggeringRemoteType
    );
  }
  const args = Cc["@mozilla.org/array;1"].createInstance(Ci.nsIMutableArray);
  if (tab) {
    args.appendElement(tab);
    args.appendElement(options);
  } else {
    // With no page, the window loads none (`gBrowserInit.uriToLoadPromise`),
    // so nothing lands over the session store's restore of a reopened page.
    let url = null;
    if (address) {
      url = Cc["@mozilla.org/supports-string;1"].createInstance(
        Ci.nsISupportsString
      );
      url.data = address;
    }
    const jar = Cc["@mozilla.org/supports-PRUint32;1"].createInstance(
      Ci.nsISupportsPRUint32
    );
    jar.data = userContextId;
    let fixup = null;
    if (load.allowThirdPartyFixup) {
      fixup = Cc["@mozilla.org/supports-PRBool;1"].createInstance(
        Ci.nsISupportsPRBool
      );
      fixup.data = true;
    }
    // In the order `gBrowserInit._handleURIToLoad` reads them.
    for (const arg of [
      url,
      options,
      load.referrerInfo ?? null,
      load.postData ?? null,
      fixup,
      jar,
      load.originPrincipal ?? null,
      load.originStoragePrincipal ?? null,
      triggeringPrincipal ??
        Services.scriptSecurityManager.getSystemPrincipal(),
      null,
      load.policyContainer ?? null,
    ]) {
      args.appendElement(arg);
    }
  }
  const win = lazy.BrowserWindowTracker.openWindow({
    args,
    private: session !== null,
  });
  if (session !== null) {
    // Before the window makes its first tab, which takes the session's jar.
    lazy.SvalPrivateJars.joinSession(win, session);
  }
  track(win, { place, session, workspace, homeJar });
  return win;
}

/**
 * @returns {object} the next place in the cascade, as {@link nextPlace}
 *   gives it, from the newest Peek open or the one closed last.
 */
function cascadePlace() {
  const newest = openPeeks().at(-1) ?? null;
  return nextPlace(
    availableArea(newest),
    newest && asked.get(newest),
    rememberedPlace()
  );
}

/**
 * Counts `win` among the Peeks, from the moment it opens: where it was asked
 * to open, the private session it is in, which it closes with, the
 * workspace its page is docked in, and for an isolated tab's page the jar
 * of the window it came from.
 *
 * @param {Window} win A Peek, opening.
 * @param {object} what
 * @param {object} what.place
 * @param {?number} what.session
 * @param {?string} what.workspace
 * @param {?number} [what.homeJar]
 */
function track(win, { place, session, workspace, homeJar = null }) {
  if (homeJar !== null) {
    homeJars.set(win, homeJar);
  }
  if (session !== null) {
    sessions.set(win, session);
    lazy.SvalPrivateJars.windowOf(session)?.addEventListener(
      "unload",
      () => closeSession(session),
      { once: true }
    );
  }
  if (workspace) {
    dockedIn.set(win, workspace);
  }
  opened.push(win);
  asked.set(win, place);
  lastFocused.set(win, SvalPeek._now());
}

/**
 * The window Gecko opened for a page's `window.open` without window
 * features. With `browser.link.open_newwindow` locked to tabs, Gecko opens
 * one in place of a tab for a click with Shift held
 * (`nsWindowWatcher::IsWindowOpenLocationModified`), or under
 * `browser.link.open_newwindow.restriction` 1. Such a window is a Peek, as
 * a link opened with Shift is. A popup, which a page asks for with window
 * features, shows no toolbar and stays Firefox's own window, and a window
 * an agent's page opens is the agent's (`SvalAgentTabRegistry`).
 *
 * @param {Window} win A browser window, before its first layout.
 * @returns {?nsIOpenWindowInfo} how the page opened it, or null for any
 *   other window.
 */
function pageWindowInfo(win) {
  if (!win.toolbar.visible) {
    return null;
  }
  const info = win.docShell?.treeOwner
    ?.QueryInterface(Ci.nsIInterfaceRequestor)
    .getInterface(Ci.nsIAppWindow).initialOpenWindowInfo;
  if (!info || info.isForPrinting || info.parent?.top?.svalAgentTab) {
    return null;
  }
  // A private Peek opens its page into its private window alone, so a page
  // whose private window has closed, as a popup's can, keeps the window
  // Gecko opened for it.
  const session = lazy.SvalPrivateJars.sessionOf(info.originAttributes);
  if (session !== null && !sessionHost(session)) {
    return null;
  }
  return info;
}

/**
 * @param {*} arg A browser window's second argument.
 * @returns {?nsIPropertyBag2} it, when it asks for a Peek ({@link openPeek}).
 */
function asPeekOptions(arg) {
  return arg instanceof Ci.nsIPropertyBag2 && arg.hasKey(PEEK_ATTRIBUTE)
    ? arg
    : null;
}

/**
 * Counts a window a page opened with Shift ({@link pageWindowInfo}) among
 * the Peeks, as {@link openPeek} counts one it opens: at the next place in
 * the cascade, and for a private window's page in that window's session.
 * Its page keeps the jar Gecko gave it as it opened, the opener's, which
 * the page reports back to; the tabs opened after it take the jar of the
 * opener's window ({@link homeJars}).
 *
 * @param {Window} win A browser window {@link pageWindowInfo} answers for.
 * @returns {nsIPropertyBag2} the place, as {@link openPeek} passes it.
 */
function adoptPageWindow(win) {
  SvalPeek.init();
  const place = cascadePlace();
  const info = pageWindowInfo(win);
  const from = info.parent?.top?.embedderElement?.documentGlobal;
  track(win, {
    place,
    session: lazy.SvalPrivateJars.sessionOf(info.originAttributes),
    workspace: null,
    homeJar: lazy.SvalTabBrowser.of(from)?.defaultUserContextId ?? null,
  });
  const options = Cc["@mozilla.org/hash-property-bag;1"].createInstance(
    Ci.nsIWritablePropertyBag2
  );
  for (const [key, value] of Object.entries(place)) {
    options.setPropertyAsInt32(`${PEEK_ATTRIBUTE}.${key}`, Math.round(value));
  }
  return options;
}

/**
 * Quits Sval once the Peek that closed was its last window, as closing the
 * last window does on Windows and Linux. macOS keeps an app running with no
 * window, which for a Peek leaves Sval open behind a page the user is done
 * with. The window list is read on the next turn, once `win` has left it.
 *
 * @param {Window} win A Peek, closing.
 */
function quitAfterLastPeek(win) {
  Services.tm.dispatchToMainThread(() => {
    const hidden = Services.appShell.hasHiddenWindow
      ? Services.appShell.hiddenDOMWindow
      : null;
    for (const other of Services.wm.getEnumerator(null)) {
      if (other !== win && other !== hidden && !other.closed) {
        return;
      }
    }
    Services.startup.quit(Ci.nsIAppStartup.eAttemptQuit);
  });
}

/**
 * The available area of the screen under `x`, `y`, in `win`'s screen
 * pixels.
 *
 * @param {Window} win
 * @param {number} x
 * @param {number} y
 * @returns {{left: number, top: number, width: number, height: number}}
 */
function areaAt(win, x, y) {
  const scale = win.devicePixelRatio / win.desktopToDeviceScale;
  const screen = Cc["@mozilla.org/gfx/screenmanager;1"]
    .getService(Ci.nsIScreenManager)
    .screenForRect(x * scale, y * scale, 1, 1);
  const [left, top, width, height] = [{}, {}, {}, {}];
  screen.GetAvailRectDisplayPix(left, top, width, height);
  return {
    left: left.value / scale,
    top: top.value / scale,
    width: width.value / scale,
    height: height.value / scale,
  };
}

/**
 * The workspaces a page from another app can go to, in the tree `nodes`:
 * every workspace but an agent's, which the user never sends a page to
 * (agent-control spec §6), in the switcher's order. A Peek's open
 * button and menu offer these, and link routing's rules name them.
 *
 * @param {object} nodes The document's nodes, by id.
 * @returns {object[]} `{ id, name, color, mark, emoji, isolated }`, its
 *   icon's `mark` and `emoji` as `SvalWorkspaceEntries.workspaceIcon` gives
 *   them.
 */
export function destinationChoices(nodes) {
  return lazy.model
    .switcherItems(nodes, null)
    .filter(item => item.agent === null)
    .map(({ id, name, color }) => ({
      id,
      name: name || text("peek-untitled-workspace"),
      color,
      ...lazy.workspaceIcon(nodes, id),
      isolated: lazy.SvalWorkspaceJar.isIsolated(nodes, id),
    }));
}

/**
 * The workspaces a Peek's page can go to, read from the tree afresh
 * ({@link destinationChoices}), with the default first: the first of
 * `preferred` that is one of them, or else the workspace of the ordinary
 * window the user used last that shows one of them.
 *
 * @param {string[]} [preferred] Workspace ids, in the order to try them.
 * @returns {Promise<{nodes: object, choices: object[]}|null>} `choices` as
 *   {@link destinationChoices} gives them, or null before any window has
 *   started the engine.
 */
async function destinations(preferred = []) {
  const windows = normalWindows();
  if (!windows.length) {
    // A launch that opened Peeks alone starts the engine without a window.
    await lazy.SvalSession.launch();
  }
  await Promise.all(windows.map(win => win.SvalPanel.started));
  // The engine every window of the profile shares (`SvalEngine.forProfile`).
  const engine = windows[0]?.SvalPanel.engine ?? lazy.SvalEngine.sharedInstance;
  if (!engine) {
    return null;
  }
  const nodes = (await engine.tree()).nodes ?? {};
  const { currentWorkspace } = lazy.model;
  const choices = destinationChoices(nodes);
  const ids = choices.map(choice => choice.id);
  const first =
    [
      ...preferred,
      ...windows.map(win => lazy.SvalWindowWorkspace.of(win).id),
    ].find(id => ids.includes(id)) ?? currentWorkspace(nodes, null);
  choices.sort((a, b) => (b.id === first) - (a.id === first));
  return { nodes, choices };
}

/**
 * Opens an ordinary window and waits for its panel to start.
 *
 * @param {(win: Window) => void} [prepare] Called on the window before its
 *   delayed startup.
 * @returns {Promise<Window>}
 */
export async function openNormalWindow(prepare) {
  const win = lazy.BrowserWindowTracker.openWindow({ private: false });
  prepare?.(win);
  await new Promise(resolve => {
    const started = subject => {
      if (subject === win) {
        Services.obs.removeObserver(
          started,
          "browser-delayed-startup-finished"
        );
        resolve();
      }
    };
    Services.obs.addObserver(started, "browser-delayed-startup-finished");
  });
  await win.SvalPanel.started;
  return win;
}

/**
 * Brings `workspaceId` to the screen: in the window that shows it, or in the
 * frontmost ordinary window, which switches to it, through the panel's own
 * switch. With `newWindow`, or with no ordinary window open but an agent's,
 * a new one opens on it.
 *
 * @param {string} workspaceId
 * @param {object} nodes The document's nodes, by id.
 * @param {object} [options]
 * @param {boolean} [options.newWindow] Whether a window that shows another
 *   workspace stays as it is.
 * @returns {Promise<Window|null>} the window, or null when the workspace is
 *   gone.
 */
async function showWorkspace(workspaceId, nodes, { newWindow = false } = {}) {
  const windows = normalWindows();
  let target =
    windows.find(win => lazy.SvalWindowWorkspace.of(win).id === workspaceId) ??
    (newWindow
      ? null
      : // Never a window showing an agent's workspace: the user is watching it.
        windows.find(
          win =>
            lazy.model.agentLabelOf(
              nodes,
              lazy.SvalWindowWorkspace.of(win).id
            ) === null
        ));
  if (!target) {
    target = await openNormalWindow(win =>
      lazy.model.handWorkspaceTo(win, workspaceId)
    );
  }
  if (
    lazy.SvalWindowWorkspace.of(target).id !== workspaceId &&
    !(await lazy.SvalWindowWorkspace.of(target).switchTo(workspaceId))
  ) {
    return null;
  }
  target.focus();
  lazy.SvalMacWindowOrder.bringForward(target);
  return target;
}

/**
 * @param {nsIURI} uri
 * @returns {boolean} Whether `uri` is a web page's address, the only kind a
 *   link from another app opens in Sval's own way (`destinationFor`).
 */
function isWebAddress(uri) {
  return uri.schemeIs("https") || uri.schemeIs("http");
}

/**
 * Opens `uri` as a new tab in the window `showWorkspace` brought to the
 * screen, in the jar of the workspace it shows (`SvalWorkspaceJar`), as a
 * link from another app opens there: with the system principal, as Firefox
 * opens one (`handURIToExistingBrowser`), or with `principal` for an address
 * Sval did not get from the user, such as an archived tab's. The system
 * principal may load any address, so only a web page's opens here.
 *
 * @param {Window} target
 * @param {nsIURI} uri
 * @param {nsIPrincipal} [principal]
 * @returns {{tab: ?Element}|null} The tab it opened in, or null when it did
 *   not open.
 */
function openAsNewTab(
  target,
  uri,
  principal = Services.scriptSecurityManager.getSystemPrincipal()
) {
  if (!isWebAddress(uri)) {
    return null;
  }
  const context = target.browserDOMWindow.openURI(
    uri,
    null,
    Ci.nsIBrowserDOMWindow.OPEN_NEWTAB,
    Ci.nsIBrowserDOMWindow.OPEN_EXTERNAL,
    principal
  );
  lazy.SvalLinkDownloads.opened(context);
  const browser = context?.embedderElement;
  return {
    tab: browser
      ? lazy.SvalTabBrowser.of(target).getTabForBrowser(browser)
      : null,
  };
}

/**
 * Says over `tab`'s page that a Link Docking rule opened it in `choice`,
 * with a button that shows the rules in Settings.
 *
 * @param {Element} tab
 * @param {object} choice The workspace, as {@link destinationChoices} gives
 *   it.
 */
function sayDocked(tab, choice) {
  const box = lazy.showOverPage(tab, {
    text: text("peek-docked", { workspace: workspaceTitle(choice.name) }),
    icon: "links",
    action: text("peek-docked-settings"),
    onAction: () => tab.documentGlobal.openPreferences("links-linkDocking"),
  });
  box.dataset.workspace = choice.id;
}

/**
 * Opens a page from another app in the first of `workspaceIds` that is still
 * a destination ({@link destinationChoices}), as a new tab in its jar from
 * the start, in the window showing it or the frontmost one switched to it.
 * A workspace that was deleted, or that a link may not open in, is passed
 * over (link routing spec §2).
 *
 * @param {nsIURI} uri
 * @param {string[]} workspaceIds In the order to try them.
 * @param {object} [options]
 * @param {nsIPrincipal} [options.triggeringPrincipal] As `openAsNewTab`
 *   takes it.
 * @param {boolean} [options.byRule] Whether Link Docking chose the
 *   workspace, which the page then says ({@link sayDocked}).
 * @returns {Promise<boolean>} whether it opened, false when none of them is
 *   a destination.
 */
async function openInFirstWorkspace(
  uri,
  workspaceIds,
  { triggeringPrincipal, byRule = false } = {}
) {
  const found = await destinations();
  const choices = new Map(found?.choices.map(choice => [choice.id, choice]));
  const workspaceId = workspaceIds.find(id => choices.has(id));
  if (!workspaceId) {
    return false;
  }
  const target = await showWorkspace(workspaceId, found.nodes);
  if (!target) {
    return false;
  }
  const page = openAsNewTab(target, uri, triggeringPrincipal);
  if (byRule && page?.tab) {
    sayDocked(page.tab, choices.get(workspaceId));
  }
  return !!page;
}

/**
 * @param {Element} tab A Peek's tab.
 * @returns {nsIURI|null} The web address of a page its load never showed,
 *   or null for a page it shows. Until its first load commits, the tab holds
 *   the initial `about:blank` with no history and the address as if typed
 *   (`window-first-page-kept-as-typed.patch`), and a load stopped or refused
 *   leaves it so; a load that failed shows an error page at the address it
 *   was for (`nsDocShell::DisplayLoadError`). A tab still busy with its
 *   first load counts as unshown as well: busy ends when the page's process
 *   reports the stop, which comes after the parent has already cancelled a
 *   load it started itself (`AttemptSpeculativeLoadInParent`), so the tab
 *   moved as it is would carry a load that never commits. A page with an
 *   opener is left as it is, as Firefox leaves one (`checkEmptyPageOrigin`):
 *   its opener can write into its blank page. The typed value is whatever
 *   the address bar holds, which the user can edit, so only a web address
 *   counts ({@link openAsNewTab}).
 */
function unshownAddress(tab) {
  const browser = tab.linkedBrowser;
  let uri = null;
  if (
    browser.currentURI.spec === "about:blank" &&
    lazy.SvalFirefox.hasNoHistory(tab) &&
    !browser.hasContentOpener
  ) {
    try {
      uri = browser.userTypedValue
        ? Services.io.newURI(browser.userTypedValue)
        : null;
    } catch {}
  } else if (
    browser.documentURI?.schemeIs("about") &&
    !browser.currentURI.schemeIs("about")
  ) {
    uri = browser.currentURI;
  }
  return uri && isWebAddress(uri) ? uri : null;
}

/**
 * The principal a Peek's page opens again with in another jar: the page's
 * own principal, a content one moved to the jar, or a new null principal
 * for a null one. A privileged page keeps the system principal, the only
 * one that may load it.
 *
 * @param {Element} tab A Peek's tab.
 * @param {number} userContextId The jar it opens in.
 * @returns {nsIPrincipal}
 */
function reopeningPrincipal(tab, userContextId) {
  const principal = tab.linkedBrowser.contentPrincipal;
  if (principal.isContentPrincipal) {
    return Services.scriptSecurityManager.principalWithOA(principal, {
      userContextId,
    });
  }
  if (principal.isSystemPrincipal) {
    return principal;
  }
  return Services.scriptSecurityManager.createNullPrincipal({ userContextId });
}

/**
 * @param {Element} tab A Peek's tab.
 * @returns {boolean} Whether its page's principal may load its address
 *   again ({@link reopeningPrincipal}), the check Firefox's context menu makes
 *   before it opens an address the user chose (`urlSecurityCheck`).
 */
function mayReopen(tab) {
  try {
    Services.scriptSecurityManager.checkLoadURIWithPrincipal(
      reopeningPrincipal(tab, 0),
      tab.linkedBrowser.currentURI,
      Ci.nsIScriptSecurityManager.STANDARD
    );
    return true;
  } catch {
    return false;
  }
}

/**
 * Opens a Peek's page again as the selected tab of `target`, in the
 * jar of the workspace it shows, at the address it shows: Reader View's
 * address names the page it reads, so the page opens in Reader View. A
 * `data:` address opens too, as the context menu's Open Image in New Tab
 * allows one the user chose (`forceAllowDataURI`).
 *
 * @param {Window} target
 * @param {Element} tab A Peek's tab.
 */
function reopenIn(target, tab) {
  const userContextId = lazy.SvalTabBrowser.of(target).defaultUserContextId;
  const reopened = lazy.SvalTabBrowser.of(target).addTab(
    tab.linkedBrowser.currentURI.spec,
    {
      userContextId,
      triggeringPrincipal: reopeningPrincipal(tab, userContextId),
      forceAllowDataURI: true,
      inBackground: false,
    }
  );
  lazy.SvalTabBrowser.of(target).selectedTab = reopened;
}

/**
 * Opens a Peek's page in a workspace, then closes the Peek.
 * A workspace whose jar is the page's takes the page as it is, moved with no
 * reload. Any other opens its address again in its own jar, after the user
 * agrees to the reload ({@link reopenIn}): an isolated workspace for a page
 * in the shared jar, or any other workspace for a New Peek page opened in an
 * isolated one's jar. A page whose load never showed it
 * ({@link unshownAddress}) opens again in any workspace, the way a link from
 * another app opens there, since moving it would move the blank or error
 * page in its place. Every way, the window's tab observer files it at the end
 * of the workspace's own list, in no group.
 *
 * @param {Window} win A Peek.
 * @param {string} workspaceId
 * @param {object} [options]
 * @param {boolean} [options.newWindow] Whether the workspace opens in a new
 *   window when no window shows it ({@link showWorkspace}).
 * @returns {Promise<void>}
 */
async function openInWorkspace(win, workspaceId, { newWindow = false } = {}) {
  if (sessionOf(win) !== null) {
    openInHost(win);
    return;
  }
  const found = await destinations();
  const choice = found?.choices.find(item => item.id === workspaceId);
  if (!choice || win.closed) {
    renderOpenButton(win);
    return;
  }
  const tab = lazy.SvalTabBrowser.of(win).selectedTab;
  const unshown = unshownAddress(tab);
  const reload =
    tab.userContextId !==
    lazy.SvalWorkspaceJar.userContextIdFor(found.nodes, workspaceId);
  if (reload) {
    const title = workspaceTitle(choice.name);
    // Why the page reloads, which each dialog's body opens on.
    let why = "signed-in";
    if (choice.isolated) {
      why = "isolated";
    } else if (lazy.SvalIsolatedTabs.onIsland(tab.userContextId)) {
      why = "own-sign-ins";
    }
    if (!unshown && !mayReopen(tab)) {
      await lazy.openSvalDialog(win, {
        title: text("peek-cant-open-title", { workspace: title }),
        body: text(`peek-cant-open-body-${why}`, { workspace: title }),
        primary: text("peek-cant-open-confirm"),
        secondary: null,
      });
      return;
    }
    if (Services.prefs.getBoolPref(WARN_RELOAD_PREF, true)) {
      const answer = await lazy.openSvalDialog(win, {
        title: text("peek-reload-title", { workspace: title }),
        body: text(`peek-reload-body-${why}`, { workspace: title }),
        checkboxes: [
          {
            id: "quiet",
            label: text("peek-reload-quiet"),
          },
        ],
        primary: text("peek-reload-confirm"),
      });
      if (!answer.ok || win.closed) {
        return;
      }
      if (answer.checked.quiet) {
        Services.prefs.setBoolPref(WARN_RELOAD_PREF, false);
      }
    }
  }
  const target = await showWorkspace(workspaceId, found.nodes, { newWindow });
  if (!target || win.closed) {
    return;
  }
  if (unshown) {
    if (openAsNewTab(target, unshown)) {
      handedOff.add(win);
      win.close();
    }
  } else if (reload) {
    reopenIn(target, tab);
    handedOff.add(win);
    win.close();
  } else {
    // The Peek closes with its last tab.
    handedOff.add(win);
    adoptInto(target, tab);
  }
}

/**
 * Moves `tab` into `target`, a window showing a Workspace: through the
 * window's tab observer, which writes the tab to the Workspace first
 * (`SvalTabs`' `adoptTab`), or at once in a window with none.
 *
 * @param {Window} target
 * @param {Element} tab
 */
function adoptInto(target, tab) {
  const observer = target.SvalPanel?.observer;
  if (!observer) {
    lazy.SvalTabBrowser.of(target).adoptTab(tab, { selectTab: true });
    return;
  }
  observer
    .adoptTab(tab)
    .catch(err =>
      lazy.SvalLog.warn(
        `a Peek's page did not move: ${lazy.SvalLog.errorName(err)}`
      )
    );
}

/**
 * Opens a private Peek's page as a tab of the private window the Peek was
 * opened from, the one place its page can go: the page moves as it is, in
 * the session's jar, and the Peek closes with its last tab. A page whose
 * load never showed it ({@link unshownAddress}) opens again there.
 *
 * @param {Window} win A private Peek.
 */
function openInHost(win) {
  const host = hostOf(win);
  if (!host || win.closed) {
    renderOpenButton(win);
    return;
  }
  const tab = lazy.SvalTabBrowser.of(win).selectedTab;
  const unshown = unshownAddress(tab);
  host.focus();
  lazy.SvalMacWindowOrder.bringForward(host);
  if (unshown) {
    if (openAsNewTab(host, unshown)) {
      handedOff.add(win);
      win.close();
    }
    return;
  }
  handedOff.add(win);
  adoptInto(host, tab);
}

/**
 * Draws a private Peek's open button, for the private window the Peek was
 * opened from, and hides it once that window has closed.
 *
 * @param {Window} win A private Peek.
 */
function renderPrivateOpenButton(win) {
  const doc = win.document;
  const main = doc.getElementById("sval-peek-open-main");
  doc.getElementById("sval-peek-open").hidden = !hostOf(win);
  doc.getElementById("sval-peek-open-more").hidden = true;
  doc.querySelector(".sval-peek-open-divider").hidden = true;
  main.dataset.workspace = "";
  main.dataset.private = "true";
  main.setAttribute("aria-label", text("peek-open-private"));
  main.textContent = "";
  main.append(
    tile(doc, {}),
    openLabel(doc, "peek-open-private-label", text("peek-open-private-name"))
  );
  lazy.describeOpenKey(main, text("peek-open-private"));
}

/**
 * Open File's key presses the open button in a Peek, whether or not the
 * button shows. Open File from the File menu still opens a file.
 *
 * @param {Window} win A Peek.
 * @param {Event} event A `command` event.
 */
function onOpenKey(win, event) {
  if (!lazy.isOpenFileKeyCommand(event)) {
    return;
  }
  event.preventDefault();
  event.stopImmediatePropagation();
  const doc = win.document;
  if (!doc.getElementById("sval-peek-open")?.hidden) {
    doc.getElementById("sval-peek-open-main").click();
  }
}

/**
 * Stands where a message's `$name` goes while the message is cut around it
 * (`openLabel`).
 */
const NAME_MARK = "\uFFFC";

/**
 * The open button's words, one element that ellipsises as a whole: one
 * message, cut where its `$name` stands. The words around the name ("Open
 * in") are spans of their own so a narrow window can drop them
 * (`sval-peek.css`), and carry their own spaces so dropping them leaves none
 * behind. The words leave out "Workspace", which the tile and the button's
 * name say.
 *
 * @param {Document} doc
 * @param {string} id The message: `peek-open-label` or
 *   `peek-open-private-label`.
 * @param {string} name The destination's name.
 * @returns {Element}
 */
function openLabel(doc, id, name) {
  const label = htmlElement(doc, "span", {
    className: "sval-peek-open-label",
  });
  // Fluent may wrap a value in the marks that isolate its direction
  // (U+2068, U+2069), which go with the mark because the name is an element.
  const [before, after] = text(id, { name: NAME_MARK }).split(
    new RegExp(`\u2068?${NAME_MARK}\u2069?`)
  );
  const lead = words =>
    words
      ? htmlElement(doc, "span", { className: "sval-peek-open-lead" }, words)
      : null;
  label.append(
    ...[
      lead(before),
      htmlElement(doc, "span", { className: "sval-peek-open-name" }, name),
      lead(after),
    ].filter(Boolean)
  );
  return label;
}

/**
 * A workspace's tile, as the panel's switcher draws it: its icon, or the
 * workspace glyph, on its colour.
 *
 * @param {Document} doc
 * @param {object} choice From {@link destinations}.
 * @returns {Element}
 */
function tile(doc, choice) {
  const el = htmlElement(doc, "span", { className: "sval-peek-tile" });
  el.setAttribute("aria-hidden", "true");
  if (choice.mark) {
    el.style.setProperty("--sval-tile-mark", `url("${choice.mark}")`);
  } else if (choice.emoji) {
    el.textContent = choice.emoji;
  }
  if (choice.color) {
    el.style.setProperty("--sval-tile", lazy.SvalColor.markOf(choice.color));
  }
  return el;
}

/**
 * Draws the open button for the default destination, read afresh: a Peek
 * is used after a look at another window, which may have changed
 * which workspace the user is in, or deleted the one its page is docked in.
 *
 * @param {Window} win A Peek.
 * @returns {Promise<void>}
 */
async function renderOpenButton(win) {
  const doc = win.document;
  const group = doc.getElementById("sval-peek-open");
  if (!group) {
    return;
  }
  if (sessionOf(win) !== null) {
    renderPrivateOpenButton(win);
    return;
  }
  let found = null;
  try {
    found = await destinations(dockedOf(win));
  } catch (err) {
    lazy.SvalLog.warn(
      `could not read the workspaces: ${lazy.SvalLog.errorName(err)}`
    );
  }
  if (win.closed) {
    return;
  }
  const choice = found?.choices[0];
  group.hidden = !choice;
  if (!choice) {
    return;
  }
  const main = doc.getElementById("sval-peek-open-main");
  const title = workspaceTitle(choice.name);
  main.dataset.workspace = choice.id;
  // The words shown are shorter than the button's name, which keeps the
  // whole sentence (`openLabel`).
  main.setAttribute("aria-label", text("peek-open-in", { workspace: title }));
  main.textContent = "";
  main.append(
    tile(doc, choice),
    openLabel(doc, "peek-open-label", choice.name)
  );
  if (choice.isolated) {
    main.append(htmlElement(doc, "span", { className: "sval-peek-isolated" }));
  }
  lazy.describeOpenKey(main, text("peek-open-in", { workspace: title }));
  doc.getElementById("sval-peek-open-more").hidden = found.choices.length < 2;
}

/**
 * Fills and opens the menu of the other workspaces.
 *
 * @param {Window} win A Peek.
 * @returns {Promise<void>}
 */
async function openWorkspaceMenu(win) {
  const doc = win.document;
  const { menu } = peekPopovers.get(win);
  const panel = menu.popup;
  const anchor = doc.getElementById("sval-peek-open");
  const found = await destinations(dockedOf(win));
  if (win.closed || !found) {
    return;
  }
  const list = panel.querySelector(".sval-peek-menu-list");
  list.textContent = "";
  const open = (choice, newWindow) => {
    panel.hidePopup();
    openInWorkspace(win, choice.id, { newWindow }).catch(err =>
      lazy.SvalLog.error(
        `could not open the page in a workspace: ${lazy.SvalLog.errorName(err)}`
      )
    );
  };
  for (const choice of found.choices.slice(1)) {
    const item = htmlElement(doc, "div", {
      className: "sval-peek-menu-item",
    });
    const row = htmlElement(doc, "button", {
      className: "sval-peek-menu-row",
    });
    row.type = "button";
    if (choice.isolated) {
      row.title = text("peek-isolated-tooltip");
    }
    const words = htmlElement(doc, "span", {
      className: "sval-peek-menu-text",
    });
    const label = htmlElement(doc, "span", {
      className: "sval-peek-menu-label",
    });
    label.textContent = text("peek-open-in", {
      workspace: workspaceTitle(choice.name),
    });
    words.append(label);
    if (choice.isolated) {
      const hint = htmlElement(doc, "span", {
        className: "sval-peek-menu-hint",
      });
      hint.textContent = text("peek-isolated-hint");
      words.append(hint);
    }
    row.append(tile(doc, choice), words);
    if (choice.isolated) {
      row.append(htmlElement(doc, "span", { className: "sval-peek-isolated" }));
    }
    row.addEventListener("click", event => open(choice, event.shiftKey));
    const inWindow = htmlElement(doc, "button", {
      className: "sval-peek-menu-window",
    });
    inWindow.type = "button";
    // The row's Shift-click does the same.
    inWindow.title = text("peek-open-new-window", {
      click: lazy.clickText("shift"),
    });
    inWindow.setAttribute(
      "aria-label",
      text("peek-open-in-new-window", {
        workspace: workspaceTitle(choice.name),
      })
    );
    inWindow.addEventListener("click", () => open(choice, true));
    item.append(row, inWindow);
    list.append(item);
  }
  menu.openFrom(anchor, "bottomright topright", {
    focus: true,
    button: doc.getElementById("sval-peek-open-more"),
  });
}

/**
 * When a Peek was last used, as its switcher row says it.
 *
 * @param {number} ms Milliseconds since the epoch.
 * @param {number} now
 * @returns {string}
 */
export function lastUsedText(ms, now) {
  const minutes = Math.floor((now - ms) / 60000);
  if (minutes < 1) {
    return text("peek-last-used-now");
  }
  const format = new Services.intl.RelativeTimeFormat(undefined, {
    style: "short",
  });
  if (minutes < 60) {
    return format.format(-minutes, "minute");
  }
  const hours = Math.floor(minutes / 60);
  if (hours < 24) {
    return format.format(-hours, "hour");
  }
  return format.format(-Math.floor(hours / 24), "day");
}

/**
 * Fills and opens the switcher: every Peek, in the order they
 * opened, which is the order they cascade in. A row keeps its place while
 * the user moves between them, so the list never reorders under the
 * pointer.
 *
 * @param {Window} win The Peek whose tag was pressed.
 * @param {object} [options]
 * @param {boolean} [options.byKey] Whether a key pressed the tag.
 */
function openSwitcher(win, { byKey = false } = {}) {
  const doc = win.document;
  const { switcher } = peekPopovers.get(win);
  const panel = switcher.popup;

  const now = SvalPeek._now();
  const all = peersOf(win);
  const count = panel.querySelector(".sval-peek-switcher-count");
  count.textContent = String(all.length);
  const list = panel.querySelector(".sval-peek-switcher-list");
  list.textContent = "";
  for (const other of all) {
    const tab = lazy.SvalTabBrowser.of(other).selectedTab;
    const row = htmlElement(doc, "div", {
      className: "sval-peek-switcher-row",
    });
    row.setAttribute("role", "listitem");
    row.toggleAttribute("current", other === win);
    const go = htmlElement(doc, "button", {
      className: "sval-peek-switcher-go",
    });
    go.type = "button";
    if (other === win) {
      go.setAttribute("aria-current", "true");
    }
    const icon = htmlElement(doc, "img", {
      className: "sval-peek-switcher-icon",
    });
    icon.alt = "";
    icon.src =
      lazy.SvalTabBrowser.of(other).getIcon(tab) ||
      "chrome://global/skin/icons/defaultFavicon.svg";
    const words = htmlElement(doc, "span", {
      className: "sval-peek-menu-text",
    });
    const title = htmlElement(doc, "span", {
      className: "sval-peek-menu-label",
    });
    title.textContent = tab.label;
    const sub = htmlElement(doc, "span", { className: "sval-peek-menu-hint" });
    const domain =
      lazy.displayDomain(tab.linkedBrowser.currentURI) ||
      tab.linkedBrowser.currentURI.spec;
    sub.textContent = text("peek-switcher-detail", {
      site: domain,
      when: lastUsedText(
        other === win ? now : (lastFocused.get(other) ?? now),
        now
      ),
    });
    words.append(title, sub);
    go.append(icon, words);
    go.addEventListener("click", () => {
      panel.hidePopup();
      other.focus();
    });
    const close = htmlElement(doc, "button", {
      className: "sval-peek-switcher-close",
    });
    close.type = "button";
    close.title = text("peek-switcher-close");
    close.setAttribute(
      "aria-label",
      text("peek-switcher-close-named", { title: tab.label })
    );
    close.addEventListener("click", () => {
      other.close();
      row.remove();
      const left = list.children.length;
      count.textContent = String(left);
      // One left is this window alone, with nothing to switch to.
      if (other === win || left < 2) {
        panel.hidePopup();
      }
    });
    row.append(go, close);
    list.append(row);
  }
  // Opened from the keyboard, focus goes to the first row, as a menu's does;
  // a click leaves it where it was.
  switcher.openFrom(doc.getElementById("sval-peek-tag"), "bottomleft topleft", {
    focus: byKey,
  });
}

/**
 * Draws every Peek's tag with the count of the Peeks it lists
 * ({@link peersOf}), which changes as one opens or closes. A private Peek's
 * tag says so in place of "Peek".
 */
function renderTags() {
  const minutes = Services.prefs.getIntPref(IDLE_PREF, 360);
  const idle = minutes ? "-idle" : "";
  const time = minutes ? idleText(minutes) : "";
  for (const win of openPeeks()) {
    const tag = win.document.getElementById("sval-peek-tag");
    if (!tag) {
      continue;
    }
    const isPrivate = sessionOf(win) !== null;
    const count = peersOf(win).length;
    tag.toggleAttribute("private", isPrivate);
    tag.querySelector(".sval-peek-word").textContent = text(
      isPrivate ? "peek-tag-private" : "peek-tag"
    );
    tag.querySelector(".sval-peek-count").textContent = String(count);
    const several = count > 1;
    tag.toggleAttribute("several", several);
    tag.setAttribute("aria-disabled", String(!several));
    tag.tabIndex = several ? 0 : -1;
    tag.title = text(
      isPrivate ? `peek-tag-private-tooltip${idle}` : `peek-tag-tooltip${idle}`,
      { time }
    );
  }
}

/**
 * Archives `win` once it has gone the idle time without focus, checking
 * again when the time is up (archive controls spec §7). A window that has
 * focus is not idle. A timer may not count a computer's sleep, so each wake
 * checks again too ({@link SvalPeek.init}).
 *
 * @param {Window} win A Peek.
 * @returns {Promise<void>|undefined} while a Peek past its idle time is
 *   being archived, settled once it is or once it is kept.
 */
function checkIdle(win) {
  win.clearTimeout(idleTimers.get(win));
  idleTimers.delete(win);
  const minutes = Services.prefs.getIntPref(IDLE_PREF, 360);
  const since = lastFocused.get(win);
  if (win.closed || archiving.has(win) || !minutes || since === undefined) {
    return undefined;
  }
  const left = since + minutes * 60000 - SvalPeek._now();
  if (left > 0) {
    checkAgainIn(win, left);
    return undefined;
  }
  const tab = lazy.SvalTabBrowser.of(win).selectedTab;
  // A private Peek keeps nothing, and a Peek that never loaded a page has
  // nothing to keep.
  if (
    sessionOf(win) !== null ||
    !tab?.linkedBrowser ||
    win.isBlankPageURL(tab.linkedBrowser.currentURI.spec)
  ) {
    win.close();
    return undefined;
  }
  archiving.add(win);
  return archiveIdle(win, tab, minutes)
    .catch(err => {
      lazy.SvalLog.warn(
        `an idle Peek was not archived: ${lazy.SvalLog.errorName(err)}`
      );
      return minutes * 60000;
    })
    .then(again => {
      if (again !== null) {
        archiving.delete(win);
        checkAgainIn(win, again);
      }
    });
}

/**
 * Checks `win` again after `ms`.
 *
 * @param {Window} win A Peek.
 * @param {number} ms
 */
function checkAgainIn(win, ms) {
  if (win.closed) {
    return;
  }
  // `setTimeout` holds at most a signed 32-bit delay.
  idleTimers.set(
    win,
    win.setTimeout(() => checkIdle(win), Math.min(ms, 2 ** 31 - 1))
  );
}

/**
 * Writes idle `win`'s page to the Archive, then closes it once the write has
 * landed. A page in use, as a tab's would keep it in its workspace
 * (`SvalArchive.pageInUse`), keeps the Peek open until its next idle time.
 *
 * @param {Window} win A Peek past its idle time.
 * @param {object} tab Its tab.
 * @param {number} minutes The idle time.
 * @returns {Promise<?number>} null once the Peek is archived, else the
 *   milliseconds until it is checked again: at once when the user came back
 *   to it while its page was asked.
 */
async function archiveIdle(win, tab, minutes) {
  if (await lazy.pageInUse(win, tab)) {
    return minutes * 60000;
  }
  const since = lastFocused.get(win);
  if (
    win.closed ||
    since === undefined ||
    since + minutes * 60000 > SvalPeek._now()
  ) {
    return 0;
  }
  const archive = lazy.SvalArchive.instance;
  if (!archive?.ready) {
    throw Object.assign(new Error("sval: the Archive is not loaded"), {
      name: "ArchiveNotReady",
    });
  }
  const browser = tab.linkedBrowser;
  await archive.archivePeek({
    title: tab.label,
    url: browser.currentURI.spec,
    icon: lazy.SvalTabBrowser.of(win).getIcon(tab) ?? null,
    jar:
      lazy.SvalWorkspaceJar.identityOf(tab.userContextId)?.workspaceId ?? null,
  });
  win.close();
  return null;
}

function checkAllIdle() {
  for (const win of openPeeks()) {
    checkIdle(win);
  }
}

/**
 * Builds the Peek's own parts of the header: the Peek tag before
 * the address bar, the open button after it, and their popups.
 *
 * @param {Window} win A Peek.
 */
function buildHeader(win) {
  const doc = win.document;
  // The tag stands before the row's pill and the open button ends the
  // row. A Peek builds them before its toolbar is built, so they wait in
  // the toolbar's parts, which it places them from (`SvalToolbar`).
  const parts = doc.getElementById("sval-toolbar-parts");

  const tag = htmlElement(doc, "button", { id: "sval-peek-tag" });
  tag.type = "button";
  tag.setAttribute("aria-haspopup", "dialog");
  const icon = htmlElement(doc, "img", { className: "sval-peek-app-icon" });
  icon.alt = "";
  icon.src = APP_ICON;
  const word = htmlElement(doc, "span", { className: "sval-peek-word" });
  const count = htmlElement(doc, "span", { className: "sval-peek-count" });
  const chevron = htmlElement(doc, "span", { className: "sval-peek-chevron" });
  tag.append(icon, word, count, chevron);
  tag.addEventListener("click", event => {
    if (tag.hasAttribute("several")) {
      openSwitcher(win, {
        byKey: event.inputSource === win.MouseEvent.MOZ_SOURCE_KEYBOARD,
      });
    }
  });
  parts.append(tag);

  const group = htmlElement(doc, "div", { id: "sval-peek-open" });
  group.hidden = true;
  const main = htmlElement(doc, "button", { id: "sval-peek-open-main" });
  main.type = "button";
  main.addEventListener("click", event =>
    openInWorkspace(win, main.dataset.workspace, {
      newWindow: event.shiftKey,
    }).catch(err =>
      lazy.SvalLog.error(
        `could not open the page in a workspace: ${lazy.SvalLog.errorName(err)}`
      )
    )
  );
  const divider = htmlElement(doc, "span", {
    className: "sval-peek-open-divider",
  });
  const more = htmlElement(doc, "button", { id: "sval-peek-open-more" });
  more.type = "button";
  more.setAttribute("aria-haspopup", "menu");
  more.addEventListener("click", () =>
    openWorkspaceMenu(win).catch(err =>
      lazy.SvalLog.warn(
        `could not list the workspaces: ${lazy.SvalLog.errorName(err)}`
      )
    )
  );
  group.append(main, divider, more);
  parts.append(group);

  const menu = lazy.SvalPopover.create(doc, {
    name: "sval-peek-menu",
    className: "sval-peek-popup",
    label: text("peek-open-elsewhere"),
  });
  menu.popup.append(
    htmlElement(doc, "div", { className: "sval-peek-menu-list" })
  );
  peekPopovers.set(win, { menu });

  // A panel lays its content out in a row unless it is vertical.
  const switcherHandle = lazy.SvalPopover.create(doc, {
    name: "sval-peek-switcher",
    className: "sval-peek-popup",
    label: text("peek-switcher-label"),
    attributes: { orient: "vertical" },
  });
  peekPopovers.get(win).switcher = switcherHandle;
  const switcher = switcherHandle.popup;
  const header = htmlElement(doc, "div", {
    className: "sval-peek-switcher-header",
  });
  const heading = htmlElement(doc, "span", {
    className: "sval-peek-switcher-heading",
  });
  header.append(
    heading,
    htmlElement(doc, "span", { className: "sval-peek-switcher-count" })
  );
  const rows = htmlElement(doc, "div", {
    className: "sval-peek-switcher-list",
  });
  rows.setAttribute("role", "list");
  const closeAll = htmlElement(doc, "button", {
    className: "sval-peek-switcher-close-all",
  });
  closeAll.type = "button";
  closeAll.addEventListener("click", () => {
    switcher.hidePopup();
    for (const peer of peersOf(win)) {
      peer.close();
    }
  });
  const footer = htmlElement(doc, "div", {
    className: "sval-peek-switcher-footer",
  });
  footer.append(closeAll);
  switcher.append(header, rows, footer);

  const label = () => {
    word.textContent = text(
      sessionOf(win) !== null ? "peek-tag-private" : "peek-tag"
    );
    more.setAttribute("aria-label", text("peek-open-elsewhere"));
    menu.popup.setAttribute("aria-label", text("peek-open-elsewhere"));
    switcher.setAttribute("aria-label", text("peek-switcher-label"));
    heading.textContent = text("peek-switcher-label");
    closeAll.textContent = text("peek-switcher-close-all");
  };
  label();
  onLanguageChange(win, () => {
    label();
    renderTags();
    renderOpenButton(win);
  });
}

let initialized = false;

export const SvalPeek = {
  ENABLED_PREF,
  IDLE_PREF,
  WARN_RELOAD_PREF,
  IDLE_CHOICES,
  isPeek,
  destinationChoices,
  openInFirstWorkspace,
  showWorkspace,

  /**
   * @param {Window} win A Peek.
   * @returns {{menu: object, switcher: object}|undefined} its "Open in
   *   another Workspace" menu and its Peeks switcher, as
   *   `SvalPopover.create` gave them.
   */
  popoversOf(win) {
    return peekPopovers.get(win);
  },

  /**
   * The clock a Peek's idle time is timed by, which a test of a computer's sleep
   * moves.
   *
   * @returns {number}
   */
  _now() {
    return Date.now();
  },

  /**
   * Checks `win`'s idle time as a wake does, for a test that waits for what
   * the check decided.
   *
   * @param {Window} win A Peek.
   * @returns {Promise<void>|undefined} as `checkIdle` answers.
   */
  _checkIdle(win) {
    return checkIdle(win);
  },

  /**
   * Where a Peek may open, for a test of one opened before Sval has a
   * window.
   *
   * @param {Window|null} near
   * @returns {{left: number, top: number, width: number, height: number}}
   */
  _availableArea(near) {
    return availableArea(near);
  },

  /**
   * Once a session: re-checks every Peek's idle time when the
   * computer wakes or the setting changes.
   */
  init() {
    if (initialized) {
      return;
    }
    initialized = true;
    Services.obs.addObserver(checkAllIdle, "wake_notification");
    // "domwindowclosed" comes as the window is unregistered, before its
    // widget hides (`AppWindow::Destroy`), while it is still the key window.
    Services.obs.addObserver(win => {
      const at = opened.indexOf(win);
      if (at >= 0) {
        opened.splice(at, 1);
        renderTags();
      }
      if (!isPeek(win)) {
        return;
      }
      // Nothing about a private Peek is kept, its place included.
      if (sessionOf(win) === null) {
        rememberPlace(win);
      }
      if (Services.focus.activeWindow === win) {
        lazy.SvalMacWindowOrder.passActivationBehind();
      }
    }, "domwindowclosed");
    Services.prefs.addObserver(IDLE_PREF, () => {
      renderTags();
      checkAllIdle();
    });
    // What clearing history removes from the closed tabs
    // (`SvalSessionStore`'s purge).
    Services.obs.addObserver(
      () => filterClosedPages(() => false),
      "browser:purge-session-history"
    );
    Services.obs.addObserver((subject, topic, domain) => {
      filterClosedPages(
        ({ state }) =>
          !state.entries.some(entry => {
            try {
              return Services.eTLD.hasRootDomain(
                Services.io.newURI(entry.url).host,
                domain
              );
            } catch {
              return false;
            }
          })
      );
    }, "browser:purge-session-history-for-domain");
    Services.obs.addObserver((subject, topic, data) => {
      let userContextId = 0;
      try {
        userContextId = JSON.parse(data).userContextId ?? 0;
      } catch {}
      if (userContextId) {
        filterClosedPages(({ state }) => state.userContextId !== userContextId);
      }
    }, "clear-origin-attributes-data");
  },

  /**
   * Reopen Closed Tab in a Peek: the Peek the user closed
   * last opens again, with its page's history, in its jar.
   *
   * @param {Window} win The window the key was pressed in.
   * @returns {boolean} Whether a Peek reopened, false for a window
   *   of another kind or with none closed.
   */
  reopenClosed(win) {
    if (!isPeek(win)) {
      return false;
    }
    const session = sessionOf(win);
    const at = closedPages.findLastIndex(closed => closed.session === session);
    if (at < 0) {
      return false;
    }
    const [{ state, workspace, homeJar }] = closedPages.splice(at, 1);
    const reopened = openPeek({
      triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
      userContextId: state.userContextId ?? 0,
      fromExternal: false,
      session,
      workspace,
      homeJar,
    });
    reopening.set(reopened, state);
    return true;
  },

  /**
   * Opens a page from another app in a Peek of its own, or an archived
   * Peek's page (`SvalArchive.restore`).
   *
   * @param {nsIURI} uri
   * @param {object} [options]
   * @param {nsIPrincipal} [options.triggeringPrincipal]
   * @param {number} [options.userContextId] The jar it loads in, the shared
   *   one unless given.
   * @param {boolean} [options.fromExternal] Whether the page is a link from
   *   another app.
   * @param {object} [options.place] Where it opens (`dropPlace`), for a
   *   page dropped outside every window.
   * @returns {Window}
   */
  open(
    uri,
    { triggeringPrincipal, userContextId, fromExternal, place = null } = {}
  ) {
    this.init();
    return openPeek({
      uri,
      triggeringPrincipal,
      userContextId,
      fromExternal,
      place,
    });
  },

  /**
   * The first of `workspaceIds` that is still a destination
   * ({@link destinationChoices}), as {@link SvalPeek.openDocked} picks it.
   *
   * @param {string[]} workspaceIds
   * @returns {Promise<?string>} its id, or null with none of them one.
   */
  async firstDestination(workspaceIds) {
    if (!workspaceIds.length) {
      return null;
    }
    const id = (await destinations(workspaceIds))?.choices[0]?.id;
    return workspaceIds.includes(id) ? id : null;
  },

  /**
   * Opens a page from another app in a Peek docked in the first of
   * `workspaceIds` that is still a destination ({@link destinationChoices}):
   * its page is in that workspace's jar, so it is signed in as the
   * workspace and opens there with no reload, and the open button offers
   * that workspace first. With none of them a destination, or none given,
   * it is an ordinary Peek ({@link SvalPeek.open}), opened without waiting
   * for the tree.
   *
   * @param {nsIURI} uri
   * @param {string[]} workspaceIds The matching rules' workspaces, in the
   *   order to try them (`SvalLinkRules.rulesFor`).
   * @returns {Promise<Window>}
   */
  async openDocked(uri, workspaceIds) {
    this.init();
    const found = workspaceIds.length ? await destinations(workspaceIds) : null;
    const choice = found?.choices[0];
    if (!choice || !workspaceIds.includes(choice.id)) {
      return openPeek({ uri });
    }
    return openPeek({
      uri,
      userContextId: lazy.SvalWorkspaceJar.userContextIdFor(
        found.nodes,
        choice.id
      ),
      workspace: choice.id,
    });
  },

  /**
   * The available area of the screen under `x`, `y`, in `win`'s screen
   * pixels, where a Peek for a tab let go there opens.
   *
   * @param {Window} win
   * @param {number} x
   * @param {number} y
   * @returns {{left: number, top: number, width: number, height: number}}
   */
  screenArea(win, x, y) {
    return areaAt(win, x, y);
  },

  /**
   * Where a Peek for a tab let go at `x`, `y` opens (`SvalTabDragOut`): at
   * a Peek's size, held at the pointer by its top edge's middle.
   *
   * @param {Window} win The window the tab leaves.
   * @param {number} x The pointer, in `win`'s screen pixels.
   * @param {number} y
   * @returns {{left: number, top: number, width: number, height: number}}
   *   the inside of the window, in `win`'s screen pixels.
   */
  dropPlace(win, x, y) {
    const area = areaAt(win, x, y);
    return dropPlace(area, nextPlace(area, null, rememberedPlace()), { x, y });
  },

  /**
   * Moves `tab`, already out of the tree, into a Peek of its own at
   * `place`, as {@link dropPlace} gives it. The page moves as it is, in its
   * jar, so it stays signed in. A private window's tab goes to a private
   * Peek in that window's session.
   *
   * @param {Element} tab A tab of `win`.
   * @param {Window} win The window it leaves.
   * @param {object} place
   * @returns {Window}
   */
  openTab(tab, win, place) {
    this.init();
    return openPeek({
      tab,
      homeJar: lazy.SvalTabBrowser.of(win).defaultUserContextId ?? null,
      session: lazy.PrivateBrowsingUtils.isWindowPrivate(win)
        ? lazy.SvalTabBrowser.of(win).defaultUserContextId
        : null,
      place,
    });
  },

  /**
   * A copy of `tab` in a Peek of its own, with its history, `delta` steps
   * from where the tab is: Shift-click on Back, Forward or an entry of
   * their menus (`duplicateTabIn`). A Peek is in no Workspace, so the copy
   * stays out of the tree. It is signed in as the tab: in its jar, or a
   * copy of an isolated tab's own, as a copy made in a window with no tab
   * observer takes (`SvalTabBrowser.duplicateTab`). A private window's
   * copy goes to a private Peek in that window's session.
   *
   * @param {Element} tab
   * @param {Window} win The window `tab` is in.
   * @param {number} [delta]
   * @returns {Promise<Window|null>} the Peek, or null when `win` closed
   *   while the tab's history was read.
   */
  async openCopy(tab, win, delta = 0) {
    this.init();
    const state = await lazy.SvalSessionStore.copyStateOf(tab, delta);
    if (win.closed) {
      return null;
    }
    const from = state.userContextId || 0;
    state.userContextId =
      lazy.SvalIsolatedTabs.jarForCopy(from, crypto.randomUUID()) ?? from;
    const peek = openPeek({
      triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
      userContextId: state.userContextId,
      fromExternal: false,
      session: lazy.PrivateBrowsingUtils.isWindowPrivate(win)
        ? lazy.SvalTabBrowser.of(win).defaultUserContextId
        : null,
    });
    reopening.set(peek, state);
    return peek;
  },

  /**
   * New Peek: an empty Peek on the page a new tab opens, whose
   * address bar Firefox focuses for it (`gBrowserInit._setInitialFocus`),
   * in the jar of `win`, the window it was asked for in. That is the jar
   * new tabs there take (`gBrowser.defaultUserContextId`): the workspace's,
   * or a Peek's own. Asked for in a private window, a private Peek or
   * another window of a private session, it is a private Peek in that
   * session, whose jar is the session.
   *
   * @param {Window} win A browser window.
   * @returns {Window}
   */
  openEmpty(win) {
    this.init();
    const shared = Services.scriptSecurityManager.DEFAULT_USER_CONTEXT_ID;
    const jar = lazy.SvalTabBrowser.of(win).defaultUserContextId ?? shared;
    return openPeek({
      uri: Services.io.newURI(win.BROWSER_NEW_TAB_URL),
      triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
      userContextId: jar,
      fromExternal: false,
      session: lazy.PrivateBrowsingUtils.isWindowPrivate(win) ? jar : null,
    });
  },

  /**
   * A page opened with Shift, from a link, a page's menu, a list of pages or
   * the Home button, in a Peek of its own (`BrowserUtils.whereToOpenLink`):
   * a new window would show whatever workspace it took, with that
   * workspace's sign-ins. It loads as `openLinkIn` loads a page in a new
   * window, in the jar a new tab opened from the same place takes: the
   * page's, or the jar of the window it was opened from, for a page of an
   * isolated tab ({@link SvalIsolatedTabs.jarOfNewTab}) or for one opened
   * from no page. So a Peek from an isolated workspace is signed in as that
   * workspace, and one from a private window is a private Peek in that
   * window's session.
   *
   * A link in a page of a window showing an agent's workspace stays in that
   * workspace, as a new tab there, as `SvalAgentRouting.routeLinkOpen` keeps
   * a link in an agent's tab: a Peek is in no workspace. A page the user
   * opens there from Sval's own controls, such as Home or History, is the
   * user's, and opens in a Peek in the shared jar, never the agent's.
   *
   * A private page whose private window has closed, as a popup's can, opens
   * in a new private window, as Firefox opens it: a private Peek opens its
   * page into its window alone, and has none.
   *
   * @param {Window} from The window it was opened from, or a page of
   *   Sval's inside one, such as the History sidebar's.
   * @param {string} url
   * @param {object} params `openLinkIn`'s.
   * @returns {Window|null} the Peek, or null for a page opened as a tab.
   */
  openLink(from, url, params) {
    this.init();
    if (!params.triggeringPrincipal) {
      throw new Error("Must load with a triggering Principal");
    }
    const win = from.browsingContext?.topChromeWindow ?? from;
    const openerWin = params.openerBrowser?.documentGlobal;
    if (openerWin && showsAgent(openerWin)) {
      lazy.URILoadingHelper.openLinkIn(openerWin, url, "tab", params);
      return null;
    }
    const shared = Services.scriptSecurityManager.DEFAULT_USER_CONTEXT_ID;
    const own =
      lazy.SvalTabBrowser.of(win) && !showsAgent(win)
        ? (lazy.SvalTabBrowser.of(win).defaultUserContextId ?? shared)
        : shared;
    const pages = showsAgent(win) ? shared : (params.userContextId ?? own);
    const jar = lazy.SvalIsolatedTabs.onIsland(pages) ? own : pages;
    const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
    if (isPrivate && !sessionHost(jar)) {
      lazy.URILoadingHelper.openLinkIn(win, url, "window", params);
      return null;
    }
    const inJar = principal =>
      principal?.isContentPrincipal
        ? Services.scriptSecurityManager.principalWithOA(principal, {
            userContextId: jar,
            privateBrowsingId: isPrivate ? 1 : 0,
            firstPartyDomain: principal.originAttributes.firstPartyDomain,
          })
        : principal;
    const peek = openPeek({
      url,
      triggeringPrincipal: inJar(params.triggeringPrincipal),
      userContextId: jar,
      fromExternal: false,
      session: isPrivate ? jar : null,
      load: {
        ...params,
        originPrincipal: inJar(params.originPrincipal),
        originStoragePrincipal: inJar(params.originStoragePrincipal),
      },
    });
    const { resolveOnContentBrowserCreated, frameID } = params;
    // A link in a page names its frame, which an extension hears of as
    // `webNavigation.onCreatedNavigationTarget`, as `openInWindow` tells it.
    const source =
      frameID != undefined && lazy.SvalTabBrowser.of(win)?.selectedBrowser;
    if (resolveOnContentBrowserCreated || source) {
      const started = subject => {
        if (subject === peek) {
          Services.obs.removeObserver(
            started,
            "browser-delayed-startup-finished"
          );
          const browser = lazy.SvalTabBrowser.of(peek).selectedBrowser;
          resolveOnContentBrowserCreated?.(browser);
          if (source) {
            Services.obs.notifyObservers(
              {
                wrappedJSObject: {
                  url,
                  createdTabBrowser: browser,
                  sourceTabBrowser: source,
                  sourceFrameID: frameID,
                },
              },
              "webNavigation-createdNavigationTarget"
            );
          }
        }
      };
      Services.obs.addObserver(started, "browser-delayed-startup-finished");
    }
    return peek;
  },

  /**
   * A Peek whose first load became `download` closes, and the
   * window the Downloads panel announces it in (`windowToTell`) comes to the
   * front, opened if there is none. Firefox opens the panel only in the
   * active window (`DownloadsDataCtor._notifyDownloadEvent`), so the
   * announcement waits until that window is active, or gone. A private
   * Peek's download is announced in the private window the Peek was opened
   * from, and the Peek stays when that window has closed.
   *
   * @param {Window} win A Peek.
   * @param {object} download
   * @returns {Promise<void>}
   */
  async handOver(win, download) {
    const isPrivate = sessionOf(win) !== null;
    if (isPrivate && !hostOf(win)) {
      return;
    }
    // Handed off first, so `windowToTell` passes over this Peek.
    handedOff.add(win);
    const target = isPrivate
      ? hostOf(win)
      : (lazy.SvalDownloadWorkspaces.windowToTell(download, false) ??
        (await openNormalWindow()));
    target.focus();
    lazy.SvalMacWindowOrder.bringForward(target);
    win.close();
    if (Services.focus.activeWindow === target) {
      return;
    }
    await new Promise(resolve => {
      target.addEventListener("activate", resolve, { once: true });
      target.addEventListener("unload", resolve, { once: true });
    });
  },

  /**
   * @param {Window} win A Peek.
   * @returns {boolean} Whether `win` is closing because its page went on to
   *   a workspace or a download.
   */
  isHandedOff(win) {
    return handedOff.has(win);
  },

  /**
   * @returns {Window|null} the user's frontmost ordinary window, null when
   *   none is open.
   */
  openOrdinaryWindow() {
    return normalWindows()[0] ?? null;
  },

  /**
   * The window `openPreferences` opens Settings in: the user's frontmost
   * window, when it is a private one or shows one of their own workspaces,
   * or an agent's they have taken control of. An agent's window in its control holds the
   * user's input under its overlay (`SvalAgentMarking`). With none open,
   * Firefox opens Settings in a new window.
   *
   * Giving the workspace back closes Settings there (`SvalAgentMarking`).
   *
   * @returns {Window|null}
   */
  settingsWindow() {
    const normal = normalWindows();
    return (
      lazy.BrowserWindowTracker.getOrderedWindows().find(win => {
        if (win.SvalPanel?.isPrivate) {
          return !win.closed && win.toolbar.visible && !isPeek(win);
        }
        if (!normal.includes(win)) {
          return false;
        }
        const id = lazy.SvalWindowWorkspace.of(win).id;
        return (
          lazy.model.agentLabelOf(win.SvalPanel.nodes, id) === null ||
          lazy.isWorkspaceHeld(id)
        );
      }) ?? null
    );
  },

  /**
   * The user's frontmost ordinary window, or a new one when none is open,
   * brought to the front.
   *
   * @returns {Promise<Window>}
   */
  async ordinaryWindow() {
    const target = this.openOrdinaryWindow() ?? (await openNormalWindow());
    target.focus();
    lazy.SvalMacWindowOrder.bringForward(target);
    return target;
  },

  /**
   * The window a Peek's Launcher reads tabs from and opens Sval's own pages
   * in: the user's frontmost ordinary window for a normal Peek, and for a
   * private Peek the private window it was opened from, whose session is all
   * it knows.
   *
   * @param {Window} win A Peek.
   * @returns {Window|null} null when no such window is open.
   */
  homeOf(win) {
    return sessionOf(win) !== null ? hostOf(win) : this.openOrdinaryWindow();
  },

  /**
   * {@link SvalPeek.homeOf}, brought to the front. A normal Peek with no
   * ordinary window open gets a new one. A private Peek whose window has
   * closed is its own.
   *
   * @param {Window} win A Peek.
   * @returns {Promise<Window>}
   */
  async homeFor(win) {
    if (sessionOf(win) === null) {
      return this.ordinaryWindow();
    }
    const host = hostOf(win);
    if (!host) {
      return win;
    }
    host.focus();
    lazy.SvalMacWindowOrder.bringForward(host);
    return host;
  },

  /** Closes every Peek, with no question: each page is in history. */
  closeAll() {
    for (const win of openPeeks()) {
      win.close();
    }
  },

  /**
   * @returns {Window[]} the Peeks open, oldest first.
   */
  windows() {
    return openPeeks();
  },

  /**
   * Whether `win` is being opened as a Peek, from its arguments or as a
   * window a page opened with Shift ({@link pageWindowInfo}), which
   * `SvalWindow.mount` asks before the window's first layout.
   *
   * @param {Window} win A browser window.
   * @returns {boolean}
   */
  isOpening(win) {
    return !!asPeekOptions(win.arguments?.[1]) || !!pageWindowInfo(win);
  },

  /**
   * `browser-window-before-initial-xul-layout`, for a Peek in place
   * of the panel: its mark, its size and place, its stylesheet, its tab strip
   * hidden and its header. The size and place are the window's own, so none
   * is read from or written to the main window's in xulStore (`persist`).
   *
   * @param {Window} win A browser window {@link isOpening} answers yes for.
   */
  mount(win) {
    const root = win.document.documentElement;
    const options = asPeekOptions(win.arguments?.[1]) ?? adoptPageWindow(win);
    root.setAttribute(PEEK_ATTRIBUTE, "true");
    // Close is a Peek's one window button: opening the page in a Workspace
    // is the way to keep it. `sval-peek.css` hides the others where Sval
    // draws them, and macOS draws its own.
    root.setAttribute("closebuttononly", "true");
    root.removeAttribute("persist");
    root.removeAttribute("sizemode");
    for (const [key, attribute] of [
      ["left", "screenX"],
      ["top", "screenY"],
      ["width", "width"],
      ["height", "height"],
    ]) {
      const name = `${PEEK_ATTRIBUTE}.${key}`;
      if (options.hasKey(name)) {
        root.setAttribute(attribute, options.getPropertyAsInt32(name));
      }
    }
    win.windowUtils.loadSheetUsingURIString(
      STYLESHEET,
      win.windowUtils.AUTHOR_SHEET
    );
    buildHeader(win);
    win.addEventListener("command", event => onOpenKey(win, event), true);
    win.addEventListener("SSWindowClosing", () => keepClosedPage(win), {
      once: true,
    });
    if (AppConstants.platform === "macosx") {
      win.addEventListener("unload", () => quitAfterLastPeek(win), {
        once: true,
      });
    }
  },

  /**
   * `browser-window-load`, which `gBrowserInit.onLoad` runs as soon as the
   * session store tracks the window (`browser-window-before-show`): out of
   * every saved session from then on.
   *
   * @param {Window} win A Peek.
   */
  loadWindow(win) {
    lazy.SvalSessionStore.setCustomWindowValue(win, lazy.UNSAVED_KEY, "1");
  },

  /**
   * After the window's delayed startup: moved to the place it was asked to
   * open at, a second tab moved into a Peek of its own, and the idle
   * close and the header's state started.
   *
   * @param {Window} win A Peek.
   */
  startWindow(win) {
    const place = asked.get(win);
    if (place) {
      win.moveTo(place.left, place.top);
    }
    const state = reopening.get(win);
    if (state) {
      reopening.delete(win);
      lazy.SvalSessionStore.setTabState(
        lazy.SvalTabBrowser.of(win).selectedTab,
        state
      );
    }
    if (!opened.includes(win)) {
      opened.push(win);
    }
    // A tab opened here with no opener, by Cmd+T or the File menu, takes the
    // window's default jar (`workspace-jar-for-new-tabs.patch`), and goes on
    // to a Peek of its own in that jar: the page's, or for an isolated tab's
    // page the jar of the window it came from ({@link homeJars}). An
    // isolated tab's jar is never a Peek's default, so it stays that page's.
    const pageJar = lazy.SvalTabBrowser.of(win).selectedTab.userContextId;
    lazy.SvalTabBrowser.of(win).defaultUserContextId =
      lazy.SvalIsolatedTabs.onIsland(pageJar)
        ? (homeJars.get(win) ??
          Services.scriptSecurityManager.DEFAULT_USER_CONTEXT_ID)
        : pageJar;
    // The jar the window took: the session's it was opened into, or its own
    // where that session had ended (`SvalPrivateJars.jarForWindow`).
    if (sessions.has(win)) {
      sessions.set(win, lazy.SvalTabBrowser.of(win).defaultUserContextId);
    }
    const session = sessionOf(win);
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabOpen",
      event => {
        const tab = event.target;
        // After `addTab` has started its load: the move swaps the tab's
        // browser into the new window, load and all.
        Services.tm.dispatchToMainThread(() => {
          if (tab.closing || !tab.linkedBrowser || win.closed) {
            return;
          }
          // A workspace's tab, such as one Reopen Closed Tab brought back from
          // another window's list, goes back to an ordinary window, where its
          // node is watched.
          if (session === null && lazy.SvalTabs.nodeIdOf(tab)) {
            // A window showing an agent's Workspace is the agent's, never
            // where the user's tab goes back to.
            const home = normalWindows().find(
              each =>
                !each.SvalPanel.nodes?.[lazy.SvalWindowWorkspace.of(each).id]
                  ?.agent
            );
            if (home) {
              adoptInto(home, tab);
              home.focus();
              return;
            }
          }
          openPeek({
            tab,
            session,
            workspace: dockedIn.get(win),
            homeJar: homeJars.get(win) ?? null,
          });
        });
      }
    );
    win.addEventListener("activate", () => {
      lastFocused.delete(win);
      checkIdle(win);
      renderOpenButton(win);
    });
    win.addEventListener("deactivate", () => {
      lastFocused.set(win, this._now());
      checkIdle(win);
    });
    if (Services.focus.activeWindow !== win) {
      lastFocused.set(win, lastFocused.get(win) ?? this._now());
    } else {
      lastFocused.delete(win);
    }
    renderTags();
    checkIdle(win);
    renderOpenButton(win);
  },
};
