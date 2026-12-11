/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * An agent's window and a Peek each carry a window class of their own, which
 * Linux gives the window manager, so a user's rule there can place them.
 * The user's own windows carry none, and keep the application's.
 */

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const { WINDOW_CLASSES } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWindow.sys.mjs"
);

/**
 * @param {Window} win
 * @returns {string|null} the window class `win` carries.
 */
const classOf = win => win.document.documentElement.getAttribute("windowclass");

add_task(async function an_agents_window_carries_the_agent_class() {
  const { win } = await agentSetup();
  Assert.equal(classOf(win), WINDOW_CLASSES.agent, "the agent's window");
  Assert.equal(classOf(window), null, "the user's window");
});

add_task(async function a_peek_carries_the_peek_class() {
  const opened = BrowserTestUtils.waitForNewWindow({
    url: BROWSER_NEW_TAB_URL,
  });
  SvalPeek.openEmpty(window);
  const win = await within(opened, 20_000, "the Peek");
  Assert.equal(classOf(win), WINDOW_CLASSES.peek, "the Peek");
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing");
});

add_task(async function a_new_window_carries_none() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "the new window"
  );
  Assert.equal(classOf(win), null, "the user's new window");
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
});
