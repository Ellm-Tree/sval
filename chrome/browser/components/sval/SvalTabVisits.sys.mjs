/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A tab's answers "for this visit": a permission of the tab's own
 * (`addFromPrincipalForBrowser`), which Gecko reads ahead of the site's,
 * held while the tab stays on the site it was given for. The media
 * button's visit (`SvalSiteControls`) is kept here.
 *
 * Gecko scopes the permission to the tab's `browserId`, which belongs to
 * its top browsing context and so goes with the tab when it moves to
 * another window (`swapBrowsersAndCloseOther`). A visit is kept by that
 * id, and the window it is in is followed across the move, so the visit
 * ends however the tab goes: it leaves the site, it closes, or its window
 * closes.
 */

import { siteForURI } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
});

/**
 * browserId -> permission type -> the visit: `{site, value, principals,
 * expireTime}`, `principals` the origins it was written for.
 *
 * @type {Map<number, Map<string, object>>}
 */
const visits = new Map();

/** browserId -> the window whose tab holds it. */
const windows = new Map();

/**
 * Writes the visit's permission for one origin.
 *
 * @param {number} browserId
 * @param {string} type
 * @param {object} visit
 * @param {nsIPrincipal} principal
 */
function grant(browserId, type, visit, principal) {
  Services.perms.addFromPrincipalForBrowser(
    principal,
    type,
    visit.value,
    browserId,
    visit.expireTime
  );
}

/**
 * Ends one visit of a tab: what it wrote is taken away.
 *
 * @param {number} browserId
 * @param {string} type
 */
function endVisit(browserId, type) {
  const types = visits.get(browserId);
  const visit = types?.get(type);
  if (!visit) {
    return;
  }
  types.delete(type);
  if (!types.size) {
    visits.delete(browserId);
    windows.delete(browserId);
  }
  for (const principal of visit.principals) {
    Services.perms.removeFromPrincipalForBrowser(principal, type, browserId);
  }
}

/**
 * Ends every visit of a tab whose site is not `site`.
 *
 * @param {number} browserId
 * @param {?string} site Null ends them all.
 */
function endVisitsOff(browserId, site) {
  for (const [type, visit] of visits.get(browserId) ?? []) {
    if (visit.site !== site) {
      endVisit(browserId, type);
    }
  }
}

export const SvalTabVisits = {
  /**
   * Starts the tab's visit of `type` for its site, in place of any it had.
   *
   * @param {Element} browser
   * @param {string} type A permission type.
   * @param {object} visit
   * @param {string} visit.site
   * @param {number} visit.value The permission's action.
   * @param {nsIPrincipal} visit.principal The origin to write it for.
   * @param {number} [visit.expireTime] Milliseconds until Gecko drops
   *   it; 0 never.
   */
  start(browser, type, { site, value, principal, expireTime = 0 }) {
    const id = browser.browserId;
    endVisit(id, type);
    const visit = { site, value, expireTime, principals: [principal] };
    let types = visits.get(id);
    if (!types) {
      types = new Map();
      visits.set(id, types);
    }
    types.set(type, visit);
    windows.set(id, browser.documentGlobal);
    grant(id, type, visit, principal);
  },

  /**
   * @param {Element} browser
   * @param {string} type
   * @returns {?{site: string, value: number, principals: nsIPrincipal[]}}
   *   The tab's visit of `type`.
   */
  of(browser, type) {
    return visits.get(browser.browserId)?.get(type) ?? null;
  },

  /**
   * Covers another origin of the visit's site, since Gecko matches the
   * permission to the exact origin.
   *
   * @param {Element} browser
   * @param {string} type
   * @param {nsIPrincipal} principal
   */
  cover(browser, type, principal) {
    const visit = this.of(browser, type);
    if (visit && !visit.principals.some(p => p.equals(principal))) {
      visit.principals.push(principal);
      grant(browser.browserId, type, visit, principal);
    }
  },

  /**
   * Ends the tab's visit of `type`.
   *
   * @param {Element} browser
   * @param {string} type
   */
  end(browser, type) {
    endVisit(browser.browserId, type);
  },

  /**
   * Ends a visit as its tab leaves the site, closes or closes with `win`,
   * and follows a tab that moves out of `win`.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    const progress = {
      onLocationChange(browser, webProgress, request, location, flags) {
        if (
          webProgress?.isTopLevel &&
          !(flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT)
        ) {
          endVisitsOff(browser.browserId, siteForURI(location));
        }
      },
    };
    const onClose = event => {
      const id = event.target.linkedBrowser.browserId;
      const adoptedBy = event.detail?.adoptedBy;
      if (adoptedBy) {
        if (windows.has(id)) {
          windows.set(id, adoptedBy.documentGlobal);
        }
        return;
      }
      endVisitsOff(id, null);
    };
    lazy.SvalTabBrowser.of(win).addTabsProgressListener(progress);
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabClose",
      onClose
    );
    win.addEventListener(
      "unload",
      () => {
        lazy.SvalTabBrowser.of(win).removeTabsProgressListener(progress);
        lazy.SvalTabBrowser.of(win).tabContainer.removeEventListener(
          "TabClose",
          onClose
        );
        for (const [id, owner] of [...windows]) {
          if (owner === win) {
            endVisitsOff(id, null);
          }
        }
      },
      { once: true }
    );
  },
};
