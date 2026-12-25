/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What a tab's menu and the Launcher do to a tab beyond the panel's own
 * document: copy its address, clean or as it is, or its page as a Markdown
 * link, unload it, and keep it loaded.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
});

/**
 * Puts `text` on the clipboard for `win`. What a private window copies is
 * marked sensitive, as a password is, which each platform's clipboard takes
 * as data to keep out of its history (`nsITransferable.isPrivateData`).
 *
 * @param {Window} win The browser window the copy was asked for in.
 * @param {string} text
 */
export function copyText(win, text) {
  const { Sensitive, NotSensitive } = Ci.nsIClipboardHelper;
  Cc["@mozilla.org/widget/clipboardhelper;1"]
    .getService(Ci.nsIClipboardHelper)
    .copyString(
      text,
      null,
      lazy.PrivateBrowsingUtils.isWindowPrivate(win) ? Sensitive : NotSensitive
    );
}

/**
 * A Markdown inline link to `url`, its text `title`.
 *
 * A backslash and a bracket in the title are escaped, since either would end
 * or break the link text (CommonMark §6.3). The destination's parentheses
 * are percent-encoded, which leaves the address the same and keeps a `)` from
 * closing the link early. A page with no title links its address as text.
 *
 * @param {string} title
 * @param {string} url
 * @returns {string}
 */
export function markdownLink(title, url) {
  const text = (title || url).replace(/[\\[\]]/g, "\\$&");
  const destination = url.replace(/\(/g, "%28").replace(/\)/g, "%29");
  return `[${text}](${destination})`;
}

/**
 * Copies `tab`'s page as a Markdown link. A tab restored lazily has no page
 * loaded, and tabbrowser answers its `currentURI` from the session
 * (`SvalSessionStore.getLazyTabValue`), so it copies the same link as a loaded one.
 *
 * The address is the one Copy address copies: `createExposableURI` drops the
 * credentials in it.
 *
 * @param {object} tab A Firefox tab.
 */
export function copyMarkdownLink(tab) {
  const url = Services.io.createExposableURI(tab.linkedBrowser.currentURI).spec;
  copyText(tab.documentGlobal, markdownLink(tab.label, url));
}

/**
 * The address `uri` without the tracking parameters Firefox's strip-on-share
 * lists name (`nsIURLQueryStringStripper.stripForCopyOrShare`), which take in
 * Mozilla's query-stripping lists and the blocking lists' `$removeparam`
 * rules (`SvalBlocking`). A parameter no list names stays, and so does a
 * nested address's, which the stripper cleans in turn.
 *
 * @param {nsIURI} uri
 * @returns {?nsIURI} Null where no parameter is stripped.
 */
export function cleanAddressOf(uri) {
  try {
    return Cc["@mozilla.org/url-query-string-stripper;1"]
      .getService(Ci.nsIURLQueryStringStripper)
      .stripForCopyOrShare(uri);
  } catch {
    // An address with a query and no host, like a `data:` one, has nothing
    // to strip: the stripper throws reading its host.
    return null;
  }
}

/**
 * Copies `spec` and confirms it with `doneId` in Firefox's
 * `ConfirmationHint`, as Sval confirms a favorite (`SvalFavorites`). The
 * hint points at `anchor`, the address bar by default. With the anchor
 * hidden, the hint opens where `ConfirmationHint.show` puts it with no
 * anchor. The hint is an alert, so a screen reader reads its text.
 *
 * @param {Window} win A browser window.
 * @param {string} spec
 * @param {string} doneId The hint's string in `launcher.ftl`.
 * @param {Element} [anchor]
 */
export function copyAndConfirm(
  win,
  spec,
  doneId,
  anchor = win.document.getElementById("urlbar-container")
) {
  copyText(win, spec);
  win.MozXULElement.insertFTLIfNeeded("sval/launcher.ftl");
  win.ConfirmationHint.show(anchor?.checkVisibility() ? anchor : null, doneId);
}

/**
 * Copies the address of the page `win` shows (`copyAndConfirm`).
 *
 * @param {Window} win A browser window.
 */
export function copyAddress(win) {
  const uri = lazy.SvalTabBrowser.of(win).currentURI;
  if (!uri?.spec) {
    return;
  }
  copyAndConfirm(
    win,
    Services.io.createExposableURI(uri).spec,
    "launcher-command-copy-address-done"
  );
}

/**
 * Copies the address of the page `win` shows, or `tab`'s, without its
 * tracking parameters (`cleanAddressOf`). The hint says whether any came off.
 *
 * @param {Window} win A browser window.
 * @param {object} [tab] A Firefox tab of `win`'s.
 */
