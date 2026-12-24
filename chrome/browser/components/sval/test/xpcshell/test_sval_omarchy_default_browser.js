/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from linux_install_head.js */

/**
 * Omarchy's list for Hyprland sends every web link to omarchy-browser.desktop,
 * which opens the browser mimeapps.list names. Sval follows that choice, and
 * making Sval the default there changes it.
 */
add_task(async function sval_becomes_the_default_on_omarchy() {
  const { shell } = await layOutInstall({
    chosen: "other-browser.desktop",
    others: ["other-browser", "omarchy-browser"],
    desktop: "Hyprland",
    desktopChosen: "omarchy-browser.desktop",
  });
  Assert.ok(
    !shell.isDefaultBrowser(false),
    "another browser is chosen, so Sval isn't the default"
  );
  shell.setDefaultBrowser(false);
  Assert.ok(
    shell.isDefaultBrowser(false),
    "Sval is the default once it is chosen"
  );
});
