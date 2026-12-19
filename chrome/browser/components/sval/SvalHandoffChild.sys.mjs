/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Scrolls a page handed over from an iPhone to the place it was read at there
 * (`SvalHandoff`).
 */

import { findQuote } from "moz-src:///browser/components/sval/SvalMarkupAnchors.sys.mjs";

/** What a user scrolls or acts on a page with. */
const USES = ["wheel", "pointerdown", "touchstart", "keydown"];

/**
 * Brings the text that was at the top of the iPhone's screen to the top of
 * the page's viewport. The two lay a page out differently, so the share of
 * the page scrolled past stands in only where the page doesn't show the text.
 *
 * @param {Window} window
 * @param {{at: number, selectors: ?object[]}} place From `parseHandoff`.
 */
function scrollToPlace(window, { at, selectors }) {
  const { document } = window;
  const range = at > 0 ? findQuote(document, selectors) : null;
  const shows = () => {
    const { width, height } = range.getBoundingClientRect();
    return width > 0 && height > 0;
  };
  if (range && shows()) {
    // The element first, which scrolls every box around the text, then on to
    // the line inside it.
    const element = range.startContainer.parentElement;
    element.scrollIntoView({ block: "start", behavior: "instant" });
    const within =
      range.getBoundingClientRect().top - element.getBoundingClientRect().top;
    window.scrollBy({ top: within, behavior: "instant" });
    return;
  }
  const root = document.scrollingElement;
  if (root) {
    const room = root.scrollHeight - window.innerHeight;
    window.scrollTo({ top: room * at, behavior: "instant" });
  }
}

/** Takes the place to scroll to from `SvalHandoff`. */
export class SvalHandoffChild extends JSWindowActorChild {
  /**
   * Scrolls once the document is parsed, and again once its images and styles
   * have loaded, which move the text, unless the user has used the page
   * since.
   *
   * @param {object} message
   */
  receiveMessage(message) {
    const { name, data } = message;
    const window = this.contentWindow;
    if (name !== "SvalHandoff:Scroll" || !window) {
      return;
    }
    const { document } = window;
    const scroll = () => scrollToPlace(window, data);
    if (document.readyState === "complete") {
      scroll();
      return;
    }
    let used = false;
    const use = event => {
      used ||= event.isTrusted;
    };
    for (const type of USES) {
      window.addEventListener(type, use, { capture: true, passive: true });
    }
    if (document.readyState === "loading") {
      document.addEventListener("DOMContentLoaded", () => !used && scroll(), {
        once: true,
      });
    } else {
      scroll();
    }
    window.addEventListener(
      "load",
      () => {
        for (const type of USES) {
          window.removeEventListener(type, use, { capture: true });
        }
        if (!used) {
          scroll();
        }
      },
      { once: true }
    );
  }
}
