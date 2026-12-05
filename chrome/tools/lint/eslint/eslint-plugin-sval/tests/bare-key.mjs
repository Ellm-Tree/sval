/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import rule from "../lib/rules/bare-key.mjs";
import { flags, passes, ruleTester, task } from "./helpers.mjs";

ruleTester.run("bare-key", rule, {
  valid: [
    passes(task('await keyOn(field, "KEY_Enter", "the field");')),
    passes(task('await keyOn(window, "t", "the window", { accelKey: true });')),
    passes(task("// EventUtils.synthesizeKey sends a key to the focus")),
    passes(task("const send = EventUtils.synthesizeKey;")),
  ],
  invalid: [
    flags("key", task('EventUtils.synthesizeKey("KEY_Enter");')),
    flags("key", task('EventUtils.synthesizeKey("KEY_Tab", {}, win);')),
    flags("key", task('synthesizeKey("a", { shiftKey: true });')),
  ],
});
