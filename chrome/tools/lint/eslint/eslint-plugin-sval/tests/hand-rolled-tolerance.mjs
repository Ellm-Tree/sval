/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import rule from "../lib/rules/hand-rolled-tolerance.mjs";
import { flags, passes, ruleTester, task } from "./helpers.mjs";

ruleTester.run("hand-rolled-tolerance", rule, {
  valid: [
    passes(task('sameLength(a.left, b.left, "the edges meet");')),
    passes(task("await waitForCondition(() => lengthsMatch(a.top, b.top));")),
    // A difference that is no length.
    passes(task("Assert.less(Math.abs(red - wanted), 2 / 255);")),
    passes(task("const ok = bins.every(([r, v]) => Math.abs(v - r) < 0.01);")),
    // A variable that shares a length's name.
    passes(
      task(
        "const [left, right] = node.content.shares;\n" +
          "Assert.less(Math.abs(left + right - 100), 0.1);"
      )
    ),
    passes(task("const off = ys.filter(y => Math.abs(y - round(y)) > 0.01);")),
    // A length's size, held to nothing.
    passes(task("const far = Math.abs(a.left - b.left);")),
    passes(task("drag(Math.abs(a.left - b.left) + 10);")),
    passes(task('Assert.equal(Math.abs(a.left - b.left), 0, "flush");')),
  ],
  invalid: [
    flags("tolerance", task("Assert.ok(Math.abs(a.left - b.left) < 0.5);")),
    flags("tolerance", task("Assert.ok(1 >= Math.abs(a.width - b.width));")),
    flags(
      "tolerance",
      task('Assert.less(Math.abs(a.top - b.top), 1, "the tops meet");')
    ),
    flags(
      "tolerance",
      task("Assert.lessOrEqual(Math.abs(win.screenX - was.x), SLACK);")
    ),
    flags(
      "tolerance",
      task("if (Math.abs(el.getBoundingClientRect().left - was) > 2) { f(); }")
    ),
    // A length read into a variable first.
    flags(
      "tolerance",
      task(
        "const [edgeRoom, pageRoom] = [a.left - p.left, page.left - a.right];\n" +
          "Assert.less(Math.abs(edgeRoom - pageRoom), 0.5);"
      )
    ),
    flags(
      "tolerance",
      task("const left = box().left;\nAssert.ok(Math.abs(now - left) < 1);")
    ),
  ],
});
