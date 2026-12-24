/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The page area in its page's own color. A page lays itself out in its own
 * process, so as the window grows the area reaches its new size first, and
 * what the page has yet to cover shows the area's background.
 *
 * The page is asked for its color (`SvalPageCanvasChild`) when it loads and
 * when its tab is shown, so the color is there before a resize starts, and
 * again as the window resizes, since scrolling can change what the page shows
 * along its edge.
 */

import {
  defaultCanvas,
  pageActor,
  pageColor,
} from "moz-src:///browser/components/sval/SvalSlide.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
});

/** The browsers whose page has yet to answer, each asked once at a time. */
const asking = new WeakSet();

/**
 * Asks a page for its color and gives it to the page's browser.
 *
 * @param {Element} browser
 */
async function color(browser) {
  const actor = pageActor(browser);
  if (!actor || asking.has(browser)) {
    return;
  }
  asking.add(browser);
  try {
    const answer = await actor.sendQuery("SvalPageCanvas:Canvas");
    if (answer) {
      browser.style.backgroundColor =
        pageColor(answer.color) ?? defaultCanvas(!!answer.light);
    }
  } catch {
    // The page went away, and the one that replaces it is asked as it loads.
  } finally {
    asking.delete(browser);
  }
}

export const SvalPageBackground = {
  /**
   * Keeps the page areas of a window in their pages' colors.
   *
   * @param {Window} win A browser window with tabs.
   */
  startWindow(win) {
    const colorShown = () => {
      for (const browser of win.document.querySelectorAll(
        "#tabbrowser-tabpanels > :is(.deck-selected, .split-view-panel-active) browser[type=content]"
      )) {
        color(browser);
      }
    };
    lazy.SvalTabBrowser.of(win).addTabsProgressListener({
      onStateChange(browser, webProgress, _request, flags) {
        const { STATE_STOP, STATE_IS_WINDOW } = Ci.nsIWebProgressListener;
        if (
          webProgress.isTopLevel &&
          flags & STATE_STOP &&
          flags & STATE_IS_WINDOW
        ) {
          color(browser);
        }
      },
    });
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabSelect",
      colorShown
    );
    win.addEventListener("resize", colorShown);
  },
};
