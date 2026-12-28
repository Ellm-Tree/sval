/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The pages of pins (pins spec §5).
 *
 * A pin's page is a real tab, marked (`SvalPinTab`) so no tree node
 * describes it and the tab observer leaves it alone, and hidden from
 * everything that walks a window's visible tabs (`gBrowser.hideTab`). A
 * hidden tab can still be the selected one, so selecting a pin is selecting
 * its tab and the content area, toolbar and history work on it as on any
 * tab.
 *
 * **A pin has one page per jar.** The page of a pin in a jar is the one
 * marked tab, in any window, with that pin's guid in that `userContextId`.
 * Every workspace that shares a jar shares the pin's page; an isolated
 * workspace or an isolated pin has a jar of its own, and so a page of its
 * own. The tabs are the only record of which pages exist: nothing here
 * keeps a list of them, so a page can't be left out of one. What a page
 * knows beyond its tab (its saved page, whether the user touched it, when
 * it went out of sight) is kept against the tab itself.
 *
 * A page is in the window that last selected its pin. Selecting the pin in
 * another window moves the page there with its state (`gBrowser.adoptTab`),
 * since a page is drawn in one window; a private window's pages never leave
 * it, because a private session's jar is its own. A window the page leaves
 * while on screen there keeps the pin selected in a stand-in
 * (`SvalPinTab.isStandIn`) showing the page's last frame, and takes the page
 * back as it comes to the front, as Zen's synced tabs do. A page selected by
 * anything outside the row while the window's workspace does not show it
 * takes the window to a workspace that does.
 *
 * - **Selecting** shows the pin's page, opening it at the saved address when
 *   there is none. It never navigates a page that is there.
 * - **Out of sight:** a page no window could show, because no window shows a
 *   workspace where its pin shows in its jar, stays loaded as a hidden
 *   workspace's tabs do (spec §10.7), until it has been out of sight for
 *   `hiddenWorkspaceUnloadMs()`: then it is discarded, keeping its place and
 *   its history. One Firefox will not discard (typed text, a call) or one
 *   playing sound stays loaded.
 * - **Put to Sleep** unloads the page and keeps its place, as it does a tab.
 * - **Closing** the page, or Firefox unloading it under memory pressure
 *   (`TabUnloader`), forgets it, so the next selection starts at the saved
 *   address. That is the only automatic reset (§3).
 * - **Another device** removing the pin, or the workspace whose jar the page
 *   is in, closes the page once it may go (`SvalTabObserver.mayLeave`). A
 *   page that stays becomes a tab of the workspace it was last looked at in.
 *
 * The saved page (§5) is where a fresh load of the saved address settles: the
 * page follows its own redirects until the user first touches it, which its
 * actor reports (`SvalPinParent`), or moves it with the browser's own
 * controls ({@link leftByBrowser}). Off the saved page is a page the user
 * has touched showing anything else.
 *
 * **Names and addresses are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

import { SvalTabBrowser } from "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs";
import { SvalFirefox } from "moz-src:///browser/components/sval/SvalFirefox.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { setTimeout, clearTimeout } from "resource://gre/modules/Timer.sys.mjs";
import {
  hiddenWorkspaceUnloadMs,
  PAGE_ANSWER_MS,
} from "moz-src:///browser/components/sval/SvalTabs.sys.mjs";
import {
  announcePinned,
  isPin,
  isPinPage,
  isStandIn,
  markPin,
  markStandIn,
  pinGuidOf,
  unmarkPin,
} from "moz-src:///browser/components/sval/SvalPinTab.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalPins: "moz-src:///browser/components/sval/SvalPins.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  isPuttingToSleep: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
});

/** window -> its `SvalPinPages`, which listens to its tabs. */
const byWindow = new Map();

/**
 * tab -> what its page knows beyond the tab: `{ url, name, savedPage,
 * touched, hiddenAt, asking, viewedIn }`, `viewedIn` being the workspace it
 * was last looked at in. Looked up by a tab already in hand, never
 * walked: the tabs are the record of which pages exist.
 */
const facts = new WeakMap();

/** How often the pages out of sight long enough are looked for. */
const IDLE_SWEEP_MS = 10 * 60 * 1000;

/** The next {@link sweep}, or null while no window has pins. */
let sweepTimer = null;

/** Whether a page is being unloaded here, which is no reset. */
let parking = false;

/**
 * Pages moving to another window: the `TabClose` `gBrowser.adoptTab` fires
 * in the window a page leaves is no close of the page.
 */
const moving = new WeakSet();

/** stand-in -> the object URL of the frame it shows. */
const frames = new WeakMap();

/** The element a stand-in draws its page's last frame in. */
const FRAME_CLASS = "sval-pin-stand-in";

const TAB_EVENTS = [
  "TabSelect",
  "TabClose",
  "TabAttrModified",
  "TabBrowserDiscarded",
];

/** What `TabAttrModified` names when only a tab's sound changed. */
const SOUND_ATTRIBUTES = new Set([
  "muted",
  "soundplaying",
  "soundplaying-scheduledremoval",
]);

/**
 * @param {Window} window
 * @returns {boolean}
 */
