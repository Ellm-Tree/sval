/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file Text the UI shows, written in code. Sval's UI text lives in its
 * Fluent files (`locales/en-US`), where a translation can replace it, and
 * code reads it with `SvalText`'s `textFrom` or names it with
 * `data-l10n-id`.
 *
 * Two shapes are text:
 *
 * - A phrase: a string or template that opens on a capitalised word and
 *   goes on to another word, or a template that holds three lowercase
 *   words in a row around its values.
 * - A single capitalised word where an element's text goes: the value of a
 *   text key (`TEXT_KEYS`), a text attribute set with `setAttribute`, or a
 *   child given to `htmlElement`.
 *
 * A phrase passes where no user reads it: in a `throw`, in what makes an
 * error, in a call that logs or asserts, and as a `case` or a comparison's
 * side.
 */

import { calledName, propertyName } from "../ast.mjs";

/** The keys and properties whose value is what an element says. */
const TEXT_KEYS = new Set([
  "aria-label",
  "ariaLabel",
  "body",
  "description",
  "heading",
  "label",
  "placeholder",
  "text",
  "textContent",
  "title",
  "tooltip",
  "tooltipText",
  "tooltiptext",
]);

/** Calls whose arguments go to a log, an error or a test, by called name. */
const UNREAD = new Set([
  "assert",
  "debug",
  "error",
  "info",
  "log",
  "ok",
  "reject",
  "trace",
  "warn",
]);

const PHRASE = /^[“"'(]?\p{Lu}[\p{Ll}'’]* [\p{L}\p{N}“"'(]/u;
const WORDS_IN_A_ROW = /(^|[\s}])\p{Ll}{2,} \p{Ll}{2,} \p{Ll}{2,}/u;
const WORD = /^\p{Lu}\p{Ll}+…?$/u;

/**
 * @param {object} node A Literal or TemplateLiteral.
 * @returns {string|null} The string it holds, each value of a template
 *   standing as `{}`; null for anything else.
 */
function stringOf(node) {
  if (node.type === "Literal") {
    return typeof node.value === "string" ? node.value : null;
  }
  if (node.type === "TemplateLiteral") {
    return node.quasis.map(quasi => quasi.value.cooked).join("{}");
  }
  return null;
}

/**
 * @param {object} node A Literal or TemplateLiteral.
 * @returns {boolean} Whether no user reads the string in `node`.
 */
function unread(node) {
  for (let at = node; at.parent; at = at.parent) {
    const { parent } = at;
    switch (parent.type) {
      case "ThrowStatement":
        return true;
      case "SwitchCase":
        return parent.test === at;
      case "BinaryExpression":
        if (["===", "!==", "==", "!="].includes(parent.operator)) {
          return true;
        }
        break;
      case "NewExpression":
        if (/Error$/.test(calledName(parent) ?? "")) {
          return true;
        }
        break;
      case "CallExpression":
        if (parent.callee !== at && UNREAD.has(calledName(parent))) {
          return true;
        }
        break;
      case "TaggedTemplateExpression":
        return true;
    }
  }
  return false;
}

/**
 * @param {object} node A Literal or TemplateLiteral.
 * @returns {boolean} Whether `node` stands where an element's text goes.
 */
function inTextPlace(node) {
  const { parent } = node;
  if (parent.type === "Property" && parent.value === node) {
    const { key } = parent;
    return TEXT_KEYS.has(key.type === "Identifier" ? key.name : key.value);
  }
  if (parent.type === "AssignmentExpression" && parent.right === node) {
    return (
      parent.left.type === "MemberExpression" &&
      TEXT_KEYS.has(propertyName(parent.left))
    );
  }
  if (parent.type === "CallExpression") {
    const at = parent.arguments.indexOf(node);
    const name = calledName(parent);
    if (name === "setAttribute") {
      const [attribute] = parent.arguments;
      return at === 1 && TEXT_KEYS.has(attribute.value);
    }
    return name === "htmlElement" && at >= 3;
  }
  return false;
}

export default {
  meta: {
    type: "problem",
    docs: {
      description: "Requires the UI's text to come from Sval's Fluent files",
    },
    messages: {
      text: "text the UI shows, written in code; put it in a Fluent file under locales/en-US and read it with textFrom (SvalText.sys.mjs)",
    },
    schema: [],
  },
  create(context) {
    function check(node) {
      const value = stringOf(node);
      if (value === null || node.parent.type === "ImportDeclaration") {
        return;
      }
      const phrase =
        PHRASE.test(value) ||
        (node.type === "TemplateLiteral" &&
          node.expressions.length &&
          WORDS_IN_A_ROW.test(value));
      if (phrase ? !unread(node) : WORD.test(value) && inTextPlace(node)) {
        context.report({ node, messageId: "text" });
      }
    }
    return { Literal: check, TemplateLiteral: check };
  },
};
