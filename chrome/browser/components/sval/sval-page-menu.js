/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Draws the page menu (`SvalPageMenu`) in the `#contentAreaContextMenu` this
 * script follows, as the document parses. A browser window loads it from its
 * popupset, and so does an extension's sidebar.
 */

"use strict";

ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPageMenu.sys.mjs"
).SvalPageMenu.mount(window);
