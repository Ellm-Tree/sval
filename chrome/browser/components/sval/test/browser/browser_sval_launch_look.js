/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * A launch's window wears the look of the Workspace the user was last in
 * from its first paint, before its panel has read the tree. The window the
 * user is in keeps that look, and a window that paints it shows it until its
 * panel draws its own Workspace's.
 */

add_setup(solidWindows);

/**
 * Colours the Workspace this window shows and waits for the window to wear
 * it.
 *
 * @param {string} color A preset colour.
 * @returns {Promise<string>} the Workspace's id.
 */
async function colourShownWorkspace(color) {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const id = SvalPanel._workspace.id;
  const before = SvalPanel.workspaceColor(id);
  const emoji = SvalPanel.nodes[id]?.emoji ?? null;
  registerCleanupFunction(() =>
    SvalPanel.engine.mutate({
      kind: "setAppearance",
      id,
      color: before,
      emoji,
      now: Date.now(),
    })
  );
  await SvalPanel.engine.mutate({
    kind: "setAppearance",
    id,
    color,
    emoji,
    now: Date.now(),
  });
  await SvalPanel.refresh();
  Assert.equal(SvalPanel.windowColor, color, "the window wears the colour");
  return id;
}

/**
 * Brings `win` to the front and waits until it is the active window.
 *
 * @param {Window} win
 */
async function bringToFront(win) {
  win.focus();
  await within(
    TestUtils.waitForCondition(
      () => Services.focus.activeWindow === win,
      "the window is in front"
    ),
    10_000,
    "the window taking focus"
  );
}

add_task(async function a_window_paints_the_look_the_user_was_in() {
  // A launch's window paints the kept look before the window tracker tracks
  // it (`SvalWindow.mount`), so its panel hears `activate` before the
  // tracker does. Tracking this window again gives it that order.
  BrowserWindowTracker.untrackForTestsOnly(window);
  BrowserWindowTracker.track(window);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  try {
    await within(win.SvalPanel.started, 20_000, "its panel starting");
    await colourShownWorkspace("cyan");
    await bringToFront(window);
    // What a launch's window paints before its panel has drawn. The window
    // keeps its look once its activation is done.
    await TestUtils.waitForCondition(() => {
      win.SvalPanel.paintKeptLook();
      return win.SvalPanel.windowColor === "cyan";
    }, "the kept look is the one the user's window wore");
    Assert.ok(
      win.document.documentElement.hasAttribute("data-sval-tint"),
      "and the window shows it"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the new window closing"
    );
  }
});

add_task(async function a_window_on_a_tree_in_memory_keeps_no_look() {
  await colourShownWorkspace("purple");
  await bringToFront(window);
  const priv = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    15_000,
    "a private window opening"
  );
  try {
    await within(priv.SvalPanel.started, 20_000, "its panel starting");
    await bringToFront(priv);
    priv.SvalPanel._applyWindowTint("orange", 0);
    SvalPanel.paintKeptLook();
    Assert.equal(
      SvalPanel.windowColor,
      "purple",
      "the kept look is still the user's own window's"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(priv),
      10_000,
      "the private window closing"
    );
  }
});
