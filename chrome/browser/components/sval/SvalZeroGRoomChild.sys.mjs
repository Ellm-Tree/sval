/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The room above a page in Zero-G, from inside the page (`SvalZeroGRoom`):
 * asks for the room when the person scrolls up past the page's top, and
 * while the page has it, gives it back on the first scroll down, which
 * scrolls nothing itself.
 *
 * The scroll up is read after the page's own listeners, in the system
 * group, and only one the page left alone is taken: a page that answers the
 * wheel or a key itself, such as a map, keeps it. A scroll up inside an
 * element that can still scroll up is that element's. Only the room's
 * holder listens to stop a scroll down, and only while it has the room: a
 * wheel listener that can stop the scroll makes the compositor wait for the
 * page before it scrolls.
 *
 * The page's canvas colour goes with the ask, which the band above the page
 * wears where Gecko can't draw the page's top edge (`SvalZeroGRoom`):
 * `nsIDOMWindowUtils.canvasBackgroundColor`, the colour Gecko paints the
 * page's canvas in (`PresShell::ComputeCanvasBackground`).
 */

/** The keys that scroll a page up, and down, with no modifier held. */
const UP_KEYS = new Set(["ArrowUp", "PageUp", "Home"]);
const DOWN_KEYS = new Set(["ArrowDown", "PageDown", "End", " "]);

/** Asks no more often than this while a scroll up goes on at the top. */
const ASK_GAP_MS = 400;

/** Listens in the top frame of a web page. */
export class SvalZeroGRoomChild extends JSWindowActorChild {
  /** Whether the page has the room above it. */
  #roomy = false;

  #askedAt = -Infinity;

  /** Stops the listeners that give the room back. */
  #release = null;

  receiveMessage({ name, data }) {
    if (name === "SvalZeroGRoom:Roomy") {
      this.#setRoomy(!!data);
    }
  }

  didDestroy() {
    this.#setRoomy(false);
  }

  /** @param {Event} event */
  handleEvent(event) {
    if (!event.isTrusted || event.defaultPrevented || this.#roomy) {
      return;
    }
    const up =
      event.type === "wheel"
        ? event.deltaY < 0
        : UP_KEYS.has(event.key) && !held(event) && !typing(event);
    if (!up || !this.#atTop(event.target)) {
      return;
    }
    const now = ChromeUtils.now();
    if (now - this.#askedAt < ASK_GAP_MS) {
      return;
    }
    this.#askedAt = now;
    this.sendAsyncMessage("SvalZeroGRoom:Ask", {
      background: this.contentWindow.windowUtils.canvasBackgroundColor,
    });
  }

  /**
   * Whether nothing under `target`, the page included, can scroll further
   * up.
   *
   * @param {EventTarget} target
   * @returns {boolean}
   */
  #atTop(target) {
    const win = this.contentWindow;
    if (!win || win.scrollY > 0) {
      return false;
    }
    for (let el = target; el?.nodeType === 1; el = el.parentElement) {
      if (el.scrollTop > 0) {
        return false;
      }
    }
    return true;
  }

  /** @param {boolean} roomy */
  #setRoomy(roomy) {
    if (roomy === this.#roomy) {
      return;
    }
    this.#roomy = roomy;
    this.#release?.abort();
    this.#release = null;
    const win = this.contentWindow;
    if (!roomy || !win) {
      return;
    }
    this.#release = new win.AbortController();
    const giveBack = event => {
      if (!event.isTrusted) {
        return;
      }
      const down =
        event.type === "wheel"
          ? event.deltaY > 0
          : DOWN_KEYS.has(event.key) && !held(event) && !typing(event);
      if (down) {
        event.preventDefault();
        this.sendAsyncMessage("SvalZeroGRoom:GiveBack");
      }
    };
    const options = {
      capture: true,
      passive: false,
      signal: this.#release.signal,
    };
    win.addEventListener("wheel", giveBack, options);
    win.addEventListener("keydown", giveBack, options);
  }
}

/**
 * @param {KeyboardEvent} event
 * @returns {boolean} Whether a modifier is held, which makes the key
 *   something other than a scroll.
 */
function held(event) {
  return event.altKey || event.ctrlKey || event.metaKey;
}

/**
 * @param {KeyboardEvent} event
 * @returns {boolean} Whether the key goes to a field the person types in.
 */
function typing(event) {
  const el = event.composedTarget ?? event.target;
  return (
    !!el?.isContentEditable ||
    !!el?.closest?.("input, textarea, select, [contenteditable]")
  );
}
