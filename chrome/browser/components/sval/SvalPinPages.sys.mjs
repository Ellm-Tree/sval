/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The pages of one window's pins (pins spec §5).
 *
 * A pin's page is a real tab of the window, marked (`SvalPinTab`) so no tree
 * node describes it and the tab observer leaves it alone, and hidden from
 * everything that walks the window's visible tabs (`gBrowser.hideTab`). A
 * hidden tab can still be the selected one, so selecting a pin is selecting
 * its tab and the content area, toolbar and history work on it as on any
 * tab.
 *
 * A page belongs to its pin and to the workspace it was opened in, keyed by
 * both, so Gmail in Work and Gmail in Home are two pages in two jars. Which
 * pins exist and where they show is never read from the pages: the row asks
 * the favorites document, and hands this the pin it selected.
 *
 * - **Selecting** shows the pin's page, opening it at the saved address when
 *   it has none. It never navigates a page it already has.
 * - **Leaving a workspace** leaves its pages loaded as a switch leaves its
 *   tabs (spec §10.7), until the workspace has been out of sight for
 *   `hiddenWorkspaceUnloadMs()`: then each is discarded, keeping its place
 *   and its history, and one Firefox will not discard (typed text, a call)
 *   or one playing sound stays loaded. Coming back, or launching, shows the
 *   pin looked at after every tab (`onViewed`), as a tab's last-active time
 *   decides among tabs.
 * - **Put to Sleep** unloads a page and keeps its place, as it does a tab.
 * - **Closing** a page, or Firefox unloading it under memory pressure
 *   (`TabUnloader`), forgets it, so the next selection starts at the saved
 *   address. That is the only automatic reset (§3).
 * - **Another device** removing a page's pin or workspace closes the page
 *   once it may go (`SvalTabObserver.mayLeave`). A page that stays becomes a
 *   tab of its workspace.
 *
 * The saved page (§5) is where a fresh load of the saved address settles: the
 * page follows its own redirects until the user first touches it, which its
 * actor reports (`SvalPinParent`). Off the saved page is a page the user has
 * touched showing anything else.
 *
 * **Names and addresses are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

import { SvalFirefox } from "moz-src:///browser/components/sval/SvalFirefox.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { setTimeout, clearTimeout } from "resource://gre/modules/Timer.sys.mjs";
import {
  hiddenWorkspaceUnloadMs,
  PAGE_ANSWER_MS,
  SvalTabs,
} from "moz-src:///browser/components/sval/SvalTabs.sys.mjs";
import {
  isPin,
  markPin,
  pinGuidOf,
  unmarkPin,
} from "moz-src:///browser/components/sval/SvalPinTab.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalPins: "moz-src:///browser/components/sval/SvalPins.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  isPuttingToSleep: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
});

/** window -> its pages. */
const byWindow = new WeakMap();

/** How often the window looks for pages hidden long enough to unload. */
const IDLE_SWEEP_MS = 10 * 60 * 1000;

const TAB_EVENTS = [
  "TabSelect",
  "TabClose",
  "TabAttrModified",
  "TabBrowserDiscarded",
];

/**
 * One window's pin pages.
 */
export class SvalPinPages {
  #window;
  #workspaceId;
  #jar;
  #onChange;
  #onViewed;
  #observer;

  /** Every workspace the document holds, as {@link tidy} last had it. */
  #workspaces = new Set();

  /** `${workspaceId}\n${guid}` -> the page. */
  #pages = new Map();

  /** tab -> its page. */
  #byTab = new WeakMap();

  /** Whether this is unloading a page itself, which is no reset. */
  #parking = false;

  /** The next {@link parkIdle}, or null once stopped. */
  #idleTimer = null;

