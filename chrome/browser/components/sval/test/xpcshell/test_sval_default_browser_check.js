/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The default-browser question is asked in a browser window. A start that
 * opens none of those, such as one that opens only a Peek, asks nothing then,
 * which an xpcshell process, with no window at all, stands for.
 */

const { DefaultBrowserCheck } = ChromeUtils.importESModule(
  "moz-src:///browser/components/DefaultBrowserCheck.sys.mjs"
);

add_task(async function no_window_asks_nothing() {
  Assert.equal(
    await DefaultBrowserCheck.willCheckDefaultBrowser(false),
    false,
    "with no window to ask in, nothing is asked"
  );
});
