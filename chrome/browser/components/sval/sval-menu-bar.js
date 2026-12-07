/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Builds the menu bar (`SvalMenuBar`) in the `#main-menubar` this script
 * follows, as the document parses. Every window that holds the menu bar
 * loads it: a browser window from its toolbox, and on macOS each other
 * window from `macWindow.inc.xhtml`.
 */

"use strict";

ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBar.sys.mjs"
).SvalMenuBar.build(window);
