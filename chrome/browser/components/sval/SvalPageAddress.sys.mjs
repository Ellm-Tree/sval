/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A page's address as text with no field around it, as the Quick Peek's bar
 * (`SvalQuickPeek`) and a page's popup (`SvalPagePopup`) show it: a shield,
 * then the host in bold and the rest of the address dimmed. Neither offers a
 * way to enter another address (Quick Peek spec §5).
 *
 * The shield draws the page's protection state from `SvalProtectionButton`'s
 * `stateOf`, as the address bar's button does, and opens that button's panel
 * for the page.
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/common.ftl");

const lazy = {};
// Named exports, read once an address draws its shield.
ChromeUtils.defineLazyGetter(lazy, "protection", () =>
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
  )
);

const PAGE_ADDRESS_CSS = "chrome://browser/content/sval/sval-page-address.css";

/** The windows `sval-page-address.css` is loaded in, which a window takes once. */
const styled = new WeakSet();

/**
 * The page's address as the bar shows it: its host, then the rest, unescaped
 * for reading, as the address bar unescapes it.
 *
 * @param {nsIURI} uri
 * @returns {{host: string, rest: string}}
 */
export function addressOf(uri) {
  const forReading = part => Services.textToSubURI.unEscapeURIForUI(part);
  if (uri.schemeIs("http") || uri.schemeIs("https")) {
    const path = uri.pathQueryRef === "/" ? "" : uri.pathQueryRef;
    return { host: uri.displayHostPort, rest: forReading(path) };
  }
  return { host: "", rest: forReading(uri.displaySpec) };
}

/** One page's address and shield, in a bar of its window. */
export class PageAddress {
  /**
   * @param {Window} win
   * @param {function(): Element} browserOf The page's browser, which can
   *   change while the address shows.
   */
  constructor(win, browserOf) {
    this.win = win;
    this.browserOf = browserOf;
    if (!styled.has(win)) {
      styled.add(win);
      win.windowUtils.loadSheetUsingURIString(
        PAGE_ADDRESS_CSS,
        win.windowUtils.AUTHOR_SHEET
      );
    }
    const doc = win.document;
    this.shield = htmlElement(
      doc,
      "button",
      {
        type: "button",
        className: "sval-page-shield",
        attrs: { "aria-haspopup": "dialog" },
      },
      htmlElement(doc, "span", {
        className: "sval-prot-glyph",
        attrs: { "aria-hidden": "true" },
      })
    );
    const label = () => {
      this.shield.title = text("page-address-privacy");
      this.shield.setAttribute("aria-label", text("page-address-privacy"));
    };
    label();
    // The address is its own owner: a window opens and closes many.
    onLanguageChange(this, label);
    this.shield.addEventListener("click", event => {
      lazy.protection.SvalProtectionButton.forWindow(win)?.open({
        focus: event.inputSource === win.MouseEvent.MOZ_SOURCE_KEYBOARD,
        browser: this.browserOf(),
        anchor: this.shield,
      });
    });
    this.host = htmlElement(doc, "bdi", { dir: "ltr" });
    this.rest = htmlElement(doc, "span", { className: "sval-page-rest" });
    this.url = htmlElement(
      doc,
      "span",
      { className: "sval-page-url" },
      htmlElement(doc, "span", { className: "sval-page-host" }, this.host),
      this.rest
    );
    this.element = htmlElement(
      doc,
      "div",
      { className: "sval-page-address" },
      this.shield,
      this.url
    );
  }

  /**
   * Draws the address and the shield.
   *
   * @param {nsIURI|null} uri The address to show, or null for none.
   */
  update(uri) {
    const { host, rest } = uri ? addressOf(uri) : { host: "", rest: "" };
    this.host.textContent = host;
    this.rest.textContent = rest;
    this.url.title = host + rest;

    const { stateOf, shieldOf } = lazy.protection;
    const state = stateOf(this.win, this.browserOf());
    this.shield.hidden = !state;
    if (state) {
      this.shield.firstElementChild.dataset.icon = shieldOf(state);
      this.shield.dataset.look = state.look;
      this.shield.dataset.tone = state.connection.tone ?? "";
    }
  }
}
