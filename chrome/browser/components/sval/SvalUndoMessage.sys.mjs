/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Undo message every timed Undo in Sval shows: the Workspace panel's
 * (`SvalPanelUndo`), the element picker's (`SvalElementPickerChild`), and
 * one tab's, over its page ({@link showOverPage}). Each caller decides what
 * Undo does and where the message sits. This module gives
 * them the same parts, the same countdown and the same undo key, so the
 * message looks and behaves the same wherever it shows.
 *
 * `sval-undo-message.css` draws the parts, in colours it takes from the ink
 * and action colour a host's sheet sets.
 *
 * The message's parts are:
 * - `.sval-undo` holding, in order, the icon of the feature that speaks,
 *   when it has one, the text, the Undo button with the undo
 *   key beside its label, and the dismiss button with the countdown ring
 *   around it.
 */

import { clearTimeout, setTimeout } from "resource://gre/modules/Timer.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
  htmlElement: "moz-src:///browser/components/sval/SvalDom.sys.mjs",
});

const text = textFrom("sval/window.ftl");

const SVG_NS = "http://www.w3.org/2000/svg";

/** How long the message stays, while neither the pointer nor focus is on it. */
export const UNDO_MESSAGE_MS = 8000;

/**
 * Whether `event` is the platform's undo key: Z with the accel key alone, as
 * Gecko's editor reads it (`ShortcutKeyDefinitions`' `cmd_undo`).
 *
 * @param {KeyboardEvent} event
 * @returns {boolean}
 */
export function isUndoKey(event) {
  return (
    event.key.toLowerCase() === "z" &&
    event.getModifierState("Accel") &&
    !event.shiftKey &&
    !event.altKey
  );
}

/**
 * Whether the element with focus in `doc` is one a person types in, which
 * undoes its own typing with the undo key.
 *
 * @param {Document} doc
 * @returns {boolean}
 */
export function focusTypesIn(doc) {
  const el = doc?.activeElement;
  return (
    doc?.designMode === "on" ||
    !!el?.isContentEditable ||
    ["HTMLInputElement", "HTMLTextAreaElement"].includes(
      el ? ChromeUtils.getClassName(el) : ""
    )
  );
}

/**
 * The undo key as a browser window's menus show it, from Firefox's
 * `key_undo`.
 *
 * @param {Window} win A browser window.
 * @returns {{label: string, aria: string}} `label` as the menus show it, and
 *   `aria` as `aria-keyshortcuts` spells it. Both are empty when the window
 *   has no `key_undo`.
 */
export function undoShortcut(win) {
  const key = win.document.getElementById("key_undo");
  if (!key) {
    return { label: "", aria: "" };
  }
  return {
    label: lazy.ShortcutUtils.prettifyShortcut(key),
    aria: Services.appinfo.OS === "Darwin" ? "Meta+Z" : "Control+Z",
  };
}

/**
 * Builds the message's elements.
 *
 * @param {Function} make `(tag, attrs)` makes an element in the host's
 *   document.
 * @param {object} options
 * @param {string} options.text What happened, in a few words.
 * @param {string} [options.icon] The icon before the text, by its name in
 *   `sval-undo-message.css`: `"links"` or `"crosslink"`.
 * @param {boolean} [options.undo] Whether the message offers Undo.
 * @param {string} [options.action] What the Undo button says, for an undo
 *   with a name of its own, such as Go Back.
 * @param {{label: string, aria: string}} [options.shortcut] The undo key, as
 *   {@link undoShortcut} gives it.
 * @returns {{el: Element, undoButton: Element|null, dismissButton: Element,
 *   ring: SVGElement}}
 */
export function buildUndoMessage(
  make,
  {
    text: message,
    icon = null,
    undo = true,
    action = text("undo-action"),
    shortcut = null,
  }
) {
  const el = make("div", { class: "sval-undo" });
  const label = make("span", { class: "sval-undo-text" });
  label.textContent = message;
  const dismissButton = make("button", {
    class: "sval-undo-dismiss",
    title: text("undo-dismiss"),
    "aria-label": text("undo-dismiss"),
  });
  if (icon) {
    el.append(
      make("span", {
        class: "sval-undo-icon",
        "data-icon": icon,
        "aria-hidden": "true",
      })
    );
  }
  el.append(label);
  let undoButton = null;
  if (undo) {
    undoButton = make("button", { class: "sval-undo-button" });
    const word = make("span", { class: "sval-undo-label" });
    word.textContent = action;
    undoButton.append(word);
    if (shortcut?.label) {
      undoButton.setAttribute("aria-keyshortcuts", shortcut.aria);
      const keys = make("kbd", {
        class: "sval-undo-key",
        "aria-hidden": "true",
      });
      keys.textContent = shortcut.label;
      undoButton.append(keys);
    }
    el.append(undoButton);
  }
  const ring = buildRing(el.ownerDocument);
  dismissButton.append(ring);
  el.append(dismissButton);
  return { el, undoButton, dismissButton, ring };
}

