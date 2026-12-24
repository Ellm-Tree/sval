/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Takes pages deleted from history out of the history each tab keeps of its
 * own, Firefox's session history, which is what a tab's Back and Forward
 * lists show and what its node's trail is copied from (`SvalTabs`'s
 * `trailOf`). A deleted page left there would be written back into the
 * trail at the tab's next navigation, and reach every device again.
 */

import { SvalFirefox } from "moz-src:///browser/components/sval/SvalFirefox.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  ReaderMode: "moz-src:///toolkit/components/reader/ReaderMode.sys.mjs",
  SvalSessionStore:
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
});

/**
 * The page a session history entry's address is: the article for a page in
 * reader view, as a tab's trail takes it.
 *
 * @param {string} url
 * @returns {string}
 */
function pageOf(url) {
  return lazy.ReaderMode.getOriginalUrl(url) ?? url;
}

/**
 * `state` with the entries `holds` accepts taken out of its history, but its
 * current entry, which the tab shows whatever its address, or null when no
 * entry goes. The index stays on the current entry.
 *
 * @param {object} state A tab's state, as `SvalSessionStore.getTabState` gives it.
 * @param {(entry: object) => boolean} holds
 * @returns {?object}
 */
export function withoutEntries(state, holds) {
  const entries = state.entries ?? [];
  if (!entries.length) {
    return null;
  }
  const current = Math.min(
    Math.max((state.index || entries.length) - 1, 0),
    entries.length - 1
  );
  const kept = entries.filter((entry, i) => i === current || !holds(entry));
  if (kept.length === entries.length) {
    return null;
  }
  const next = {
    ...state,
    entries: kept,
    index: kept.indexOf(entries[current]) + 1,
  };
  // `requestedIndex` counts the entries as they were.
  delete next.requestedIndex;
  return next;
}

/**
 * Whether a loaded tab's session history holds, beside its current entry, a
 * page `holds` accepts.
 *
 * @param {object} history The tab's `nsISHistory`.
 * @param {(entry: object) => boolean} holds
 * @returns {boolean}
 */
function historyHolds(history, holds) {
  for (let i = 0; i < history.count; i++) {
    if (
      i !== history.index &&
      holds({ url: history.getEntryAtIndex(i).URI.spec })
    ) {
      return true;
    }
  }
  return false;
}

/**
 * Takes the entries `holds` accepts out of `tab`'s history.
 *
 * `setTabState` restores the tab from the state it is given. A lazy tab
 * takes it as its lazy state and loads nothing, and one waiting to restore
 * goes on waiting. A loaded tab loads its current page again at once, with
 * the scroll and form data the state holds, behind the selected tab too:
 * left to restore on demand, a tab behind would show
 * nothing until it is selected, a Quick Peek's tab over the page among them.
 * Its state is brought up to date first, so the state it is given holds what
 * it showed last.
 *
 * @param {DOMWindow} window The tab's window.
 * @param {object} tab
 * @param {(entry: object) => boolean} holds
 * @returns {Promise<boolean>} whether the tab's history changed.
 */
async function rewrite(window, tab, holds) {
  const loaded =
    !SvalFirefox.isLazy(tab) && !lazy.SvalSessionStore.isTabRestoring(tab);
  if (loaded) {
    const history = tab.linkedBrowser.browsingContext?.sessionHistory;
    if (!history || !historyHolds(history, holds)) {
      return false;
    }
    await SvalFirefox.flushState(window, tab);
    if (!tab.isConnected || tab.closing) {
      return false;
    }
  }
  const next = withoutEntries(
    JSON.parse(lazy.SvalSessionStore.getTabState(tab)),
    holds
  );
  if (!next) {
    return false;
  }
  lazy.SvalSessionStore.setTabState(tab, next, { restoreImmediately: loaded });
  return true;
}

export const SvalSessionPages = {
  /**
   * Takes the pages at `urls` out of every tab's history, in every window,
   * and forgets each closed tab and closed window's tab that holds one.
   *
   * @param {string[]} urls Addresses of pages deleted from history.
   * @returns {Promise<void>}
   */
  async forget(urls) {
    const gone = new Set(urls);
    if (!gone.size) {
      return;
    }
    const holds = entry => !!entry.url && gone.has(pageOf(entry.url));
    lazy.SvalSessionStore.forgetClosedHolding(holds);
    const rewrites = [];
    for (const window of Services.wm.getEnumerator("navigator:browser")) {
      if (window.closed || !lazy.SvalTabBrowser.of(window)) {
        continue;
      }
      for (const tab of lazy.SvalTabBrowser.of(window).tabs) {
        rewrites.push(
          rewrite(window, tab, holds).catch(err => {
            SvalLog.warn(
              `history: a tab's own history kept a deleted page: ${SvalLog.errorName(err)}`
            );
            return false;
          })
        );
      }
    }
    const changed = (await Promise.all(rewrites)).filter(Boolean).length;
    if (changed) {
      SvalLog.debug(`history: ${changed} tab(s) let go of a deleted page`);
    }
  },
};
