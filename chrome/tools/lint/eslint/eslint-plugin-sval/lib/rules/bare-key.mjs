/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file `EventUtils.synthesizeKey(…)`, which sends a key to whatever has the
 * focus at that moment. When the focus is somewhere else, or the window is
 * not the active one, the key does something else or nothing, and the test
 * fails later at a wait that says nothing of the key. The browser tests'
 * head.js has `keyOn(target, key, what, options)`, which waits until the key
 * would reach `target` and fails naming where the focus was.
 */

import { calledName, calleeNameNode } from "../ast.mjs";

export default {
  meta: {
    type: "problem",
    docs: {
      description: "Disallows a key sent without checking where it goes",
    },
    messages: {
      key: "this key goes to whatever has the focus; use head.js's keyOn(target, key, what, options)",
    },
    schema: [],
  },
  create(context) {
    return {
      CallExpression(node) {
        if (calledName(node) === "synthesizeKey") {
          context.report({ node: calleeNameNode(node), messageId: "key" });
        }
      },
    };
  },
};
