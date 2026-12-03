/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A dialog Settings opens over its tab lies inside the tab's page, however
 * short the window, with its buttons on the card: Connection Settings,
 * taller than a small window's page, scrolls inside its card
 * (`subdialog-fits-tab-area.patch`).
 */

/* import-globals-from head.js */

const CONNECTION =
  "chrome://browser/content/preferences/dialogs/connection.xhtml";

/** A Gecko rect may round to the device pixel on either side. */
const SLACK = 1;

/**
 * A browser window this short, closed when the task ends.
 *
 * @param {number} height
 * @returns {Promise<Window>}
 */
async function shortWindow(height) {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  const resized = BrowserTestUtils.waitForEvent(win, "resize");
  win.resizeTo(1000, height);
  await within(resized, 10_000, "the window shrinking");
  await windowStill(win);
  return win;
}

add_task(async function connection_settings_fits_a_short_window() {
  const win = await shortWindow(560);
  const view = await SvalSettingsTestUtils.open({ win });
  atTaskEnd(() => view.close());
  await view.show("privacy");
  const button = await view.settingDrawn("connectionSettings");
  // The proxy's button is in Privacy and protection's Advanced.
  view.summaryOf(view.advancedOf(button)).click();
  await within(
    TestUtils.waitForCondition(
      () => button.checkVisibility() && !button.disabled,
      "Settings… shows, enabled"
    ),
    10_000,
    "the proxy's button"
  );
  button.scrollIntoView({ block: "center" });
  button.click();

  let dialog;
  atTaskEnd(() => dialog?.close());
  await within(
    TestUtils.waitForCondition(() => {
      dialog = view.window.gSubDialog._topDialog;
      const doc = dialog?._frame.contentDocument;
      return doc?.documentURI == CONNECTION && doc.readyState == "complete";
    }, "Connection Settings loads"),
    10_000,
    "Connection Settings loading"
  );
  await within(dialog._dialogReady, 10_000, "the dialog being measured");

  const area = dialog._overlay.getBoundingClientRect();
  const box = dialog._box.getBoundingClientRect();
  Assert.greaterOrEqual(
    box.top,
    area.top - SLACK,
    "the card's top is on the page"
  );
  Assert.lessOrEqual(
    box.bottom,
    area.bottom + SLACK,
    "the card's bottom is on the page"
  );

  const frameWin = dialog._frame.contentWindow;
  const accept = frameWin.document.querySelector("dialog").getButton("accept");
  Assert.ok(accept.checkVisibility(), "OK shows");
  Assert.lessOrEqual(
    accept.getBoundingClientRect().bottom,
    frameWin.innerHeight + SLACK,
    "on the card"
  );

  const closed = BrowserTestUtils.waitForEvent(
    dialog._frame.contentWindow,
    "unload"
  );
  dialog.close();
  await within(closed, 10_000, "the dialog closing");
});
