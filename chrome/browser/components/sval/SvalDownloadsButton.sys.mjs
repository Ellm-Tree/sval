/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The header's Downloads button (`SvalToolbar` builds it): it opens the
 * Downloads panel (`SvalDownloadsPanel`), draws a ring for the progress of
 * the downloads under way, and a dot when a download wants the user's
 * attention or a site's download waits for the user's answer
 * (`SvalAutoDownloads`).
 *
 * What it shows is its window's indicator data
 * (`DownloadsCommon.getIndicatorData`), which follows only the downloads
 * of the Workspace the window shows (`SvalDownloadWorkspaces`), so an
 * agent's download never draws attention in a user's window. The button
 * is that data's view: the data sets `hasDownloads`, `percentComplete` and
 * `attention` on it as they change.
 *
 * A Peek shows the button only while it has downloads of its own.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  DownloadsCommon:
    "moz-src:///browser/components/downloads/DownloadsCommon.sys.mjs",
  isPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalToolbar: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
});

export const DOWNLOADS_BUTTON_ID = "sval-downloads-button";

/** @type {WeakMap<Window, ButtonView>} */
const views = new WeakMap();

/**
 * One window's button, as its indicator data's view.
 */
class ButtonView {
  /** Whether the window's Workspace has downloads to list. */
  #hasDownloads = false;

  /** Whether the panel asked for the button while it had none. */
  #revealed = false;

  /** What the window's indicator data last said wants attention. */
  #attention = "";

  /** Whether a site's download waits for the user's answer. */
  #stopped = false;

  /** @param {Window} win */
  constructor(win) {
    this.win = win;
    this.data = lazy.DownloadsCommon.getIndicatorData(win);
    this.data.addView(this);
    win.addEventListener("unload", () => this.data.removeView(this), {
      once: true,
    });
  }

  /** @returns {?Element} */
  get button() {
    return this.win.document.getElementById(DOWNLOADS_BUTTON_ID);
  }

  set hasDownloads(value) {
    this.#hasDownloads = !!value;
    this.drawShown();
  }

  /**
   * @param {number} value From 0 to 100, or -1 while nothing is under way
   *   or its size is unknown.
   */
  set percentComplete(value) {
    const button = this.button;
    if (!button) {
      return;
    }
    if (value >= 0) {
      button.setAttribute("progress", "");
      // A ring a sliver long still says a download is under way.
      button.style.setProperty(
        "--sval-dl-progress",
        `${Math.max(10, Math.min(100, value))}%`
      );
    } else {
      button.removeAttribute("progress");
      button.style.removeProperty("--sval-dl-progress");
    }
  }

  /** @param {string} value One of `DownloadsCommon.ATTENTION_*`. */
  set attention(value) {
    this.#attention = value;
    this.drawAttention();
  }

  /** @param {boolean} value */
  set stopped(value) {
    this.#stopped = value;
    this.drawShown();
    this.drawAttention();
  }

  /**
   * Shows the dot while a download wants a look, and while a site's
   * download waits for an answer, which opening the panel doesn't give.
   */
  drawAttention() {
    const button = this.button;
    if (!button) {
      return;
    }
    const value = this.#stopped
      ? lazy.DownloadsCommon.ATTENTION_WARNING
      : this.#attention;
    if (value) {
      button.setAttribute("attention", value);
    } else {
      button.removeAttribute("attention");
    }
  }

  /** Shows the button, but in a Peek with no downloads of its own. */
  drawShown() {
    const button = this.button;
    if (button) {
      button.hidden =
        lazy.isPeek(this.win) &&
        !this.#hasDownloads &&
        !this.#stopped &&
        !this.#revealed;
    }
  }

  /**
   * Shows the button for the panel to open from, until the panel closes.
   *
   * @param {boolean} revealed
   */
  reveal(revealed) {
    this.#revealed = revealed;
    this.drawShown();
  }
}

/**
 * @param {Window} win
 * @returns {?ButtonView}
 */
function viewOf(win) {
  return views.get(win) ?? null;
}

export const SvalDownloadsButton = {
  DOWNLOADS_BUTTON_ID,

  /**
   * After the window's delayed startup, once the header holds the button:
   * shows the window's downloads on it from then on.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    if (!views.has(win)) {
      views.set(win, new ButtonView(win));
    }
  },

  /**
   * Where the Downloads panel opens from: the button, or » or the site
   * menu while the button has left the row for them (`SvalToolbar`).
   *
   * @param {Window} win
   * @returns {{anchor: Element, button: ?Element}|null} `button` is the
   *   Downloads button when the panel opens from it, which shows it open.
   */
  anchorOf(win) {
    const button = win.document.getElementById(DOWNLOADS_BUTTON_ID);
    if (!button) {
      return null;
    }
    viewOf(win)?.reveal(true);
    const anchor = lazy.SvalToolbar.anchorFor(win, DOWNLOADS_BUTTON_ID);
    if (!anchor || anchor === button) {
      if (button.checkVisibility()) {
        return { anchor: button, button };
      }
      viewOf(win)?.reveal(false);
      return null;
    }
    return { anchor: anchor.icon ?? anchor, button: null };
  },

  /**
   * Shows on the button whether a site's download waits for the user's
   * answer in `win`.
   *
   * @param {Window} win
   * @param {boolean} waiting
   */
  stoppedChanged(win, waiting) {
    const view = viewOf(win);
    if (view) {
      view.stopped = waiting;
    }
  },

  /**
   * The panel closed: a Peek's button goes back to showing only while the
   * Peek has downloads.
   *
   * @param {Window} win
   */
  released(win) {
    viewOf(win)?.reveal(false);
  },

  /**
   * Says on the button that a download started or finished, for one that
   * leaves the panel closed (`DownloadsDataCtor._notifyDownloadEvent`). The
   * button moves for a moment, unless the user asks for less motion.
   *
   * @param {Window} win
   * @param {string} type "start", "finish" or "error".
   */
  notify(win, type) {
    const button = win.document.getElementById(DOWNLOADS_BUTTON_ID);
    if (
      !button?.checkVisibility() ||
      !["start", "finish"].includes(type) ||
      win.matchMedia("(prefers-reduced-motion)").matches
    ) {
      return;
    }
    // Set again on a later frame, so a second one restarts the movement.
    button.removeAttribute("notification");
    win.requestAnimationFrame(() => {
      button.setAttribute("notification", type);
      button.addEventListener(
        "animationend",
        () => button.removeAttribute("notification"),
        { once: true }
      );
    });
  },
};
