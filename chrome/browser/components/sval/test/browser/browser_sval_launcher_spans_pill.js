/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

/**
 * Typed into the header's address pill, the Launcher's list drops under
 * the whole pill, from Navigation's start to the page's buttons' end, in a
 * wide window and a small one.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);

const PILL_PAGE = "https://example.com/";

add_setup(failOnConsoleErrors);

add_setup(function () {
  registerCleanupFunction(async () => {
    await within(
      SvalLauncherTestUtils.close(window),
      10_000,
      "the address bar's view closing"
    );
    gURLBar.handleRevert();
  });
});

/**
 * Types into the pill and checks the list's edges against the pill's.
 *
 * @param {string} what The window, for the messages.
 */
async function listSpansThePill(what) {
  await BrowserTestUtils.withNewTab(PILL_PAGE, async () => {
    gURLBar.focus();
    await within(
      SvalLauncherTestUtils.search(window, "cnn"),
      10_000,
      "the Launcher's list"
    );
    atTaskEnd(() =>
      within(SvalLauncherTestUtils.close(window), 10_000, "the list closing")
    );
    Assert.ok(
      !gURLBar.hasAttribute("sval-launcher-floating"),
      "the list drops in place"
    );
    const list = SvalLauncherTestUtils.card(window).getBoundingClientRect();
    const pill = document
      .getElementById("sval-header-pill")
      .getBoundingClientRect();
    sameLength(
      list.left,
      pill.left,
      `${what}: the list starts where the pill does`
    );
    sameLength(list.width, pill.width, `${what}: and is as wide`);
  });
}

add_task(async function the_list_spans_the_pill() {
  await listSpansThePill("a wide window");
});

add_task(async function the_list_spans_the_pill_in_a_small_window() {
  await moveWindowOnScreen(window);
  const { outerWidth, outerHeight } = window;
  atTaskEnd(async () => {
    window.resizeTo(outerWidth, outerHeight);
    await windowStill(window);
    await toolbarFitted(window);
  });
  window.resizeTo(560, 520);
  await windowStill(window);
  await toolbarFitted(window);
  Assert.lessOrEqual(window.outerWidth, 600, "the window is small");
  await listSpansThePill("a small window");
});
