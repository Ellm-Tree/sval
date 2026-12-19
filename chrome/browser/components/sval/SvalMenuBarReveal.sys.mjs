/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The hidden menu bar shown over the page while the pointer rests at the
 * window's top edge, in Zero-G on Windows and Linux, and hidden again once
 * the pointer has left it.
 *
 * Firefox's `AutoHideMenubar` hides the bar and shows it for Alt or an open
 * menu, by `inactive` on `#toolbar-menubar`. The pointer shows and hides it
 * through the same object, so the bar has one state whichever way it came.
 * The page fills its own process, so chrome hears the pointer through a strip
 * along the edge, as the hidden panel does (`SvalPanelReveal`), and
 * `MousePosTracker` follows it once the bar is in.
 */

import {
  HIDE_DELAY_MS,
  HIDE_MARGIN_PX,
  REVEAL_DELAY_MS,
} from "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs";

/** The strip along the window's top, which Zero-G alone shows. */
export const MENU_BAR_EDGE_ID = "sval-menu-bar-edge";

const HTML_NS = "http://www.w3.org/1999/xhtml";

export const SvalMenuBarReveal = {
  /**
   * Gives a window that draws its own menu bar its strip.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    const bar = win.document.getElementById("toolbar-menubar");
    if (bar && !Services.appinfo.nativeMenubar) {
      new MenuBarReveal(win, bar);
    }
  },
};

/** One window's strip, and its menu bar while the pointer has it in. */
class MenuBarReveal {
  /**
   * @param {Window} win
   * @param {Element} bar `#toolbar-menubar`.
   */
  constructor(win, bar) {
    this.win = win;
    this.bar = bar;
    this.revealTimer = null;
    this.hideTimer = null;
    /** Whether the pointer is over the bar, or within the margin. */
    this.inside = false;

    const edge = win.document.createElementNS(HTML_NS, "div");
    edge.id = MENU_BAR_EDGE_ID;
    // A target for the pointer alone: Alt is the keyboard's way to the bar.
    edge.setAttribute("aria-hidden", "true");
    win.document.getElementById("browser").append(edge);
    edge.addEventListener("mouseenter", () => this.revealSoon());
    edge.addEventListener("mouseleave", () => this.cancelReveal());
    // A press on the strip moves the window.
    edge.addEventListener("mousedown", () => this.cancelReveal());

    this.tracker = {
      getMouseTargetRect: () => {
        const { left, right, top, bottom } = bar.getBoundingClientRect();
        return { left, right, top, bottom: bottom + HIDE_MARGIN_PX };
      },
      onMouseEnter: () => {
        this.inside = true;
        win.clearTimeout(this.hideTimer);
        this.hideTimer = null;
      },
      onMouseLeave: () => {
        this.inside = false;
        this.hideSoon();
      },
    };

    // Past the bar, so `AutoHideMenubar` has heard it first and set about
    // hiding the bar, which stays while the pointer is on it.
    bar.parentNode.addEventListener("DOMMenuBarInactive", () => {
      if (this.inside) {
        win.AutoHideMenubar._setActive();
      } else {
        this.stopFollowing();
      }
    });
    win.addEventListener(
      "unload",
      () => {
        this.cancelReveal();
        this.stopFollowing();
      },
      { once: true }
    );
  }

  revealSoon() {
    this.cancelReveal();
    this.revealTimer = this.win.setTimeout(() => {
      this.revealTimer = null;
      this.win.AutoHideMenubar._setActive();
      // Called at once with the pointer's last place, which is on the strip.
      this.win.MousePosTracker.addListener(this.tracker);
    }, REVEAL_DELAY_MS);
  }

  cancelReveal() {
    this.win.clearTimeout(this.revealTimer);
    this.revealTimer = null;
  }

  hideSoon() {
    this.win.clearTimeout(this.hideTimer);
    this.hideTimer = this.win.setTimeout(() => {
      this.hideTimer = null;
      // An open menu holds the bar, and hides it as it closes.
      if (this.bar.querySelector("#main-menubar > menu[open]")) {
        return;
      }
      this.stopFollowing();
      this.win.AutoHideMenubar._setInactiveAsync();
    }, HIDE_DELAY_MS);
  }

  stopFollowing() {
    this.win.clearTimeout(this.hideTimer);
    this.hideTimer = null;
    this.inside = false;
    this.win.MousePosTracker?.removeListener(this.tracker);
  }
}
