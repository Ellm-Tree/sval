/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Appearance's Website contrast, set to Custom, draws pages in the colours
 * of `browser.display.*`, and Manage Colors opens Firefox's Colors dialog on
 * those same colours (`colors-dialog-shows-prefs.patch`), never on the
 * system's.
 */

/* import-globals-from head.js */

const COLORS = "chrome://browser/content/preferences/dialogs/colors.xhtml";

add_task(async function the_colors_dialog_shows_the_colours_pages_get() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["browser.display.document_color_use", 2],
      ["browser.display.foreground_color", "#102030"],
      ["browser.display.background_color", "#f0e0d0"],
      ["browser.anchor_color", "#0000aa"],
      ["browser.visited_color", "#aa00aa"],
    ],
  });
  const ui = await openSvalSettings();
  await ui.view.show("appearance");
  const button = await ui.view.settingDrawn("colors");
  await within(
    TestUtils.waitForCondition(
      () => button.checkVisibility() && !button.disabled,
      "Manage Colors shows, enabled"
    ),
    10_000,
    "Manage Colors"
  );
  button.scrollIntoView({ block: "center" });
  // The row's own button, which keyboard and screen reader users press.
  button.querySelector(":scope > .sval-setting-box-end").click();

  let dialog;
  atTaskEnd(() => dialog?.close());
  await within(
    TestUtils.waitForCondition(() => {
      dialog = ui.page.gSubDialog._topDialog;
      const doc = dialog?._frame.contentDocument;
      return doc?.documentURI == COLORS && doc.readyState == "complete";
    }, "the Colors dialog loads"),
    10_000,
    "the Colors dialog loading"
  );
  await within(dialog._dialogReady, 10_000, "the Colors dialog being measured");
  const doc = dialog._frame.contentDocument;
  const shown = id => doc.getElementById(id).value?.toLowerCase();
  await TestUtils.waitForCondition(
    () => shown("backgroundmenu") === "#f0e0d0",
    "the background swatch shows the background pages get"
  );
  Assert.deepEqual(
    {
      text: shown("foregroundtextmenu"),
      unvisited: shown("unvisitedlinkmenu"),
      visited: shown("visitedlinkmenu"),
    },
    { text: "#102030", unvisited: "#0000aa", visited: "#aa00aa" },
    "and each other swatch its own pref's colour"
  );

  const closed = BrowserTestUtils.waitForEvent(
    dialog._frame.contentWindow,
    "unload"
  );
  dialog.close();
  await within(closed, 10_000, "the dialog closing");
  await closeSvalSettings(ui);
});
