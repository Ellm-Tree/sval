/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import rule from "../lib/rules/bare-click.mjs";
import { flags, passes, ruleTester, task } from "./helpers.mjs";

ruleTester.run("bare-click", rule, {
  valid: [
    passes(task('await clickOn(button, "the button");')),
    // One part of a gesture.
    passes(
      task('EventUtils.synthesizeMouseAtCenter(el, { type: "mousemove" });')
    ),
    passes(
      task(
        'EventUtils.synthesizeMouseAtCenter(el, { type: "mousedown", button: 2 }, win);'
      )
    ),
    // Options built elsewhere, which may name a type.
    passes(task("EventUtils.synthesizeMouseAtCenter(el, options, win);")),
    passes(task("EventUtils.synthesizeMouse(el, 4, 4, {}, win);")),
  ],
  invalid: [
    flags("click", task("EventUtils.synthesizeMouseAtCenter(el);")),
    flags("click", task("EventUtils.synthesizeMouseAtCenter(el, {});")),
    flags("click", task("EventUtils.synthesizeMouseAtCenter(el, {}, win);")),
    flags(
      "click",
      task("EventUtils.synthesizeMouseAtCenter(el, { shiftKey: true }, win);")
    ),
    flags(
      "click",
      task("EventUtils.synthesizeMouseAtCenter(el, { clickCount: 2 });")
    ),
  ],
});
