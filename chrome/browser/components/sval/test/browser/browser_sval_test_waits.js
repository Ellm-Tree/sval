/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What head.js gives every browser test's waits and look checks: a wait
 * that runs out reports its window, and two lengths match within each
 * platform's rounding.
 */

add_task(async function a_wait_that_runs_out_reports_its_window() {
  gURLBar.inputField.focus();
  atTaskEnd(() => gBrowser.selectedBrowser.focus());
  const field = Services.focus.focusedElement;
  const reports = [];
  for (const wait of [
    within(new Promise(() => {}), 10, "the step"),
    TestUtils.waitForCondition(() => false, "the poll", 10, 2),
  ]) {
    const error = await wait.then(
      () => null,
      e => e
    );
    const [, state] = error.message.split("; at the timeout: ");
    reports.push(JSON.parse(state));
  }
  for (const report of reports) {
    Assert.ok(
      report.focus.startsWith(`${field.localName}#${field.id}`),
      "the focused element"
    );
    Assert.equal(typeof report.active, "boolean", "whether it was active");
    Assert.deepEqual(
      report.window,
      [screenX, screenY, outerWidth, outerHeight],
      "the window's place and size"
    );
    Assert.equal(report.scale, devicePixelRatio, "the display scale");
    Assert.deepEqual(report.open, [], "no popup open");
    Assert.equal(report.windows, 1, "and the count of windows");
    Assert.ok("hover" in report, "with what the pointer was over");
  }
});

add_task(async function lengths_match_within_a_platforms_rounding() {
  Assert.ok(lengthsMatch(10, 11.6), "a device pixel or two apart");
  Assert.ok(lengthsMatch(11.6, 10), "either way round");
  Assert.ok(!lengthsMatch(10, 13), "and no further");
});
