/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A page's popup: the window a page opens with `window.open` and window
 * features, such as a sign-in, which stays Firefox's own popup so the page
 * keeps its opener. Gecko gives it no toolbar and a location bar
 * (`CHROME_MINIMAL_POPUP`, `nsWindowWatcher::CalculateChromeFlagsForContent`),
 * where an extension's popup (`windows.create`) has neither.
 *
 * Its one row holds the window buttons and the page's address as the Quick
 * Peek's bar shows it (`SvalPageAddress`): read only, with the shield that
 * opens the protection panel for the page. The extensions button follows it
 * without the pinned buttons, so a password manager opens over a sign-in
 * (`SvalExtensionWorkspaces.leavesOutPins`). The address field stays in the
 * window, hidden (`sval-panel.css`), and Open Location, which would show it,
 * is off.
 */

import { PageAddress } from "moz-src:///browser/components/sval/SvalPageAddress.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  BrowserUIUtils: "resource:///modules/BrowserUIUtils.sys.mjs",
  SvalLoadLine: "moz-src:///browser/components/sval/SvalLoadLine.sys.mjs",
});

/** The address in a page's popup's row. */
export const POPUP_ADDRESS_ID = "sval-popup-address";

/** The loading line along the foot of a page's popup's row. */
export const POPUP_LOAD_LINE_ID = "sval-popup-load-line";

/** window -> its address. */
const addresses = new WeakMap();

/**
 * Whether `win` is a page's popup. Read from the window's chrome flags,
 * which hold before `chromehidden` is written from them
 * (`AppWindow::ApplyChromeFlags`).
 *
 * @param {Window} win
 * @returns {boolean}
 */
export function isPagePopup(win) {
  return !win.toolbar.visible && win.locationbar.visible;
}

/** @param {Window} win */
function draw(win) {
  const uri = Services.io.createExposableURI(
    lazy.SvalTabBrowser.of(win).currentURI
  );
  // An initial page its opener can write into shows its address, so a page
  // drawn by the opener never stands under an empty address. The address
  // field draws it the same way (`UrlbarInput.setURI`).
  const blank =
    win.isInitialPage(uri) &&
    lazy.BrowserUIUtils.checkEmptyPageOrigin(
      lazy.SvalTabBrowser.of(win).selectedBrowser,
      uri
    );
  addresses.get(win)?.update(blank ? null : uri);
}

export const SvalPagePopup = {
  /**
   * `browser-window-before-initial-xul-layout`: the address in the row, and
   * Open Location off.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    if (!isPagePopup(win)) {
      return;
    }
    const doc = win.document;
    const address = new PageAddress(
      win,
      () => lazy.SvalTabBrowser.of(win).selectedBrowser
    );
    address.element.id = POPUP_ADDRESS_ID;
    // Before the extensions button, which the window's buttons follow on
    // Windows and Linux.
    doc.getElementById("nav-bar-customization-target").before(address.element);
    addresses.set(win, address);
    const line = lazy.SvalLoadLine.create(doc);
    line.id = POPUP_LOAD_LINE_ID;
    doc.getElementById("nav-bar").append(line);
    // Its key, ⌘L or Ctrl+L, Alt+D, and its menu item all run the command.
    doc.getElementById("Browser:OpenLocation").setAttribute("disabled", "true");
  },

  /**
   * After the window's delayed startup, once the protection button the
   * shield reads is in: draws the address, and again each time the page
   * moves or its protection state changes, and the page's load as a line.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    if (!addresses.has(win)) {
      return;
    }
    const redraw = browser => {
      if (browser === lazy.SvalTabBrowser.of(win).selectedBrowser) {
        draw(win);
      }
    };
    lazy.SvalTabBrowser.of(win).addTabsProgressListener({
      onLocationChange: redraw,
      onSecurityChange: redraw,
      onContentBlockingEvent: redraw,
    });
    draw(win);
    lazy.SvalLoadLine.follow(
      win,
      win.document.getElementById(POPUP_LOAD_LINE_ID),
      () => lazy.SvalTabBrowser.of(win).selectedTab
    );
  },
};
