/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Privacy and Security button in the address pill, and its panel
 * (protections spec §2.1 and §2.2). The button tells the page's connection
 * too: the page's security state colours it when the connection is wrong,
 * and the panel hosts the certificate's details.
 *
 * What the button shows comes from what Gecko already records: the tab's
 * security state (`securityUI`), its content-blocking log
 * (`getContentBlockingLog`), and the requests the URL classifier blocked
 * (`SvalBlocking.blockedRequestsFor`). The site's
 * choices are `SvalSiteProtections`'. What a site may do, media included, is
 * the site controls' (`SvalSiteControls`).
 *
 * Clicking only opens the panel, since every change reloads the tab.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalScope } from "moz-src:///browser/components/sval/SvalScope.sys.mjs";
import { scopeForURI } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import {
  ScopeDropdown,
  keepsLine,
  scopeChoices,
} from "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs";
import {
  APPLIED_TOPIC,
  SvalSiteProtections,
  GRANULAR_PREFS,
  OVERRIDE_PREFS,
  REMOTE_OVERRIDES_PREF,
  readGranular,
} from "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalPopover } from "moz-src:///browser/components/sval/SvalPopover.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  BLOCKING_TOPIC: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
  SvalBlocking: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
  SvalBlockingLists:
    "moz-src:///browser/components/sval/SvalBlockingLists.sys.mjs",
  copyText: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  ownerNames: "moz-src:///browser/components/sval/SvalTrackerOwners.sys.mjs",
  BreachAlertStorage: "resource://gre/modules/BreachAlertStore.sys.mjs",
  SvalPreferences: "moz-src:///browser/components/sval/SvalPreferences.sys.mjs",
  ContentBlockingAllowList:
    "resource://gre/modules/ContentBlockingAllowList.sys.mjs",
  E10SUtils: "resource://gre/modules/E10SUtils.sys.mjs",
  SvalPrivateJars: "moz-src:///browser/components/sval/SvalPrivateJars.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  QWACs: "resource://gre/modules/psm/QWACs.sys.mjs",
  RemoteSettings: "resource://services-settings/remote-settings.sys.mjs",
  SitePermissions: "resource:///modules/SitePermissions.sys.mjs",
});

const PROTECTION_CSS = "chrome://browser/content/sval/sval-protection.css";
const SETTINGS_URL = "about:preferences#sites-sites";
/** Have I Been Pwned's breach list, as Firefox's site panel reads it. */
const BREACH_COLLECTION = "fxmonitor-breaches";
/**
 * Whether the panel warns of breaches. The list's Remote Settings entry
 * names this pref, so it syncs only while the pref is on.
 */
export const BREACH_WARNINGS_PREF = "browser.sval.breachWarnings";
const HIBP_URL = "https://haveibeenpwned.com";
const HTTPS_ONLY_PERMISSION = "https-only-load-insecure";

export const BUTTON_ID = "sval-protection-button";
export const PANEL_ID = "sval-protection-panel";

const WPL = Ci.nsIWebProgressListener;

/**
 * The content-blocking states that mean a request was blocked: a tracker,
 * an email tracker, a social tracker, a fingerprinter or a cryptominer
 * blocked, or a tracker's cookies blocked or partitioned.
 */
const BLOCKED_STATES =
  WPL.STATE_BLOCKED_TRACKING_CONTENT |
  WPL.STATE_BLOCKED_EMAILTRACKING_CONTENT |
  WPL.STATE_BLOCKED_SOCIALTRACKING_CONTENT |
  WPL.STATE_BLOCKED_FINGERPRINTING_CONTENT |
  WPL.STATE_BLOCKED_CRYPTOMINING_CONTENT |
  WPL.STATE_COOKIES_BLOCKED_TRACKER |
  WPL.STATE_COOKIES_BLOCKED_SOCIALTRACKER |
  WPL.STATE_COOKIES_BLOCKED_ALL |
  WPL.STATE_COOKIES_BLOCKED_BY_PERMISSION |
  WPL.STATE_COOKIES_BLOCKED_FOREIGN |
  WPL.STATE_COOKIES_PARTITIONED_TRACKER;

/**
 * @returns {number} The states that mean a tracker loaded that protections
 *   would have blocked. A social tracker counts by its content while social
 *   tracking protection is on, and by its cookies while it is off.
 */
function allowedStates() {
  const social = Services.prefs.getBoolPref(
    "privacy.trackingprotection.socialtracking.enabled",
    false
  )
    ? WPL.STATE_LOADED_SOCIALTRACKING_CONTENT
    : WPL.STATE_COOKIES_LOADED_SOCIALTRACKER;
  return (
    WPL.STATE_LOADED_LEVEL_1_TRACKING_CONTENT |
    WPL.STATE_LOADED_LEVEL_2_TRACKING_CONTENT |
    WPL.STATE_LOADED_FINGERPRINTING_CONTENT |
    WPL.STATE_LOADED_CRYPTOMINING_CONTENT |
    social
  );
}

/** What a fingerprinter tried, by the state Gecko logs for it. */
export const FINGERPRINTING_TRIES = Object.freeze({
  canvas: WPL.STATE_ALLOWED_CANVAS_FINGERPRINTING,
  fonts: WPL.STATE_ALLOWED_FONT_FINGERPRINTING,
  suspicious: WPL.STATE_BLOCKED_SUSPICIOUS_FINGERPRINTING,
});

/**
 * The tab's content-blocking log, origin by origin: whether Gecko blocked
 * the origin, loaded it where protections would have blocked it, and what
 * it tried that resists fingerprinting. A blocked origin that Sval's ad
 * lists blocked is an ad (`SvalBlocking.adOriginsFor`), and every other
 * blocked one a tracker.
 *
 * @param {Element} browser
 * @returns {Map<string, {group: ?string, allowed: boolean,
 *   tried: string[]}>} origin -> what the log says of it. `group` is "ads"
 *   or "trackers" for a blocked origin, and null for any other.
 */
export function logOrigins(browser) {
  let log;
  try {
    log = JSON.parse(browser.getContentBlockingLog() || "{}");
  } catch {
    log = {};
  }
  const allowed = allowedStates();
  const adOrigins = lazy.SvalBlocking.adOriginsFor(browser);
  const origins = new Map();
  for (const [origin, actions] of Object.entries(log)) {
    const states = actions.map(([state]) => state);
    // A heuristic's fired flag reaches the log alongside a block of the
    // same origin, so it says nothing of whether the origin was blocked.
    const plain = states.filter(
      s => !(s & WPL.STATE_BLOCKED_SUSPICIOUS_FINGERPRINTING)
    );
    const blocked = plain.some(s => s & BLOCKED_STATES);
    let group = null;
    if (blocked) {
      group = adOrigins.has(origin) ? "ads" : "trackers";
    }
    origins.set(origin, {
      group,
      allowed: !blocked && plain.some(s => s & allowed),
      tried: Object.keys(FINGERPRINTING_TRIES).filter(kind =>
        states.some(s => s & FINGERPRINTING_TRIES[kind])
      ),
    });
  }
  return origins;
}

/**
 * What the tab's content-blocking log adds up to: how many origins were
 * blocked as trackers and as ads, how many loaded that protections would
 * have blocked, and how many tried to fingerprint, with which heuristics
 * fired.
 *
 * @param {Element} browser
 * @returns {{blocked: number, ads: number, allowed: number,
 *   fingerprinting: number, canvas: boolean, fonts: boolean}}
 */
export function readLog(browser) {
  const result = {
    blocked: 0,
    ads: 0,
    allowed: 0,
    fingerprinting: 0,
    canvas: false,
    fonts: false,
  };
  for (const entry of logOrigins(browser).values()) {
    if (entry.group === "ads") {
      result.ads++;
    } else if (entry.group === "trackers") {
      result.blocked++;
    } else if (entry.allowed) {
      result.allowed++;
    }
    if (entry.tried.length) {
      result.fingerprinting++;
    }
    result.canvas ||= entry.tried.includes("canvas");
    result.fonts ||= entry.tried.includes("fonts");
  }
  return result;
}

/**
 * Whether one of Mozilla's fingerprinting compatibility fixes covers the
 * site: `nsRFPService` holds an override for its first-party keys
 * (`GetOverriddenFingerprintingSettingsForURI`) and none of the site's local
 * granular entries, which win over the remote ones, put it there. Sval's own
 * exception entry carries the fix's tokens along, so with one the fix
 * applies when Mozilla has one for the site, unless the site's choice is
 * `"full"`, whose entry leaves them out. A private window reads no local
 * entry, so there the remote one applies whatever the local ones are.
 *
 * @param {string} site
 * @param {boolean} isPrivate
 * @returns {boolean}
 */
export function compatFixApplies(site, isPrivate) {
  if (!Services.prefs.getBoolPref(REMOTE_OVERRIDES_PREF, true)) {
    return false;
  }
  const forSite = names =>
    names
      .flatMap(name => readGranular(name))
      .filter(entry => entry?.firstPartyDomain === site);
  const own = forSite(OVERRIDE_PREFS);
  const foreign = forSite(GRANULAR_PREFS);
  if (!isPrivate && foreign.length) {
    return false;
  }
  const local = [...foreign, ...own];
  const fpp =
    Services.prefs.getBoolPref("privacy.fingerprintingProtection", false) ||
    (isPrivate &&
      Services.prefs.getBoolPref(
        "privacy.fingerprintingProtection.pbmode",
        false
      ));
  const baseline = fpp ? "0" : "1";
  if (local.length) {
    if (!isPrivate && SvalSiteProtections.protectionsFor(site) === "full") {
      return false;
    }
    return !!SvalSiteProtections.remoteTokensFor(site, !fpp).length;
  }
  return [`${site},${baseline}`, `${site},*,${baseline}`].some(key => {
    try {
      return !!Services.rfp.getFingerprintingOverrides(key);
    } catch {
      return false;
    }
  });
}

/**
 * The page's security, read from Gecko as the address bar's identity block
 * reads it: the page's security state (`securityUI.state`) and its address
 * made safe to show (`createExposableURI`) and unwrapped from a
 * `view-source:` or other nesting, `about:` addresses aside, which some of
 * Gecko's pages nest inside. A page with no principal of its own, such as an
 * `about:blank` or a `srcdoc` frame a site opened, takes the address of the
 * site that made it and is marked associated with it
 * (`XULBrowserWindow._securityURIOverride`).
 *
 * @param {Element} browser
 * @returns {{uri: nsIURI, web: boolean, state: number, internal: ?string,
 *   extension: ?WebExtensionPolicy, secureContext: boolean}} `web` is
 *   whether the page has a web address, its own or its maker's. `internal`
 *   names what a page that is not a website is where Gecko vouches for it:
 *   "sval" for a privileged page of the browser's own
 *   (`nsIAboutModule.IS_SECURE_CHROME_UI`), "extension" for an extension's
 *   page and "file" for a file.
 */
export function securityOf(browser) {
  let uri = browser.currentURI;
  let state = browser.securityUI?.state ?? 0;
  const maker =
    browser.documentGlobal.XULBrowserWindow?._securityURIOverride(browser);
  if (maker) {
    uri = maker;
    state |= WPL.STATE_IDENTITY_ASSOCIATED;
  }
  const web = !!uri && (uri.schemeIs("http") || uri.schemeIs("https"));
  try {
    uri = Services.io.createExposableURI(uri);
  } catch {}
  while (uri instanceof Ci.nsINestedURI && !uri.schemeIs("about")) {
    uri = uri.QueryInterface(Ci.nsINestedURI).innerURI;
  }
  let internal = null;
  const extension = WebExtensionPolicy.getByURI(uri);
  if (uri.schemeIs("about")) {
    const flags = lazy.E10SUtils.getAboutModule(uri)?.getURIFlags(uri) ?? 0;
    if (flags & Ci.nsIAboutModule.IS_SECURE_CHROME_UI) {
      internal = "sval";
    }
  }
  if (!internal && extension) {
    internal = "extension";
  } else if (!internal && uri.schemeIs("file")) {
    internal = "file";
  }
  return {
    uri,
    web,
    state,
    internal,
    extension,
    secureContext: secureContextOf(browser),
  };
}

