/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Isolated tabs (isolated tabs spec): one tab, or one pin, with a cookie jar
 * of its own (`SvalWorkspaceJar`), which the tab's row marks and whose data
 * goes when the tab does.
 *
 * Its jar is an island. What a page in it opens with a live opener, a
 * window the page keeps a handle to and reports back to, stays on the
 * island: Gecko gives such a window its opener's origin attributes, and a
 * page's `window.open` that would open a tab opens as a popup window
 * (`isolated-tab-popups.patch`), which files no tab (`SvalPanel._startLoose`).
 * So does a Quick Peek of one of its links (`SvalQuickPeek`). Everything else
 * opened from it, a link the user opens in a new tab and a page's
 * `target="_blank"` among them, goes to its window's jar
 * ({@link SvalIsolatedTabs.jarOfNewTab}, {@link SvalIsolatedTabs.routeNewTab}).
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
});

/** The new-tab places a page's open can ask for. */
const NEW_TAB = new Set([
  Ci.nsIBrowserDOMWindow.OPEN_NEWTAB,
  Ci.nsIBrowserDOMWindow.OPEN_NEWTAB_BACKGROUND,
  Ci.nsIBrowserDOMWindow.OPEN_NEWTAB_FOREGROUND,
  Ci.nsIBrowserDOMWindow.OPEN_NEWTAB_AFTER_CURRENT,
]);

/**
 * @param {number|null|undefined} userContextId
 * @returns {boolean} whether it is an isolated tab's or pin's own jar.
 */
function onIsland(userContextId) {
  return !!userContextId && lazy.SvalWorkspaceJar.isOwnJar(userContextId);
}

