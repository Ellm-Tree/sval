/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The terms of a Markup Note's record (markup spec §1) that both the
 * parent and a page's content process use. It imports nothing, so a
 * content process loads it without the store.
 */

/** The W3C Web Annotation context every record names first. */
export const W3C_CONTEXT = "http://www.w3.org/ns/anno.jsonld";

/** The context defining every `sval:` term (markup spec §6.4). */
export const SVAL_CONTEXT = "https://ns.sval.app/markup.jsonld";

/** A to-do's two states (markup spec §3.3). */
export const OPEN = "open";
export const DONE = "done";

/**
 * The message of `sval/markup.ftl` that a note's card and its sidebar row
 * show for a note whose anchor the page doesn't show, by why (markup spec
 * §3.1, §5).
 */
export const AWAY_LABELS = Object.freeze({
  lost: "markup-away-lost",
  hidden: "markup-away-hidden",
});

/** The most characters a note's text holds. */
export const MAX_TEXT = 10_000;

// C0 and C1 controls but tab and newline, and the bidirectional overrides and
// isolates, which can make a note show an address or a number reversed
// (markup spec §7.3).
// eslint-disable-next-line no-control-regex
const UNSAFE_CHARACTERS = /[\u0000-\u0008\u000B-\u001F\u007F-\u009F‪-‮⁦-⁩]/gu;

/**
 * `text` as a note holds it: plain text, without the characters that
 * could make it misread, and at most {@link MAX_TEXT} characters.
 *
 * @param {string} text
 * @returns {string}
 */
export function plainText(text) {
  return String(text).replace(UNSAFE_CHARACTERS, "").slice(0, MAX_TEXT);
}
