/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's own tab model for a browser window: the object a window binds as
 * `window.gBrowser`.
 *
 * Every caller of a window's tab model reaches it as `window.gBrowser`:
 * toolkit's `<browser>.getTabBrowser()`, PromptParent, SelectParent,
 * PopupNotifications, the extension APIs and the tests. Sval's own modules
 * ask {@link SvalTabBrowser.of} for the same object. So this
 * keeps the names, the event shapes and the `TabAttrModified` names those
 * callers read (`browser_sval_tab_model_*.js` pins them down), and leaves out
 * what Sval's design deletes: Firefox's tab groups, multiselect and the
 * strip.
 *
 * **Pinned tabs** are the pages of Sval's pins (`SvalPinTab`): `pinTab` and
 * `unpinTab` are the tab's Pin and the pin's Unpin (pins spec §8.1), and the
 * pages stand first in the window's order, as Firefox keeps its pinned tabs,
 * so a tab's index and `pinnedTabCount` mean what extensions read them as.
 *
 * **Tab records** are `<sval-tab>` elements, never drawn, in a hidden
 * `<sval-tabs>` that is the model's `tabContainer`. Callers listen for tab
 * events on the container or the window, with the tab as the event's target,
 * so a record must be a node events bubble from. Their order is the order of
 * the container's children.
 *
 * **Pages** sit in `#tabbrowser-tabpanels` in the panel shape Firefox's CSS,
 * `TabDialogBox`, the notification box, SubDialog and the status panel
 * expect: `.browserSidebarContainer > .browserContainer > .browserStack >
 * browser`. Switching between them is Firefox's `AsyncTabSwitcher`, which
 * takes any tab model.
 *
 * **The preloaded new tab page** is a browser `NewTabPagePreloading` loads
 * with the new tab page while the window idles and after each tab opens,
 * kept in `preloadedBrowser` and in no tab. The next tab opened on the new
 * tab page in the default jar takes it whole instead of a browser of its
 * own, so the page shows at once.
 *
 * **A lazy tab** has a `<browser>` that is not in the document, with getters
 * standing in for the members callers read before it loads. Its address and
 * title are the page state the session store holds for it
 * (`SvalSessionStore.getLazyTabValue`), which for a tab of the Workspace tree
 * is the state `SvalRestore` gave it from the tab's node.
 *
 * Every browser window binds it while its document loads, in
 * {@link SvalTabBrowser.create}.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import {
  SvalLog,
  describeError,
} from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  isPin,
  pinGuidOf,
} from "moz-src:///browser/components/sval/SvalPinTab.sys.mjs";

import { onLanguageChange } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const lazy = {};

/**
 * The blank tab's title each window last read, by its tab strip, which
 * tells its blank tabs' labels from other labels once Sval's language has
 * changed.
 *
 * @type {WeakMap<Element, string>}
 */
const emptyTitles = new WeakMap();
ChromeUtils.defineESModuleGetters(lazy, {
  AsyncTabSwitcher:
    "moz-src:///browser/components/tabbrowser/AsyncTabSwitcher.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  E10SUtils: "resource://gre/modules/E10SUtils.sys.mjs",
  NewTabPagePreloading:
    "moz-src:///browser/components/tabbrowser/NewTabPagePreloading.sys.mjs",
  isPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  KeyboardLockUtils: "resource://gre/modules/KeyboardLockUtils.sys.mjs",
  PictureInPicture: "resource://gre/modules/PictureInPicture.sys.mjs",
  SvalMediaVideo: "moz-src:///browser/components/sval/SvalMediaVideo.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SitePermissions: "resource:///modules/SitePermissions.sys.mjs",
  slideFindBar: "moz-src:///browser/components/sval/SvalFindBarSlide.sys.mjs",
  SvalIsolatedTabs:
    "moz-src:///browser/components/sval/SvalIsolatedTabs.sys.mjs",
  SvalPrivateJars: "moz-src:///browser/components/sval/SvalPrivateJars.sys.mjs",
  SvalQuickPeek: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
  SvalSessionStore:
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
  SvalWebDriver: "moz-src:///browser/components/sval/SvalWebDriver.sys.mjs",
  ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
  TabCrashHandler: "resource:///modules/ContentCrashHandlers.sys.mjs",
  TabStateFlusher: "resource:///modules/sessionstore/TabStateFlusher.sys.mjs",
  UrlbarProviderOpenTabs:
    "moz-src:///browser/components/urlbar/UrlbarProviderOpenTabs.sys.mjs",
  UrlbarUtils: "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  tabAfterClose: "moz-src:///browser/components/sval/SvalTabAfterClose.sys.mjs",
  webrtcUI: "resource:///modules/webrtcUI.sys.mjs",
  titleOrigin: "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
});

const {
  LOAD_FLAGS_NONE,
  LOAD_FLAGS_FROM_EXTERNAL,
  LOAD_FLAGS_FIRST_LOAD,
  LOAD_FLAGS_DISALLOW_INHERIT_PRINCIPAL,
  LOAD_FLAGS_ALLOW_THIRD_PARTY_FIXUP,
  LOAD_FLAGS_FIXUP_SCHEME_TYPOS,
  LOAD_FLAGS_FORCE_ALLOW_DATA_URI,
  LOAD_FLAGS_DISABLE_TRR,
} = Ci.nsIWebNavigation;

const { STATE_START, STATE_STOP, STATE_IS_NETWORK, STATE_RESTORING } =
  Ci.nsIWebProgressListener;

/**
 * Icons Firefox draws for its own pages before the page names one, so the
 * tab shows it at once.
 */
const PAGE_ICONS = {
  "about:home": "chrome://branding/content/icon32.png",
  "about:newtab": "chrome://branding/content/icon32.png",
  "about:privatebrowsing": "chrome://browser/skin/privatebrowsing/favicon.svg",
};

/**
 * The metrics of a move the window's tab observer makes to show the
 * Workspace tree (`_showSplit`, `_endSplit`, `_arrangeTabs`). Its `TabMove`
 * carries `detail.byTree`, and the observer writes nothing back for it.
 */
const BY_TREE = Object.freeze({
  isUserTriggered: false,
  telemetrySource: "sval",
  byTree: true,
});

/**
 * Who hid a tab the user closed while its node's delete is written
 * (`closeTabs`), as `hideTab` records it.
 */
const HIDDEN_BY_PENDING_CLOSE = "sval-pending-close";

/**
 * @param {Element} tab
 * @returns {boolean} whether `tab` is a pane still showing the split picker,
 *   which the user never filled.
 */
function isPickerPane(tab) {
  return tab.linkedBrowser?.currentURI?.spec == "about:opentabs";
}

/** The longest label a tab carries; a page's title can be any length. */
const LABEL_MAX_LENGTH = 256;

/** A title of only these draws as nothing, so the address stands in. */
const NON_PRINTING =
  /^[\p{Z}\p{C}\p{M}\u{115f}\u{1160}\u{2800}\u{3164}\u{ffa0}]*$/u;

/**
 * The members of `<browser>` a caller may reach on a lazy tab's browser
 * before it is in the document. MozBrowser's own versions read a docshell or
 * frame loader the unbound element lacks, so each is stood in for until
 * `_insertBrowser` binds the element.
 */
const LAZY_MEMBERS = [
  "addProgressListener",
  "audioMuted",
  "audioPlaybackStarted",
  "audioPlaybackStopped",
  "blockedPopups",
  "canGoBack",
  "canGoForward",
  "characterSet",
  "contentTitle",
  "currentURI",
  "didStartLoadSinceLastUserTyping",
  "documentURI",
  "fastFind",
  "finder",
  "fixupAndLoadURIString",
  "fullZoom",
  "getTabBrowser",
  "goBack",
  "goForward",
  "gotoIndex",
  "imageDocument",
  "isRemoteBrowser",
  "lastURI",
  "loadURI",
  "messageManager",
  "mute",
  "permitUnload",
  "preferences",
  "purgeSessionHistory",
  "reload",
  "reloadWithFlags",
  "remoteType",
  "removeProgressListener",
  "resumeMedia",
  "sessionHistory",
  "startScroll",
  "stop",
  "stopScroll",
  "tabHasCustomZoom",
  "textZoom",
  "unmute",
  "userTypedClear",
  "userTypedValue",
  "webProgress",
];

/**
 * @param {Element[]} items
 * @param {(item: Element) => number} rank
 * @returns {Set<Element>} a longest run of `items`, in their order, whose
 *   ranks rise.
 */
function longestRising(items, rank) {
  // Patience sorting: `tails[k]` ends the run of length k + 1 with the
  // lowest last rank seen so far.
  const tails = [];
  const previous = new Map();
  for (const item of items) {
    let low = 0;
    let high = tails.length;
    while (low < high) {
      const mid = (low + high) >> 1;
      if (rank(tails[mid]) < rank(item)) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    previous.set(item, low ? tails[low - 1] : null);
    tails[low] = item;
  }
  const run = new Set();
  for (let item = tails.at(-1); item; item = previous.get(item)) {
    run.add(item);
  }
  return run;
}

/**
 * Defines `<sval-tab>` and `<sval-tabs>` in `win`, which must be done with
 * the window's own `XULElement`.
 *
 * @param {Window} win
 */
function defineElements(win) {
  if (win.customElements.get("sval-tab")) {
    return;
  }

  /** One tab of the window's model. */
  class SvalTab extends win.XULElement {
    constructor() {
      super();
      this.closing = false;
      this.muteReason = undefined;
      this.linkedBrowser = null;
      this.permanentKey = null;
      this.openerTab = null;
      this.successor = null;
      this.predecessors = new Set();
      this._tPos = -1;
      this._lastAccessed = Date.now();
      this._lastSeenActive = 0;
    }

    /** Called by kept Firefox code that builds tabs in a batch. */
    initialize() {}

    get #model() {
      return this.documentGlobal.gBrowser;
    }

    get container() {
      return this.#model.tabContainer;
    }

    get linkedPanel() {
      return this.getAttribute("linkedpanel") || "";
    }

    set linkedPanel(id) {
      this.setAttribute("linkedpanel", id);
    }

    get label() {
      return this.getAttribute("label") || "";
    }

    set label(label) {
      this.setAttribute("label", label);
    }

    get image() {
      return this.getAttribute("image") || "";
    }

    get selected() {
      return this.getAttribute("selected") == "true";
    }

    set _selected(selected) {
      if (selected) {
        this.setAttribute("selected", "true");
      } else {
        this.removeAttribute("selected");
      }
    }

    /** Whether the tab is a pin's page. */
    get pinned() {
      return isPin(this);
    }

    get multiselected() {
      return false;
    }

    get splitview() {
      return this.parentNode?.localName == "sval-split-view"
        ? this.parentNode
        : null;
    }

    get isOpen() {
      return this.isConnected && !this.closing;
    }

    get visible() {
      return this.isOpen && !this.hidden;
    }

    get elementIndex() {
      return this.#model.visibleTabs.indexOf(this);
    }

    get muted() {
      return this.hasAttribute("muted");
    }

    get soundPlaying() {
      return this.hasAttribute("soundplaying");
    }

    get pictureinpicture() {
      return this.hasAttribute("pictureinpicture");
    }

    get activeMediaBlocked() {
      return this.hasAttribute("activemedia-blocked");
    }

    get userContextId() {
      return this.hasAttribute("usercontextid")
        ? parseInt(this.getAttribute("usercontextid"))
        : 0;
    }

    get undiscardable() {
      return this.hasAttribute("undiscardable");
    }

    set undiscardable(value) {
      this.#toggle("undiscardable", value);
    }

    get attention() {
      return this.hasAttribute("attention");
    }

    set attention(value) {
      this.#toggle("attention", value);
    }

    #toggle(name, value) {
      if (!!value == this.hasAttribute(name)) {
        return;
      }
      this.toggleAttribute(name, !!value);
      this.#model._tabAttrModified(this, [name]);
    }

    get isEmpty() {
      if (this.hasAttribute("busy")) {
        return false;
      }
      const browser = this.linkedBrowser;
      const global = this.documentGlobal;
      return (
        global.isBlankPageURL(browser.currentURI.spec) &&
        global.BrowserUIUtils.checkEmptyPageOrigin(browser) &&
        !browser.canGoForward &&
        !browser.canGoBack
      );
    }

    get lastAccessed() {
      return this.selected ? Date.now() : this._lastAccessed;
    }

    updateLastAccessed(date) {
      this._lastAccessed = date || Date.now();
    }

    /**
     * When the user last saw this tab: now for the selected tab of the
     * window in front, else when it last was, else when Sval started.
     *
     * @returns {number}
     */
    get lastSeenActive() {
      if (
        this.selected &&
        this.documentGlobal ==
          lazy.BrowserWindowTracker.getTopWindow({ allowPopups: true })
      ) {
        return Date.now();
      }
      return this._lastSeenActive || this.container.startupTime;
    }

    updateLastSeenActive() {
      this._lastSeenActive = Date.now();
    }

    toggleMuteAudio(reason) {
      const browser = this.linkedBrowser;
      const mute = !this.muted;
      if (this.linkedPanel) {
        if (mute) {
          browser.mute();
        } else {
          browser.unmute();
        }
      }
      this.toggleAttribute("muted", mute);
      this.muteReason = reason || null;
      this.#model._tabAttrModified(this, ["muted"]);
    }

    resumeDelayedMedia() {
      if (this.activeMediaBlocked) {
        this.removeAttribute("activemedia-blocked");
        this.linkedBrowser.resumeMedia();
        this.#model._tabAttrModified(this, ["activemedia-blocked"]);
      }
    }

    setUserContextId(userContextId) {
      for (const node of [this, this.linkedBrowser]) {
        if (!node) {
          continue;
        }
        if (userContextId) {
          node.setAttribute("usercontextid", userContextId);
        } else {
          node.removeAttribute("usercontextid");
        }
      }
    }
  }

  /**
   * The window's tabs, in order, and the tabbox's `tabs`: toolkit's
   * `<tabbox>` selects through it a split's pane the user clicks, and
   * moves through it to the next or previous tab.
   */
  class SvalTabs extends win.XULElement {
    constructor() {
      super();
      this.startupTime = Services.startup.getStartupInfo().start.getTime();
    }

    get allTabs() {
      return Array.from(this.getElementsByTagName("sval-tab"));
    }

    get allSplitViews() {
      return Array.from(this.getElementsByTagName("sval-split-view"));
    }

    get selectedItem() {
      return this.documentGlobal.gBrowser.selectedTab;
    }

    set selectedItem(tab) {
      this.documentGlobal.gBrowser.selectedTab = tab;
    }

    get selectedIndex() {
      return this.selectedItem._tPos;
    }

    set selectedIndex(index) {
      this.selectedItem = this.allTabs[index];
    }

    /**
     * Selects the next or previous tab the window shows.
     *
     * @param {number} direction 1 for the next tab, -1 for the previous.
     * @param {boolean} wrap Whether to go round from one end to the other.
     */
    advanceSelectedTab(direction, wrap) {
      const tabs = this.visibleTabs;
      let at = tabs.indexOf(this.selectedItem) + direction;
      if (wrap) {
        at = (at + tabs.length) % tabs.length;
      }
      if (tabs[at]) {
        this.selectedItem = tabs[at];
      }
    }

    get openTabs() {
      return this.allTabs.filter(tab => !tab.closing);
    }

    get visibleTabs() {
      return this.allTabs.filter(tab => tab.visible);
    }

    get nonHiddenTabs() {
      return this.visibleTabs;
    }

    /**
     * The panel that shows `tab`, as `AsyncTabSwitcher` asks.
     *
     * @param {Element} tab
     * @returns {Element|null}
     */
    getRelatedElement(tab) {
      return tab?.linkedPanel
        ? this.ownerDocument.getElementById(tab.linkedPanel)
        : null;
    }

    get emptyTabTitle() {
      const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(
        this.documentGlobal
      );
      const title =
        this.documentGlobal.gBrowser.tabLocalization.formatValueSync(
          isPrivate
            ? "tabbrowser-empty-private-tab-title"
            : "tabbrowser-empty-tab-title"
        );
      emptyTitles.set(this, title);
      return title;
    }
  }

  /**
   * A split: tabs shown side by side, its children in pane order, in the
   * window's tab order where its first pane is. Which tabs it holds is the
   * window's showing of a split node of the Workspace tree, which the
   * window's tab observer (`SvalTabs`) makes and ends from the tree. A
   * change a caller asks for through these methods is written to the tree
   * first, and the split changes once the write lands (`setTreeWriter`).
   */
  class SvalSplitView extends win.XULElement {
    get #model() {
      return this.documentGlobal.gBrowser;
    }

    get container() {
      return this.#model.tabContainer;
    }

    get tabs() {
      return Array.from(this.children);
    }

    get splitViewId() {
      return parseInt(this.getAttribute("splitviewid"));
    }

    set splitViewId(id) {
      this.setAttribute("splitviewid", id);
    }

    get hasActiveTab() {
      return this.tabs.some(tab => tab.selected);
    }

    get visible() {
      return this.tabs.every(tab => tab.visible);
    }

    get pinned() {
      return false;
    }

    get multiselected() {
      return false;
    }

    /** The panels of the tabs it holds, in pane order. */
    get panels() {
      return this.tabs
        .map(tab => this.ownerDocument.getElementById(tab.linkedPanel))
        .filter(Boolean);
    }

    /**
     * Adds `tabs` to the split, after its panes or in the place of the pane
     * at `options.indexOfReplacedTab`, which stays beside them until it
     * closes. A tab of another window moves here first.
     *
     * @param {Element[]} tabs
     * @param {object} [options]
     * @param {number} [options.indexOfReplacedTab]
     * @param {object} [options.metricsContext] Carried by each `TabMove`.
     */
    addTabs(tabs, options) {
      this.#model._addToSplitView(this, tabs, options);
    }

    /**
     * Puts `newTab` in the place of `tab`, which closes, as the picker does
     * with the tab the user picks.
     *
     * @param {Element} tab
     * @param {Element} newTab
     */
    replaceTab(tab, newTab) {
      this.#model._replaceSplitPane(this, tab, newTab);
    }

    /**
     * Takes every tab out of the split, in its place and order, and closes
     * a pane still showing the picker, which the user never filled.
     */
    unsplitTabs() {
      this.#model._unsplit(this);
    }

    /** Turns the panes' order round. */
    reverseTabs() {
      this.#model._reverseSplitView(this);
    }

    /** Closes every tab of the split. */
    close() {
      this.#model.removeTabs(this.tabs);
    }

    /**
     * Lets the rightmost panel take the room the others leave, as a
     * splitter being dragged asks.
     */
    resetRightPanelWidth() {
      const panel = this.panels.at(-1);
      panel?.removeAttribute("width");
      panel?.style.removeProperty("width");
    }
  }

  win.customElements.define("sval-tab", SvalTab);
  win.customElements.define("sval-tabs", SvalTabs);
  win.customElements.define("sval-split-view", SvalSplitView);
}

/**
 * Hears one tab's page and keeps the tab's own state with it: busy, its
 * label from the title, the open-tab list the address bar searches, and the
 * model's progress listeners.
 */
class TabProgress {
  /**
   * @param {SvalTabBrowser} model
   * @param {Element} tab
   * @param {Element} browser
   * @param {object} [options]
   * @param {boolean} [options.blank] Whether the browser starts on the
   *   initial about:blank, whose load no one is told of.
   * @param {number} [options.stateFlags] What the browser's last state was,
   *   carried across a swap or remoteness change.
   */
  constructor(model, tab, browser, { blank = false, stateFlags = 0 } = {}) {
    this.model = model;
    this.tab = tab;
    this.browser = browser;
    this.blank = blank;
    this._stateFlags = stateFlags;
    this._status = 0;
    this._message = "";
    this._totalProgress = 0;
    this.requests = 0;
    this.filter = Cc[
      "@mozilla.org/appshell/component/browser-status-filter;1"
    ].createInstance(Ci.nsIWebProgress);
    this.filter.addProgressListener(this, Ci.nsIWebProgress.NOTIFY_ALL);
    browser.webProgress.addProgressListener(
      this.filter,
      Ci.nsIWebProgress.NOTIFY_ALL
    );
  }

  /** Stops hearing the browser. */
  stop() {
    try {
      this.browser.webProgress?.removeProgressListener(this.filter);
    } catch {
      // A browser already torn down has no listeners left to remove.
    }
    this.filter.removeProgressListener(this);
    this.model = null;
  }

