/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * One tab's page state: what Gecko collects for it, and how a tab is given
 * that state back. `SvalSessionStore` holds windows, closed tabs and the
 * profile file, and reaches a tab only through here.
 *
 * **Collection is Gecko's.** Every remote browser has a `SessionStoreChild`,
 * whose parent calls `nsISessionStoreFunctions.UpdateSessionStore` with the
 * browser's `permanentKey`, its epoch, and the form data, scroll and
 * `disallow` the page reported (`SessionStoreParent.cpp`). Mozilla's
 * `SessionStoreFunctions.sys.mjs` forwards that to {@link updateFromGecko},
 * which adds the history (`SessionHistory.collectFromParent`) and keeps it
 * all in `TabStateCache` under the key. `TabState.collect` reads the cache
 * back as one tab's state, the shape every consumer of a closed tab and
 * `getTabState` reads.
 *
 * **Restoring is parent-side.** A lazy tab keeps the address and title its
 * stubbed browser reports (`getLazyTabValue`) and its state in the cache;
 * inserting its browser restores the history (`SessionHistory.
 * restoreFromParent`, `SessionStoreUtils.restoreDocShellState`), and
 * selecting it loads the current entry with its form data and scroll
 * (`SessionStoreUtils.initializeRestore`, then a reload of that entry).
 * Restore is on demand only: a tab behind the selected one loads when it is
 * selected, so a large Workspace costs tab elements and no processes.
 *
 * **Epochs.** Each restore starts a new epoch for the browser's key and tells
 * its frame loader (`requestEpochUpdate`); an update carrying an older epoch
 * was collected from the page the restore replaced and is dropped.
 *
 * Events keep the names Firefox's session store gave them, because the tab
 * code, the extension code and Sval's own code listen for them:
 * `SSTabCustomValuesRestored` once a restore has set the tab's custom values
 * and nothing else has run, `SSTabRestoring` once its history is in place,
 * `SSTabRestored` once its page has loaded.
 */

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  E10SUtils: "resource://gre/modules/E10SUtils.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SessionHistory: "resource://gre/modules/sessionstore/SessionHistory.sys.mjs",
  SessionStoreHelper:
    "resource://gre/modules/sessionstore/SessionStoreHelper.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPreferences: "moz-src:///browser/components/sval/SvalPreferences.sys.mjs",
  TabAttributes: "resource:///modules/sessionstore/TabAttributes.sys.mjs",
  TabCrashHandler: "resource:///modules/ContentCrashHandlers.sys.mjs",
  TabState: "resource:///modules/sessionstore/TabState.sys.mjs",
  TabStateCache: "resource:///modules/sessionstore/TabStateCache.sys.mjs",
  TabStateFlusher: "resource:///modules/sessionstore/TabStateFlusher.sys.mjs",
});

ChromeUtils.defineLazyGetter(lazy, "blankURI", () =>
  Services.io.newURI("about:blank")
);

/** A tab whose history is restored and whose page has not been asked for. */
const NEEDS_RESTORE = 1;
/** A tab whose restore load has been asked for and has not finished. */
const RESTORING = 2;

/** `SHistoryListener`'s "nothing to collect" and "only the index moved". */
const NO_INDEX = Number.MAX_SAFE_INTEGER;
const LAST_INDEX = Number.MAX_SAFE_INTEGER - 1;

/**
 * The tab attribute Keep Loaded sets, which `TabUnloader` honours
 * (`isNonDiscardable`). It is a fact about this device, so it is kept with
 * the page state and never synced (spec §10.7).
 */
const UNDISCARDABLE = "undiscardable";

/** Restore state per `<browser>`: {@link NEEDS_RESTORE} or {@link RESTORING}. */
const restoreStates = new WeakMap();
/** The custom value a tab's node id is kept under (`SvalTabs.NODE_ID_KEY`). */
const NODE_ID_KEY = "sval-node-id";

/** Each tab's custom values, strings by key, saved as its `extData`. */
const customValues = new WeakMap();
/**
 * What a tab whose browser was never inserted reports through the stubs
 * `SvalTabBrowser` gives it (`#makeLazy`): `url`, `title` and the
 * typed value. Dropped once the browser is inserted.
 */
const lazyStates = new WeakMap();
/** The current epoch per `permanentKey`; a fresh browser starts at 0. */
const epochs = new WeakMap();
/** The history listener per `permanentKey`. */
const historyListeners = new WeakMap();
/** The progress or history listener a restore waits on, per `permanentKey`. */
const restoreListeners = new WeakMap();
/** The tab data a restore is waiting to load, per `permanentKey`. */
const pendingRestores = new WeakMap();
/** `restoreDocShellState`'s promise per `permanentKey`. */
const docShellRestores = new WeakMap();
/** The keys of browsers that crashed and were not revived. */
const crashedKeys = new WeakSet();
/**
 * A closed tab's entry in its window's closed list, per `permanentKey`, so the
 * updates the page sends after its tab closed land in that entry.
 */
const closingEntries = new WeakMap();

/** What the store is told of: a change to save, a closed entry settling. */
let hooks = {
  saveSoon() {},
  settleClosed() {},
};

/**
 * Collects a browser's history for the cache as it changes. Firefox's
 * session store and GeckoView's keep the same listener; this is it as
 * Sval keeps it, keyed by the browser's `permanentKey`.
 */