/**
 * @param {Element} browser
 * @returns {boolean} Whether the page is a secure context, as Gecko answers
 *   it (`securityUI.isSecureContext`). Gecko answers yes for every page of
 *   the PDF viewer, whose principal is its own `resource:` one, so a PDF's
 *   answer is the answer for the address it came from.
 */
function secureContextOf(browser) {
  if (browser.contentPrincipal?.originNoSuffix != "resource://pdf.js") {
    return !!browser.securityUI?.isSecureContext;
  }
  try {
    return Services.scriptSecurityManager.createContentPrincipal(
      browser.documentURI,
      {}
    ).isOriginPotentiallyTrustworthy;
  } catch {
    return false;
  }
}

/**
 * @param {Element} browser
 * @returns {?string} The error page the page shows in place of the site, by
 *   the name of its `about:` page, or null.
 */
function errorPageOf(browser) {
  const doc = browser.documentURI;
  return doc?.schemeIs("about") ? doc.filePath : null;
}

/**
 * @param {Element} browser
 * @returns {?string} The code of the network error the page shows, such as
 *   "nssFailure2", or null.
 */
function netErrorOf(browser) {
  return errorPageOf(browser) === "neterror"
    ? new URLSearchParams(browser.documentURI.query).get("e")
    : null;
}

/**
 * What a page's connection is, from its security (`securityOf`).
 *
 * `tone` names the colour a wrong connection gives the button: "http" for
 * no encryption, "exc" for a certificate the person chose to trust, "err"
 * for a certificate error or a blocked dangerous site. `loaded` is false
 * for an error page, which shows no protections because nothing loaded.
 * `customRoot` marks a secure connection whose certificate chains to a root
 * installed on this computer and not one Gecko carries, and `blockedParts`
 * a secure page whose insecure scripts or frames Gecko blocked.
 *
 * @param {Element} browser
 * @param {object} [security] `securityOf(browser)`, where read already.
 * @returns {{kind: string, tone: string|null, loaded: boolean,
 *   customRoot?: boolean, blockedParts?: boolean}}
 */
export function connectionOf(browser, security = securityOf(browser)) {
  const { state, internal } = security;
  // A page with no web address is internal only where Gecko vouches for it.
  // Any other, such as a data: page or an unprivileged about: page, is a
  // page with no site, whose panel claims nothing about it.
  if (!security.web) {
    return { kind: internal ? "internal" : "local", tone: null, loaded: true };
  }
  const error = errorPageOf(browser);
  if (error === "blocked") {
    return { kind: "dangerous", tone: "err", loaded: false };
  }
  const netError = netErrorOf(browser);
  // Gecko's answers in the order the identity block asks them
  // (`getConnectionSecurityInformation`).
  const secure = !!(state & WPL.STATE_IS_SECURE);
  if (state & WPL.STATE_CERT_USER_OVERRIDDEN) {
    return { kind: "exception", tone: "exc", loaded: true };
  }
  if (!secure) {
    if (error === "certerror" || netError === "nssFailure2") {
      return { kind: "cert-error", tone: "err", loaded: false };
    }
    if (error === "httpsonlyerror") {
      return { kind: "https-only-error", tone: "http", loaded: false };
    }
    if (error === "neterror") {
      return { kind: "net-error", tone: null, loaded: false };
    }
    if (state & WPL.STATE_IDENTITY_ASSOCIATED) {
      return { kind: "associated", tone: null, loaded: true };
    }
    // A potentially trustworthy origin, such as localhost, reads as secure,
    // as a file does.
    const trustworthy =
      !(state & WPL.STATE_IS_BROKEN) &&
      (security.secureContext || browser.documentURI?.schemeIs("chrome"));
    if (!trustworthy) {
      return { kind: "http", tone: "http", loaded: true };
    }
  }
  // A secure answer on a network error page is the error's: a server or
  // HTTP error that came over a secure connection.
  if (error === "neterror") {
    return { kind: "net-error", tone: null, loaded: false };
  }
  if (state & WPL.STATE_LOADED_MIXED_DISPLAY_CONTENT) {
    return { kind: "mixed", tone: "http", loaded: true };
  }
  const secInfo = browser.securityUI?.secInfo;
  return {
    kind: "secure",
    tone: null,
    loaded: true,
    customRoot: secure && !!secInfo && !secInfo.isBuiltCertChainRootBuiltInRoot,
    blockedParts: !!(state & WPL.STATE_BLOCKED_MIXED_ACTIVE_CONTENT),
  };
}

/** The word a wrong connection adds beside the button's shield. */
const CONNECTION_LABELS = {
  http: "Not secure",
  "https-only-error": "Not secure",
  "cert-error": "Not secure",
  dangerous: "Dangerous site",
};

/**
 * What an internal page is, for the panel's header.
 *
 * @param {object} security From `securityOf`.
 * @returns {{kind: string, title: string, status: string, name?: string,
 *   line?: string, vouched: boolean}} For a page Gecko vouches for, `name`
 *   begins the button's accessible name and `line` is the panel's
 *   connection line.
 */
function internalOf(security) {
  const { uri, internal, extension } = security;
  // The page's own title is never shown here: a page could name itself
  // after one of Sval's.
  if (!internal) {
    return {
      kind: "other",
      title: uri.schemeIs("about") ? uri.spec : `${uri.scheme}:`,
      status: "Not a website",
      vouched: false,
    };
  }
  if (internal === "extension") {
    return {
      kind: "extension",
      title: extension.name,
      status: "An extension's page",
      name: `${extension.name}, an extension's page`,
      line: "From an extension",
      vouched: true,
    };
  }
  if (internal === "file") {
    return {
      kind: "file",
      title: "Local file",
      status: "On this device",
      name: "Local file",
      line: "A file on this device",
      vouched: true,
    };
  }
  return {
    kind: "sval",
    title: "Sval",
    status: "Sval's own page",
    name: "Sval page",
    line: "Built into Sval",
    vouched: true,
  };
}

/**
 * site -> its newest undismissed breach of the last year, or null. A lookup
 * that failed is kept as null too, so it is tried again, and logged again,
 * only once the list next syncs.
 */
const breaches = new Map();
/** site -> the callbacks waiting on the lookup under way. */
const breachLookups = new Map();
let breachSyncWatched = false;

/**
 * The site's newest breach of the last year that the person has not
 * dismissed, from the list as it is on this device, or undefined until the
 * lookup it starts has answered. Null while breach warnings are off, which
 * leaves the list unread.
 *
 * @param {string} site
 * @param {function(): void} onAnswer Called once the lookup under way for
 *   the site has answered.
 * @returns {object|null|undefined}
 */
export function breachFor(site, onAnswer) {
  if (!Services.prefs.getBoolPref(BREACH_WARNINGS_PREF, true)) {
    return null;
  }
  if (breaches.has(site)) {
    return breaches.get(site);
  }
  if (!breachSyncWatched) {
    breachSyncWatched = true;
    lazy.RemoteSettings(BREACH_COLLECTION).on("sync", () => breaches.clear());
  }
  const waiting = breachLookups.get(site);
  if (waiting) {
    waiting.add(onAnswer);
    return undefined;
  }
  const callbacks = new Set([onAnswer]);
  breachLookups.set(site, callbacks);
  lookUpBreach(site)
    .catch(err => {
      SvalLog.warn(`breach lookup failed: ${SvalLog.errorName(err)}`);
      return null;
    })
    .then(found => {
      breachLookups.delete(site);
      breaches.set(site, found);
      for (const callback of callbacks) {
        callback();
      }
    });
  return undefined;
}

/** Forgets every looked-up breach, so the next draw reads the list again. */
export function forgetBreaches() {
  breaches.clear();
}

let breachStorage = null;

function storage() {
  breachStorage ??= (async () => {
    const store = new lazy.BreachAlertStorage();
    await store.initialize();
    return store;
  })();
  return breachStorage;
}

/**
 * The list's entries are matched as Firefox's site panel matches them
 * (`gTrustPanelHandler`): by the site's registrable domain, breached within
 * the last year, and not dismissed.
 *
 * @param {string} site
 * @returns {Promise<object|null>}
 */
async function lookUpBreach(site) {
  // The list syncs on Remote Settings' own schedule, so looking a site up
  // never makes a request of its own.
  const list = await lazy.RemoteSettings(BREACH_COLLECTION).get({
    syncIfEmpty: false,
  });
  const yearAgo = Temporal.Now.plainDateISO().subtract({ years: 1 });
  const recent = list.filter(
    breach =>
      breach.Domain &&
      Services.eTLD.hasRootDomain(site, breach.Domain) &&
      isRecent(breach, yearAgo)
  );
  if (!recent.length) {
    return null;
  }
  const dismissed = new Set(
    (
      await (
        await storage()
      ).getBreachAlertDismissals(recent.map(breach => breach.Name))
    ).map(dismissal => dismissal.breachName)
  );
  const open = recent.filter(breach => !dismissed.has(breach.Name));
  open.sort((a, b) =>
    Temporal.PlainDate.compare(
      Temporal.PlainDate.from(b.BreachDate),
      Temporal.PlainDate.from(a.BreachDate)
    )
  );
  return open[0] ?? null;
}

/**
 * @param {object} breach An entry of the list.
 * @param {Temporal.PlainDate} since
 * @returns {boolean} Whether the entry's breach is dated `since` or later.
 *   An entry whose date does not parse is passed over, so it cannot fail
 *   the lookup of every other entry.
 */
function isRecent(breach, since) {
  try {
    return (
      Temporal.PlainDate.compare(
        Temporal.PlainDate.from(breach.BreachDate),
        since
      ) >= 0
    );
  } catch {
    return false;
  }
}

/**
 * @param {object} breach
 * @returns {string} The breach's month, as "March 2026".
 */
function breachMonth(breach) {
  return new Date(`${breach.BreachDate}T00:00:00`).toLocaleDateString(
    undefined,
    { month: "long", year: "numeric" }
  );
}

/**
 * Everything the button and panel draw for the selected tab, or null where
 * the button does not apply (a page with no site, such as `about:blank`).
 * Given another page of the window, such as a Quick Peek's (`SvalQuickPeek`), it
 * answers for that page, which shows a shield only on a web address.
 *
 * @param {Window} win
 * @param {Element} [browser] The page, the selected one by default.
 * @returns {object|null}
 */