function isPrivate(window) {
  return lazy.PrivateBrowsingUtils.isWindowPrivate(window);
}

/**
 * The windows whose tabs can hold the page `window` asks for: `window`
 * alone when it is private, every other window with pins otherwise.
 *
 * @param {Window|null} window
 * @returns {Window[]}
 */
function windowsFor(window) {
  if (window && isPrivate(window)) {
    return window.closed ? [] : [window];
  }
  return [...byWindow.keys()].filter(win => !win.closed && !isPrivate(win));
}

/**
 * Every pin's page `window` can reach, in every window that can hold one.
 *
 * @param {Window|null} [window] null for every page of every window.
 * @returns {object[]} tabs.
 */
export function pinPages(window = null) {
  const wins = window
    ? windowsFor(window)
    : [...byWindow.keys()].filter(win => !win.closed);
  const tabs = [];
  for (const win of wins) {
    if (!SvalTabBrowser.of(win)) {
      continue;
    }
    for (const tab of SvalTabBrowser.of(win).tabs) {
      if (isPinPage(tab) && !tab.closing) {
        tabs.push(tab);
      }
    }
  }
  return tabs;
}

/**
 * The page's last frame, as an object URL of `tab`'s window, or "" when the
 * page gave none.
 *
 * @param {object} tab A pin's page on screen.
 * @returns {Promise<string>}
 */
async function frameOf(tab) {
  const win = tab.documentGlobal;
  try {
    const bitmap = await tab.linkedBrowser.drawSnapshot(
      0,
      0,
      0,
      0,
      win.devicePixelRatio || 1,
      "white",
      true
    );
    if (!bitmap) {
      return "";
    }
    const canvas = new win.OffscreenCanvas(bitmap.width, bitmap.height);
    canvas.getContext("2d").drawImage(bitmap, 0, 0);
    bitmap.close();
    const blob = await canvas.convertToBlob({ type: "image/png" });
    return win.URL.createObjectURL(blob);
  } catch (err) {
    SvalLog.warn(`a pin's page gave no frame: ${SvalLog.errorName(err)}`);
    return "";
  }
}

/**
 * Closes a stand-in, with the frame it showed.
 *
 * @param {object} tab
 */
function closeStandIn(tab) {
  const win = tab.documentGlobal;
  const frame = frames.get(tab);
  if (frame) {
    win.URL.revokeObjectURL(frame);
    frames.delete(tab);
  }
  if (!tab.closing && tab.isConnected) {
    SvalTabBrowser.of(win).removeTab(tab, {
      animate: false,
      skipSessionStore: true,
      closeWindowWithLastTab: false,
    });
  }
}

/**
 * Closes every stand-in of pin `guid`'s page in jar `jar`, in every window.
 *
 * @param {string} guid
 * @param {number} jar
 */
function closeStandInsOf(guid, jar) {
  for (const win of byWindow.keys()) {
    if (win.closed || !SvalTabBrowser.of(win)) {
      continue;
    }
    for (const tab of [...SvalTabBrowser.of(win).tabs]) {
      if (
        isStandIn(tab) &&
        pinGuidOf(tab) === guid &&
        tab.userContextId === jar
      ) {
        closeStandIn(tab);
      }
    }
  }
}

/**
 * The page of pin `guid` in jar `jar` that `window` can reach, or null.
 *
 * @param {Window} window
 * @param {string} guid
 * @param {number} jar A `userContextId`.
 * @returns {object|null} its tab.
 */
function find(window, guid, jar) {
  return (
    pinPages(window).find(
      tab => pinGuidOf(tab) === guid && tab.userContextId === jar
    ) ?? null
  );
}

/**
 * What `tab`'s page knows. A marked tab nothing has told about itself, as
 * one marked before this module loaded, starts as a page the user touched,
 * on the page it shows.
 *
 * @param {object} tab A pin's page.
 * @returns {object}
 */
function factsOf(tab) {
  let page = facts.get(tab);
  if (!page) {
    const spec = tab.linkedBrowser?.currentURI?.spec ?? null;
    page = {
      url: spec,
      name: "",
      savedPage: spec,
      touched: true,
      hiddenAt: null,
      asking: false,
      viewedIn: null,
    };
    facts.set(tab, page);
  }
  return page;
}

/**
 * Whether the user took a pin's page off its saved page with the browser's
 * own controls, which the page's actor never sees: Back and Forward, or an
 * address loaded in it, as by the address bar, Home and a Favorite. The
 * browser also starts the fresh load of the saved address, which is the
 * first to arrive. A page's own redirect is started by the page.
 *
 * @param {Element} browser
 * @param {nsIWebProgress} webProgress
 * @param {object} page As {@link factsOf} answers it.
 * @returns {boolean}
 */
function leftByBrowser(browser, webProgress, page) {
  const { loadType } = webProgress;
  if (loadType & Ci.nsIDocShell.LOAD_CMD_HISTORY) {
    return true;
  }
  if (!page.savedPage || !(loadType & Ci.nsIDocShell.LOAD_CMD_NORMAL)) {
    return false;
  }
  const history = browser.browsingContext?.sessionHistory;
  return (
    !!history?.count &&
    !!history.getEntryAtIndex(history.index)?.triggeringPrincipal
      ?.isSystemPrincipal
  );
}

