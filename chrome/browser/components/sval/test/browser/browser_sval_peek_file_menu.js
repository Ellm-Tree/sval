/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * New Peek Window from the File menu opens a Peek at its own size, with its
 * header row, on the page a new tab opens.
 */

const { NEW_PEEK_MENU_ITEM_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
);

for (const inPanel of [false, true]) {
  add_task(async function new_peek_window_opens_a_whole_peek() {
    await SpecialPowers.pushPrefEnv({
      set: [["browser.sval.toolbar.inPanel", inPanel]],
    });
    atTaskEnd(() => SpecialPowers.popPrefEnv());
    const item = document.getElementById(NEW_PEEK_MENU_ITEM_ID);
    Assert.ok(item, "the File menu offers New Peek Window");
    const opened = BrowserTestUtils.waitForNewWindow();
    item.doCommand();
    const win = await within(opened, 20_000, "a new Peek");
    atTaskEnd(async () => {
      if (!win.closed) {
        await within(
          BrowserTestUtils.closeWindow(win),
          10_000,
          "the Peek closing"
        );
      }
    });
    const doc = win.document;
    Assert.ok(
      doc.documentElement.hasAttribute("svalpeek"),
      "the window is a Peek"
    );
    // Where the last Peek closed sets its size, which another file's Peek
    // may have left at any width a window can take.
    Assert.greater(win.outerWidth, 400, "at a window's width");
    Assert.greater(win.outerHeight, 300, "and a Peek's height");
    const tag = doc.getElementById("sval-peek-tag");
    const urlbar = doc.getElementById("urlbar");
    await TestUtils.waitForCondition(
      () => tag?.checkVisibility() && urlbar?.checkVisibility(),
      "its header row, with its tag and address"
    );
    Assert.ok(
      doc.getElementById("sval-toolbar")?.contains(tag),
      "the tag stands in its header row"
    );
    const browser = win.gBrowser.selectedBrowser;
    await TestUtils.waitForCondition(
      () =>
        browser.currentURI?.spec === win.BROWSER_NEW_TAB_URL &&
        !browser.documentURI?.spec.startsWith("about:neterror"),
      "the page a new tab opens"
    );
    // The File menu reaches Peeks still open on the next New Peek Window.
    const again = BrowserTestUtils.waitForNewWindow();
    item.doCommand();
    const second = await within(again, 20_000, "a second Peek");
    await within(
      BrowserTestUtils.closeWindow(second),
      10_000,
      "the second Peek closing"
    );
  });
}
