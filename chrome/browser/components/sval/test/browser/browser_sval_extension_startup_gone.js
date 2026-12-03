/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * An extension's startup that reaches a process after the extension's data
 * has gone from it logs nothing (extension-startup-without-data.patch).
 *
 * A content process marked dead stops getting shared data updates but still
 * gets broadcasts until its channel closes, and the parent process handles
 * its own copy of a broadcast a turn later. Either can be handed
 * `Extension:Startup` for an extension whose data it does not hold.
 */

add_setup(function () {
  failOnConsoleErrors();
});

add_task(async function a_startup_for_an_extension_gone_logs_nothing() {
  const { ppmm } = Services;
  let parent;
  for (let i = 0; i < ppmm.childCount; i++) {
    const child = ppmm.getChildAt(i);
    if (child.osPid === Services.appinfo.processID) {
      parent = child;
    }
  }
  Assert.ok(parent, "the parent process has a process message manager");

  const answered = new Promise(resolve => {
    const listener = message => {
      if (message.target === parent) {
        ppmm.removeMessageListener("Extension:StartupComplete", listener);
        resolve();
      }
    };
    ppmm.addMessageListener("Extension:StartupComplete", listener);
  });
  parent.sendAsyncMessage("Extension:Startup", "gone@sval.invalid");
  // The process answers after it has logged any error it met.
  await within(answered, 10_000, "the process handling the startup");
});