/** Tells every window's row that what it draws of a page may have changed. */
function changed() {
  for (const pages of byWindow.values()) {
    pages.notify();
  }
}

/**
 * Whether some window shows a workspace where `tab`'s pin shows in `tab`'s
 * jar, so selecting the pin there would show this page.
 *
 * @param {object} tab A pin's page.
 * @returns {boolean}
 */
function inSight(tab) {
  const guid = pinGuidOf(tab);
  for (const pages of byWindow.values()) {
    if (pages.holds(guid, tab.userContextId)) {
      return true;
    }
  }
  return false;
}

/**
 * Notes when each page went out of sight, and that each in sight is not.
 *
 * @param {number} [now] Milliseconds since the epoch.
 */
function noteSight(now = SvalClock.now()) {
  for (const tab of pinPages()) {
    const page = factsOf(tab);
    if (tab.selected || inSight(tab)) {
      page.hiddenAt = null;
    } else {
      page.hiddenAt ??= now;
    }
  }
}

/**
 * Unloads the pages out of sight for `hiddenWorkspaceUnloadMs()` or more,
 * keeping where each was (§5, spec §10.7). A page Firefox will not unload,
 * one the user typed into, or one playing sound stays loaded.
 *
 * @param {number} [now] Milliseconds since the epoch.
 * @returns {Promise<void>}
 */
export async function sweep(now = SvalClock.now()) {
  noteSight(now);
  const unloadMs = hiddenWorkspaceUnloadMs();
  for (const tab of pinPages()) {
    const page = factsOf(tab);
    if (
      page.hiddenAt == null ||
      now - page.hiddenAt < unloadMs ||
      page.asking ||
      tab.closing ||
      tab.selected ||
      tab.soundPlaying ||
      SvalFirefox.isLazy(tab)
    ) {
      continue;
    }
    const win = tab.documentGlobal;
    if (
      tab.linkedBrowser?.isRemoteBrowser &&
      (!(await SvalFirefox.flushState(win, tab)) ||
        !(await SvalFirefox.pageAllowsUnload(tab, PAGE_ANSWER_MS)))
    ) {
      continue;
    }
    if (tab.closing || SvalFirefox.mustStayLoaded(tab)) {
      continue;
    }
    parking = true;
    try {
      SvalFirefox.discard(win, tab);
    } finally {
      parking = false;
    }
  }
}

function scheduleSweep() {
  sweepTimer = setTimeout(() => {
    sweep()
      .catch(err =>
        SvalLog.warn(`a pin's page was not unloaded: ${SvalLog.errorName(err)}`)
      )
      .finally(() => {
        if (sweepTimer !== null) {
          scheduleSweep();
        }
      });
  }, IDLE_SWEEP_MS);
}

/**
 * Closes `tab`'s page: the icon stays, and the next selection starts at the
 * saved address (§5). The page stays its pin's until its tab is gone, so a
 * page that will not close is still the one its pin selects.
 *
 * @param {object} tab
 * @param {object} [options]
 * @param {boolean} [options.asked] Whether the page already answered Leave,
 *   so it is not asked again.
 */
function closePage(tab, { asked = false } = {}) {
  if (!tab.closing) {
    SvalTabBrowser.of(tab.documentGlobal).removeTab(tab, {
      animate: false,
      skipSessionStore: true,
      closeWindowWithLastTab: false,
      skipPermitUnload: asked,
    });
  }
  changed();
}

/**
 * Closes a page nobody on this device asked to close. A page with a say in
 * it is asked first, since `removeTab` closes a tab whose page answers late.
 *
 * @param {object} tab
 * @param {() => boolean} stillGone Whether the page is still to close.
 */
function closeUnasked(tab, stillGone) {
  if (factsOf(tab).asking) {
    return;
  }
  if (!SvalFirefox.hasLeaveHandler(tab)) {
    closePage(tab);
    return;
  }
  askThenClose(tab, stillGone).catch(err =>
    SvalLog.warn(
      `asking a pin's page to leave failed: ${SvalLog.errorName(err)}`
    )
  );
}

/**
 * As {@link closeUnasked}, for a page to be asked. A page that stays becomes
 * a tab at the top of the workspace it was last looked at in, or of the one
 * its window shows when that one is gone, so it has a row. It keeps its page,
 * in the jar it is in (`SvalWorkspaceJar.giveWorkspaceJarToTab`). It stays
 * the pin's page when the pin is back by the time it answers.
 *
 * @param {object} tab
 * @param {() => boolean} stillGone
 */
async function askThenClose(tab, stillGone) {
  const pages = byWindow.get(tab.documentGlobal);
  const observer = pages?.observer;
  const page = factsOf(tab);
  if (!observer) {
    closePage(tab);
    return;
  }
  page.asking = true;
  try {
    const leave = await observer.mayLeave(tab);
    if (leave === null || tab.closing || !isPin(tab) || !stillGone()) {
      return;
    }
    if (leave) {
      closePage(tab, { asked: true });
      return;
    }
    const workspace =
      lazy.SvalWorkspaceJar.identityOf(tab.userContextId)?.workspaceId ??
      page.viewedIn;
    const released = pages.releaseTab(tab);
    // An isolated pin's page becomes an isolated tab, signed in.
    lazy.SvalWorkspaceJar.givePinJarToTab(released.userContextId);
    await observer.fileTab(released, { workspace });
  } finally {
    page.asking = false;
  }
}

