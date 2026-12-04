/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * How Sval's tests reach the toolbar (`SvalToolbar`): where its controls
 * stand, which ones have left for », and » itself. Tests ask these rather
 * than the toolbar's own boxes, so its insides can change under them.
 */

ChromeUtils.defineESModuleGetters(this, {
  SvalToolbar: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
});

/**
 * The boxes a window's toolbar controls stand in: the toolbar, wherever it
 * stands, and the records, in the row or the panel's footer.
 *
 * @param {Window} win
 * @returns {Element[]}
 */
function headerBoxes(win) {
  const doc = win.document;
  return ["sval-toolbar", "sval-toolbar-records"]
    .map(id => doc.getElementById(id))
    .filter(Boolean);
}

/**
 * Whether `node` stands in `win`'s toolbar, wherever the toolbar is drawn.
 *
 * @param {Window} win
 * @param {Element} node
 * @returns {boolean}
 */
function inHeader(win, node) {
  return headerBoxes(win).some(box => box.contains(node));
}

/**
 * The row above the page while the toolbar stands there, or null.
 *
 * @param {Window} win
 * @returns {Element|null}
 */
function headerRow(win) {
  const host = win.document.getElementById("sval-toolbar-host");
  return host && !host.hidden ? host : null;
}

/**
 * Waits for `win`'s toolbar to fit its width.
 *
 * @param {Window} win
 */
async function toolbarFitted(win) {
  await within(SvalToolbar.fitted(win), 10_000, "the toolbar fitting");
}

/**
 * Whether control `id` has left `win`'s toolbar for », or for the site
 * menu.
 *
 * @param {Window} win
 * @param {string} id
 * @returns {boolean}
 */
function hasLeft(win, id) {
  return SvalToolbar.hasLeft(win, id);
}

/**
 * @param {Window} win
 * @returns {Element} The toolbar's ».
 */
function overflowButton(win) {
  return win.document.getElementById("sval-overflow-button");
}

/**
 * Opens » in `win` and closes it when the task ends.
 *
 * @param {Window} win
 * @returns {Promise<Element>} The panel » opened.
 */
async function openOverflow(win) {
  const panel = win.document.getElementById("widget-overflow");
  await within(SvalToolbar.openOverflow(win), 10_000, "» opening");
  atTaskEnd(async () => {
    if (panel.state !== "closed") {
      const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
      win.PanelMultiView.hidePopup(panel);
      await within(hidden, 10_000, "» closing");
    }
  });
  return panel;
}
