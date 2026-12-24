/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file A Sval module that reaches a window's tab model as `gBrowser`.
 * Every Sval module asks `SvalTabBrowser.of(window)` for it, so the one
 * place that binds the model is the one place that names it. A comment
 * that names `gBrowser` passes.
 */

export default {
  meta: {
    type: "problem",
    docs: {
      description:
        "Requires Sval's modules to reach a window's tab model through SvalTabBrowser.of",
    },
    messages: {
      bare: "reach the window's tab model through SvalTabBrowser.of(window), never as gBrowser",
    },
    schema: [],
  },
  create(context) {
    // A shorthand property, as in `const { gBrowser } = win`, is one name
    // the parser gives as two nodes, its key and its value.
    const reported = new Set();
    return {
      Identifier(node) {
        if (node.name !== "gBrowser" || reported.has(node.range[0])) {
          return;
        }
        reported.add(node.range[0]);
        context.report({ node, messageId: "bare" });
      },
    };
  },
};
