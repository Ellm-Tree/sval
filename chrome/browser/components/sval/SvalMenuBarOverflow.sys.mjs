/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The menu bar's », on Windows and Linux: a menu at the end of the bar that
 * holds the menus a narrow window has no room for, as the toolbar's » holds
 * its controls. macOS draws the bar itself and folds nothing.
 *
 * The menus themselves move into », the last first, and back as the window
 * widens, so whatever fills or finds a menu by its id goes on doing so.
 * Nothing moves while a menu is open.
 */

import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

/** The menu » is, hidden while every menu fits. */
export const MENU_BAR_OVERFLOW_ID = "sval-menu-bar-overflow";

/** The keys that open a menu inside », as Alt and its letter do in the bar. */
const KEYS_ID = "sval-menu-bar-overflow-keys";

export const SvalMenuBarOverflow = {
  /**
   * Gives a window that draws its own menu bar its ».
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    const bar = win.document.getElementById("main-menubar");
    if (bar && !Services.appinfo.nativeMenubar) {
      new MenuBarOverflow(win, bar);
    }
  },
};

/** One window's ». */
class MenuBarOverflow {
  /**
   * @param {Window} win
   * @param {Element} bar `#main-menubar`.
   */
  constructor(win, bar) {
    const doc = win.document;
    this.win = win;
    this.bar = bar;
    this.row = doc.getElementById("toolbar-menubar");
    this.menus = [...bar.children].filter(el => el.localName === "menu");
    /** Each menu's width in the bar, kept for while it is in ». */
    this.widths = new Map();
    /** Whether a menu's name changed since the widths were measured. */
    this.renamed = false;

    this.more = doc.createXULElement("menu");
    this.more.id = MENU_BAR_OVERFLOW_ID;
    const label = () =>
      this.more.setAttribute("label", text("menubar-more-menus"));
    label();
    onLanguageChange(win, label);
    this.popup = doc.createXULElement("menupopup");
    this.popup.setAttribute("sval-menu", "");
    this.more.append(this.popup);
    this.more.hidden = true;
    bar.append(this.more);

    const fit = () => this.fit();
    // Moving a menu can change the row's own size, which a `ResizeObserver`
    // reports as an error in the turn it is told of one, so the menus move
    // on the next frame.
    let frame = 0;
    new win.ResizeObserver(() => {
      frame ||= win.requestAnimationFrame(() => {
        frame = 0;
        this.fit();
      });
    }).observe(this.row);
    this.row.addEventListener("toolbarvisibilitychange", fit);
    // The last of the bar's menus to close, after which a fit that found one
    // open can run.
    this.row.addEventListener("DOMMenuBarInactive", fit);
    // A menu's name in another language has another width, whether Sval
    // or Fluent words it, and Fluent does so some time after the language
    // changes.
    const names = new win.MutationObserver(() => {
      this.renamed = true;
      this.fitOnceLaidOut();
    });
    for (const menu of this.menus) {
      names.observe(menu, { attributeFilter: ["label"] });
    }
    // Some menus get their names and letters from Fluent.
    doc.l10n.ready.then(() => {
      if (!win.closed) {
        this.fit();
        this.setKeys();
      }
    });
  }

  /** Moves the menus that don't fit into », and back those that do. */
  fit() {
    // Full screen collapses the row, which leaves it no width to fit.
    if (
      this.bar.querySelector(":scope > menu[open]") ||
      this.win.getComputedStyle(this.row).visibility === "collapse"
    ) {
      return;
    }
    if (this.renamed) {
      // A menu in » has no width of its own to measure, so every menu goes
      // back in the bar and is measured there.
      this.renamed = false;
      this.widths.clear();
      for (const menu of this.menus) {
        if (menu.parentNode === this.popup) {
          this.bar.insertBefore(menu, this.more);
        }
      }
      this.more.hidden = true;
      this.setKeys();
      this.fitOnceLaidOut();
      return;
    }
    const room = this.room();
    if (room <= 0) {
      return;
    }
    const width = el => this.win.windowUtils.getBoundsWithoutFlushing(el).width;
    for (const menu of this.menus) {
      const now = menu.parentNode === this.bar ? width(menu) : 0;
      if (now) {
        this.widths.set(menu, now);
      }
    }
    const widthOf = menu => (menu.hidden ? 0 : (this.widths.get(menu) ?? 0));
    let left = room - this.menus.reduce((sum, menu) => sum + widthOf(menu), 0);
    let kept = this.menus.length;
    if (left < 0) {
      left -= width(this.more) || this.moreWidth();
      while (kept > 0 && left < 0) {
        left += widthOf(this.menus[--kept]);
      }
    }
    if (kept === this.menus.length - this.popup.childElementCount) {
      return;
    }
    for (const menu of this.menus.slice(0, kept)) {
      if (menu.parentNode === this.popup) {
        this.bar.insertBefore(menu, this.more);
      }
    }
    for (const menu of this.menus.slice(kept).reverse()) {
      if (menu.parentNode === this.bar) {
        this.popup.prepend(menu);
      }
    }
    this.more.hidden = kept === this.menus.length;
    this.setKeys();
  }

  /** Fits the menus once the window's layout holds what has changed. */
  fitOnceLaidOut() {
    let laidOut;
    try {
      laidOut = this.win.promiseDocumentFlushed(() => {});
    } catch {
      // The window has no layout yet (`promiseDocumentFlushed`), and no menu
      // is in » before the row's first size fits them.
      return;
    }
    laidOut.then(() => {
      if (!this.win.closed) {
        this.fit();
      }
    });
  }

  /**
   * @returns {number} The width the menus may take: the row's, less the
   *   window's buttons and whatever else shows in it.
   */
  room() {
    const { getBoundsWithoutFlushing } = this.win.windowUtils;
    const boundsOf = el =>
      getBoundsWithoutFlushing.call(this.win.windowUtils, el);
    const items = this.bar.parentNode;
    let room = boundsOf(this.row).width;
    for (const el of this.row.children) {
      if (el !== items && el.localName !== "spacer") {
        room -= boundsOf(el).width;
      }
    }
    return room;
  }

  /** @returns {number} What » takes, measured the first time it is needed. */
  moreWidth() {
    this.more.hidden = false;
    return this.more.getBoundingClientRect().width;
  }

  /**
   * Gives each menu in » the key its letter is in the bar. Gecko looks for a
   * menu's letter only among the bar's own menus.
   */
  setKeys() {
    const doc = this.win.document;
    doc.getElementById(KEYS_ID)?.remove();
    const menus = [...this.popup.children];
    if (!menus.length) {
      return;
    }
    const keys = doc.createXULElement("keyset");
    keys.id = KEYS_ID;
    for (const menu of menus) {
      const letter = menu.getAttribute("accesskey");
      if (letter) {
        const key = doc.createXULElement("key");
        key.setAttribute("modifiers", "alt");
        key.setAttribute("key", letter);
        key.addEventListener("command", () => this.open(menu));
        keys.append(key);
      }
    }
    doc.getElementById("mainKeyset").after(keys);
  }

  /**
   * Opens » with one of its menus open in it.
   *
   * @param {Element} menu
   */
  open(menu) {
    this.popup.addEventListener(
      "popupshown",
      () => {
        if (menu.parentNode === this.popup) {
          menu.openMenu(true);
        }
      },
      { once: true }
    );
    this.more.openMenu(true);
  }
}
