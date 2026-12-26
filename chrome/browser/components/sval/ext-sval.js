/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* globals AppConstants, EventEmitter, ExtensionCommon, ExtensionUtils,
           TabBase, TabManagerBase, TabTrackerBase, WindowBase,
           WindowManagerBase, WindowTrackerBase, extensions, global,
           getCookieStoreIdForTab */

/**
 * The tabs and windows the WebExtension APIs work on, over Sval's tab model
 * (`SvalTabBrowser`): the tab and window trackers, the `Tab` and `Window`
 * wrappers, their managers, `TabContext`, and the helpers the browser's
 * ext-*.js scripts call. Sval's `jar.mn` overrides Firefox's
 * `ext-browser.js` with this file, so every script that reads these globals
 * finds them under the same names.
 *
 * The contract is the shape `ext-tabs-base.js` asks of a subclass and the
 * events `ext-tabs.js` listens for: every tab event is a DOM event of the
 * window whose target is the tab record, `TabOpen` carries
 * `detail.adoptedTab` and `TabClose` `detail.adoptedBy` when a tab moves
 * between windows, and `TabSelect` carries `detail.previousTab`.
 *
 * **Highlighted tabs** are the window's tab on screen and the tabs whose
 * rows are selected beside it in the Workspace panel (spec §10.5), which
 * follows the conventions Firefox's tab strip follows for its
 * multiselection. An extension that highlights tabs selects their rows.
 *
 * Every ext-*.js script shares one global (`ExtensionCommon`'s
 * `_createExtGlobal`), so what the other scripts read is set on `global`,
 * and the rest lives in this block.
 */
{
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    AboutReaderParent: "resource:///actors/AboutReaderParent.sys.mjs",
    BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
    PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
    SvalAddonsNav: "moz-src:///browser/components/sval/SvalAddonsNav.sys.mjs",
    SvalExtensionGroups:
      "moz-src:///browser/components/sval/SvalExtensionGroups.sys.mjs",
    SvalQuickPeek: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
    SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  });

  const { ExtensionError } = ExtensionUtils;
  const { defineLazyGetter } = ExtensionCommon;

  /** What a reader view's address starts with. */
  const READER_PREFIX = "about:reader";

  /** The panel's event for a change of the rows selected (`sval-panel.js`). */
  const SELECTION_CHANGE = "SvalPanelSelectionChange";

  /**
   * @param {?Window} win
   * @returns {?object} the window's tab model, or null for a window that is
   *   no browser window.
   */
  const modelOf = win => lazy.SvalTabBrowser.of(win);

  /**
   * @param {Element} tab
   * @returns {boolean}
   */
  const isPrivate = tab =>
    lazy.PrivateBrowsingUtils.isBrowserPrivate(tab.linkedBrowser);

  // ------------------------------------------------- highlighted tabs

  /**
   * @param {Window} win
   * @returns {?object} the window's `SvalPanelSelection`, or null in a
   *   window whose panel watches no tabs.
   */
  const selectionOf = win =>
    win.SvalPanel?.observer ? win.SvalPanel.selection : null;

  /**
   * @param {Element} tab
   * @returns {?string} the node id the window's panel draws `tab`'s row
   *   under.
   */
  const rowOf = tab =>
    tab.documentGlobal.SvalPanel?.observer?.nodeIdFor(tab) ?? null;

  /**
   * Waits until each of `tabs` has a row to select. A tab just opened is
   * filed in its Workspace a moment after its `TabOpen`, and has no row
   * before (`SvalTabs` `settled`).
   *
   * @param {Window} win
   * @param {Element[]} tabs
   */
  const rowsDrawn = async (win, tabs) => {
    if (tabs.some(tab => !rowOf(tab))) {
      await win.SvalPanel?.observer?.settled();
    }
  };

  /**
   * What `tabs` reads and writes as highlighted tabs, over the panel's
   * selection. Firefox keeps the tab on screen highlighted whatever else
   * is, and so does this.
   */
  const tabHighlights = {
    /**
     * @param {Element} tab
     * @returns {boolean}
     */
    has(tab) {
      if (lazy.SvalQuickPeek.activeTab(tab.documentGlobal) === tab) {
        return true;
      }
      const row = rowOf(tab);
      return !!row && !!selectionOf(tab.documentGlobal)?.holds(row);
    },

    /**
     * @param {Window} win
     * @returns {Element[]} the window's highlighted tabs, in order.
     */
    tabsOf(win) {
      return modelOf(win).tabs.filter(tab => this.has(tab));
    },

    /**
     * Shows `tab` as a click on its row does: it becomes the one selected
     * row. `tabs.update({active: true})`.
     *
     * @param {Element} tab
     */
    select(tab) {
      const win = tab.documentGlobal;
      // A Quick Peek's page is active already while it shows.
      lazy.SvalQuickPeek.activateTab(tab);
      selectionOf(win)?.clear();
    },

    /**
     * Selects `tab`'s row beside the rows selected, and shows it unless
     * `show` is false. `tabs.update({highlighted: true})`.
     *
     * @param {Element} tab
     * @param {object} options
     * @param {boolean} options.show
     * @returns {Promise<void>}
     */
    async add(tab, { show }) {
      const win = tab.documentGlobal;
      await rowsDrawn(win, [tab]);
      if (this.has(tab)) {
        return;
      }
      // Read before the switch: the tab on screen stays highlighted beside
      // `tab`, as Firefox's strip adds its selected tab to a multiselection.
      const rows = [...this.tabsOf(win), tab].map(rowOf).filter(Boolean);
      // Shown first, so `onActivated` comes before `onHighlighted`, as
      // Firefox orders them.
      if (show) {
        modelOf(win).selectedTab = tab;
      }
      selectionOf(win)?.choose(rows);
    },

    /**
     * Takes `tab`'s row out of the rows selected. Firefox shows the next
     * highlighted tab in its place when `tab` is the one on screen.
     * `tabs.update({highlighted: false})`.
     *
     * @param {Element} tab
     */
    remove(tab) {
      const win = tab.documentGlobal;
      const row = rowOf(tab);
      const selection = selectionOf(win);
      if (!row || !selection?.holds(row)) {
        return;
      }
      if (tab.selected) {
        const others = this.tabsOf(win).filter(each => each != tab);
        const next = others.find(each => each._tPos > tab._tPos) ?? others[0];
        if (next) {
          // The switch ends the selection, so the rest of it is chosen again.
          const rest = (selection.chosen() ?? []).filter(id => id !== row);
          modelOf(win).selectedTab = next;
          selection.choose(rest);
          return;
        }
      }
      selection.remove(row);
    },

    /**
     * Shows the first of `tabs` and selects every one's row.
     * `tabs.highlight`.
     *
     * @param {Window} win
     * @param {Element[]} tabs
     * @returns {Promise<void>}
     */
    async set(win, tabs) {
      await rowsDrawn(win, tabs);
      modelOf(win).selectedTab = tabs[0];
      selectionOf(win)?.choose(tabs.map(rowOf).filter(Boolean));
    },
  };

  // ------------------------------------------------------- the trackers

  /** The browser windows, and the tab events and progress of each. */
  class WindowTracker extends WindowTrackerBase {
    addProgressListener(window, listener) {
      modelOf(window).addTabsProgressListener(listener);
    }

    removeProgressListener(window, listener) {
      modelOf(window).removeTabsProgressListener(listener);
    }

    /**
     * @param {object} context An extension's context.
     * @returns {?Window} the browser window in front, leaving out popups,
     *   and private windows for an extension not allowed in them.
     */
    getTopNormalWindow(context) {
      return lazy.BrowserWindowTracker.getTopWindow({
        allowPopups: false,
        allowFromInactiveWorkspace: true,
        ...(context.privateBrowsingAllowed ? {} : { private: false }),
      });
    }
  }

  /**
   * Gives each tab record an id for the life of the process, and turns the
   * windows' tab events into the events the APIs listen for.
   */
  class TabTracker extends TabTrackerBase {
    /** @type {WeakMap<Element, number>} */
    #ids = new WeakMap();
    #nextId = 1;

    /** Tabs whose `onCreated` waits for the turn after their `TabOpen`. */
    #opening = new WeakMap();

    /** Windows whose `onHighlighted` is due at the end of this turn. */
    #highlightDue = new WeakSet();

    /**
     * Each live tab by id. The name is read by
     * `browser_ext_windows_create_tabId.js`.
     *
     * @type {Map<number, Element>}
     */
    _tabIds = new Map();

    /** Tabs another window has taken over, which report no removal. */
    adoptedTabs = new WeakSet();

    init() {
      if (this.initialized) {
        return;
      }
      this.initialized = true;
      for (const type of [
        "TabOpen",
        "TabClose",
        "TabSelect",
        "SvalActiveTabChange",
        SELECTION_CHANGE,
      ]) {
        windowTracker.addListener(type, this);
      }
      windowTracker.addOpenListener(win => this.#windowOpened(win));
      windowTracker.addCloseListener(win => this.#windowClosed(win));
      lazy.AboutReaderParent.addMessageListener(
        "Reader:UpdateReaderButton",
        this
      );
      /* eslint-disable mozilla/balanced-listeners */
      this.on("tab-detached", (_, { nativeTab }) => this.#forget(nativeTab));
      this.on("tab-removed", (_, { nativeTab }) => this.#forget(nativeTab));
      /* eslint-enable mozilla/balanced-listeners */
    }

    getId(nativeTab) {
      const known = this.#ids.get(nativeTab);
      if (known) {
        return known;
      }
      this.init();
      const id = this.#nextId++;
      this.setId(nativeTab, id);
      return id;
    }

    setId(nativeTab, id) {
      if (!nativeTab.parentNode) {
        throw new Error("Cannot attach ID to a destroyed tab.");
      }
      if (nativeTab.documentGlobal.closed) {
        throw new Error("Cannot attach ID to a tab in a closed window.");
      }
      this.#ids.set(nativeTab, id);
      this._tabIds.set(id, nativeTab);
    }

    #forget(nativeTab) {
      const id = this.#ids.get(nativeTab);
      if (!id) {
        return;
      }
      this.#ids.delete(nativeTab);
      if (this._tabIds.get(id) === nativeTab) {
        this._tabIds.delete(id);
      }
    }

    getTab(tabId, default_ = undefined) {
      const nativeTab = this._tabIds.get(tabId);
      if (nativeTab) {
        return nativeTab;
      }
      if (default_ !== undefined) {
        return default_;
      }
      throw new ExtensionError(`Invalid tab ID: ${tabId}`);
    }

    getTabForBrowser(browser) {
      const model = modelOf(browser.documentGlobal);
      if (model) {
        return model.getTabForBrowser(browser);
      }
      // about:addons shows an extension's options page in a <browser> of
      // its own page, which is a tab's.
      if (browser.id === "addon-inline-options") {
        const outer = browser.documentGlobal.docShell.chromeEventHandler;
        return modelOf(outer.documentGlobal).getTabForBrowser(outer);
      }
      return null;
    }

    getBrowserData(browser) {
      let win = browser.documentGlobal;
      if (!win) {
        return { tabId: -1, windowId: -1 };
      }
      const nativeTab = this.getTabForBrowser(browser);
      if (nativeTab) {
        win = nativeTab.documentGlobal;
      } else {
        // An extension's popup or sidebar has no tab, and its window is
        // the browser window it shows in.
        win = win.browsingContext.topChromeWindow;
        if (!windowTracker.isBrowserWindow(win)) {
          return { tabId: -1, windowId: -1 };
        }
      }
      return {
        tabId: nativeTab ? this.getId(nativeTab) : -1,
        windowId: windowTracker.getId(win),
      };
    }

    get activeTab() {
      const win = windowTracker.topWindow;
      return modelOf(win) ? lazy.SvalQuickPeek.activeTab(win) : null;
    }

    /**
     * Sets or clears `nativeTab`'s opener, a tab of the same window.
     *
     * @param {Element} nativeTab
     * @param {number} openerTabId -1 for none.
     */
    setOpener(nativeTab, openerTabId) {
      let opener = null;
      if (openerTabId > -1) {
        opener = this.getTab(openerTabId);
        if (nativeTab.ownerDocument !== opener.ownerDocument) {
          throw new ExtensionError(
            "Opener tab must be in the same window as the tab being updated"
          );
        }
      }
      if (nativeTab.openerTab !== opener) {
        nativeTab.openerTab = opener;
        this.emit("tab-openerTabId", { nativeTab, openerTabId });
      }
    }

    /**
     * @param {Element} nativeTab
     * @returns {?Promise} settles once `nativeTab`'s `onCreated` has gone.
     */
    async maybeWaitForTabOpen(nativeTab) {
      return this.#opening.get(nativeTab)?.promise;
    }

    /**
     * Carries `adoptedTab`'s id to `adoptingTab`, the tab of another window
     * that takes its page, and reports the move as a detach and an attach.
     *
     * @param {Element} adoptingTab
     * @param {Element} adoptedTab
     */
    adopt(adoptingTab, adoptedTab) {
      if (this.adoptedTabs.has(adoptedTab)) {
        return;
      }
      this.adoptedTabs.add(adoptedTab);
      const tabId = this.getId(adoptedTab);
      this.setId(adoptingTab, tabId);
      this.emit("tab-adopted", adoptingTab, adoptedTab);
      if (this.has("tab-detached")) {
        this.emit("tab-detached", {
          nativeTab: adoptedTab,
          adoptedBy: adoptingTab,
          tabId,
          oldWindowId: windowTracker.getId(adoptedTab.documentGlobal),
          oldPosition: adoptedTab._tPos,
        });
      }
      if (this.has("tab-attached")) {
        this.emit("tab-attached", {
          nativeTab: adoptingTab,
          tabId,
          newWindowId: windowTracker.getId(adoptingTab.documentGlobal),
          newPosition: adoptingTab._tPos,
        });
      }
    }

    handleEvent(event) {
      switch (event.type) {
        case "TabOpen":
          this.#tabOpened(event);
          break;
        case "TabClose": {
          const { adoptedBy } = event.detail;
          if (adoptedBy) {
            // The first tab of a window opened for the move has no
            // `adoptedTab` on its `TabOpen`, so the move is handled here.
            this.adopt(adoptedBy, event.target);
          } else {
            this.#emitRemoved(event.target, false);
          }
          break;
        }
        // A Quick Peek's page showing over the selected tab, or going.
        case "SvalActiveTabChange":
        case "TabSelect": {
          const tab = event.target;
          // After `onCreated`, which a new tab's `TabOpen` holds back.
          this.maybeWaitForTabOpen(tab).then(() => {
            if (!tab.parentNode || this.adoptedTabs.has(tab)) {
              return;
            }
            this.#emitActivated(tab, event.detail.previousTab);
            // Firefox's tab strip reports its highlighted tabs at each
            // switch, which is how extensions follow them.
            this.#highlightSoon(tab.documentGlobal);
          });
          break;
        }
        case SELECTION_CHANGE:
          this.#highlightSoon(event.currentTarget);
          break;
      }
    }

    #tabOpened(event) {
      const tab = event.target;
      const { adoptedTab } = event.detail;
      if (adoptedTab) {
        this.adopt(tab, adoptedTab);
        return;
      }
      // The size of the tab on screen, for an `onCreated` wrapper of a tab
      // that has none yet. Read now, since the new tab is often selected by
      // the time `onCreated` goes.
      const { frameLoader } = modelOf(tab.documentGlobal).selectedBrowser;
      const size = {
        width: frameLoader?.lazyWidth ?? 0,
        height: frameLoader?.lazyHeight ?? 0,
      };
      // A turn later, so a tab selected as it opens reports `active`.
      const opening = Promise.withResolvers();
      this.#opening.set(tab, opening);
      Promise.resolve().then(() => {
        this.#opening.delete(tab);
        opening.resolve();
        if (tab.parentNode) {
          this.#emitCreated(tab, size);
        }
      });
    }

    /** @param {object} message Read by `ext-tabs.js` for its `target`. */
    receiveMessage(message) {
      if (
        message.name == "Reader:UpdateReaderButton" &&
        message.data?.isArticle !== undefined
      ) {
        this.emit("tab-isarticle", message);
      }
    }

    #windowOpened(win) {
      const tabToAdopt = win.gBrowserInit.getTabToAdopt();
      if (tabToAdopt) {
        // Ahead of the window's delayed startup, which takes the tab over
        // and forgets which it was.
        if (modelOf(win).isTab(tabToAdopt)) {
          this.adopt(modelOf(win).tabs[0], tabToAdopt);
        }
        return;
      }
      for (const tab of modelOf(win).tabs) {
        this.#emitCreated(tab);
      }
      this.#emitActivated(modelOf(win).tabs[0]);
      if (this.has("tabs-highlighted")) {
        this.#emitHighlighted(win);
      }
    }

    #windowClosed(win) {
      for (const tab of modelOf(win).tabs) {
        // A tab never given an id was never handed to an extension, and
        // `setId` refuses a tab of a closed window.
        if (!this.adoptedTabs.has(tab) && this.#ids.has(tab)) {
          this.#emitRemoved(tab, true);
        }
      }
    }

    #emitActivated(nativeTab, previousTab = undefined) {
      const known = previousTab && !previousTab.closing;
      this.emit("tab-activated", {
        tabId: this.getId(nativeTab),
        previousTabId: known ? this.getId(previousTab) : undefined,
        previousTabIsPrivate: known ? isPrivate(previousTab) : undefined,
        windowId: windowTracker.getId(nativeTab.documentGlobal),
        nativeTab,
      });
    }

    /**
     * Reports `win`'s highlighted tabs once at the end of this turn, however
     * many changes it brings: a switch and the rows it selects are one.
     *
     * @param {Window} win
     */
    #highlightSoon(win) {
      if (!this.has("tabs-highlighted") || this.#highlightDue.has(win)) {
        return;
      }
      this.#highlightDue.add(win);
      Promise.resolve().then(() => {
        this.#highlightDue.delete(win);
        if (!win.closed) {
          this.#emitHighlighted(win);
        }
      });
    }

    #emitHighlighted(win) {
      this.emit("tabs-highlighted", {
        tabIds: tabHighlights.tabsOf(win).map(tab => this.getId(tab)),
        windowId: windowTracker.getId(win),
      });
    }

    #emitCreated(nativeTab, currentTabSize) {
      this.emit("tab-created", { nativeTab, currentTabSize });
    }

    #emitRemoved(nativeTab, isWindowClosing) {
      this.emit("tab-removed", {
        nativeTab,
        tabId: this.getId(nativeTab),
        windowId: windowTracker.getId(nativeTab.documentGlobal),
        isWindowClosing,
      });
    }
  }

  const windowTracker = new WindowTracker();
  const tabTracker = new TabTracker();

  // ------------------------------------------------------- the wrappers

  /** A tab as an extension sees it. */
  class Tab extends TabBase {
    get _favIconUrl() {
      return modelOf(this.window).getIcon(this.nativeTab);
    }

    get attention() {
      return this.nativeTab.attention;
    }

    get audible() {
      return this.nativeTab.soundPlaying;
    }

    get autoDiscardable() {
      return !this.nativeTab.undiscardable;
    }

    get browser() {
      return this.nativeTab.linkedBrowser;
    }

    /** A lazy tab has no panel until its page loads. */
    get discarded() {
      return !this.nativeTab.linkedPanel;
    }

    get frameLoader() {
      return super.frameLoader || { lazyWidth: 0, lazyHeight: 0 };
    }

    get width() {
      return this.frameLoader.lazyWidth;
    }

    get height() {
      return this.frameLoader.lazyHeight;
    }

    get hidden() {
      return this.nativeTab.hidden;
    }

    get sharingState() {
      return modelOf(this.window).getTabSharingState(this.nativeTab);
    }

    get cookieStoreId() {
      return getCookieStoreIdForTab(this, this.nativeTab);
    }

    get openerTabId() {
      const opener = this.nativeTab.openerTab;
      return opener?.parentNode &&
        opener.ownerDocument == this.nativeTab.ownerDocument
        ? tabTracker.getId(opener)
        : null;
    }

    get index() {
      return this.nativeTab._tPos;
    }

    /** A null `muteReason` is the user's mute, a string an extension's id. */
    get mutedInfo() {
      const { muted, muteReason } = this.nativeTab;
      if (muteReason === null) {
        return { muted, reason: "user" };
      }
      if (muteReason) {
        return { muted, reason: "extension", extensionId: muteReason };
      }
      return { muted };
    }

    get lastAccessed() {
      return this.nativeTab.lastAccessed;
    }

    get pinned() {
      return this.nativeTab.pinned;
    }

    get active() {
      // The page on screen, a Quick Peek's while it shows.
      return (
        lazy.SvalQuickPeek.activeTab(this.nativeTab.documentGlobal) ===
        this.nativeTab
      );
    }

    get highlighted() {
      return tabHighlights.has(this.nativeTab);
    }

    get status() {
      return this.nativeTab.getAttribute("busy") === "true"
        ? "loading"
        : "complete";
    }

    get window() {
      return this.nativeTab.documentGlobal;
    }

    get windowId() {
      return windowTracker.getId(this.window);
    }

    get isArticle() {
      return this.nativeTab.linkedBrowser.isArticle;
    }

    get isInReaderMode() {
      return !!this.url?.startsWith(READER_PREFIX);
    }

    get successorTabId() {
      const { successor } = this.nativeTab;
      return successor ? tabTracker.getId(successor) : -1;
    }

    /** The innermost of the Workspace tree's groups that holds the tab. */
    get groupId() {
      return lazy.SvalExtensionGroups.groupIdOfTab(this.nativeTab);
    }

    get splitViewId() {
      return this.nativeTab.splitview?.splitViewId ?? -1;
    }

    /**
     * A closed tab as the session store keeps it, in the shape `convert`
     * gives an open one, for `sessions`.
     *
     * @param {Extension} extension
     * @param {object} tabData A closed tab's data from the session store.
     * @param {?Window} [window] The window it was in, if still open.
     * @returns {object}
     */
    static convertFromSessionStoreClosedData(
      extension,
      tabData,
      window = null
    ) {
      // A closed window's tabs keep their fields at the top level, and a
      // closed tab's inside `state`.
      const state = tabData.state ?? tabData;
      const result = {
        sessionId: String(tabData.closedId),
        index: tabData.pos || 0,
        windowId: window && windowTracker.getId(window),
        highlighted: false,
        active: false,
        pinned: false,
        hidden: state.hidden,
        incognito: Boolean(tabData.state?.isPrivate),
        lastAccessed: state.lastAccessed,
      };
      // The session store's history index counts from one.
      const entry = state.entries.length
        ? state.entries[state.index - 1]
        : null;
      // A closed tab is never the active tab, so `activeTab` grants none.
      if (
        entry &&
        (extension.hasPermission("tabs") ||
          extension.allowedOrigins.matches(entry.url))
      ) {
        result.url = entry.url;
        result.title = entry.title;
        if (tabData.image) {
          result.favIconUrl = tabData.image;
        }
      }
      return result;
    }
  }

  /** A browser window as an extension sees it. */
  class Window extends WindowBase {
    /**
     * @param {object} options Each null to keep it.
     * @param {?number} options.left
     * @param {?number} options.top
     * @param {?number} options.width
     * @param {?number} options.height
     */
    updateGeometry({ left, top, width, height }) {
      const { window } = this;
      if (left !== null || top !== null) {
        window.moveTo(left ?? window.screenX, top ?? window.screenY);
      }
      if (width !== null || height !== null) {
        window.resizeTo(
          width ?? window.outerWidth,
          height ?? window.outerHeight
        );
      }
    }

    get _title() {
      return this.window.document.title;
    }

    // `titlepreface`, which Firefox's own uses, names the window's Workspace
    // (`SvalPanel._applyWindowTitle`).
    setTitlePreface(titlePreface) {
      this.window.document.documentElement.setAttribute(
        "sval-extension-titlepreface",
        titlePreface
      );
      lazy.SvalTabBrowser.of(this.window).updateTitlebar();
    }

    get focused() {
      return this.window.document.hasFocus();
    }

    get top() {
      return this.window.screenY;
    }

    get left() {
      return this.window.screenX;
    }

    get width() {
      return this.window.outerWidth;
    }

    get height() {
      return this.window.outerHeight;
    }

    get incognito() {
      return lazy.PrivateBrowsingUtils.isWindowPrivate(this.window);
    }

    /** Sval opens no browser window that stays on top. */
    get alwaysOnTop() {
      return false;
    }

    get isLastFocused() {
      return this.window === windowTracker.topWindow;
    }

    /**
     * @param {Window} window
     * @returns {string} the API's name for the window's size mode.
     */
    static getState(window) {
      return {
        [window.STATE_MAXIMIZED]: "maximized",
        [window.STATE_MINIMIZED]: "minimized",
        [window.STATE_FULLSCREEN]: "fullscreen",
        [window.STATE_NORMAL]: "normal",
      }[window.windowState];
    }

    get state() {
      return Window.getState(this.window);
    }

    async setState(state) {
      const { window } = this;
      const wanted = {
        maximized: window.STATE_MAXIMIZED,
        minimized: window.STATE_MINIMIZED,
        docked: window.STATE_MINIMIZED,
        normal: window.STATE_NORMAL,
        fullscreen: window.STATE_FULLSCREEN,
      }[state];
      if (wanted === undefined) {
        throw new Error(`Unexpected window state: ${state}`);
      }
      const isFullscreen = wanted == window.STATE_FULLSCREEN;
      // The DOM's and the widget's ideas of full screen can disagree, so
      // both are read.
      if (window.windowState == wanted && window.fullScreen == isFullscreen) {
        return;
      }
      if (window.windowState == window.STATE_FULLSCREEN || window.fullScreen) {
        window.fullScreen = false;
      }
      switch (wanted) {
        case window.STATE_MAXIMIZED:
          window.maximize();
          break;
        case window.STATE_MINIMIZED:
          window.minimize();
          break;
        case window.STATE_NORMAL:
          // One restore can land on the state before the last instead.
          window.restore();
          if (window.windowState !== window.STATE_NORMAL) {
            window.restore();
          }
          break;
        case window.STATE_FULLSCREEN:
          window.fullScreen = true;
          break;
      }
      if (window.windowState == wanted) {
        return;
      }
      // A Linux window manager changes the size mode later, or never, so
      // the wait is bounded.
      const { promise, resolve } = Promise.withResolvers();
      const onChange = () => {
        if (window.windowState == wanted) {
          resolve();
        }
      };
      window.addEventListener("sizemodechange", onChange);
      const timer = window.setTimeout(resolve, 2000);
      await promise;
      window.clearTimeout(timer);
      window.removeEventListener("sizemodechange", onChange);
    }

    /**
     * @param {Iterable<Element>} tabs
     * @yields {Tab} the extension's wrapper of each it may see.
     */
    *#wrappers(tabs) {
      const { tabManager } = this.extension;
      for (const nativeTab of tabs) {
        const tab = tabManager.getWrapper(nativeTab);
        if (tab) {
          yield tab;
        }
      }
    }

    *getTabs() {
      // A window opened to take a tab from another lists none until the
      // tab is its own.
      if (!this.window.gBrowserInit.isAdoptingTab()) {
        yield* this.#wrappers(modelOf(this.window).tabs);
      }
    }

    *getHighlightedTabs() {
      yield* this.#wrappers(tabHighlights.tabsOf(this.window));
    }

    get activeTab() {
      if (this.window.gBrowserInit.isAdoptingTab()) {
        return null;
      }
      return this.extension.tabManager.getWrapper(
        lazy.SvalQuickPeek.activeTab(this.window)
      );
    }

    getTabAtIndex(index) {
      const nativeTab = modelOf(this.window).tabs[index];
      return nativeTab
        ? this.extension.tabManager.getWrapper(nativeTab)
        : undefined;
    }

    /**
     * A closed window as the session store keeps it, in the shape `convert`
     * gives an open one, for `sessions`.
     *
     * @param {Extension} extension
     * @param {object} windowData A closed window's data from the session
     *   store.
     * @returns {object}
     */
    static convertFromSessionStoreClosedData(extension, windowData) {
      const result = {
        sessionId: String(windowData.closedId),
        focused: false,
        incognito: false,
        type: "normal",
        state: "normal",
        alwaysOnTop: false,
      };
      if (windowData.tabs.length) {
        result.tabs = windowData.tabs.map(tabData =>
          Tab.convertFromSessionStoreClosedData(extension, tabData)
        );
      }
      return result;
    }
  }

  /** One extension's view of the tabs: which it may see, and their wrappers. */
  class TabManager extends TabManagerBase {
    get(tabId, default_ = undefined) {
      const nativeTab = tabTracker.getTab(tabId, default_);
      if (!nativeTab) {
        return default_;
      }
      if (!this.canAccessTab(nativeTab)) {
        throw new ExtensionError(`Invalid tab ID: ${tabId}`);
      }
      return this.getWrapper(nativeTab);
    }

    addActiveTabPermission(nativeTab = tabTracker.activeTab) {
      return super.addActiveTabPermission(nativeTab);
    }

    revokeActiveTabPermission(nativeTab = tabTracker.activeTab) {
      return super.revokeActiveTabPermission(nativeTab);
    }

    canAccessTab(nativeTab) {
      return (
        this.extension.canAccessWindow(nativeTab.documentGlobal) &&
        (!this.extension.userContextIsolation ||
          this.extension.canAccessContainer(nativeTab.userContextId))
      );
    }

    wrapTab(nativeTab) {
      return new Tab(this.extension, nativeTab, tabTracker.getId(nativeTab));
    }

    /**
     * A tab on its way into a window that adopts it has no wrapper yet.
     *
     * @param {Element} nativeTab
     * @returns {?Tab}
     */
    getWrapper(nativeTab) {
      return nativeTab.documentGlobal.gBrowserInit.isAdoptingTab()
        ? undefined
        : super.getWrapper(nativeTab);
    }
  }

  /** One extension's view of the browser windows. */
  class WindowManager extends WindowManagerBase {
    get(windowId, context) {
      return this.getWrapper(windowTracker.getWindow(windowId, context));
    }

    *getAll(context) {
      for (const window of windowTracker.browserWindows()) {
        if (this.canAccessWindow(window, context)) {
          const wrapped = this.getWrapper(window);
          if (wrapped) {
            yield wrapped;
          }
        }
      }
    }

    wrapWindow(window) {
      return new Window(this.extension, window, windowTracker.getId(window));
    }
  }

  /**
   * Data an API keeps per tab and per window, such as a button's title
   * for one tab, and the tab switches and page changes that redraw it.
   */
  class TabContext extends EventEmitter {
    /** @type {WeakMap<Element|Window, object>} */
    #data = new WeakMap();

    /**
     * @param {Function} getDefaultPrototype Called with a tab or a window,
     *   returns the prototype of its data when it has none.
     */
    constructor(getDefaultPrototype) {
      super();
      this.getDefaultPrototype = getDefaultPrototype;
      this.tabAdopted = this.tabAdopted.bind(this);
      windowTracker.addListener("progress", this);
      windowTracker.addListener("TabSelect", this);
      tabTracker.on("tab-adopted", this.tabAdopted);
    }

    /**
     * @param {Element|Window} keyObject A tab or a browser window.
     * @returns {object}
     */
    get(keyObject) {
      let data = this.#data.get(keyObject);
      if (!data) {
        data = Object.create(this.getDefaultPrototype(keyObject));
        this.#data.set(keyObject, data);
      }
      return data;
    }

    /** @param {Element|Window} keyObject */
    clear(keyObject) {
      this.#data.delete(keyObject);
    }

    handleEvent(event) {
      if (event.type == "TabSelect") {
        this.emit("tab-select", event.target);
        this.emit("location-change", event.target);
      }
    }

    onLocationChange(browser, webProgress, request, locationURI, flags) {
      // The actions redraw for a page of their own, never for a frame's.
      if (!webProgress.isTopLevel) {
        return;
      }
      const tab = modelOf(browser.documentGlobal).getTabForBrowser(browser);
      // A hash change or `history.pushState` keeps the document.
      const fromBrowse = !(
        flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT
      );
      this.emit("location-change", tab, fromBrowse);
    }

    /**
     * Carries a tab's data to the tab of another window that takes its
     * page, under that window's prototype.
     *
     * @param {string} _type "tab-adopted".
     * @param {Element} adoptingTab
     * @param {Element} adoptedTab
     */
    tabAdopted(_type, adoptingTab, adoptedTab) {
      const old = this.#data.get(adoptedTab);
      if (old) {
        this.#data.delete(adoptedTab);
        Object.assign(this.get(adoptingTab), old);
      }
    }

    shutdown() {
      windowTracker.removeListener("progress", this);
      windowTracker.removeListener("TabSelect", this);
      tabTracker.off("tab-adopted", this.tabAdopted);
    }
  }

  // ------------------------------------------------ the shared helpers

  /**
   * Resolves once `tab` commits a top-level page, `url` if given.
   *
   * @param {Element} tab
   * @param {string} [url]
   * @returns {Promise<void>}
   */
  const waitForTabLoaded = (tab, url) =>
    new Promise(resolve => {
      const listener = {
        onLocationChange(browser, webProgress, request, locationURI) {
          if (
            webProgress.isTopLevel &&
            modelOf(browser.documentGlobal).getTabForBrowser(browser) == tab &&
            (!url || locationURI.spec == url)
          ) {
            windowTracker.removeListener("progress", listener);
            resolve();
          }
        },
      };
      windowTracker.addListener("progress", listener);
    });

  Object.assign(global, {
    tabTracker,
    windowTracker,
    tabHighlights,
    Tab,
    Window,
    TabContext,
    waitForTabLoaded,

    /**
     * Loads `uri` in `tab` in place of its page.
     *
     * @param {object} model The tab's window's tab model.
     * @param {Element} tab
     * @param {nsIURI} uri
     * @returns {Promise<void>} resolves once it commits.
     */
    replaceUrlInTab(model, tab, uri) {
      const loaded = waitForTabLoaded(tab, uri.spec);
      model.loadURI(uri, {
        loadFlags: Ci.nsIWebNavigation.LOAD_FLAGS_REPLACE_HISTORY,
        triggeringPrincipal:
          Services.scriptSecurityManager.getSystemPrincipal(),
      });
      return loaded;
    },

    /**
     * Opens `extension`'s options page: in a tab when its manifest asks for
     * one, else in its add-on's details.
     *
     * @param {Extension} extension
     * @returns {Promise<void>}
     */
    openOptionsPage(extension) {
      const win = windowTracker.topWindow;
      if (!win) {
        return Promise.reject({ message: "No browser window available" });
      }
      const page = extension.optionsPageProperties;
      if (!page) {
        return Promise.reject({ message: "No options page" });
      }
      if (page.open_in_tab) {
        lazy.SvalAddonsNav.openOptionsInTab(win, page.page, {
          triggeringPrincipal: extension.principal,
        });
        return Promise.resolve();
      }
      return win.BrowserAddonUI.openAddonsMgr(
        `addons://detail/${encodeURIComponent(extension.id)}/preferences`
      );
    },

    /**
     * An extension id as the start of an element id. Two ids that differ
     * only in characters it replaces give one widget id, as in Firefox.
     *
     * @param {string} id
     * @returns {string}
     */
    makeWidgetId(id) {
      return id.toLowerCase().replace(/[^a-z0-9_-]/g, "_");
    },

    /**
     * @param {Event} event A click.
     * @returns {string[]} the API's names for the keys held.
     */
    clickModifiersFromEvent(event) {
      const names = {
        shiftKey: "Shift",
        altKey: "Alt",
        metaKey: "Command",
        ctrlKey: "Ctrl",
      };
      const modifiers = Object.keys(names)
        .filter(key => event[key])
        .map(key => names[key]);
      if (event.ctrlKey && AppConstants.platform === "macosx") {
        modifiers.push("MacCtrl");
      }
      return modifiers;
    },
  });

  /* eslint-disable mozilla/balanced-listeners */
  extensions.on("uninstalling", (_, extension) => {
    if (extension.uninstallURL) {
      modelOf(windowTracker.topWindow).addTab(extension.uninstallURL, {
        relatedToCurrent: true,
        triggeringPrincipal: Services.scriptSecurityManager.createNullPrincipal(
          {}
        ),
      });
    }
  });

  // An extension's tab closes as the extension unloads. A tab whose page
  // never made its context is missed, since contexts are made lazily.
  extensions.on("page-shutdown", (_, context) => {
    if (context.viewType != "tab") {
      return;
    }
    // Only the extension's own page: a page embedding it stays.
    if (context.extension.id !== context.xulBrowser.contentPrincipal.addonId) {
      return;
    }
    // about:addons' inline options page has no tab model.
    const model = modelOf(context.xulBrowser.documentGlobal);
    const tab = model?.getTabForBrowser(context.xulBrowser);
    if (tab) {
      model.removeTab(tab);
    }
  });

  extensions.on("startup", (_, extension) => {
    defineLazyGetter(extension, "tabManager", () => new TabManager(extension));
    defineLazyGetter(
      extension,
      "windowManager",
      () => new WindowManager(extension)
    );
  });
  /* eslint-enable mozilla/balanced-listeners */
}