class SHistoryListener {
  constructor(browsingContext, permanentKey) {
    this.QueryInterface = ChromeUtils.generateQI([
      "nsISHistoryListener",
      "nsISupportsWeakReference",
    ]);
    this.browserId = browsingContext.browserId;
    this.permanentKey = permanentKey;
    this.fromIndex = NO_INDEX;
  }

  unregister() {
    const bc = BrowsingContext.getCurrentTopByBrowserId(this.browserId);
    bc?.sessionHistory?.removeSHistoryListener(this);
    historyListeners.delete(this.permanentKey);
  }

  /**
   * @param {BrowsingContext} browsingContext The browser's top context.
   * @param {object} options
   * @param {boolean} [options.collectFull] The whole history, or only what
   *   changed since the last collection.
   * @param {boolean} [options.writeToCache] Store it here, for a collection
   *   no update from the page asked for.
   * @returns {?object} a `historychange` for `TabStateCache`.
   */
  collect(browsingContext, { collectFull = true, writeToCache = false }) {
    if (!collectFull && this.fromIndex === NO_INDEX) {
      return null;
    }
    const fromIndex = collectFull ? -1 : this.fromIndex;
    this.fromIndex = NO_INDEX;
    const historychange = lazy.SessionHistory.collectFromParent(
      browsingContext.currentURI?.spec,
      true,
      browsingContext.sessionHistory,
      fromIndex
    );
    if (writeToCache) {
      record(this.permanentKey, windowOf(browsingContext), {
        data: { historychange },
      });
    }
    return historychange;
  }

  collectFrom(index) {
    if (this.fromIndex <= index) {
      return;
    }
    const bc = BrowsingContext.getCurrentTopByBrowserId(this.browserId);
    if (bc?.embedderElement?.frameLoader) {
      this.fromIndex = index;
      // The collection waits for the page's next update, which the frame
      // loader sends on `browser.sessionstore.interval`'s timer.
      bc.embedderElement.frameLoader.requestSHistoryUpdate();
    }
  }

  OnHistoryNewEntry(newURI, oldIndex) {
    // From the entry before the new one, so changes made to the entry while
    // its document was shown are collected too.
    this.collectFrom(oldIndex == -1 ? oldIndex : oldIndex - 1);
  }
  OnHistoryGotoIndex() {
    this.collectFrom(LAST_INDEX);
  }
  OnHistoryPurge() {
    this.collectFrom(-1);
  }
  OnHistoryReload() {
    this.collectFrom(-1);
    return true;
  }
  OnHistoryReplaceEntry() {
    this.collectFrom(-1);
  }
}

function windowOf(browsingContext) {
  return (
    browsingContext.embedderElement?.documentGlobal ??
    browsingContext.currentWindowGlobal?.browsingContext?.window ??
    null
  );
}

function tabOf(browser) {
  const win = browser?.documentGlobal;
  return (
    (!!lazy.SvalTabBrowser.of(win) &&
      lazy.SvalTabBrowser.of(win).getTabForBrowser(browser)) ||
    null
  );
}

function makeHistoryListener(permanentKey, browsingContext, collectNow) {
  const sessionHistory = browsingContext.sessionHistory;
  if (!sessionHistory) {
    return null;
  }
  const listener = new SHistoryListener(browsingContext, permanentKey);
  sessionHistory.addSHistoryListener(listener);
  historyListeners.set(permanentKey, listener);
  const blank = browsingContext.currentURI?.spec === "about:blank";
  if (collectNow && (!blank || sessionHistory.count !== 0)) {
    listener.collect(browsingContext, { writeToCache: true });
  }
  return listener;
}

/**
 * Keeps an update in the cache, and in a closed tab's entry while the page's
 * last updates are still arriving.
 *
 * @param {object} permanentKey
 * @param {?Window} win The browser's window, to save.
 * @param {object} update `{data}` as `TabState.update` takes it.
 */
function record(permanentKey, win, update) {
  if (crashedKeys.has(permanentKey)) {
    return;
  }
  lazy.TabState.update(permanentKey, update);
  hooks.saveSoon(win);
  const closing = closingEntries.get(permanentKey);
  if (closing) {
    lazy.TabState.copyFromCache(permanentKey, closing.entry.state);
    dropSettingsFormData(closing.entry.state);
  }
}

/**
 * Takes Settings' form data out of tab data: the session store keeps none
 * of it (`SvalPreferences.restorableFormData`).
 *
 * @param {object} data Tab data.
 */
function dropSettingsFormData(data) {
  if (data.formdata) {
    const kept = lazy.SvalPreferences.restorableFormData(data.formdata);
    if (kept) {
      data.formdata = kept;
    } else {
      delete data.formdata;
    }
  }
}

/**
 * The tab data `tab` holds, with Sval's own parts: Settings' form data is
 * never kept (`SvalPreferences.restorableFormData`), and Keep Loaded is.
 *
 * @param {object} tab
 * @param {object} [options]
 * @param {boolean} [options.includePrivateData] As `TabState.clone`.
 * @returns {object}
 */
function collectTab(tab, { includePrivateData = false } = {}) {
  const values = customValues.get(tab);
  const data = includePrivateData
    ? lazy.TabState.clone(tab, values)
    : lazy.TabState.collect(tab, values);
  dropSettingsFormData(data);
  if (tab.hasAttribute(UNDISCARDABLE)) {
    data.attributes = {
      ...data.attributes,
      [UNDISCARDABLE]: tab.getAttribute(UNDISCARDABLE),
    };
  }
  return data;
}

