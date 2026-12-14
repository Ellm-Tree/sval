/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Sval started on a profile whose saved toolbar layout puts the header's own
 * buttons in the navigation toolbar. `BrowserGlue._onWindowsRestored` sets
 * up the install prompt and clearing data on quit in one run of calls, so an
 * error the layout causes there takes both away without a word.
 */

/* import-globals-from head.js */
/* import-globals-from sval_extension_notices_helpers.js */
/* import-globals-from sval_extension_install_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_extension_notices_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_extension_install_helpers.js",
  this
);

// Firefox keeps an internal address for each extension it has loaded
// (`UUIDMap` in Extension.sys.mjs), and a removed extension's place in the
// saved layout.
keepPrefs("extensions.webextensions.uuids", "browser.uiCustomization.state");

add_setup(function the_profile_has_the_old_layout() {
  const { placements } = JSON.parse(
    Services.prefs.getStringPref("browser.uiCustomization.state")
  );
  Assert.ok(
    placements["nav-bar"].includes("back-button"),
    "the saved layout puts Back in the navigation toolbar"
  );
});

add_task(async function an_extension_installs_through_its_prompt() {
  const id = "old-layout@sval.invalid";
  const shown = extensionsPanelShown();
  await installFromFile(xpiFor(id, "Old Layout"), id);
  await shown;
  Assert.ok(
    (await AddonManager.getAddonByID(id))?.isActive,
    "the extension is installed and on"
  );
});

add_task(function the_cache_is_to_be_cleared_on_quit() {
  // What `Sanitizer.onStartup` writes as it starts watching for the quit,
  // and clears from at the next start if the quit didn't finish.
  const pending = JSON.parse(
    Services.prefs.getStringPref("privacy.sanitize.pending", "[]")
  ).find(({ id }) => id === "shutdown");
  Assert.ok(
    pending?.itemsToClear.includes("cache"),
    "Sval is set to empty its cache as it quits"
  );
});
