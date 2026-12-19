/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The name of Windows' private browsing shortcut, and the replacement of one
 * made without it (`SvalPrivateShortcut`).
 */

const { MISNAMED, SvalPrivateShortcut } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPrivateShortcut.sys.mjs"
);

const CREATED_PREF = "browser.privacySegmentation.createdShortcut";

add_task(async function the_shortcuts_name_is_whole() {
  const strings = new Localization([
    "branding/brand.ftl",
    "browser/browser.ftl",
  ]);
  const name = await strings.formatValue("private-browsing-shortcut-text-2");
  Assert.ok(name, "the shortcut has a name");
  Assert.ok(!name.includes("{"), `"${name}" leaves no term undefined`);
});

add_task(async function a_misnamed_shortcut_is_made_again() {
  const programs = await IOUtils.createUniqueDirectory(
    PathUtils.tempDir,
    "sval-programs"
  );
  const kept = PathUtils.join(programs, "Sval.lnk");
  const misnamed = PathUtils.join(programs, MISNAMED);
  registerCleanupFunction(() => Services.prefs.clearUserPref(CREATED_PREF));
  Services.prefs.setBoolPref(CREATED_PREF, true);
  await IOUtils.writeUTF8(kept, "");

  await SvalPrivateShortcut.removeMisnamed(programs);
  Assert.ok(
    Services.prefs.getBoolPref(CREATED_PREF, false),
    "with no misnamed shortcut, one the person deleted stays deleted"
  );

  await IOUtils.writeUTF8(misnamed, "");
  await SvalPrivateShortcut.removeMisnamed(programs);
  Assert.ok(!(await IOUtils.exists(misnamed)), "the misnamed shortcut goes");
  Assert.ok(await IOUtils.exists(kept), "other shortcuts stay");
  Assert.ok(
    !Services.prefs.getBoolPref(CREATED_PREF, false),
    "Sval makes the shortcut again"
  );
});
