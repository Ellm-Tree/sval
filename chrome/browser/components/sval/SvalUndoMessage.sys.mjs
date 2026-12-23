/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Undo message every timed Undo in Sval shows: the Workspace panel's
 * (`SvalPanelUndo`) and the element picker's (`SvalElementPickerChild`). Each
 * caller decides what Undo does and where the message sits. This module gives
 * them the same parts, the same countdown and the same undo key, so the
 * message looks and behaves the same wherever it shows.
 *
 * `sval-undo-message.css` draws the parts. A host's sheet sets the message's
 * `--sval-undo-*` colours from its own tokens.
 *
 * The message's parts are:
 * - `.sval-undo` holding, in order, the icon, the text, the dismiss button,
 *   the Undo button with the undo key beside its label, and the countdown
 *   bar.
 */

import { clearTimeout, setTimeout } from "resource://gre/modules/Timer.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
});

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
 * @param {string} [options.icon] The icon's name in `sval-icons.css`
 *   (`--sval-icon-<name>`), set as the icon's `data-icon`.
 * @param {boolean} [options.undo] Whether the message offers Undo.
 * @param {string} [options.action] What the Undo button says, for an undo
 *   with a name of its own, such as Go Back.
 * @param {{label: string, aria: string}} [options.shortcut] The undo key, as
 *   {@link undoShortcut} gives it.
 * @returns {{el: Element, undoButton: Element|null, dismissButton: Element,
 *   bar: Element}}
 */
export function buildUndoMessage(
  make,
  { text, icon = "check", undo = true, action = "Undo", shortcut = null }
) {
  const el = make("div", { class: "sval-undo" });
  const iconEl = make("span", {
    class: "sval-undo-icon",
    "data-icon": icon,
    "aria-hidden": "true",
  });
  const label = make("span", { class: "sval-undo-text" });
  label.textContent = text;
  const dismissButton = make("button", {
    class: "sval-undo-dismiss",
    title: "Dismiss",
    "aria-label": "Dismiss",
  });
  el.append(iconEl, label, dismissButton);
  let undoButton = null;
  if (undo) {
    undoButton = make("button", { class: "sval-undo-button" });
    const glyph = make("span", {
      class: "sval-undo-glyph",
      "aria-hidden": "true",
    });
    const word = make("span", { class: "sval-undo-label" });
    word.textContent = action;
    undoButton.append(glyph, word);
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
  const bar = make("span", { class: "sval-undo-bar", "aria-hidden": "true" });
  el.append(bar);
  return { el, undoButton, dismissButton, bar };
}

/**
 * The message's time: it runs out once, after {@link UNDO_MESSAGE_MS} of
 * running, and stands still while anything holds it, such as the pointer or
 * focus on the message. The bar empties as the time runs, and stops with it.
 * With reduced motion the bar is not drawn and the time still runs. The time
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
   * @param {Element} [options.bar] The message's countdown bar.
   * @param {boolean} [options.reducedMotion] Leaves the bar still.
   * @param {Function} options.onEnd Called once, when the time runs out.
   * @param {number} [options.ms] How long it runs.
   */
  constructor({
    bar = null,
    reducedMotion = false,
    onEnd,
    ms = UNDO_MESSAGE_MS,
  }) {
    this.#onEnd = onEnd;
    this.#ms = ms;
    this.#left = ms;
    if (bar && !reducedMotion) {
      this.#animation = bar.animate(
        [{ transform: "scaleX(1)" }, { transform: "scaleX(0)" }],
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
