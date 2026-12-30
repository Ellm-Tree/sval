/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Identify as Chrome: on a site with the switch on, Sval says it is Chrome,
 * for a site that turns every other browser away.
 *
 * The page in the tab decides for everything the tab loads, its frames and
 * their requests included, so one page never meets two browsers:
 *
 * - each request carries Chrome's `User-Agent` and client hint headers, set
 *   as `http-on-modify-request` announces it;
 * - each document runs `scriptFor`'s script before its own, through
 *   `SvalPageRules`. The script is the ones Mozilla's webcompat add-on runs
 *   on the sites it does this for, after one that gives a frame without a
 *   response of its own the same user agent.
 *
 * A dedicated worker takes its user agent from its page's request
 * (`Navigator::GetUserAgent`). A shared or service worker belongs to no tab
 * and keeps Firefox's.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { scopeOf } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import { siteSwitch } from "moz-src:///browser/components/sval/SvalSiteSwitch.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalExtensionSites:
    "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
});

/** The branch each rule is a pref under, named for its site or host. */
export const SITE_BRANCH = "browser.sval.identifyAsChrome.site.";

/** What the rules are read from, to observe. */
export const PREFS = Object.freeze([SITE_BRANCH]);

/**
 * The major version of Chrome that Sval claims to be. Each release sets it to
 * the current one, since sites turn old versions away.
 */
const CHROME_VERSION = 160;

/**
 * What Chrome calls the system: in its user agent, whose system versions are
 * frozen, and in its client hints.
 */
const [UA_SYSTEM, HINT_SYSTEM] = {
  macosx: ["Macintosh; Intel Mac OS X 10_15_7", "macOS"],
  win: ["Windows NT 10.0; Win64; x64", "Windows"],
}[AppConstants.platform] ?? ["X11; Linux x86_64", "Linux"];

export const CHROME_USER_AGENT = `Mozilla/5.0 (${UA_SYSTEM}) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${CHROME_VERSION}.0.0.0 Safari/537.36`;

/**
 * The client hints Chrome sends without being asked, to secure addresses
 * alone. The brands are those `define_userAgentData.js` gives the page.
 */
const HINTS = Object.freeze({
  "Sec-CH-UA": `"Not-A.Brand";v="24", "Chromium";v="${CHROME_VERSION}", "Google Chrome";v="${CHROME_VERSION}"`,
  "Sec-CH-UA-Mobile": "?0",
  "Sec-CH-UA-Platform": `"${HINT_SYSTEM}"`,
});

/** The webcompat add-on's scripts, in the order they run. */
const WEBCOMPAT_SCRIPTS = [
  // Reads the user agent, so it follows `identifyInPage`.
  "use_chrome_appVersion",
  "use_chrome_vendor",
  "define_userAgentData",
  "define_window_chrome",
  "undefine_firefox_properties",
].map(name => `resource://builtin-addons/webcompat/injections/js/${name}.js`);

/**
 * Runs in the page. A document made by its page, such as an about:blank
 * frame, has no request to take the user agent from.
 *
 * @param {string} userAgent
 */
function identifyInPage(userAgent) {
  const { navigator } = globalThis;
  const proto = Object.getPrototypeOf(navigator);
  const answer = (name, value) => {
    const property = Object.getOwnPropertyDescriptor(proto, name);
    property.get = () => value;
    Object.defineProperty(proto, name, property);
  };
  if (navigator.userAgent !== userAgent) {
    answer("userAgent", userAgent);
  }
  answer("productSub", "20030107");
  delete proto.oscpu;
  delete proto.buildID;
}

/**
 * @param {?nsIURI} uri
 * @returns {boolean}
 */
function isWeb(uri) {
  return !!uri && (uri.schemeIs("http") || uri.schemeIs("https"));
}

/**
 * The address of the page a tab shows, or for a page without one of its own,
 * such as a popup's about:blank, that of the page that made it.
 *
 * @param {?CanonicalBrowsingContext} context The tab's or one of its frames'.
 * @returns {?nsIURI}
 */
