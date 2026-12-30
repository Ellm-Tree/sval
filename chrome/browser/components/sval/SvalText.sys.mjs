/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The text Sval's own UI shows, read from Sval's Fluent files in the
 * language Sval runs in.
 *
 * Sval builds most of its UI in script, and measures and places it in the
 * same turn, so a string is needed at once. `textFrom` gives a function that
 * formats a message synchronously. A string read this way stays in the
 * language it was read in, which is why changing Sval's language restarts
 * Sval. Markup in a chrome document uses `data-l10n-id` as Gecko's own does.
 */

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