export function stateOf(
  win,
  browser = lazy.SvalTabBrowser.of(win).selectedBrowser
) {
  const isPrivate = lazy.PrivateBrowsingUtils.isBrowserPrivate(browser);
  const session = lazy.SvalPrivateJars.sessionOfBrowser(browser);
  const security = securityOf(browser);
  const connection = connectionOf(browser, security);
  if (connection.kind === "internal" || connection.kind === "local") {
    // Another page shows a shield only on a web address.
    if (browser !== lazy.SvalTabBrowser.of(win).selectedBrowser) {
      return null;
    }
    return {
      browser,
      isPrivate,
      connection,
      internal: internalOf(security),
      look: "internal",
    };
  }
  const scope = scopeForURI(security.uri);
  if (!scope) {
    return null;
  }
  const { site, host } = scope;
  const breach = breachFor(site, () => {
    if (!win.closed) {
      SvalProtectionButton.forWindow(win)?.update();
    }
  });
  if (!connection.loaded) {
    return {
      browser,
      site,
      host,
      scope,
      isPrivate,
      connection,
      breach,
      look: "error",
    };
  }
  if (!lazy.ContentBlockingAllowList.canHandle(browser)) {
    return null;
  }
  // Firefox's allow list is what Gecko reads, so an exception made before
  // Sval's store, or on one origin of the site, reads as off too.
  const stored = SvalSiteProtections.protectionsFor(host, session);
  const protections = lazy.ContentBlockingAllowList.includes(browser)
    ? "off"
    : stored;
  const log = readLog(browser);
  let look = "on";
  if (protections === "off") {
    look = "off";
  } else if (log.blocked || log.ads || log.fingerprinting) {
    look = "active";
  }
  return {
    browser,
    site,
    host,
    scope,
    isPrivate,
    session,
    connection,
    breach,
    protections,
    log,
    look,
    compat: protections === "on" && compatFixApplies(site, isPrivate),
  };
}

/**
 * @param {object} state From `stateOf`.
 * @returns {string} The button's accessible name.
 */
export function nameOf(state) {
  const name = protectionName(state);
  return state.breach
    ? `${name} · Data breach in ${breachMonth(state.breach)}`
    : name;
}

const CONNECTION_NAMES = {
  dangerous: "Dangerous site. Sval blocked it.",
  "cert-error": "Certificate error. Sval didn't load the page.",
  "https-only-error": "Connection not secure. Sval didn't load the page.",
  "net-error": "Page not loaded.",
};

function protectionName(state) {
  const { kind } = state.connection;
  if (state.internal) {
    return state.internal.vouched
      ? `${state.internal.name}. Protections apply only to websites.`
      : "Protections apply only to websites.";
  }
  if (CONNECTION_NAMES[kind]) {
    return CONNECTION_NAMES[kind];
  }
  const prefix =
    {
      http: "Connection not secure. ",
      mixed: "Parts of this page aren't secure. ",
      exception: "You trust this site's certificate. Sval couldn't verify it. ",
    }[kind] ?? "";
  return prefix + pageName(state);
}

function pageName(state) {
  if (state.look === "off") {
    return "Protections off for this site";
  }
  const { blocked, ads, fingerprinting } = state.log;
  const counts = [
    blocked && `${blocked} ${blocked === 1 ? "tracker" : "trackers"}`,
    ads && `${ads} ${ads === 1 ? "ad" : "ads"}`,
  ].filter(Boolean);
  const parts = [
    counts.length && `${counts.join(" and ")} blocked`,
    fingerprinting &&
      `${fingerprinting} ${
        fingerprinting === 1 ? "fingerprinter" : "fingerprinters"
      } foiled`,
  ].filter(Boolean);
  return parts.length ? `Protections: ${parts.join(", ")}` : "Protections on";
}

/**
 * The foot of a site's panel: in a private window, how long its choices
 * last; otherwise that they sync, and a link to manage sites.
 *
 * @param {Document} doc
 * @param {boolean} isPrivate
 * @param {object} linkProps The link's own `el` properties.
 * @param {Function} onManage Runs when the link is clicked.
 * @returns {Element}
 */
export function protectionFooter(doc, isPrivate, linkProps, onManage) {
  if (isPrivate) {
    return htmlElement(
      doc,
      "div",
      { className: "sval-prot-footer" },
      htmlElement(
        doc,
        "span",
        {},
        "Choices made in private windows last until you close them, and never sync."
      )
    );
  }
  const link = htmlElement(
    doc,
    "a",
    { ...linkProps, href: "#" },
    "Manage sites"
  );
  link.addEventListener("click", event => {
    event.preventDefault();
    onManage();
  });
  return htmlElement(
    doc,
    "div",
    { className: "sval-prot-footer" },
    htmlElement(doc, "span", {}, "Your choices sync to all your devices."),
    link
  );
}

/**
 * @param {Document} doc
 * @param {string} name A protection icon's name.
 * @param {string} [className]
 * @returns {Element}
 */
export function glyph(doc, name, className = "") {
  return htmlElement(doc, "span", {
    className: `sval-prot-glyph ${className}`.trim(),
    dataset: { icon: name },
    attrs: { "aria-hidden": "true" },
  });
}

/**
 * The round button that pins a menu row's own button to a bar, or unpins it:
 * pressed, with its pin filled, while pinned (`sval-protection.css`,
 * `.sval-pin-button`).
 *
 * @param {Document} doc
 * @param {object} options
 * @param {string} options.title What a click does, as its tooltip and name.
 * @param {boolean} options.pinned
 * @param {Function} options.onClick
 * @param {string} [options.id]
 * @returns {Element}
 */
export function pinButton(doc, { title, pinned, onClick, id = "" }) {
  const pin = htmlElement(
    doc,
    "button",
    {
      type: "button",
      className: "sval-pin-button",
      title,
      attrs: { "aria-pressed": String(pinned), "aria-label": title },
    },
    glyph(doc, "ep-pin")
  );
  if (id) {
    pin.id = id;
  }
  pin.addEventListener("click", onClick);
  return pin;
}

/** The glyph each look draws. */
const SHIELDS = {
  on: "pr-shield",
  off: "pr-shield-off",
  active: "pr-shield-fill",
  internal: "sc-shield-plain",
  error: "sc-shield-alert",
};

/**
 * @param {object} state From `stateOf`.
 * @returns {string} The glyph the button and the panel's tile draw.
 */
export function shieldOf(state) {
  return state.connection.tone ? "sc-shield-alert" : SHIELDS[state.look];
}

/**
 * @param {nsIX509Cert} cert
 * @returns {string} The certificate's validity, as "2 Sep – 1 Dec 2026".
 */
function validityOf(cert) {
  const { notBefore, notAfter } = cert.validity;
  return new Intl.DateTimeFormat(undefined, {
    day: "numeric",
    month: "short",
    year: "numeric",
  }).formatRange(new Date(notBefore / 1000), new Date(notAfter / 1000));
}

/**
 * @param {boolean} isPrivate Whether the page is in a private window.
 * @returns {boolean} Whether HTTPS-Only Mode is on for the page's window.
 */
function httpsOnlyActive(isPrivate) {
  return (
    Services.prefs.getBoolPref("dom.security.https_only_mode", false) ||
    (isPrivate &&
      Services.prefs.getBoolPref("dom.security.https_only_mode_pbm", false))
  );
}

/**
 * browser -> `{innerWindowId, qwac}`: the qualified website certificate the
 * browser's top document was found to use, null for none, or undefined
 * while the check is under way.
 */
const qwacs = new WeakMap();

/**
 * The EU qualified website certificate the page uses, as Gecko's check
 * finds it (`QWACs.determineQWACStatus`). The check reads the page's own
 * certificate and the binding the site serves, so it runs only once asked,
 * and once per document.
 *
 * @param {Element} browser
 * @param {function(): void} onAnswer Called once a check this call started
 *   finds a certificate.
 * @returns {?nsIX509Cert} The certificate, or null for none or while the
 *   check runs.
 */
function qwacOf(browser, onAnswer) {
  const innerWindowId =
    browser.browsingContext?.currentWindowGlobal?.innerWindowId;
  const known = qwacs.get(browser);
  if (known?.innerWindowId === innerWindowId) {
    return known.qwac ?? null;
  }
  const entry = { innerWindowId, qwac: undefined };
  qwacs.set(browser, entry);
  lazy.QWACs.determineQWACStatus(
    browser.securityUI?.secInfo,
    browser.currentURI,
    browser.browsingContext
  ).then(
    qwac => {
      entry.qwac = qwac ?? null;
      if (qwac && qwacs.get(browser) === entry) {
        onAnswer();
      }
    },
    err => {
      entry.qwac = null;
      SvalLog.warn(
        `the EU certificate check failed: ${SvalLog.errorName(err)}`
      );
    }
  );
  return null;
}

const TLS_VERSIONS = ["SSL 3", "TLS 1.0", "TLS 1.1", "TLS 1.2", "TLS 1.3"];

/**
 * @param {nsITransportSecurityInfo} info
 * @returns {string} The protocol and the cipher, as "TLS 1.3 · AES-128-GCM".
 */
function encryptionOf(info) {
  // A suite's name, such as TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256 or
  // TLS_AES_128_GCM_SHA256, carries the cipher between its key exchange and
  // its hash.
  const cipher = (info.cipherName ?? "")
    .replace(/^TLS_(.*_WITH_)?/, "")
    .replace(/_SHA\d*$/, "")
    .replaceAll("_", "-");
  return [TLS_VERSIONS[info.protocolVersion], cipher]
    .filter(Boolean)
    .join(" · ");
}

/**
 * A choice of one among a few, as a `sval-choice` track of segments, which
 * keeps one Tab stop and moves the choice with the arrow keys.
 *
 * @param {Document} doc
 * @param {string} name The group's name, unique in the window.
 * @param {string} label The group's accessible name.
 * @param {{value: string, text: string, title?: string}[]} choices
 * @param {string} current The checked choice's value.
 * @param {function(string): void} pick Called with a newly checked value.
 * @returns {Element}
 */
export function segments(doc, name, label, choices, current, pick) {
  const group = htmlElement(
    doc,
    "sval-choice",
    {
      className: "sval-prot-segments",
      name: `sval-prot-${name}`,
      look: "segments",
      attrs: { "aria-label": label },
    },
    ...choices.map(({ value, text, title }) =>
      htmlElement(
        doc,
        "sval-choice-option",
        {
          id: `sval-prot-${name}-${value}`,
          value,
          ...(title ? { title } : {}),
        },
        text
      )
    )
  );
  group.value = current;
  group.addEventListener("change", () => pick(group.value));
  return group;
}

/**
 * The groups a count row lists: its title, and the row's glyph.
 */
const LIST_GROUPS = {
  trackers: { title: "Trackers blocked", icon: "pr-tracker" },
  ads: { title: "Ads blocked", icon: "pr-ads" },
  fingerprinting: { title: "Fingerprinting foiled", icon: "pr-fingerprint" },
  allowed: { title: "Trackers loaded", icon: "pr-tracker" },
};

/**
 * @param {string} origin
 * @returns {string} The origin's site: its registrable domain, or its host
 *   where it has none.
 */
function siteOfOrigin(origin) {
  const uri = Services.io.newURI(origin);
  try {
    return Services.eTLD.getBaseDomain(uri);
  } catch {
    return uri.host;
  }
}

/**
 * The sites a count row lists, from the tab's content-blocking log and the
 * requests the URL classifier blocked for the same document.
 *
 * @param {Element} browser
 * @param {string} group A key of `LIST_GROUPS`.
 * @returns {{site: string, origins: string[], requests: object[],
 *   count: number}[]} Each site's origins and its blocked requests.
 *   `count` is its blocked requests, or its origins where Gecko blocked no
 *   request of it, as for a tracker whose cookies it blocked. Most first.
 */
