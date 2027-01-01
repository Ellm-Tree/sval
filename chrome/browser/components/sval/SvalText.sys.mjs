/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The text Sval's own UI shows, read from Sval's Fluent files in the
 * language Sval runs in.
 *
 * Sval builds most of its UI in script, and measures and places it in the
 * same turn, so a string is needed at once. `textFrom` gives a function that
 * formats a message synchronously. A string read this way stays in the
 * language it was read in, so whatever keeps one on show past the turn it
 * was read in draws it again when Sval's language changes
 * (`onLanguageChange`). Markup in a chrome document uses `data-l10n-id` as
 * Gecko's own does, which Gecko translates again itself.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

/** One synchronous `Localization` per Fluent file, made on first use. */
const sources = new Map();

/**
 * @param {string} file A Fluent file by its resource path, such as
 *   `sval/downloads.ftl`.
 * @returns {(id: string, args?: object) => string} Formats the message `id`
 *   of `file`, which may use the brand's terms. It throws for an id the file
 *   lacks, as `Localization` itself does in automation
 *   (`MaybeReportErrorsToGecko`): English ships in the app and every other
 *   language falls back to it, so a missing message is a mistake in the
 *   caller.
 */
export function textFrom(file) {
  return (id, args) => {
    let source = sources.get(file);
    if (!source) {
      source = new Localization(["branding/brand.ftl", file], true);
      sources.set(file, source);
    }
    const value = source.formatValueSync(id, args);
    if (value === null) {
      throw new Error(`No message ${id} in ${file}`);
    }
    return value;
  };
}

const DOCUMENT_NODE = 9;

/** Each owner's redraws, which live as long as the owner does. */
const redraws = new WeakMap();

/** The owners, held weakly so that a closed window's can go. */
let owners = new Set();

let observing = false;

const observer = {
  observe() {
    // Each `Localization` drops its old language on this same notification
    // (`Localization::Observe`), in no promised order, so the redraws run
    // once every observer has.
    Services.tm.dispatchToMainThread(() => {
      const live = new Set();
      for (const ref of owners) {
        const owner = ref.deref();
        if (!owner || Cu.isDeadWrapper(owner) || owner.closed === true) {
          continue;
        }
        live.add(ref);
        // A document its window has left shows nothing to draw again.
        if (owner.nodeType === DOCUMENT_NODE && !owner.defaultView) {
          continue;
        }
        for (const redraw of redraws.get(owner)) {
          try {
            redraw();
          } catch (error) {
            SvalLog.warn(`text: a redraw failed (${SvalLog.errorName(error)})`);
          }
        }
      }
      owners = live;
    });
  },
};

/**
 * Has `redraw` run each time Sval's language has changed, for as long as
 * `owner` lives: text that stays on show is read again there.
 *
 * @param {object} owner What the text belongs to: a window, a page's
 *   window or a module's own object. A closed window's redraws stop, and
 *   so do those of a document its window has loaded another over.
 * @param {() => void} redraw Reads the text again and puts it in place.
 */
export function onLanguageChange(owner, redraw) {
  if (!observing) {
    Services.obs.addObserver(observer, "intl:app-locales-changed");
    observing = true;
  }
  // A page's window outlives each document loaded in it, so what a page
  // registers belongs to its document.
  if (owner.document?.defaultView === owner) {
    owner = owner.document;
  }
  let own = redraws.get(owner);
  if (!own) {
    own = [];
    redraws.set(owner, own);
    owners.add(new WeakRef(owner));
  }
  own.push(redraw);
}
