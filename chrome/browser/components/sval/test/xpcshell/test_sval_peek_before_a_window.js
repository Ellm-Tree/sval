/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A link from another app can start Sval, and its Peek is placed before
 * Sval has any window to measure (`SvalPeek`).
 */

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

add_task(function a_peek_with_no_window_open_is_placed_on_the_screen() {
  Assert.equal(
    Services.wm.getMostRecentWindow("navigator:browser"),
    null,
    "Sval has no window yet"
  );
  const area = SvalPeek._availableArea(null);
  // A runner with no display reports a primary screen of no size, so the
  // area is checked for numbers to place the Peek by.
  for (const side of ["left", "top", "width", "height"]) {
    Assert.ok(Number.isFinite(area[side]), `the area has a ${side}`);
  }
});