export const SvalIsolatedTabs = {
  onIsland,

  /**
   * Whether the page menu offers Open Link in Workspace › and Open Link in
   * Isolated Tab (`SvalPageMenu`): on a link, in a window that shows a
   * Workspace. A private window's tabs stay in its session's jar, and a
   * Peek or a popup shows no Workspace.
   *
   * @param {Window} win
   * @param {?object} menu The window's `nsContextMenu`.
   * @returns {boolean}
   */
  offersLinkItems(win, menu) {
    return (
      !!menu?.onSaveableLink &&
      win.toolbar.visible &&
      !!win.SvalPanel?.observer &&
      !lazy.PrivateBrowsingUtils.isWindowPrivate(win)
    );
  },

  /**
   * Puts sign-ins, cookies, from jar `from` into jar `to`: `site`'s alone,
   * for Isolate Tab, or every one, for a copy of an isolated tab ({@link
   * jarOfCopy}) (isolated tabs spec §4). The cookie service finds a site's
   * cookies by its registrable domain, its subdomains' included, and every
   * cookie of the jar given no host
   * (`CookieService::GetCookiesWithOriginAttributes`). Each cookie keeps
   * everything but its jar. With `move`, each cookie copied leaves `from`;
   * one the jar refused stays where it was.
   *
   * @param {number} from
   * @param {number} to
   * @param {object} [options]
   * @param {string} [options.site] As `siteOf` names it.
   * @param {boolean} [options.move]
   * @returns {number} how many cookies were put into `to`.
   */
  carrySignIns(from, to, { site, move = false } = {}) {
    const pattern = JSON.stringify({ userContextId: from });
    const cookies = site
      ? Services.cookies.getCookiesWithOriginAttributes(pattern, site)
      : Services.cookies.getCookiesWithOriginAttributes(pattern);
    let carried = 0;
    for (const cookie of cookies) {
      try {
        const added = Services.cookies.add(
          cookie.host,
          cookie.path,
          cookie.name,
          cookie.value,
          cookie.isSecure,
          cookie.isHttpOnly,
          cookie.isSession,
          cookie.expiry,
          { ...cookie.originAttributes, userContextId: to },
          cookie.sameSite,
          cookie.schemeMap,
          cookie.isPartitioned
        );
        if (added.result !== Ci.nsICookieValidation.eOK) {
          lazy.SvalLog.warn(`a sign-in was not carried: ${added.result}`);
          continue;
        }
      } catch (err) {
        lazy.SvalLog.warn(
          `a sign-in was not carried: ${lazy.SvalLog.errorName(err)}`
        );
        continue;
      }
      carried++;
      if (!move) {
        continue;
      }
      // A cookie that stays behind leaves the move half made for that
      // cookie alone: the tab holds a copy either way.
      try {
        Services.cookies.remove(
          cookie.host,
          cookie.name,
          cookie.path,
          cookie.originAttributes
        );
      } catch (err) {
        lazy.SvalLog.warn(
          `a sign-in was not taken out: ${lazy.SvalLog.errorName(err)}`
        );
      }
    }
    return carried;
  },

  /**
   * The jar a copy of `tab` opens in (`isolated-tab-duplicates.patch`):
   * Duplicate, a copying drag and a middle-click on Back, Forward or Reload
   * all copy a tab through `SessionStore.duplicateTab`. A copy of an
   * isolated tab, or of an isolated pin's page, gets a new jar named for
   * the id its node takes, which files it as an isolated tab (`SvalTabs`),
   * holding the original jar's cookies, so the copy opens signed in as
   * the original is. A jar is one tab's alone (`SvalWorkspaceJar.tabJar`).
   *
   * @param {object} tab The tab copied.
   * @returns {number|null} the copy's jar, or null for the original's.
   */
  jarOfCopy(tab) {
    const from = tab.userContextId ?? 0;
    if (!onIsland(from)) {
      return null;
    }
    const to = lazy.SvalWorkspaceJar.tabJar(crypto.randomUUID());
    this.carrySignIns(from, to);
    return to;
  },

  /**
   * The jar a tab that tabbrowser's `addTab` is making takes
   * (`isolated-tab-children.patch`). A tab opened from an isolated tab
   * would inherit or be handed its opener's jar, Firefox's rule for every
   * link: `openerTab`'s, as Firefox's own new-tab paths pass the jar they
   * read off the page (`ClickHandlerParent`, `nsContextMenu`). Such a tab
   * takes its window's jar. A tab a page opened through Gecko
   * (`openWindowInfo`) already has its browsing context's origin attributes,
   * which `routeNewTab` decided, and a Quick Peek's page stays with the
   * page it came from (`keepJar`).
   *
   * @param {object} tabbrowser The window's tabbrowser.
   * @param {number|null|undefined} asked The jar the caller asked for.
   * @param {object} options
   * @param {object|null} options.openerTab The tab it was opened from.
   * @param {nsIOpenWindowInfo|null} options.openWindowInfo
   * @param {boolean} options.keepJar Whether the caller's jar stands.
   * @returns {number|null|undefined} the jar, or `asked` to leave the choice
   *   as Firefox makes it.
   */
  jarOfNewTab(tabbrowser, asked, { openerTab, openWindowInfo, keepJar }) {
    if (keepJar || openWindowInfo || !openerTab) {
      return asked;
    }
    const opener = openerTab.userContextId ?? 0;
    const jar = asked ?? opener;
    return jar === opener && onIsland(jar)
      ? (tabbrowser.defaultUserContextId ?? 0)
      : asked;
  },

  /**
   * Asked first by `BrowserDOMWindow.createContentWindowInFrame`
   * (`isolated-tab-children.patch`), for a tab a page on an island opens.
   *
   * A page's tab with a live opener opens as a popup window instead: the
   * answer of no element makes `ContentParent::CommonCreateWindow` open a
   * popup window (`isolated-tab-popups.patch`). A tab with no opener, as a
   * `target="_blank"` link opens, would be made in the page's process with
   * the page's origin attributes before the chrome is asked
   * (`ContentChild::ProvideWindowCommon`), so its jar cannot change: it is
   * refused, and the address opens as a new tab of the window's jar, with
   * the page as its triggering principal and referrer.
   *
   * @param {object} asked The `BrowserDOMWindow` asked.
   * @param {nsIURI|null} uri
   * @param {nsIOpenURIInFrameParams} params
   * @param {number} where An `nsIBrowserDOMWindow` place.
   * @returns {Element|null|undefined} the answer, or undefined for Firefox's
   *   own.
   * @throws NS_ERROR_ABORT for a tab refused and opened again.
   */
  routeNewTab(asked, uri, params, where) {
    const info = params?.openWindowInfo;
    if (!info || !NEW_TAB.has(where) || params.isPrivate) {
      return undefined;
    }
    if (!onIsland(info.originAttributes?.userContextId)) {
      return undefined;
    }
    if (!info.forceNoOpener) {
      return null;
    }
    const win = asked.win.toolbar.visible
      ? asked.win
      : lazy.BrowserWindowTracker.getTopWindow({ private: false });
    if (win) {
      const inBackground =
        where === Ci.nsIBrowserDOMWindow.OPEN_NEWTAB_BACKGROUND ||
        (where !== Ci.nsIBrowserDOMWindow.OPEN_NEWTAB_FOREGROUND &&
          Services.prefs.getBoolPref(
            "browser.tabs.loadDivertedInBackground",
            false
          ));
      const opener = params.openerBrowser;
      lazy.SvalTabs.addTab(win, uri?.spec ?? "about:blank", {
        triggeringPrincipal: params.triggeringPrincipal,
        referrerInfo: params.referrerInfo,
        policyContainer: params.policyContainer,
        userContextId: lazy.SvalTabs.defaultUserContextId(win) ?? 0,
        inBackground,
        openerBrowser: opener?.documentGlobal === win ? opener : null,
      });
    }
    throw Components.Exception("", Cr.NS_ERROR_ABORT);
  },

  /**
   * Opens the page menu's link in a new tab with a jar of its own, as
   * Open Link in New Tab opens one. The jar is named for the id the tab's
   * node takes, which files the tab isolated (`SvalTabs`).
   *
   * @param {Window} win
   * @param {object} menu The page menu's `nsContextMenu`.
   */
  openLinkIsolated(win, menu) {
    const id = crypto.randomUUID();
    win.openLinkIn(
      menu.linkURL,
      "tab",
      menu._openLinkInParameters({
        userContextId: lazy.SvalWorkspaceJar.tabJar(id),
        ...menu._getGlobalHistoryOptions(),
      })
    );
  },

  /**
   * Opens the page menu's link as a new tab of Workspace `id`, as History's
   * Open In… does (`SvalPeek.openInFirstWorkspace`): in the window that
   * shows it, or the frontmost one switched to it, in its jar.
   *
   * @param {object} menu The page menu's `nsContextMenu`.
   * @param {string} id A Workspace's id.
   */
  openLinkInWorkspace(menu, id) {
    let uri;
    try {
      uri = Services.io.newURI(menu.linkURL);
    } catch {
      return;
    }
    lazy.SvalPeek.openInFirstWorkspace(uri, [id], {
      triggeringPrincipal: menu.principal,
    }).catch(err =>
      lazy.SvalLog.warn(
        `a link did not open in a Workspace: ${lazy.SvalLog.errorName(err)}`
      )
    );
  },
};
