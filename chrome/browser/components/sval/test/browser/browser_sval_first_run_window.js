/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * First run and the window behind it. The launch splash stands behind the
 * dialog until "A few more things", whose choices change the window, and
 * fades there. The dialog takes its own presses, where the splash would
 * make them presses on the window's titlebar on Windows. The dialog is
 * modal, so the window's own buttons take no clicks, and the card's Quit
 * Sval asks Sval to quit.
 */

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_first_run_helpers.js */
/* import-globals-from sval_first_run_dialog_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_dialog_helpers.js",
  this
);

const { showLaunchSplash } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWindow.sys.mjs"
);

const splash = () => document.getElementById("sval-launch-splash");

add_task(async function first_run_over_the_launch_splash() {
  keepFirstRunPrefs();
  const doc = await firstRunShown();
  // The launch's window put the splash up; a run whose harness ended it
  // first puts it back, as the launch left it.
  if (!splash()) {
    showLaunchSplash(window);
  }

  Assert.equal(
    dragging(document.getElementById("window-modal-dialog")),
    "no-drag",
    "the dialog takes its own presses over the splash"
  );

  await continueUntil(doc, STEPS.search);
  Assert.ok(splash(), "the splash stands behind the steps before");

  await continueUntil(doc, STEPS.more);
  await TestUtils.waitForCondition(
    () => !splash(),
    "the splash fades at A few more things"
  );

  // Quit Sval asks Sval to quit.
  const asked = Promise.withResolvers();
  const onQuit = subject => {
    // Kept from quitting the test's browser, as anything that refuses a
    // quit keeps it (`canQuitApplication`).
    subject.QueryInterface(Ci.nsISupportsPRBool).data = true;
    asked.resolve();
  };
  Services.obs.addObserver(onQuit, "quit-application-requested");
  registerCleanupFunction(() =>
    Services.obs.removeObserver(onQuit, "quit-application-requested")
  );

  await clickOn(button(doc, "quit"), "Quit Sval");
  await within(asked.promise, 5_000, "Sval asked to quit");
  Assert.ok(gDialogBox.isOpen, "first run stays open once the quit is kept");

  await finishFirstRun(doc);
});
