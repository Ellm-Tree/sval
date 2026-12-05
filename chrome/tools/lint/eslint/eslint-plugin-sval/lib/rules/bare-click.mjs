/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file `EventUtils.synthesizeMouseAtCenter(el)` as a plain click: with no
 * options, or with options that name no `type`. The event goes to whatever
 * is at the element's centre at that moment, so a click on a control that
 * is hidden, disabled, still moving or covered does nothing, and the test
 * fails later at a wait that says nothing of the click. The browser tests'
 * head.js has `clickOn(el, what, options)`, which waits until a person
 * could click the control and fails naming what stood in the way.
 *
 * A call that names a `type`, such as a move or a press held down, is one
 * part of a gesture the test builds itself, and is left alone.
 */

import { calledName } from "../ast.mjs";

export default {
  meta: {
    type: "problem",
    docs: {
      description: "Disallows a click sent without checking it can land",
    },
    messages: {
      click:
        "this click goes wherever the element's centre is, ready or not; use head.js's clickOn(el, what, options)",
    },
    schema: [],
  },
  create(context) {
    return {
      CallExpression(node) {
        if (calledName(node) !== "synthesizeMouseAtCenter") {
          return;
        }
        const [, options] = node.arguments;
        const plain =
          !options ||
          (options.type === "ObjectExpression" &&
            !options.properties.some(
              p => p.type === "Property" && p.key.name === "type"
            ));
        if (plain) {
          context.report({ node, messageId: "click" });
        }
      },
    };
  },
};
