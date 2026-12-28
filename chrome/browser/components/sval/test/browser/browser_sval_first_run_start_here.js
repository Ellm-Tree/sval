/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_first_run_helpers.js */
/* import-globals-from sval_first_run_scenario_helpers.js */

for (const helpers of [
  "sval_first_run_helpers.js",
  "sval_first_run_scenario_helpers.js",
]) {
  Services.scriptloader.loadSubScript(
    getRootDirectory(gTestPath) + helpers,
    this
  );
}

/**
 * I use Sval on another device, with a folder no device has synced to: the
 * folder step says so, and Start syncing here sets this device up as the first to
 * sync through it.
 */
add_task(async function an_empty_folder_starts_a_new_sync() {
  keepFirstRunChoices();
  const { MockFilePicker } = SpecialPowers;
  MockFilePicker.init(window.browsingContext);
  registerCleanupFunction(() => MockFilePicker.cleanup());
  const folder = await makeTempDir("sval-fr-start-here");
  const doc = await firstRunShown();

  await choosePath(doc, "join", STEPS.joinFolder);
  const section = shownSection(doc);
  const nothing = section.querySelector(".sval-fr-empty");
  const inICloud = PathUtils.join(
    await makeTempDir("sval-fr-icloud"),
    "Mobile Documents",
    "com~apple~CloudDocs",
    "Sval"
  );
  await IOUtils.makeDirectory(inICloud);
  MockFilePicker.useDirectory(inICloud);
  section.querySelector(".sval-fr-choose-folder").click();
  await TestUtils.waitForCondition(
    () => nothing.dataset.said === "icloud",
    "an iCloud Drive folder's files may still be downloading"
  );
  Assert.ok(button(doc, "continue").disabled, "no code step follows");
  await settled(doc);
  button(doc, "change-empty").click();
  MockFilePicker.useDirectory(folder);
  section.querySelector(".sval-fr-choose-folder").click();
  await TestUtils.waitForCondition(
    () => nothing.dataset.said === "empty",
    "the step says the folder holds no Workspaces"
  );
  Assert.ok(button(doc, "continue").disabled, "nor for any other folder");
  await settled(doc);
  button(doc, "start-here").click();
  Assert.notEqual(shownStep(doc), STEPS.joinFolder, "the new path follows");
  await finishFirstRun(doc, {
    [STEPS.welcome]: () =>
      Assert.ok(
        button(doc, "set-up-sync").hidden,
        "the welcome has no sync left to set up"
      ),
  });

  Assert.equal(SvalPanel.sharedRootSetting(), folder, "the folder is kept");
  Assert.equal(
    (await SvalIdentity.syncKey()).state,
    SvalIdentity.SYNC_KEY_STATES.present,
    "with a sync key made"
  );
  Assert.equal((await workspacesInEngine()).length, 1, "and one Workspace");
  const synced = PathUtils.join(folder, "sval", "ws");
  await TestUtils.waitForCondition(
    async () =>
      (await IOUtils.exists(synced)) &&
      !!(await IOUtils.getChildren(synced)).length,
    "which syncs to the folder"
  );
  await closeTheBackup();
});