function startNextEpoch(permanentKey) {
  const next = (epochs.get(permanentKey) || 0) + 1;
  epochs.set(permanentKey, next);
  return next;
}

function updateLabelAndIcon(tab, tabData) {
  const browser = tab.linkedBrowser;
  const win = browser.documentGlobal;
  const page = tabData.entries[tabData.index - 1] || null;
  if (page) {
    if (page.title && page.title != page.url) {
      lazy.SvalTabBrowser.of(win).setInitialTabTitle(tab, page.title, {
        isContentTitle: true,
      });
    } else {
      lazy.SvalTabBrowser.of(win).setInitialTabTitle(tab, page.url);
    }
  }
  if ("image" in tabData) {
    // A restore loads about:blank first in the tab's process, and that load
    // would reset the icon set here.
    if (!page || page.url != "about:blank") {
      lazy.SvalTabBrowser.of(win).setIcon(tab, tabData.image);
    }
    lazy.TabStateCache.update(browser.permanentKey, { image: null });
  }
}

function dispatch(tab, type, detail = null) {
  const doc = tab.ownerDocument;
  let event;
  if (detail) {
    event = doc.createEvent("CustomEvent");
    event.initCustomEvent(type, true, false, detail);
  } else {
    event = doc.createEvent("Events");
    event.initEvent(type, true, false);
  }
  tab.dispatchEvent(event);
}

function unregisterRestoreListener(browser) {
  restoreListeners.get(browser.permanentKey)?.unregister();
}

/**
 * Resolves on the stop of the top-level document load in `browser` that is
 * in flight when called, or else of the next one to start.
 *
 * A stop counts only after a start: the parent passes every top-level
 * `STATE_STOP` to its listeners, counted load or not
 * (`BrowsingContextWebProgress::OnStateChange`), and a second stop with no
 * start of its own can follow a load's stop by a few milliseconds. Taken
 * as the stop of a restore asked for in between, it would end the restore
 * before its load had started.
 *
 * @param {object} browser
 * @param {?string} expectedURL A load of about:blank counts only when this
 *   is about:blank or null: Gecko reports a stop for the initial about:blank
 *   of a process switch.
 * @returns {Promise<void>}
 */
function waitForStateStop(browser, expectedURL = null) {
  const { promise, resolve, reject } = Promise.withResolvers();
  let started = !!browser.webProgress?.isLoadingDocument;
  const listener = {
    unregister(rejectIt = true) {
      if (rejectIt) {
        reject();
      }
      restoreListeners.delete(browser.permanentKey);
      try {
        browser.removeProgressListener(
          this,
          Ci.nsIWebProgress.NOTIFY_STATE_WINDOW
        );
      } catch {
        // The browser's web progress went first.
      }
    },
    onStateChange(webProgress, request, stateFlags) {
      if (
        !webProgress.isTopLevel ||
        !(stateFlags & Ci.nsIWebProgressListener.STATE_IS_WINDOW)
      ) {
        return;
      }
      if (stateFlags & Ci.nsIWebProgressListener.STATE_START) {
        started = true;
      } else if (started && stateFlags & Ci.nsIWebProgressListener.STATE_STOP) {
        const blankOK = !expectedURL || expectedURL === "about:blank";
        const url = request.QueryInterface(Ci.nsIChannel).originalURI.spec;
        if (url !== "about:blank" || blankOK) {
          this.unregister(false);
          resolve();
        }
      }
    },
    QueryInterface: ChromeUtils.generateQI([
      "nsIWebProgressListener",
      "nsISupportsWeakReference",
    ]),
  };
  unregisterRestoreListener(browser);
  restoreListeners.set(browser.permanentKey, listener);
  browser.addProgressListener(listener, Ci.nsIWebProgress.NOTIFY_STATE_WINDOW);
  return promise;
}

/**
 * Waits, after a tab's history is restored, for whichever comes first: a
 * reload of its current entry (the restore's own load, or a reload asked of
 * a pending tab) or a load something else started, such as an extension
 * navigating the tab. The second restores no page and keeps the rest.
 *
 * @param {object} browser
 * @param {{onHistoryReload: Function, onStartRequest: Function}} callbacks
 */
function listenForNavigations(browser, callbacks) {
  const listener = {
    unregister() {
      browser.browsingContext?.sessionHistory?.removeSHistoryListener(this);
      try {
        browser.removeProgressListener(
          this,
          Ci.nsIWebProgress.NOTIFY_STATE_WINDOW
        );
      } catch {
        // The browser's web progress went first.
      }
      restoreListeners.delete(browser.permanentKey);
    },
    OnHistoryReload() {
      this.unregister();
      return callbacks.onHistoryReload();
    },
    OnHistoryNewEntry() {},
    OnHistoryGotoIndex() {},
    OnHistoryPurge() {},
    OnHistoryReplaceEntry() {},
    onStateChange(webProgress, request, stateFlags) {
      if (
        webProgress.isTopLevel &&
        stateFlags & Ci.nsIWebProgressListener.STATE_IS_WINDOW &&
        stateFlags & Ci.nsIWebProgressListener.STATE_START
      ) {
        this.unregister();
        callbacks.onStartRequest();
      }
    },
    QueryInterface: ChromeUtils.generateQI([
      "nsISHistoryListener",
      "nsIWebProgressListener",
      "nsISupportsWeakReference",
    ]),
  };
  unregisterRestoreListener(browser);
  restoreListeners.set(browser.permanentKey, listener);
  browser.browsingContext?.sessionHistory?.addSHistoryListener(listener);
  browser.addProgressListener(listener, Ci.nsIWebProgress.NOTIFY_STATE_WINDOW);
}

