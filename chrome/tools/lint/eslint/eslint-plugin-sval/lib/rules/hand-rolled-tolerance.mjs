/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file `Math.abs(…)` of a length held against a bound of the test's own:
 * `Math.abs(a.left - b.left) < 0.5`, or the same as the first argument of
 * `Assert.less` and its kin. Each platform and display scale rounds a length
 * to device pixels in its own way, so a bound picked for one fails on
 * another by a fraction of a pixel. The browser tests' head.js has the one
 * bound: `sameLength` asserts two lengths match, and `lengthsMatch` answers
 * whether they do, for a wait.
 *
 * A length is an expression that reads a property named for a box's edge
 * or size (`LENGTH_NAMES`), directly or through a variable whose
 * initialiser does.
 * A difference of colours, ratios or times is left alone.
 */

import { calledName, variableOf } from "../ast.mjs";

/** The names a box's edges and sizes are read by. */
const LENGTH_NAMES = new Set([
  "left",
  "right",
  "top",
  "bottom",
  "width",
  "height",
  "x",
  "y",
  "screenX",
  "screenY",
  "outerWidth",
  "outerHeight",
  "innerWidth",
  "innerHeight",
  "clientWidth",
  "clientHeight",
  "offsetWidth",
  "offsetHeight",
  "getBoundingClientRect",
  "getOuterScreenRect",
]);

/** The assertions that hold their first argument against a bound. */
const BOUNDS = new Set(["less", "lessOrEqual", "greater", "greaterOrEqual"]);

const ORDERINGS = new Set(["<", "<=", ">", ">="]);

/**
 * Every node in the subtree at `node`.
 *
 * @param {object} node An ESTree node.
 * @param {object} visitorKeys The source's visitor keys.
 * @returns {object[]}
 */
function nodesIn(node, visitorKeys) {
  if (!node || typeof node.type !== "string") {
    return [];
  }
  return [
    node,
    ...(visitorKeys[node.type] ?? []).flatMap(key => {
      const child = node[key];
      return (Array.isArray(child) ? child : [child]).flatMap(c =>
        nodesIn(c, visitorKeys)
      );
    }),
  ];
}

export default {
  meta: {
    type: "problem",
    docs: {
      description:
        "Disallows comparing two lengths with a tolerance of the test's own",
    },
    messages: {
      tolerance:
        "this holds two lengths to a tolerance of its own, which one platform's rounding fails; use head.js's sameLength(), lengthsMatch() in a wait, or edgesMeet() for a seam",
    },
    schema: [],
  },
  create(context) {
    const { sourceCode } = context;
    const { visitorKeys } = sourceCode;

    // A property read by a length's name. A variable or a parameter that
    // shares the name, such as a share called `left`, is no length.
    function namesLength(node) {
      return nodesIn(node, visitorKeys).some(
        n =>
          n.type === "MemberExpression" &&
          !n.computed &&
          LENGTH_NAMES.has(n.property.name)
      );
    }

    function isLength(node) {
      if (namesLength(node)) {
        return true;
      }
      return nodesIn(node, visitorKeys).some(n => {
        if (n.type !== "Identifier") {
          return false;
        }
        const def = variableOf(sourceCode, n)?.defs[0];
        return def?.type === "Variable" && namesLength(def.node.init);
      });
    }

    function isBounded(node) {
      const { parent } = node;
      if (parent.type === "BinaryExpression") {
        return ORDERINGS.has(parent.operator);
      }
      return (
        parent.type === "CallExpression" &&
        parent.arguments[0] === node &&
        BOUNDS.has(calledName(parent))
      );
    }

    return {
      CallExpression(node) {
        const { callee } = node;
        if (
          callee.type === "MemberExpression" &&
          callee.object.type === "Identifier" &&
          callee.object.name === "Math" &&
          callee.property.name === "abs" &&
          isBounded(node) &&
          isLength(node.arguments[0])
        ) {
          context.report({ node, messageId: "tolerance" });
        }
      },
    };
  },
};
