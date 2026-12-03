/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Settings draws a message's words as text, so the markup some of Firefox's
 * messages hold, such as the `<strong>` around the size in Privacy and
 * protection's line about the space sites use, never shows as characters.
 */

/* import-globals-from head.js */

add_setup(failOnConsoleErrors);

add_task(async function the_site_data_size_shows_no_markup() {
  const view = await SvalSettingsTestUtils.open();
  atTaskEnd(() => view.close());
  await view.show("privacy");
  await view.settingDrawn("siteDataSize");
  const row = () => view.document.getElementById("sval-setting-siteDataSize");
  // The line reads "calculating" until the size is known, and then names
  // it, with a digit.
  await within(
    TestUtils.waitForCondition(
      () => /\d/.test(row()?.textContent ?? ""),
      "the line names the size"
    ),
    10_000,
    "the site data size"
  );
  Assert.ok(
    !/[<>]/.test(row().textContent),
    "the line shows the message's words without its markup"
  );
});
