/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import rule from "../lib/rules/bare-gbrowser.mjs";
import { ruleTester } from "./helpers.mjs";

const MODULE = "/tree/browser/components/sval/SvalExample.sys.mjs";
const ok = code => ({ code, filename: MODULE });
const bad = (code, count = 1) => ({
  code,
  filename: MODULE,
  errors: Array.from({ length: count }, () => ({ messageId: "bare" })),
});

ruleTester.run("bare-gbrowser", rule, {
  valid: [
    ok("const tab = SvalTabBrowser.of(win).selectedTab;"),
    // A comment may cite the symbol.
    ok(
      "// `gBrowser.hideTab` records the source.\nSvalTabBrowser.of(win).hideTab(tab);"
    ),
    ok("win.gBrowserInit.onLoad();"),
  ],
  invalid: [
    bad("const tab = win.gBrowser.selectedTab;"),
    bad("gBrowser.selectedTab = tab;"),
    bad("const { gBrowser } = win;"),
    bad("const { gBrowser: tabs } = win;"),
    bad("const owner = win?.gBrowser?.getTabForBrowser(browser);"),
    bad("gBrowser.addTab(url);\nwin.gBrowser.removeTab(tab);", 2),
  ],
});