  #tell(method, args, { global = true, tabs = true } = {}) {
    return this.model._callProgressListeners(
      this.browser,
      method,
      args,
      global,
      tabs
    );
  }

  /**
   * Whether the load `request` belongs to shows as busy on the tab.
   *
   * @param {nsIRequest} request
   * @returns {boolean}
   */
  #showsProgress(request) {
    return !(
      this.blank ||
      (request instanceof Ci.nsIChannel &&
        request.originalURI.schemeIs("about"))
    );
  }

  #isInitialBlank(webProgress, stateFlags, location) {
    if (!this.blank || !webProgress.isTopLevel) {
      return false;
    }
    if (stateFlags & STATE_STOP && this.requests == 0 && !location) {
      return true;
    }
    return location?.spec == "about:blank";
  }

  onProgressChange(webProgress, request, curSelf, maxSelf, curTotal, maxTotal) {
    this._totalProgress = maxTotal ? curTotal / maxTotal : 0;
    if (!this.#showsProgress(request)) {
      return;
    }
    if (this._totalProgress && this.tab.hasAttribute("busy")) {
      this.tab.setAttribute("progress", "true");
      this.model._tabAttrModified(this.tab, ["progress"]);
    }
    this.#tell("onProgressChange", [
      webProgress,
      request,
      curSelf,
      maxSelf,
      curTotal,
      maxTotal,
    ]);
  }

  onProgressChange64(...args) {
    return this.onProgressChange(...args);
  }

  onStateChange(webProgress, request, stateFlags, status) {
    if (!request || !this.model) {
      return;
    }
    const { tab, browser, model } = this;
    const win = model.documentGlobal;
    let location, originalLocation;
    try {
      request.QueryInterface(Ci.nsIChannel);
      location = request.URI;
      originalLocation = request.originalURI;
    } catch {
      // A request that is no channel carries no address.
    }
    const initialBlank = this.#isInitialBlank(
      webProgress,
      stateFlags,
      location
    );
    if (
      (initialBlank &&
        stateFlags & STATE_STOP &&
        stateFlags & STATE_IS_NETWORK) ||
      (!initialBlank && this.blank)
    ) {
      this.blank = false;
    }

    if (stateFlags & STATE_START && stateFlags & STATE_IS_NETWORK) {
      this.requests++;
      if (webProgress.isTopLevel) {
        // A start page loading in a window that opened on it is no load the
        // user asked for, and leaves the address bar alone.
        const startPage =
          originalLocation &&
          win.gInitialPages.includes(originalLocation.spec) &&
          originalLocation.spec != "about:blank" &&
          browser.initialPageLoadedFromUserAction != originalLocation.spec &&
          browser.currentURI?.spec == "about:blank";
        if (!startPage) {
          browser.urlbarChangeTracker.startedLoad();
          // A first load nobody on the web asked for shows its address on
          // the tab and in the address bar while it loads.
          if (
            browser.browsingContext.sessionHistory?.count === 0 &&
            (browser.initiatedFromNonWebControlled ||
              win.BrowserUIUtils.checkEmptyPageOrigin(
                browser,
                originalLocation
              ))
          ) {
            model.setInitialTabTitle(tab, originalLocation.spec, {
              isURL: true,
            });
            browser.browsingContext.nonWebControlledLoadingURI =
              originalLocation;
            if (tab.selected && !model.userTypedValue) {
              win.gURLBar.setURI();
            }
          }
        }
        delete browser.initialPageLoadedFromUserAction;
        delete browser.initiatedFromNonWebControlled;
        tab.removeAttribute("crashed");
      }
      if (this.#showsProgress(request)) {
        if (!(stateFlags & STATE_RESTORING) && webProgress.isTopLevel) {
          tab.setAttribute("busy", "true");
          model._tabAttrModified(tab, ["busy"]);
        }
        if (tab.selected) {
          model._isBusy = true;
        }
      }
    } else if (stateFlags & STATE_STOP && stateFlags & STATE_IS_NETWORK) {
      this.requests = 0;
      const changed = [];
      for (const name of ["busy", "progress"]) {
        if (tab.hasAttribute(name)) {
          tab.removeAttribute(name);
          changed.push(name);
        }
      }
      if (webProgress.isTopLevel) {
        if (!Components.isSuccessCode(status) && !tab.isEmpty) {
          browser.userTypedValue = null;
          if (
            tab.selected &&
            status != Cr.NS_BINDING_CANCELLED_OLD_LOAD &&
            !browser.isNavigating
          ) {
            win.gURLBar.setURI();
          }
        } else if (Components.isSuccessCode(status)) {
          browser.urlbarChangeTracker?.finishedLoad();
        }
      }
      const forgetsIcon =
        !browser.mIconURL &&
        !initialBlank &&
        !(originalLocation?.spec in PAGE_ICONS);
      if (forgetsIcon && tab.hasAttribute("image")) {
        tab.removeAttribute("image");
        changed.push("image");
      } else if (!forgetsIcon) {
        model.setDefaultIcon(tab, browser.documentURI);
      }
      if (location?.scheme == "keyword") {
        browser.userTypedValue = null;
      }
      if (tab.selected) {
        model._isBusy = false;
      }
      if (changed.length) {
        model._tabAttrModified(tab, changed);
      }
    }

    if (initialBlank) {
      this.#tell("onUpdateCurrentBrowser", [stateFlags, status, "", 0], {
        tabs: false,
      });
    } else {
      this.#tell("onStateChange", [webProgress, request, stateFlags, status], {
        tabs: false,
      });
    }
    this.#tell("onStateChange", [webProgress, request, stateFlags, status], {
      global: false,
    });
    if (stateFlags & (STATE_START | STATE_STOP)) {
      this._message = "";
      this._totalProgress = 0;
    }
    this._stateFlags = stateFlags;
    this._status = status;
  }

  onLocationChange(webProgress, request, location, flags) {
    if (!this.model) {
      return;
    }
    const { tab, browser, model } = this;
    const topLevel = webProgress.isTopLevel;
    const sameDocument = !!(
      flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT
    );
    if (topLevel) {
      const reload = !!(
        flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_RELOAD
      );
      const errorPage = !!(
        flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_ERROR_PAGE
      );
      if (
        browser.didStartLoadSinceLastUserTyping() ||
        (errorPage && location.spec != "about:blank") ||
        (sameDocument && browser.isNavigating) ||
        (sameDocument && !browser.userTypedValue)
      ) {
        browser.userTypedValue = null;
      }
      if (errorPage && tab.hasAttribute("busy")) {
        tab.removeAttribute("busy");
        model._tabAttrModified(tab, ["busy"]);
      }
      if (!sameDocument) {
        if (tab.hasAttribute("soundplaying")) {
          lazy.clearTimeout(tab._soundPlayingAttrRemovalTimer);
          tab._soundPlayingAttrRemovalTimer = 0;
          tab.removeAttribute("soundplaying");
          model._tabAttrModified(tab, ["soundplaying"]);
        }
        if (tab.muted) {
          browser.mute();
        }
        if (model.isFindBarInitialized(tab)) {
          const findBar = model.getCachedFindBar(tab);
          if (findBar.findMode != findBar.FIND_NORMAL) {
            findBar.close();
          }
        }
        if (!reload) {
          model.setTabTitle(tab);
        }
        if (!tab.hasAttribute("pending") && webProgress.isLoadingDocument) {
          browser.mIconURL = null;
        }
        // A load the browser itself started begins a new run of related
        // tabs, which open after it from here on.
        if (!reload && webProgress.isLoadingDocument) {
          const history = browser.browsingContext?.sessionHistory;
          const entry =
            history?.index && history.count
              ? history.getEntryAtIndex(history.index)
              : null;
          if (entry?.triggeringPrincipal?.isSystemPrincipal) {
            model.clearRelatedTabs();
          }
        }
        if (
          request instanceof Ci.nsIChannel &&
          !model.documentGlobal.isBlankPageURL(request.originalURI.spec)
        ) {
          browser.originalURI = request.originalURI;
        }
      }
      model._registerOpenPage(browser, location);
      if (tab != model.selectedTab) {
        const cached = model._tabLayerCache.indexOf(tab);
        if (cached != -1) {
          model._tabLayerCache.splice(cached, 1);
          model._getSwitcher().cleanUpTabAfterEviction(tab);
        }
      }
    }
    if (!this.blank || browser.hasContentOpener) {
      this.#tell("onLocationChange", [webProgress, request, location, flags]);
      if (topLevel && !sameDocument) {
        this.#tell("onContentBlockingEvent", [webProgress, null, 0, true]);
      }
    }
    if (topLevel) {
      browser.lastURI = location;
      browser.lastLocationChange = Date.now();
    }
  }

  onStatusChange(webProgress, request, status, message) {
    if (this.blank || !this.model) {
      return;
    }
    this.#tell("onStatusChange", [webProgress, request, status, message]);
    this._message = message;
  }

  onSecurityChange(webProgress, request, state) {
    if (this.model) {
      this.#tell("onSecurityChange", [webProgress, request, state]);
    }
  }

  onContentBlockingEvent(webProgress, request, event) {
    if (this.model) {
      this.#tell("onContentBlockingEvent", [webProgress, request, event]);
    }
  }

  onRefreshAttempted(webProgress, uri, delay, sameURI) {
    return this.model
      ? this.#tell("onRefreshAttempted", [webProgress, uri, delay, sameURI])
      : true;
  }
}
TabProgress.prototype.QueryInterface = ChromeUtils.generateQI([
  "nsIWebProgressListener",
  "nsIWebProgressListener2",
  "nsISupportsWeakReference",
]);

/** A browser window's tab model, bound as `window.gBrowser`. */
export class SvalTabBrowser {
  #win;
  #doc;
  #tabForBrowser = new WeakMap();
  /** @type {Map<Element, TabProgress>} */
  #progress = new Map();
  #progressListeners = [];
  #tabsProgressListeners = [];
  #lastRelatedTab = new WeakMap();
  #windowIsClosing = false;
  /**
   * The split shown, and the tabs it showed then.
   *
   * @type {Element|null}
   */
  #activeSplit = null;
  #shownPanes = [];
  #splitCheckQueued = false;
  #treeWriter = null;
  #panelCount = 0;
  #notificationBoxCount = 0;
  #titles = null;

  /** @type {AsyncTabSwitcher|null} */
  _switcher = null;
  _tabLayerCache = [];
  _printPreviewBrowsers = new Set();
  _removingTabs = new Set();
  _isBusy = false;
  /** True while a switch is being asked for, within `#select`. */
  _asyncTabSwitching = false;
  _awaitingCaretPrompt = false;
  _selectedTab = null;
  _selectedBrowser = null;
  _lastFindValue = "";
  tabAnimationsInProgress = 0;
  preloadedBrowser = null;

  /**
   * A private window's jar, which every tab it opens takes, and the jar of
   * the Workspace a window shows, which Sval sets
   * (`SvalWorkspaceJar`). Unset, a new tab takes the shared jar.
   *
   * @type {number|undefined}
   */
  defaultUserContextId = undefined;

  /**
   * The tab model of `window`, which is how every Sval module reaches a
   * window's tabs. A window with none is no browser window.
   *
   * @param {?Window} window
   * @returns {?SvalTabBrowser}
   */
  static of(window) {
    return window?.gBrowser ?? null;
  }

  /**
   * Binds `window`'s tab model as its `gBrowser`, while its document loads
   * and before anything asks for its tabs (`browser-window-domcontentloaded-tabbrowser`).
   *
   * @param {Window} window
   */
  static create(window) {
    window.gBrowser = new SvalTabBrowser(window);
    window.gBrowser.init();
  }

  /**
   * Tears down `window`'s tab model as the window unloads
   * (`browser-window-unload-tabbrowser`).
   *
   * @param {Window} window
   */
  static destroy(window) {
    window.gBrowser.destroy();
  }

  constructor(win) {
    this.#win = win;
    this.#doc = win.document;
    this.documentGlobal = win;
    this.ownerDocument = win.document;
    defineElements(win);
    ChromeUtils.defineLazyGetter(
      this,
      "tabLocalization",
      () =>
        new win.Localization(
          ["browser/tabbrowser.ftl", "branding/brand.ftl"],
          true
        )
    );
  }

  /**
   * Firefox's own modules tabbrowser carries as members, which kept code
   * reaches through `gBrowser`.
   */
  get UrlbarProviderOpenTabs() {
    return lazy.UrlbarProviderOpenTabs;
  }

  get TabStateFlusher() {
    return lazy.TabStateFlusher;
  }

  get AsyncTabSwitcher() {
    return lazy.AsyncTabSwitcher;
  }

  get PictureInPicture() {
    return lazy.PictureInPicture;
  }