function restoreHistory(browser, tabData, epoch) {
  if (tabData.storage) {
    SessionStoreUtils.restoreSessionStorageFromParent(
      browser.browsingContext,
      tabData.storage
    );
    delete tabData.storage;
  }
  pendingRestores.set(browser.permanentKey, tabData);
  // The initial about:blank may still be loading.
  browser.stop();
  lazy.SessionHistory.restoreFromParent(
    browser.browsingContext.sessionHistory,
    tabData
  );
  const url = tabData.entries[tabData.index - 1]?.url;
  const promise = SessionStoreUtils.restoreDocShellState(
    browser.browsingContext,
    url,
    tabData.disallow
  );
  docShellRestores.set(browser.permanentKey, promise);
  promise
    .then(() => {
      if (restoreStates.get(browser) !== RESTORING) {
        listenForNavigations(browser, {
          onHistoryReload: () => {
            restoreContentNow(browser);
            return false;
          },
          onStartRequest: () => {
            pendingRestores.delete(browser.permanentKey);
            restoreContentNow(browser);
          },
        });
      }
      docShellRestores.delete(browser.permanentKey);
      historyRestored(browser);
    })
    .catch(() => {});
  browser.frameLoader?.requestEpochUpdate(epoch);
}

function historyRestored(browser) {
  const tab = tabOf(browser);
  if (!tab) {
    return;
  }
  updateLabelAndIcon(tab, collectTab(tab));
  dispatch(tab, "SSTabRestoring");
}

/**
 * Loads the restored tab's current entry with its form data and scroll, or
 * the typed value it was loading, or about:blank for a tab with no history.
 *
 * @param {object} browser
 * @param {object} tabData
 * @returns {Promise<void>}
 */
function restoreTabEntry(browser, tabData) {
  const typed = tabData.userTypedValue && tabData.userTypedClear;
  if (!typed && tabData.entries.length) {
    return SessionStoreUtils.initializeRestore(
      browser.browsingContext,
      lazy.SessionStoreHelper.buildRestoreData(
        lazy.SvalPreferences.restorableFormData(tabData.formdata),
        tabData.scroll
      )
    );
  }
  const triggeringPrincipal =
    Services.scriptSecurityManager.getSystemPrincipal();
  if (!typed) {
    const blank = waitForStateStop(browser, "about:blank");
    browser.browsingContext.loadURI(lazy.blankURI, {
      triggeringPrincipal,
      loadFlags: Ci.nsIWebNavigation.LOAD_FLAGS_BYPASS_HISTORY,
    });
    return blank;
  }
  const loaded = waitForStateStop(browser, tabData.userTypedValue);
  try {
    browser.browsingContext.fixupAndLoadURIString(tabData.userTypedValue, {
      loadFlags: Ci.nsIWebNavigation.LOAD_FLAGS_ALLOW_THIRD_PARTY_FIXUP,
      triggeringPrincipal,
    });
  } catch (err) {
    // Typed text that needs the search service to become an address fails
    // fixup while that service is starting. The history entry loads instead,
    // and the typed text stays in the address bar.
    lazy.SvalLog.warn(
      `a typed address could not be restored: ${lazy.SvalLog.errorName(err)}`
    );
    restoreListeners.get(browser.permanentKey)?.unregister(false);
    const { userTypedValue } = tabData;
    return restoreTabEntry(browser, { ...tabData, userTypedValue: null }).then(
      () => {
        if (browser.userTypedValue) {
          return;
        }
        browser.userTypedValue = userTypedValue;
        const win = browser.documentGlobal;
        if (lazy.SvalTabBrowser.of(win).selectedBrowser == browser) {
          win.gURLBar.setURI();
        }
      }
    );
  }
  return loaded;
}

function restoreContentNow(browser) {
  unregisterRestoreListener(browser);
  contentStarted(browser);
  const tabData = pendingRestores.get(browser.permanentKey);
  pendingRestores.delete(browser.permanentKey);
  const waits = [docShellRestores.get(browser.permanentKey)];
  waits.push(
    tabData ? restoreTabEntry(browser, tabData) : waitForStateStop(browser)
  );
  Promise.allSettled(waits).then(() => contentComplete(browser));
}

function contentStarted(browser) {
  const tab = tabOf(browser);
  if (!tab) {
    return;
  }
  const bySessionStore = restoreStates.get(browser) != NEEDS_RESTORE;
  const cached = lazy.TabStateCache.get(browser.permanentKey);
  if (cached?.searchMode) {
    if (!bySessionStore) {
      lazy.TabStateCache.update(browser.permanentKey, {
        searchMode: null,
        userTypedValue: null,
      });
    }
    return;
  }
  if (!bySessionStore) {
    // A load something else started in a pending tab: it is no longer
    // pending.
    markRestoring(tab);
    return;
  }
  // Text typed in the address bar and not entered goes back there once the
  // load has cleared it.
  const tabData = collectTab(tab);
  if (
    tabData.userTypedValue &&
    !tabData.userTypedClear &&
    !browser.userTypedValue
  ) {
    browser.userTypedValue = tabData.userTypedValue;
    if (tab.selected) {
      tab.documentGlobal.gURLBar.setURI();
    }
  }
  lazy.TabStateCache.update(browser.permanentKey, {
    userTypedValue: null,
    userTypedClear: null,
  });
}

