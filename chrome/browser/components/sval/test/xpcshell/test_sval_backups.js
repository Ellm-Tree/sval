/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * Backups of the Workspaces (local-copy spec §4.8): a save copies the file it
 * replaces when the newest backup is more than a day old, the profile keeps
 * the newest seven, and restoring one puts the tree back as it held it. Each
 * task runs a real engine over real files.
 */

const DAY = 24 * 60 * 60 * 1000;

const { SvalClock } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalClock.sys.mjs"
);

/**
 * The process's timer time. A backup's age counts on it, from when the
 * device first saw the backup (spec §5.3). The tasks write each step's time
 * as `now`, and timer time follows it unless `timer.fixed` holds one.
 */
const timer = { at: null, fixed: null };
const realTimerNow = SvalClock.swapTimerNowForTests(
  () => timer.fixed ?? timer.at ?? Date.now()
);
registerCleanupFunction(() => SvalClock.swapTimerNowForTests(realTimerNow));
for (const method of ["sync", "backups", "backUpBeforeDelete"]) {
  const call = SvalEngine.prototype[method];
  SvalEngine.prototype[method] = function (workspace, now, ...rest) {
    if (now !== undefined) {
      timer.at = now;
    }
    return call.call(this, workspace, now, ...rest);
  };
}

/** A time every task counts from, past any stamp the engine has taken. */
const START = Date.now() + DAY;

/**
 * A device with no sync folder that has saved one workspace at `START`.
 *
 * @param {string} name Distinguishes this task's profile.
 * @returns {Promise<object>} `{ engine, make, kept, own }`: the running
 *   engine, a function that starts the device again, the workspace's id and
 *   the path of this device's own file.
 */
async function savedDevice(name) {
  const root = await makeTempDir(`sval-backups-${name}`);
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  const deviceId = crypto.getRandomValues(new Uint8Array(16));
  const make = () => new SvalEngine({ root, keyBytes, deviceId });
  const engine = make();
  const kept = await engine.mutate({
    kind: "addWorkspace",
    name: "Kept",
    now: START,
  });
  const saved = await engine.sync(WORKSPACE, START);
  Assert.notEqual(saved.wrote, null, "the device saved its copy");
  return { engine, make, kept, own: resolve(root, saved.wrote), root };
}

/**
 * @param {string} root The profile's storage.
 * @returns {Promise<string[]>} the files this device's timer record of its
 *   backups names, or none when it keeps no record.
 */
async function backupsRecorded(root) {
  const timers = PathUtils.join(root, "sval", "timers");
  const [folder] = await IOUtils.getChildren(timers);
  const path = PathUtils.join(folder, "backups.json");
  if (!(await IOUtils.exists(path))) {
    return [];
  }
  return Object.keys(await IOUtils.readJSON(path)).sort();
}

/**
 * Adds a workspace and saves, at `now`.
 *
 * @param {object} engine
 * @param {string} name The workspace's name.
 * @param {number} now
 * @returns {Promise<string>} the workspace's id.
 */
async function addAndSave(engine, name, now) {
  const id = await engine.mutate({ kind: "addWorkspace", name, now });
  const saved = await engine.sync(WORKSPACE, now + 1);
  Assert.notEqual(saved.wrote, null, `saved with ${name}`);
  return id;
}

/**
 * @param {object} engine
 * @returns {Promise<string[]>} the names of the workspaces the engine holds.
 */
async function namesOf(engine) {
  return Object.values((await engine.tree()).nodes)
    .map(node => node.content.name)
    .sort();
}

/**
 * @param {object} engine
 * @param {number} now
 * @returns {Promise<number[]>} how many workspaces each backup the device
 *   offers holds, newest first.
 */
async function offered(engine, now) {
  return (await engine.backups(WORKSPACE, now)).map(b => b.workspaces);
}

/**
 * @param {string} own This device's own file.
 * @returns {Promise<string[]>} the backups beside it, for a task that
 *   damages one.
 */
async function backupFiles(own) {
  return (await IOUtils.getChildren(PathUtils.parent(own))).filter(path =>
    path.startsWith(`${own}.backup-`)
  );
}

