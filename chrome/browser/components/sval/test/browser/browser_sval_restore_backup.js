/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * Restore from Backup… (local-copy spec §4.8): the dialog offers the
 * profile's backups of the Workspaces, restoring one puts the window's
 * Workspace back as the backup holds it, and the dialog for a copy that does
 * not open offers the same.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

const { SvalBackups, STATES } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalBackups.sys.mjs"
);
const { SvalCritical } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCritical.sys.mjs"
);
const { RESTORE_BACKUP_MENU_ITEM_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBar.sys.mjs"
);

/**
 * The fixture's workspace saved, and no backup yet: the next save takes one
 * of the fixture as saved.
 *
 * @returns {Promise<object>} `withFreshPanel`'s result.
 */
async function aBackupOfTheFixture() {
  const fixture = await withFreshPanel();
  // Deleting the backups saves the fixture, and the next save backs up the
  // fixture as saved.
  await fixture.engine.removeBackups(SvalTree.SYNC_DOCUMENT);
  atTaskEnd(() => fixture.engine.removeBackups(SvalTree.SYNC_DOCUMENT));
  return fixture;
}

add_task(async function restoring_a_backup_puts_the_workspace_back() {
  const { engine, ids } = await aBackupOfTheFixture();

  // Since the backup: a tab closed, and a workspace made.
  const later = crypto.randomUUID();
  await engine.mutate({ kind: "remove", id: ids.loose, now: Date.now() });
  await engine.mutate({
    kind: "addWorkspace",
    name: "Later",
    id: later,
    now: Date.now(),
  });
  Assert.ok((await SvalPanel.syncNow())?.wrote, "a pass saves the changes");
  await TestUtils.waitForCondition(
    () => !SvalPanel._rowFor(ids.loose),
    "the closed tab's row is gone"
  );

  const restored = SvalBackups.open(window);
  const asked = await svalDialogAsking(window, STATES.choose);
  Assert.equal(
    asked.doc.querySelectorAll(".sval-dialog-choices sval-choice-option")
      .length,
    1,
    "the one backup is offered"
  );
  await clickOn(asked.ok, "Restore");
  Assert.ok(
    await within(restored, 15_000, "the restore"),
    "the backup was restored"
  );

  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(ids.loose),
    "the tab closed since the backup has its row again"
  );
  const { nodes } = await engine.tree();
  Assert.ok(!(later in nodes), "the workspace made since the backup is gone");
  for (const id of [ids.workspace, ids.groupA, ids.tab1, ids.tab4]) {
    Assert.ok(id in nodes, "what the backup held is there");
  }
  Assert.equal(
    (await engine.backups(SvalTree.SYNC_DOCUMENT)).length,
    2,
    "and the Workspaces as they were before the restore are a backup too"
  );
});

add_task(async function with_no_backup_the_dialog_says_so() {
  await aBackupOfTheFixture();
  const restored = SvalBackups.open(window);
  const asked = await svalDialogAsking(window, STATES.none);
  await clickOn(asked.ok, "OK");
  Assert.ok(
    !(await within(restored, 10_000, "the dialog's answer")),
    "nothing was restored"
  );
});

add_task(async function cancelling_restores_nothing() {
  const { engine, ids } = await aBackupOfTheFixture();
  await engine.mutate({ kind: "remove", id: ids.loose, now: Date.now() });
  Assert.ok((await SvalPanel.syncNow())?.wrote, "a pass saves the change");

  const restored = SvalBackups.open(window);
  const asked = await svalDialogAsking(window, STATES.choose);
  await clickOn(asked.cancel, "Cancel");
  Assert.ok(
    !(await within(restored, 10_000, "the dialog's answer")),
    "nothing was restored"
  );
  Assert.ok(
    !(ids.loose in (await engine.tree()).nodes),
    "and the closed tab stays closed"
  );
});

add_task(async function deleting_a_page_from_history_deletes_the_backups() {
  const { engine, ids } = await aBackupOfTheFixture();
  await engine.mutate({ kind: "remove", id: ids.loose, now: Date.now() });
  Assert.ok((await SvalPanel.syncNow())?.wrote, "a pass saves the change");
  const offered = async () =>
    (await engine.backups(SvalTree.SYNC_DOCUMENT)).length;
  Assert.equal(await offered(), 1, "a backup holds the closed tab");

  const page = "https://example.com/Loose";
  await PlacesTestUtils.addVisits(page);
  await PlacesUtils.history.remove(page);
  await TestUtils.waitForCondition(
    async () => (await offered()) === 0,
    "the backups go with the page the user deleted"
  );
});

add_task(async function the_file_menu_opens_it() {
  await aBackupOfTheFixture();
  const item = document.getElementById(RESTORE_BACKUP_MENU_ITEM_ID);
  Assert.ok(item, "File has Restore from Backup…");
  item.doCommand();
  const asked = await svalDialogAsking(window, STATES.none);
  await clickOn(asked.ok, "OK");
  await svalDialogClosed(window, asked, "the dialog closing");
});

add_task(async function a_copy_that_does_not_open_offers_a_restore() {
  await aBackupOfTheFixture();
  SvalCritical.show(window, { kind: "open" });
  atTaskEnd(() => SvalCritical.clear(window));
  const { doc } = await openedSvalDialog(window);
  const restore = doc.querySelector(
    'sval-dialog > [data-button="alternative"]'
  );
  Assert.ok(restore, "the dialog offers Restore from Backup…");
  await clickOn(restore, "Restore from Backup…");
  const asked = await svalDialogAsking(window, STATES.none);
  await clickOn(asked.ok, "OK");
  await svalDialogClosed(window, asked, "the dialog closing");
  Assert.equal(
    SvalCritical.current(window)?.kind,
    "open",
    "and the state stays until a copy opens"
  );
});
