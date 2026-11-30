/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file A Sval module that reaches Firefox's tabbrowser, `gBrowser`, itself.
 * `SvalTabs.sys.mjs` is the one module that does, with one function for
 * each operation on the window's tabs, so that tabbrowser can be replaced
 * behind it. A comment that names `gBrowser` passes.
 */

export default {
  meta: {
    type: "problem",
    docs: {
      description: "Requires Sval's modules to reach gBrowser through SvalTabs",
    },
    messages: {
      bare: "reach the window's tabs through SvalTabs (SvalTabs.sys.mjs), the one module that uses gBrowser",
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
