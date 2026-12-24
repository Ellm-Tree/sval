/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from linux_install_head.js */

/**
 * Sval's Linux packages put a symlink to Sval on the PATH, and their desktop
 * entries run it by name. Sval still knows itself when the desktop names it
 * the default browser, and chooses its installed entry.
 */

let gInstall;

add_setup(async function sval_is_chosen_in_the_desktop() {
  gInstall = await layOutInstall({ chosen: SVAL_ENTRY });
});

add_task(function sval_chosen_in_the_desktop_is_the_default() {
  Assert.ok(
    gInstall.shell.isDefaultBrowser(false),
    "Sval knows the desktop opens links in it"
  );
});

add_task(async function sval_s_own_button_chooses_the_installed_app() {
  gInstall.shell.setDefaultBrowser(false);
  const chosen = await IOUtils.readUTF8(gInstall.mimeApps);
  for (const type of [
    "x-scheme-handler/http",
    "x-scheme-handler/https",
    "application/xhtml+xml",
  ]) {
    Assert.ok(
      chosen.split("\n").includes(`${type}=${SVAL_ENTRY}`),
      `${type} opens in the installed Sval`
    );
  }
  Assert.ok(gInstall.shell.isDefaultBrowser(false), "Sval is the default");
});