/**
 * The countdown ring, one unit long whatever its size, so a dash offset is
 * the share of the time gone.
 *
 * @param {Document} doc
 * @returns {SVGElement}
 */
function buildRing(doc) {
  const ring = doc.createElementNS(SVG_NS, "svg");
  ring.setAttribute("class", "sval-undo-ring");
  ring.setAttribute("viewBox", "0 0 28 28");
  ring.setAttribute("aria-hidden", "true");
  const circle = doc.createElementNS(SVG_NS, "circle");
  circle.setAttribute("cx", 14);
  circle.setAttribute("cy", 14);
  circle.setAttribute("r", 12);
  circle.setAttribute("pathLength", 1);
  ring.append(circle);
  return ring;
}

/** How long the message takes to shrink away, and to rewind. */
const GONE_MS = 160;
const UNDONE_MS = 560;

/**
 * Starts the message's way out. One that ran out or was dismissed shrinks
 * away. One whose Undo was taken rewinds: it folds into the circle its
 * Dismiss stands in, where an arrow turns back once
 * (`sval-undo-message.css`), and the circle goes.
 *
 * @param {Element} el
 * @param {boolean} undone
 * @returns {number} how long it takes, in milliseconds.
 */
function startLeaving(el, undone) {
  const { width, height } = el.getBoundingClientRect();
  el.classList.replace("sval-undo", "sval-undo-leaving");
  if (!undone) {
    el.animate([{ opacity: 0, transform: "scale(0.88)" }], {
      duration: GONE_MS,
      easing: "ease-in",
      fill: "forwards",
    });
    return GONE_MS;
  }
  el.classList.add("sval-undo-rewinding");
  el.animate(
    [
      { width: `${width}px`, height: `${height}px` },
      { width: "40px", height: "40px" },
    ],
    {
      duration: UNDONE_MS * 0.5,
      easing: "cubic-bezier(0.45, 0, 0.15, 1)",
      fill: "forwards",
    }
  );
  el.animate([{ opacity: 0, transform: "scale(0.6)" }], {
    delay: UNDONE_MS * 0.75,
    duration: UNDONE_MS * 0.25,
    easing: "ease-in",
    fill: "forwards",
  });
  return UNDONE_MS;
}

/**
 * Animates the message out and takes it away, the one way every Undo message
 * goes. From the call on it is no message: it takes no press, focus or screen
 * reader, and a new message can stand in its place. The end is timed on the
 * privileged clock, which a page the message shows over cannot stop.
 *
 * @param {Element} el The message, as {@link buildUndoMessage} made it.
 * @param {object} [options]
 * @param {boolean} [options.undone] Whether its Undo was taken.
 * @param {Element} [options.box] What goes with it, when a host wraps it.
 * @param {boolean} [options.reducedMotion] Takes it away at once.
 * @returns {Promise<void>} once it is gone.
 */
export async function leaveUndoMessage(
  el,
  {
    undone = false,
    box = el,
    reducedMotion = el.documentGlobal?.matchMedia(
      "(prefers-reduced-motion: reduce)"
    ).matches,
  } = {}
) {
  if (el.isConnected && !reducedMotion) {
    const ms = startLeaving(el, undone);
    el.inert = true;
    await new Promise(resolve => setTimeout(resolve, ms));
  }
  box.remove();
}

/**
 * The message's time: it runs out once, after {@link UNDO_MESSAGE_MS} of
 * running, and stands still while anything holds it, such as the pointer or
 * focus on the message. The ring empties as the time runs, and stops with it.
 * With reduced motion the ring is not drawn and the time still runs. The time
 * runs on the privileged clock, so a page the message shows over cannot
 * slow it or stop it.
 */
export class UndoCountdown {
  #onEnd;
  #ms;
  #left;
  #since = 0;
  #timer = null;
  #animation = null;
  #holds = new Set();
  #done = false;

