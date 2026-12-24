/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The mark on a pin's page (pins spec §5): a real tab of its
 * window that no tree node describes. A pin's icon is its tab, so its page
 * never appears in the tab list, and everything that files or walks a
 * window's tabs (`SvalTabs`) leaves a marked tab alone, as it leaves a
 * Quick Peek's (`SvalQuickPeekTab`).
 *
 * The mark names the Favorite the page belongs to by its guid. It is
 * what `SvalPinPages` set when it opened the page, read back by the tab
 * observer and the page's actor; which pins exist, where they show and in
 * what order is never read from it, only from the favorites document.
 *
 * An attribute on the tab, because the tab observer must know at the
 * `TabOpen` that `gBrowser.addTab` dispatches before it returns, and the
 * pins set it from a capturing listener that runs first.
 *
 * The session store keeps no page state and no closed tab for a marked tab
 * (`SvalSessionStore`), as after a restart each pin starts at its saved
 * address (pins spec §5).
 */

const PIN_ATTRIBUTE = "sval-pin";

/**
 * The mark on a pin's stand-in: a tab of a window its pin's page moved out of
 * while on screen there, which shows the page's last frame until the page
 * comes back (`SvalPinPages`). It carries the pin's mark too, so everything
 * that leaves a pin's page alone, SessionStore and the tab observer
 * included, leaves it alone; it is never the pin's page.
 */
const STAND_IN_ATTRIBUTE = "sval-pin-stand-in";

/**
 * @param {object} tab A Firefox tab.
 * @returns {boolean} whether `tab` is a pin's page.
 */
export function isPin(tab) {
  return tab?.hasAttribute?.(PIN_ATTRIBUTE) === true;
}

/**
 * @param {object} tab A Firefox tab.
 * @returns {string|null} the guid of the pin whose page `tab` is.
 */
export function pinGuidOf(tab) {
  return tab?.getAttribute?.(PIN_ATTRIBUTE) || null;
}

/**
 * Marks `tab` as the pin's page. A tab that was no pin's page fires
 * `TabPinned`, the event Firefox's tab model fires as a tab is pinned, which
 * the window's tab model and the extensions' `tabs.onUpdated` hear. A tab
 * marked inside its own `TabOpen` fires it once that is done, through
 * {@link announcePinned}, as Firefox pins a tab after opening it.
 *
 * @param {object} tab A Firefox tab.
 * @param {string} guid The pin's guid.
 * @param {object} [options]
 * @param {boolean} [options.opening] Whether `tab` is in its `TabOpen`.
 */
export function markPin(tab, guid, { opening = false } = {}) {
  const was = isPin(tab);
  tab.setAttribute(PIN_ATTRIBUTE, guid);
  if (!was && !opening) {
    announcePinned(tab);
  }
}

/** @param {object} tab A tab {@link markPin} marked as it opened. */
export function announcePinned(tab) {
  announce(tab, "TabPinned");
}

/**
 * Takes the mark off a pin's page that becomes a normal tab, which fires
 * `TabUnpinned`.
 *
 * @param {object} tab
 */
export function unmarkPin(tab) {
  if (!isPin(tab)) {
    return;
  }
  tab.removeAttribute(PIN_ATTRIBUTE);
  announce(tab, "TabUnpinned");
}

/**
 * @param {object} tab
 * @param {string} type
 */
function announce(tab, type) {
  tab.dispatchEvent(
    new tab.documentGlobal.CustomEvent(type, { bubbles: true })
  );
}

/**
 * @param {object} tab A Firefox tab.
 * @returns {boolean} whether `tab` is a pin's stand-in.
 */
export function isStandIn(tab) {
  return tab?.hasAttribute?.(STAND_IN_ATTRIBUTE) === true;
}

/**
 * @param {object} tab A Firefox tab.
 * @returns {boolean} whether `tab` is a pin's page, its stand-in left out.
 */
export function isPinPage(tab) {
  return isPin(tab) && !isStandIn(tab);
}

/**
 * @param {object} tab A new tab.
 * @param {string} guid The pin's guid.
 */
export function markStandIn(tab, guid) {
  tab.setAttribute(PIN_ATTRIBUTE, guid);
  tab.setAttribute(STAND_IN_ATTRIBUTE, "");
}