function pageAddress(context) {
  const page = context?.top.currentWindowGlobal;
  if (!page || isWeb(page.documentURI)) {
    return page?.documentURI ?? null;
  }
  const principal =
    page.documentPrincipal.precursorPrincipal ?? page.documentPrincipal;
  return principal.isContentPrincipal ? principal.URI : null;
}

/** @type {?Promise<string>} The page script, once a page has asked for it. */
let script = null;

async function readScript() {
  const sources = await Promise.all(
    WEBCOMPAT_SCRIPTS.map(async url => (await fetch(url)).text())
  );
  return [
    `(${identifyInPage})(${JSON.stringify(CHROME_USER_AGENT)});`,
    ...sources,
  ]
    .map(source => `try {\n${source}\n} catch {}\n`)
    .join("");
}

let started = false;
let watchingRequests = false;

export const SvalIdentifyAsChrome = {
  PREFS,

  ...siteSwitch(SITE_BRANCH),

  /**
   * @param {?nsIURI} uri A page's address.
   * @returns {boolean}
   */
  _onAt(uri) {
    const scope = isWeb(uri) ? scopeOf(uri.spec) : null;
    return !!scope && this.onFor(scope.host);
  },

  /**
   * The script a document runs before its own.
   *
   * @param {CanonicalBrowsingContext} context The document's.
   * @returns {?Promise<string>} Null where the tab's page has the switch off.
   */
  scriptFor(context) {
    if (!watchingRequests || !this._onAt(pageAddress(context))) {
      return null;
    }
    script ??= readScript().catch(err => {
      script = null;
      lazy.SvalLog.warn(
        `Identify as Chrome: the page script was not read: ${lazy.SvalLog.errorName(err)}`
      );
      return "";
    });
    return script;
  },

  /**
   * Loads the open tabs of a name again, past the cache, which can hold the
   * page the site gave the other browser.
   *
   * @param {string} name A site or a host.
   */
  reloadSite(name) {
    lazy.SvalExtensionSites.reloadSite(
      name,
      Ci.nsIWebNavigation.LOAD_FLAGS_BYPASS_CACHE
    );
  },

  /** @param {nsISupports} subject A channel about to send its request. */
  observe(subject) {
    if (!(subject instanceof Ci.nsIHttpChannel)) {
      return;
    }
    const { loadInfo } = subject;
    const context =
      loadInfo.browsingContext ?? loadInfo.associatedBrowsingContext;
    if (!context) {
      return;
    }
    const page =
      loadInfo.externalContentPolicyType === Ci.nsIContentPolicy.TYPE_DOCUMENT
        ? subject.URI
        : pageAddress(context);
    if (this._onAt(page)) {
      subject.setRequestHeader("User-Agent", CHROME_USER_AGENT, false);
      if (subject.URI.schemeIs("https")) {
        for (const [name, value] of Object.entries(HINTS)) {
          subject.setRequestHeader(name, value, false);
        }
      }
    } else if (hasOurUserAgent(subject)) {
      // A redirect copies its request's headers, here from a site with the
      // switch on to one without.
      subject.setRequestHeader(
        "User-Agent",
        Cc["@mozilla.org/network/protocol;1?name=http"].getService(
          Ci.nsIHttpProtocolHandler
        ).userAgent,
        false
      );
      for (const name of Object.keys(HINTS)) {
        subject.setRequestHeader(name, "", false);
      }
    }
  },

  /** Follows the rules. Runs once, as the first window starts. */
  start() {
    if (started) {
      return;
    }
    started = true;
    // Every request of the browser passes the observer, so it is there only
    // while a site has the switch on.
    const follow = () => {
      const wanted = [...this.rules().values()].includes("on");
      if (wanted === watchingRequests) {
        return;
      }
      watchingRequests = wanted;
      if (wanted) {
        Services.obs.addObserver(this, "http-on-modify-request");
      } else {
        Services.obs.removeObserver(this, "http-on-modify-request");
      }
    };
    Services.prefs.addObserver(SITE_BRANCH, follow);
    follow();
  },
};

/**
 * @param {nsIHttpChannel} channel
 * @returns {boolean} Whether the channel says it is the Chrome above.
 */
function hasOurUserAgent(channel) {
  try {
    return channel.getRequestHeader("User-Agent") === CHROME_USER_AGENT;
  } catch {
    return false;
  }
}
