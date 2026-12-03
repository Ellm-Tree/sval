/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The words a setting's config names, as text. A config gives its words as
 * a Fluent message (`l10nId`, `l10nArgs`) or as plain `controlAttrs`. Settings
 * draws every label and line itself, so it asks Fluent for the message
 * (`DOMLocalization.formatMessages`) and never lets Fluent write into a row:
 * a message with a value would replace the row's children.
 *
 * A message names its words by attribute, by the element Firefox drew it
 * for: `.label` and `.description` on a control or a section, `.heading` and
 * `.message` on a notice, a value on a plain element.
 */

/** @typedef {{label: string, description: string, attrs: object}} SettingText */

/** Each document's resolved messages, by id and arguments. */
const resolved = new WeakMap();

/** Each document's messages being resolved, by id and arguments. */
const pending = new WeakMap();

/** Fluent attributes a control takes as its own, as Fluent would set them. */
const CONTROL_ATTRS = [
  "title",
  "aria-label",
  "placeholder",
  "tooltiptext",
  "searchkeywords",
];

function keyOf(id, args) {
  return args ? `${id}\u0000${JSON.stringify(args)}` : id;
}

/**
 * `words` as a reader sees them. A message may hold text-level markup, such
 * as `<strong>`, which Fluent's DOM overlay would draw as elements; a row
 * draws its words as text, so the markup goes and the words inside it stay.
 *
 * @param {Document} doc
 * @param {string} words
 * @returns {string}
 */
function plain(doc, words) {
  if (!words.includes("<")) {
    return words;
  }
  return new doc.defaultView.DOMParser().parseFromString(words, "text/html")
    .body.textContent;
}

/**
 * The words of a message, from what Fluent formatted.
 *
 * @param {Document} doc
 * @param {?{value: ?string, attributes: ?Array<{name: string, value: string}>}} message
 * @returns {SettingText}
 */
function wordsOf(doc, message) {
  const attrs = {};
  for (const attr of message?.attributes ?? []) {
    attrs[attr.name] = plain(doc, attr.value);
  }
  const label =
    attrs.label ?? attrs.heading ?? plain(doc, message?.value ?? "");
  // A notice's message is its line under a heading, or its only words.
  const description =
    attrs.description ?? (attrs.heading || attrs.label ? attrs.message : "");
  return {
    label: label || (attrs.message ?? ""),
    description: (label && description) || "",
    attrs: Object.fromEntries(
      CONTROL_ATTRS.filter(attr => attrs[attr]).map(attr => [attr, attrs[attr]])
    ),
  };
}

/**
 * The words of `config`, or null while its message is being formatted, in
 * which case `onReady` runs once they are.
 *
 * @param {Document} doc
 * @param {{l10nId?: string, l10nArgs?: object, controlAttrs?: object}} config
 * @param {function(): void} onReady
 * @returns {?SettingText}
 */
export function textOf(doc, config, onReady) {
  const { l10nId, l10nArgs, controlAttrs = {} } = config ?? {};
  if (!l10nId) {
    return {
      label: controlAttrs.label ?? "",
      description: controlAttrs.description ?? "",
      attrs: {},
    };
  }
  if (!resolved.has(doc)) {
    resolved.set(doc, new Map());
    pending.set(doc, new Map());
  }
  const key = keyOf(l10nId, l10nArgs);
  const done = resolved.get(doc).get(key);
  if (done) {
    return done;
  }
  const waiting = pending.get(doc);
  if (!waiting.has(key)) {
    waiting.set(
      key,
      doc.l10n
        .formatMessages([{ id: l10nId, args: l10nArgs }])
        .then(([message]) => {
          resolved.get(doc).set(key, wordsOf(doc, message));
        })
        .catch(() => {
          resolved.get(doc).set(key, wordsOf(doc, null));
        })
        .finally(() => waiting.delete(key))
    );
  }
  waiting.get(key).then(onReady);
  return null;
}

/**
 * Settles once every message asked for so far in `doc` is formatted.
 *
 * @param {Document} doc
 * @returns {Promise<void>}
 */
export async function textSettled(doc) {
  const waiting = pending.get(doc);
  while (waiting?.size) {
    await Promise.all(waiting.values());
  }
}
