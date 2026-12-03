/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings › Workspaces & Tabs › Idle tabs (archive controls spec §2): archiving
 * tabs in groups and splits waits for archiving in Workspaces and stays off
 * until the user turns it on, and archiving idle Peeks has its own box and
 * time there, gone from the Links pane.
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
 * Opens Settings on Workspaces once Idle tabs shows.
 *
 * @returns {Promise<Function>} which finds a setting's control by its id.
 */
async function openIdleTabs() {
  const { view } = await openPane(
    "workspaces",
    ({ view: v }) => v.setting("svalPeekArchive")?.checkVisibility(),
    "Idle tabs is showing in Workspaces"
  );
  return id => view.setting(id);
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
  const control = await openIdleTabs();
  const box = control("svalPeekArchive");
  const after = control("svalPeekArchiveAfter");
  Assert.ok(box.checked, "Archive idle Peeks starts checked");
  Assert.ok(!after.disabled, "with its time ready to change");
  await fieldDrawn(after);
  Assert.equal(after.value, "360", "showing 6 hours");
  Assert.deepEqual(
    [...fieldInner(after).options].map(option => option.value),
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

add_task(async function the_links_pane_no_longer_holds_the_peek_time() {
  const ui = await openSettings();
  await ui.view.show("links");
  await TestUtils.waitForCondition(
    () => ui.byId("sval-peek")?.checkVisibility(),
    "the Links pane is showing"
  );
  Assert.ok(
    !ui.byId("sval-peek-idle"),
    "a Peek's idle time is set only in Idle tabs"
  );
  await SvalSettingsTestUtils.closeAll();
});
