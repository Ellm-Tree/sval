/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A pin's page's actor (pins spec §5), `SvalPinParent` and `SvalPinChild`:
 * registered here, which also tells each new document of a pin's page that
 * it is one.
 *
 * **Names and addresses are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

import { SvalPinPages } from "moz-src:///browser/components/sval/SvalPinPages.sys.mjs";
import {
  PINS_QUICK_PEEK_PREF,
  leavesPin,
} from "moz-src:///browser/components/sval/SvalPinsModel.sys.mjs";
import { siteOf } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalQuickPeek: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
});

const ACTOR = "SvalPin";

let registered = false;

export const SvalPins = {
  quickPeekNewTab,

  /**
   * Registers the actor every web page's frames carry. Called once, at
   * `browser-before-ui-startup`, before any page loads.
   */
  registerActor() {
    if (registered) {
      return;
    }
    registered = true;
    ChromeUtils.registerWindowActor(ACTOR, {
      parent: {
        esModuleURI: "moz-src:///browser/components/sval/SvalPinParent.sys.mjs",
      },
      child: {
        esModuleURI: "moz-src:///browser/components/sval/SvalPinChild.sys.mjs",
        events: {
          mousedown: { capture: true, mozSystemGroup: true },
          keydown: { capture: true, mozSystemGroup: true },
          click: {},
        },
      },
      allFrames: true,
      messageManagerGroups: ["browsers"],
      remoteTypes: ["web", "webIsolated", "webCOOP+COEP"],
    });
    Services.obs.addObserver(tellDocument, "window-global-created");
  },

  /**
   * Tells a page that has become a pin's, by a tab pinned as it was, that it
   * is one (`SvalPinChild`).
   *
   * @param {object} tab The pin's tab.
   */
  tellPage(tab) {
    const page = SvalPinPages.pageOfTab(tab);
    try {
      tab.linkedBrowser?.browsingContext?.currentWindowGlobal
        ?.getActor(ACTOR)
        .sendAsyncMessage("SvalPin:Is", page ? answerFor(page) : null);
    } catch {
      // A page with no actor, such as one of the browser's own: it has no
      // links to Quick Peek at, and nothing to settle.
    }
  },
};

/**
 * Asked first by `BrowserDOMWindow.createContentWindowInFrame`
 * (`pin-quick-peek-new-tab.patch`), for a tab a page asks for. A pin's page
 * that opens a page on another site in a new tab from the user's plain click,
 * as a site opens its links from script, opens it in a Quick Peek over the
 * pin, as its plain link to the page does (`SvalPinChild`). A tab asked for
 * with a modifier held, or with no click, opens as Firefox opens it, and a
 * window with features is a popup window, which a sign-in needs.
 *
 * @param {nsIURI|null} uri
 * @param {nsIOpenURIInFrameParams} params
 * @param {number} where An `nsIBrowserDOMWindow` place.
 * @returns {Element|undefined} the Quick Peek's browser, or undefined for
 *   Firefox's own answer.
 * @throws NS_ERROR_ABORT when the Quick Peek failed to open after taking the
 *   page's new window.
 */
export function quickPeekNewTab(uri, params, where) {
  const info = params?.openWindowInfo;
  const opener = params?.openerBrowser;
  if (
    !uri ||
    !opener ||
    where !== Ci.nsIBrowserDOMWindow.OPEN_NEWTAB ||
    params.isPrivate ||
    !info?.hasValidUserGestureActivation ||
    !Services.prefs.getBoolPref(PINS_QUICK_PEEK_PREF, true)
  ) {
    return undefined;
  }
  const win = opener.documentGlobal;
  const tab = lazy.SvalTabs.hasTabStrip(win)
    ? lazy.SvalTabs.tabForBrowser(win, opener)
    : undefined;
  const page = tab ? SvalPinPages.pageOfTab(tab) : null;
  if (!page || !leavesPin(uri.spec, siteOfPage(page))) {
    return undefined;
  }
  const from = quickPeekFrom(tab, page);
  if (!lazy.SvalQuickPeek.canOpen(opener, { from })) {
    return undefined;
  }
  const load = {
    href: uri.spec,
    triggeringPrincipal: params.triggeringPrincipal,
    referrerInfo: params.referrerInfo,
    policyContainer: params.policyContainer,
    openWindowInfo: info,
  };
  if (!lazy.SvalQuickPeek.open(opener, load, { from })) {
    throw Components.Exception("", Cr.NS_ERROR_ABORT);
  }
  return lazy.SvalQuickPeek.tabOf(win).linkedBrowser;
}

/**
 * The pin a Quick Peek's bar names (pins spec §12.6).
 *
 * @param {object} tab The pin's tab.
 * @param {object} page As `SvalPinPages.pageOfTab` answers it.
 * @returns {{name: string, icon: string|null}}
 */
export function quickPeekFrom(tab, page) {
  return { name: page.name || "", icon: tab.getAttribute("image") || null };
}

/**
 * Tells each document of a pin's page that it is one as soon as the parent
 * creates its record of it, so its first click is taken as every later one
 * is (`SvalPinChild`). Asked on its first press alone, a document hears the
 * answer only after the click that press begins, which the page follows.
 *
 * @param {WindowGlobalParent} wgp A document the parent has just created.
 */
function tellDocument(wgp) {
  const browser = wgp.browsingContext?.top?.embedderElement;
  const win = browser?.documentGlobal;
  const tab = lazy.SvalTabs.hasTabStrip(win)
    ? lazy.SvalTabs.tabForBrowser(win, browser)
    : undefined;
  const page = tab ? SvalPinPages.pageOfTab(tab) : null;
  if (!page) {
    return;
  }
  try {
    wgp.getActor(ACTOR).sendAsyncMessage("SvalPin:Is", answerFor(page));
  } catch {
    // A document the actor is not for, such as the initial about:blank.
  }
}

/**
 * What a pin's page is told of itself: whether its links to another site
 * open in Quick Peek, and its site, which is all that decides it. Every frame of
 * the page asks, an advertiser's too, so no frame is told the saved address
 * itself.
 *
 * @param {object} page As `SvalPinPages.pageOfTab` answers it.
 * @returns {object}
 */
export function answerFor(page) {
  return {
    site: siteOfPage(page),
    quickPeek: Services.prefs.getBoolPref(PINS_QUICK_PEEK_PREF, true),
  };
}

/**
 * The site of a pin's page (pins spec §5), from the page a fresh load
 * settles on once known: a pin saved as a bare domain lives on the host it
 * redirects to.
 *
 * @param {object} page As `SvalPinPages.pageOfTab` answers it.
 * @returns {string}
 */
export function siteOfPage(page) {
  return siteOf(page.savedPage ?? page.url);
}
