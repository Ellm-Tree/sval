/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * A launch reopens the last session's windows, each on the Workspace it
 * showed. The session store gives each window that Workspace only after the
 * window has started, so a window reopened at a launch waits for it, under
 * the launch's splash.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);

add_setup(failOnConsoleErrors);

/**
 * A window that opens beside another while the session is still being
 * reopened, as a launch's second window does, shows the splash and keeps
 * its panel from choosing until the session store has given it the
 * Workspace it showed. It then shows that Workspace, which is not the first
 * in the list.
 */
add_task(async function a_reopened_window_lands_on_the_workspace_it_showed() {
  const { ids } = await withSwitcherPanel({ tabUrl: TITLED_TAB_URL });
  const [, second] = ids.workspaces;
  let release = SvalWindowWorkspace.holdSessionReopenForTests();
  atTaskEnd(() => release?.());
  // Settles once a panel's start comes to wait on the session.
  const waiting = Promise.withResolvers();
  const { untilSessionReopened } = SvalWindowWorkspace;
  SvalWindowWorkspace.untilSessionReopened = function () {
    waiting.resolve();
    return untilSessionReopened.call(this);
  };
  atTaskEnd(() => {
    SvalWindowWorkspace.untilSessionReopened = untilSessionReopened;
  });

  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "the reopened window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  Assert.ok(
    win.document.getElementById("sval-launch-splash"),
    "the window opens under the launch's splash"
  );
  await within(
    Promise.race([waiting.promise, win.SvalPanel.started]),
    20_000,
    "the window's panel waiting on the session, or starting"
  );
  Assert.equal(
    SvalWindowWorkspace.of(win).id,
    null,
    "and shows no Workspace while the session is reopening"
  );

  // What `SessionStoreInternal.restoreWindow` gives the window.
  SvalSessionStore.setCustomWindowValue(win, CURRENT_WORKSPACE_KEY, second);
  release();
  release = null;
  await within(win.SvalPanel.started, 20_000, "the window's panel starting");
  Assert.equal(
    SvalWindowWorkspace.of(win).id,
    second,
    "the window shows the Workspace it showed before the launch"
  );
  await within(
    TestUtils.waitForCondition(
      () => !win.document.getElementById("sval-launch-splash"),
      "the splash goes"
    ),
    5_000,
    "the splash ending"
  );
});

/**
 * Once the session is reopened, a window opened beside another draws its
 * panel as it loads and shows no splash.
 */
add_task(async function a_new_window_after_the_launch_shows_no_splash() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  Assert.ok(
    !win.document.getElementById("sval-launch-splash"),
    "the window opens with no splash"
  );
});