add_task(async function a_save_backs_up_the_file_it_replaces_once_a_day() {
  const { engine } = await savedDevice("daily");
  try {
    Assert.deepEqual(
      await offered(engine, START + 1),
      [],
      "a first save replaces nothing"
    );

    await addAndSave(engine, "Second", START + 1000);
    Assert.deepEqual(
      await offered(engine, START + 1500),
      [1],
      "the next save backed up what it replaced"
    );

    await addAndSave(engine, "Third", START + 2000);
    await addAndSave(engine, "Fourth", START + DAY - 1000);
    Assert.deepEqual(
      await offered(engine, START + DAY),
      [1],
      "saves within a day of it took none"
    );

    await addAndSave(engine, "Fifth", START + DAY + 2000);
    const backups = await engine.backups(WORKSPACE, START + DAY + 3000);
    Assert.deepEqual(
      backups.map(backup => backup.workspaces),
      [4, 1],
      "newest first, each holding what the file it copied held"
    );
    Assert.ok(
      backups.every(backup => backup.tabs === 0),
      "and no tabs, as none were open"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_file_with_no_workspace_is_never_backed_up() {
  const { engine, kept } = await savedDevice("empty");
  try {
    await engine.mutate({ kind: "remove", id: kept, now: START + 1000 });
    await engine.sync(WORKSPACE, START + 1001);
    Assert.deepEqual(
      await offered(engine, START + 1500),
      [1],
      "the save that emptied the tree backed up the workspace it replaced"
    );

    // A day on, a save replaces the file that holds no workspace.
    await engine.mutate({
      kind: "addWorkspace",
      name: "First",
      now: START + 2 * DAY,
    });
    await addAndSave(engine, "Second", START + 2 * DAY + 1);
    Assert.deepEqual(
      await offered(engine, START + 2 * DAY + 500),
      [1],
      "and takes no backup of it, though one is due"
    );

    await addAndSave(engine, "Third", START + 2 * DAY + 1000);
    Assert.deepEqual(
      await offered(engine, START + 2 * DAY + 1500),
      [2, 1],
      "the next save backs up the first file since that holds a workspace"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_device_left_running_still_takes_them() {
  const { engine } = await savedDevice("running");
  try {
    for (let day = 1; day <= 3; day++) {
      await addAndSave(engine, `Day ${day}`, START + day * DAY);
    }
    Assert.deepEqual(
      await offered(engine, START + 4 * DAY),
      [3, 2, 1],
      "one each day, with no restart between"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function only_the_newest_seven_are_kept() {
  const { engine } = await savedDevice("seven");
  try {
    for (let day = 1; day <= 9; day++) {
      await addAndSave(engine, `Day ${day}`, START + day * DAY);
    }
    Assert.deepEqual(
      await offered(engine, START + 9 * DAY + 5000),
      [9, 8, 7, 6, 5, 4, 3],
      "the two oldest are gone"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_backup_is_deleted_once_it_is_a_week_old() {
  const { engine } = await savedDevice("week");
  try {
    await addAndSave(engine, "Second", START + 1000);
    await addAndSave(engine, "Third", START + 3 * DAY);
    Assert.deepEqual(
      await offered(engine, START + 3 * DAY + 5000),
      [2, 1],
      "two backups, three days apart"
    );

    // The save takes a third, and the first is more than a week old.
    await addAndSave(engine, "Fourth", START + 8 * DAY);
    Assert.deepEqual(
      await offered(engine, START + 8 * DAY + 5000),
      [3, 2],
      "the save deleted the one a week old"
    );
    Assert.deepEqual(
      await offered(engine, START + 20 * DAY),
      [],
      "and with no save since, asking for the backups deletes the rest"
    );
  } finally {
    engine.terminate();
  }
});

/**
 * A clock moved any way between saves deletes no backup early: each one's
 * age counts on timer time from when this device first saw it.
 */
add_task(async function a_moved_clock_deletes_no_backup_early() {
  const { engine } = await savedDevice("moved");
  const year = 365 * DAY;
  try {
    timer.fixed = START;
    let day = 0;
    for (const label of [
      START + 40 * year,
      START - 40 * year,
      START + 4 * DAY,
      START + 3 * year,
      Date.UTC(2100, 0, 1),
      1,
    ]) {
      day++;
      timer.fixed = START + day * DAY;
      await addAndSave(engine, `Day ${day}`, label);
    }
    timer.fixed = START + 6 * DAY;
    const listed = await engine.backups(WORKSPACE, START + 40 * year);
    Assert.greater(listed.length, 0, "no backup is a week old by timer time");
    timer.fixed = START + 30 * DAY;
    Assert.deepEqual(
      await offered(engine, 1),
      [],
      "a month of timer time on, they all are"
    );
  } finally {
    timer.fixed = null;
    engine.terminate();
  }
});

/**
 * A backup taken while the clock ran days ahead is named for that time.
 * Once the clock is put right, the next day's save still takes the day's
 * backup: its age counts on timer time.
 */
add_task(async function a_backup_named_ahead_stops_no_later_backup() {
  const { engine } = await savedDevice("ahead");
  try {
    timer.fixed = START;
    await addAndSave(engine, "Ahead", START + 4 * DAY);
    Assert.deepEqual(await offered(engine, START), [1], "one backup");

    timer.fixed = START + DAY + 1000;
    await addAndSave(engine, "Right", START + DAY);
    Assert.deepEqual(
      await offered(engine, START + DAY + 2000),
      [2, 1],
      "the next day's save took the day's backup"
    );
  } finally {
    timer.fixed = null;
    engine.terminate();
  }
});

add_task(async function a_session_keeps_the_file_it_opened() {
  const { engine, make } = await savedDevice("session");
  let second;
  let third;
  try {
    await addAndSave(engine, "Second", START + 1000);
    engine.terminate();

    second = make();
    await second.sync(WORKSPACE, START + 5000);
    let backups = await second.backups(WORKSPACE, START + 5500);
    Assert.deepEqual(
      backups.map(backup => [backup.workspaces, backup.session]),
      [
        [2, true],
        [1, false],
      ],
      "the Workspaces as the session found them are a backup, with the day's"
    );

    // Restoring it undoes what the session did.
    await addAndSave(second, "Third", START + 6000);
    await second.restoreBackup(WORKSPACE, backups[0].at, START + 7000);
    await second.sync(WORKSPACE, START + 7001);
    Assert.deepEqual(await namesOf(second), ["Kept", "Second"], "as it began");
    second.terminate();

    third = make();
    await addAndSave(third, "Fourth", START + 9000);
    backups = await third.backups(WORKSPACE, START + 9500);
    Assert.deepEqual(
      backups.filter(backup => backup.session).map(backup => backup.workspaces),
      [2],
      "the next session's takes the last one's place"
    );
  } finally {
    engine.terminate();
    second?.terminate();
    third?.terminate();
  }
});

add_task(async function a_delete_takes_a_backup_of_its_own() {
  const { engine } = await savedDevice("delete");
  try {
    await addAndSave(engine, "Second", START + 1000);
    // Not saved: the backup holds it all the same.
    await engine.mutate({
      kind: "addWorkspace",
      name: "Unsaved",
      now: START + 2000,
    });
    await engine.backUpBeforeDelete(WORKSPACE, START + 3000);
    const backups = await engine.backups(WORKSPACE, START + 3500);
    Assert.deepEqual(
      backups.map(backup => [backup.workspaces, backup.beforeDelete]),
      [
        [3, true],
        [1, false],
      ],
      "the Workspaces as they stood before the delete, beside the day's"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function deletes_never_push_out_the_days() {
  const { engine } = await savedDevice("deletes");
  try {
    await addAndSave(engine, "Second", START + 1000);
    for (let n = 1; n <= 5; n++) {
      await engine.backUpBeforeDelete(WORKSPACE, START + 2000 + n * 1000);
    }
    const backups = await engine.backups(WORKSPACE, START + 9000);
    Assert.equal(
      backups.filter(backup => backup.beforeDelete).length,
      3,
      "the newest three taken before a delete are kept"
    );
    Assert.equal(
      backups.filter(backup => !backup.beforeDelete && !backup.session).length,
      1,
      "and the day's is kept beside them"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function restoring_puts_the_workspaces_back() {
  const { engine, make, kept } = await savedDevice("restore");
  let restarted;
  try {
    await addAndSave(engine, "Second", START + 1000);
    const [first] = await engine.backups(WORKSPACE, START + 2000);

    await engine.mutate({ kind: "remove", id: kept, now: START + 3000 });
    await engine.sync(WORKSPACE, START + 3001);
    Assert.deepEqual(await namesOf(engine), ["Second"], "Kept was deleted");

    await engine.restoreBackup(WORKSPACE, first.at, START + 4000);
    Assert.deepEqual(
      await namesOf(engine),
      ["Kept"],
      "the tree is the backup's: what it held, and nothing made since"
    );
    await engine.sync(WORKSPACE, START + 4001);
    Assert.deepEqual(
      await namesOf(engine),
      ["Kept"],
      "and stays so once saved"
    );

    const backups = await engine.backups(WORKSPACE, START + 5000);
    Assert.deepEqual(
      backups.map(backup => backup.workspaces),
      [1, 1],
      "the tree as it was before the restore is a backup too"
    );
    Assert.equal(backups[1].at, first.at, "and the one restored is kept");

    engine.terminate();
    restarted = make();
    await restarted.sync(WORKSPACE, START + 6000);
    Assert.deepEqual(await namesOf(restarted), ["Kept"], "after a restart too");

    // Restoring the backup the restore took undoes it.
    await restarted.restoreBackup(WORKSPACE, backups[0].at, START + 7000);
    await restarted.sync(WORKSPACE, START + 7001);
    Assert.deepEqual(
      await namesOf(restarted),
      ["Second"],
      "the restore undone"
    );
  } finally {
    engine.terminate();
    restarted?.terminate();
  }
});

add_task(async function a_restore_keeps_what_was_not_yet_saved() {
  const { engine } = await savedDevice("restore-unsaved");
  try {
    await addAndSave(engine, "Second", START + 1000);
    const [first] = await engine.backups(WORKSPACE, START + 2000);
    // An edit no pass has saved, as one made a moment before the restore.
    await engine.mutate({
      kind: "addWorkspace",
      name: "Third",
      now: START + 3000,
    });

    await engine.restoreBackup(WORKSPACE, first.at, START + 4000);
    await engine.sync(WORKSPACE, START + 4001);
    Assert.deepEqual(await namesOf(engine), ["Kept"], "the backup restored");

    const [undo] = await engine.backups(WORKSPACE, START + 5000);
    await engine.restoreBackup(WORKSPACE, undo.at, START + 6000);
    await engine.sync(WORKSPACE, START + 6001);
    Assert.deepEqual(
      await namesOf(engine),
      ["Kept", "Second", "Third"],
      "undoing the restore brings back the edit that was unsaved"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_restore_that_cannot_back_up_first_is_refused() {
  const { engine, own } = await savedDevice("restore-no-undo");
  try {
    await addAndSave(engine, "Second", START + 1000);
    const [first] = await engine.backups(WORKSPACE, START + 2000);
    // A directory where the restore would write its backup.
    await IOUtils.makeDirectory(`${own}.backup-${START + 4000}`);

    await Assert.rejects(
      engine.restoreBackup(WORKSPACE, first.at, START + 4000),
      /could not restore the backup/,
      "no backup to undo it from, so no restore"
    );
    Assert.deepEqual(
      await namesOf(engine),
      ["Kept", "Second"],
      "and the workspaces are as they were"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_backup_restores_when_no_copy_opens() {
  const { engine, make, own } = await savedDevice("damaged");
  await addAndSave(engine, "Second", START + 1000);
  engine.terminate();
  const damaged = crypto.getRandomValues(new Uint8Array(64));
  await IOUtils.write(own, damaged);
  await IOUtils.write(`${own}.bak`, damaged);

  const restarted = make();
  try {
    await Assert.rejects(
      restarted.sync(WORKSPACE, START + 2000),
      err => err.reason === "own_file_damaged",
      "the pass rejected over this device's own file"
    );
    const [found] = await restarted.backups(WORKSPACE, START + 2001);
    Assert.equal(found.workspaces, 1, "the backup is offered");

    await restarted.restoreBackup(WORKSPACE, found.at, START + 3000);
    // The backup takes the damaged file's place as it is, and the pass
    // after reads it.
    const saved = await restarted.sync(WORKSPACE, START + 3001);
    Assert.deepEqual(saved.errors, [], "the device reads its file again");
    Assert.ok(await IOUtils.exists(own), "which the backup's bytes are");
    Assert.deepEqual(await namesOf(restarted), ["Kept"], "from the backup");
    Assert.ok(
      await IOUtils.exists(`${own}.damaged-${START + 3000}`),
      "the damaged file is kept beside it"
    );
    Assert.deepEqual(
      await offered(restarted, START + 3500),
      [1],
      "and the backup is still offered"
    );
  } finally {
    restarted.terminate();
  }

  const again = make();
  try {
    await again.sync(WORKSPACE, START + 4000);
    Assert.deepEqual(await namesOf(again), ["Kept"], "after a restart too");
  } finally {
    again.terminate();
  }
});

add_task(async function a_backup_that_does_not_open_is_not_offered() {
  const { engine, own } = await savedDevice("bad-backup");
  try {
    await addAndSave(engine, "Second", START + 1000);
    const [backup] = await backupFiles(own);
    await IOUtils.write(backup, crypto.getRandomValues(new Uint8Array(64)));
    Assert.deepEqual(
      await engine.backups(WORKSPACE, START + 2000),
      [],
      "none is listed"
    );
    await Assert.rejects(
      engine.restoreBackup(WORKSPACE, START + 1001, START + 3000),
      err => err.reason === "backup_unreadable",
      "and restoring it is refused"
    );
    Assert.deepEqual(
      await namesOf(engine),
      ["Kept", "Second"],
      "with the tree as it was"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_backup_holding_a_deleted_page_goes() {
  const { engine, kept } = await savedDevice("naming");
  try {
    const page = "https://example.com/deleted";
    const tab = await engine.mutate({
      kind: "addTab",
      parent: kept,
      name: "Deleted later",
      url: page,
      now: START + 1000,
    });
    await engine.sync(WORKSPACE, START + 1001);
    // The tab closes, and the save backs up the file that holds it.
    await engine.mutate({ kind: "remove", id: tab, now: START + DAY + 2000 });
    await engine.sync(WORKSPACE, START + DAY + 2001);
    await addAndSave(engine, "Second", START + 3 * DAY);
    const tabs = async () =>
      (await engine.backups(WORKSPACE, START + 3 * DAY + 5000)).map(
        b => b.tabs
      );
    Assert.deepEqual(await tabs(), [0, 1, 0], "one backup holds the tab");

    await engine.removeBackupsNaming(WORKSPACE, ["https://example.com/other"]);
    Assert.deepEqual(await tabs(), [0, 1, 0], "another page touches none");

    // History names the page without the place on it the tab had reached.
    await engine.removeBackupsNaming(WORKSPACE, [`${page}#part`]);
    Assert.deepEqual(await tabs(), [0, 0], "the page's backup is gone");
  } finally {
    engine.terminate();
  }
});

/**
 * A tab closed and not yet saved is still in the file on disk. Deleting the
 * backups saves the tree at once, so no later save backs that file up.
 */
add_task(async function removing_the_backups_saves_what_is_unsaved() {
  const { engine, make, kept } = await savedDevice("unsaved");
  let restarted;
  try {
    const tab = await engine.mutate({
      kind: "addTab",
      parent: kept,
      name: "Forgotten",
      url: "https://example.com/forgotten",
      now: START + 1000,
    });
    await engine.sync(WORKSPACE, START + 1001);
    // Closed, and no pass has saved the tree since.
    await engine.mutate({ kind: "remove", id: tab, now: START + 2000 });
    await engine.removeBackups(WORKSPACE);

    await addAndSave(engine, "Second", START + 3000);
    const backups = await engine.backups(WORKSPACE, START + 3500);
    Assert.deepEqual(
      backups.map(backup => backup.tabs),
      [0],
      "the backup the next save takes holds no tab closed before"
    );

    engine.terminate();
    restarted = make();
    await restarted.sync(WORKSPACE, START + 4000);
    Assert.deepEqual(
      Object.values((await restarted.tree()).nodes).filter(
        node => node.kind === "tab"
      ),
      [],
      "and the file on disk held the tree as it was when they were deleted"
    );
  } finally {
    engine.terminate();
    restarted?.terminate();
  }
});

/**
 * A session's first pass can be the save that deleting the backups runs. The
 * file it reads is from before the request, and is not kept as the session's
 * backup.
 */
add_task(async function a_session_that_begins_by_forgetting_keeps_no_backup() {
  const { engine, make } = await savedDevice("forgets-first");
  await addAndSave(engine, "Second", START + 1000);
  engine.terminate();

  const restarted = make();
  try {
    // A change first, so the save the deleting runs has something to write.
    await restarted.mutate({
      kind: "addWorkspace",
      name: "Third",
      now: START + 3000,
    });
    await restarted.removeBackups(WORKSPACE);
    Assert.deepEqual(
      await offered(restarted, START + 4000),
      [],
      "none is offered"
    );
    await restarted.sync(WORKSPACE, START + 5000);
    Assert.deepEqual(
      await offered(restarted, START + 5500),
      [],
      "and the session's next pass takes none of the file from before"
    );
  } finally {
    restarted.terminate();
  }
});

add_task(async function removing_the_backups_removes_damaged_files_too() {
  const { engine, make, own } = await savedDevice("aside");
  await addAndSave(engine, "Second", START + 1000);
  engine.terminate();
  await IOUtils.write(own, crypto.getRandomValues(new Uint8Array(64)));

  // The second copy takes the damaged file's place, which is set aside.
  const restarted = make();
  try {
    await restarted.sync(WORKSPACE, START + 2000);
    const aside = `${own}.damaged-${START + 2000}`;
    Assert.ok(await IOUtils.exists(aside), "the damaged file is set aside");
    await restarted.removeBackups(WORKSPACE);
    Assert.ok(!(await IOUtils.exists(aside)), "and goes with the backups");
  } finally {
    restarted.terminate();
  }
});

/**
 * A device whose file of a second document was damaged while Sval was shut,
 * so its next start set the file aside and put the second copy in its place.
 *
 * @param {string} name Distinguishes this task's profile.
 * @returns {Promise<object>} `{ engine, asides }`: the device started again,
 *   and a function that lists the files set aside from the second document.
 */
async function deviceWithAnotherDocumentSetAside(name) {
  const { engine, make, own } = await savedDevice(name);
  const other = `${name}-settings`;
  const write = async (device, now) => {
    await device.addDocument(other);
    await device.mutate({
      kind: "setSetting",
      document: other,
      key: "test.backups",
      valueJson: JSON.stringify(now),
      now,
    });
    await device.sync(WORKSPACE, now + 1);
  };
  await write(engine, START + 1000);
  engine.terminate();
  // The second document's file is this device's file of the same name in
  // the directory beside the tree's.
  const [dir] = (
    await IOUtils.getChildren(PathUtils.parent(PathUtils.parent(own)))
  ).filter(path => path !== PathUtils.parent(own));
  const file = PathUtils.join(dir, PathUtils.filename(own));
  Assert.ok(await IOUtils.exists(file), "the second document was saved");
  await IOUtils.write(file, crypto.getRandomValues(new Uint8Array(64)));

  const restarted = make();
  await write(restarted, START + 2000);
  const asides = async () =>
    (await IOUtils.getChildren(dir)).filter(path =>
      path.startsWith(`${file}.damaged-`)
    );
  Assert.equal((await asides()).length, 1, "the damaged file is set aside");
  return { engine: restarted, asides };
}

add_task(async function forgetting_removes_every_document_s_damaged_files() {
  const { engine, asides } = await deviceWithAnotherDocumentSetAside("forget");
  try {
    await engine.removeBackups(WORKSPACE);
    Assert.deepEqual(await asides(), [], "it goes with the backups");
  } finally {
    engine.terminate();
  }
});

add_task(
  async function a_deleted_page_removes_every_document_s_damaged_files() {
    const { engine, asides } = await deviceWithAnotherDocumentSetAside("page");
    try {
      await engine.removeBackupsNaming(WORKSPACE, ["https://gone.example/"]);
      Assert.deepEqual(await asides(), [], "nothing says what it holds");
    } finally {
      engine.terminate();
    }
  }
);

/**
 * Another document's damaged file goes a week after the tree's backups
 * first see it, on timer time.
 */
add_task(async function another_document_s_damaged_file_goes_in_a_week() {
  const { engine, asides } = await deviceWithAnotherDocumentSetAside("week");
  try {
    await addAndSave(engine, "Third", START + 3 * DAY);
    Assert.equal((await asides()).length, 1, "first seen at three days");
    await addAndSave(engine, "Fourth", START + 8 * DAY);
    Assert.equal((await asides()).length, 1, "five days on it is kept");
    await addAndSave(engine, "Fifth", START + 11 * DAY);
    Assert.deepEqual(await asides(), [], "past a week it is deleted");
  } finally {
    engine.terminate();
  }
});

add_task(function the_dialog_names_a_backup_by_its_day() {
  const { backupLabel } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalBackups.sys.mjs"
  );
  const at = (day, hour, minute) =>
    new Date(2026, 11, day, hour, minute).getTime();
  const now = at(11, 0, 5);
  const named = (when, more = {}) =>
    backupLabel({ at: when, workspaces: 2, tabs: 14, ...more }, now);

  const today = named(at(11, 0, 1));
  const lastNight = named(at(10, 23, 59));
  const days = [
    today,
    lastNight,
    named(at(8, 23, 59)),
    named(at(1, 23, 59)),
  ].map(name => name.label);
  Assert.equal(new Set(days).size, days.length, "each day reads differently");
  // Minutes apart, either side of midnight.
  Assert.notEqual(
    today.label.split(" ")[0],
    lastNight.label.split(" ")[0],
    "the day is the calendar's, whatever the hours between"
  );
  Assert.notEqual(
    named(at(11, 0, 1), { session: true }).label,
    today.label,
    "the one taken as Sval opened says so"
  );
  Assert.notEqual(
    named(at(11, 0, 1), { beforeDelete: true }).label,
    today.label,
    "and so does one taken before a delete"
  );
  Assert.ok(
    today.description.includes("2") && today.description.includes("14"),
    "and each says how much it holds"
  );
});

add_task(async function removing_the_backups_leaves_none() {
  const { engine, own } = await savedDevice("remove");
  try {
    await addAndSave(engine, "Second", START + 1000);
    Assert.deepEqual(await offered(engine, START + 1500), [1], "one to begin");
    await engine.removeBackups(WORKSPACE);
    Assert.deepEqual(
      await offered(engine, START + 1600),
      [],
      "none is offered"
    );
    Assert.deepEqual(await backupFiles(own), [], "and none is on the disk");

    await addAndSave(engine, "Third", START + 2000);
    Assert.deepEqual(
      await offered(engine, START + 2500),
      [2],
      "and the next save takes one again"
    );
  } finally {
    engine.terminate();
  }
});

/**
 * Forget and Clear Recent History delete the backups, and the timer record
 * of when this device first saw each goes with them: it names files the
 * user had deleted.
 */
add_task(async function deleting_the_backups_leaves_no_record_of_them() {
  const { engine, root, own } = await savedDevice("record");
  try {
    await addAndSave(engine, "Second", START + 1000);
    await addAndSave(engine, "Third", START + 2 * DAY);
    Assert.equal((await offered(engine, START + 2 * DAY + 5)).length, 2);
    Assert.deepEqual(
      await backupsRecorded(root),
      (await backupFiles(own)).map(path => PathUtils.filename(path)).sort(),
      "each backup is recorded"
    );

    const withTime = SvalClock.swapTimerNowForTests(() => null);
    try {
      await engine.removeBackups(WORKSPACE);
    } finally {
      SvalClock.swapTimerNowForTests(withTime);
    }
    Assert.deepEqual(
      await backupsRecorded(root),
      [],
      "with no timer time, the record names none of them"
    );
  } finally {
    engine.terminate();
  }
});

add_task(async function a_backup_deleted_for_a_page_leaves_the_record() {
  const { engine, kept, root, own } = await savedDevice("record-naming");
  try {
    const page = "https://example.com/deleted";
    const tab = await engine.mutate({
      kind: "addTab",
      parent: kept,
      name: "Deleted later",
      url: page,
      now: START + 1000,
    });
    await engine.sync(WORKSPACE, START + 1001);
    await engine.mutate({ kind: "remove", id: tab, now: START + DAY + 2000 });
    await engine.sync(WORKSPACE, START + DAY + 2001);
    await addAndSave(engine, "Second", START + 3 * DAY);
    Assert.equal((await offered(engine, START + 3 * DAY + 5000)).length, 3);

    await engine.removeBackupsNaming(WORKSPACE, [page]);
    const left = (await backupFiles(own))
      .map(path => PathUtils.filename(path))
      .sort();
    Assert.equal(left.length, 2, "the page's backup is gone");
    Assert.deepEqual(
      await backupsRecorded(root),
      left,
      "and so is its name in the record"
    );
  } finally {
    engine.terminate();
  }
});
