/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings › Tabs › Idle tabs (archive controls spec §2): archiving tabs in
 * groups and splits waits for archiving in Workspaces and stays off until
 * the user turns it on. Archiving idle Peeks has its own box and time in
 * Links, under the Peek switch.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { AUTO_ARCHIVE_PREF, GROUPS_AND_SPLITS_PREF } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
  );
const { IDLE_PREF: PEEK_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

add_setup(async function () {
  // Every task starts from Sval's defaults, and leaves them as it found them.
  for (const pref of [AUTO_ARCHIVE_PREF, GROUPS_AND_SPLITS_PREF, PEEK_PREF]) {
    Services.prefs.clearUserPref(pref);
  }
  registerCleanupFunction(() => {
    for (const pref of [AUTO_ARCHIVE_PREF, GROUPS_AND_SPLITS_PREF, PEEK_PREF]) {
      Services.prefs.clearUserPref(pref);
    }
  });
});

/**
 * Opens Settings on Tabs once Idle tabs shows.
 *
 * @returns {Promise<Function>} which finds a setting's control by its id.
 */
async function openIdleTabs() {
  const { view } = await openPane(
    "tabs",
    ({ view: v }) => v.setting("svalAutoArchive")?.checkVisibility(),
    "Idle tabs is showing in Tabs"
  );
  return id => view.setting(id);
}

/**
 * Opens Settings on Links once the Peeks' archive row shows.
 *
 * @returns {Promise<object>} `{ view, control }`, `control` finding a
 *   setting's control by its id.
 */
async function openIdlePeeks() {
  const { view } = await openPane(
    "links",
    ({ view: v }) => v.setting("svalPeekArchive")?.checkVisibility(),
    "Archive idle Peeks is showing in Links"
  );
  return { view, control: id => view.setting(id) };
}

add_task(async function groups_and_splits_wait_for_workspace_archiving() {
  Assert.equal(
    Services.prefs.getBoolPref(GROUPS_AND_SPLITS_PREF),
    false,
    "tabs in groups and splits are left alone by default"
  );
  const control = await openIdleTabs();
  const groups = control("svalArchiveGroupsAndSplits");
  Assert.ok(!groups.checked, "the box starts clear");
  Assert.ok(groups.disabled, "and waits for archiving in Workspaces");

  control("svalAutoArchive").click();
  await TestUtils.waitForCondition(
    () => !groups.disabled,
    "turning on archiving in Workspaces lets the box be checked"
  );
  Assert.equal(
    Services.prefs.getBoolPref(GROUPS_AND_SPLITS_PREF),
    false,
    "and turns on nothing for groups and splits by itself"
  );

  groups.click();
  await TestUtils.waitForCondition(
    () => Services.prefs.getBoolPref(GROUPS_AND_SPLITS_PREF),
    "checking the box archives tabs in groups and splits"
  );
  groups.click();
  await TestUtils.waitForCondition(
    () => !Services.prefs.getBoolPref(GROUPS_AND_SPLITS_PREF),
    "clearing it leaves them alone again"
  );

  control("svalAutoArchive").click();
  await TestUtils.waitForCondition(
    () => groups.disabled,
    "turning off archiving in Workspaces disables the box again"
  );
  await SvalSettingsTestUtils.closeAll();
});

add_task(async function a_setting_changed_elsewhere_shows_at_once() {
  const control = await openIdleTabs();
  Services.prefs.setStringPref(AUTO_ARCHIVE_PREF, "24h");
  Services.prefs.setBoolPref(GROUPS_AND_SPLITS_PREF, true);
  await TestUtils.waitForCondition(
    () =>
      control("svalArchiveGroupsAndSplits").checked &&
      !control("svalArchiveGroupsAndSplits").disabled,
    "a synced choice shows in the open page"
  );
  await SvalSettingsTestUtils.closeAll();
});

add_task(async function idle_peeks_have_their_own_box_and_time() {
  Assert.equal(
    Services.prefs.getIntPref(PEEK_PREF),
    360,
    "an idle Peek is archived after 6 hours by default"
  );
  const { control } = await openIdlePeeks();
  const box = control("svalPeekArchive");
  const after = control("svalPeekArchiveAfter");
  Assert.ok(box.checked, "Archive idle Peeks starts checked");
  Assert.ok(!after.disabled, "with its time ready to change");
  await fieldDrawn(after);
  Assert.equal(after.value, "360", "showing 6 hours");
  Assert.deepEqual(
    after.choices.map(([value]) => value),
    ["60", "360", "1440", "10080"],
    "the times on offer, and Never left to the box"
  );

  await pickOption(after, "1440");
  Assert.equal(
    Services.prefs.getIntPref(PEEK_PREF),
    1440,
    "a pick writes the Peek's time"
  );

  box.click();
  await TestUtils.waitForCondition(
    () => Services.prefs.getIntPref(PEEK_PREF) === 0,
    "clearing the box keeps idle Peeks open"
  );
  await TestUtils.waitForCondition(
    () => after.disabled,
    "and the time waits for the box"
  );

  box.click();
  await TestUtils.waitForCondition(
    () => Services.prefs.getIntPref(PEEK_PREF) === 360,
    "checking it again chooses 6 hours"
  );
  await TestUtils.waitForCondition(
    () => !after.disabled,
    "and the time can be changed"
  );
  await SvalSettingsTestUtils.closeAll();
});

add_task(async function the_peeks_archive_is_set_in_links_alone() {
  const { view } = await openIdlePeeks();
  for (const id of ["svalPeekArchive", "svalPeekArchiveAfter"]) {
    Assert.equal(
      view.sectionOf(view.setting(id)),
      "svalLinksApps",
      `${id} is under Links from other apps`
    );
    Assert.ok(
      !view.settingIds("svalTabArchive").includes(id),
      `and Idle tabs holds no ${id}`
    );
  }
  Assert.ok(
    !view
      .section("svalTabArchive")
      .querySelector(`#sval-setting-svalPeekArchive`),
    "shown or hidden"
  );
  await SvalSettingsTestUtils.closeAll();
});
