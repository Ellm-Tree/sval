/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A Peek opens no sidebar, History's included, by any route: it holds one
 * page (`SvalSidebar`).
 */

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

const QUICK_PAGE = "https://example.com/browser/?quick-sidebar";

/**
 * A link from another app, and the Peek it opened.
 *
 * @returns {Promise<Window>}
 */
async function peek() {
  const opened = BrowserTestUtils.waitForNewWindow({ url: QUICK_PAGE });
  runCommandLine(["-url", QUICK_PAGE]);
  const win = await within(opened, 20_000, "the Peek");
  Assert.ok(SvalPeek.isPeek(win), "it is a Peek");
  return win;
}

add_task(async function no_route_opens_history_in_a_peek() {
  const win = await peek();
  const { SvalSidebar } = win;

  Assert.ok(
    !(await SvalSidebar.show("viewHistorySidebar")),
    "showing History is refused"
  );
  await SvalSidebar.toggle("viewHistorySidebar");
  win.document.getElementById("key_gotoHistory").doCommand();
  const button = win.document.getElementById("sval-history-button");
  Assert.ok(!button?.checkVisibility(), "the header shows no history button");
  button?.doCommand();
  Assert.ok(!SvalSidebar.isOpen, "nothing opened it");
  Assert.ok(
    !win.document.getElementById("sval-sidebar"),
    "and the Peek has no sidebar"
  );
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing");
});
