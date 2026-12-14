/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * How long a quit waits for the open tabs to report their latest state.
 *
 * SessionStore hides every window, then asks each loaded tab for its form
 * text, scroll position and history before it lets the quit go on. A page
 * whose process is busy or hung answers late or never, and Gecko interrupts
 * a page's scripts only at `quit-application`, which comes after this wait.
 * Without a limit one such page keeps Sval running with no window to show
 * for it.
 *
 * A tab that misses the limit still comes back on the page it was showing:
 * asking for its state also records its history, which this process holds
 * (`CanonicalBrowsingContext::UpdateSessionStoreSessionStorage`). Its form
 * text and scroll position are as it last reported them, at most
 * `browser.sessionstore.interval` earlier.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  TabStateFlusher: "resource:///modules/sessionstore/TabStateFlusher.sys.mjs",
});

/** The longest a quit waits for its tabs, all windows together. */
export const QUIT_FLUSH_LIMIT_MS = 1000;

/** One quit's wait for its tabs. The limit runs from its construction. */
export class SvalQuitFlush {
  #asked = 0;
  #answered = 0;
  #timer;
  #limit;

  constructor() {
    this.#limit = new Promise(resolve => {
      this.#timer = lazy.setTimeout(resolve, QUIT_FLUSH_LIMIT_MS);
    });
  }

  /**
   * Asks loaded tabs for their latest state.
   *
   * @param {Array<object>} browsers The tabs' browsers.
   * @returns {Promise<void>} Resolves once every tab has answered.
   */
  async flush(browsers) {
    await Promise.all(
      browsers.map(async browser => {
        this.#asked++;
        await lazy.TabStateFlusher.flush(browser);
        this.#answered++;
      })
    );
  }

  /**
   * @param {Promise<void>} flushed Some tabs' flush.
   * @returns {Promise<void>} Resolves with the flush or at the limit,
   *   whichever is first.
   */
  async withinLimit(flushed) {
    await Promise.race([flushed, this.#limit]);
  }

  /**
   * Ends the wait and logs how many tabs missed the limit.
   *
   * @returns {number} How many did.
   */
  end() {
    lazy.clearTimeout(this.#timer);
    const missed = this.#asked - this.#answered;
    if (missed) {
      lazy.SvalLog.warn(
        `quit did not wait for the latest state of ${missed} of ${this.#asked} tabs`
      );
    }
    return missed;
  }
}