export function copyCleanAddress(win, tab) {
  const uri = tab
    ? tab.linkedBrowser.currentURI
    : lazy.SvalTabBrowser.of(win).currentURI;
  if (!uri?.spec) {
    return;
  }
  const exposable = Services.io.createExposableURI(uri);
  const clean = cleanAddressOf(exposable);
  copyAndConfirm(
    win,
    (clean ?? exposable).spec,
    clean
      ? "launcher-command-copy-clean-address-done"
      : "launcher-command-copy-address-done"
  );
}

/**
 * Copy Clean Address, from its key and the menu bar: the clean address of
 * every tab selected in the Workspace panel, one to a line, or with none
 * selected, of the page `win` shows ({@link copyCleanAddress}).
 *
 * @param {Window} win A browser window.
 */
export function copySelectedCleanAddresses(win) {
  const uris = win.SvalPanel?.selectedAddresses();
  if (!uris?.length) {
    copyCleanAddress(win);
    return;
  }
  const exposable = uris.map(uri => Services.io.createExposableURI(uri));
  const clean = exposable.map(cleanAddressOf);
  const address = uris.length === 1 ? "address" : "addresses";
  copyAndConfirm(
    win,
    exposable.map((uri, i) => (clean[i] ?? uri).spec).join("\n"),
    clean.some(Boolean)
      ? `launcher-command-copy-clean-${address}-done`
      : `launcher-command-copy-${address}-done`
  );
}

/**
 * Whether `tab` has a page to unload and the user lets it go. A tab restored
 * lazily or already unloaded has no `linkedPanel`, which is how
 * `explicitUnloadTabs` tells the unloaded tabs apart, and a tab kept loaded
 * ({@link isKeptLoaded}) stays loaded until the user lets it unload.
 *
 * @param {object} tab A Firefox tab.
 * @returns {boolean}
 */
export function canUnload(tab) {
  return !!tab.linkedPanel && !isKeptLoaded(tab);
}

/**
 * Unloads the loaded ones of `tabs` through Firefox's Unload Tab
 * (`gBrowser.explicitUnloadTabs`), which asks a page with unsaved input
 * before it goes and selects another tab first if the selected one is among
 * them. Each tab keeps its place and loads again when it is selected, a
 * pin's page included.
 *
 * @param {Window} win The window holding `tabs`.
 * @param {object[]} tabs Firefox tabs.
 * @returns {Promise<void>}
 */
export async function unloadTabs(win, tabs) {
  const loaded = tabs.filter(canUnload);
  if (!loaded.length) {
    return;
  }
  for (const tab of loaded) {
    puttingToSleep.add(tab);
  }
  try {
    await lazy.SvalTabBrowser.of(win).explicitUnloadTabs(loaded);
  } finally {
    for (const tab of loaded) {
      puttingToSleep.delete(tab);
    }
  }
}

/** The tabs {@link unloadTabs} is unloading, until it is done. */
const puttingToSleep = new WeakSet();

/**
 * Whether `tab` is unloading because the user put it to sleep. A
 * `TabBrowserDiscarded` from Firefox's memory unloader (`TabUnloader`) looks
 * the same, and a pin's page treats that one as a reset.
 *
 * @param {object} tab A Firefox tab.
 * @returns {boolean}
 */
export function isPuttingToSleep(tab) {
  return puttingToSleep.has(tab);
}

/**
 * Whether `tab` is kept loaded: Firefox's `undiscardable` mark, which its
 * memory unloader honours (`isNonDiscardable` in `TabUnloader.sys.mjs`) and
 * an extension sets through `tabs.update({ autoDiscardable: false })`. Sval
 * keeps such a tab loaded while its Workspace is hidden too
 * (`SvalFirefox.mustStayLoaded`).
 *
 * @param {object} tab A Firefox tab.
 * @returns {boolean}
 */
export function isKeptLoaded(tab) {
  return tab.undiscardable;
}

/**
 * Marks `tab` kept loaded, loading it if it is unloaded, or clears the mark.
 *
 * An unloaded tab loads its page without being selected. Inserting its
 * browser (`gBrowser._insertBrowser`) has session store put its history in
 * place and leave it pending, and session store restores the page itself on
 * a reload that comes once `SSTabRestoring` has fired
 * (`onHistoryReload` in `SvalTabRestore`'s `restoreHistory`).
 *
 * @param {object} tab A Firefox tab.
 * @param {boolean} keep
 */
export function setKeptLoaded(tab, keep) {
  tab.undiscardable = keep;
  if (!keep || !lazy.SvalFirefox.isLazy(tab)) {
    return;
  }
  const reload = () => tab.linkedBrowser.reload();
  tab.addEventListener("SSTabRestoring", reload, { once: true });
  lazy.SvalFirefox.insertBrowser(tab.documentGlobal, tab);
  if (!lazy.SvalFirefox.isRestoring(tab)) {
    tab.removeEventListener("SSTabRestoring", reload);
  }
}