/**
 * One window's view of the pin pages: it opens and selects the pages of
 * the pins its workspace shows, and listens to its own tabs.
 */
export class SvalPinPages {
  #window;
  #workspaceId;
  #jar;
  #pinOf;
  #onChange;
  #onViewed;
  #observer;
  #goTo;

  /** Every workspace the document holds, as {@link tidy} last had it. */
  #workspaces = new Set();

  #progress = {
    onLocationChange: (browser, webProgress) => {
      if (webProgress?.isTopLevel) {
        this.#moved(browser, webProgress);
      }
    },
  };

  /**
   * @param {Window} window A browser window.
   * @param {object} options
   * @param {() => string|null} options.workspaceId The workspace the window
   *   shows.
   * @param {(pin: object) => number} options.jar The `userContextId` a pin's
   *   page uses in the workspace the window shows.
   * @param {(guid: string) => object|null} options.pinOf The pin of that
   *   guid among those the window's workspace shows.
   * @param {Function} options.onChange Called whenever what the row draws of
   *   a page may have changed: selection, load, title, place, sound.
   * @param {Function} [options.onViewed] Called with `(workspaceId, guid)`
   *   whenever a pin's page is selected.
   * @param {() => object|null} options.observer The window's tab observer.
   * @param {(tab: object) => Promise<boolean>} [options.goTo] Goes to a pin's
   *   page in a workspace that shows it (`SvalPanel.goToPinPage`).
   */
  constructor(window, options) {
    this.#window = window;
    this.bind(options);
    for (const type of TAB_EVENTS) {
      SvalTabBrowser.of(window).tabContainer.addEventListener(type, this);
    }
    SvalTabBrowser.of(window).addTabsProgressListener(this.#progress);
    // The page comes back to a window that shows its stand-in as the window
    // comes to the front, as it comes to the window that selects its pin.
    window.addEventListener("activate", this);
    window.addEventListener("unload", () => this.stop(), { once: true });
    byWindow.set(window, this);
    if (sweepTimer === null) {
      scheduleSweep();
    }
  }

  /**
   * The window's pages, made the first time they are asked for, and bound to
   * `options` (see the constructor). The panel's row is built again when the
   * panel is, and the pages it had stay the window's.
   *
   * @param {Window} window
   * @param {object} options
   * @returns {SvalPinPages}
   */
  static for(window, options) {
    const pages = byWindow.get(window);
    if (pages) {
      pages.bind(options);
      return pages;
    }
    return new SvalPinPages(window, options);
  }

  /**
   * @param {object} options As the constructor takes them.
   * @param {Function} options.workspaceId
   * @param {Function} options.jar
   * @param {Function} options.pinOf
   * @param {Function} options.onChange
   * @param {Function} [options.onViewed]
   * @param {Function} options.observer
   * @param {Function} [options.goTo]
   */
  bind({ workspaceId, jar, pinOf, onChange, onViewed, observer, goTo }) {
    this.#workspaceId = workspaceId;
    this.#jar = jar;
    this.#pinOf = pinOf;
    this.#onChange = onChange;
    this.#onViewed = onViewed;
    this.#observer = observer;
    this.#goTo = goTo;
  }

  /** Stops listening. The pages in the window go with it. */
  stop() {
    this.#window.removeEventListener("activate", this);
    if (SvalTabBrowser.of(this.#window)) {
      for (const type of TAB_EVENTS) {
        SvalTabBrowser.of(this.#window).tabContainer.removeEventListener(
          type,
          this
        );
      }
      SvalTabBrowser.of(this.#window).removeTabsProgressListener(
        this.#progress
      );
    }
    if (byWindow.get(this.#window) === this) {
      byWindow.delete(this.#window);
    }
    if (!byWindow.size) {
      clearTimeout(sweepTimer);
      sweepTimer = null;
    }
  }

  /**
   * The pages of `window`, or null.
   *
   * @param {Window} window
   * @returns {SvalPinPages|null}
   */
  static of(window) {
    return byWindow.get(window) ?? null;
  }

  /**
   * What the page in `tab` knows of its pin, or null when `tab` is no pin's
   * page, or one still opening that has been told nothing yet.
   *
   * @param {object} tab A Firefox tab.
   * @returns {object|null} `{ guid, url, name, savedPage, touched }`.
   */
  static pageOfTab(tab) {
    const page = isPin(tab) ? facts.get(tab) : null;
    if (!page) {
      return null;
    }
    const { url, name, savedPage, touched } = page;
    return { guid: pinGuidOf(tab), url, name, savedPage, touched };
  }

  /** @returns {object|null} the window's tab observer. */
  get observer() {
    return this.#observer?.() ?? null;
  }

  /** Redraws what the row shows of the pages. */
  notify() {
    this.#onChange?.();
  }

  /**
   * Whether the workspace this window shows shows pin `guid` in jar `jar`.
   *
   * @param {string} guid
   * @param {number} jar
   * @returns {boolean}
   */
  holds(guid, jar) {
    if (this.#window.closed) {
      return false;
    }
    const pin = this.#pinOf?.(guid);
    return !!pin && this.#jar(pin) === jar;
  }

  /**
   * @param {object} pin
   * @returns {object|null} the pin's page in this window's jar, wherever it
   *   is.
   */
  #find(pin) {
    return find(this.#window, pin.guid, this.#jar(pin));
  }

  /** @returns {string|null} the guid of the pin whose page is selected. */
  get selectedGuid() {
    const tab = SvalTabBrowser.of(this.#window).selectedTab;
    return isPin(tab) ? pinGuidOf(tab) : null;
  }

  /**
   * The tab of the pin's page this window's workspace shows, in whichever
   * window it is, or null.
   *
   * @param {string} guid
   * @returns {object|null}
   */
  tabOf(guid) {
    return find(this.#window, guid, this.#jarOf(guid));
  }

  /**
   * The jar the page of pin `guid` uses in the workspace this window shows:
   * the workspace's own for a pin the favorites document has not been read
   * for, as at launch.
   *
   * @param {string} guid
   * @returns {number}
   */
  #jarOf(guid) {
    const pin = this.#pinOf?.(guid);
    return pin
      ? this.#jar(pin)
      : (SvalTabBrowser.of(this.#window).defaultUserContextId ?? 0);
  }

  /**
   * What the row draws of the pin's page (§12.3), or null when it has none.
   *
   * @param {string} guid
   * @returns {object|null} `{ loaded, off, title, attention }`.
   */
  stateOf(guid) {
    const tab = this.tabOf(guid);
    if (!tab) {
      return null;
    }
    const loaded =
      !SvalFirefox.isLazy(tab) &&
      !tab.hasAttribute("pending") &&
      !tab.hasAttribute("discarded");
    return {
      loaded,
      off: this.#isOff(tab),
      title: tab._labelIsContentTitle ? tab.label : "",
      attention: tab.hasAttribute("attention"),
    };
  }

  /**
   * Whether the page shows something other than its saved page.
   *
   * @param {object} tab
   * @returns {boolean}
   */
  #isOff(tab) {
    const page = factsOf(tab);
    if (!page.touched || !page.savedPage) {
      return false;
    }
    const spec = SvalFirefox.isLazy(tab)
      ? SvalFirefox.lazyUrl(tab)
      : tab.linkedBrowser?.currentURI?.spec;
    return !!spec && spec !== page.savedPage;
  }

  /**
   * Shows the pin's page, opening it at its saved address when there is
   * none in this window's jar (§5), and moving it here when another window
   * has it. A page that is there is shown as it is.
   *
   * @param {object} pin `{ guid, url, name }` from the favorites document.
   * @returns {object|null} its tab.
   */
  select(pin) {
    const jar = this.#jar(pin);
    const there = find(this.#window, pin.guid, jar);
    if (there?.selected && there.documentGlobal !== this.#window) {
      this.#takeFrom(pin.guid, jar, there)
        .then(tab => {
          if (tab) {
            factsOf(tab).name = pin.name;
          }
        })
        .catch(err =>
          SvalLog.warn(`a pin's page did not move: ${SvalLog.errorName(err)}`)
        );
      return null;
    }
    const tab = this.#bring(pin.guid, jar) ?? this.#open(pin);
    if (!tab) {
      return null;
    }
    factsOf(tab).name = pin.name;
    SvalTabBrowser.of(this.#window).selectedTab = tab;
    return tab;
  }

  /**
   * The pin's page in this window's jar, opened in the background at its
   * saved address when there is none, for a caller that makes the page a
   * tab ({@link release}).
   *
   * @param {object} pin
   * @returns {object|null} its tab.
   */
  open(pin) {
    return this.#find(pin) ?? this.#open(pin);
  }

  /**
   * Moves `tab`, the page of pin `guid` in jar `jar`, into this window,
   * selected. A window that has the page on screen keeps the pin selected
   * and shows the page's last frame in its stand-in until the page comes
   * back ({@link #standIn}), as Zen's synced tabs do.
   *
   * @param {string} guid
   * @param {number} jar
   * @param {object} tab The page, in another window.
   * @returns {Promise<object|null>} the page in this window.
   */
  async #takeFrom(guid, jar, tab) {
    const from = tab.documentGlobal;
    if (tab.selected) {
      const frame = await frameOf(tab);
      if (!tab.closing && tab.selected && tab.documentGlobal === from) {
        byWindow.get(from)?.#standIn(tab, frame);
      } else if (frame) {
        from.URL.revokeObjectURL(frame);
      }
    }
    return this.#bring(guid, jar);
  }

  /**
   * Selects a stand-in for `page`, a page of this window's on screen that is
   * about to leave it, showing `frame`. It carries no node and closes as the
   * window selects anything else ({@link handleEvent}).
   *
   * @param {object} page
   * @param {string} frame An object URL of this window's, or "".
   */
  #standIn(page, frame) {
    const win = this.#window;
    const guid = pinGuidOf(page);
    const mark = event => markStandIn(event.target, guid);
    win.addEventListener("TabOpen", mark, { capture: true });
    let tab = null;
    try {
      tab = SvalTabBrowser.of(win).addTrustedTab("about:blank", {
        inBackground: true,
        skipAnimation: true,
        userContextId: page.userContextId,
      });
    } catch (err) {
      SvalLog.warn(`a pin's stand-in did not open: ${SvalLog.errorName(err)}`);
    } finally {
      win.removeEventListener("TabOpen", mark, { capture: true });
    }
    if (!tab || !isStandIn(tab)) {
      if (frame) {
        win.URL.revokeObjectURL(frame);
      }
      return;
    }
    if (frame) {
      frames.set(tab, frame);
    }
    SvalTabBrowser.of(win).selectedTab = tab;
    const stack = tab.linkedBrowser?.parentNode;
    if (frame && stack) {
      const img = win.document.createElementNS(
        "http://www.w3.org/1999/xhtml",
        "img"
      );
      img.className = FRAME_CLASS;
      img.setAttribute("role", "presentation");
      img.src = frame;
      stack.append(img);
    }
  }

  /**
   * The page of pin `guid` in jar `jar`, moved into this window from the
   * window that has it.
   *
   * @param {string} guid
   * @param {number} jar
   * @returns {object|null} its tab, or null when there is none.
   */
  #bring(guid, jar) {
    const tab = find(this.#window, guid, jar);
    if (!tab || tab.documentGlobal === this.#window) {
      return tab;
    }
    const page = factsOf(tab);
    const win = this.#window;
    // The tab adoptTab opens is marked before anything files it, as
    // {@link #open} marks a new page.
    const mark = event => {
      if (event.detail?.adoptedTab === tab) {
        markPin(event.target, guid);
      }
    };
    win.addEventListener("TabOpen", mark, { capture: true });
    let moved = null;
    moving.add(tab);
    try {
      moved = SvalTabBrowser.of(win).adoptTab(tab, { selectTab: true });
    } catch (err) {
      SvalLog.warn(`a pin's page did not move: ${SvalLog.errorName(err)}`);
    } finally {
      win.removeEventListener("TabOpen", mark, { capture: true });
    }
    if (!moved || !isPin(moved)) {
      // The page stays where it is, the pin's page still.
      return null;
    }
    facts.set(moved, page);
    page.viewedIn = this.#workspaceId();
    changed();
    return moved;
  }

  /**
   * Opens the pin's page in the background, marked as it opens, hidden.
   * Every page is opened here, and only when no window has one for the pin
   * in this jar.
   *
   * @param {object} pin
   * @returns {object|null} its tab.
   */
  #open(pin) {
    const win = this.#window;
    const jar = this.#jar(pin);
    const there = find(win, pin.guid, jar);
    if (there) {
      return there;
    }
    const mark = event => markPin(event.target, pin.guid, { opening: true });
    win.addEventListener("TabOpen", mark, { capture: true });
    let tab;
    try {
      tab = SvalTabBrowser.of(win).addTrustedTab(pin.url, {
        inBackground: true,
        skipAnimation: true,
        userContextId: jar,
      });
    } catch (err) {
      SvalLog.warn(`a pin's page did not open: ${SvalLog.errorName(err)}`);
      return null;
    } finally {
      win.removeEventListener("TabOpen", mark, { capture: true });
    }
    if (!tab || !isPin(tab)) {
      return null;
    }
    announcePinned(tab);
    SvalTabBrowser.of(win).hideTab(tab);
    facts.set(tab, {
      url: pin.url,
      name: pin.name,
      savedPage: null,
      touched: false,
      hiddenAt: null,
      asking: false,
      viewedIn: this.#workspaceId(),
    });
    if (tab.selected) {
      this.#onViewed?.(this.#workspaceId(), pin.guid);
    }
    return tab;
  }

  /**
   * Makes an open tab of this window the pin's page in its jar, as it is
   * (§8.1). The caller has taken it out of the tree; this marks it first. A
   * page the pin had in that jar before closes, so the pin has one.
   *
   * Given `was`, the page as {@link pageOfTab} read it before
   * {@link release}, it is that page again, with its saved page and whether
   * the user has touched it.
   *
   * @param {object} tab A Firefox tab of this window.
   * @param {object} pin `{ guid, url, name }`.
   * @param {object} [was] `{ savedPage, touched }`.
   */
  take(tab, pin, was = null) {
    const old = find(this.#window, pin.guid, tab.userContextId);
    markPin(tab, pin.guid);
    if (old && old !== tab) {
      closePage(old);
    }
    facts.set(tab, {
      url: pin.url,
      name: pin.name,
      // The address it was pinned at is its saved address, so it is on it.
      savedPage: was ? was.savedPage : pin.url,
      touched: was ? was.touched : true,
      hiddenAt: null,
      asking: false,
      viewedIn: this.#workspaceId(),
    });
    if (!tab.selected) {
      SvalTabBrowser.of(this.#window).hideTab(tab);
    }
    changed();
  }

  /**
   * Takes the pin's page in this window's jar out of the pins, unmarked and
   * shown in this window, for the caller to file as a tab (§8: an unpinned
   * page becomes a tab). The tab moves to the start of the strip, where the
   * tab list's top is.
   *
   * @param {string} guid
   * @returns {object|null} the tab, or null when the pin had no page.
   */
  release(guid) {
    const tab = this.#bring(guid, this.#jarOf(guid));
    return tab && !tab.closing ? this.releaseTab(tab) : null;
  }

  /**
   * {@link release} for a page of this window.
   *
   * @param {object} tab
   * @returns {object} the tab.
   */
  releaseTab(tab) {
    SvalTabBrowser.of(this.#window).moveTabTo(tab, { tabIndex: 0 });
    unmarkPin(tab);
    facts.delete(tab);
    lazy.SvalPins.tellPage(tab);
    SvalTabBrowser.of(this.#window).showTab(tab);
    changed();
    return tab;
  }

  /**
   * Back to the saved page (§5): the saved address loads afresh, and the page
   * settles again.
   *
   * @param {string} guid
   * @param {string} url The pin's saved address.
   */
  reset(guid, url) {
    const tab = this.tabOf(guid);
    if (!tab) {
      return;
    }
    const page = factsOf(tab);
    page.url = url;
    page.savedPage = null;
    page.touched = false;
    tab.linkedBrowser.fixupAndLoadURIString(url, {
      triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
    });
    changed();
  }

  /**
   * After "Save current page as this pin": the page is on its saved page.
   *
   * @param {string} guid
   * @param {string} url The address saved.
   */
  saved(guid, url) {
    const tab = this.tabOf(guid);
    if (tab) {
      const page = factsOf(tab);
      page.url = url;
      page.savedPage = url;
      lazy.SvalPins.tellPage(tab);
      changed();
    }
  }

  /**
   * Keeps each page's record of its pin as the favorites document has it: a
   * name or address edited since the page opened.
   *
   * @param {object[]} pins The pins that show here, folders' included.
   */
  follow(pins) {
    for (const pin of pins) {
      const tab = this.#find(pin);
      if (!tab) {
        continue;
      }
      const page = factsOf(tab);
      page.name = pin.name;
      if (page.url !== pin.url) {
        page.url = pin.url;
        lazy.SvalPins.tellPage(tab);
      }
    }
  }

  /**
   * Closes each page that a workspace deleted since the last call leaves no
   * workspace to show: the last one that shows its pin in its jar, such as
   * its isolated workspace, or the last workspace sharing the default jar.
   * A page whose workspace another device deleted is asked first
   * ({@link closeUnasked}). Notes which pages are out of sight.
   *
   * @param {Set<string>} workspaces Every workspace the document holds.
   * @param {(guid: string, jar: number) => boolean|null} showing Whether a
   *   workspace shows the pin's page in that jar, null for a pin the
   *   favorites document has not been read for, which is left alone.
   */
  tidy(workspaces, showing) {
    if (workspaces.size) {
      const removed = [...this.#workspaces].filter(id => !workspaces.has(id));
      this.#workspaces = workspaces;
      const byPeer = removed.some(id => this.observer?.removedByPeer(id));
      for (const tab of removed.length ? pinPages(this.#window) : []) {
        const guid = pinGuidOf(tab);
        const jar = tab.userContextId;
        const stillGone = () => showing(guid, jar) === false;
        if (!stillGone()) {
          continue;
        }
        if (byPeer) {
          closeUnasked(tab, stillGone);
        } else {
          closePage(tab);
        }
      }
    }
    noteSight();
  }

  /**
   * Notes that the window has left a workspace, so the pages it showed may
   * be out of sight from here on.
   *
   * @param {number} [now] Milliseconds since the epoch.
   */
  park(now = SvalClock.now()) {
    noteSight(now);
  }

  /**
   * The tabs of this window's pin pages that its workspace shows.
   *
   * @returns {object[]}
   */
  tabsOfShownWorkspace() {
    if (!SvalTabBrowser.of(this.#window)) {
      return [];
    }
    return SvalTabBrowser.of(this.#window).tabs.filter(
      tab =>
        isPinPage(tab) &&
        !tab.closing &&
        this.holds(pinGuidOf(tab), tab.userContextId)
    );
  }

  /**
   * The address the pin's page shows, or null.
   *
   * @param {string} guid
   * @returns {string|null}
   */
  currentUrl(guid) {
    const tab = this.tabOf(guid);
    if (!tab) {
      return null;
    }
    return SvalFirefox.isLazy(tab)
      ? SvalFirefox.lazyUrl(tab)
      : (tab.linkedBrowser?.currentURI?.spec ?? null);
  }

  /**
   * Closes the pin's page in this window's jar: the icon stays, and the next
   * selection starts at the saved address (§5).
   *
   * @param {string} guid
   */
  close(guid) {
    const tab = this.tabOf(guid);
    if (tab) {
      closePage(tab);
    }
  }

  /**
   * Closes each page of a pin among `guids` for which `gone(guid, jar)` says
   * no workspace shows the pin in that jar any more. Only a change that names
   * a pin closes its page (favorites-native spec §5.5).
   *
   * @param {Set<string>} guids The pins a change named.
   * @param {(guid: string, jar: number) => boolean} gone Asked again once a
   *   page has answered, so it reads the pins as they are.
   * @param {object} [options]
   * @param {boolean} [options.unasked] Whether another device made the
   *   change, so each page is asked first ({@link closeUnasked}).
   */
  closeWhere(guids, gone, { unasked = false } = {}) {
    for (const tab of pinPages(this.#window)) {
      const guid = pinGuidOf(tab);
      const jar = tab.userContextId;
      const stillGone = () => gone(guid, jar);
      if (!guids.has(guid) || !stillGone()) {
        continue;
      }
      if (unasked) {
        closeUnasked(tab, stillGone);
      } else {
        closePage(tab);
      }
    }
  }

  /**
   * The user touched the page in `tab` (`SvalPinParent`), which settles its
   * saved page where it is.
   *
   * @param {object} tab
   */
  static touched(tab) {
    if (!isPin(tab)) {
      return;
    }
    const page = factsOf(tab);
    if (!page.touched) {
      page.touched = true;
      page.savedPage ??= tab.linkedBrowser?.currentURI?.spec ?? null;
      // Its site is the saved page's from here on.
      lazy.SvalPins.tellPage(tab);
      changed();
    }
  }

  /**
   * @param {Element} browser A browser whose page moved.
   * @param {nsIWebProgress} webProgress
   */
  #moved(browser, webProgress) {
    const tab = SvalTabBrowser.of(this.#window).getTabForBrowser(browser);
    if (!tab || !isPinPage(tab)) {
      return;
    }
    const page = factsOf(tab);
    const spec = browser.currentURI?.spec;
    if (!page.touched && leftByBrowser(browser, webProgress, page)) {
      page.savedPage ??= page.url;
      SvalPinPages.touched(tab);
      return;
    }
    // A fresh load follows its own redirects and settles before the user
    // touches it: that is the saved page.
    if (!page.touched && spec && spec !== "about:blank") {
      page.savedPage = spec;
    }
    changed();
  }

  /** @param {Event} event */
  handleEvent(event) {
    const tab = event.target;
    switch (event.type) {
      case "TabSelect": {
        // A leave prompt brings its page forward, which is no viewing.
        if (isPinPage(tab) && !factsOf(tab).asking) {
          const page = factsOf(tab);
          page.hiddenAt = null;
          page.viewedIn = this.#workspaceId();
          this.#onViewed?.(page.viewedIn, pinGuidOf(tab));
          // Something outside the row selected a page the workspace this
          // window shows does not show, such as about:processes or an
          // extension: the window goes to a workspace that shows it.
          if (!this.holds(pinGuidOf(tab), tab.userContextId)) {
            this.#goTo?.(tab)?.catch(err =>
              SvalLog.warn(
                `going to a pin's page failed: ${SvalLog.errorName(err)}`
              )
            );
          }
        }
        // A pin's page out of sight leaves the visible tabs, which Ctrl+Tab
        // and the window's other tab lists walk. A selected tab cannot be
        // hidden (`hideTab`), so it is hidden as it is left. A stand-in
        // left goes.
        for (const each of [...SvalTabBrowser.of(this.#window).tabs]) {
          if (each.selected || each.closing) {
            continue;
          }
          if (isStandIn(each)) {
            closeStandIn(each);
          } else if (isPin(each) && !each.hidden) {
            SvalTabBrowser.of(this.#window).hideTab(each);
          }
        }
        changed();
        break;
      }
      case "TabClose":
        if (isPinPage(tab) && !moving.has(tab)) {
          const guid = pinGuidOf(tab);
          const jar = tab.userContextId;
          // After the close's own dispatch, which tabbrowser is still in.
          Promise.resolve().then(() => closeStandInsOf(guid, jar));
        }
        if (isPin(tab)) {
          changed();
        }
        break;
      case "activate": {
        const shown = SvalTabBrowser.of(this.#window).selectedTab;
        if (!isStandIn(shown)) {
          break;
        }
        const guid = pinGuidOf(shown);
        const page = find(this.#window, guid, shown.userContextId);
        if (!page) {
          closeStandIn(shown);
          break;
        }
        this.#takeFrom(guid, shown.userContextId, page).catch(err =>
          SvalLog.warn(`a pin's page did not move: ${SvalLog.errorName(err)}`)
        );
        break;
      }
      case "TabBrowserDiscarded": {
        if (!isPinPage(tab)) {
          break;
        }
        closeStandInsOf(pinGuidOf(tab), tab.userContextId);
        // Firefox unloading a page to save memory is the long idle the spec
        // resets on. Sval's own unload and Put to Sleep keep the page.
        if (!parking && !lazy.isPuttingToSleep(tab)) {
          // After the discard's own dispatch, which tabbrowser is still in.
          Promise.resolve().then(() => closePage(tab));
        } else {
          changed();
        }
        break;
      }
      case "TabAttrModified":
        // The panel paints the media buttons itself
        // (`SvalPinsRow.paintSound`).
        if (
          isPin(tab) &&
          !event.detail?.changed.every(attr => SOUND_ATTRIBUTES.has(attr))
        ) {
          changed();
        }
        break;
    }
  }
}
