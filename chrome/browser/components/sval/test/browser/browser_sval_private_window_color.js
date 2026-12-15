/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A private window wears Sval's private violet in its header and its
 * Workspace panel, with Sval's default transparency as every window has
 * it: a Workspace's colour and transparency never tint it, and neither does
 * the desktop's theme.
 */

const { SvalColor } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);
const { SvalDesktopTheme } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs"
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

/**
 * Opens a private window and checks that its header and its Workspace
 * panel show, in Sval's private violet.
 */
async function openVioletPrivateWindow() {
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
  Assert.ok(
    BrowserTestUtils.isVisible(doc.querySelector(".sval-panel")),
    "the Workspace panel shows"
  );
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
}

/**
 * Has the desktop's theme read from `path` for the rest of the task.
 *
 * @param {string} path A palette, or where none is.
 */
async function desktopThemeFrom(path) {
  await within(
    SvalDesktopTheme.setFileForTests(path),
    5000,
    "the theme being read"
  );
  atTaskEnd(() =>
    within(SvalDesktopTheme.setFileForTests(null), 5000, "the theme cleared")
  );
}

add_task(async function a_private_window_is_violet_at_the_default() {
  Assert.greater(
    SvalColor.transparencyOf(undefined),
    0,
    "a Workspace with no transparency of its own is see-through"
  );
  await desktopThemeFrom(tempPath("sval-no-desktop-theme", ".toml"));
  Assert.equal(SvalDesktopTheme.colors, null, "the desktop has no theme");
  await openVioletPrivateWindow();
});

add_task(async function a_private_window_is_violet_in_a_desktop_theme() {
  const path = tempPath("sval-desktop-theme", ".toml");
  await IOUtils.writeUTF8(
    path,
    'mode = "dark"\naccent = "#7aa2f7"\nbackground = "#1a1b26"\nforeground = "#a9b1d6"\n'
  );
  await desktopThemeFrom(path);
  Assert.ok(SvalDesktopTheme.colors, "the desktop has a theme");
  await openVioletPrivateWindow();
});