  /**
   * @param {object} options
   * @param {SVGElement} [options.ring] The message's countdown ring.
   * @param {boolean} [options.reducedMotion] Leaves the ring still.
   * @param {Function} options.onEnd Called once, when the time runs out.
   * @param {number} [options.ms] How long it runs.
   */
  constructor({
    ring = null,
    reducedMotion = false,
    onEnd,
    ms = UNDO_MESSAGE_MS,
  }) {
    this.#onEnd = onEnd;
    this.#ms = ms;
    this.#left = ms;
    if (ring && !reducedMotion) {
      this.#animation = ring.animate(
        [{ strokeDashoffset: "0" }, { strokeDashoffset: "-1" }],
        { duration: ms, easing: "linear", fill: "forwards" }
      );
      this.#animation.pause();
    }
    this.#run();
  }

  /**
   * Holds the time still for `reason`, or lets it go.
   *
   * @param {string} reason Such as `"hover"` or `"focus"`.
   * @param {boolean} held
   */
  hold(reason, held) {
    if (held === this.#holds.has(reason)) {
      return;
    }
    if (held) {
      this.#holds.add(reason);
    } else {
      this.#holds.delete(reason);
    }
    this.#run();
  }

  /** Stops the time for good, without calling `onEnd`. */
  stop() {
    this.#pause();
    this.#done = true;
    this.#animation?.cancel();
  }

  #pause() {
    if (this.#timer === null) {
      return;
    }
    clearTimeout(this.#timer);
    this.#timer = null;
    this.#left = Math.max(0, this.#left - (ChromeUtils.now() - this.#since));
    this.#animation?.pause();
  }

  #run() {
    this.#pause();
    if (this.#done || this.#holds.size) {
      return;
    }
    if (this.#animation) {
      this.#animation.currentTime = this.#ms - this.#left;
      this.#animation.play();
    }
    this.#since = ChromeUtils.now();
    this.#timer = setTimeout(() => {
      this.#timer = null;
      this.#done = true;
      this.#onEnd();
    }, this.#left);
  }
}

/**
 * Shows a message over one tab's page, in place of any it shows, until its
 * time runs out, its button is pressed or it is dismissed. It goes with the
 * tab, and shows only while the tab does.
 *
 * @param {Element} tab
 * @param {object} options
 * @param {string} options.text As {@link buildUndoMessage} takes it.
 * @param {string} options.icon As {@link buildUndoMessage} takes it.
 * @param {string} options.action What the button says.
 * @param {Function} options.onAction Does it.
 * @param {boolean} [options.undoes] Whether the button takes back what the
 *   message says, which the message's way out shows.
 * @returns {Element} the message's box.
 */
export function showOverPage(
  tab,
  { text: words, icon, action, onAction, undoes = false }
) {
  const stack = tab.linkedBrowser.parentNode;
  const win = tab.documentGlobal;
  stack.querySelector(".sval-page-message")?.remove();
  const make = (tag, attrs = {}) =>
    lazy.htmlElement(win.document, tag, { attrs });
  const { el, undoButton, dismissButton, ring } = buildUndoMessage(make, {
    text: words,
    icon,
    action,
  });
  const box = make("div", { class: "sval-page-message", role: "status" });
  box.append(el);
  let countdown = null;
  const close = ({ undone = false } = {}) => {
    countdown?.stop();
    // A message that comes meanwhile finds no box of this one's.
    box.classList.replace("sval-page-message", "sval-page-message-leaving");
    leaveUndoMessage(el, { undone, box });
  };
  undoButton.addEventListener("click", () => {
    onAction();
    close({ undone: undoes });
  });
  dismissButton.addEventListener("click", () => close());
  el.addEventListener("mouseover", () => countdown?.hold("hover", true));
  el.addEventListener("mouseout", event => {
    if (!el.contains(event.relatedTarget)) {
      countdown?.hold("hover", false);
    }
  });
  el.addEventListener("focusin", () => countdown?.hold("focus", true));
  el.addEventListener("focusout", event =>
    countdown?.hold("focus", el.contains(event.relatedTarget))
  );
  stack.append(box);
  countdown = new UndoCountdown({
    ring,
    reducedMotion: win.matchMedia("(prefers-reduced-motion: reduce)").matches,
    onEnd: () => close(),
  });
  // Its time would run on, and its ring with it, with the tab gone.
  tab.addEventListener("TabClose", () => countdown.stop(), { once: true });
  return box;
}