function contentComplete(browser) {
  const tab = tabOf(browser);
  // A restore its window's close abandoned while it loaded has nothing left
  // to finish.
  if (!tab || !restoreStates.has(browser)) {
    return;
  }
  const cached = lazy.TabStateCache.get(browser.permanentKey);
  if (cached?.searchMode) {
    const win = tab.documentGlobal;
    win.gURLBar.setSearchMode(cached.searchMode, browser);
    browser.userTypedValue = cached.userTypedValue;
    if (tab.selected) {
      win.gURLBar.setURI();
    }
    lazy.TabStateCache.update(browser.permanentKey, {
      searchMode: null,
      userTypedValue: null,
    });
  }
  resetRestoring(tab);
  dispatch(tab, "SSTabRestored", { isRemotenessUpdate: false });
  Services.obs.notifyObservers(null, "sessionstore-one-or-no-tab-restored");
}

function markRestoring(tab) {
  const browser = tab.linkedBrowser;
  if (restoreStates.get(browser) != NEEDS_RESTORE) {
    throw new Error("Given tab is not pending.");
  }
  restoreStates.set(browser, RESTORING);
  tab.removeAttribute("pending");
  tab.removeAttribute("discarded");
}

function resetRestoring(tab) {
  const browser = tab.linkedBrowser;
  if (!restoreStates.has(browser)) {
    return;
  }
  restoreStates.delete(browser);
  unregisterRestoreListener(browser);
  browser.browsingContext?.clearRestoreState();
  tab.removeAttribute("pending");
  tab.removeAttribute("discarded");
}