export function listedSites(browser, group) {
  const sites = new Map();
  for (const [origin, entry] of logOrigins(browser)) {
    const listed = {
      ads: entry.group === "ads",
      trackers: entry.group === "trackers",
      fingerprinting: !!entry.tried.length,
      allowed: entry.allowed,
    }[group];
    if (!listed) {
      continue;
    }
    let site;
    try {
      site = siteOfOrigin(origin);
    } catch {
      continue;
    }
    const item = sites.get(site) ?? { site, origins: [], requests: [] };
    item.origins.push(origin);
    sites.set(site, item);
  }
  const origins = new Map();
  for (const item of sites.values()) {
    for (const origin of item.origins) {
      origins.set(origin, item);
    }
  }
  if (group !== "allowed") {
    for (const request of lazy.SvalBlocking.blockedRequestsFor(browser)) {
      origins.get(request.origin)?.requests.push(request);
    }
  }
  return [...sites.values()]
    .map(item => ({
      ...item,
      count: item.requests.length || item.origins.length,
    }))
    .sort((a, b) => b.count - a.count || a.site.localeCompare(b.site));
}

/**
 * @param {Element} browser
 * @returns {nsIPrincipal} The http origin of the page, which holds
 *   HTTPS-Only Mode's exception: HTTPS-Only checks it before it upgrades a
 *   load.
 */
function httpPrincipalOf(browser) {
  let uri = browser.currentURI;
  if (uri instanceof Ci.nsINestedURI) {
    uri = uri.QueryInterface(Ci.nsINestedURI).innermostURI;
  }
  return Services.scriptSecurityManager.createContentPrincipal(
    uri.mutate().setScheme("http").finalize(),
    browser.contentPrincipal.originAttributes
  );
}

/**
 * @param {Element} browser
 * @returns {string} The name the page's exception from HTTPS-Only Mode is
 *   saved under: its host, with its port where the page is on one, since
 *   the exception is a permission of that one origin.
 */
function httpNameOf(browser) {
  const principal = httpPrincipalOf(browser);
  return principal.URI.port === -1 ? principal.host : principal.hostPort;
}

/**
 * Opens the page's http address in place of HTTPS-Only Mode's warning,
 * once an exception lets it load.
 *
 * @param {Element} browser
 */
function openInsecure(browser) {
  browser.loadURI(httpPrincipalOf(browser).URI, {
    triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
    loadFlags: Ci.nsIWebNavigation.LOAD_FLAGS_REPLACE_HISTORY,
  });
}

/**
 * Lets the page's site open past HTTPS-Only Mode's warning until Sval quits,
 * or in a private window until its private session ends, and opens it. The
 * exception is a session permission (`SCOPE_SESSION`) on the site's http
 * origin with the page's own origin attributes, which every tab of the site
 * in the same kind of window reads; a private window's stays in its private
 * session (`PermissionManager`'s private HTTPS-Only exceptions).
 *
 * @param {Element} browser
 */
function openForNow(browser) {
  lazy.SitePermissions.setForPrincipal(
    httpPrincipalOf(browser),
    HTTPS_ONLY_PERMISSION,
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW_SESSION,
    lazy.SitePermissions.SCOPE_SESSION
  );
  openInsecure(browser);
}

/**
 * Saves the page's host as one that opens without HTTPS-Only Mode's warning
 * on every device (`SvalSiteProtections.setInsecure`), where a choice can
 * be saved for it, and opens its http address in place of the warning.
 *
 * @param {Element} browser
 */
function openAlways(browser) {
  const host = httpNameOf(browser);
  if (!SvalSiteProtections.canChooseFor(host)) {
    return;
  }
  SvalSiteProtections.setInsecure(host, true);
  openInsecure(browser);
}

/**
 * Answers a choice on HTTPS-Only Mode's warning page
 * (`AboutHttpsOnlyErrorParent`): "openInsecure" opens the site for now and
 * "openAlways" always. The page's process asks, so the choice counts only
 * from the top frame while it shows the warning, and always, which syncs,
 * only outside private windows.
 *
 * @param {BrowsingContext} browsingContext The frame the page asked from.
 * @param {string} choice
 */
export function openFromWarningPage(browsingContext, choice) {
  const browser = browsingContext.top.embedderElement;
  if (
    !browser ||
    browsingContext !== browsingContext.top ||
    !browsingContext.currentWindowGlobal?.documentURI?.spec.startsWith(
      "about:httpsonlyerror"
    )
  ) {
    return;
  }
  if (choice === "openInsecure") {
    openForNow(browser);
  } else if (
    choice === "openAlways" &&
    browser.contentPrincipal.originAttributes.privateBrowsingId === 0
  ) {
    openAlways(browser);
  }
}

/** The owners' names, once read: registrable domain -> owner. */
let owners = null;
let ownersLoading = null;

/**
 * @param {function(): void} onLoad Called once a read this call started
 *   ends.
 * @returns {?Map<string, string>} The tracker owners' names
 *   (`SvalTrackerOwners.ownerNames`), or null while they are read.
 */
function ownersOrLoad(onLoad) {
  if (owners) {
    return owners;
  }
  ownersLoading ??= lazy.SvalBlockingLists.firstParties()
    .then(firstParties => {
      owners = lazy.ownerNames(firstParties);
    })
    .catch(err => {
      SvalLog.warn(`the tracker owners failed: ${SvalLog.errorName(err)}`);
      owners = lazy.ownerNames();
    })
    .finally(() => {
      ownersLoading = null;
      onLoad();
    });
  return null;
}

/**
 * One window's button and panel.
 */
export class ProtectionButton {
  constructor(win) {
    this.win = win;
    this.doc = win.document;
    this.button = null;
    this.panel = null;
    /** The panel, as `SvalPopover.create` gave it. */
    this.popover = null;
    /**
     * The tab whose page the panel had the focus over as it began to close,
     * or null when the focus was elsewhere.
     */
    this.returnFocusTo = null;
    /**
     * The page the panel is open for when it is not the selected one, such
     * as a Quick Peek's, or null.
     *
     * @type {Element|null}
     */
    this.page = null;
    /** What the panel grew from when it is not the button, or null. */
    this.anchor = null;
    /**
     * "main"; "connection" while the certificate view shows; "list" while
     * a count row's list shows.
     */
    this.view = "main";
    /** The group the list view is of (`LIST_GROUPS`). */
    this.list = null;
    /** The owners whose sites the list view shows, by name; "" for Other. */
    this.openOwners = new Set();
    /**
     * The scope the panel's choices are saved at, picked in its title, or
     * null for the page's host, where the panel opens.
     */
    this.picked = null;
  }

  /**
   * @param {object} state From `stateOf`, or the site menu's `mediaOf`.
   * @returns {string} The name the panel's choices are saved at.
   */
  scopeAt(state) {
    return this.picked === state.site ? state.site : state.host;
  }