  #progress = {
    onLocationChange: (browser, webProgress) => {
      if (webProgress?.isTopLevel) {
        this.#moved(browser);
      }
    },
  };

  /**
   * @param {Window} window A browser window.
   * @param {object} options
   * @param {() => string|null} options.workspaceId The workspace the window
   *   shows.
   * @param {(pin: object) => number} options.jar The `userContextId` a pin's
   *   page opens in.
   * @param {Function} options.onChange Called whenever what the row draws of
   *   a page may have changed: selection, load, title, place, sound.
   * @param {Function} [options.onViewed] Called with `(workspaceId, guid)`
   *   whenever a pin's page is selected.
   * @param {() => object|null} options.observer The window's tab observer.
   */
  constructor(window, options) {
    this.#window = window;
    this.bind(options);
    for (const type of TAB_EVENTS) {
      SvalTabs.addTabListener(window, type, this);
    }
    SvalTabs.addTabsProgressListener(window, this.#progress);
    window.addEventListener("unload", () => this.stop(), { once: true });
    byWindow.set(window, this);
    this.#scheduleIdleSweep();
  }

  /** Runs {@link parkIdle} every {@link IDLE_SWEEP_MS} until stopped. */
  #scheduleIdleSweep() {
    this.#idleTimer = setTimeout(() => {
      this.parkIdle()
        .catch(err =>
          SvalLog.warn(
            `a pin's page was not unloaded: ${SvalLog.errorName(err)}`
          )
        )
        .finally(() => {
          if (this.#idleTimer !== null) {
            this.#scheduleIdleSweep();
          }
        });
    }, IDLE_SWEEP_MS);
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
   * @param {Function} options.onChange
   * @param {Function} [options.onViewed]
   * @param {Function} options.observer
   */
  bind({ workspaceId, jar, onChange, onViewed, observer }) {
    this.#workspaceId = workspaceId;
    this.#jar = jar;
    this.#onChange = onChange;
    this.#onViewed = onViewed;
    this.#observer = observer;
  }

  /** Stops listening. The pages go with the window. */
  stop() {
    clearTimeout(this.#idleTimer);
    this.#idleTimer = null;
    if (SvalTabs.hasTabStrip(this.#window)) {
      for (const type of TAB_EVENTS) {
        SvalTabs.removeTabListener(this.#window, type, this);
      }
      SvalTabs.removeTabsProgressListener(this.#window, this.#progress);
    }
    if (byWindow.get(this.#window) === this) {
      byWindow.delete(this.#window);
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
   * The page a pin's tab belongs to, in whichever window it is.
   *
   * @param {object} tab A Firefox tab.
   * @returns {object|null} `{ guid, url, name, savedPage, touched }`.
   */
  static pageOfTab(tab) {
    const pages = byWindow.get(tab?.documentGlobal);
    return pages?.#byTab.get(tab) ?? null;
  }

  #key(guid, workspaceId = this.#workspaceId()) {
    return `${workspaceId}\n${guid}`;
  }

  /** @returns {string|null} the guid of the pin whose page is selected. */
  get selectedGuid() {
    const tab = SvalTabs.selectedTab(this.#window);
    return isPin(tab) && this.#byTab.has(tab) ? pinGuidOf(tab) : null;
  }

  /**
   * The tab of the pin's page in the workspace the window shows, or null.
   *
   * @param {string} guid
   * @returns {object|null}
   */
  tabOf(guid) {
    const page = this.#pages.get(this.#key(guid));
    return page && !page.tab.closing ? page.tab : null;
  }

  /**
   * What the row draws of the pin's page (§12.3), or null when it has none.
   *
   * @param {string} guid
   * @returns {object|null} `{ loaded, off, title, playing, muted,
   *   attention }`.
   */
  stateOf(guid) {
    const page = this.#pages.get(this.#key(guid));
    if (!page || page.tab.closing) {
      return null;
    }
    const { tab } = page;
    const loaded =
      !SvalFirefox.isLazy(tab) &&
      !tab.hasAttribute("pending") &&
      !tab.hasAttribute("discarded");
    return {
      loaded,
      off: this.#isOff(page),
      title: tab._labelIsContentTitle ? tab.label : "",
      playing: tab.hasAttribute("soundplaying"),
      muted: tab.hasAttribute("muted"),
      attention: tab.hasAttribute("attention"),
    };
  }

  /**
   * Whether the pin's page shows something other than its saved page.
   *
   * @param {object} page
   * @returns {boolean}
   */
  #isOff(page) {
    if (!page.touched || !page.savedPage) {
      return false;
    }
    const spec = SvalFirefox.isLazy(page.tab)
      ? SvalFirefox.lazyUrl(page.tab)
      : page.tab.linkedBrowser?.currentURI?.spec;
    return !!spec && spec !== page.savedPage;
  }

  /**
   * Shows the pin's page, opening it at its saved address when it has none
   * in this workspace (§5). A page that is there is shown as it is.
   *
   * @param {object} pin `{ guid, url, name }` from the favorites document.
   * @returns {object|null} its tab.
   */
  select(pin) {
    let page = this.#pages.get(this.#key(pin.guid));
    // A workspace isolated or shared since, or a pin isolated or shared
    // since, keeps its pages in no jar of its own; the pin starts again in
    // the jar its page uses now.
    if (page && page.tab.userContextId !== this.#jar(pin)) {
      this.#close(page);
      page = null;
    }
    page ??= this.#open(pin);
    if (!page) {
      return null;
    }
    page.name = pin.name;
    SvalTabs.selectTab(this.#window, page.tab);
    return page.tab;
  }

  /**
   * The pin's page in this workspace, opened in the background at its saved
   * address when it has none, for a caller that makes the page a tab
   * ({@link release}).
   *
   * @param {object} pin
   * @returns {object|null} its tab.
   */
  open(pin) {
    return (
      (this.#pages.get(this.#key(pin.guid)) ?? this.#open(pin))?.tab ?? null
    );
  }

  /**
   * Opens the pin's page in the background, marked as it opens, hidden.
   *
   * @param {object} pin
   * @returns {object|null} the page.
   */
  #open(pin) {
    const win = this.#window;
    const mark = event => markPin(event.target, pin.guid);
    win.addEventListener("TabOpen", mark, { capture: true });
    let tab;
    try {
      tab = SvalTabs.addTrustedTab(win, pin.url, {
        inBackground: true,
        skipAnimation: true,
        userContextId: this.#jar(pin),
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
    SvalTabs.hideTab(win, tab);
    return this.#adopt(tab, pin, { fresh: true });
  }

  /**
   * Records `tab`, already marked, as the pin's page in this workspace.
   *
   * @param {object} tab
   * @param {object} pin
   * @param {object} options
   * @param {boolean} options.fresh Whether the tab is loading the saved
   *   address, and so settling on the saved page.
   * @param {string} [options.workspaceId] The workspace it is the page in,
   *   the one the window shows unless named.
   * @returns {object} the page.
   */
  #adopt(tab, pin, { fresh, workspaceId = this.#workspaceId() }) {
    const page = {
      tab,
      guid: pin.guid,
      url: pin.url,
      name: pin.name,
      workspaceId,
      savedPage: fresh ? null : (tab.linkedBrowser?.currentURI?.spec ?? null),
      touched: !fresh,
    };
    this.#pages.set(this.#key(pin.guid, page.workspaceId), page);
    this.#byTab.set(tab, page);
    if (tab.selected) {
      this.#onViewed?.(page.workspaceId, page.guid);
    }
    return page;
  }

  /**
   * Makes an open tab the pin's page in this workspace, as it is (§8.1). The
   * caller has taken it out of the tree; this marks it first.
   *
   * Given `was`, the page as {@link pageOfTab} read it before
   * {@link release}, it is that page again: in its workspace, with its saved
   * page and whether the user has touched it.
   *
   * @param {object} tab A Firefox tab of this window.
   * @param {object} pin `{ guid, url, name }`.
   * @param {object} [was] `{ workspaceId, savedPage, touched }`.
   */
  take(tab, pin, was = null) {
    const workspaceId = was?.workspaceId ?? this.#workspaceId();
    const old = this.#pages.get(this.#key(pin.guid, workspaceId));
    markPin(tab, pin.guid);
    if (old && old.tab !== tab) {
      this.#close(old);
    }
    const page = this.#adopt(tab, pin, { fresh: false, workspaceId });
    // The address it was pinned at is its saved address, so it is on it.
    page.savedPage = was ? was.savedPage : pin.url;
    page.touched = was ? was.touched : true;
    if (!tab.selected) {
      SvalTabs.hideTab(this.#window, tab);
    }
    this.#onChange();
  }

  /**
   * Takes the pin's page in this workspace out of the pins, unmarked and
   * shown, for the caller to file as a tab (§8: an unpinned page becomes a
   * tab). The tab moves to the start of the strip, where the tab list's top
   * is.
   *
   * @param {string} guid
   * @returns {object|null} the tab, or null when the pin had no page.
   */
  release(guid) {
    const page = this.#pages.get(this.#key(guid));
    return page && !page.tab.closing ? this.#release(page) : null;
  }

  /**
   * {@link release} for a page of any workspace.
   *
   * @param {object} page
   * @returns {object} its tab.
   */
  #release(page) {
    this.#forget(page);
    SvalTabs.moveTabTo(this.#window, page.tab, { tabIndex: 0 });
    unmarkPin(page.tab);
    lazy.SvalPins.tellPage(page.tab);
    SvalTabs.showTab(this.#window, page.tab);
    this.#onChange();
    return page.tab;
  }

  /**
   * Back to the saved page (§5): the saved address loads afresh, and the page
   * settles again.
   *
   * @param {string} guid
   * @param {string} url The pin's saved address.
   */
  reset(guid, url) {
    const page = this.#pages.get(this.#key(guid));
    if (!page || page.tab.closing) {
      return;
    }
    page.url = url;
    page.savedPage = null;
    page.touched = false;
    page.tab.linkedBrowser.fixupAndLoadURIString(url, {
      triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
    });
    this.#onChange();
  }

  /**
   * After "Save current page as this pin": the page is on its saved page.
   *
   * @param {string} guid
   * @param {string} url The address saved.
   */
  saved(guid, url) {
    const page = this.#pages.get(this.#key(guid));
    if (page) {
      page.url = url;
      page.savedPage = url;
      lazy.SvalPins.tellPage(page.tab);
      this.#onChange();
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
      const page = this.#pages.get(this.#key(pin.guid));
      if (!page) {
        continue;
      }
      page.name = pin.name;
      if (page.url !== pin.url) {
        page.url = pin.url;
        lazy.SvalPins.tellPage(page.tab);
      }
    }
  }

  /**
   * Closes the pages of workspaces that are gone, and unloads those of
   * workspaces the window no longer shows, however it came to leave them
   * (a switch, or a peer deleting the one it showed). A page whose workspace
   * another device deleted is asked first ({@link #closeUnasked}).
   *
   * @param {string|null} workspaceId The workspace the window shows.
   * @param {Set<string>} workspaces Every workspace the document holds.
   */
  tidy(workspaceId, workspaces) {
    if (!workspaceId) {
      return;
    }
    this.#workspaces = workspaces;
    const leftBehind = new Set();
    for (const page of [...this.#pages.values()]) {
      if (page.workspaceId === workspaceId) {
        page.parked = false;
        page.parkedAt = null;
      } else if (workspaces.size && !workspaces.has(page.workspaceId)) {
        if (this.#observer()?.removedByPeer(page.workspaceId)) {
          this.#closeUnasked(
            page,
            () => !this.#workspaces.has(page.workspaceId)
          );
        } else {
          this.#close(page);
        }
      } else if (!page.parked) {
        page.parked = true;
        leftBehind.add(page.workspaceId);
      }
    }
    for (const id of leftBehind) {
      this.park(id);
    }
  }

  /**
   * The tabs of `workspaceId`'s pin pages.
   *
   * @param {string} workspaceId
   * @returns {object[]}
   */
  tabsOfWorkspace(workspaceId) {
    return [...this.#pages.values()]
      .filter(page => page.workspaceId === workspaceId && !page.tab.closing)
      .map(page => page.tab);
  }

  /** @returns {object[]} the tabs of the shown workspace's pin pages. */
  tabsOfShownWorkspace() {
    return this.tabsOfWorkspace(this.#workspaceId());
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
   * Closes the pin's page in this workspace: the icon stays, and the next
   * selection starts at the saved address (§5).
   *
   * @param {string} guid
   */
  close(guid) {
    const page = this.#pages.get(this.#key(guid));
    if (page) {
      this.#close(page);
    }
  }

  /**
   * Closes, in every workspace, each page of a pin among `guids` for which
   * `gone(guid, workspaceId)` says the pin no longer shows there. Only a
   * change that names a pin closes its page (favorites-native spec §5.5).
   *
   * @param {Set<string>} guids The pins a change named.
   * @param {(guid: string, workspaceId: string) => boolean} gone Asked again
   *   once a page has answered, so it reads the pins as they are.
   * @param {object} [options]
   * @param {boolean} [options.unasked] Whether another device made the
   *   change, so each page is asked first ({@link #closeUnasked}).
   */
  closeWhere(guids, gone, { unasked = false } = {}) {
    for (const page of [...this.#pages.values()]) {
      const stillGone = () => gone(page.guid, page.workspaceId);
      if (!guids.has(page.guid) || !stillGone()) {
        continue;
      }
      if (unasked) {
        this.#closeUnasked(page, stillGone);
      } else {
        this.#close(page);
      }
    }
  }

  /**
   * Notes that the window has left `workspaceId`, whose pages
   * {@link parkIdle} unloads once it has been out of sight long enough.
   *
   * @param {string} workspaceId
   * @param {number} [now] Milliseconds since the epoch.
   */
  park(workspaceId, now = SvalClock.now()) {
    for (const page of this.#pages.values()) {
      if (page.workspaceId === workspaceId) {
        page.parkedAt ??= now;
      }
    }
  }

  /**
   * Unloads the pages of workspaces the window left
   * `hiddenWorkspaceUnloadMs()` ago or more, keeping where each was (§5,
   * spec §10.7). A page Firefox will not unload, one the user typed into, or
   * one playing sound stays loaded.
   *
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<void>}
   */
  async parkIdle(now = SvalClock.now()) {
    const win = this.#window;
    const unloadMs = hiddenWorkspaceUnloadMs();
    for (const page of [...this.#pages.values()]) {
      const { tab } = page;
      if (
        page.parkedAt == null ||
        now - page.parkedAt < unloadMs ||
        page.asking ||
        tab.closing ||
        tab.selected ||
        tab.soundPlaying ||
        SvalFirefox.isLazy(tab)
      ) {
        continue;
      }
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
      this.#parking = true;
      try {
        SvalFirefox.discard(win, tab);
      } finally {
        this.#parking = false;
      }
    }
  }

  #close(page, { asked = false } = {}) {
    this.#forget(page);
    const { tab } = page;
    if (!tab.closing) {
      SvalTabs.removeTab(this.#window, tab, {
        animate: false,
        skipSessionStore: true,
        closeWindowWithLastTab: false,
        // A page that answered Leave is not asked again.
        skipPermitUnload: asked,
      });
    }
    this.#onChange();
  }

  /**
   * Closes a page nobody on this device asked to close. A page with a say in
   * it is asked first, since `removeTab` closes a tab whose page answers
   * late.
   *
   * @param {object} page
   * @param {() => boolean} stillGone Whether the page is still to close.
   */
  #closeUnasked(page, stillGone) {
    if (page.asking) {
      return;
    }
    if (!SvalFirefox.hasLeaveHandler(page.tab)) {
      this.#close(page);
      return;
    }
    this.#askThenClose(page, stillGone).catch(err =>
      SvalLog.warn(
        `asking a pin's page to leave failed: ${SvalLog.errorName(err)}`
      )
    );
  }

  /**
   * As {@link #closeUnasked}, for a page to be asked. A page that stays
   * becomes a tab at the top of its workspace, or of the one the window shows
   * when that workspace is gone, so it has a row. It keeps its page, in the
   * jar it is in (`SvalWorkspaceJar.giveWorkspaceJarToTab`). It stays the pin's page
   * when the pin is back by the time it answers.
   *
   * @param {object} page
   * @param {() => boolean} stillGone
   */
  async #askThenClose(page, stillGone) {
    const observer = this.#observer();
    page.asking = true;
    try {
      const leave = await observer.mayLeave(page.tab);
      const key = this.#key(page.guid, page.workspaceId);
      if (
        leave === null ||
        this.#pages.get(key) !== page ||
        page.tab.closing ||
        !stillGone()
      ) {
        return;
      }
      if (leave) {
        this.#close(page, { asked: true });
        return;
      }
      const tab = this.#release(page);
      // An isolated pin's page becomes an isolated tab, signed in.
      lazy.SvalWorkspaceJar.givePinJarToTab(tab.userContextId);
      await observer.fileTab(tab, {
        atTop: true,
        workspace: page.workspaceId,
      });
    } finally {
      page.asking = false;
    }
  }

  #forget(page) {
    const key = this.#key(page.guid, page.workspaceId);
    if (this.#pages.get(key) === page) {
      this.#pages.delete(key);
    }
    this.#byTab.delete(page.tab);
  }

  /**
   * The user touched the page in `tab` (`SvalPinParent`), which settles its
   * saved page where it is.
   *
   * @param {object} tab
   */
  static touched(tab) {
    const page = SvalPinPages.pageOfTab(tab);
    if (page && !page.touched) {
      page.touched = true;
      page.savedPage ??= tab.linkedBrowser?.currentURI?.spec ?? null;
      // Its site is the saved page's from here on.
      lazy.SvalPins.tellPage(tab);
      byWindow.get(tab.documentGlobal)?.#onChange();
    }
  }

  /** @param {Element} browser A browser whose page moved. */
  #moved(browser) {
    const tab = SvalTabs.tabForBrowser(this.#window, browser);
    const page = tab && this.#byTab.get(tab);
    if (!page) {
      return;
    }
    const spec = browser.currentURI?.spec;
    // A fresh load follows its own redirects and settles before the user
    // touches it: that is the saved page.
    if (!page.touched && spec && spec !== "about:blank") {
      page.savedPage = spec;
    }
    this.#onChange();
  }

  /** @param {Event} event */
  handleEvent(event) {
    const tab = event.target;
    switch (event.type) {
      case "TabSelect": {
        const shown = this.#byTab.get(tab);
        // A leave prompt brings its page forward, which is no viewing.
        if (shown && !shown.asking) {
          this.#onViewed?.(shown.workspaceId, shown.guid);
        }
        // A pin's page out of sight leaves the visible tabs, which Ctrl+Tab
        // and the window's other tab lists walk. A selected tab cannot be
        // hidden (`hideTab`), so it is hidden as it is left.
        for (const page of this.#pages.values()) {
          if (!page.tab.selected && !page.tab.hidden && !page.tab.closing) {
            SvalTabs.hideTab(this.#window, page.tab);
          }
        }
        this.#onChange();
        break;
      }
      case "TabClose": {
        const page = this.#byTab.get(tab);
        if (page) {
          this.#forget(page);
          this.#onChange();
        }
        break;
      }
      case "TabBrowserDiscarded": {
        // Firefox unloading a page to save memory is the long idle the spec
        // resets on. A switch's own unload and Put to Sleep keep the page.
        const page = this.#byTab.get(tab);
        if (page && !this.#parking && !lazy.isPuttingToSleep(tab)) {
          // After the discard's own dispatch, which tabbrowser is still in.
          Promise.resolve().then(() => this.#close(page));
        } else if (page) {
          this.#onChange();
        }
        break;
      }
      case "TabAttrModified":
        if (this.#byTab.has(tab)) {
          this.#onChange();
        }
        break;
    }
  }
}
