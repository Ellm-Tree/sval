/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file An element builder of a file's own, or the XHTML namespace typed
 * out. `SvalDom.sys.mjs` has the one builder, `htmlElement`, and the
 * namespace as `HTML_NS`, so that every file says in one way which key is a
 * property and which an attribute.
 *
 * A builder is a function that passes one of its own parameters to
 * `createElement` or `createElementNS` as the tag. A comment that names the
 * namespace passes.
 */

import { isFunction, propertyName } from "../ast.mjs";

const XHTML = "http://www.w3.org/1999/xhtml";

/**
 * The names `fn` takes as parameters, a default's included.
 *
 * @param {object} fn A function.
 * @returns {string[]}
 */
function parameterNames(fn) {
  return fn.params
    .map(param => (param.type === "AssignmentPattern" ? param.left : param))
    .filter(param => param.type === "Identifier")
    .map(param => param.name);
}

export default {
  meta: {
    type: "problem",
    docs: {
      description:
        "Requires HTML elements to be built with SvalDom's htmlElement",
    },
    messages: {
      builder:
        "an element builder of this file's own; build with htmlElement (SvalDom.sys.mjs)",
      namespace:
        "the XHTML namespace typed out; build with htmlElement, or import HTML_NS (SvalDom.sys.mjs)",
    },
    schema: [],
  },
  create(context) {
    return {
      Literal(node) {
        if (node.value === XHTML) {
          context.report({ node, messageId: "namespace" });
        }
      },
      TemplateElement(node) {
        if (node.value.cooked === XHTML) {
          context.report({ node, messageId: "namespace" });
        }
      },
      CallExpression(node) {
        if (node.callee.type !== "MemberExpression") {
          return;
        }
        const method = propertyName(node.callee);
        if (method !== "createElement" && method !== "createElementNS") {
          return;
        }
        const tag = node.arguments[method === "createElement" ? 0 : 1];
        if (tag?.type !== "Identifier") {
          return;
        }
        let fn = node.parent;
        while (fn && !isFunction(fn)) {
          fn = fn.parent;
        }
        if (fn && parameterNames(fn).includes(tag.name)) {
          context.report({ node: fn, messageId: "builder" });
        }
      },
    };
  },
};
