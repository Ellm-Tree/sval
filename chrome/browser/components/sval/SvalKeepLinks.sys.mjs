/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Keep links in this tab: on a site with the rule on, a link to another of
 * the site's pages that asks for a new tab or window loads in the tab it is
 * in.
 *
 * Its rules are a `siteSwitch`'s, under `SITE_BRANCH`.
 *
 * Gecko decides in the content process, as a page asks for the tab
 * (`SvalKeepsLinkInTab`), from the site this module sets on the tab's top
 * browsing context (`svalKeepLinksSite`): as each top document asks for its
 * page rules (`SvalPageRulesParent`), and in every open tab when a rule
 * changes. A content process cannot read the rules themselves: Gecko keeps
 * string prefs without a default value out of web content processes
 * (`ShouldSanitizePreference`).
 */

import { scopeOf } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import { siteSwitch } from "moz-src:///browser/components/sval/SvalSiteSwitch.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
});

/** The branch each rule is a pref under, named for its site or host. */
export const SITE_BRANCH = "browser.sval.keepLinks.site.";

/** What the rules are read from, to observe. */
export const PREFS = Object.freeze([SITE_BRANCH]);

/**
 * @param {nsIURI} uri
 * @returns {boolean}
 */
function isWeb(uri) {
  return !!uri && (uri.schemeIs("http") || uri.schemeIs("https"));
}

let watching = false;

export const SvalKeepLinks = {
  PREFS,

  ...siteSwitch(SITE_BRANCH),

  /**
   * Gives a tab's top browsing context the site whose links it keeps, for the
   * top document at `uri`, or none.
   *
   * @param {CanonicalBrowsingContext} context A tab's top one.
   * @param {?nsIURI} uri Its top document's address.
   */
  applyTo(context, uri) {
    const scope = isWeb(uri) ? scopeOf(uri.spec) : null;
    const site = scope && this.onFor(scope.host) ? scope.site : "";
    if (context.svalKeepLinksSite !== site) {
      context.svalKeepLinksSite = site;
    }
  },

  /**
   * Follows the rules, from this device or a synced one, into every open
   * tab. Runs once, as the first window starts.
   */
  start() {
    if (watching) {
      return;
    }
    watching = true;
    Services.prefs.addObserver(SITE_BRANCH, () => {
      for (const win of Services.wm.getEnumerator("navigator:browser")) {
        for (const browser of lazy.SvalTabBrowser.of(win)
          ? lazy.SvalTabBrowser.of(win).browsers
          : []) {
          if (browser.browsingContext) {
            this.applyTo(browser.browsingContext, browser.currentURI);
          }
        }
      }
    });
  },
};