  mount() {
    const { doc, win } = this;
    const anchor = win.gURLBar?.querySelector(".searchmode-switcher");
    if (!anchor) {
      return false;
    }
    win.windowUtils.loadSheetUsingURIString(
      PROTECTION_CSS,
      win.windowUtils.AUTHOR_SHEET
    );

    const button = htmlElement(doc, "div", {
      id: BUTTON_ID,
      tabIndex: 0,
      attrs: {
        role: "button",
        "aria-haspopup": "dialog",
        "aria-expanded": "false",
      },
    });
    button.append(
      glyph(doc, "pr-shield", "sval-prot-shield"),
      htmlElement(doc, "span", {
        className: "sval-prot-dot",
        attrs: { "aria-hidden": "true" },
      }),
      htmlElement(doc, "span", {
        className: "sval-prot-count",
        attrs: { "aria-hidden": "true" },
      }),
      htmlElement(doc, "span", {
        className: "sval-prot-label-word",
        attrs: { "aria-hidden": "true" },
      })
    );
    // The address field takes focus on a mousedown anywhere in its pill.
    button.addEventListener("mousedown", event => {
      event.stopPropagation();
      event.preventDefault();
    });
    button.addEventListener("click", event => {
      if (event.button === 0) {
        this.open({
          focus: event.inputSource === win.MouseEvent.MOZ_SOURCE_KEYBOARD,
        });
      }
    });
    button.addEventListener("keydown", event => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        event.stopPropagation();
        this.open({ focus: true });
      }
    });
    anchor.before(button);
    this.button = button;

    // Gecko blurs whatever has the focus as a panel shows and again as it
    // hides (`nsXULPopupManager`, the `noautofocus` checks), so the panel
    // places it itself both ways. Opened from the keyboard it focuses its
    // first control (`SvalPopover`'s `focus`). Closed while the focus was in
    // it, the focus goes back to the button, unless something else took it
    // or another tab is showing.
    this.popover = SvalPopover.create(doc, {
      name: PANEL_ID,
      label: "Protections",
      // The panel hangs past the button's outer edge, and the button stands
      // near the window's; a slide keeps it whole at the screen's edge
      // (`nsMenuPopupFrame::SlideOrResize`) where a flip would narrow it.
      attributes: { flip: "slide", orient: "vertical" },
      // Grows from its button, reaching past it as the header's popovers do.
      stem: { hang: true },
      onHidden: () => {
        this.view = "main";
        this.list = null;
        this.openOwners.clear();
        this.picked = null;
        const from = this.anchor ?? button;
        this.page = null;
        this.anchor = null;
        const tab = this.returnFocusTo;
        this.returnFocusTo = null;
        if (
          tab === lazy.SvalTabBrowser.of(win).selectedTab &&
          !doc.commandDispatcher.focusedElement &&
          from.checkVisibility()
        ) {
          from.focus();
        }
      },
    });
    const panel = this.popover.popup;
    // Esc in a subview goes back one view; Esc in the main view closes the
    // panel. The popup manager closes an open panel on Esc from its
    // listener on the document (`nsXULPopupManager::KeyDown`), so this
    // listens on the window, which sees the key first.
    win.addEventListener(
      "keydown",
      event => {
        if (
          event.key !== "Escape" ||
          panel.state !== "open" ||
          !panel.contains(doc.activeElement) ||
          this.view === "main"
        ) {
          return;
        }
        event.preventDefault();
        event.stopPropagation();
        this.back();
      },
      { capture: true }
    );
    panel.addEventListener("popuphiding", event => {
      if (event.target === panel) {
        this.returnFocusTo = panel.contains(doc.activeElement)
          ? lazy.SvalTabBrowser.of(win).selectedTab
          : null;
      }
    });
    this.panel = panel;

    const progress = {
      onLocationChange: (browser, webProgress, request, location, flags) =>
        this.onLocationChange(browser, webProgress, flags),
      onStateChange: (browser, webProgress, request, flags) =>
        this.onStateChange(browser, webProgress, request, flags),
      onContentBlockingEvent: browser => {
        if (this.shows(browser)) {
          this.update();
        }
      },
      onSecurityChange: browser => {
        if (this.shows(browser)) {
          this.update();
        }
      },
    };
    lazy.SvalTabBrowser.of(win).addTabsProgressListener(progress);
    // Gecko calls `onContentBlockingEvent` only when the page's set of
    // blocking states changes (`ContentBlockingLog::RecordLogParent`), so a
    // second tracker blocked calls nothing. The classifier service tells its
    // listeners of every channel it is about to block, and the block enters
    // the log in the same task (`ChannelClassifierUtils::MaybeBlockChannel`),
    // so the button reads the log in the next one, once for a burst.
    let recounting = false;
    const blocked = {
      observe: subject => {
        let browserId;
        try {
          browserId = subject.QueryInterface(
            Ci.nsIUrlClassifierBlockedChannel
          ).browserId;
        } catch {
          // A channel with no browsing context, such as a service worker's.
          return;
        }
        if (
          recounting ||
          (browserId !==
            lazy.SvalTabBrowser.of(win).selectedBrowser.browserId &&
            browserId !== this.page?.browserId)
        ) {
          return;
        }
        recounting = true;
        Services.tm.dispatchToMainThread(() => {
          recounting = false;
          if (!win.closed) {
            this.update({ counts: true });
          }
        });
      },
    };
    const classifier = Cc[
      "@mozilla.org/url-classifier/channel-classifier-service;1"
    ].getService(Ci.nsIChannelClassifierService);
    classifier.addListener(blocked);
    // A block the classifier did not make, such as a tracker's cookies,
    // reaches the log with no signal; the name is read again when it is
    // about to be shown or spoken.
    const onSelect = () => this.update();
    const recount = () => this.update({ counts: true });
    button.addEventListener("mouseenter", recount);
    button.addEventListener("focus", recount);
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabSelect",
      onSelect
    );
    // The choices as Gecko's stores hold them, which they do only once
    // `SvalSiteProtections` has applied the branch.
    const lifetime = SvalScope.forWindow(win);
    lifetime.add(() =>
      lazy.SvalTabBrowser.of(win).removeTabsProgressListener(progress)
    );
    lifetime.add(() => classifier.removeListener(blocked));
    lifetime.topic(APPLIED_TOPIC, onSelect);
    lifetime.pref(BREACH_WARNINGS_PREF, onSelect);
    lifetime.topic(lazy.BLOCKING_TOPIC, () => {
      owners = null;
    });
    this.update();
    return true;
  }

  /**
   * A top-level page started to load: the page's origin takes its site's
   * media choice before its document exists, because Gecko matches the
   * media permission to the exact origin.
   *
   * @param {Element} browser
   * @param {nsIWebProgress} webProgress
   * @param {nsIRequest} request
   * @param {number} flags
   */
  onStateChange(browser, webProgress, request, flags) {
    const { STATE_START, STATE_IS_DOCUMENT } = Ci.nsIWebProgressListener;
    if (
      !webProgress?.isTopLevel ||
      !(flags & STATE_START) ||
      !(flags & STATE_IS_DOCUMENT)
    ) {
      return;
    }
    let uri;
    try {
      uri = request.QueryInterface(Ci.nsIChannel).URI;
    } catch {
      return;
    }
    if (!uri?.schemeIs("http") && !uri?.schemeIs("https")) {
      return;
    }
    SvalSiteProtections.coverOrigin(
      Services.scriptSecurityManager.createContentPrincipal(
        uri,
        browser.browsingContext?.originAttributes ?? {}
      )
    );
  }

  /**
   * A new page: its origin takes its site's media choice.
   *
   * @param {Element} browser
   * @param {nsIWebProgress} webProgress
   * @param {number} flags
   */
  onLocationChange(browser, webProgress, flags) {
    if (
      !webProgress?.isTopLevel ||
      flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT
    ) {
      return;
    }
    if (browser.contentPrincipal?.isContentPrincipal) {
      SvalSiteProtections.coverOrigin(browser.contentPrincipal);
    }
    if (this.shows(browser)) {
      this.update();
    }
  }

  /**
   * @param {Element} browser
   * @returns {boolean} whether the button or the open panel draws `browser`'s
   *   page.
   */
  shows(browser) {
    return (
      browser === lazy.SvalTabBrowser.of(this.win).selectedBrowser ||
      browser === this.page
    );
  }

  /** @returns {Element} the page the panel is for. */
  pageBrowser() {
    return this.page ?? lazy.SvalTabBrowser.of(this.win).selectedBrowser;
  }

  /**
   * Draws the button for the selected tab, and the panel if it is open.
   *
   * @param {object} [options]
   * @param {boolean} [options.counts] Only the log moved: an open panel
   *   redraws its counts alone, so the control the user is on elsewhere
   *   keeps its place however often the page blocks.
   */
  update({ counts = false } = {}) {
    const state = stateOf(this.win);
    const button = this.button;
    if (!button) {
      return;
    }
    button.hidden = !state;
    if (state) {
      this.drawButton(state);
    }
    if (this.panel.state === "closed") {
      return;
    }
    const shown = this.page ? stateOf(this.win, this.page) : state;
    if (!shown) {
      this.panel.hidePopup();
      return;
    }
    if (counts && this.view !== "main") {
      return;
    }
    const rows = counts && this.panel.querySelector(".sval-prot-rows");
    if (rows) {
      const focused = rows.querySelector(":focus")?.id;
      rows.replaceWith(this.rows(shown));
      if (focused) {
        this.doc.getElementById(focused)?.focus();
      }
    } else {
      this.render(shown);
    }
  }

  /** @param {object} state The selected page's, from `stateOf`. */
  drawButton(state) {
    const button = this.button;
    button.dataset.look = state.look;
    button.dataset.tone = state.connection.tone ?? "";
    button.dataset.connection = state.connection.kind;
    button.dataset.page = state.internal?.kind ?? "";
    button
      .querySelector(".sval-prot-shield")
      .setAttribute("data-icon", shieldOf(state));
    const word = CONNECTION_LABELS[state.connection.kind] ?? "";
    button.querySelector(".sval-prot-label-word").textContent = word;
    button.toggleAttribute("sval-label", !!word);
    button.toggleAttribute("sval-breach", !!state.breach);
    // The sum of the panel's rows, as the name counts them. A breach's dot
    // takes the same corner and outranks it (header signals spec §1).
    const { log } = state;
    const done =
      state.look === "active" ? log.blocked + log.ads + log.fingerprinting : 0;
    const count = state.breach ? 0 : done;
    button.querySelector(".sval-prot-count").textContent =
      count > 99 ? "99+" : String(count);
    button.toggleAttribute("sval-count", !!count);
    button.toggleAttribute("sval-count-wide", count > 9);
    const name = nameOf(state);
    button.setAttribute("aria-label", name);
    button.setAttribute("title", name);
  }

  /**
   * Opens the panel for the selected page from the button, or for another
   * page from another anchor: the address a Quick Peek or a page's popup
   * shows (`SvalPageAddress`).
   *
   * @param {object} [options]
   * @param {boolean} [options.focus] Whether the panel takes the focus once
   *   it shows.
   * @param {Element} [options.browser] The page, the selected one by
   *   default.
   * @param {Element} [options.anchor] What the panel grows from, the button
   *   by default.
   */
  open({ focus = false, browser = null, anchor = null } = {}) {
    const page =
      browser && browser !== lazy.SvalTabBrowser.of(this.win).selectedBrowser
        ? browser
        : null;
    const state = stateOf(this.win, page ?? undefined);
    if (!state) {
      return;
    }
    if (this.popover.isOpen()) {
      if (page === this.page) {
        this.render(state);
      }
      return;
    }
    this.page = page;
    this.anchor = anchor;
    this.render(state);
    this.popover.openFrom(anchor ?? this.button, "bottomleft topleft", {
      focus,
    });
  }

  close() {
    this.popover.close();
  }

  /**
   * Closes the panel if it is open for `browser`'s page.
   *
   * @param {Element} browser
   */
  closeFor(browser) {
    if (this.page === browser) {
      this.close();
    }
  }

  /** @param {object} state From `stateOf`. */
  render(state) {
    // A page with no certificate to show, reached while the view was open,
    // goes back to the main view.
    if (
      this.view === "connection" &&
      (state.internal || state.connection.kind === "net-error")
    ) {
      this.view = "main";
    }
    if (this.view === "list" && (state.internal || !state.connection.loaded)) {
      this.view = "main";
    }
    const body =
      {
        connection: () => this.connectionView(state),
        list: () => this.listView(state),
      }[this.view]?.() ?? this.mainView(state);
    // A choice, and the reload a switch makes, redraw the panel while it
    // stays open; the focus stays on the control it was on, which keeps its
    // id across a redraw.
    const focused = this.panel.querySelector(":focus")?.id;
    this.panel.replaceChildren(body);
    if (focused) {
      this.doc.getElementById(focused)?.focus();
    }
  }

  mainView(state) {
    const { doc } = this;
    const body = htmlElement(doc, "div", { className: "sval-prot-body" });
    body.dataset.look = state.look;
    body.dataset.tone = state.connection.tone ?? "";
    body.dataset.connection = state.connection.kind;
    body.dataset.page = state.internal?.kind ?? "";
    body.append(this.header(state), this.connectionLine(state));
    const card = this.connectionCard(state);
    if (card) {
      body.append(card);
    }
    if (state.breach) {
      body.append(this.breachCard(state));
    }
    if (state.internal) {
      body.append(this.internalWell(state));
      return body;
    }
    if (!state.connection.loaded) {
      return body;
    }
    for (const note of this.connectionNotes(state)) {
      body.append(note);
    }
    body.append(this.rows(state));
    if (state.compat) {
      body.append(this.compatLine());
    }
    body.append(this.switches(state), this.footer(state));
    return body;
  }

  header(state) {
    const { doc } = this;
    let title = state.site;
    let status =
      state.protections === "off"
        ? "Protections off for this site"
        : "Protections on";
    if (state.internal) {
      ({ title, status } = state.internal);
    } else if (!state.connection.loaded) {
      status = "Page not loaded";
    } else if (state.scope.choice) {
      title = this.scopeDropdown(state).root;
    }
    const head = htmlElement(
      doc,
      "div",
      { className: "sval-prot-head" },
      htmlElement(
        doc,
        "span",
        { className: "sval-prot-tile" },
        glyph(doc, shieldOf(state))
      ),
      htmlElement(
        doc,
        "div",
        { className: "sval-prot-head-words" },
        typeof title == "string"
          ? htmlElement(doc, "span", { className: "sval-prot-domain" }, title)
          : title,
        htmlElement(doc, "span", { className: "sval-prot-status" }, status)
      )
    );
    const keeps =
      typeof title != "string" && this.scopeAt(state) === state.site
        ? this.keeps(state)
        : null;
    if (!keeps) {
      return head;
    }
    const wrap = doc.createDocumentFragment();
    wrap.append(
      head,
      htmlElement(
        doc,
        "span",
        { className: "sval-scope-keeps", id: "sval-prot-keeps" },
        keeps
      )
    );
    return wrap;
  }

  /**
   * The panel's title on a host with a choice of scope (host-scoped rules
   * spec §4). Picking redraws the panel in place.
   *
   * @param {object} state From `stateOf`.
   * @returns {ScopeDropdown}
   */
  scopeDropdown(state) {
    return new ScopeDropdown(this.doc, {
      id: "sval-prot-scope",
      choices: scopeChoices(state.scope),
      current: this.scopeAt(state),
      onPick: name => {
        this.picked = name;
        const now = stateOf(this.win, this.pageBrowser());
        if (now) {
          this.render(now);
        }
      },
    }).listen();
  }

  /**
   * @param {object} state From `stateOf`.
   * @returns {?string} The line naming the protections choice the host
   *   keeps at the site's scope, or null where it keeps none.
   */
  keeps(state) {
    const own = SvalSiteProtections.ruleFor(
      state.host,
      state.session
    ).protections;
    if (own === undefined) {
      return null;
    }
    return keepsLine(state.host, [
      own === "fingerprinting" ? "fingerprinting" : "protections",
    ]);
  }

  /**
   * The connection's line under the header, which opens the certificate
   * view. An internal page's line only says what the page is.
   *
   * @param {object} state From `stateOf`.
   */
  connectionLine(state) {
    const { doc } = this;
    const { kind, customRoot, blockedParts } = state.connection;
    let secure = "Connection secure";
    let note = "";
    if (customRoot) {
      secure = "Your security software or IT team can see this site";
      note = "custom-root";
    } else if (blockedParts) {
      secure = "Sval blocked unsafe parts of this page";
      note = "blocked-parts";
    }
    const text = {
      secure,
      associated: "Opened from another page",
      http: "Connection not secure",
      mixed: "Parts of this page aren't secure",
      exception: "Certificate exception",
      "cert-error": "Certificate error",
      "https-only-error": "Connection not secure",
      dangerous: "Dangerous site",
      "net-error": "Not connected",
      internal: state.internal?.line,
      local: "No connection to show",
    }[kind];
    const icon = state.connection.tone ? "sc-shield-alert" : "sc-cert";
    const opens =
      !state.internal && kind !== "net-error" && kind !== "associated";
    const line = htmlElement(
      doc,
      opens ? "button" : "div",
      {
        className: "sval-prot-conn",
        id: "sval-prot-conn",
        dataset: { note },
        ...(opens ? { type: "button" } : {}),
      },
      glyph(doc, icon, "sval-prot-conn-icon"),
      htmlElement(doc, "span", { className: "sval-prot-conn-text" }, text),
      opens ? glyph(doc, "sc-next", "sval-prot-next") : null
    );
    if (opens) {
      line.addEventListener("click", () => this.showConnection());
    }
    return line;
  }

  /**
   * The notes a secure connection shows in the normal text style: that
   * software or a network on this computer checks the connection, and that
   * Gecko blocked insecure parts of the page.
   *
   * @param {object} state From `stateOf`.
   * @returns {Element[]}
   */
  connectionNotes(state) {
    const { doc } = this;
    const { customRoot, blockedParts } = state.connection;
    const notes = [];
    const note = (name, text) =>
      htmlElement(
        doc,
        "div",
        {
          className: "sval-prot-well sval-prot-conn-note",
          dataset: { note: name },
        },
        glyph(doc, "pr-info", "sval-prot-info"),
        htmlElement(doc, "span", {}, text)
      );
    if (customRoot) {
      notes.push(
        note(
          "custom-root",
          "Antivirus and work computers often check websites this way."
        )
      );
    }
    if (blockedParts) {
      notes.push(
        note(
          "blocked-parts",
          "This page tried to load some parts in a way others could tamper with, so Sval blocked those parts. If something on the page doesn't work, that's probably why."
        )
      );
    }
    return notes;
  }

  /**
   * The warning a wrong connection shows first in the panel.
   *
   * @param {object} state From `stateOf`.
   * @returns {Element|null}
   */
  connectionCard(state) {
    const words = {
      http: [
        "This connection isn't private",
        "Anything you type here, like passwords or card numbers, can be read or changed by others on the network.",
      ],
      mixed: [
        "Parts of this page aren't private",
        "Some images or media on this page load without encryption, so others on the network can see or change them.",
      ],
      exception: [
        "You chose to trust this certificate",
        "Sval couldn't verify who runs this site.",
      ],
      "cert-error": [
        "Sval didn't load this page",
        "Sval couldn't verify this site's certificate. Someone may be pretending to be the site.",
      ],
      "https-only-error": [
        "Sval didn't load this page",
        "This site doesn't offer a secure connection, and HTTPS-Only Mode is on.",
      ],
      dangerous: [
        "Sval blocked this site",
        "It's reported to steal information or install harmful software.",
      ],
    }[state.connection.kind];
    if (!words) {
      return null;
    }
    const { doc } = this;
    return htmlElement(
      doc,
      "div",
      { className: "sval-prot-card", attrs: { role: "alert" } },
      glyph(doc, "sc-alert", "sval-prot-card-icon"),
      htmlElement(
        doc,
        "div",
        { className: "sval-prot-card-words" },
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-card-title" },
          words[0]
        ),
        htmlElement(doc, "span", { className: "sval-prot-card-body" }, words[1])
      )
    );
  }

  /**
   * The site's breach, with Have I Been Pwned named as its source, which its
   * license (CC BY 4.0) asks wherever its data shows.
   *
   * @param {object} state From `stateOf`.
   */
  breachCard(state) {
    const { doc } = this;
    const { breach } = state;
    const meta = [breachMonth(breach)];
    if (breach.PwnCount) {
      meta.push(
        `${new Intl.NumberFormat(undefined, {
          notation: "compact",
          compactDisplay: "long",
          maximumFractionDigits: 1,
        }).format(breach.PwnCount)} accounts`
      );
    }
    const classes = (breach.DataClasses ?? []).map((name, i) =>
      i ? name.toLowerCase() : name
    );
    const exposed = classes.length
      ? `${new Intl.ListFormat(undefined, { type: "conjunction" }).format(classes)} were exposed. `
      : "";
    const source = htmlElement(
      doc,
      "a",
      { className: "sval-prot-link", href: HIBP_URL, id: "sval-prot-hibp" },
      "Have I Been Pwned"
    );
    source.addEventListener("click", event => {
      event.preventDefault();
      this.close();
      this.win.openTrustedLinkIn(HIBP_URL, "tab");
    });
    const dismiss = htmlElement(
      doc,
      "sval-button",
      {
        className: "sval-prot-dismiss",
        id: "sval-prot-breach-dismiss",
        attrs: { type: "icon", "aria-label": "Dismiss" },
      },
      glyph(doc, "sc-x")
    );
    dismiss.addEventListener("click", () => this.dismissBreach(state));
    return htmlElement(
      doc,
      "div",
      { className: "sval-prot-breach", attrs: { role: "alert" } },
      glyph(doc, "sc-key", "sval-prot-breach-icon"),
      htmlElement(
        doc,
        "div",
        { className: "sval-prot-card-words" },
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-breach-title" },
          "This site had a data breach"
        ),
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-breach-meta" },
          meta.join(" · ")
        ),
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-card-body" },
          `${exposed}If you have an account here, change its password.`
        ),
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-breach-source" },
          "Data from ",
          source
        )
      ),
      dismiss
    );
  }

  async dismissBreach(state) {
    const name = state.breach.Name;
    try {
      await (
        await storage()
      ).setBreachAlertDismissals([
        { breachName: name, timeDismissed: Date.now() },
      ]);
    } catch (err) {
      SvalLog.warn(`breach dismissal failed: ${SvalLog.errorName(err)}`);
      return;
    }
    forgetBreaches();
    this.update();
  }

  internalWell(state) {
    const { doc } = this;
    return htmlElement(
      doc,
      "div",
      { className: "sval-prot-well sval-prot-compat sval-prot-internal" },
      glyph(doc, "pr-info", "sval-prot-info"),
      htmlElement(
        doc,
        "span",
        {},
        state.internal.vouched
          ? "Blocking and site controls don't apply to Sval's own pages, local files or extensions. Nothing on this page reaches the network unless you ask it to."
          : "This page has no web address, so blocking and site controls don't apply to it."
      )
    );
  }

  showConnection() {
    this.view = "connection";
    this.update();
    this.doc.getElementById("sval-prot-back")?.focus();
  }

  showMain() {
    this.view = "main";
    this.update();
    this.doc.getElementById("sval-prot-conn")?.focus();
  }

  /**
   * The certificate view, drawn from the page's security state: the
   * certificate the connection presented and how it is encrypted.
   *
   * @param {object} state From `stateOf`.
   */
  connectionView(state) {
    const { doc, win } = this;
    const { kind, tone } = state.connection;
    const body = htmlElement(doc, "div", {
      className: "sval-prot-body sval-prot-subview",
    });
    body.dataset.tone = tone ?? "";
    body.dataset.view = "connection";
    body.append(this.subhead(state.site, () => this.back()));

    const secInfo = state.browser.securityUI?.secInfo ?? null;
    const cert = secInfo?.serverCert ?? null;
    const [title, sub] = {
      secure: [
        "Connection secure",
        `This is ${state.site}, and what you send is encrypted.`,
      ],
      mixed: [
        "Parts of this page aren't secure",
        "The page is encrypted, but some of its images or media are not.",
      ],
      exception: [
        "You trust this certificate",
        "Sval couldn't verify it. You added an exception for this site.",
      ],
      http: [
        "Connection not secure",
        `${state.site} doesn't use HTTPS. Anything you send can be read on the network.`,
      ],
      "cert-error": [
        "Certificate error",
        "Sval couldn't verify this site's certificate, so it didn't load the page.",
      ],
      "https-only-error": [
        "Connection not secure",
        `${state.site} has no secure version, so Sval didn't open the site.`,
      ],
      dangerous: [
        "Dangerous site",
        "This site is reported as harmful, so Sval didn't load it.",
      ],
    }[kind];
    body.append(
      htmlElement(
        doc,
        "div",
        { className: "sval-prot-cert-head" },
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-tile" },
          glyph(doc, tone ? "sc-shield-alert" : "sc-cert")
        ),
        htmlElement(
          doc,
          "div",
          { className: "sval-prot-head-words" },
          htmlElement(doc, "span", { className: "sval-prot-domain" }, title),
          htmlElement(doc, "span", { className: "sval-prot-card-body" }, sub)
        )
      )
    );

    const details = htmlElement(doc, "div", { className: "sval-prot-details" });
    const detail = (name, key, value, warn = false) =>
      details.append(
        htmlElement(doc, "span", { className: "sval-prot-detail-key" }, key),
        htmlElement(
          doc,
          "span",
          {
            className: warn
              ? "sval-prot-detail-value sval-prot-tone"
              : "sval-prot-detail-value",
            dataset: warn ? { detail: name, warn: "" } : { detail: name },
          },
          value
        )
      );
    const verified = kind === "secure" || kind === "mixed";
    if (cert) {
      const qwac = verified ? qwacOf(state.browser, () => this.update()) : null;
      let owner = cert.organization || state.site;
      if (qwac) {
        owner = `${qwac.organization || owner} (verified in the EU)`;
      }
      detail(
        "verified",
        "Verified as",
        verified ? owner : "Not verified",
        !verified
      );
      const selfSigned = cert.issuerName === cert.subjectName;
      let issuer = selfSigned
        ? `${cert.commonName || state.site} (self-signed)`
        : [cert.issuerOrganization, cert.issuerCommonName]
            .filter(Boolean)
            .join(" · ");
      if (state.connection.customRoot) {
        issuer = `${issuer} (installed on this computer)`;
      }
      detail("issuer", "Issued by", issuer);
      detail("validity", "Valid", validityOf(cert));
      detail("encryption", "Encryption", encryptionOf(secInfo));
    } else {
      detail("verified", "Verified as", "Not verified", true);
      detail("encryption", "Encryption", "None", true);
    }
    body.append(details);

    if (httpsOnlyActive(state.isPrivate)) {
      const exception = this.httpsOnlyPermission(state.browser);
      const host = httpNameOf(state.browser);
      const canAlways =
        !state.isPrivate && SvalSiteProtections.canChooseFor(host);
      if (exception > 0) {
        body.append(this.httpsOnlySwitch(state));
        if (exception === 2 && canAlways) {
          body.append(this.httpsOnlyChoices(state, { always: true }));
        }
      } else if (kind === "https-only-error") {
        body.append(
          this.httpsOnlyChoices(state, { forNow: true, always: canAlways })
        );
      }
    }
    if (kind === "exception") {
      const remove = htmlElement(
        doc,
        "sval-button",
        { className: "sval-prot-remove", id: "sval-prot-remove-exception" },
        "Remove certificate exception"
      );
      remove.addEventListener("click", () => {
        this.close();
        this.removeCertException(state.browser);
      });
      body.append(
        htmlElement(
          doc,
          "div",
          { className: "sval-prot-remove-row" },
          remove,
          htmlElement(
            doc,
            "span",
            { className: "sval-prot-hint" },
            "Sval will warn you again and stop loading this site."
          )
        )
      );
    }
    const more = htmlElement(
      doc,
      "button",
      { type: "button", className: "sval-prot-action", id: "sval-prot-more" },
      htmlElement(
        doc,
        "span",
        { className: "sval-prot-action-label" },
        "More information"
      ),
      htmlElement(
        doc,
        "span",
        { className: "sval-prot-muted sval-prot-sub" },
        "Page Info"
      ),
      glyph(doc, "sc-external", "sval-prot-external")
    );
    more.addEventListener("click", () => {
      this.close();
      // Firefox's `displaySecurityInfo`, for the panel's page.
      win.BrowserCommands.pageInfo(
        state.browser.currentURI.spec,
        "securityTab",
        null,
        null,
        state.browser
      );
    });
    body.append(
      htmlElement(doc, "div", { className: "sval-prot-clear" }, more)
    );
    return body;
  }

  /**
   * The page's exception from HTTPS-Only Mode: 0 for none, 1 for one with no
   * end, 2 for one until quit.
   *
   * @param {Element} browser
   * @returns {number}
   */
  httpsOnlyPermission(browser) {
    const { state } = lazy.SitePermissions.getForPrincipal(
      httpPrincipalOf(browser),
      HTTPS_ONLY_PERMISSION
    );
    const { LOAD_INSECURE_ALLOW, LOAD_INSECURE_ALLOW_SESSION } =
      Ci.nsIHttpsOnlyModePermission;
    return (
      { [LOAD_INSECURE_ALLOW]: 1, [LOAD_INSECURE_ALLOW_SESSION]: 2 }[state] ?? 0
    );
  }

  /**
   * Reloads the page past the cache and the proxy, as Firefox's reload with
   * Shift does.
   *
   * @param {Element} browser
   */
  reloadSkipCache(browser) {
    browser.reloadWithFlags(this.win.kSkipCacheFlags);
  }

  /**
   * Removes the certificate exception the person made for the page's site
   * and reloads it.
   *
   * @param {Element} browser
   */
  removeCertException(browser) {
    const uri = browser.currentURI;
    Cc["@mozilla.org/security/certoverride;1"]
      .getService(Ci.nsICertOverrideService)
      .clearValidityOverride(
        uri.host,
        uri.port > 0 ? uri.port : 443,
        browser.contentPrincipal.originAttributes
      );
    this.reloadSkipCache(browser);
  }

  /**
   * The ways past HTTPS-Only Mode's warning for the page's site: for now
   * ({@link openForNow}) and always, saved for the host on every device
   * (`SvalSiteProtections.setInsecure`).
   *
   * @param {object} state From `stateOf`.
   * @param {object} offers
   * @param {boolean} [offers.forNow]
   * @param {boolean} [offers.always]
   * @returns {Element}
   */
  httpsOnlyChoices(state, { forNow = false, always = false }) {
    const { doc } = this;
    const { browser } = state;
    const pills = htmlElement(doc, "div", {
      className: "sval-prot-pills",
    });
    if (forNow) {
      const now = htmlElement(
        doc,
        "sval-button",
        { id: "sval-prot-https-only-now" },
        "Open the site"
      );
      now.addEventListener("click", () => {
        this.close();
        openForNow(browser);
      });
      pills.append(now);
    }
    if (always) {
      const host = httpNameOf(browser);
      const button = htmlElement(
        doc,
        "sval-button",
        { id: "sval-prot-https-only-always" },
        forNow
          ? "Always open on all your devices"
          : "Always open this site without a warning"
      );
      button.addEventListener("click", () => {
        this.close();
        if (forNow) {
          openAlways(browser);
        } else {
          SvalSiteProtections.setInsecure(host, true);
        }
      });
      pills.append(button);
    }
    return pills;
  }

  /**
   * The HTTPS-Only switch, shown off where the site has an exception from
   * HTTPS-Only Mode. Turning it on removes the exception and reloads.
   *
   * A stored exception is one saved for every device
   * (`SvalSiteProtections.insecureFor`) or kept in the permission store with
   * no end. Gecko reads the permission without the window's origin
   * attributes (`kStripOAPermissions`, PermissionManager.cpp), so a private
   * window's page has the normal windows' own, and a private window, which
   * changes nothing Sval keeps, shows the switch and cannot use it.
   *
   * @param {object} state From `stateOf`.
   * @returns {Element}
   */
  httpsOnlySwitch(state) {
    const { doc } = this;
    const { browser, isPrivate } = state;
    const saved = SvalSiteProtections.insecureFor(httpNameOf(browser));
    const locked =
      isPrivate && (saved || this.httpsOnlyPermission(browser) === 1);
    let words =
      "Off because you made an exception. Turn on to try HTTPS first. Reloads the tab.";
    if (locked) {
      words =
        "Off because you made an exception for this site. A private window can't remove the exception.";
    } else if (saved) {
      words =
        "Off for this site on every device. Turn on to see the warning again. Reloads the tab.";
    }
    const line = htmlElement(
      doc,
      "span",
      { className: "sval-prot-sub", id: "sval-prot-https-only-note" },
      words
    );
    const toggle = htmlElement(doc, "sval-switch", {
      className: "sval-prot-switch",
      id: "sval-prot-https-only",
      dataset: { reason: locked ? "private" : "" },
      attrs: {
        "aria-label": "HTTPS-Only on this site",
        "aria-describedby": line.id,
        ...(locked ? { "aria-disabled": "true" } : {}),
      },
    });
    toggle.addEventListener("change", () => {
      const principal = httpPrincipalOf(browser);
      if (saved) {
        SvalSiteProtections.setInsecure(httpNameOf(browser), false);
      }
      lazy.SitePermissions.removeFromPrincipal(
        principal,
        HTTPS_ONLY_PERMISSION
      );
      this.close();
      this.reloadSkipCache(browser);
    });
    return htmlElement(
      doc,
      "div",
      {
        className: "sval-prot-switch-row",
        dataset: { disabled: locked ? "true" : "" },
      },
      htmlElement(
        doc,
        "div",
        { className: "sval-prot-switch-words" },
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-switch-label" },
          "HTTPS-Only on this site"
        ),
        line
      ),
      toggle
    );
  }

  /**
   * A section's title, as a heading named in the case it is written in,
   * which its uppercase look would otherwise give the name.
   *
   * @param {string} text
   * @param {string} [className]
   * @returns {Element}
   */
  heading(text, className = "") {
    return htmlElement(
      this.doc,
      "h2",
      {
        className: `sval-prot-heading ${className}`.trim(),
        attrs: { "aria-label": text },
      },
      text
    );
  }

  /**
   * A subview's head: the way back, and what the view is of.
   *
   * @param {string} title
   * @param {function(): void} back
   * @param {string} [site] The site the view is of, where it names one.
   * @returns {Element}
   */
  subhead(title, back, site = "") {
    const { doc } = this;
    const button = htmlElement(
      doc,
      "sval-button",
      {
        className: "sval-prot-back",
        id: "sval-prot-back",
        attrs: { type: "icon", "aria-label": "Back" },
      },
      glyph(doc, "sc-back")
    );
    button.addEventListener("click", back);
    return htmlElement(
      doc,
      "div",
      { className: "sval-prot-subhead" },
      button,
      htmlElement(
        doc,
        "span",
        { className: "sval-prot-subhead-domain", dataset: { site } },
        title
      )
    );
  }

  /**
   * Opens the list a count row stands for.
   *
   * @param {string} group A key of `LIST_GROUPS`.
   */
  showList(group) {
    this.list = group;
    this.openOwners.clear();
    this.view = "list";
    this.update();
    this.doc.getElementById("sval-prot-back")?.focus();
  }

  /** Goes back to the main view, onto the row the view opened from. */
  back() {
    const from = this.view === "list" ? `sval-prot-row-${this.list}` : null;
    this.showMain();
    if (from) {
      this.doc.getElementById(from)?.focus();
    }
  }

  /**
   * The sites a count row stands for on the page's site, under a heading
   * for each company that owns some of them, with its count. Sites whose
   * owner the tracker owners don't name come last, under Other. Each
   * heading opens and closes its sites as the site menu's removal rules
   * do, closed when the list opens.
   *
   * @param {object} state From `stateOf`.
   * @returns {Element}
   */
  listView(state) {
    const { doc } = this;
    const group = LIST_GROUPS[this.list];
    const body = htmlElement(doc, "div", {
      className: "sval-prot-body sval-prot-subview",
      dataset: { view: "list", list: this.list },
    });
    body.append(
      this.subhead(
        `${group.title} on ${state.site}`,
        () => this.back(),
        state.site
      )
    );
    const sites = listedSites(state.browser, this.list);
    const names = ownersOrLoad(() => {
      if (this.view === "list" && this.panel.state === "open") {
        this.update();
      }
    });
    const list = htmlElement(doc, "div", {
      className: "sval-prot-list",
      attrs: { role: "group", "aria-label": group.title },
    });
    body.append(list);
    // The rows wait for the owners, so no site moves under its company
    // after it shows.
    if (!names) {
      return body;
    }
    if (!sites.length) {
      list.append(
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-sub sval-prot-list-empty" },
          "Nothing on this page now."
        )
      );
    }
    const byOwner = new Map();
    const other = { owner: null, items: [], total: 0 };
    for (const item of sites) {
      const owner = names?.get(item.site);
      let entry = other;
      if (owner) {
        entry = byOwner.get(owner);
        if (!entry) {
          entry = { owner, items: [], total: 0 };
          byOwner.set(owner, entry);
        }
      }
      entry.items.push(item);
      entry.total += item.count;
    }
    const companies = [...byOwner.values()].sort(
      (a, b) => b.total - a.total || a.owner.localeCompare(b.owner)
    );
    if (other.items.length) {
      companies.push(other);
    }
    let index = 0;
    companies.forEach(({ owner, items, total }, at) => {
      const name = owner ?? "Other";
      const key = owner ?? "";
      const open = this.openOwners.has(key);
      const bodyId = `sval-prot-owner-${at}-sites`;
      const toggle = htmlElement(
        doc,
        "button",
        {
          type: "button",
          className: "sval-prot-owner-toggle",
          id: `sval-prot-owner-${at}`,
          attrs: { "aria-expanded": String(open), "aria-controls": bodyId },
        },
        htmlElement(doc, "span", { className: "sval-prot-owner-name" }, name),
        htmlElement(
          doc,
          "span",
          { className: "sval-prot-owner-count" },
          String(total)
        ),
        glyph(doc, "sc-next", "sval-site-hidden-chevron")
      );
      const sitesBody = htmlElement(
        doc,
        "div",
        { className: "sval-prot-owner-sites", id: bodyId },
        htmlElement(
          doc,
          "div",
          { className: "sval-prot-owner-inner" },
          ...items.map(item => this.siteRow(item, index++))
        )
      );
      sitesBody.inert = !open;
      toggle.addEventListener("click", () => {
        const expand = toggle.getAttribute("aria-expanded") != "true";
        toggle.setAttribute("aria-expanded", String(expand));
        sitesBody.inert = !expand;
        if (expand) {
          this.openOwners.add(key);
        } else {
          this.openOwners.delete(key);
        }
      });
      list.append(
        htmlElement(
          doc,
          "div",
          {
            className: "sval-prot-owner",
            dataset: { owner: key },
            attrs: { role: "group", "aria-label": name },
          },
          toggle,
          sitesBody
        )
      );
    });
    return body;
  }

  /**
   * A listed site's row: its domain and count, the full address of each
   * thing of it Gecko blocked in its tooltip, one a line, or its origins
   * where Gecko blocked no request of it, and a round button that copies
   * the same text.
   *
   * @param {object} item A site from `listedSites`.
   * @param {number} index The row's place in the list, for its ids.
   * @returns {Element}
   */
  siteRow(item, index) {
    const { doc } = this;
    const addresses = item.requests.length
      ? [...new Set(item.requests.map(request => request.url))]
      : item.origins;
    const text = addresses.join("\n");
    const name = htmlElement(
      doc,
      "span",
      { className: "sval-prot-site-name", id: `sval-prot-site-${index}` },
      item.site
    );
    const copy = htmlElement(
      doc,
      "sval-button",
      {
        className: "sval-prot-copy",
        id: `sval-prot-site-${index}-copy`,
        attrs: {
          type: "icon",
          "aria-label": "Copy",
          "aria-describedby": name.id,
        },
      },
      glyph(doc, "copy")
    );
    copy.addEventListener("click", () => lazy.copyText(this.win, text));
    return htmlElement(
      doc,
      "div",
      {
        className: "sval-prot-site-row",
        dataset: { site: item.site },
        // The window's tooltip shows an element's title in a chrome page
        // (`TooltipTextProvider`), as it shows a toolbar button's.
        attrs: { title: text },
      },
      name,
      htmlElement(
        doc,
        "span",
        { className: "sval-prot-count" },
        String(item.count)
      ),
      copy
    );
  }

  rows(state) {
    const { doc } = this;
    const off = state.protections === "off";
    const { log } = state;
    const fpKinds = [log.canvas && "canvas", log.fonts && "fonts"]
      .filter(Boolean)
      .join(" and ");
    const fpSub = fpKinds
      ? `${fpKinds[0].toUpperCase()}${fpKinds.slice(1)} gave false answers`
      : "";
    const items = off
      ? [["allowed", log.allowed, ""]]
      : [
          ["trackers", log.blocked, ""],
          ["ads", log.ads, ""],
          ["fingerprinting", log.fingerprinting, fpSub],
        ];
    const title = this.heading(
      off ? "Allowed on this page" : "On this page",
      "sval-prot-label"
    );
    const section = htmlElement(
      doc,
      "div",
      {
        className: "sval-prot-section sval-prot-rows",
        attrs: { role: "group" },
      },
      title
    );
    section.ariaLabelledByElements = [title];
    // A row with anything to list opens the list; a row of none stays text.
    for (const [group, count, sub] of items) {
      const { title: label, icon } = LIST_GROUPS[group];
      const opens = count > 0;
      const row = htmlElement(
        doc,
        opens ? "button" : "div",
        {
          className: "sval-prot-row",
          id: `sval-prot-row-${group}`,
          dataset: { row: icon, list: group },
          ...(opens ? { type: "button" } : {}),
        },
        glyph(doc, icon, "sval-prot-row-icon"),
        htmlElement(
          doc,
          "div",
          { className: "sval-prot-row-words" },
          htmlElement(doc, "span", {}, label),
          sub
            ? htmlElement(doc, "span", { className: "sval-prot-sub" }, sub)
            : null
        ),
        htmlElement(
          doc,
          "span",
          {
            className: off
              ? "sval-prot-count sval-prot-muted"
              : "sval-prot-count",
          },
          String(count)
        ),
        opens ? glyph(doc, "sc-next", "sval-prot-next") : null
      );
      if (opens) {
        row.addEventListener("click", () => this.showList(group));
      }
      section.append(row);
    }
    return section;
  }

  compatLine() {
    const { doc } = this;
    return htmlElement(
      doc,
      "div",
      { className: "sval-prot-well sval-prot-compat" },
      glyph(doc, "pr-info", "sval-prot-info"),
      htmlElement(
        doc,
        "span",
        {},
        "Mozilla's fix weakens protection on this site, so the site can recognize your device more easily."
      )
    );
  }

  switches(state) {
    const { doc } = this;
    const at = this.scopeAt(state);
    // The page's own value counts Firefox's allow list; the site's scope
    // shows the site's choice.
    const protections =
      at === state.host
        ? state.protections
        : SvalSiteProtections.protectionsFor(at, state.session);
    const choice = state.scope.choice;
    const mainOn = protections !== "off";
    // A Mozilla fix that applies leaves fingerprinting protection partly
    // off, so the switch shows it off.
    const fpOn =
      (protections === "on" && !state.compat) || protections === "full";
    // Turned on where Mozilla has a fix for the site, the switch keeps the
    // fix out (`SvalSiteProtections`' `"full"`).
    const turnOn = [false, true].some(
      isBaseline =>
        SvalSiteProtections.remoteTokensFor(state.site, isBaseline).length
    )
      ? "full"
      : "on";
    // Turning it back on stays possible for a site that has it off.
    const unwritable =
      protections === "on" && !SvalSiteProtections.canWriteFor(state.site);
    let fpReason = "";
    let fpWhy = "";
    if (state.isPrivate && state.compat) {
      // Mozilla's webcompat entries apply in every window, and a site's own
      // entries in normal windows alone
      // (`FingerprintingOverride.appliesInPrivateBrowsing`).
      fpReason =
        "Private windows always use Mozilla's fix on this site, so you can't turn full protection on here.";
      fpWhy = "private-fix";
    } else if (state.isPrivate) {
      // Gecko applies a site's fingerprinting entries to normal windows
      // alone (`FingerprintingOverride.appliesInPrivateBrowsing`).
      fpReason =
        "A private window can't turn fingerprinting protection off on its own. Turn off all protections for this site instead.";
      fpWhy = "private";
    } else if (unwritable) {
      fpReason = SvalSiteProtections.UNWRITABLE_NOTE;
      fpWhy = "unwritable";
    } else if (state.compat) {
      fpReason = "Turn on to keep full protection on this site.";
      fpWhy = "fix";
    }
    // A switch that can't be used stays focusable, so the line under it,
    // which says why where there is a reason, reaches the keyboard and is
    // the switch's description.
    const row = (id, label, sub, on, disabled, act, why = "") => {
      const line = htmlElement(
        doc,
        "span",
        { className: "sval-prot-sub", id: `${id}-note` },
        sub
      );
      const toggle = htmlElement(doc, "sval-switch", {
        className: "sval-prot-switch",
        id,
        checked: on,
        dataset: { reason: why },
        attrs: {
          "aria-label": label,
          "aria-describedby": line.id,
          ...(disabled ? { "aria-disabled": "true" } : {}),
        },
      });
      toggle.addEventListener("change", act);
      return htmlElement(
        doc,
        "div",
        {
          className: "sval-prot-switch-row",
          dataset: { disabled: disabled ? "true" : "" },
        },
        htmlElement(
          doc,
          "div",
          { className: "sval-prot-switch-words" },
          htmlElement(
            doc,
            "span",
            { className: "sval-prot-switch-label" },
            label
          ),
          line
        ),
        toggle
      );
    };
    return this.section(
      choice ? "Choices" : "This site",
      "Changes reload the tab",
      "sval-prot-section sval-prot-site",
      row(
        "sval-prot-main",
        choice ? "Protections" : "Protections for this site",
        "Blocks trackers and ads and resists fingerprinting.",
        mainOn,
        false,
        () => this.setProtections(state, mainOn ? "off" : "on")
      ),
      row(
        "sval-prot-fp",
        "Fingerprinting protection",
        fpReason || "Turn off to let the site read your real device values.",
        mainOn && fpOn,
        !mainOn || state.isPrivate || unwritable,
        () => this.setProtections(state, fpOn ? "fingerprinting" : turnOn),
        fpWhy
      )
    );
  }

  /**
   * A titled section of controls: a group named by its heading and
   * described by the note beside it.
   *
   * @param {string} title
   * @param {string} note
   * @param {string} className
   * @param {...Element} children
   * @returns {Element}
   */
  section(title, note, className, ...children) {
    const { doc } = this;
    const heading = this.heading(title);
    const noteEl = htmlElement(
      doc,
      "span",
      { className: "sval-prot-label-note" },
      note
    );
    const section = htmlElement(
      doc,
      "div",
      { className, attrs: { role: "group" } },
      htmlElement(
        doc,
        "div",
        { className: "sval-prot-label sval-prot-label-row" },
        heading,
        noteEl
      ),
      ...children
    );
    section.ariaLabelledByElements = [heading];
    section.ariaDescribedByElements = [noteEl];
    return section;
  }

  footer(state) {
    return protectionFooter(
      this.doc,
      state.isPrivate,
      { className: "sval-prot-link sval-prot-manage" },
      () => {
        this.close();
        this.manageSites(state.site);
      }
    );
  }

  /**
   * @param {object} state From `stateOf`, or the site menu's `mediaOf`.
   * @param {"on"|"off"|"fingerprinting"|"full"} value
   */
  setProtections(state, value) {
    SvalSiteProtections.setProtections(
      this.scopeAt(state),
      value,
      state.session
    );
    if (
      value !== "off" &&
      lazy.ContentBlockingAllowList.includes(state.browser)
    ) {
      lazy.ContentBlockingAllowList.remove(state.browser);
    }
    state.browser.reload();
  }

  /**
   * Opens Settings › Sites, filtered to `site`, in this
   * window's settings tab if it has one.
   *
   * @param {string} site
   */
  manageSites(site) {
    SvalSiteProtections.manageFilter = site;
    this.openSettings(SETTINGS_URL, page => page.SvalSitesSettings.showSites());
  }

  /**
   * Opens the site's page in Settings, in this window's settings tab if it
   * has one.
   *
   * @param {string} site
   * @param {object} [options]
   * @param {"hidden"|"permissions"} [options.section] The card the page
   *   scrolls to.
   * @param {string} [options.address] The address of the site the page
   *   shows, as `addressForURI` gives one; the whole site without it.
   */
  manageSite(site, { section, address } = {}) {
    const query = new URLSearchParams({
      host: site,
      ...(address ? { scope: address } : {}),
      ...(section ? { section } : {}),
    });
    this.openSettings(`about:preferences#sites-site?${query}`, page =>
      page.SvalSitePageSettings.showSite(site, { section, scope: address })
    );
  }

  /**
   * Opens `url` in a new settings tab, or, where this window has a settings
   * tab, selects it and hands its page to `show` once the page is ready.
   *
   * @param {string} url
   * @param {function(Window): void} show
   */
  openSettings(url, show) {
    const { win } = this;
    const existing = Array.from(lazy.SvalTabBrowser.of(win).tabs).find(tab =>
      lazy.SvalPreferences.isPreferencesURL(
        tab.linkedBrowser?.currentURI?.spec ?? ""
      )
    );
    if (existing) {
      lazy.SvalTabBrowser.of(win).selectedTab = existing;
      const page = existing.linkedBrowser.contentWindow;
      if (page?.SvalSettingsPage) {
        page.SvalSettingsPage.ready.then(() => show(page));
        return;
      }
    }
    // At the end of the strip, as Firefox's `openPreferences` opens it, so
    // the tab observer files it last in the workspace, and owned by the tab
    // it was opened from, which closing it goes back to.
    lazy.SvalTabBrowser.of(win).selectedTab = lazy.SvalTabBrowser.of(
      win
    ).addTrustedTab(url, {
      ownerTab: lazy.SvalTabBrowser.of(win).selectedTab,
    });
  }
}

/** window -> its ProtectionButton. */
const buttons = new WeakMap();

export const SvalProtectionButton = {
  /**
   * Adds the button and panel to a browser window, after its delayed
   * startup.
   *
   * @param {Window} win
   */
  startWindow(win) {
    if (buttons.has(win)) {
      return;
    }
    const button = new ProtectionButton(win);
    try {
      if (button.mount()) {
        buttons.set(win, button);
      }
    } catch (err) {
      SvalLog.error(`the protection button failed: ${SvalLog.errorName(err)}`);
    }
  },

  /**
   * @param {Window} win
   * @returns {ProtectionButton|undefined}
   */
  forWindow(win) {
    return buttons.get(win);
  },
};