export const SvalTabRestore = {
  /**
   * Who the tab half reports to: `saveSoon(window)` after any change worth
   * writing, and `settleClosed(entry, keep)` when a closed tab's page has
   * sent its last update.
   *
   * @param {object} storeHooks
   */
  connect(storeHooks) {
    hooks = storeHooks;
  },

  /**
   * `nsISessionStoreFunctions.UpdateSessionStore(ForStorage)`, as Mozilla's
   * `SessionStoreFunctions.sys.mjs` forwards it.
   *
   * @param {?object} browser The `<browser>`, null once it has gone.
   * @param {BrowsingContext} browsingContext Its top context.
   * @param {object} permanentKey The key the update is for, when the browser
   *   has gone.
   * @param {object} update `{data, epoch, sHistoryNeeded}`.
   * @param {boolean} [forStorage] An update of sessionStorage alone.
   */
  updateFromGecko(browser, browsingContext, permanentKey, update, forStorage) {
    permanentKey = browser?.permanentKey ?? permanentKey;
    if (!permanentKey) {
      return;
    }
    if ((epochs.get(permanentKey) || 0) != update.epoch) {
      return;
    }
    if (browsingContext.isReplaced) {
      return;
    }
    let listener = null;
    if (browsingContext === browsingContext.top) {
      listener =
        historyListeners.get(permanentKey) ??
        makeHistoryListener(permanentKey, browsingContext, false);
    }
    if (listener) {
      const historychange =
        (forStorage &&
          lazy.SessionHistory.collectNonWebControlledLoadingSession(
            browsingContext
          )) ||
        listener.collect(browsingContext, {
          collectFull: !!update.sHistoryNeeded,
        });
      if (historychange) {
        update.data.historychange = historychange;
      }
    }
    record(
      permanentKey,
      browser?.documentGlobal ?? windowOf(browsingContext),
      update
    );
  },

  /**
   * `browsing-context-did-set-embedder`: a browser's top context changed, as
   * a process switch changes it, so its history listener moves to the new one.
   *
   * @param {BrowsingContext} bc
   */
  contextAttached(bc) {
    if (bc !== bc.top || !bc.isContent) {
      return;
    }
    const permanentKey = bc.embedderElement?.permanentKey;
    if (!permanentKey) {
      return;
    }
    const listener = historyListeners.get(permanentKey);
    if (!listener || listener.browserId != bc.browserId) {
      listener?.unregister();
      makeHistoryListener(permanentKey, bc, true);
    }
  },

  /** @param {BrowsingContext} bc `browsing-context-discarded`'s subject. */
  contextDiscarded(bc) {
    const permanentKey = bc?.embedderElement?.permanentKey;
    if (permanentKey) {
      historyListeners.get(permanentKey)?.unregister();
    }
  },

  /**
   * `browser-shutdown-tabstate-updated`: the page of a closing browser has
   * sent its last update.
   *
   * @param {object} browser
   */
  finalUpdate(browser) {
    const permanentKey = browser.permanentKey;
    const closing = closingEntries.get(permanentKey);
    if (closing && !crashedKeys.has(permanentKey)) {
      closingEntries.delete(permanentKey);
      delete closing.entry.permanentKey;
      hooks.settleClosed(closing, this.worthKeeping(closing.entry.state));
    }
    lazy.TabStateFlusher.resolveAll(browser);
    historyListeners.get(permanentKey)?.unregister();
    restoreListeners.get(permanentKey)?.unregister();
    Services.obs.notifyObservers(
      browser,
      "sessionstore-browser-shutdown-flush"
    );
  },

  /**
   * Whether a closed tab's state is worth reopening: not a page that only
   * ever showed a blank or new tab page.
   *
   * @param {object} state
   * @returns {boolean}
   */
  worthKeeping(state) {
    const url = state.entries?.[0]?.url;
    return (
      !!url &&
      !(
        state.entries.length == 1 &&
        [
          "about:blank",
          "about:home",
          "about:newtab",
          "about:privatebrowsing",
        ].includes(url) &&
        !state.userTypedValue
      )
    );
  },

  /**
   * Lets a closed tab's entry take the updates its page still sends.
   *
   * @param {object} permanentKey
   * @param {object} closing `{entry, ...}` as the store keeps it.
   */
  trackClosing(permanentKey, closing) {
    closingEntries.set(permanentKey, closing);
  },

  /** @param {object} permanentKey A closed entry dropped before it settled. */
  untrackClosing(permanentKey) {
    closingEntries.delete(permanentKey);
  },

  collect: collectTab,

  getCustomTabValue(tab, key) {
    return customValues.get(tab)?.[key] || "";
  },

  setCustomTabValue(tab, key, value) {
    if (typeof value != "string") {
      throw new TypeError("setCustomTabValue only accepts string values");
    }
    if (!customValues.has(tab)) {
      customValues.set(tab, {});
    }
    customValues.get(tab)[key] = value;
    hooks.saveSoon(tab.documentGlobal);
  },

  deleteCustomTabValue(tab, key) {
    const values = customValues.get(tab);
    if (values && key in values) {
      delete values[key];
      hooks.saveSoon(tab.documentGlobal);
    }
  },

  /**
   * Carries a tab's custom values to the tab that replaces it in another
   * window (`adoptTab`).
   *
   * @param {object} from The tab that goes.
   * @param {object} to The tab that takes its place.
   */
  moveCustomTabValues(from, to) {
    const values = customValues.get(from);
    if (values) {
      customValues.set(to, values);
      customValues.delete(from);
    }
  },

  getLazyTabValue(tab, key) {
    return lazyStates.get(tab)?.[key];
  },

  isTabRestoring(tab) {
    return restoreStates.has(tab.linkedBrowser);
  },

  /**
   * Gives `tab` the state `tabData` holds. A tab whose browser is not
   * inserted keeps it until it is; an inserted one has its history put back
   * now and loads its page when it is selected, or at once when asked.
   *
   * @param {object} tab
   * @param {object} tabData Tab data as `collect` gives it.
   * @param {object} [options]
   * @param {boolean} [options.restoreImmediately] Load the page now, behind
   *   the selected tab too.
   */
  restoreTab(tab, tabData, options = {}) {
    const browser = tab.linkedBrowser;
    if (restoreStates.has(browser)) {
      resetRestoring(tab);
    }
    const win = tab.documentGlobal;
    const immediately =
      options.restoreImmediately ||
      lazy.SvalTabBrowser.of(win).selectedBrowser == browser ||
      (tab.splitview &&
        tab.splitview == lazy.SvalTabBrowser.of(win).selectedTab.splitview);
    if (tabData.lastAccessed) {
      tab.updateLastAccessed(tabData.lastAccessed);
    }
    tabData.entries ??= [];
    if (tabData.extData) {
      customValues.set(tab, Cu.cloneInto(tabData.extData, {}));
    } else {
      customValues.delete(tab);
    }
    delete tabData.closedAt;
    let active = (tabData.index || tabData.entries.length) - 1;
    active = Math.max(Math.min(active, tabData.entries.length - 1), 0);
    tabData.index = active + 1;

    tab.setAttribute("pending", "true");
    crashedKeys.delete(browser.permanentKey);

    lazy.TabStateCache.update(browser.permanentKey, {
      // A shallow copy, so later history updates leave `tabData` alone.
      history: { entries: [...tabData.entries], index: tabData.index },
      scroll: tabData.scroll || null,
      storage: tabData.storage || null,
      formdata: tabData.formdata || null,
      disallow: tabData.disallow || null,
      userContextId: tabData.userContextId || 0,
      // Kept only until the tab has restored; collection reads them from the
      // tab and browser after that.
      image: tabData.image || "",
      searchMode: tabData.searchMode || null,
      userTypedValue: tabData.userTypedValue || "",
      userTypedClear: tabData.userTypedClear || 0,
    });

    lazy.TabAttributes.set(tab, tabData.attributes ?? {});
    // A boolean attribute's value is the empty string, so its presence is
    // the mark.
    tab.toggleAttribute(
      UNDISCARDABLE,
      UNDISCARDABLE in (tabData.attributes ?? {})
    );

    if (browser.isConnected) {
      const epoch = startNextEpoch(browser.permanentKey);
      restoreStates.set(browser, NEEDS_RESTORE);
      restoreHistory(browser, tabData, epoch);
      if (immediately) {
        this.restoreTabContent(tab);
      }
    } else {
      const page = tabData.entries[active];
      lazyStates.set(tab, {
        url: page?.url ?? "about:blank",
        title: page ? page.title || page.url : "",
        userTypedValue: tabData.userTypedValue || "",
        userTypedClear: tabData.userTypedClear || 0,
      });
      // `_createLazyBrowser`'s `currentURI` stub caches the URI it read.
      delete browser._cachedCurrentURI;
    }

    if (tabData.hidden) {
      lazy.SvalTabBrowser.of(win).hideTab(tab);
    } else {
      lazy.SvalTabBrowser.of(win).showTab(tab);
    }
    if (!!tabData.muted != browser.audioMuted) {
      tab.toggleMuteAudio(tabData.muteReason);
    }
    updateLabelAndIcon(tab, tabData);
    dispatch(tab, "SSTabCustomValuesRestored");
    hooks.saveSoon(tab.documentGlobal);
  },

  /**
   * Loads a pending tab's page. Called when the tab is selected or shown in a
   * split with the selected tab.
   *
   * @param {object} tab
   */
  restoreTabContent(tab) {
    const browser = tab.linkedBrowser;
    const win = tab.documentGlobal;
    const tabData = collectTab(tab, { includePrivateData: true });
    const url = tabData.entries[tabData.index - 1]?.url ?? null;
    markRestoring(tab);
    restoreContentNow(browser);
    if (tab.selected && !win.isBlankPageURL(url)) {
      browser.focus();
    }
  },

  /**
   * A tab the user went to, which loads now if it was waiting to. A tab that
   * crashed in the background shows its crashed page instead.
   *
   * @param {object} tab
   */
  maybeRestoreTabContent(tab) {
    const browser = tab.linkedBrowser;
    if (restoreStates.get(browser) != NEEDS_RESTORE) {
      return;
    }
    if (lazy.TabCrashHandler.willShowCrashedTab(browser)) {
      this.enterCrashedState(browser);
    } else {
      this.restoreTabContent(tab);
    }
  },

  /**
   * `TabBrowserInserted`: a lazy tab's browser exists, so the state it was
   * given goes in.
   *
   * @param {object} tab
   */
  browserInserted(tab) {
    const browser = tab.linkedBrowser;
    if (
      lazyStates.has(tab) &&
      !restoreStates.has(browser) &&
      lazy.TabStateCache.get(browser.permanentKey)
    ) {
      this.restoreTab(tab, collectTab(tab, { includePrivateData: true }));
    }
    lazyStates.delete(tab);
  },

  /**
   * A tab closing or being discarded: its restore, if one was under way,
   * goes with it.
   *
   * @param {object} tab
   */
  browserRemoved(tab) {
    if (restoreStates.has(tab.linkedBrowser)) {
      resetRestoring(tab);
    }
  },

  /**
   * Puts a discarded tab back into the state of a tab whose browser was never
   * inserted, keeping what the user typed into the address bar
   * (`gBrowser.discardBrowser`).
   *
   * @param {object} tab
   */
  resetBrowserToLazyState(tab) {
    const browser = tab.linkedBrowser;
    if (!browser.isConnected) {
      return;
    }
    this.browserRemoved(tab);
    tab.setAttribute("pending", "true");
    crashedKeys.delete(browser.permanentKey);
    tab.removeAttribute("crashed");
    const { userTypedValue = null, userTypedClear = 0 } = browser;
    const started = browser.didStartLoadSinceLastUserTyping();
    const cached = lazy.TabStateCache.get(browser.permanentKey);
    // A tab discarded before it was collected, or while loading what the
    // user typed, keeps that typed value for its next load.
    if (userTypedValue && (!cached || (started && !cached.userTypedValue))) {
      lazy.TabStateCache.update(browser.permanentKey, {
        userTypedValue,
        userTypedClear: 1,
      });
    }
    lazyStates.set(tab, {
      url: browser.currentURI.spec,
      title: tab.label,
      userTypedValue,
      userTypedClear,
    });
  },

  /**
   * `XULFrameLoaderCreated`: a fresh frame loader starts at epoch 0.
   *
   * @param {object} browser
   */
  resetEpoch(browser) {
    epochs.delete(browser.permanentKey);
    browser.frameLoader?.requestEpochUpdate(0);
  },

  /**
   * `oop-browser-crashed` on a top frame.
   *
   * @param {object} browser
   */
  browserCrashed(browser) {
    this.enterCrashedState(browser);
    // A crashed page never answers a flush.
    lazy.TabStateFlusher.resolveAll(browser);
  },

  /**
   * Ignores `browser`'s updates until it is revived, and lets a restore under
   * way start again on revival.
   *
   * @param {object} browser
   */
  enterCrashedState(browser) {
    crashedKeys.add(browser.permanentKey);
    if (restoreStates.has(browser)) {
      const tab = tabOf(browser);
      if (tab) {
        resetRestoring(tab);
      }
    }
  },

  /**
   * A crashed browser that has left about:tabcrashed is collected again
   * (`MozBrowser.onPageHide`).
   *
   * @param {object} browser
   */
  maybeExitCrashedState(browser) {
    if (browser.documentURI?.spec?.startsWith("about:tabcrashed")) {
      crashedKeys.delete(browser.permanentKey);
    }
  },

  /**
   * Brings a crashed tab back from the state collected before the crash:
   * at once for the tab on screen, and a tab behind it when it is next
   * selected.
   *
   * @param {object} tab
   */
  reviveCrashedTab(tab) {
    const browser = tab.linkedBrowser;
    if (!crashedKeys.has(browser.permanentKey)) {
      return;
    }
    if (browser.isRemoteBrowser) {
      throw new Error("A crashed browser is still remote.");
    }
    // about:blank first, so a tab restored on demand never flashes the
    // crashed page when it is selected.
    tab.removeAttribute("crashed");
    browser.loadURI(lazy.blankURI, {
      triggeringPrincipal: Services.scriptSecurityManager.createNullPrincipal({
        userContextId: tab.userContextId,
      }),
      remoteTypeOverride: lazy.E10SUtils.NOT_REMOTE,
    });
    this.restoreTab(tab, collectTab(tab));
  },

  /**
   * The tab data a copy of `tab` opens with, read as it is asked for: its
   * history once its page has answered a flush, moved `delta` steps, never
   * pinned, and carrying no node id, since a copy is a node of its own. The
   * original may close meanwhile, which leaves its browser's cache.
   *
   * @param {object} tab
   * @param {number} [delta]
   * @returns {Promise<object>}
   */
  async copyStateOf(tab, delta = 0) {
    if (!tab?.documentGlobal || !tab.linkedBrowser) {
      throw Components.Exception("Need a valid tab", Cr.NS_ERROR_INVALID_ARG);
    }
    const tabData = collectTab(tab);
    const browser = tab.linkedBrowser;
    const { permanentKey } = browser;
    await lazy.TabStateFlusher.flush(browser);
    lazy.TabState.copyFromCache(permanentKey, tabData, {
      includePrivateData: true,
    });
    dropSettingsFormData(tabData);
    tabData.index = Math.max(
      1,
      Math.min(tabData.index + delta, tabData.entries.length)
    );
    tabData.pinned = false;
    // A copy of the values, which can be the original's own record of them.
    if (tabData.extData) {
      tabData.extData = { ...tabData.extData };
      delete tabData.extData[NODE_ID_KEY];
    }
    return tabData;
  },

  /**
   * Opens a copy of `original` in `win` from `tabData`, which
   * {@link copyStateOf} read, filed under `nodeId` from the moment it
   * opens, so it never stands for another node.
   *
   * @param {Window} win
   * @param {object} original The tab copied, which may have closed.
   * @param {object} tabData
   * @param {object} [options]
   * @param {number|null} [options.userContextId] The copy's jar, in place
   *   of the original's.
   * @param {number} [options.tabIndex] Where the copy goes in the strip.
   * @param {boolean} [options.inBackground] False to select the copy.
   * @param {boolean} [options.restoreImmediately]
   * @param {string|null} [options.nodeId] The copy's node id.
   * @param {Function} [options.onOpen] Given the copy before it starts to
   *   restore.
   * @returns {object} the copy.
   */
  openCopy(
    win,
    original,
    tabData,
    {
      userContextId = null,
      tabIndex,
      inBackground,
      restoreImmediately = true,
      nodeId = null,
      onOpen = null,
    } = {}
  ) {
    const model = lazy.SvalTabBrowser.of(win);
    if (userContextId !== null) {
      tabData.userContextId = userContextId;
    }
    if (nodeId) {
      tabData.extData = { ...tabData.extData, [NODE_ID_KEY]: nodeId };
    }
    const copy = model.addTrustedTab(null, {
      userContextId: tabData.userContextId || "",
      tabIndex,
      ...(original == model.selectedTab
        ? { relatedToCurrent: true, ownerTab: original }
        : {}),
      skipLoad: true,
      ...(original.linkedBrowser
        ? { preferredRemoteType: original.linkedBrowser.remoteType }
        : {}),
    });
    if (nodeId) {
      this.setCustomTabValue(copy, NODE_ID_KEY, nodeId);
    }
    const url = tabData.entries[tabData.index - 1]?.url ?? null;
    const uri = url ? Services.io.newURI(url) : null;
    if (uri && !uri.schemeIs("about")) {
      copy.setAttribute("busy", "true");
    }
    model.setDefaultIcon(copy, uri);
    if (inBackground === false) {
      model.selectedTab = copy;
    }
    onOpen?.(copy);
    this.restoreTab(copy, tabData, { restoreImmediately });
    return copy;
  },

  /**
   * The history of `tab`, as the cache holds it, and again through
   * `updated` once its page has answered a flush.
   *
   * @param {object} tab
   * @param {Function} [updated]
   * @returns {?{index: number, entries: object[]}}
   */
  getSessionHistory(tab, updated) {
    if (updated) {
      lazy.TabStateFlusher.flush(tab.linkedBrowser).then(() => {
        const history = this.getSessionHistory(tab);
        if (history) {
          updated(history);
        }
      });
    }
    if (!tab.linkedBrowser) {
      return null;
    }
    const tabData = collectTab(tab);
    return { index: tabData.index - 1, entries: tabData.entries };
  },

  /**
   * Opens a connection to a pending tab's host as the pointer rests on it,
   * once per tab.
   *
   * @param {object} tab
   */
  speculativeConnectOnTabHover(tab) {
    const state = lazyStates.get(tab);
    if (!state || state.connectionPrepared) {
      return;
    }
    state.connectionPrepared = true;
    const url = state.url;
    if (!url || url.startsWith("about:")) {
      return;
    }
    const browsingContext = tab.linkedBrowser.browsingContext;
    const callbacks = {
      QueryInterface: ChromeUtils.generateQI(["nsIInterfaceRequestor"]),
      getInterface(iid) {
        if (iid.equals(Ci.nsILoadContext)) {
          return browsingContext;
        }
        throw Components.Exception("", Cr.NS_ERROR_NO_INTERFACE);
      },
    };
    try {
      const isPrivate = lazy.PrivateBrowsingUtils.isBrowserPrivate(
        tab.linkedBrowser
      );
      Services.io.speculativeConnectWithOriginAttributes(
        Services.io.newURI(url),
        {
          userContextId: tab.userContextId,
          privateBrowsingId: isPrivate ? 1 : 0,
          // Necko adds no partition key of its own to given origin attributes.
          partitionKey: ChromeUtils.getPartitionKeyFromURL(url, "", false),
        },
        callbacks,
        false
      );
    } catch {
      // No connection can be prepared for this address.
    }
  },
};
