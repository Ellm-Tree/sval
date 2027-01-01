/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The size of Sval's own text, as a percentage of its usual size, from
 * Settings › Appearance. Each browser window takes it as the text zoom of its
 * browsing context, which scales fonts and leaves boxes and icons at their
 * own size. A tab's page is a top browsing context of its own, so the
 * window's zoom doesn't reach it (`BrowsingContext::DidSet` passes it to
 * children alone). A tab showing one of the browser's own pages, such as
 * Settings or Home, takes the same zoom from `ZoomManager`, and a website
 * never does.
 *
 * Text zoom scales a `line-height` in pixels with the font and leaves a
 * `height` alone, so a box that fits one line of text multiplies its height
 * by `--sval-text-scale`.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
});

export const TEXT_SIZE_PREF = "browser.sval.textSize";
/** The sizes Settings offers, the usual one first. */
export const TEXT_SIZES = Object.freeze([100, 110, 125, 150]);

/**
 * The about: pages that keep their own size: a blank page can belong to a
 * website, and reader view has a text size of its own.
 */
const OWN_SIZE = new Set(["blank", "srcdoc", "reader"]);

/** @returns {number} the chosen size, where 1 is the usual one. */
function scale() {
  const size = Services.prefs.getIntPref(TEXT_SIZE_PREF, TEXT_SIZES[0]);
  return Math.min(Math.max(size, TEXT_SIZES[0]), TEXT_SIZES.at(-1)) / 100;
}

/** @param {Window} win A browser window. */
function apply(win) {
  win.browsingContext.textZoom = scale();
  win.document.documentElement.style.setProperty(
    "--sval-text-scale",
    String(scale())
  );
}

export const SvalTextSize = {
  /**
   * The text zoom of the page `browser` shows.
   *
   * @param {Element} browser A `<browser>`.
   * @returns {number} the chosen size on one of the browser's own pages, and
   *   1 on any other.
   */
  ofPage(browser) {
    const uri = browser.documentURI ?? browser.currentURI;
    if (!uri?.schemeIs("about")) {
      return 1;
    }
    return OWN_SIZE.has(uri.filePath.toLowerCase()) ? 1 : scale();
  },

  /**
   * Gives `win` the chosen size, and follows the setting until it closes.
   *
   * @param {Window} win A browser window, before its first layout.
   */
  mount(win) {
    const follow = () => {
      apply(win);
      for (const browser of lazy.SvalTabBrowser.of(win)?.browsers ?? []) {
        // A tab not loaded yet has no browsing context, and takes its size
        // as it loads.
        if (browser.browsingContext) {
          browser.textZoom = this.ofPage(browser);
        }
      }
    };
    apply(win);
    Services.prefs.addObserver(TEXT_SIZE_PREF, follow);
    win.addEventListener(
      "unload",
      () => Services.prefs.removeObserver(TEXT_SIZE_PREF, follow),
      { once: true }
    );
  },
};
