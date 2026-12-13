/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What head.js gives every browser test's waits, look checks and clicks: a
 * wait that runs out reports its window, two lengths match within each
 * platform's rounding, and a click or a key lands or says what stood in
 * its way.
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

add_task(async function a_click_lands_or_names_what_is_in_its_way() {
  const html = "http://www.w3.org/1999/xhtml";
  const box = document.createElementNS(html, "div");
  box.style.cssText = "position: fixed; left: 200px; top: 200px; z-index: 9";
  const button = document.createElementNS(html, "button");
  button.id = "test-click-target";
  button.textContent = "Target";
  button.style.cssText = "width: 80px; height: 30px";
  box.append(button);
  document.documentElement.append(box);
  atTaskEnd(() => box.remove());
  let clicks = 0;
  button.addEventListener("click", () => clicks++);

  await clickOn(button, "the button");
  Assert.equal(clicks, 1, "a button a person could click is clicked");

  const cover = document.createElementNS(html, "div");
  cover.id = "test-click-cover";
  cover.style.cssText = "position: absolute; inset: 0";
  box.append(cover);
  const covered = await clickOn(button, "the button").then(
    () => null,
    e => e
  );
  Assert.ok(
    covered?.message.includes(
      '"inTheWay":"div#test-click-cover is at its centre"'
    ),
    "a covered button fails the click, naming what covers it"
  );
  Assert.equal(clicks, 1, "and nothing is clicked");
  cover.remove();

  const popup = document.createXULElement("panel");
  popup.setAttribute("noautohide", "true");
  const inPopup = document.createElementNS(html, "button");
  inPopup.textContent = "Target";
  inPopup.style.cssText = "width: 80px; height: 30px";
  inPopup.addEventListener("click", () => clicks++);
  popup.append(inPopup);
  document.getElementById("mainPopupSet").append(popup);
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  popup.openPopupAtScreen(
    window.mozInnerScreenX + 300,
    window.mozInnerScreenY + 300,
    false
  );
  atTaskEnd(async () => {
    const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
    popup.hidePopup();
    await within(hidden, 10_000, "the popup closing");
    popup.remove();
  });
  await within(shown, 10_000, "the popup opening");
  await clickOn(inPopup, "the popup's button");
  Assert.equal(clicks, 2, "a button in an open popup is clicked");
});

add_task(async function a_key_lands_or_names_where_the_focus_was() {
  const field = gURLBar.inputField;
  field.focus();
  atTaskEnd(() => gBrowser.selectedBrowser.focus());
  let keys = 0;
  const count = () => keys++;
  field.addEventListener("keydown", count);
  atTaskEnd(() => field.removeEventListener("keydown", count));

  await keyOn(field, "KEY_Shift", "the address field");
  Assert.equal(keys, 1, "a key reaches the element that has the focus");
  await keyOn(window, "KEY_Shift", "the window");
  Assert.equal(keys, 2, "and a key for the window goes where the focus is");

  gBrowser.selectedBrowser.focus();
  const elsewhere = await keyOn(field, "KEY_Shift", "the address field").then(
    () => null,
    e => e
  );
  Assert.ok(
    elsewhere?.message.includes('"inTheWay":"the focus is on browser#'),
    "with the focus elsewhere the key fails, naming where it was"
  );
  Assert.equal(keys, 2, "and no key is sent");
});

/**
 * A popup still open when a file ends, as a failed task leaves a menu, is
 * closed by Known Good's pass after the file's cleanups: left open, it would
 * take the next file's first Escape or click. This is the file's last task,
 * and its check runs after that pass, which head.js registered first.
 */
add_task(async function a_popup_left_open_is_closed_when_the_file_ends() {
  const popup = document.createXULElement("panel");
  popup.id = "test-left-open";
  popup.setAttribute("noautohide", "true");
  popup.append(document.createXULElement("label"));
  document.getElementById("mainPopupSet").append(popup);
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  popup.openPopupAtScreen(
    window.mozInnerScreenX + 300,
    window.mozInnerScreenY + 300,
    false
  );
  await within(shown, 10_000, "the popup opening");
  registerCleanupFunction(() =>
    registerCleanupFunction(() => {
      Assert.equal(popup.state, "closed", "the popup left open is closed");
      popup.hidePopup();
      popup.remove();
    })
  );
});
