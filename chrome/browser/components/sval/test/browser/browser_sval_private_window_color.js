/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A private window wears Sval's private violet in its header and its
 * Workspace panel, with Sval's default transparency as every window has
 * it: a Workspace's colour and transparency never tint it.
 */

const { SvalColor } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);

/** Sval's private violet (`sval-header.css`). */
const PRIVATE_VIOLET = [26, 14, 69, 1];

/**
 * @param {string} color
 * @returns {number[]} its channels, rounded.
 */
function rgba(color) {
  const { r, g, b, a } = InspectorUtils.colorToRGBA(color);
  return [r, g, b].map(Math.round).concat(+a.toFixed(3));
}

add_task(async function a_private_window_is_violet_at_the_default() {
  Assert.greater(
    SvalColor.transparencyOf(undefined),
    0,
    "a Workspace with no transparency of its own is see-through"
  );
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the private window closing"
    )
  );
  await within(win.SvalPanel.started, 10_000, "the private panel's startup");
  const doc = win.document;
  for (const [what, el] of [
    ["header", doc.getElementById("navigator-toolbox")],
    ["Workspace panel", doc.querySelector(".sval-panel")],
  ]) {
    // The header fades its colour in (`sval-header.css`).
    await within(
      Promise.all(el.getAnimations().map(animation => animation.finished)),
      5_000,
      `the ${what}'s colour settling`
    );
    Assert.deepEqual(
      rgba(win.getComputedStyle(el).backgroundColor),
      PRIVATE_VIOLET,
      `the ${what} is Sval's private violet`
    );
  }
});
