/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

const { Sanitizer } = ChromeUtils.importESModule(
  "resource:///modules/Sanitizer.sys.mjs"
);

do_get_profile();

/** The items Sanitizer clears at shutdown, read as it reads them. */
const itemsClearedOnQuit = () => {
  const branch = Services.prefs.getBranch(Sanitizer.PREF_SHUTDOWN_BRANCH);
  return Object.keys(Sanitizer.items).filter(name => {
    try {
      return branch.getBoolPref(name);
    } catch {
      return false;
    }
  });
};

add_task(function quitting_clears_the_cache_and_nothing_else() {
  Assert.ok(
    Services.prefs.getBoolPref("privacy.sanitize.sanitizeOnShutdown"),
    "Sval clears data as it closes"
  );
  // The migration runs at the start of every shutdown clear, so the items
  // it leaves are the ones that clear.
  Sanitizer.maybeMigratePrefs("clearOnShutdown");
  Assert.deepEqual(
    itemsClearedOnQuit(),
    ["cache"],
    "Only the cache clears, so sign-ins and history stay"
  );
});
