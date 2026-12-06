/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * A menu a dialog's page opens, such as a dropdown's list, is a popup of
 * that page, and wears the colour the window's own menus are in a coloured
 * Workspace (`sval-dialog.css`).
 */

const { openSvalDialog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDialog.sys.mjs"
);
const { SvalMenu } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenu.sys.mjs"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await solidWindows();
});

/**
 * The colour `value` paints in `doc`, as `getComputedStyle` writes it.
 *
 * @param {Document} doc
 * @param {string} value A CSS colour or `var()`.
 * @returns {string}
 */
function painted(doc, value) {
  const probe = doc.createElementNS("http://www.w3.org/1999/xhtml", "div");
  probe.style.backgroundColor = value;
  doc.documentElement.append(probe);
  const color = doc.defaultView.getComputedStyle(probe).backgroundColor;
  probe.remove();
  return color;
}

add_task(async function a_dialogs_dropdown_wears_the_workspace_colour() {
  const shown = SvalPanel._tintArgs ?? [null];
  atTaskEnd(() => SvalPanel._applyWindowTint(...shown));
  SvalPanel._applyWindowTint("orange", 0);
  const answer = openSvalDialog(window, {
    title: "Pick one",
    body: "A dropdown in a dialog.",
    primary: "OK",
  });
  const { doc, dialog } = await openedSvalDialog();
  atTaskEnd(async () => {
    doc.defaultView.close();
    await within(answer, 10_000, "the dialog's answer");
  });
  Assert.ok(
    doc.documentElement.hasAttribute("data-sval-tint"),
    "the dialog wears the window's colour"
  );
  // A dropdown's list in the dialog's page, as a select whose choices carry
  // icons opens (`sval-select`).
  const menu = SvalMenu.create(doc, {
    name: "sval-test-dialog-list",
    list: true,
    transient: true,
    items: ["One", "Two", "Three"].map(label => ({ id: label, label })),
  });
  const popup = menu.popup;
  const opened = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  menu.openFrom(dialog);
  await within(opened, 10_000, "the dropdown's list showing");
  atTaskEnd(async () => {
    if (popup.state === "open") {
      const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
      popup.hidePopup();
      await within(hidden, 10_000, "the list hiding");
    }
  });
  const content = popup.shadowRoot.querySelector('[part~="content"]');
  const fill = doc.defaultView.getComputedStyle(content).backgroundColor;
  Assert.equal(
    fill,
    painted(document, "var(--sval-menu-bg)"),
    "its list is the colour of the window's own menus"
  );
  Assert.notEqual(
    fill,
    painted(doc, "var(--sval-raised)"),
    "and not Sval's colour for a window with none"
  );
});
