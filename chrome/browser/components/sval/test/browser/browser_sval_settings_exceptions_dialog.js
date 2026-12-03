/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Privacy and protection's HTTPS-Only exceptions open Firefox's Exceptions
 * dialog over Settings. The dialog fills its text and list after the box
 * first measures it, and its box grows to hold them, so its buttons stay
 * on the card. Its address field is drawn as Sval's other dialog fields
 * are, focused as it opens.
 */

/* import-globals-from head.js */

const EXCEPTIONS =
  "chrome://browser/content/preferences/dialogs/permissions.xhtml";

/**
 * The colour `value` resolves to in `win`'s document.
 *
 * @param {Window} win
 * @param {string} value A CSS colour, such as `var(--sval-dialog-field)`.
 * @returns {string}
 */
function resolved(win, value) {
  const probe = win.document.createElementNS(
    "http://www.w3.org/1999/xhtml",
    "div"
  );
  probe.style.color = value;
  win.document.documentElement.append(probe);
  const color = win.getComputedStyle(probe).color;
  probe.remove();
  return color;
}

add_task(async function the_exceptions_dialog_holds_its_buttons() {
  const ui = await openSvalSettings();
  await ui.view.show("privacy");
  let button;
  await within(
    TestUtils.waitForCondition(() => {
      button = ui.view.setting("httpsOnlyExceptionButton");
      return button?.checkVisibility() && !button.disabled;
    }, "Manage exceptions shows, enabled"),
    10_000,
    "the HTTPS-Only exceptions button"
  );
  button.click();

  let dialog;
  atTaskEnd(() => dialog?.close());
  await within(
    TestUtils.waitForCondition(() => {
      dialog = ui.page.gSubDialog._topDialog;
      const doc = dialog?._frame.contentDocument;
      return (
        doc?.documentURI == EXCEPTIONS &&
        doc.readyState == "complete" &&
        !!doc.mozSubdialogReady
      );
    }, "the Exceptions dialog loads"),
    10_000,
    "the Exceptions dialog loading"
  );
  const win = dialog._frame.contentWindow;
  const doc = win.document;
  await within(doc.mozSubdialogReady, 10_000, "the dialog filling itself");

  const page = doc.documentElement;
  Assert.lessOrEqual(
    page.scrollHeight,
    win.innerHeight,
    "the box holds everything the dialog shows"
  );
  const accept = doc.querySelector("dialog").getButton("accept");
  Assert.ok(accept.checkVisibility(), "Save Changes shows");
  Assert.lessOrEqual(
    accept.getBoundingClientRect().bottom,
    win.innerHeight,
    "Save Changes lies on the card"
  );

  const field = doc.getElementById("url");
  Assert.equal(doc.activeElement, field, "the address field has focus");
  const style = win.getComputedStyle(field);
  Assert.equal(
    style.backgroundColor,
    resolved(win, "var(--sval-dialog-field)"),
    "the field has Sval's field fill"
  );
  Assert.equal(
    style.borderTopColor,
    resolved(win, "var(--sval-dialog-focus)"),
    "and its edge lights while it has focus"
  );

  const closed = BrowserTestUtils.waitForEvent(win, "unload");
  dialog.close();
  await within(closed, 10_000, "the Exceptions dialog closing");
  BrowserTestUtils.removeTab(ui.tab);
});
