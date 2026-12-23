/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Scrolls a page to where another device read it: one handed over from an
 * iPhone (`SvalHandoff`), or one whose tab the user comes to after reading it
 * on another device (`SvalDirectPlaces`). Says where the page is read here,
 * once it has been still for a moment, for the user's other devices.
 */

import { setTimeout, clearTimeout } from "resource://gre/modules/Timer.sys.mjs";
import {
  CONTEXT,
  findQuote,
  pageText,
} from "moz-src:///browser/components/sval/SvalMarkupAnchors.sys.mjs";

/** What a user scrolls or acts on a page with. */
const USES = ["wheel", "pointerdown", "touchstart", "keydown"];

/** How long a page holds still before where it is read is said (spec §6.1). */
const STILL_MS = 400;

/** The longest quote, as the iPhone takes it. */
const QUOTE = 80;

/**
 * Whether `el` or a box around it stays on screen as the page scrolls, as a
 * header does, which says nothing of where the page is.
 *
 * @param {Window} window
 * @param {Element} el
 * @returns {boolean}
 */
function stays(window, el) {
  for (; el; el = el.parentElement) {
    const { position } = window.getComputedStyle(el);
    if (position === "fixed" || position === "sticky") {
      return true;
    }
  }
  return false;
}

/**
 * Where `window` is read: the share of the page above the screen, and the
 * text at the top of the screen with the text around it, as the iPhone
 * reads it (`MarkupScript.reading`).
 *
 * @param {Window} window
 * @returns {{at: number, quote: ?object}}
 */
export function readingOf(window) {
  const { document } = window;
  const root = document.scrollingElement;
  const room = root ? root.scrollHeight - window.innerHeight : 0;
  const at = room > 0 ? Math.min(1, Math.max(0, window.scrollY / room)) : 0;
  if (!document.body || at === 0) {
    return { at, quote: null };
  }
  const { innerWidth, innerHeight } = window;
  for (let y = 8; y < innerHeight; y += 12) {
    for (const x of [innerWidth / 2, innerWidth / 4, 24]) {
      const caret = document.caretPositionFromPoint(x, y);
      const node = caret?.offsetNode;
      if (
        node?.nodeType !== node?.TEXT_NODE ||
        !node.data.trim() ||
        stays(window, node.parentElement)
      ) {
        continue;
      }
      const index = pageText(document.body);
      const i = index.nodes.indexOf(node);
      if (i < 0) {
        continue;
      }
      // From the start of the word under the point, to the end of its text
      // node at most, since another layout of the page may put other text
      // after it.
      let from = Math.min(caret.offset, node.data.length - 1);
      while (from > 0 && /\S/.test(node.data[from - 1])) {
        from--;
      }
      let exact = node.data.slice(from, from + QUOTE).trimEnd();
      if (exact.trim().length < 12) {
        from = 0;
        exact = node.data.slice(0, QUOTE).trimEnd();
      }
      // A word or two alone, as a link's text, is found again in the wrong
      // place.
      if (exact.trim().length < 12) {
        continue;
      }
      const line = document.createRange();
      line.setStart(node, from);
      line.setEnd(node, from + exact.length);
      const box = line.getBoundingClientRect();
      if (box.bottom <= 0 || box.top >= innerHeight) {
        continue;
      }
      const start = index.starts[i] + from;
      const end = start + exact.length;
      return {
        at,
        quote: {
          exact,
          prefix: index.text.slice(Math.max(0, start - CONTEXT), start),
          suffix: index.text.slice(end, end + CONTEXT),
        },
      };
    }
  }
  return { at, quote: null };
}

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
  #still = null;
  /** Where the page was before Sval first moved it, for Go Back. */
  #before = null;

  /**
   * Says where the page is read once it has held still, for a page the user
   * scrolled: a page's own scrolling of a box inside it says nothing.
   *
   * @param {Event} event
   */
  handleEvent(event) {
    const window = this.contentWindow;
    if (!window || this.browsingContext.parent) {
      return;
    }
    if (event.type === "pageshow") {
      window.addEventListener("scroll", this, { passive: true });
      return;
    }
    if (event.type !== "scroll" || event.target !== window.document) {
      return;
    }
    clearTimeout(this.#still);
    this.#still = setTimeout(() => {
      if (!this.contentWindow) {
        return;
      }
      const reading = readingOf(window);
      try {
        this.sendAsyncMessage("SvalHandoff:Read", {
          url: window.document.documentURI,
          ...reading,
        });
      } catch {
        // The page has gone.
      }
    }, STILL_MS);
  }

  didDestroy() {
    clearTimeout(this.#still);
    this.contentWindow?.removeEventListener("scroll", this);
  }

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
    if (!window) {
      return;
    }
    if (name === "SvalHandoff:Back") {
      if (this.#before !== null) {
        window.scrollTo({ top: this.#before, behavior: "instant" });
      }
      return;
    }
    if (name !== "SvalHandoff:Scroll") {
      return;
    }
    const { document } = window;
    this.#before ??= window.scrollY;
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