  init() {
    const doc = this.#doc;
    this.tabbox = doc.getElementById("tabbrowser-tabbox");
    this.tabpanels = doc.getElementById("tabbrowser-tabpanels");
    // The deck waits for `AsyncTabSwitcher` to show a panel once its page
    // has painted.
    this.tabpanels.setAttribute("async", "true");
    this.tabContainer = doc.createXULElement("sval-tabs");
    this.tabContainer.id = "sval-tabs";
    this.tabContainer.hidden = true;
    this.tabbox.prepend(this.tabContainer);
    this.tabbox.setAttribute("tabcontainer", this.tabContainer.id);

    onLanguageChange(this.#win, () =>
      this.#onLanguageChange().catch(err =>
        SvalLog.error(
          `could not draw the titles again: ${SvalLog.errorName(err)}`
        )
      )
    );
    doc.addEventListener("keydown", this, { mozSystemGroup: true });
    doc.addEventListener("keypress", this, { mozSystemGroup: true });
    doc.addEventListener("visibilitychange", this);
    for (const type of ["framefocusrequested", "activate", "deactivate"]) {
      this.#win.addEventListener(type, this);
    }
    doc.getElementById("splitViewCommands").addEventListener("command", this);
    this.#setupInitialTab();
    // The window's title is the page's, which the tab model sets from here
    // on.
    doc.querySelector("title")?.removeAttribute("data-l10n-id");
    this.#listen();
  }

  destroy() {
    this.#doc.removeEventListener("keydown", this, { mozSystemGroup: true });
    this.#doc.removeEventListener("keypress", this, { mozSystemGroup: true });
    this.#doc.removeEventListener("visibilitychange", this);
    for (const type of ["framefocusrequested", "activate", "deactivate"]) {
      this.#win.removeEventListener(type, this);
    }
    this.#doc
      .getElementById("splitViewCommands")
      .removeEventListener("command", this);
    for (const tab of this.tabs) {
      this._registerOpenPage(tab.linkedBrowser, null);
      this.#stopHearing(tab);
    }
    this._switcher?.destroy();
  }

  // ---------------------------------------------------------- enumeration

  get tabs() {
    return this.tabContainer.allTabs;
  }

  get openTabs() {
    return this.tabContainer.openTabs;
  }

  get visibleTabs() {
    return this.tabContainer.visibleTabs;
  }

  get nonHiddenTabs() {
    return this.tabContainer.visibleTabs;
  }

  get browsers() {
    return this.tabs.map(tab => tab.linkedBrowser);
  }

  get pinnedTabCount() {
    return this.tabs.filter(tab => tab.pinned).length;
  }

  /**
   * The tab's Pin (pins spec §8.1): a pin of its page at the end of the
   * pins row, synced as every pin is, with the tab as its page. A tab the
   * Pin command is not offered for, as a page of no web site or a split's
   * pane, stays as it is.
   *
   * @param {Element} tab
   * @returns {Promise<boolean>} whether the tab is pinned.
   */
  async pinTab(tab) {
    const panel = this.#win.SvalPanel;
    // A Peek shows no pins, and its panel never starts.
    if (tab.pinned || !panel || lazy.isPeek(this.#win)) {
      return tab.pinned;
    }
    // A window an extension just opened files its tabs once its panel has
    // started.
    await panel.started;
    const { observer, pins } = panel;
    if (!observer || !pins || tab.closing) {
      return tab.pinned;
    }
    // The command reads the tab's node, which holds the page's address once
    // its commit is written and the panel has read the tree back.
    if (!pins.canPin(observer.nodeIdFor(tab))) {
      await observer.settled();
      await panel.refresh();
    }
    const id = observer.nodeIdFor(tab);
    if (!tab.closing && !tab.pinned && pins.canPin(id)) {
      await pins.pinTab(id);
    }
    return tab.pinned;
  }

  /**
   * The pin's Unpin for a pin's page: the pin goes, and its page becomes
   * a tab at the top of the tab list (pins-root spec §6).
   *
   * @param {Element} tab
   * @returns {Promise<void>}
   */
  async unpinTab(tab) {
    const guid = pinGuidOf(tab);
    if (guid) {
      await this.#win.SvalPanel?.pins?.unpinGuid(guid);
    }
  }

  /**
   * Keeps the pins' pages first in the window's order: a page just pinned
   * goes to the end of them, and one unpinned to just after them, as
   * Firefox's `pinTab` and `unpinTab` move a tab.
   *
   * @param {Element} tab
   */
  #pinnedChanged(tab) {
    const count = this.pinnedTabCount;
    if (tab.pinned ? tab._tPos >= count : tab._tPos < count) {
      this.moveTabTo(tab, { tabIndex: tab.pinned ? count - 1 : count });
    }
  }

  get splitViews() {
    return this.tabContainer.allSplitViews;
  }

  /** The split the selected tab is in, while it shows. */
  get activeSplitView() {
    return this.#activeSplit;
  }

  get splitViewBrowsers() {
    return this.#activeSplit
      ? this.#activeSplit.tabs.map(tab => tab.linkedBrowser)
      : [];
  }

  get selectedTabs() {
    return [this.selectedTab];
  }

  get multiSelectedTabsCount() {
    return 0;
  }

  isTab(element) {
    return element?.localName == "sval-tab";
  }

  isSplitViewWrapper(element) {
    return element?.localName == "sval-split-view";
  }

  /**
   * @param {Element} browser
   * @returns {Element|undefined} undefined for a browser in no tab, as an
   *   extension's popup is: ext-menus.js hands the answer to the
   *   extension's listener, which reads no tab as undefined.
   */
  getTabForBrowser(browser) {
    return this.#tabForBrowser.get(browser);
  }

  getBrowserForTab(tab) {
    return tab.linkedBrowser;
  }

  getBrowserAtIndex(index) {
    return this.tabs[index]?.linkedBrowser ?? null;
  }

  getBrowserForOuterWindowID(id) {
    return this.browsers.find(browser => browser.outerWindowID == id) ?? null;
  }

  getPanel(browser) {
    return this.getBrowserContainer(browser).parentNode;
  }

  getBrowserContainer(browser) {
    return (browser || this.selectedBrowser).parentNode.parentNode;
  }

  addEventListener(...args) {
    this.tabpanels.addEventListener(...args);
  }

  removeEventListener(...args) {
    this.tabpanels.removeEventListener(...args);
  }

  dispatchEvent(...args) {
    return this.tabpanels.dispatchEvent(...args);
  }

  // ------------------------------------------------------------ selection

  get selectedTab() {
    return this._selectedTab;
  }

  set selectedTab(tab) {
    if (
      !tab ||
      tab == this._selectedTab ||
      tab.closing ||
      !this.tabs.includes(tab) ||
      this.#win.gSharedTabWarning?.willShowSharedTabWarning(tab) ||
      this.#doc.documentElement.hasAttribute("window-modal-open")
    ) {
      return;
    }
    this.#select(tab);
  }

  /**
   * The tab whose page is on screen, an open Quick Peek's or else the
   * selected tab, for the commands that act on the page the user sees.
   *
   * @returns {Element}
   */
  get frontTab() {
    return lazy.SvalQuickPeek.activeTab(this.#win);
  }

  get selectedBrowser() {
    return this._selectedBrowser;
  }

  get selectedBrowsers() {
    const browsers = this.splitViewBrowsers;
    return browsers.length ? browsers : [this._selectedBrowser];
  }

  selectTabAtIndex(index, event) {
    const tabs = this.visibleTabs;
    if (index < 0) {
      index = Math.max(0, index + tabs.length);
    }
    this.selectedTab = tabs[Math.min(index, tabs.length - 1)];
    if (event) {
      event.preventDefault();
      event.stopPropagation();
    }
  }

  /**
   * Makes `tab` the selected tab: its record and browser become the
   * model's, the switcher shows its page once it has painted, and callers
   * hear of it as they would from tabbrowser.
   *
   * @param {Element} newTab
   * @param {object} [options]
   * @param {boolean} [options.previousLeaves] Whether the tab selected before
   *   is closing or moving to another window, so nobody picked `newTab`.
   */
  #select(newTab, { previousLeaves = false } = {}) {
    const win = this.#win;
    const oldTab = this._selectedTab;
    const oldBrowser = this._selectedBrowser;
    const newBrowser = newTab.linkedBrowser;
    win.gURLBar?.saveSelectionStateForBrowser(oldBrowser);

    this._insertBrowser(newTab);
    this.tabpanels.selectedPanel = this.getPanel(newBrowser);
    this._asyncTabSwitching = true;
    this._getSwitcher().requestTab(newTab);
    this._asyncTabSwitching = false;
    this.#doc.commandDispatcher.lock();

    this.#lastRelatedTab = new WeakMap();
    oldTab._selected = false;
    newTab._selected = true;
    this._selectedTab = newTab;
    this._selectedBrowser = newBrowser;
    this.showTab(newTab);
    this.appendStatusPanel();
    this._updateVisibleNotificationBox(newBrowser);

    const blocker = newBrowser.popupAndRedirectBlocker;
    if (
      oldBrowser.popupAndRedirectBlocker?.getBlockedPopupCount() !=
      blocker?.getBlockedPopupCount()
    ) {
      blocker.sendObserverUpdateBlockedPopupsEvent();
    }
    if (
      oldBrowser.popupAndRedirectBlocker?.isRedirectBlocked() !=
      blocker?.isRedirectBlocked()
    ) {
      blocker.sendObserverUpdateBlockedRedirectEvent();
    }

    this.#tellSelected(newBrowser);
    newTab.updateLastAccessed();
    oldTab.updateLastAccessed();
    if (win == lazy.BrowserWindowTracker.getTopWindow()) {
      newTab.updateLastSeenActive();
      oldTab.updateLastSeenActive();
    }
    const oldFindBar = oldTab._findBar;
    if (
      oldFindBar &&
      oldFindBar.findMode == oldFindBar.FIND_NORMAL &&
      !oldFindBar.hidden
    ) {
      this._lastFindValue = oldFindBar._findField.value;
    }
    this.updateTitlebar();
    newTab.removeAttribute("titlechanged");
    newTab.attention = false;
    newBrowser.unselectedTabHover?.(false);

    const busy = newTab.hasAttribute("busy");
    if (busy != this._isBusy) {
      this._isBusy = busy;
      this._callProgressListeners(
        null,
        "onStateChange",
        [
          newBrowser.webProgress,
          null,
          (busy ? STATE_START : STATE_STOP) | STATE_IS_NETWORK,
          0,
        ],
        true,
        false
      );
    }

    this.#announceSelect(newTab, oldTab, previousLeaves);
    this.#showSplits();
  }

  /**
   * Fires `TabSelect` on `newTab` and the `selected` changes of both tabs.
   *
   * @param {Element} newTab
   * @param {Element} oldTab The tab selected before, `newTab` itself when
   *   the selected tab's page was replaced.
   * @param {boolean} [previousLeaves] As {@link #select} takes it.
   */
  #announceSelect(newTab, oldTab, previousLeaves = false) {
    newTab.dispatchEvent(
      new this.#win.CustomEvent("TabSelect", {
        bubbles: true,
        cancelable: false,
        detail: { previousTab: oldTab, previousLeaves },
      })
    );
    if (oldTab != newTab) {
      this._tabAttrModified(oldTab, ["selected"]);
      lazy.SvalMediaVideo.openAsTabIsLeft(oldTab);
    }
    this._tabAttrModified(newTab, ["selected"]);
  }

  /**
   * Tells the window's progress listeners about the page of the browser
   * just selected, as if it had loaded there.
   *
   * @param {Element} browser
   */
  #tellSelected(browser) {
    const { webProgress } = browser;
    this._callProgressListeners(
      null,
      "onLocationChange",
      [webProgress, null, browser.currentURI, 0, true],
      true,
      false
    );
    if (browser.securityUI) {
      this._callProgressListeners(
        null,
        "onSecurityChange",
        [webProgress, null, browser.securityUI.state],
        true,
        false
      );
      this._callProgressListeners(
        null,
        "onContentBlockingEvent",
        [webProgress, null, browser.getContentBlockingEvents(), true],
        true,
        false
      );
    }
    const progress = this.#progress.get(this.getTabForBrowser(browser));
    if (progress?._stateFlags) {
      this._callProgressListeners(
        null,
        "onUpdateCurrentBrowser",
        [
          progress._stateFlags,
          progress._status,
          progress._message,
          progress._totalProgress,
        ],
        true,
        false
      );
    }
  }

  /**
   * Re-announces the selected tab, after a swap or remoteness change
   * replaced what it shows. Callers that keep state per tab read it again
   * on `TabSelect`: an extension's toolbar button shows the state it set
   * for a tab moved into a new window this way.
   */
  updateCurrentBrowser() {
    this.#tellSelected(this.selectedBrowser);
    this.updateTitlebar();
    this.#announceSelect(this.selectedTab, this.selectedTab);
  }

  _getSwitcher() {
    this._switcher ??= new lazy.AsyncTabSwitcher(this);
    return this._switcher;
  }

  /**
   * Calls `then` once the tab switch under way has finished, at once when
   * none is. A switch to a tab whose page is not yet shown ends after the
   * call that started it, and moves focus as it ends
   * (`AsyncTabSwitcher.updateDisplay`, `_adjustFocusAfterTabSwitch`), so a
   * caller that keeps focus elsewhere puts it back from here.
   *
   * @param {Function} then
   */
  afterTabSwitch(then) {
    if (!this._switcher) {
      then();
      return;
    }
    this.addEventListener("TabSwitchDone", () => then(), { once: true });
  }

  _adjustFocusBeforeTabSwitch(oldTab, newTab) {
    const { gURLBar } = this.#win;
    const doc = this.#doc;
    const oldBrowser = oldTab.linkedBrowser;
    const newBrowser = newTab.linkedBrowser;
    gURLBar.getBrowserState(oldBrowser).urlbarFocused = gURLBar.focused;
    if (this._asyncTabSwitching) {
      newBrowser._userTypedValueAtBeforeTabSwitch = newBrowser.userTypedValue;
    }
    if (this.isFindBarInitialized(oldTab)) {
      const findBar = this.getCachedFindBar(oldTab);
      oldTab._findBarFocused =
        !findBar.hidden && findBar._findField.getAttribute("focused") == "true";
    }
    const active = doc.activeElement;
    if (
      active != newBrowser &&
      !(gURLBar.getBrowserState(newBrowser).urlbarFocused && gURLBar.focused)
    ) {
      // Clears the focus so that `_adjustFocusAfterTabSwitch` can tell
      // whether something took it during the switch.
      active?.blur();
    }
  }

  _adjustFocusAfterTabSwitch(newTab) {
    const win = this.#win;
    const doc = this.#doc;
    const { gURLBar } = win;
    const newBrowser = newTab.linkedBrowser;
    if (newBrowser.hasAttribute("tabDialogShowing")) {
      newBrowser.tabDialogBox.focus();
      return;
    }
    if (gURLBar.getBrowserState(newBrowser).urlbarFocused) {
      const restore = () => this.#restoreAddressBar(newBrowser);
      if (doc.documentElement.hasAttribute("inDOMFullscreen")) {
        win.addEventListener("MozDOMFullscreen:Exited", restore, {
          once: true,
          wantsUntrusted: false,
        });
        return;
      }
      if (!win.fullScreen || newTab.isEmpty) {
        restore();
        return;
      }
    }
    if (
      win.gFindBarInitialized &&
      !win.gFindBar.hidden &&
      newTab._findBarFocused
    ) {
      win.gFindBar._findField.focus();
      return;
    }
    // Something the user focused during the switch keeps the focus.
    if (doc.activeElement != doc.body) {
      return;
    }
    Services.focus.setFocus(newBrowser, Services.focus.FLAG_NOSCROLL);
  }

  /**
   * Puts back the address bar's selection the tab had when it was left.
   * During a switch the address bar has yet to show the tab's address
   * (`onLocationChange` comes after), and showing it would undo the
   * selection, so it waits for that; text the user typed meanwhile, or
   * focus they moved, stays.
   *
   * @param {Element} browser
   */
  #restoreAddressBar(browser) {
    const { gURLBar } = this.#win;
    if (!this._asyncTabSwitching) {
      gURLBar.restoreSelectionStateForBrowser(browser);
      return;
    }
    browser._awaitingSetURI = true;
    const focused = this.#doc.activeElement;
    gURLBar.inputField.addEventListener(
      "SetURI",
      () => {
        delete browser._awaitingSetURI;
        const typedBefore = browser._userTypedValueAtBeforeTabSwitch;
        delete browser._userTypedValueAtBeforeTabSwitch;
        if (
          (browser.userTypedValue && browser.userTypedValue != typedBefore) ||
          focused != this.#doc.activeElement
        ) {
          return;
        }
        gURLBar.restoreSelectionStateForBrowser(browser);
      },
      { once: true }
    );
  }

  shouldActivateDocShell(browser) {
    if (this._switcher) {
      return this._switcher.shouldActivateDocShell(browser);
    }
    return (
      (this.selectedBrowsers.includes(browser) &&
        (!this.#doc.hidden || this.keepsPageShown(browser))) ||
      this._printPreviewBrowsers.has(browser) ||
      lazy.PictureInPicture.isOriginatingBrowser(browser)
    );
  }

  /**
   * Whether `browser`'s page stays shown while the window is minimised or
   * covered: the page an agent holds (`SvalAgentMarking`), whose work goes
   * on as in a window on screen.
   *
   * @param {Element} browser
   * @returns {boolean}
   */
  keepsPageShown(browser) {
    return !!browser?.hasAttribute("sval-agent-layer");
  }

  /**
   * Whether `browser`'s page shows over the selected tab, as a Quick
   * Peek's does; its own code keeps it active while it shows.
   *
   * @param {Element} browser
   * @returns {boolean}
   */
  showsOverTab(browser) {
    return !!this.getTabForBrowser(browser)?.hasAttribute("sval-quick-peek");
  }

  /** Applies the window's visibility to its pages again. */
  pagesShownChanged() {
    this.on_visibilitychange();
    this._switcher?.handleEvent({ type: "visibilitychange" });
  }

  warmupTab(tab) {
    this._getSwitcher().warmupTab(tab);
  }

  activateBrowserForPrintPreview(browser) {
    this._printPreviewBrowsers.add(browser);
    this._switcher?.activateBrowserForPrintPreview(browser);
    browser.docShellIsActive = true;
  }

  deactivatePrintPreviewBrowsers() {
    const browsers = this._printPreviewBrowsers;
    this._printPreviewBrowsers = new Set();
    for (const browser of browsers) {
      browser.docShellIsActive = this.shouldActivateDocShell(browser);
    }
  }

  setSuccessor(tab, successor) {
    if (tab.documentGlobal != this.#win) {
      throw new Error("Cannot set the successor of another window's tab");
    }
    if (successor == tab) {
      successor = null;
    }
    if (successor && successor.documentGlobal != this.#win) {
      throw new Error("Cannot set the successor to another window's tab");
    }
    tab.successor?.predecessors.delete(tab);
    tab.successor = successor;
    successor?.predecessors.add(tab);
  }

  replaceInSuccession(tab, other) {
    for (const predecessor of Array.from(tab.predecessors)) {
      this.setSuccessor(predecessor, other);
    }
  }

  /**
   * The tab the window shows once `tab` goes: its successor, else a pane
   * of its split, which is on screen beside it, else the tab seen last,
   * else its nearest visible neighbour.
   *
   * @param {Element} tab
   * @param {Element[]} [exclude] Tabs going with it.
   * @returns {Element|null}
   */
  _findTabToBlurTo(tab, exclude = []) {
    if (!tab.selected) {
      return null;
    }
    const excluded = new Set(exclude);
    if (tab.successor && !excluded.has(tab.successor)) {
      return tab.successor;
    }
    const panes = (tab.splitview?.tabs ?? []).filter(
      other => other != tab && other.visible && !excluded.has(other)
    );
    if (panes.length) {
      return (
        panes.find(other => other._tPos > tab._tPos) ??
        panes.findLast(other => other._tPos < tab._tPos)
      );
    }
    const lastSeen = lazy.tabAfterClose(tab, excluded);
    if (lastSeen) {
      return lastSeen;
    }
    const candidates = this.visibleTabs.filter(
      other => other != tab && !excluded.has(other)
    );
    return (
      candidates.find(other => other._tPos > tab._tPos) ??
      candidates.findLast(other => other._tPos < tab._tPos) ??
      null
    );
  }

  // ------------------------------------------------------- page shortcuts

  get currentURI() {
    return this.selectedBrowser.currentURI;
  }

  get contentPrincipal() {
    return this.selectedBrowser.contentPrincipal;
  }

  get contentTitle() {
    return this.selectedBrowser.contentTitle;
  }

  get webNavigation() {
    return this.selectedBrowser.webNavigation;
  }

  get webProgress() {
    return this.selectedBrowser.webProgress;
  }

  get securityUI() {
    return this.selectedBrowser.securityUI;
  }

  get sessionHistory() {
    return this.selectedBrowser.sessionHistory;
  }

  get canGoBack() {
    return this.selectedBrowser.canGoBack;
  }

  get canGoForward() {
    return this.selectedBrowser.canGoForward;
  }

  get docShell() {
    return this.selectedBrowser.docShell;
  }

  get finder() {
    return this.selectedBrowser.finder;
  }

  get fullZoom() {
    return this.selectedBrowser.fullZoom;
  }

  set fullZoom(value) {
    this.selectedBrowser.fullZoom = value;
  }

  get textZoom() {
    return this.selectedBrowser.textZoom;
  }

  set textZoom(value) {
    this.selectedBrowser.textZoom = value;
  }

  get userTypedValue() {
    return this.selectedBrowser.userTypedValue;
  }

  set userTypedValue(value) {
    this.selectedBrowser.userTypedValue = value;
  }

  goBack(requireUserInteraction) {
    return this.selectedBrowser.goBack(requireUserInteraction);
  }

  goForward(requireUserInteraction) {
    return this.selectedBrowser.goForward(requireUserInteraction);
  }

  gotoIndex(index) {
    return this.selectedBrowser.gotoIndex(index);
  }

  reload() {
    return this.selectedBrowser.reload();
  }

  reloadWithFlags(flags) {
    return this.frontTab.linkedBrowser.reloadWithFlags(flags);
  }

  stop() {
    return this.selectedBrowser.stop();
  }

  loadURI(uri, params) {
    return this.selectedBrowser.loadURI(uri, params);
  }

  fixupAndLoadURIString(uriString, params) {
    return this.selectedBrowser.fixupAndLoadURIString(uriString, params);
  }

  reloadTab(tab) {
    const browser = tab.linkedBrowser;
    // A lazy tab's browser loads its page once inserted (`SSTabRestoring`).
    if (!tab.linkedPanel) {
      this._insertBrowser(tab);
      return;
    }
    browser.reload();
  }

  reloadTabs(tabs) {
    for (const tab of tabs) {
      this.reloadTab(tab);
    }
  }

  // -------------------------------------------------------------- opening

  addWebTab(uri, params = {}) {
    if (!params.triggeringPrincipal) {
      params.triggeringPrincipal =
        Services.scriptSecurityManager.createNullPrincipal({
          userContextId: params.userContextId,
        });
    }
    if (params.triggeringPrincipal.isSystemPrincipal) {
      throw new Error(
        "System principal should never be passed into addWebTab()"
      );
    }
    return this.addTab(uri, params);
  }

  addTrustedTab(uri, options = {}) {
    options.triggeringPrincipal =
      Services.scriptSecurityManager.getSystemPrincipal();
    return this.addTab(uri, options);
  }

  /**
   * Opens a tab and returns it with its browser, its `TabOpen` fired, as
   * every opener's caller uses the tab straight away.
   *
   * @param {string} uriString
   * @param {object} [options] As tabbrowser's `addTab` takes them.
   * @returns {Element|null}
   */
  addTab(uriString, options = {}) {
    let {
      allowInheritPrincipal,
      allowThirdPartyFixup,
      bulkOrderedOpen,
      charset,
      createLazyBrowser,
      eventDetail,
      focusUrlBar,
      forceNotRemote,
      forceAllowDataURI,
      fromExternal,
      inBackground = true,
      isCaptivePortalTab,
      elementIndex,
      tabIndex,
      lazyTabTitle,
      name,
      noInitialLabel,
      openWindowInfo,
      openerBrowser,
      originPrincipal,
      originStoragePrincipal,
      ownerTab,
      postData,
      preferredRemoteType,
      referrerInfo,
      relatedToCurrent,
      initialBrowsingContextGroupId,
      triggeringPrincipal,
      userContextId,
      policyContainer,
      skipLoad = createLazyBrowser,
      insertTab = true,
      globalHistoryOptions,
      triggeringRemoteType,
      schemelessInput,
      hasValidUserGestureActivation = false,
      textDirectiveUserActivation = false,
      svalKeepJar = false,
    } = options;
    if (!triggeringPrincipal) {
      throw new Error(
        "Required argument triggeringPrincipal missing within addTab"
      );
    }
    const win = this.#win;
    ownerTab ??= inBackground ? null : this.selectedTab;
    relatedToCurrent ??= !!referrerInfo?.originalReferrer;
    const openerTab =
      (openerBrowser && this.getTabForBrowser(openerBrowser)) ||
      (relatedToCurrent && this.selectedTab) ||
      null;
    userContextId = lazy.SvalIsolatedTabs.jarOfNewTab(this, userContextId, {
      openerTab,
      openWindowInfo,
      keepJar: svalKeepJar,
    });

    uriString ||= "about:blank";
    let uri = null;
    try {
      uri = Services.io.newURI(uriString);
    } catch {
      // Fixed up when the browser loads it.
    }
    let lazyURI = null;
    if (
      createLazyBrowser &&
      !["about:blank", "about:opentabs"].includes(uriString)
    ) {
      lazyURI = uri;
      uriString = "about:blank";
    }
    const uriIsAboutBlank = uriString == "about:blank";

    let tab, browser, preloaded;
    try {
      tab = this.#createTab({
        uriString,
        userContextId,
        openerTab,
        noInitialLabel,
      });
      if (insertTab) {
        this.#insertTab(tab, {
          elementIndex,
          tabIndex,
          ownerTab,
          openerTab,
          bulkOrderedOpen,
        });
      }
      browser = this.#createBrowserFor(tab, {
        uriString,
        uri,
        name,
        preferredRemoteType: preferredRemoteType ?? triggeringRemoteType,
        openerBrowser,
        uriIsAboutBlank,
        referrerInfo,
        forceNotRemote,
        initialBrowsingContextGroupId,
        openWindowInfo,
        skipLoad,
      });
      preloaded = !!tab._usingPreloadedContent;
      if (focusUrlBar) {
        win.gURLBar.getBrowserState(browser).urlbarFocused = true;
      }
      if (createLazyBrowser) {
        this.#makeLazy(tab);
        if (lazyURI) {
          this._registerOpenPage(browser, lazyURI);
        }
        if (insertTab) {
          lazy.SvalSessionStore.setTabState(tab, {
            entries: [
              {
                url: lazyURI?.spec || "about:blank",
                title: lazyTabTitle,
                triggeringPrincipal_base64:
                  lazy.E10SUtils.serializePrincipal(triggeringPrincipal),
              },
            ],
            userContextId,
          });
        }
      } else {
        this._insertBrowser(tab, true);
        if (openerBrowser?.browsingContext && !openWindowInfo) {
          browser.browsingContext.crossGroupOpener =
            openerBrowser.browsingContext;
        }
      }
    } catch (error) {
      SvalLog.error(`a tab failed to open: ${describeError(error)}`);
      if (tab) {
        this.#stopHearing(tab);
        tab.remove();
        if (tab.linkedBrowser) {
          this.getPanel(tab.linkedBrowser).remove();
        }
        this.#renumber();
      }
      return null;
    }

    if (insertTab) {
      this._fireTabOpen(tab, { ...eventDetail, fromExternal });
      this.#startLoad(browser, {
        uri,
        uriString,
        triggeringPrincipal,
        originPrincipal,
        originStoragePrincipal,
        uriIsAboutBlank,
        allowInheritPrincipal,
        allowThirdPartyFixup,
        fromExternal,
        forceAllowDataURI,
        isCaptivePortalTab,
        // A preloaded page has its document already.
        skipLoad: skipLoad || uriIsAboutBlank || preloaded,
        preloaded,
        referrerInfo,
        charset,
        postData,
        policyContainer,
        globalHistoryOptions,
        triggeringRemoteType,
        schemelessInput,
        hasValidUserGestureActivation:
          hasValidUserGestureActivation ||
          !!openWindowInfo?.hasValidUserGestureActivation,
        textDirectiveUserActivation:
          textDirectiveUserActivation ||
          !!openWindowInfo?.textDirectiveUserActivation,
      });
    }
    win.gSharedTabWarning?.tabAdded(tab);
    if (!inBackground) {
      this.selectedTab = tab;
    }
    // Each tab that opens a page readies the next new tab page; a lazy tab,
    // as a restore opens, readies none.
    if (insertTab && tab.linkedPanel) {
      lazy.NewTabPagePreloading.maybeCreatePreloadedBrowser(win);
    }
    return tab;
  }

  /**
   * Opens a tab right after `adjacent`, as a link the page asked to open
   * beside it does.
   *
   * @param {Element} adjacent
   * @param {string} uriString
   * @param {object} [options] As `addTab` takes them.
   * @returns {Element|null}
   */
  addAdjacentTab(adjacent, uriString, options = {}) {
    return this.addTab(uriString, { ...options, tabIndex: adjacent._tPos + 1 });
  }

  /**
   * Loads `uris`, the first in `targetTab` or the selected tab when
   * `replace` asks, the rest in new tabs after it, as a window opened with
   * several pages and Open All in Tabs do.
   *
   * @param {string[]} uris
   * @param {object} [options]
   * @returns {Element[]} the tabs, in `uris`' order.
   */
  loadTabs(uris, options = {}) {
    let {
      allowInheritPrincipal,
      allowThirdPartyFixup,
      inBackground,
      newIndex,
      elementIndex,
      postDatas,
      replace,
      targetTab,
      triggeringPrincipal,
      policyContainer,
      userContextId,
      fromExternal,
      newWindowLoad,
    } = options;
    if (!uris.length) {
      return [];
    }
    const multiple = uris.length > 1;
    if (typeof elementIndex == "number") {
      newIndex = this.visibleTabs[elementIndex]?._tPos ?? this.tabs.length;
    }
    if (typeof newIndex != "number") {
      newIndex = -1;
    }
    if (
      multiple &&
      newIndex < 0 &&
      Services.prefs.getBoolPref("browser.tabs.insertAfterCurrent")
    ) {
      newIndex = this.selectedTab._tPos + 1;
    }
    const shared = {
      allowInheritPrincipal,
      allowThirdPartyFixup,
      userContextId,
      triggeringPrincipal,
      policyContainer,
      fromExternal,
    };
    const tabs = [];
    let first = null;
    let at = -1;
    if (replace) {
      const tab = targetTab ?? this.selectedTab;
      at = tab._tPos;
      let loadFlags = LOAD_FLAGS_NONE;
      if (allowThirdPartyFixup) {
        loadFlags |=
          LOAD_FLAGS_ALLOW_THIRD_PARTY_FIXUP | LOAD_FLAGS_FIXUP_SCHEME_TYPOS;
      }
      if (!allowInheritPrincipal) {
        loadFlags |= LOAD_FLAGS_DISALLOW_INHERIT_PRINCIPAL;
      }
      if (fromExternal) {
        loadFlags |= LOAD_FLAGS_FROM_EXTERNAL;
      }
      if (newWindowLoad) {
        tab.linkedBrowser.initiatedFromNonWebControlled = true;
      }
      try {
        tab.linkedBrowser.fixupAndLoadURIString(uris[0], {
          loadFlags,
          postData: postDatas?.[0],
          triggeringPrincipal,
          policyContainer,
        });
      } catch (error) {
        // An address no one can load leaves the tab as it was.
        SvalLog.warn(`a tab's address failed to load: ${describeError(error)}`);
      }
      tabs.push(tab);
    } else {
      first = this.addTab(uris[0], {
        ...shared,
        ownerTab: multiple || inBackground ? null : this.selectedTab,
        postData: postDatas?.[0],
        bulkOrderedOpen: multiple,
        ...(newIndex > -1 ? { tabIndex: newIndex } : {}),
      });
      tabs.push(first);
      if (newIndex > -1) {
        at = first._tPos;
      }
    }
    for (const [i, uri] of uris.entries()) {
      if (i == 0) {
        continue;
      }
      tabs.push(
        this.addTab(uri, {
          ...shared,
          postData: postDatas?.[i],
          bulkOrderedOpen: true,
          ...(at > -1 ? { tabIndex: ++at } : {}),
        })
      );
    }
    if (first && !inBackground) {
      this.selectedTab = first;
    }
    return tabs;
  }

  /**
   * Opens a tab for each session state in one batch, as SvalRestore asks.
   * The selected one may take the
   * window's first tab's place.
   *
   * @param {boolean} restoreTabsLazily
   * @param {number} selectTab The 1-based index of the tab to select, or 0.
   * @param {object[]} tabDataList
   * @returns {Element[]}
   */
  createTabsForSessionRestore(restoreTabsLazily, selectTab, tabDataList) {
    const tabs = [];
    let toSelect = null;
    const hidden = new Map();
    for (const [i, tabData] of tabDataList.entries()) {
      const select = i == selectTab - 1;
      let tab = null;
      if (
        select &&
        this.selectedTab.userContextId == tabData.userContextId &&
        !lazy.SvalSessionStore.isTabRestoring(this.selectedTab)
      ) {
        tab = this.selectedTab;
      } else {
        let url = "about:blank";
        if (tabData.entries?.length) {
          const at = Math.min(
            Math.max((tabData.index || tabData.entries.length) - 1, 0),
            tabData.entries.length - 1
          );
          url = tabData.entries[at].url;
        }
        const createLazyBrowser = restoreTabsLazily && !select;
        tab = this.addTrustedTab(createLazyBrowser ? url : "about:blank", {
          createLazyBrowser,
          noInitialLabel: true,
          userContextId: tabData.userContextId,
          bulkOrderedOpen: true,
          insertTab: false,
          skipLoad: true,
          preferredRemoteType: ChromeUtils.predictRemoteTypeForURI(url, {
            window: this.#win,
            userContextId: tabData.userContextId,
          }),
        });
        if (select) {
          toSelect = tab;
        }
        if (tabData.hidden) {
          tab.hidden = true;
          hidden.set(tab, tabData.extData?.hiddenBy);
        }
        this.tabContainer.append(tab);
      }
      tabs.push(tab);
    }
    this.#renumber();
    for (const [tab, hiddenBy] of hidden) {
      tab.dispatchEvent(new this.#win.Event("TabHide", { bubbles: true }));
      if (hiddenBy) {
        lazy.SvalSessionStore.setCustomTabValue(tab, "hiddenBy", hiddenBy);
      }
    }
    if (toSelect) {
      const leftover = this.selectedTab;
      this.selectedTab = toSelect;
      this.removeTab(leftover);
    }
    for (const tab of tabs) {
      if (toSelect || !tab.selected) {
        this._fireTabOpen(tab, {});
        if (tab.linkedPanel) {
          tab.dispatchEvent(
            new this.#win.CustomEvent("TabBrowserInserted", {
              bubbles: true,
              detail: { insertedOnTabCreation: true },
            })
          );
        }
      }
    }
    return tabs;
  }

  /**
   * A copy of `tab`, which may be another window's, in this window. Its
   * page is read as it is asked for, then the copy is written to the
   * Workspace tree as a node of its own, and it opens once the write lands
   * (`#treeAct`). A copy the tree refuses opens nothing. A window with no
   * tab observer, a Peek, opens it at once.
   *
   * @param {Element} tab
   * @param {boolean} [restoreImmediately]
   * @param {object} [options]
   * @param {boolean} [options.inBackground] False to select the copy.
   * @param {number} [options.tabIndex] Where the copy goes among the tabs.
   * @param {number} [options.delta] How many steps its history moves.
   * @param {Function} [options.onOpen] Given the copy as it opens, before
   *   it starts to restore, as an extension waits for its first load.
   * @returns {Promise<Element|null>} the copy, or null when none opened.
   */
  async duplicateTab(
    tab,
    restoreImmediately = true,
    { inBackground, tabIndex, delta = 0, onOpen = null } = {}
  ) {
    const asked = this.#win.performance.now();
    const tabData = await lazy.SvalSessionStore.copyStateOf(tab, delta);
    if (this.#win.closed) {
      return null;
    }
    const page = tabData.entries[tabData.index - 1] ?? null;
    const from = tabData.userContextId || 0;
    let copy = null;
    await this.#treeAct({
      kind: "duplicate",
      tabs: [tab],
      plan: () => ({
        original: tab,
        url: page?.url ?? "about:blank",
        title: page?.title ?? "",
        userContextId: from,
        tabIndex,
      }),
      apply: (_, made) => {
        if (made?.open) {
          copy = made.open({ inBackground });
          if (copy) {
            onOpen?.(copy);
          }
        } else {
          // With no tab observer, a copy of an isolated tab takes a jar of
          // its own as a written one does (`SvalIsolatedTabs.jarForCopy`).
          const userContextId =
            made?.userContextId ??
            (made
              ? null
              : lazy.SvalIsolatedTabs.jarForCopy(from, crypto.randomUUID()));
          copy = lazy.SvalSessionStore.openCopy(this.#win, tab, tabData, {
            userContextId,
            tabIndex,
            inBackground,
            restoreImmediately,
            nodeId: made?.nodeId ?? null,
            onOpen,
          });
        }
        this.#win.performance.measure("sval-tab-duplicate", { start: asked });
        return copy;
      },
    });
    return copy;
  }

  _fireTabOpen(tab, detail) {
    delete tab.initializingTab;
    tab.dispatchEvent(
      new this.#win.CustomEvent("TabOpen", {
        bubbles: true,
        detail: detail || {},
      })
    );
  }

  #createTab({ uriString, userContextId, openerTab, noInitialLabel }) {
    const tab = this.#doc.createXULElement("sval-tab");
    tab.initializingTab = true;
    tab.openerTab = openerTab;
    if (userContextId == null && openerTab) {
      userContextId = openerTab.getAttribute("usercontextid") || 0;
    }
    userContextId ??= this.defaultUserContextId;
    if (
      lazy.PrivateBrowsingUtils.isWindowPrivate(this.#win) &&
      this.defaultUserContextId != null &&
      userContextId != this.defaultUserContextId &&
      !(userContextId && lazy.SvalWebDriver.isClientsJar(userContextId))
    ) {
      userContextId = this.defaultUserContextId;
    }
    if (!noInitialLabel) {
      if (this.#win.isBlankPageURL(uriString)) {
        tab.setAttribute("label", this.tabContainer.emptyTabTitle);
      } else {
        this.setInitialTabTitle(tab, uriString, {
          beforeTabOpen: true,
          isURL: true,
        });
      }
    }
    if (userContextId) {
      tab.setAttribute("usercontextid", userContextId);
    }
    return tab;
  }

  /**
   * Puts a new tab where it belongs: at the place asked for, else after
   * the tab it was opened from where the prefs say so, else at the end.
   *
   * @param {Element} tab
   * @param {object} where
   * @param {number} [where.elementIndex] Its place among the visible tabs.
   * @param {number} [where.tabIndex] Its place among all the tabs.
   * @param {Element} [where.ownerTab] The tab it goes back to on close.
   * @param {Element} [where.openerTab] The tab it was opened from.
   * @param {boolean} [where.bulkOrderedOpen] Whether it is one of a batch
   *   opened in order, which goes at the end.
   */
  #insertTab(
    tab,
    { elementIndex, tabIndex, ownerTab, openerTab, bulkOrderedOpen }
  ) {
    if (ownerTab) {
      tab.owner = ownerTab;
    }
    const prefs = Services.prefs;
    let before = null;
    if (typeof tabIndex == "number") {
      before = this.tabs[Math.max(tabIndex, 0)] ?? null;
    } else if (typeof elementIndex == "number") {
      before = this.visibleTabs[Math.max(elementIndex, 0)] ?? null;
    } else if (
      !bulkOrderedOpen &&
      ((openerTab &&
        prefs.getBoolPref("browser.tabs.insertRelatedAfterCurrent")) ||
        prefs.getBoolPref("browser.tabs.insertAfterCurrent"))
    ) {
      const lastRelated = openerTab && this.#lastRelatedTab.get(openerTab);
      const previous = lastRelated || openerTab || this.selectedTab;
      // A pin's page has no place among the Workspace's tabs, so a tab it
      // opens goes at the end, where a tab given no place goes (pins spec §5).
      if (previous?.visible && !previous.pinned) {
        before = this.visibleTabs[previous.elementIndex + 1] ?? null;
      }
      if (openerTab) {
        this.#lastRelatedTab.set(openerTab, tab);
        if (!lastRelated) {
          tab.owner = openerTab;
        }
      }
    }
    // A new tab opens after the pins' pages, as Firefox's opens after its
    // pinned tabs.
    if (before?.pinned) {
      before = this.tabs[this.pinnedTabCount] ?? null;
    }
    // A new tab opens beside a split, never inside it.
    const split = before?.splitview;
    if (split) {
      before = before == split.tabs[0] ? split : split.nextElementSibling;
    }
    this.tabContainer.insertBefore(tab, before);
    this.#renumber();
  }

  #renumber() {
    for (const [i, tab] of this.tabs.entries()) {
      tab._tPos = i;
    }
  }

  /**
   * A `<browser>` element and its panel, in the shape Firefox's CSS and
   * per-tab chrome expect, not yet in the document.
   *
   * @param {object} options
   * @returns {Element}
   */
  createBrowser(options = {}) {
    const {
      name,
      openWindowInfo,
      remoteType,
      initialBrowsingContextGroupId,
      uriIsAboutBlank,
      userContextId,
      skipLoad,
      isPreloadBrowser,
    } = options;
    const doc = this.#doc;
    const browser = doc.createXULElement("browser");
    // Made in a module's global, so a key someone keeps does not keep the
    // window alive.
    browser.permanentKey = new (Cu.getGlobalForObject(Services).Object)();
    const attributes = {
      contextmenu: "contentAreaContextMenu",
      message: "true",
      // The desktop actors reach only pages in this group
      // (`DesktopActorRegistry`).
      messagemanagergroup: "browsers",
      tooltip: "aHTMLTooltip",
      type: "content",
      manualactiveness: "true",
    };
    // A load may move the page to another process (`DocumentLoadListener`),
    // which a window running in one process has no room for.
    if (this.#win.gMultiProcessBrowser || remoteType) {
      attributes.maychangeremoteness = "true";
    }
    for (const [attribute, value] of Object.entries(attributes)) {
      browser.setAttribute(attribute, value);
    }
    // A preloaded browser takes the form fill popup only once a tab takes
    // it (`NewTabPagePreloading.getPreloadedBrowser`): attached before, a
    // browser no tab ever takes leaks its docShell.
    if (isPreloadBrowser) {
      browser.setAttribute("preloadedState", "preloaded");
    } else {
      browser.setAttribute("autocompletepopup", "PopupAutoComplete");
    }
    if (userContextId) {
      browser.setAttribute("usercontextid", userContextId);
    }
    if (remoteType) {
      browser.setAttribute("remoteType", remoteType);
      browser.setAttribute("remote", "true");
    }
    if (initialBrowsingContextGroupId) {
      browser.setAttribute(
        "initialBrowsingContextGroupId",
        initialBrowsingContextGroupId
      );
    }
    if (openWindowInfo) {
      browser.openWindowInfo = openWindowInfo;
    }
    if (name) {
      browser.setAttribute("name", name);
    }
    if (!uriIsAboutBlank || skipLoad) {
      browser.setAttribute("nodefaultsrc", "true");
    }
    Services.obs.notifyObservers(
      browser,
      "tabbrowser-browser-element-will-be-inserted"
    );
    const stack = doc.createXULElement("stack");
    stack.className = "browserStack";
    stack.append(browser);
    const container = doc.createXULElement("vbox");
    container.className = "browserContainer";
    container.append(stack);
    const panel = doc.createXULElement("hbox");
    panel.className = "browserSidebarContainer";
    panel.append(container);
    return browser;
  }

  #createBrowserFor(
    tab,
    {
      uriString,
      uri,
      name,
      preferredRemoteType,
      openerBrowser,
      uriIsAboutBlank,
      referrerInfo,
      forceNotRemote,
      initialBrowsingContextGroupId,
      openWindowInfo,
      skipLoad,
    }
  ) {
    const win = this.#win;
    const { userContextId } = tab;
    preferredRemoteType ??= openerBrowser?.remoteType;
    if (
      uriIsAboutBlank &&
      !preferredRemoteType &&
      referrerInfo?.originalReferrer
    ) {
      preferredRemoteType = ChromeUtils.predictRemoteTypeForURI(
        referrerInfo.originalReferrer,
        { window: win, userContextId }
      );
    }
    const remoteType = forceNotRemote
      ? lazy.E10SUtils.NOT_REMOTE
      : ChromeUtils.predictRemoteTypeForURI(uriString, {
          window: win,
          userContextId,
          preferredRemoteType,
        });
    const preloaded =
      uriString == win.BROWSER_NEW_TAB_URL && !userContextId
        ? lazy.NewTabPagePreloading.getPreloadedBrowser(win)
        : null;
    if (preloaded) {
      tab._usingPreloadedContent = true;
    }
    const browser =
      preloaded ??
      this.createBrowser({
        remoteType,
        uriIsAboutBlank,
        userContextId,
        initialBrowsingContextGroupId,
        openWindowInfo,
        name,
        skipLoad,
      });
    tab.linkedBrowser = browser;
    tab.permanentKey = browser.permanentKey;
    tab._browserBlank = uriIsAboutBlank;
    this.#tabForBrowser.set(browser, tab);
    this.setDefaultIcon(tab, uri);
    return browser;
  }

  #startLoad(
    browser,
    {
      uri,
      uriString,
      triggeringPrincipal,
      originPrincipal,
      originStoragePrincipal,
      uriIsAboutBlank,
      allowInheritPrincipal,
      allowThirdPartyFixup,
      fromExternal,
      forceAllowDataURI,
      isCaptivePortalTab,
      skipLoad,
      preloaded,
      ...rest
    }
  ) {
    const win = this.#win;
    if (!preloaded && originPrincipal && originStoragePrincipal && uriString) {
      const { URI_INHERITS_SECURITY_CONTEXT } = Ci.nsIProtocolHandler;
      if (!uri || win.doGetProtocolFlags(uri) & URI_INHERITS_SECURITY_CONTEXT) {
        browser.createAboutBlankDocumentViewer(
          originPrincipal,
          originStoragePrincipal
        );
      }
    }
    if ((uriIsAboutBlank && allowInheritPrincipal) || skipLoad) {
      return;
    }
    if (uriString && !win.gInitialPages.includes(uriString)) {
      browser.userTypedValue = uriString;
    }
    let loadFlags = LOAD_FLAGS_NONE;
    if (allowThirdPartyFixup) {
      loadFlags |=
        LOAD_FLAGS_ALLOW_THIRD_PARTY_FIXUP | LOAD_FLAGS_FIXUP_SCHEME_TYPOS;
    }
    if (fromExternal) {
      loadFlags |= LOAD_FLAGS_FROM_EXTERNAL;
    } else if (!triggeringPrincipal.isSystemPrincipal) {
      loadFlags |= LOAD_FLAGS_FIRST_LOAD;
    }
    if (!allowInheritPrincipal) {
      loadFlags |= LOAD_FLAGS_DISALLOW_INHERIT_PRINCIPAL;
    }
    if (isCaptivePortalTab) {
      loadFlags |= LOAD_FLAGS_DISABLE_TRR;
    }
    if (forceAllowDataURI) {
      loadFlags |= LOAD_FLAGS_FORCE_ALLOW_DATA_URI;
    }
    try {
      browser.fixupAndLoadURIString(uriString, {
        ...rest,
        loadFlags,
        triggeringPrincipal,
        isCaptivePortalTab,
      });
    } catch (error) {
      SvalLog.warn(`a tab's address failed to load: ${describeError(error)}`);
    }
  }

  /**
   * Gives `browser` a new frame loader of `remoteType`, as reviving a
   * crashed tab does (`TabCrashHandler`).
   *
   * @param {Element} browser
   * @param {object} options
   * @param {string} options.remoteType
   * @param {boolean} [options.newFrameloader] Whether to replace it even
   *   when its remote type is already the one asked for.
   * @returns {boolean} whether the browser changed.
   */
  updateBrowserRemoteness(browser, options = {}) {
    const { newFrameloader, remoteType } = options;
    if (remoteType === undefined) {
      throw new Error("Remote type must be set!");
    }
    const isRemote = browser.hasAttribute("remote");
    const shouldBeRemote = remoteType !== lazy.E10SUtils.NOT_REMOTE;
    if (
      isRemote == shouldBeRemote &&
      !newFrameloader &&
      (!isRemote || browser.remoteType == remoteType)
    ) {
      return false;
    }
    const win = this.#win;
    const tab = this.getTabForBrowser(browser);
    this._insertBrowser(tab);
    tab.dispatchEvent(
      new win.Event("BeforeTabRemotenessChange", { bubbles: true })
    );
    this.#stopHearing(tab);
    const userTypedValue = browser.userTypedValue;
    const startedLoad = browser.didStartLoadSinceLastUserTyping();
    browser.destroy();
    if (shouldBeRemote) {
      browser.setAttribute("remote", "true");
      browser.setAttribute("remoteType", remoteType);
    } else {
      browser.removeAttribute("remote");
      browser.removeAttribute("remoteType");
    }
    browser.changeRemoteness({ remoteType });
    browser.construct();
    browser.userTypedValue = userTypedValue;
    if (startedLoad) {
      browser.urlbarChangeTracker.startedLoad();
    }
    // Applies the activeness to the new frame loader.
    const active = browser.docShellIsActive;
    browser.docShellIsActive = active;
    this.#hear(tab, { blank: true });
    this._callProgressListeners(
      browser,
      "onSecurityChange",
      [
        browser.webProgress,
        null,
        browser.securityUI?.state ??
          Ci.nsIWebProgressListener.STATE_IS_INSECURE,
      ],
      true,
      false
    );
    this._callProgressListeners(
      browser,
      "onContentBlockingEvent",
      [browser.webProgress, null, browser.getContentBlockingEvents(), true],
      true,
      false
    );
    if (shouldBeRemote) {
      tab.removeAttribute("crashed");
    }
    if (this.isFindBarInitialized(tab)) {
      this.getCachedFindBar(tab).browser = browser;
    }
    tab.dispatchEvent(new win.Event("TabRemotenessChange", { bubbles: true }));
    return true;
  }

  /**
   * Makes the window's first tab and its browser, which the window's
   * startup loads its first page into.
   */
  #setupInitialTab() {
    const win = this.#win;
    let userContextId = win.arguments?.[5];
    let openWindowInfo = win.docShell.treeOwner
      .QueryInterface(Ci.nsIInterfaceRequestor)
      .getInterface(Ci.nsIAppWindow).initialOpenWindowInfo;
    if (!openWindowInfo && win.arguments?.[11]) {
      openWindowInfo = win.arguments[11];
    }
    const extraOptions =
      win.arguments?.[1] instanceof Ci.nsIPropertyBag2
        ? win.arguments[1]
        : null;
    const triggeringRemoteType = extraOptions?.hasKey("triggeringRemoteType")
      ? extraOptions.getPropertyAsACString("triggeringRemoteType")
      : undefined;
    const adopting = win.gBrowserInit.getTabToAdopt();
    if (adopting?.hasAttribute("usercontextid")) {
      userContextId = parseInt(adopting.getAttribute("usercontextid"), 10);
    }
    if (openWindowInfo) {
      userContextId = openWindowInfo.originAttributes.userContextId;
    }
    // A private window is a session of its own, and its tabs open in its
    // jar; one a page opened shares its opener's.
    if (lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
      const keep =
        !!(openWindowInfo || adopting) ||
        (!!userContextId && lazy.SvalWebDriver.isClientsJar(userContextId));
      userContextId = this.defaultUserContextId =
        lazy.SvalPrivateJars.jarForWindow(win, userContextId, { keep });
    }
    const remoteOptions = { window: win, userContextId };
    if (triggeringRemoteType) {
      remoteOptions.preferredRemoteType = triggeringRemoteType;
    }
    let remoteType;
    let initialBrowsingContextGroupId;
    if (adopting?.linkedBrowser) {
      remoteType = adopting.linkedBrowser.remoteType;
      initialBrowsingContextGroupId =
        adopting.linkedBrowser.browsingContext?.group.id;
    } else if (openWindowInfo) {
      remoteType = openWindowInfo.isRemote
        ? ChromeUtils.predictRemoteTypeForURI(null, remoteOptions)
        : lazy.E10SUtils.NOT_REMOTE;
    } else {
      let uriToLoad = win.gBrowserInit.uriToLoadPromise;
      if (Array.isArray(uriToLoad)) {
        uriToLoad = uriToLoad[0];
      }
      // A promise is the session store still deciding; the privileged
      // about process is the best guess until it does.
      remoteType =
        typeof uriToLoad == "string"
          ? ChromeUtils.predictRemoteTypeForURI(uriToLoad, remoteOptions)
          : lazy.E10SUtils.PRIVILEGEDABOUT_REMOTE_TYPE;
    }

    const tab = this.#doc.createXULElement("sval-tab");
    tab.setAttribute("label", "");
    if (userContextId) {
      tab.setAttribute("usercontextid", userContextId);
    }
    this.tabContainer.append(tab);
    this.#renumber();
    const browser = this.createBrowser({
      uriIsAboutBlank: false,
      userContextId,
      initialBrowsingContextGroupId,
      remoteType,
      openWindowInfo,
    });
    browser.setAttribute("primary", "true");
    if (win.gBrowserAllowScriptsToCloseInitialTabs) {
      browser.setAttribute("allowscriptstoclose", "true");
    }
    tab.linkedBrowser = browser;
    tab.permanentKey = browser.permanentKey;
    tab._browserBlank = true;
    this.#tabForBrowser.set(browser, tab);
    tab._selected = true;
    this._selectedTab = tab;
    this._selectedBrowser = browser;
    this._insertBrowser(tab, true);
    this.tabpanels.selectedPanel = this.getPanel(browser);
    this.tabpanels.updateSelectedIndex(this.tabpanels.selectedIndex);
    this.appendStatusPanel();
    browser.docShellIsActive = this.shouldActivateDocShell(browser);
    tab.label = this.tabContainer.emptyTabTitle;
  }

  // ------------------------------------------------------ lazy and discard

  /**
   * Gives a tab whose browser is not in the document stand-ins for the
   * members callers read before it loads.
   *
   * @param {Element} tab
   */
  #makeLazy(tab) {
    const browser = tab.linkedBrowser;
    const value = key => lazy.SvalSessionStore.getLazyTabValue(tab, key);
    const url = () => value("url") || "about:blank";
    for (const name of LAZY_MEMBERS) {
      let get;
      let set;
      switch (name) {
        case "audioMuted":
          get = () => tab.hasAttribute("muted");
          break;
        case "contentTitle":
          get = () => value("title");
          break;
        case "currentURI":
          get = () => {
            browser._cachedCurrentURI ??= Services.io.newURI(url());
            return browser._cachedCurrentURI;
          };
          break;
        case "didStartLoadSinceLastUserTyping":
          get = () => () => false;
          break;
        case "fullZoom":
        case "textZoom":
          get = () => 1;
          break;
        case "tabHasCustomZoom":
          get = () => false;
          break;
        case "getTabBrowser":
          get = () => () => this;
          break;
        case "isRemoteBrowser":
          get = () => browser.hasAttribute("remote");
          break;
        case "permitUnload":
          get = () => () => ({ permitUnload: true });
          break;
        case "reload":
        case "reloadWithFlags":
          get = () => () => this._insertBrowser(tab);
          break;
        case "remoteType":
          get = () =>
            ChromeUtils.predictRemoteTypeForURI(url(), {
              window: this.#win,
              userContextId: tab.getAttribute("usercontextid"),
            });
          break;
        case "userTypedValue":
        case "userTypedClear":
          get = () => value(name);
          break;
        default:
          get = () => {
            this._insertBrowser(tab);
            return browser[name];
          };
          set = v => {
            this._insertBrowser(tab);
            browser[name] = v;
          };
      }
      Object.defineProperty(browser, name, {
        get,
        set,
        configurable: true,
        enumerable: true,
      });
    }
  }

  /**
   * Puts a tab's browser into the document, if it is not there, so its
   * page can load.
   *
   * @param {Element} tab
   * @param {boolean} [insertedOnTabCreation]
   */
  _insertBrowser(tab, insertedOnTabCreation = false) {
    if (tab.linkedPanel || this.#win.closed) {
      return;
    }
    const browser = tab.linkedBrowser;
    if (Object.hasOwn(browser, LAZY_MEMBERS[0])) {
      for (const name of LAZY_MEMBERS) {
        delete browser[name];
      }
    }
    delete browser._cachedCurrentURI;
    const panel = this.getPanel(browser);
    panel.id = `panel-${this.#win.docShell.outerWindowID}-${++this.#panelCount}`;
    tab.linkedPanel = panel.id;
    if (!panel.parentNode) {
      // Binds the browser, which runs its constructor and its initial
      // about:blank load; the tab is whole by now, since what that sets off
      // may read it.
      this.tabpanels.append(panel);
    }
    const preloaded = tab._usingPreloadedContent;
    delete tab._usingPreloadedContent;
    // No one heard a preloaded page load, so it starts as finished; a load
    // still under way sets the flags again with its next state change.
    this.#hear(tab, {
      blank: tab._browserBlank,
      stateFlags: preloaded
        ? Ci.nsIWebProgressListener.STATE_STOP |
          Ci.nsIWebProgressListener.STATE_IS_REQUEST
        : 0,
    });
    delete tab._browserBlank;
    this.#setLoaders(browser);
    // A preloaded page is inactive already and keeps the layers it drew, so
    // it shows at once; making it inactive again would drop them.
    if (!preloaded) {
      browser.docShellIsActive = false;
    }
    const siblings = this.tabs.length > 1;
    for (const other of siblings && this.tabs.length == 2 ? this.tabs : [tab]) {
      const context = other.linkedBrowser.browsingContext;
      if (context) {
        context.hasSiblings = siblings;
      }
    }
    if (tab.userContextId) {
      browser.setAttribute("usercontextid", tab.userContextId);
    }
    if (tab.isConnected) {
      tab.dispatchEvent(
        new this.#win.CustomEvent("TabBrowserInserted", {
          bubbles: true,
          detail: { insertedOnTabCreation },
        })
      );
    }
  }

  /**
   * Gives `browser` the loaders kept Firefox code expects of a tab's
   * browser: they normalise a load's options as the window's loads need
   * (a triggering principal, the flags, the user's activation) before
   * MozBrowser's own load.
   *
   * @param {Element} browser
   */
  #setLoaders(browser) {
    const doc = this.#doc;
    const proto = Object.getPrototypeOf(browser);
    const normalise = (options = {}) => {
      if (!options.triggeringPrincipal) {
        throw new Error("Must load with a triggering Principal");
      }
      if (
        options.userContextId &&
        options.userContextId != browser.getAttribute("usercontextid")
      ) {
        throw new Error("Cannot load with mismatched userContextId");
      }
      options.loadFlags |= options.flags | LOAD_FLAGS_NONE;
      delete options.flags;
      options.hasValidUserGestureActivation ??=
        doc.hasValidTransientUserGestureActivation;
      if (options.isCaptivePortalTab) {
        browser.browsingContext.isCaptivePortalTab = true;
      }
      return options;
    };
    browser.loadURI = (uri, options) => {
      proto.loadURI.call(browser, uri, normalise(options));
    };
    browser.fixupAndLoadURIString = (uriString, options) => {
      proto.fixupAndLoadURIString.call(browser, uriString, normalise(options));
    };
    // `<browser>` hands it the links dropped on its page, from the page's
    // process (`dropLinks`) or from the parent's own drop.
    browser.droppedLinkHandler = (event, links, triggeringPrincipal) =>
      this.#dropLinks(browser, event, links, triggeringPrincipal);
  }

  /**
   * Opens links dropped on `browser`'s page: the first in its tab, the rest
   * in new tabs after it, opened from it, so the jar of an isolated tab
   * stays its own (`SvalIsolatedTabs.jarOfNewTab`). A word a keyword
   * bookmark answers to opens that bookmark's page. A drop the parent saw
   * opens the new tabs in the background as the user's preference and Shift
   * say; one from the page's process comes with no event.
   *
   * @param {Element} browser
   * @param {DragEvent|null} event
   * @param {object[]} links `{url, name, type}`.
   * @param {nsIPrincipal} triggeringPrincipal
   */
  async #dropLinks(browser, event, links, triggeringPrincipal) {
    // Gecko's own drop handling acts on a drop no one prevented.
    event?.preventDefault();
    let inBackground = false;
    if (event) {
      inBackground =
        Services.prefs.getBoolPref("browser.tabs.loadInBackground") !=
        event.shiftKey;
    }
    const loadedAt = browser.lastLocationChange;
    const targets = await Promise.all(
      links.map(link => lazy.UrlbarUtils.getShortcutOrURIAndPostData(link.url))
    );
    // A page that moved on while the links were read keeps its new page.
    const tab = this.getTabForBrowser(browser);
    if (!tab || tab.closing || browser.lastLocationChange != loadedAt) {
      return;
    }
    this.loadTabs(
      targets.map(target => target.url),
      {
        inBackground,
        replace: true,
        allowThirdPartyFixup: false,
        postDatas: targets.map(target => target.postData),
        userContextId: lazy.SvalIsolatedTabs.jarOfNewTab(
          this,
          tab.userContextId,
          { openerTab: tab }
        ),
        targetTab: tab,
        triggeringPrincipal,
      }
    );
  }

  _mayDiscardBrowser(tab, force) {
    const browser = tab?.linkedBrowser;
    if (
      !tab ||
      tab.selected ||
      tab.closing ||
      this.#windowIsClosing ||
      !browser.isConnected ||
      !browser.isRemoteBrowser ||
      !browser.permitUnload(force ? "unload" : "dontUnload").permitUnload
    ) {
      return false;
    }
    // permitUnload spins the event loop until the page's process answers,
    // and the tab can be selected or closed in that time.
    if (tab.selected || tab.closing || !browser.isConnected) {
      return false;
    }
    // Discarding dismisses the tab's dialogs, which only a forced discard
    // may do.
    return (
      force || !this.getTabDialogBox(browser)._tabDialogManager._dialogs.length
    );
  }

  async prepareDiscardBrowser(tab) {
    const browser = tab.linkedBrowser;
    if (tab.closing || this.#windowIsClosing || !browser.isRemoteBrowser) {
      return;
    }
    await lazy.TabStateFlusher.flush(browser);
  }

  discardBrowser(tab, force) {
    if (!this._mayDiscardBrowser(tab, force)) {
      return false;
    }
    const browser = tab.linkedBrowser;
    this.resetBrowserSharing(browser);
    lazy.webrtcUI.forgetStreamsFromBrowserContext(browser.browsingContext);
    this.getTabDialogBox(browser).abortAllDialogs();
    tab._browserBlank = browser.currentURI.spec == "about:blank";
    lazy.SvalSessionStore.resetBrowserToLazyState(tab);
    if (force) {
      tab.toggleAttribute("discarded", true);
    }
    this.#stopHearing(tab);
    if (tab._findBar) {
      tab._findBar.close(true);
      tab._findBar.remove();
      delete tab._findBar;
    }
    const stale = [
      "activemedia-blocked",
      "busy",
      "pendingicon",
      "progress",
      "soundplaying",
    ].filter(name => tab.hasAttribute(name));
    for (const name of stale) {
      tab.removeAttribute(name);
    }
    if (stale.length) {
      this._tabAttrModified(tab, stale);
    }
    browser.destroy();
    this.getPanel(browser).remove();
    tab.removeAttribute("linkedpanel");
    this.#makeLazy(tab);
    // A tab the switcher is warming would otherwise be waited on for layers
    // a discarded browser never sends (`AsyncTabSwitcher.onTabDiscarded`).
    this._switcher?.onTabDiscarded(tab);
    tab.dispatchEvent(
      new this.#win.CustomEvent("TabBrowserDiscarded", { bubbles: true })
    );
    return true;
  }

  async explicitUnloadTabs(tabs) {
    if (tabs.some(tab => tab.selected)) {
      const exclude = tabs.concat(this.tabs.filter(tab => !tab.linkedPanel));
      this.selectedTab =
        this._findTabToBlurTo(this.selectedTab, exclude) ??
        this.addTrustedTab(this.#win.BROWSER_NEW_TAB_URL);
    }
    await Promise.all(tabs.map(tab => this.prepareDiscardBrowser(tab)));
    for (const tab of tabs) {
      this.discardBrowser(tab, true);
    }
  }

  // -------------------------------------------------------------- closing

  /** Close Tab: the user's close of the tab on screen (`closeTabs`). */
  removeCurrentTab() {
    this.closeTabs([this.selectedTab]);
  }

  /**
   * Closes `tabs` as the user's close (`closeTabs`), or at once when the
   * caller keeps them out of the recently-closed list.
   *
   * @param {Element[]} tabs
   * @param {object} [params]
   * @returns {Promise<boolean>} as `closeTabs` answers.
   */
  removeTabs(tabs, params = {}) {
    if (params.skipSessionStore) {
      this.#removeTabsNow(tabs, params);
      return Promise.resolve(true);
    }
    return this.closeTabs(tabs, { ...params, countsAsOne: true });
  }

  /**
   * Closes `tabs` once their nodes' delete lands in the Workspace tree,
   * so the tree never holds less than the window shows. The window's tab
   * observer writes the delete (`setTreeWriter`); a window with none, a
   * Peek, closes them at once.
   *
   * A page that asks before it is left asks first, and a tab whose page
   * the user keeps stays, with its node. Closing every tab on screen
   * closes the window, which keeps their nodes, as a raw close does
   * (`_beginRemoveTab`).
   *
   * The user's own close is shown at once: the tab is hidden and muted,
   * and the tab Firefox would show next is selected, while the delete is
   * written. A refused delete shows the tab again, and selects it again if
   * nothing else was selected since. A caller that waits for the close,
   * such as an extension, passes `pending: false`, and its tabs stay as
   * they are until the delete lands.
   *
   * @param {Element[]} tabs
   * @param {object} [options]
   * @param {boolean} [options.pending] Whether the close shows at once.
   * @param {boolean} [options.countsAsOne] Whether Undo Close Tab brings
   *   back every tab of this close together
   *   (`SvalSessionStore.resetLastClosedTabCount`).
   * @param {boolean} [options.closeWindowWithLastTab]
   * @param {boolean} [options.suppressWarnAboutClosingWindow]
   * @returns {Promise<boolean>} whether the tabs closed.
   */
  async closeTabs(tabs, options = {}) {
    const { pending = true, countsAsOne = false } = options;
    const asked = this.#win.performance.now();
    let going = [...new Set(tabs)].filter(
      tab => tab?.isOpen && tab.documentGlobal == this.#win
    );
    // Asked only when a page would ask, so the user's close shows at once.
    if (going.some(tab => tab._pendingPermitUnload || this.#toldOnClose(tab))) {
      const kept = new Set(await this.#pagesKeep(going));
      going = going.filter(tab => tab.isOpen && !kept.has(tab));
    }
    if (!going.length) {
      return false;
    }
    if (!this.visibleTabs.some(tab => !going.includes(tab))) {
      const params = { ...options, skipPermitUnload: true };
      if (countsAsOne) {
        this.#removeTabsNow(going, params);
      } else {
        for (const tab of going) {
          this.removeTab(tab, params);
        }
      }
      return true;
    }
    const selected = this.selectedTab;
    let next = null;
    const hidden = new Set();
    const muted = new Set();
    return this.#treeAct({
      kind: "close",
      tabs: going,
      plan: () => {
        const open = going.filter(tab => !tab.closing && tab.linkedBrowser);
        return open.length ? { closed: open } : null;
      },
      pending: pending
        ? () => {
            if (going.includes(selected)) {
              next = this._findTabToBlurTo(selected, going);
              if (next) {
                this.selectedTab = next;
              }
            }
            for (const tab of going) {
              if (tab.soundPlaying) {
                tab.linkedBrowser.mute(true);
                muted.add(tab);
              }
              this.hideTab(tab, HIDDEN_BY_PENDING_CLOSE);
              if (tab.hidden) {
                hidden.add(tab);
              }
            }
          }
        : null,
      apply: () => {
        if (countsAsOne) {
          lazy.SvalSessionStore.resetLastClosedTabCount(this.#win);
        }
        for (const tab of going) {
          if (tab.closing || !tab.linkedBrowser) {
            continue;
          }
          // Unhidden first, so the closed tab Firefox keeps comes back
          // shown. With no `TabShow`: the tab closes in this same turn, and
          // a show would redraw the panel from the tree as it stood before
          // the delete, drawing the tab's row again until the next redraw.
          if (hidden.has(tab)) {
            tab.hidden = false;
            lazy.SvalSessionStore.deleteCustomTabValue(tab, "hiddenBy");
          }
          // Kept as one of the tabs Undo Close Tab brings back together
          // (`SvalSessionStore.saveClosedTab`).
          tab._closedInMultiselection = countsAsOne;
          this.removeTab(tab, { skipPermitUnload: true, animate: false });
        }
        this.#win.performance.measure("sval-tab-close", { start: asked });
      },
      refuse: () => {
        for (const tab of going) {
          if (!tab.isOpen) {
            continue;
          }
          if (hidden.has(tab)) {
            this.showTab(tab);
          }
          if (muted.has(tab) && !tab.linkedBrowser.audioMuted) {
            tab.linkedBrowser.unmute();
          }
        }
        if (next && this.selectedTab == next && selected.isOpen) {
          this.selectedTab = selected;
        }
      },
    });
  }

  /**
   * Closes `tabs` at once, with no write first: the whole window's close,
   * which keeps their nodes, or a close the session store keeps no record
   * of, whose `TabClose` the window's tab observer passes over.
   *
   * @param {Element[]} tabs
   * @param {object} [params] As {@link removeTab} takes them.
   */
  #removeTabsNow(tabs, params = {}) {
    if (
      tabs.length == this.tabs.length &&
      Services.prefs.getBoolPref("browser.tabs.closeWindowWithLastTab")
    ) {
      this.#win.closeWindow(
        true,
        params.suppressWarnAboutClosingWindow
          ? null
          : this.#win.warnAboutClosingWindow,
        "close-last-tab"
      );
      return;
    }
    if (!params.skipSessionStore) {
      lazy.SvalSessionStore.resetLastClosedTabCount(this.#win);
    }
    for (const tab of tabs) {
      this.removeTab(tab, { ...params, animate: false });
    }
  }

  /**
   * Closes `tab`. Its `TabClose` comes while it can still be read; the
   * page's `beforeunload` may keep it open.
   *
   * @param {Element} tab
   * @param {object} [options]
   */
  removeTab(tab, options = {}) {
    const { skipPermitUnload, closeWindowWithLastTab, skipSessionStore } =
      options;
    if (tab.closing) {
      this._endRemoveTab(tab);
      return;
    }
    if (
      this._beginRemoveTab(tab, {
        closeWindowFastpath: true,
        skipPermitUnload,
        closeWindowWithLastTab,
        skipSessionStore,
      })
    ) {
      this._endRemoveTab(tab);
    }
  }

  /**
   * Asks the pages in `tabs` whether they may unload, as a close asks
   * (`_beginRemoveTab`), and closes none.
   *
   * @param {Element[]} tabs
   * @returns {Promise<boolean>} whether the user stayed on a page.
   */
  async runBeforeUnloadForTabs(tabs) {
    return !!(await this.#pagesKeep(tabs, { untilKept: true })).length;
  }

  /**
   * Asks the pages in `tabs` whether they may unload. Every page's
   * `beforeunload` runs at once, then the pages that want a leave prompt
   * show it one at a time, as Firefox's `removeTabs` shows them.
   *
   * A tab already being asked counts as kept, and the ask in flight decides
   * it: `asyncPermitUnload` throws for a second ask, and `_beginRemoveTab`
   * closes such a tab without waiting for the answer.
   *
   * @param {Element[]} tabs
   * @param {object} [options]
   * @param {boolean} [options.untilKept] Whether to stop at the first page
   *   the user keeps.
   * @returns {Promise<Element[]>} the tabs whose page the user keeps.
   */
  async #pagesKeep(tabs, { untilKept = false } = {}) {
    const kept = tabs.filter(tab => tab._pendingPermitUnload);
    if (kept.length && untilKept) {
      return kept;
    }
    // A page in this process is asked in the loop below: `asyncPermitUnload`
    // asks a page's own process.
    const prompting = new Set(
      tabs.filter(
        tab =>
          !tab._pendingPermitUnload &&
          this.#toldOnClose(tab) &&
          !tab.linkedBrowser.isRemoteBrowser
      )
    );
    await Promise.all(
      tabs
        .filter(
          tab =>
            tab.linkedPanel &&
            !tab.closing &&
            !tab._pendingPermitUnload &&
            this.#asksOnClose(tab)
        )
        .map(async tab => {
          tab._pendingPermitUnload = true;
          try {
            const { permitUnload } =
              await tab.linkedBrowser.asyncPermitUnload("dontUnload");
            if (!permitUnload) {
              prompting.add(tab);
            }
          } catch (e) {
            SvalLog.warn(
              `a page failed to answer whether it may unload: ${describeError(e)}`
            );
          } finally {
            tab._pendingPermitUnload = false;
          }
        })
    );
    for (const tab of tabs) {
      if (!prompting.has(tab) || tab.closing) {
        continue;
      }
      tab._pendingPermitUnload = true;
      const { permitUnload } = tab.linkedBrowser.permitUnload();
      tab._pendingPermitUnload = false;
      if (!permitUnload) {
        kept.push(tab);
        if (untilKept) {
          break;
        }
      }
    }
    return kept;
  }

  /**
   * Whether `tab`'s page asks before it is left, so a close of it waits for
   * the page's answer before it shows.
   *
   * @param {object} tab
   * @returns {boolean}
   */
  asksOnClose(tab) {
    return this.#asksOnClose(tab);
  }

  #asksOnClose(tab) {
    const browser = tab.linkedBrowser;
    return !!(
      browser.isRemoteBrowser &&
      browser.frameLoader &&
      browser.hasBeforeUnload
    );
  }

  /**
   * Whether closing `tab` runs its page's `beforeunload`. A page in this
   * process does not say whether it listens (`hasBeforeUnload`), so it is
   * always told: about:webauthn stops listening for a security key only
   * then, and Gecko waits for that listener as it quits.
   *
   * @param {Element} tab
   * @returns {boolean}
   */
  #toldOnClose(tab) {
    return (
      !!tab.linkedPanel &&
      (!tab.linkedBrowser.isRemoteBrowser || this.#asksOnClose(tab))
    );
  }

  /**
   * Closes every tab showing one of `uris`, leaving any whose page asks
   * before it unloads.
   *
   * @param {nsIURI[]} uris
   * @returns {Promise<number>} how many closed.
   */
  async closeTabsByURI(uris) {
    let closed = 0;
    for (const tab of this.tabs) {
      const current = tab.linkedBrowser.currentURI;
      if (
        uris.some(uri => uri.equals(current)) &&
        !(tab.linkedPanel && tab.linkedBrowser.hasBeforeUnload)
      ) {
        this.removeTab(tab, { skipPermitUnload: true });
        closed++;
      }
    }
    return closed;
  }

  #isLastTab(tab) {
    return !this.tabs.some(
      other => other != tab && other.isOpen && !other.hidden
    );
  }

  /**
   * The first half of a close: asks the page, picks the tab to show next,
   * fires `TabClose` and lets the tab's page go. Answers false when the
   * tab stays.
   *
   * @param {Element} tab
   * @param {object} [options]
   * @returns {boolean}
   */
  _beginRemoveTab(tab, options = {}) {
    const {
      adoptedByTab,
      closeWindowWithLastTab,
      closeWindowFastpath,
      skipPermitUnload,
      skipSessionStore = false,
      isUserTriggered,
      telemetrySource,
    } = options;
    const win = this.#win;
    if (tab.closing || this.#windowIsClosing) {
      return false;
    }
    const browser = tab.linkedBrowser;
    if (
      !skipPermitUnload &&
      !adoptedByTab &&
      !tab._pendingPermitUnload &&
      this.#toldOnClose(tab)
    ) {
      const next = this._findTabToBlurTo(tab);
      if (next) {
        this.warmupTab(next);
      }
      tab._pendingPermitUnload = true;
      const { permitUnload } = browser.permitUnload();
      tab._pendingPermitUnload = false;
      if (tab.closing || !permitUnload) {
        return false;
      }
    }
    const cached = this._tabLayerCache.indexOf(tab);
    if (cached != -1) {
      this._tabLayerCache.splice(cached, 1);
    }
    let closeWindow = false;
    let replace = false;
    if (this.#isLastTab(tab)) {
      closeWindow =
        closeWindowWithLastTab ??
        (!win.toolbar.visible ||
          Services.prefs.getBoolPref("browser.tabs.closeWindowWithLastTab"));
      if (closeWindow) {
        win.skipNextCanClose = true;
      }
      if (closeWindow && closeWindowFastpath && !this._removingTabs.size) {
        this.#windowIsClosing = win.closeWindow(
          true,
          win.warnAboutClosingWindow,
          "close-last-tab"
        );
        return false;
      }
      replace = true;
    }
    if (!(tab == this.selectedTab && browser._sharingState?.webRTC?.screen)) {
      this.#blur(tab);
    }
    tab._endRemoveArgs = [closeWindow, replace];
    if (closeWindow && adoptedByTab) {
      this.#stopHearing(tab);
      return true;
    }
    if (!adoptedByTab && tab.soundPlaying) {
      browser.mute(true);
    }
    tab.closing = true;
    this._removingTabs.add(tab);
    if (replace) {
      // Selected as the closing tab leaves (`_endRemoveTab`).
      this.addTrustedTab(win.BROWSER_NEW_TAB_URL, { tabIndex: 0 });
    }
    this.replaceInSuccession(tab, tab.successor);
    this.setSuccessor(tab, null);
    tab.dispatchEvent(
      new win.CustomEvent("TabClose", {
        bubbles: true,
        detail: {
          adoptedBy: adoptedByTab,
          skipSessionStore,
          isUserTriggered,
          telemetrySource,
        },
      })
    );
    if (this.tabs.length == 2) {
      for (const other of this.tabs) {
        const context = other.linkedBrowser.browsingContext;
        if (context) {
          context.hasSiblings = false;
        }
      }
    }
    this.readNotificationBox(browser)?._stack?.remove();
    this.#stopHearing(tab);
    if (!adoptedByTab) {
      this._registerOpenPage(browser, null);
    }
    browser.removeAttribute("primary");
    return true;
  }

  /**
   * The second half of a close: the tab and its page leave the window.
   *
   * @param {Element} tab
   */
  _endRemoveTab(tab) {
    if (!tab?._endRemoveArgs) {
      return;
    }
    let [closeWindow, replaced] = tab._endRemoveArgs;
    tab._endRemoveArgs = null;
    if (this.#windowIsClosing) {
      closeWindow = replaced = false;
    }
    this.#lastRelatedTab = new WeakMap();
    this.#blur(tab);
    this._removingTabs.delete(tab);
    if (closeWindow) {
      this.#windowIsClosing = true;
      for (const other of this._removingTabs) {
        this._endRemoveTab(other);
      }
    } else if (replaced) {
      this.#win.gURLBar.select();
    }
    const browser = tab.linkedBrowser;
    if (tab.linkedPanel) {
      browser.destroy();
    }
    if (tab.splitview) {
      this.#queueSplitCheck();
    }
    tab.remove();
    this.#renumber();
    this._switcher?.onTabRemoved(tab);
    const panel = this.getPanel(browser);
    browser.remove();
    this.#tabForBrowser.delete(browser);
    tab.linkedBrowser = null;
    panel.remove();
    if (closeWindow) {
      this.#windowIsClosing = this.#win.closeWindow(
        true,
        this.#win.warnAboutClosingWindow,
        "close-last-tab"
      );
    }
  }

  clearRelatedTabs() {
    this.#lastRelatedTab = new WeakMap();
  }

  #blur(tab) {
    const next = this._findTabToBlurTo(tab);
    // Past the `selectedTab` setter, which refuses a switch while a
    // window-modal dialog is open and would leave a closed tab selected.
    if (next && next != this._selectedTab) {
      this.#select(next, { previousLeaves: true });
    }
  }

  // ----------------------------------------------------------------- hide

  showTab(tab) {
    if (!tab.hidden) {
      return;
    }
    tab.hidden = false;
    tab.dispatchEvent(new this.#win.Event("TabShow", { bubbles: true }));
    lazy.SvalSessionStore.deleteCustomTabValue(tab, "hiddenBy");
  }

  /**
   * Hides `tab`, recording `source` as who hid it, unless it is the
   * selected tab, closing, or sharing the camera, microphone or screen.
   *
   * @param {Element} tab
   * @param {string} [source]
   */
  hideTab(tab, source) {
    // A tab sharing the camera, microphone or screen hides too: a switch
    // hides the Workspace the window leaves, and its call goes on there.
    // An extension's `tabs.hide` refuses such a tab itself.
    if (tab.hidden || tab.selected || tab.closing) {
      return;
    }
    tab.hidden = true;
    this.replaceInSuccession(tab, tab.successor);
    this.setSuccessor(tab, null);
    tab.dispatchEvent(new this.#win.Event("TabHide", { bubbles: true }));
    if (source) {
      lazy.SvalSessionStore.setCustomTabValue(tab, "hiddenBy", source);
    }
  }

  // ----------------------------------------------------------------- move

  /**
   * Moves `tab` to a place among the window's tabs. The move is written to
   * the Workspace tree first, among the tab's siblings under its own parent
   * (`SvalPanelModel.placeAt`), and the window then shows the tree's order,
   * so a tab moved past the end of its group stays the group's last. A tab
   * with no node, or a window with no tab observer, moves at once.
   *
   * @param {Element} tab
   * @param {object} [options]
   * @param {number} [options.tabIndex] Its place among all the tabs.
   * @param {number} [options.elementIndex] Its place among the visible ones.
   * @param {boolean} [options.isUserTriggered]
   * @param {string} [options.telemetrySource]
   * @returns {Promise<boolean>} whether the move was made.
   */
  moveTabTo(tab, options = {}) {
    let {
      elementIndex,
      tabIndex,
      isUserTriggered = false,
      telemetrySource,
    } = options;
    if (typeof elementIndex == "number") {
      tabIndex = this.visibleTabs[elementIndex]?._tPos ?? this.tabs.length - 1;
    }
    tabIndex = Math.max(0, Math.min(tabIndex, this.tabs.length - 1));
    if (tab._tPos == tabIndex) {
      return Promise.resolve(true);
    }
    // A tab of a split moves its whole split, which lands with its first
    // pane at `tabIndex`; ext-tabs.js turns the panes round itself first
    // when it asks for a place inside the split. Moving forwards, the tabs
    // that slide back to fill the gap count toward `tabIndex`.
    const moving = tab.splitview ?? tab;
    const panes = tab.splitview?.tabs ?? [tab];
    const forwards = tabIndex > panes[0]._tPos;
    const target = this.tabs[forwards ? tabIndex + panes.length - 1 : tabIndex];
    const beside = target?.splitview ?? target ?? null;
    if (beside == moving) {
      return Promise.resolve(true);
    }
    return this.#moveAct(tab, moving, beside, forwards || !beside, {
      isUserTriggered,
      telemetrySource,
    });
  }

  moveTabBefore(tab, target, metrics) {
    return this.#moveNextTo(tab, target, true, metrics);
  }

  moveTabAfter(tab, target, metrics) {
    return this.#moveNextTo(tab, target, false, metrics);
  }

  async moveTabsBefore(tabs, target, metrics) {
    for (const tab of tabs) {
      await this.moveTabBefore(tab, target, metrics);
    }
  }

  async moveTabsAfter(tabs, target, metrics) {
    for (const tab of [...tabs].reverse()) {
      await this.moveTabAfter(tab, target, metrics);
    }
  }

  /**
   * Moves `tab` next to `target`, as {@link moveTabTo} moves it. A split
   * moves whole, as one of its tabs does unless it moves within the split,
   * and a tab moving beside a pane of another split goes beside the split.
   * A move within a split is the split's own order, which the tree keeps
   * through the split's acts, and is made at once.
   *
   * @param {Element} tab
   * @param {Element} target
   * @param {boolean} before
   * @param {object} [metrics]
   * @returns {Promise<boolean>} whether the move was made.
   */
  #moveNextTo(tab, target, before, metrics) {
    if (!target || tab == target) {
      return Promise.resolve(true);
    }
    if (tab.splitview && tab.splitview == target.splitview) {
      this.handleTabMove(
        tab,
        () => (before ? target.before(tab) : target.after(tab)),
        metrics
      );
      return Promise.resolve(true);
    }
    const moving = tab.splitview ?? tab;
    const beside = target.splitview ?? target;
    if (moving == beside) {
      return Promise.resolve(true);
    }
    return this.#moveAct(tab, moving, beside, !before, metrics);
  }

  /**
   * Asks for `moving`, a tab or a split, to go next to `beside`, a tab or a
   * split, or to the end when there is none, as a tree act
   * (`#treeAct`).
   *
   * @param {Element} tab The tab asked about, or a pane of `moving`.
   * @param {Element} moving
   * @param {?Element} beside
   * @param {boolean} after Whether it goes after `beside`.
   * @param {object} [metrics]
   * @returns {Promise<boolean>}
   */
  #moveAct(tab, moving, beside, after, metrics) {
    const panesOf = unit =>
      unit.localName == "sval-split-view" ? unit.tabs : [unit];
    const move = () =>
      this.handleTabMove(
        tab,
        () => {
          if (!beside?.isConnected) {
            this.tabContainer.append(moving);
          } else if (after) {
            beside.after(moving);
          } else {
            beside.before(moving);
          }
        },
        metrics
      );
    // A pin's page stands for no node: the pins keep their pages first in
    // the window (`#pinnedChanged`), outside the Workspace tree, so its move
    // is made at once, as it becomes the pin's while its node's delete is
    // still being written.
    if (tab.pinned) {
      move();
      return Promise.resolve(true);
    }
    return this.#treeAct({
      kind: "move",
      tabs: panesOf(moving),
      plan: () => {
        if (!moving.isConnected || (beside && !beside.isConnected)) {
          return null;
        }
        const own = new Set(panesOf(moving));
        const others = this.tabs.filter(other => !own.has(other));
        let index = others.length;
        if (beside) {
          const besides = panesOf(beside);
          index = after
            ? others.indexOf(besides.at(-1)) + 1
            : others.indexOf(besides[0]);
        }
        return { moved: tab, index };
      },
      apply: shown => {
        if (!shown && moving.isConnected) {
          move();
        }
      },
    });
  }

  moveTabToStart(tab = this.selectedTab) {
    return this.moveTabTo(tab, { tabIndex: 0 });
  }

  moveTabToEnd(tab = this.selectedTab) {
    return this.moveTabTo(tab, { tabIndex: this.tabs.length - 1 });
  }

  /**
   * Runs `move`, which moves `tab` in the container, and fires `TabMove`
   * for each tab it moved, with where the tab was and where it is: its
   * place and the split it is in. A tab of a split moves with its split.
   *
   * @param {Element} tab
   * @param {Function} move
   * @param {object} [metrics] `{isUserTriggered, telemetrySource}`.
   */
  handleTabMove(tab, move, metrics) {
    this.#handleMove(tab.splitview?.tabs ?? [tab], move, metrics);
  }

  #handleMove(tabs, move, metrics) {
    const state = tab => {
      const tabState = { tabIndex: tab._tPos };
      if (tab.visible) {
        tabState.elementIndex = tab.elementIndex;
      }
      if (tab.splitview) {
        tabState.splitViewId = tab.splitview.splitViewId;
      }
      return tabState;
    };
    const before = tabs.map(state);
    move();
    this.#lastRelatedTab = new WeakMap();
    this.#renumber();
    for (const [i, tab] of tabs.entries()) {
      const previousTabState = before[i];
      const currentTabState = state(tab);
      const splitChanged =
        previousTabState.splitViewId != currentTabState.splitViewId;
      if (splitChanged) {
        this.#splitChanged(tab, previousTabState.splitViewId != undefined);
      }
      if (
        previousTabState.tabIndex == currentTabState.tabIndex &&
        !splitChanged
      ) {
        continue;
      }
      tab.dispatchEvent(
        new this.#win.CustomEvent("TabMove", {
          bubbles: true,
          detail: {
            previousTabState,
            currentTabState,
            isUserTriggered: metrics?.isUserTriggered ?? false,
            telemetrySource: metrics?.telemetrySource ?? "unknown",
            byTree: metrics?.byTree === true,
          },
        })
      );
    }
  }

  // ----------------------------------------------------------- split view

  /**
   * Who writes this window's acts on its tabs to the Workspace tree: the
   * window's tab observer (`SvalTabs`) while it is attached, which also
   * shows the tree in the window, as with its splits (`_showSplit`,
   * `_endSplit`). A window with none, a Peek, makes its acts at once.
   *
   * @param {?{write: Function}} writer `write(act)` takes an act as
   *   `#treeAct` does and answers whether its write landed.
   * @returns {?{write: Function}} the writer it replaces.
   */
  setTreeWriter(writer) {
    const was = this.#treeWriter;
    this.#treeWriter = writer;
    return was;
  }

  /**
   * Makes an act on the window's tabs: written to the tree first, by the
   * writer, which then runs `apply`, or `refuse` when the tree refuses the
   * write, and shows the tree. In a window with no writer, `apply` runs at
   * once. The window speaks in tabs alone; the writer turns the plan into
   * the tree's operations for the act's kind.
   *
   * `plan` is read when the write runs, after every act queued before this
   * one has landed and shown, so it describes the window as this act will
   * find it. It returns null when the act has nothing left to act on, as
   * when its split has gone since.
   *
   * @param {object} act
   * @param {string} act.kind What the act does to the tree: "split",
   *   "close", "move" or "duplicate".
   * @param {Element[]} act.tabs The tabs the act names. Its write waits for
   *   each of them to be filed.
   * @param {Function} act.plan For "split": `{splits, moved, closed}`,
   *   every split of the window as the act leaves it, each as its tabs in
   *   pane order, the tabs the act puts into, out of or within a split, and
   *   the panes it closes. For "close": `{closed}`, the tabs it closes.
   *   For "move": `{moved, index}`, the tab moving, or a pane of its
   *   split, and how many of the other tabs come before it once moved. For
   *   "duplicate": `{original, url, title, userContextId, tabIndex}`, the
   *   tab copied and the page, jar and place of its copy. Or null.
   * @param {Function} [act.pending] Shows the act in the window while its
   *   write waits, run as the act is queued.
   * @param {Function} act.apply Makes the act in the window. Given true
   *   when the writer changed the tree and shows it after, which moves the
   *   tabs of a move itself, and what the write's landing gives the act,
   *   such as a copy's node id and jar. Returns the tab it opened, if any.
   * @param {Function} [act.refuse] Takes back what `pending` showed, when
   *   the write does not land.
   * @returns {Promise<boolean>} whether the act was made.
   */
  #treeAct({ kind, tabs, plan, pending, apply, refuse }) {
    if (this.#treeWriter) {
      return this.#treeWriter.write({
        kind,
        tabs,
        plan,
        pending,
        apply,
        refuse,
      });
    }
    if (!plan()) {
      return Promise.resolve(false);
    }
    apply();
    return Promise.resolve(true);
  }

  /**
   * The window's splits as an act leaves them, each as its tabs in pane
   * order, with `change` given each split's tabs and answering the tabs it
   * keeps. A tab closing is in none, and neither is a pane of `closed`.
   *
   * @param {Function} change `(split, tabs) => tabs`.
   * @param {Element[]} [closed]
   * @returns {Element[][]}
   */
  #splitsAfter(change, closed = []) {
    const gone = new Set(closed);
    return this.splitViews
      .map(split =>
        change(
          split,
          split.tabs.filter(tab => !tab.closing && !gone.has(tab))
        ).filter(tab => !gone.has(tab))
      )
      .filter(panes => panes.length > 1);
  }

  /**
   * Shows `tabs` side by side as a new split, where `insertBefore` is, or
   * at the end. A tab of another window moves here first. The split is
   * written to the tree before the window shows it, so in a window whose
   * splits the tree holds, the split comes later and the answer is null.
   *
   * @param {Element[]} tabs In pane order.
   * @param {object} [options]
   * @param {number} [options.id] The split's id.
   * @param {Element} [options.insertBefore] A tab or a split.
   * @param {object} [options.metricsContext] Carried by each `TabMove`.
   * @returns {Element|null} the split, or null when no tab joined it or the
   *   tree has yet to hold it.
   */
  addTabSplitView(tabs, options = {}) {
    if (!tabs?.length) {
      throw new Error("A split needs a tab");
    }
    const ours = tabs.map(tab => this.#adopted(tab)).filter(Boolean);
    let split = null;
    this.#treeAct({
      kind: "split",
      tabs: ours,
      plan: () => {
        const panes = ours.filter(
          tab => tab.isOpen && tab.documentGlobal == this.#win
        );
        if (!panes.length) {
          return null;
        }
        const taken = new Set(panes);
        return {
          splits: [
            ...this.#splitsAfter((_, each) =>
              each.filter(tab => !taken.has(tab))
            ),
            panes,
          ],
          moved: panes,
          closed: [],
        };
      },
      apply: () => {
        split = this.#makeSplit(
          ours.filter(tab => tab.isOpen),
          options
        );
      },
    });
    return split;
  }

  /**
   * `tab`, or the tab that stands for it here once moved from another
   * window, or null when the move was refused.
   *
   * @param {Element} tab
   * @returns {Element|null}
   */
  #adopted(tab) {
    if (tab.documentGlobal == this.#win) {
      return tab;
    }
    return this.adoptTab(tab, {
      tabIndex: this.tabs.length,
      selectTab: tab.selected,
    });
  }

  #makeSplit(tabs, { id = null, insertBefore = null, metricsContext } = {}) {
    if (!tabs?.length) {
      return null;
    }
    const split = this.#doc.createXULElement("sval-split-view");
    split.splitViewId = id || lazy.SvalSessionStore.getNextSplitViewId();
    this.tabContainer.insertBefore(
      split,
      insertBefore?.isConnected
        ? (insertBefore.splitview ?? insertBefore)
        : null
    );
    this.#addToSplit(split, tabs, { metricsContext });
    if (!split.tabs.length) {
      split.remove();
      return null;
    }
    this.tabContainer.dispatchEvent(
      new this.#win.CustomEvent("SplitViewCreated", { bubbles: true })
    );
    return split;
  }

  /**
   * Adds `tabs` to `split`, as its `addTabs` asks: after its panes, or
   * before the pane at `options.indexOfReplacedTab`. A tab of another
   * window moves here first.
   *
   * @param {Element} split
   * @param {Element[]} tabs
   * @param {object} [options]
   * @param {number} [options.indexOfReplacedTab] The pane the first of
   *   `tabs` goes before, or -1 for after the last.
   * @param {object} [options.metricsContext]
   */
  _addToSplitView(split, tabs, options = {}) {
    const ours = tabs.map(tab => this.#adopted(tab)).filter(Boolean);
    const before =
      options.indexOfReplacedTab > -1
        ? split.tabs[options.indexOfReplacedTab]
        : null;
    this.#treeAct({
      kind: "split",
      tabs: ours,
      plan: () => {
        const adding = ours.filter(
          tab => tab.isOpen && tab.documentGlobal == this.#win
        );
        if (!split.isConnected || !adding.length) {
          return null;
        }
        const taken = new Set(adding);
        return {
          splits: this.#splitsAfter((each, panes) => {
            const kept = panes.filter(tab => !taken.has(tab));
            if (each != split) {
              return kept;
            }
            const at = kept.indexOf(before);
            return at < 0
              ? [...kept, ...adding]
              : [...kept.slice(0, at), ...adding, ...kept.slice(at)];
          }),
          moved: adding,
          closed: [],
        };
      },
      apply: () =>
        this.#addToSplit(
          split,
          ours.filter(tab => tab.isOpen),
          {
            ...options,
            indexOfReplacedTab: before ? split.tabs.indexOf(before) : -1,
          }
        ),
    });
  }

  /**
   * @param {Element} split
   * @param {Element[]} tabs Tabs of this window.
   * @param {object} [options]
   * @param {number} [options.indexOfReplacedTab]
   * @param {object} [options.metricsContext]
   * @returns {Element[]} the tabs it moved into `split`.
   */
  #addToSplit(split, tabs, { indexOfReplacedTab = -1, metricsContext } = {}) {
    const added = [];
    if (!split.isConnected) {
      return added;
    }
    for (const tab of tabs) {
      if (!tab || tab.splitview == split) {
        continue;
      }
      const before =
        indexOfReplacedTab > -1
          ? (split.tabs[indexOfReplacedTab] ?? null)
          : null;
      this.handleTabMove(
        tab,
        () => split.insertBefore(tab, before),
        metricsContext
      );
      added.push(tab);
    }
    this.#showSplits();
    return added;
  }

  /**
   * Puts `newTab` in the place of `tab`, which closes, as the picker does
   * with the tab the user picks: one act, which closes the pane and fills
   * its place.
   *
   * @param {Element} split
   * @param {Element} tab
   * @param {Element} newTab
   */
  _replaceSplitPane(split, tab, newTab) {
    const ours = this.#adopted(newTab);
    if (!ours) {
      return;
    }
    this.#treeAct({
      kind: "split",
      tabs: [ours],
      plan: () => {
        if (!split.isConnected || !tab.isOpen || !ours.isOpen) {
          return null;
        }
        return {
          splits: this.#splitsAfter((each, panes) => {
            const kept = panes.filter(pane => pane != ours);
            return each == split
              ? kept.map(pane => (pane == tab ? ours : pane))
              : kept;
          }),
          moved: [ours],
          closed: [tab],
        };
      },
      apply: () => {
        const [added] = this.#addToSplit(split, [ours], {
          indexOfReplacedTab: split.tabs.indexOf(tab),
        });
        // Selected first, so closing `tab` does not pick another to show.
        if (added && tab.selected) {
          this.selectedTab = added;
        }
        this.removeTab(tab);
      },
    });
  }

  /**
   * Takes every tab out of `split`, in its place and order, and closes a
   * pane still showing the picker, which the user never filled.
   *
   * @param {Element} split
   */
  _unsplit(split) {
    this.#treeAct({
      kind: "split",
      tabs: split.tabs,
      plan: () => {
        if (!split.isConnected) {
          return null;
        }
        const pickers = split.tabs.filter(isPickerPane);
        return {
          splits: this.#splitsAfter(
            (each, panes) => (each == split ? [] : panes),
            pickers
          ),
          moved: split.tabs.filter(tab => !isPickerPane(tab)),
          closed: pickers,
        };
      },
      apply: () => this.#separate(split),
    });
  }

  #separate(split) {
    for (const tab of split.tabs) {
      if (isPickerPane(tab)) {
        this.removeTab(tab);
      }
    }
    const tabs = split.tabs;
    for (const tab of tabs.toReversed()) {
      this.handleTabMove(tab, () => split.after(tab));
    }
  }

  /**
   * Turns `split`'s panes round, as its `reverseTabs` asks.
   *
   * @param {Element} split
   */
  _reverseSplitView(split) {
    this.#treeAct({
      kind: "split",
      tabs: split.tabs,
      plan: () =>
        split.isConnected
          ? {
              splits: this.#splitsAfter((each, panes) =>
                each == split ? panes.toReversed() : panes
              ),
              moved: split.tabs,
              closed: [],
            }
          : null,
      apply: () => {
        const tabs = split.tabs;
        for (const tab of tabs.slice(1).toReversed()) {
          this.#handleMove([tab], () => tabs[0].before(tab));
        }
        this.#showSplits();
      },
    });
  }

  /**
   * Shows `tabs` side by side as one split, where the first of them is: a
   * split node of the Workspace tree, as the window's tab observer asks.
   * The tree holds it already, so it is no act.
   *
   * @param {Element[]} tabs In pane order.
   */
  _showSplit(tabs) {
    this.#makeSplit(tabs, { insertBefore: tabs[0], metricsContext: BY_TREE });
  }

  /**
   * Takes every tab out of `split`, in its place and order, as the window's
   * tab observer asks for a split the tree does not hold. A pane showing
   * the picker stays, since it is a tab with a node.
   *
   * @param {Element} split
   */
  _endSplit(split) {
    for (const tab of split.tabs.toReversed()) {
      this.handleTabMove(tab, () => split.after(tab), BY_TREE);
    }
  }

  /**
   * Puts `replacement` where `tab` is in its split, beside it, as the
   * window's tab observer asks when it opens a pane's node again in another
   * jar. Closing `tab` afterwards leaves the split holding as many panes.
   *
   * @param {Element} tab A tab in a split.
   * @param {Element} replacement A tab of this window, in no split.
   */
  _replaceInSplit(tab, replacement) {
    const split = tab.splitview;
    if (split) {
      this.#addToSplit(split, [replacement], {
        indexOfReplacedTab: split.tabs.indexOf(tab),
        metricsContext: BY_TREE,
      });
    }
  }

  /**
   * Puts `tabs` in this order among the places they hold in the window,
   * a split taking the place of its first pane, as the window's tab
   * observer asks to show the order of the Workspace tree. Every other tab
   * keeps its place.
   *
   * @param {Element[]} tabs
   */
  _arrangeTabs(tabs) {
    const container = this.tabContainer;
    const wanted = [
      ...new Set(
        tabs
          .map(tab => tab.splitview ?? tab)
          .filter(unit => unit.parentNode == container)
      ),
    ];
    const units = new Set(wanted);
    const children = [...container.children];
    const held = children.filter(child => units.has(child));
    if (held.every((child, i) => child == wanted[i])) {
      return;
    }
    let next = 0;
    const order = children.map(child =>
      units.has(child) ? wanted[next++] : child
    );
    const before = this.tabs;
    for (const child of order) {
      container.append(child);
    }
    this.#lastRelatedTab = new WeakMap();
    this.#renumber();
    this.#announceArrangement(before, this.tabs);
  }

  /**
   * Fires `TabMove` for an arrangement as the fewest moves of one tab that
   * take the order `before` to `after`, each carrying its indexes at its
   * own step. Extensions hear a move as `tabs.onMoved` and shift every
   * other tab's index themselves, as one `moveTabTo` leaves them to, so
   * a tab the arrangement only shifted reports no move of its own.
   *
   * @param {Element[]} before
   * @param {Element[]} after The same tabs.
   */
  #announceArrangement(before, after) {
    const was = new Map(before.map((tab, i) => [tab, i]));
    const kept = longestRising(after, tab => was.get(tab));
    const order = [...before];
    for (const [i, tab] of after.entries()) {
      if (kept.has(tab)) {
        continue;
      }
      const from = order.indexOf(tab);
      order.splice(from, 1);
      // After the tab it follows in `after`, which is in its place already:
      // kept, or moved at an earlier step.
      const to = i ? order.indexOf(after[i - 1]) + 1 : 0;
      order.splice(to, 0, tab);
      if (from == to) {
        continue;
      }
      const state = tabIndex =>
        tab.splitview
          ? { tabIndex, splitViewId: tab.splitview.splitViewId }
          : { tabIndex };
      tab.dispatchEvent(
        new this.#win.CustomEvent("TabMove", {
          bubbles: true,
          detail: {
            previousTabState: state(from),
            currentTabState: state(to),
            isUserTriggered: BY_TREE.isUserTriggered,
            telemetrySource: BY_TREE.telemetrySource,
            byTree: true,
          },
        })
      );
    }
  }

  /**
   * Moves a split of another window into this one, its tabs with their
   * pages, and splits them here as they were.
   *
   * @param {Element} split
   * @param {object} [options]
   * @param {number} [options.elementIndex]
   * @param {number} [options.tabIndex]
   * @param {boolean} [options.selectTab] Whether to select the tab that
   *   was selected there.
   * @returns {Element|null} the split in this window.
   */
  adoptSplitView(split, { elementIndex, tabIndex, selectTab } = {}) {
    if (split.ownerDocument == this.#doc) {
      return split;
    }
    const selected = selectTab && split.documentGlobal.gBrowser.selectedTab;
    const adopted = [];
    for (const tab of split.tabs) {
      // Read by the extensions' `TabMove` listener, which leaves out the
      // moves a split makes on its way between windows.
      tab.removedByAdoption = true;
      const ours = this.adoptTab(tab, {
        selectTab: tab == selected,
        tabIndex,
        elementIndex,
      });
      if (!ours) {
        continue;
      }
      ours.addedByAdoption = true;
      adopted.push(ours);
      elementIndex = undefined;
      tabIndex = ours._tPos + 1;
    }
    // A split carried in from another window shows as it arrives, as a tab
    // carried in does, and its tabs' arrival files the split's node with
    // them (`SvalTabs`' `#refile`).
    try {
      return this.#makeSplit(adopted, {
        id: split.splitViewId,
        insertBefore: adopted[0],
      });
    } finally {
      for (const tab of adopted) {
        delete tab.addedByAdoption;
      }
    }
  }

  openSplitViewMenu(anchor) {
    this.#doc
      .getElementById("split-view-menu")
      .openPopup(anchor, "after_start");
  }

  /**
   * `tab` entered a split, moved from one to another, or left one. A tab
   * leaving takes its panel out of the split's layout and its width with
   * it; the split it left is looked at once the move is done.
   *
   * @param {Element} tab
   * @param {boolean} wasInSplit
   */
  #splitChanged(tab, wasInSplit) {
    if (wasInSplit) {
      this.tabpanels.removeTabsFromSplitview([tab]);
      const panel = this.#doc.getElementById(tab.linkedPanel);
      panel?.removeAttribute("width");
      panel?.style.removeProperty("width");
    }
    this.#queueSplitCheck();
  }

  /**
   * Looks at the window's splits once the code running now is done, so a
   * caller that moves a split's tabs one at a time finishes first.
   */
  #queueSplitCheck() {
    if (this.#splitCheckQueued) {
      return;
    }
    this.#splitCheckQueued = true;
    this.#win.queueMicrotask(() => {
      this.#splitCheckQueued = false;
      if (!this.#win.closed) {
        this.#checkSplits();
      }
    });
  }

  /**
   * A split left with one tab ends as its Separate does, and one left with
   * none goes.
   */
  #checkSplits() {
    for (const split of this.tabContainer.allSplitViews) {
      // Its other panes closed or left, and the write that took them
      // ended the split in the tree too (`splitShapeOps`).
      if (split.tabs.length == 1) {
        this.#separate(split);
      }
      if (!split.tabs.length) {
        split.remove();
        this.tabContainer.dispatchEvent(
          new this.#win.CustomEvent("SplitViewRemoved", { bubbles: true })
        );
      }
    }
    this.#showSplits();
  }

  /**
   * Shows the split the selected tab is in, its pages side by side, each
   * with its footer, and puts away the split shown before. Callers hear of
   * each through `TabSplitViewActivate` and `TabSplitViewDeactivate`.
   */
  #showSplits() {
    const doc = this.#doc;
    const tabpanels = this.tabpanels;
    const selected = this.selectedTab?.splitview;
    const split = selected?.tabs.length > 1 ? selected : null;
    const was = this.#activeSplit;
    if (was && was != split) {
      const tabs = this.#shownPanes.filter(tab => tab.splitview == was);
      // Kept in the layout's order while hidden, so a split shown again
      // keeps its panes' sizes.
      tabpanels.suspendSplitViewPanels(tabs);
      this.#activeSplit = null;
      this.#shownPanes = [];
      this.#placeNotificationBoxes(tabs);
      this.tabContainer.dispatchEvent(
        new this.#win.CustomEvent("TabSplitViewDeactivate", {
          bubbles: true,
          detail: { tabs, splitview: was },
        })
      );
    }
    const button = doc.getElementById("split-view-button");
    if (!split) {
      if (button) {
        button.hidden = true;
        button.removeAttribute("data-active-index");
      }
      return;
    }
    const tabs = split.tabs;
    for (const tab of tabs) {
      this._insertBrowser(tab);
      const panel = doc.getElementById(tab.linkedPanel);
      if (!panel.querySelector("split-view-footer")) {
        const footer = doc.createXULElement("split-view-footer");
        footer.setTab(tab);
        panel.querySelector(".browserStack").append(footer);
      }
      tab.linkedBrowser.docShellIsActive = true;
      panel.classList.add("split-view-panel-active");
    }
    tabpanels.splitViewPanels = tabs.map(tab => tab.linkedPanel);
    this.#activeSplit = split;
    this.#shownPanes = tabs;
    this.#placeNotificationBoxes(tabs);
    if (button) {
      button.hidden = false;
      button.setAttribute("data-active-index", tabs.indexOf(this.selectedTab));
    }
    this.tabContainer.dispatchEvent(
      new this.#win.CustomEvent("TabSplitViewActivate", {
        bubbles: true,
        detail: { tabs, splitview: split },
      })
    );
  }

  /**
   * Puts each of `tabs`' notification bars where it shows: in its own pane
   * while its split shows, so a bar stays with its page, or else in the
   * window's notification deck.
   *
   * @param {Element[]} tabs
   */
  #placeNotificationBoxes(tabs) {
    for (const tab of tabs) {
      const stack = this.readNotificationBox(tab.linkedBrowser)?._stack;
      if (stack) {
        this.#placeNotificationBox(tab.linkedBrowser, stack);
      }
    }
  }

  #placeNotificationBox(browser, stack) {
    const split = this.getTabForBrowser(browser)?.splitview;
    if (split && split == this.#activeSplit) {
      const container = this.getBrowserContainer(browser);
      if (stack.parentNode != container) {
        container.insertBefore(stack, container.querySelector(".browserStack"));
      }
      return;
    }
    if (stack.parentNode != this.getTabNotificationDeck()) {
      this.getTabNotificationDeck().append(stack);
    }
    if (browser == this.selectedBrowser) {
      this._updateVisibleNotificationBox(browser);
    }
  }

  // ---------------------------------------------------------------- adopt

  /**
   * Moves `tab` of another window into this one whole: the same browsing
   * context and document, or, for a lazy tab, the same page state.
   *
   * @param {Element} tab
   * @param {object} [options]
   * @returns {Element|null} the tab in this window, or null when the windows
   *   may not share a page.
   */
  adoptTab(tab, options = {}) {
    // Before any tab opens here for it: an extension's id for `tab` goes to
    // that one as it opens (`adoptedTab`).
    if (!this.#maySharePagesWith(tab.documentGlobal)) {
      return null;
    }
    const { elementIndex, tabIndex, selectTab = false } = options;
    const browser = tab.linkedBrowser;
    const ours = this.addWebTab("about:blank", {
      eventDetail: { adoptedTab: tab },
      preferredRemoteType: browser.remoteType,
      initialBrowsingContextGroupId: browser.browsingContext?.group.id,
      elementIndex,
      tabIndex,
      createLazyBrowser: !tab.linkedPanel,
      userContextId: tab.getAttribute("usercontextid") || 0,
      skipLoad: true,
    });
    if (selectTab) {
      this.selectedTab = ours;
    }
    if (!this.swapBrowsersAndCloseOther(ours, tab)) {
      this.removeTab(ours);
      return null;
    }
    return ours;
  }

  /**
   * Moves `tab`, or the split it is in, into a new window of its own, which
   * adopts it as it starts (`gBrowserInit.getTabToAdopt`). A window's only
   * tab stays, and so does a private window's, which stays in its session.
   *
   * @param {Element} tab
   * @param {object} [features] The new window's features, by name.
   * @returns {Window|null} the new window.
   */
  replaceTabWithWindow(tab, features = {}) {
    if (
      this.tabs.length == 1 ||
      lazy.PrivateBrowsingUtils.isWindowPrivate(this.#win)
    ) {
      return null;
    }
    const args = Cc["@mozilla.org/array;1"].createInstance(Ci.nsIMutableArray);
    args.appendElement(tab.splitview ?? tab);
    return lazy.BrowserWindowTracker.openWindow({
      features: Object.entries(features)
        .map(([name, value]) => `${name}=${value}`)
        .join(","),
      openerWindow: this.#win,
      // The tab keeps its session, so its window is normal, as this one is.
      private: false,
      args,
    });
  }

  /**
   * Whether `adoptTab` can take `tab` into this window, which a caller
   * asks before it writes the move: the two windows may share a page
   * (`swapBrowsersAndCloseOther`), and neither the tab nor its window is
   * closing.
   *
   * @param {Element} tab A tab of another window.
   * @returns {boolean}
   */
  mayAdopt(tab) {
    const otherWin = tab?.documentGlobal;
    return (
      !!otherWin &&
      !otherWin.closed &&
      tab.isOpen &&
      !!tab.linkedBrowser &&
      this.#maySharePagesWith(otherWin)
    );
  }

  /**
   * @param {Window} otherWin
   * @returns {boolean} whether this window and `otherWin` may share a
   *   page: both private or neither, a private one in the same jar, and
   *   both Fission's or neither.
   */
  #maySharePagesWith(otherWin) {
    const win = this.#win;
    const isPrivate = w => lazy.PrivateBrowsingUtils.isWindowPrivate(w);
    if (isPrivate(win) != isPrivate(otherWin)) {
      return false;
    }
    if (
      otherWin != win &&
      isPrivate(win) &&
      otherWin.gBrowser.defaultUserContextId != this.defaultUserContextId
    ) {
      return false;
    }
    return win.gFissionBrowser == otherWin.gFissionBrowser;
  }

  /**
   * Gives `ours` the page of `other`, a tab of any window, and closes
   * `other` as adopted.
   *
   * @param {Element} ours
   * @param {Element} other
   * @returns {boolean} false when the two windows may not share a page.
   */
  swapBrowsersAndCloseOther(ours, other) {
    const otherWin = other.documentGlobal;
    if (!this.#maySharePagesWith(otherWin)) {
      return false;
    }
    const ourBrowser = ours.linkedBrowser;
    const otherBrowser = other.linkedBrowser;
    if (ourBrowser.isRemoteBrowser != otherBrowser.isRemoteBrowser) {
      return false;
    }
    if (otherBrowser.hasAttribute("usercontextid")) {
      ourBrowser.setAttribute(
        "usercontextid",
        otherBrowser.getAttribute("usercontextid")
      );
    }
    const otherModel = otherWin.gBrowser;
    const pending = !other.linkedPanel;
    const stateFlags =
      otherModel._getTabProgressListener(other)?._stateFlags ?? 0;
    if (other._soundPlayingAttrRemovalTimer) {
      lazy.clearTimeout(other._soundPlayingAttrRemovalTimer);
      other._soundPlayingAttrRemovalTimer = 0;
      other.removeAttribute("soundplaying");
      otherModel._tabAttrModified(other, ["soundplaying"]);
    }
    if (
      !otherModel._beginRemoveTab(other, {
        adoptedByTab: ours,
        closeWindowWithLastTab: true,
      })
    ) {
      return false;
    }
    const [closeWindow] = other._endRemoveArgs;
    if (closeWindow) {
      otherWin.windowUtils.suppressAnimation(true);
      otherWin.docShell.treeOwner.QueryInterface(Ci.nsIBaseWindow).visibility =
        false;
    }
    const changed = [];
    for (const name of [
      "muted",
      "discarded",
      "undiscardable",
      "soundplaying",
    ]) {
      if (other.hasAttribute(name)) {
        ours.toggleAttribute(name, true);
        changed.push(name);
      }
    }
    if (other.muted) {
      ours.muteReason = other.muteReason;
      if (ours.linkedPanel) {
        ourBrowser.mute();
      }
    }
    if (other.hasAttribute("usercontextid")) {
      ours.setUserContextId(other.getAttribute("usercontextid"));
      changed.push("usercontextid");
    }
    if (other.hasAttribute("sharing")) {
      ours.setAttribute("sharing", other.getAttribute("sharing"));
      changed.push("sharing");
      ourBrowser._sharingState = otherBrowser._sharingState;
      lazy.webrtcUI.swapBrowserForNotification(otherBrowser, ourBrowser);
    }
    if (other.hasAttribute("pictureinpicture")) {
      ours.toggleAttribute("pictureinpicture", true);
      changed.push("pictureinpicture");
      other.dispatchEvent(
        new otherWin.CustomEvent("TabSwapPictureInPicture", { detail: ours })
      );
    }
    const sourceBrowserId = otherBrowser.browserId;
    if (pending) {
      ours.initializingTab = true;
      delete ourBrowser._cachedCurrentURI;
      lazy.SvalSessionStore.setTabState(
        ours,
        lazy.SvalSessionStore.getTabState(other)
      );
      delete ours.initializingTab;
      this.#swapOpenPages(ourBrowser, otherBrowser);
    } else {
      if (!ourBrowser.mIconURL && otherBrowser.mIconURL) {
        this.setIcon(ours, otherBrowser.mIconURL);
      }
      if (other.hasAttribute("busy")) {
        ours.setAttribute("busy", "true");
        changed.push("busy");
        if (ours.selected) {
          this._isBusy = true;
        }
      }
      this._swapBrowserDocShells(ours, otherBrowser, stateFlags);
    }
    lazy.SitePermissions.copyTemporaryPermissions(
      sourceBrowserId,
      otherBrowser,
      ourBrowser
    );
    // A find bar lives in its tab's panel and goes with it, so ours takes
    // the text and the open bar, as tabbrowser's swap carries them.
    // TranslationsParent follows the page's find bar to leave eager mode
    // when it closes.
    const otherFindBar = other._findBar;
    if (otherFindBar && otherFindBar.findMode == otherFindBar.FIND_NORMAL) {
      const text = otherFindBar._findField.value;
      const wasOpen = !otherFindBar.hidden;
      this.getFindBar(ours).then(findBar => {
        if (!findBar) {
          return;
        }
        findBar._findField.value = text;
        if (wasOpen) {
          findBar.onFindCommand();
        }
      });
    }
    otherModel._registerOpenPage(otherBrowser, null);
    if (closeWindow) {
      otherWin.close();
    } else {
      otherModel._endRemoveTab(other);
    }
    this.setTabTitle(ours);
    if (ours.selected) {
      this.updateCurrentBrowser();
    }
    if (changed.length) {
      this._tabAttrModified(ours, changed);
    }
    return true;
  }

  /**
   * Swaps the documents of `ours` and `otherBrowser`, keeping each tab's
   * listeners on its own browser.
   *
   * @param {Element} ours
   * @param {Element} otherBrowser
   * @param {number} [stateFlags] The other page's last load state.
   */
  _swapBrowserDocShells(ours, otherBrowser, stateFlags = 0) {
    this._insertBrowser(ours);
    const ourBrowser = ours.linkedBrowser;
    this.#stopHearing(ours);
    this.#swapOpenPages(ourBrowser, otherBrowser);
    const otherModel = otherBrowser.documentGlobal.gBrowser;
    if (!this._switcher) {
      otherBrowser.docShellIsActive = this.shouldActivateDocShell(ourBrowser);
    }
    // `nsFrameLoader::SwapWithOtherRemoteLoader` refuses a browser with no
    // layout frame, and `swapDocShells` catches the refusal and swaps the
    // page's fields alone. A browser has none in a hidden container, or in
    // the panel of a split that is not on screen, which the tab panels lay
    // out only while it is active.
    const containers = [ourBrowser, otherBrowser].map(b =>
      b.ownerDocument.getElementById("browser")
    );
    const wereHidden = containers.map(c => c.hidden);
    for (const container of containers) {
      container.hidden = false;
    }
    const dormant = [ourBrowser, otherBrowser]
      .map(b => b.closest(".split-view-panel:not(.split-view-panel-active)"))
      .filter(Boolean);
    for (const panel of dormant) {
      panel.classList.add("split-view-panel-active");
    }
    const ourKey = ourBrowser.permanentKey;
    ourBrowser.permanentKey = otherBrowser.permanentKey;
    otherBrowser.permanentKey = ourKey;
    try {
      ourBrowser.swapDocShells(otherBrowser);
    } catch (error) {
      otherBrowser.permanentKey = ourBrowser.permanentKey;
      ourBrowser.permanentKey = ourKey;
      throw error;
    } finally {
      containers.forEach((c, i) => (c.hidden = wereHidden[i]));
      for (const panel of dormant) {
        panel.classList.remove("split-view-panel-active");
      }
    }
    ours.permanentKey = ourBrowser.permanentKey;
    const otherTab = otherModel?.getTabForBrowser(otherBrowser);
    if (otherTab) {
      otherTab.permanentKey = otherBrowser.permanentKey;
    }
    this.#hear(ours, { stateFlags });
  }

  /**
   * Swaps the pages of two tabs, each staying in its own window.
   *
   * @param {Element} ours
   * @param {Element} other
   */
  swapBrowsers(ours, other) {
    const otherModel = other.linkedBrowser.getTabBrowser();
    otherModel._stopHearing(other);
    this._swapBrowserDocShells(ours, other.linkedBrowser);
    otherModel._hear(other);
  }

  #swapOpenPages(ourBrowser, otherBrowser) {
    const ours = ourBrowser.registeredOpenURI;
    delete ourBrowser.registeredOpenURI;
    if (otherBrowser.registeredOpenURI) {
      ourBrowser.registeredOpenURI = otherBrowser.registeredOpenURI;
      delete otherBrowser.registeredOpenURI;
    }
    if (ours) {
      otherBrowser.registeredOpenURI = ours;
    }
  }

  // ------------------------------------------------------------- progress

  #hear(tab, options) {
    this.#progress.set(
      tab,
      new TabProgress(this, tab, tab.linkedBrowser, options)
    );
  }

  #stopHearing(tab) {
    this.#progress.get(tab)?.stop();
    this.#progress.delete(tab);
  }

  /**
   * Hears `tab`'s page again, for another window's `swapBrowsers`.
   *
   * @param {Element} tab
   */
  _hear(tab) {
    this.#hear(tab);
  }

  /**
   * Stops hearing `tab`'s page, for another window's `swapBrowsers`.
   *
   * @param {Element} tab
   */
  _stopHearing(tab) {
    this.#stopHearing(tab);
  }

  _getTabProgressListener(tab) {
    return this.#progress.get(tab);
  }

  addProgressListener(listener) {
    if (!this.#progressListeners.includes(listener)) {
      this.#progressListeners.push(listener);
    }
  }

  removeProgressListener(listener) {
    this.#progressListeners = this.#progressListeners.filter(
      l => l != listener
    );
  }

  addTabsProgressListener(listener) {
    if (!this.#tabsProgressListeners.includes(listener)) {
      this.#tabsProgressListeners.push(listener);
    }
  }

  removeTabsProgressListener(listener) {
    this.#tabsProgressListeners = this.#tabsProgressListeners.filter(
      l => l != listener
    );
  }

  /**
   * Tells the progress listeners of `browser`'s news: the window's, when it
   * is the selected browser, and the tabs', with the browser first.
   *
   * @param {Element|null} browser Null for the selected browser.
   * @param {string} method The `nsIWebProgressListener` method.
   * @param {Array} args Its arguments.
   * @param {boolean} [callGlobal] Whether to tell the window's listeners.
   * @param {boolean} [callTabs] Whether to tell the tabs' listeners.
   * @returns {boolean} false when a listener answered false.
   */
  _callProgressListeners(
    browser,
    method,
    args,
    callGlobal = true,
    callTabs = true
  ) {
    let answer = true;
    const call = (listeners, callArgs) => {
      for (const listener of listeners) {
        if (method in listener) {
          try {
            if (!listener[method](...callArgs)) {
              answer = false;
            }
          } catch (error) {
            SvalLog.error(`a tab listener threw: ${describeError(error)}`);
          }
        }
      }
    };
    browser ||= this.selectedBrowser;
    if (callGlobal && browser == this.selectedBrowser) {
      call(this.#progressListeners, args);
    }
    if (callTabs) {
      call(this.#tabsProgressListeners, [browser, ...args]);
    }
    return answer;
  }

  /**
   * Lists `browser`'s page in the address bar's open-tab list, in place of
   * what it listed before; a blank page or null lists nothing.
   *
   * @param {Element} browser
   * @param {nsIURI|null} uri
   */
  _registerOpenPage(browser, uri) {
    const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(this.#win);
    const userContextId = browser.getAttribute("usercontextid") || 0;
    if (browser.registeredOpenURI) {
      lazy.UrlbarProviderOpenTabs.unregisterOpenTab(
        browser.registeredOpenURI.spec,
        userContextId,
        null,
        isPrivate
      );
      delete browser.registeredOpenURI;
    }
    if (uri && !this.#win.isBlankPageURL(uri.spec)) {
      lazy.UrlbarProviderOpenTabs.registerOpenTab(
        uri.spec,
        userContextId,
        null,
        isPrivate
      );
      browser.registeredOpenURI = uri;
    }
  }

  // ------------------------------------------------------ per-tab chrome

  // Reads nothing of `this`: ContentDispatchChooser calls it unbound to ask
  // before an external app opens a link.
  getTabDialogBox(browser) {
    if (!browser) {
      throw new Error("aBrowser is required");
    }
    browser.tabDialogBox ??= new browser.documentGlobal.TabDialogBox(browser);
    return browser.tabDialogBox;
  }

  getTabNotificationDeck() {
    if (!this._tabNotificationDeck) {
      const template = this.#doc.getElementById(
        "tab-notification-deck-template"
      );
      template.replaceWith(template.content);
      this._tabNotificationDeck = this.#doc.getElementById(
        "tab-notification-deck"
      );
    }
    return this._tabNotificationDeck;
  }

  getNotificationBox(browser = this.selectedBrowser) {
    if (!browser._notificationBox) {
      browser._notificationBox = new this.#win.MozElements.NotificationBox(
        element => {
          element.setAttribute("notificationside", "top");
          element.setAttribute(
            "name",
            `tab-notification-box-${this.#notificationBoxCount++}`
          );
          this.#placeNotificationBox(browser, element);
        },
        Services.prefs.getIntPref("security.notification_enable_delay", 500)
      );
    }
    return browser._notificationBox;
  }

  readNotificationBox(browser = this.selectedBrowser) {
    return browser._notificationBox || null;
  }

  _updateVisibleNotificationBox(browser) {
    if (!this._tabNotificationDeck) {
      return;
    }
    const box = this.readNotificationBox(browser);
    this._tabNotificationDeck.selectedViewName = box
      ? box.stack.getAttribute("name")
      : "";
  }

  appendStatusPanel(browser = this.selectedBrowser) {
    browser.insertAdjacentElement("afterend", this.#win.StatusPanel.panel);
  }

  isFindBarInitialized(tab = this.selectedTab) {
    return tab._findBar != undefined;
  }

  getCachedFindBar(tab = this.selectedTab) {
    return tab._findBar;
  }

  async getFindBar(tab = this.selectedTab) {
    if (tab._findBar) {
      return tab._findBar;
    }
    tab._pendingFindBar ??= this.#createFindBar(tab);
    return tab._pendingFindBar;
  }

  async #createFindBar(tab) {
    const win = this.#win;
    const findBar = this.#doc.createXULElement("findbar");
    const browser = tab.linkedBrowser;
    browser.parentNode.insertAdjacentElement("afterend", findBar);
    await new Promise(resolve => win.requestAnimationFrame(resolve));
    delete tab._pendingFindBar;
    if (win.closed || tab.closing) {
      return null;
    }
    lazy.slideFindBar(findBar);
    findBar.browser = browser;
    findBar._findField.value = this._lastFindValue;
    tab._findBar = findBar;
    tab.dispatchEvent(new win.Event("TabFindInitialized", { bubbles: true }));
    return findBar;
  }

  /**
   * Shows the bar that offers a refresh or redirect the page asked for and
   * Sval held back, as `RefreshBlockerParent` asks.
   *
   * @param {JSWindowActorParent} actor The page's `RefreshBlocker` actor.
   * @param {Element} browser
   * @param {object} data `{URI, delay, sameURI}`.
   */
  refreshBlocked(actor, browser, data) {
    const box = this.getNotificationBox(browser);
    const label = {
      "l10n-id": data.sameURI
        ? "refresh-blocked-refresh-label"
        : "refresh-blocked-redirect-label",
    };
    const shown = box.getNotificationWithValue("refresh-blocked");
    if (shown) {
      shown.label = label;
      return;
    }
    box.appendNotification(
      "refresh-blocked",
      {
        label,
        image: "chrome://browser/skin/notification-icons/popup.svg",
        priority: box.PRIORITY_INFO_MEDIUM,
      },
      [
        {
          "l10n-id": "refresh-blocked-allow",
          callback() {
            actor.sendAsyncMessage("RefreshBlocker:Refresh", data);
          },
        },
      ]
    );
  }

  // ------------------------------------------- icon, title, sound, sharing

  _tabAttrModified(tab, changed) {
    if (tab.closing) {
      return;
    }
    tab.dispatchEvent(
      new this.#win.CustomEvent("TabAttrModified", {
        bubbles: true,
        cancelable: false,
        detail: { changed },
      })
    );
  }

  setDefaultIcon(tab, uri) {
    if (uri && uri.spec in PAGE_ICONS) {
      this.setIcon(tab, PAGE_ICONS[uri.spec]);
    }
  }

  /**
   * Sets the tab's icon. A remote address is refused: an icon is drawn
   * from a local or data URL the favicon service made.
   *
   * @param {Element} tab
   * @param {string|nsIURI} [iconURL]
   * @param {string|nsIURI} [originalURL] Where the icon came from.
   * @param {boolean} [clearImageFirst]
   */
  setIcon(tab, iconURL = "", originalURL = iconURL, clearImageFirst = false) {
    const asString = url => (url instanceof Ci.nsIURI ? url.spec : url);
    iconURL = asString(iconURL);
    originalURL = asString(originalURL);
    if (
      iconURL &&
      !["chrome:", "about:", "resource:", "data:"].some(scheme =>
        iconURL.startsWith(scheme)
      )
    ) {
      SvalLog.error("a remote tab icon came without a loading principal");
      return;
    }
    const browser = tab.linkedBrowser;
    browser.mIconURL = iconURL;
    if (iconURL != tab.getAttribute("image")) {
      if (clearImageFirst) {
        tab.removeAttribute("image");
      }
      if (iconURL) {
        tab.setAttribute("image", iconURL);
      } else {
        tab.removeAttribute("image");
      }
      this._tabAttrModified(tab, ["image"]);
    }
    this._callProgressListeners(browser, "onLinkIconAvailable", [
      iconURL,
      originalURL,
    ]);
  }

  getIcon(tab) {
    return (tab ? tab.linkedBrowser : this.selectedBrowser).mIconURL;
  }

  setPageInfo(tab, url, description, previewImageURL) {
    if (url) {
      this.#win.PlacesUtils.history
        .update({ url, description, previewImageURL })
        .catch(console.error);
    }
    if (tab) {
      tab.description = description;
    }
  }

  setInitialTabTitle(tab, title, options = {}) {
    if (!options.isContentTitle && this.#win.isBlankPageURL(title)) {
      title = this.tabContainer.emptyTabTitle;
    }
    if (title) {
      if (!tab.getAttribute("label")) {
        tab._labelIsInitialTitle = true;
      }
      this._setTabLabel(tab, title, options);
    }
  }

  /**
   * Labels the tab with its page's title, or its address when the title
   * shows nothing.
   *
   * @param {Element} tab
   * @returns {boolean} whether the label changed.
   */
  setTabTitle(tab) {
    const browser = tab.linkedBrowser;
    let title = browser.contentTitle ?? "";
    if (tab._labelIsInitialTitle) {
      if (!title) {
        return false;
      }
      delete tab._labelIsInitialTitle;
    }
    title = title.trim();
    if (NON_PRINTING.test(title)) {
      title = "";
    }
    const isContentTitle = !!title;
    let isURL = false;
    if (!title) {
      const uri = browser.currentURI;
      if (uri.displaySpec) {
        try {
          title = Services.io.createExposableURI(uri).displaySpec;
        } catch {
          title = uri.displaySpec;
        }
      }
      if (title && !this.#win.isBlankPageURL(title)) {
        isURL = true;
        if (title.length <= 500 || !/^data:[^,]+;base64,/i.test(title)) {
          try {
            title = Services.textToSubURI.unEscapeNonAsciiURI(
              browser.characterSet,
              title
            );
          } catch {
            // Left escaped.
          }
        }
      } else {
        title = this.tabContainer.emptyTabTitle;
      }
    }
    return this._setTabLabel(tab, title, { isContentTitle, isURL });
  }

  setTabLabelForAuthPrompts(tab, label) {
    return this._setTabLabel(tab, label);
  }

  _setTabLabel(tab, label, { beforeTabOpen, isContentTitle, isURL } = {}) {
    if (!label || (isURL && /^about:reader\?url=/.test(label))) {
      return false;
    }
    if (isURL && label.length > 500 && /^data:[^,]+;base64,/i.test(label)) {
      label = label.substring(0, 500) + "…";
    }
    tab._fullLabel = label;
    if (!isContentTitle) {
      label = label.replace(/^[^:]+:\/\/(?:www\.)?/, "");
    }
    label = label.substring(0, LABEL_MAX_LENGTH);
    tab._labelIsContentTitle = isContentTitle;
    if (tab.getAttribute("label") == label) {
      return false;
    }
    const rtl =
      this.#win.windowUtils.getDirectionFromText(label) ==
      Ci.nsIDOMWindowUtils.DIRECTION_RTL;
    tab.setAttribute("label", label);
    tab.setAttribute("labeldirection", rtl ? "rtl" : "ltr");
    if (!beforeTabOpen) {
      this._tabAttrModified(tab, ["label"]);
    }
    if (tab.selected) {
      this.updateTitlebar();
    }
    return true;
  }

  /**
   * The window's title for `browser`'s page: the page's own title where
   * the privacy prefs expose it, after whose page it is in a window with no
   * address bar (`titleOrigin`), and the window's name.
   *
   * @param {Element} browser
   * @returns {string}
   */
  getWindowTitleForBrowser(browser) {
    const win = this.#win;
    const doc = this.#doc;
    if (!this.#titles) {
      this.#titles = {};
      for (const id of [
        "mainWindowTitle",
        "privateWindowTitle",
        "privateWindowSuffixForContent",
      ]) {
        this.#titles[id] = doc.getElementById(id)?.textContent || "";
      }
    }
    const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
    let content = "";
    if (
      Services.prefs.getBoolPref("privacy.exposeContentTitleInWindow", true) &&
      (!isPrivate ||
        Services.prefs.getBoolPref(
          "privacy.exposeContentTitleInWindow.pbm",
          true
        ))
    ) {
      const origin = lazy.titleOrigin(win, browser.currentURI);
      if (origin) {
        content = `${origin} - `;
      }
      const root = doc.documentElement;
      // An extension's own preface (`windows.update`) comes first, where
      // the extension is promised it, then the Workspace's name.
      for (const name of ["sval-extension-titlepreface", "titlepreface"]) {
        content += root.getAttribute(name) ?? "";
      }
      const tab = this.getTabForBrowser(browser);
      if (tab?._labelIsContentTitle) {
        content += tab.getAttribute("label").replace(/\0/g, "");
      }
    }
    const temporaryPrivate =
      doc.documentElement.getAttribute("privatebrowsingmode") == "temporary";
    const parts = [content];
    if (AppConstants.platform == "macosx" && content && temporaryPrivate) {
      parts.push(this.#titles.privateWindowSuffixForContent);
    }
    if (!content || AppConstants.platform != "macosx") {
      parts.push(
        this.#titles[
          temporaryPrivate ? "privateWindowTitle" : "mainWindowTitle"
        ]
      );
    }
    return parts.filter(Boolean).join(" — ");
  }

  updateTitlebar() {
    this.#doc.title = this.getWindowTitleForBrowser(this.selectedBrowser);
  }

  resetBrowserSharing(browser) {
    const tab = this.getTabForBrowser(browser);
    if (!tab) {
      return;
    }
    // A page that used WebRTC keeps an empty record, which tracks its grace
    // periods.
    browser._sharingState = browser._sharingState?.webRTC ? { webRTC: {} } : {};
    tab.removeAttribute("sharing");
    this._tabAttrModified(tab, ["sharing"]);
  }

  /**
   * Records what `browser`'s page uses, the camera, microphone, screen,
   * location and other devices, and tells the tab's listeners of every
   * change, where the site controls hear it.
   *
   * @param {Element} browser
   * @param {object} state What changed, merged into what the page uses.
   */
  updateBrowserSharing(browser, state) {
    const tab = this.getTabForBrowser(browser);
    if (!tab) {
      return;
    }
    browser._sharingState = Object.assign(browser._sharingState ?? {}, state);
    if ("webRTC" in state) {
      const webRTC = browser._sharingState.webRTC;
      if (webRTC?.sharing && !webRTC.paused) {
        tab.setAttribute("sharing", state.webRTC.sharing);
      } else {
        tab.removeAttribute("sharing");
      }
    }
    this._tabAttrModified(tab, ["sharing"]);
  }

  getTabSharingState(tab) {
    const state = { ...tab.linkedBrowser._sharingState?.webRTC };
    return {
      camera: !!state.camera,
      microphone: !!state.microphone,
      screen: state.screen && state.screen.replace("Paused", ""),
    };
  }

  getTabFromAudioEvent(event) {
    return event.isTrusted ? this.getTabForBrowser(event.originalTarget) : null;
  }

  // --------------------------------------------------------------- events

  #listen() {
    const win = this.#win;
    const on = (type, listener, capture = false) =>
      this.addEventListener(type, listener, capture);

    on("DOMWindowClose", event => {
      let browser = event.target;
      if (!browser.isRemoteBrowser) {
        if (!event.isTrusted) {
          return;
        }
        browser = event.target.docShell.chromeEventHandler;
      }
      if (this.tabs.length == 1) {
        win.skipNextCanClose = true;
        win.close();
        return;
      }
      const tab = this.getTabForBrowser(browser);
      if (tab) {
        this.removeTab(tab, { skipPermitUnload: true });
        event.preventDefault();
      }
    });

    on("pagetitlechanged", event => {
      const browser = event.target;
      const tab = this.getTabForBrowser(browser);
      if (!tab || tab.hasAttribute("pending")) {
        return;
      }
      if (!browser.contentTitle && browser.contentPrincipal.isSystemPrincipal) {
        return;
      }
      if (this.setTabTitle(tab) && !tab.selected && !tab.hasAttribute("busy")) {
        tab.setAttribute("titlechanged", "true");
      }
    });

    for (const type of ["TabPinned", "TabUnpinned"]) {
      this.tabContainer.addEventListener(
        type,
        event => this.#pinnedChanged(event.target),
        true
      );
    }

    on("DOMWillOpenModalDialog", event => this.#promptOpening(event), true);

    on(
      "DOMModalDialogClosed",
      event => {
        if (
          event.detail?.promptType != "beforeunload" ||
          event.detail.areLeaving ||
          event.target.nodeName != "browser"
        ) {
          return;
        }
        event.target.userTypedValue = null;
        if (event.target == this.selectedBrowser) {
          win.gURLBar.setURI();
        }
      },
      true
    );

    const crashed = event => {
      if (!event.isTrusted) {
        return;
      }
      const browser = event.originalTarget;
      if (!event.isTopFrame) {
        lazy.TabCrashHandler.onSubFrameCrash(browser, event.childID);
        return;
      }
      // A preloaded page is in no tab, so it goes with its process.
      if (browser === this.preloadedBrowser) {
        lazy.NewTabPagePreloading.removePreloadedBrowser(win);
        return;
      }
      const restart = event.type == "oop-browser-buildid-mismatch";
      const icon = browser.mIconURL;
      const tab = this.getTabForBrowser(browser);
      if (this.selectedBrowser == browser) {
        lazy.TabCrashHandler.onSelectedBrowserCrash(browser, restart);
      } else {
        lazy.TabCrashHandler.onBackgroundBrowserCrash(browser, restart);
      }
      tab?.removeAttribute("soundplaying");
      if (tab) {
        this.setIcon(tab, icon);
      }
    };
    on("oop-browser-crashed", crashed);
    on("oop-browser-buildid-mismatch", crashed);

    on("DOMAudioPlaybackStarted", event => {
      const tab = this.getTabFromAudioEvent(event);
      if (!tab) {
        return;
      }
      lazy.clearTimeout(tab._soundPlayingAttrRemovalTimer);
      tab._soundPlayingAttrRemovalTimer = 0;
      const changed = [];
      if (tab.hasAttribute("soundplaying-scheduledremoval")) {
        tab.removeAttribute("soundplaying-scheduledremoval");
        changed.push("soundplaying-scheduledremoval");
      }
      if (!tab.hasAttribute("soundplaying")) {
        tab.toggleAttribute("soundplaying", true);
        changed.push("soundplaying");
      }
      this._tabAttrModified(tab, changed);
    });

    on("DOMAudioPlaybackStopped", event => {
      const tab = this.getTabFromAudioEvent(event);
      if (!tab?.hasAttribute("soundplaying")) {
        return;
      }
      tab.toggleAttribute("soundplaying-scheduledremoval", true);
      this._tabAttrModified(tab, ["soundplaying-scheduledremoval"]);
      tab._soundPlayingAttrRemovalTimer = lazy.setTimeout(() => {
        tab.removeAttribute("soundplaying-scheduledremoval");
        tab.removeAttribute("soundplaying");
        this._tabAttrModified(tab, [
          "soundplaying",
          "soundplaying-scheduledremoval",
        ]);
      }, Services.prefs.getIntPref("browser.tabs.delayHidingAudioPlayingIconMS"));
    });

    for (const [type, blocked] of [
      ["DOMAudioPlaybackBlockStarted", true],
      ["DOMAudioPlaybackBlockStopped", false],
    ]) {
      on(type, event => {
        const tab = this.getTabFromAudioEvent(event);
        if (tab && tab.activeMediaBlocked != blocked) {
          tab.toggleAttribute("activemedia-blocked", blocked);
          this._tabAttrModified(tab, ["activemedia-blocked"]);
        }
      });
    }

    on("GloballyAutoplayBlocked", event => {
      const browser = event.originalTarget;
      if (!this.getTabForBrowser(browser)) {
        return;
      }
      lazy.SitePermissions.setForPrincipal(
        browser.contentPrincipal,
        "autoplay-media",
        lazy.SitePermissions.BLOCK,
        lazy.SitePermissions.SCOPE_GLOBAL,
        browser
      );
    });

    on("WillChangeBrowserRemoteness", event => {
      const browser = event.originalTarget;
      const tab = this.getTabForBrowser(browser);
      if (!tab) {
        return;
      }
      tab.dispatchEvent(
        new win.Event("BeforeTabRemotenessChange", { bubbles: true })
      );
      const stateFlags = this.#progress.get(tab)?._stateFlags ?? 0;
      this.#stopHearing(tab);
      const userTypedValue = browser.userTypedValue;
      const startedLoad = browser.didStartLoadSinceLastUserTyping();
      browser.addEventListener(
        "DidChangeBrowserRemoteness",
        () => {
          browser.userTypedValue = userTypedValue;
          if (startedLoad) {
            browser.urlbarChangeTracker.startedLoad();
          }
          // Applies the activeness to the new frame loader.
          const active = browser.docShellIsActive;
          browser.docShellIsActive = active;
          this.#hear(tab, { stateFlags });
          this._callProgressListeners(
            browser,
            "onContentBlockingEvent",
            [
              browser.webProgress,
              null,
              browser.getContentBlockingEvents(),
              true,
            ],
            true,
            false
          );
          if (browser.isRemoteBrowser) {
            tab.removeAttribute("crashed");
          }
          if (this.isFindBarInitialized(tab)) {
            this.getCachedFindBar(tab).browser = browser;
          }
          tab.dispatchEvent(
            new win.Event("TabRemotenessChange", { bubbles: true })
          );
        },
        { once: true }
      );
    });

    on("pageinfo", event => {
      const tab = this.getTabForBrowser(event.originalTarget);
      if (tab) {
        const { url, description, previewImageURL } = event.detail;
        this.setPageInfo(tab, url, description, previewImageURL);
      }
    });
  }

  /**
   * A page's prompt is opening. A prompt of a tab in the background asks
   * for the tab's attention, and selects it only where the site has the
   * user's leave to (`focus-tab-by-prompt`).
   *
   * @param {Event} event
   */
  #promptOpening(event) {
    if (!event.isTrusted) {
      return;
    }
    const win = this.#win;
    const fromWindow = win.Window.isInstance(event.target);
    const tab = fromWindow
      ? this.getTabForBrowser(event.target.docShell.chromeEventHandler)
      : this.getTabForBrowser(event.originalTarget);
    const { detail } = event;
    if (
      detail?.tabPrompt &&
      detail.inPermitUnload &&
      Services.focus.activeWindow
    ) {
      win.focus();
    }
    if (!tab || tab.selected) {
      return;
    }
    if (detail?.tabPrompt && !detail.inPermitUnload) {
      const principal =
        detail.promptPrincipal ||
        (fromWindow ? event.target.document.nodePrincipal : null) ||
        tab.linkedBrowser.contentPrincipal;
      if (!principal || principal.isNullPrincipal) {
        tab.attention = true;
        return;
      }
      if (principal.URI && !principal.isSystemPrincipal) {
        const allowed =
          Services.perms.testPermissionFromPrincipal(
            principal,
            "focus-tab-by-prompt"
          ) == Services.perms.ALLOW_ACTION;
        if (!allowed) {
          this.getTabDialogBox(
            tab.linkedBrowser
          ).onNextPromptShowAllowFocusCheckboxFor(principal);
          tab.attention = true;
          return;
        }
      }
    }
    this.selectedTab = tab;
  }

  handleEvent(event) {
    switch (event.type) {
      case "keydown":
        this.#keyDown(event);
        break;
      case "keypress":
        this.#keyPress(event);
        break;
      case "visibilitychange":
        this.on_visibilitychange();
        break;
      case "framefocusrequested": {
        const tab = this.getTabForBrowser(event.target);
        if (tab && tab != this.selectedTab) {
          this.selectedTab = tab;
          this.#win.focus();
          event.preventDefault();
        }
        break;
      }
      case "activate":
      case "deactivate":
        this.selectedTab.updateLastSeenActive();
        break;
      case "command":
        this.#splitCommand(event.target.id);
        break;
    }
  }

  /**
   * Does what the split view menu's command `id` asks of the split shown.
   *
   * @param {string} id
   */
  #splitCommand(id) {
    const split = this.#activeSplit;
    if (!split) {
      return;
    }
    switch (id) {
      case "splitViewCmd_separateTabs":
        split.unsplitTabs();
        break;
      case "splitViewCmd_reverseTabs":
        split.reverseTabs();
        break;
      case "splitViewCmd_closeTabs":
        split.close();
        break;
    }
  }

  /**
   * The platform's own tab shortcuts that act on key down: close the tab,
   * move it along. A page holding the keyboard (`navigator.keyboard.lock`)
   * answers first.
   *
   * @param {KeyboardEvent} event
   */
  #keyDown(event) {
    if (!event.isTrusted || event.defaultCancelled || event.defaultPrevented) {
      return;
    }
    const { ShortcutUtils } = lazy;
    const action = lazy.ShortcutUtils.getSystemActionForEvent(event);
    if (
      action != null &&
      lazy.KeyboardLockUtils.mustWaitForKeyboardLockRequestedReply(event)
    ) {
      return;
    }
    switch (action) {
      case ShortcutUtils.TOGGLE_CARET_BROWSING:
        this._maybeRequestReplyFromRemoteContent(event);
        return;
      case ShortcutUtils.MOVE_TAB_BACKWARD:
        this.#moveSelectedAlong(-1);
        event.preventDefault();
        return;
      case ShortcutUtils.MOVE_TAB_FORWARD:
        this.#moveSelectedAlong(1);
        event.preventDefault();
        return;
      case ShortcutUtils.CLOSE_TAB:
        this.removeCurrentTab();
        event.preventDefault();
    }
  }

  /**
   * The platform's own shortcuts that act on key press: caret browsing,
   * and on macOS the next and previous tab.
   *
   * @param {KeyboardEvent} event
   */
  #keyPress(event) {
    if (
      !event.isTrusted ||
      event.defaultCancelled ||
      event.defaultPreventedByChrome
    ) {
      return;
    }
    const { ShortcutUtils } = lazy;
    const action = ShortcutUtils.getSystemActionForEvent(event, {
      rtl: this.#win.RTL_UI,
    });
    switch (action) {
      case ShortcutUtils.TOGGLE_CARET_BROWSING:
        if (
          !event.defaultPrevented &&
          !this._maybeRequestReplyFromRemoteContent(event)
        ) {
          this.#toggleCaretBrowsing();
        }
        break;
      case ShortcutUtils.NEXT_TAB:
      case ShortcutUtils.PREVIOUS_TAB:
        if (AppConstants.platform == "macosx") {
          this.tabContainer.advanceSelectedTab(
            action == ShortcutUtils.NEXT_TAB ? 1 : -1,
            true
          );
          event.preventDefault();
        }
        break;
    }
  }

  /**
   * Moves the selected tab one place among the tabs the window shows.
   *
   * @param {number} step 1 for the next place, -1 for the one before.
   */
  #moveSelectedAlong(step) {
    const tab = this.selectedTab;
    const tabs = this.visibleTabs;
    const neighbour = tabs[tabs.indexOf(tab) + step];
    if (neighbour) {
      this.#moveNextTo(tab, neighbour, step < 0);
    }
  }

  /**
   * Turns caret browsing on or off, asking first, as the pref says, before
   * turning it on.
   */
  #toggleCaretBrowsing() {
    const prefs = Services.prefs;
    const SHORTCUT = "accessibility.browsewithcaret_shortcut.enabled";
    const WARN = "accessibility.warn_on_browsewithcaret";
    const ON = "accessibility.browsewithcaret";
    if (!prefs.getBoolPref(SHORTCUT) || this._awaitingCaretPrompt) {
      return;
    }
    const on = prefs.getBoolPref(ON, false);
    if (!on && prefs.getBoolPref(WARN, true)) {
      const check = { value: false };
      const prompts = Services.prompt;
      let pressed;
      try {
        this._awaitingCaretPrompt = true;
        const [title, message, checkbox, turnOn, notNow] =
          this.tabLocalization.formatValuesSync([
            "tabbrowser-confirm-caretbrowsing-title",
            "tabbrowser-confirm-caretbrowsing-message",
            "tabbrowser-confirm-caretbrowsing-checkbox",
            "tabbrowser-confirm-caretbrowsing-turn-on",
            "tabbrowser-confirm-caretbrowsing-not-now",
          ]);
        pressed = prompts.confirmEx(
          this.#win,
          title,
          message,
          prompts.BUTTON_TITLE_IS_STRING * prompts.BUTTON_POS_0 +
            prompts.BUTTON_TITLE_IS_STRING * prompts.BUTTON_POS_1 +
            prompts.BUTTON_POS_1_DEFAULT,
          turnOn,
          notNow,
          null,
          checkbox,
          check
        );
      } catch {
        // A window closing under the prompt leaves caret browsing as it is.
        return;
      } finally {
        this._awaitingCaretPrompt = false;
      }
      if (pressed != 0) {
        if (check.value) {
          prefs.setBoolPref(SHORTCUT, false);
        }
        return;
      }
      if (check.value) {
        prefs.setBoolPref(WARN, false);
      }
    }
    prefs.setBoolPref(ON, !on);
  }

  on_visibilitychange() {
    if (this._switcher) {
      return;
    }
    for (const browser of this.selectedBrowsers) {
      const inactive = this.#doc.hidden && !this.keepsPageShown(browser);
      browser.preserveLayers(inactive);
      browser.docShellIsActive = !inactive;
    }
  }

  /**
   * Sval's language changed: blank tabs take the blank tab's title in it,
   * and the window's title its parts. Those parts are Fluent's to translate
   * in the document, which it does in a later task than the change
   * (`DOMLocalization::OnChange`), so the title waits for them.
   */
  async #onLanguageChange() {
    const was = emptyTitles.get(this.tabContainer);
    const title = this.tabContainer.emptyTabTitle;
    if (was && was !== title) {
      for (const tab of this.tabs) {
        if (tab._fullLabel === was && !tab._labelIsContentTitle) {
          this._setTabLabel(tab, title);
        }
      }
    }
    const parts = Array.from(
      this.#doc.querySelectorAll("#titlestrings > [data-l10n-id]")
    );
    await this.#doc.l10n.translateElements(parts);
    if (this.#win.closed) {
      return;
    }
    this.#titles = null;
    this.updateTitlebar();
  }

  /**
   * Whether `event`, aimed at a remote browser, still waits for the page's
   * own answer (`requestReplyFromRemoteContent`).
   *
   * @param {Event} event
   * @returns {boolean}
   */
  _maybeRequestReplyFromRemoteContent(event) {
    if (event.defaultPrevented) {
      return false;
    }
    if (event.isWaitingReplyFromRemoteContent) {
      return true;
    }
    if (!event.isReplyEventFromRemoteContent && event.target?.isRemoteBrowser) {
      event.requestReplyFromRemoteContent();
      return true;
    }
    return false;
  }
}
