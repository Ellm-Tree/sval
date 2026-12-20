/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * A device whose profile and shared folder hold its document in the old
 * format moves to Loro, and Restore Sync Data From Before the Update puts
 * both back as the update found them (Loro sync spec, "Keeping the old data
 * safe"). Each task runs a real engine over a real folder through the
 * helper.
 */

const OLD_BYTES = Uint8Array.from(atob(OLD_FILE), c => c.charCodeAt(0));

const {
  BACKUPS_OWED_PREF,
  FOLDER_COPIES_OWED_PREF,
  RESTORE_FAILED_PREF,
  RESTORE_REQUESTED_PREF,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { SvalBackups } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalBackups.sys.mjs"
);
const { SvalClock } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalClock.sys.mjs"
);

registerCleanupFunction(() => {
  Services.prefs.clearUserPref(RESTORE_FAILED_PREF);
  Services.prefs.clearUserPref(RESTORE_REQUESTED_PREF);
  Services.prefs.clearUserPref(FOLDER_COPIES_OWED_PREF);
  Services.prefs.clearUserPref(BACKUPS_OWED_PREF);
});

/**
 * Says, as `nsAppStartup::Quit` does once every window may close, that the
 * quit asked for is granted.
 */
function quitGranted() {
  Services.obs.notifyObservers(null, "quit-application-granted");
}

/**
 * Starts `make`'s device again, as the restart after a granted request
 * does, and runs the restore at its start, before any pass.
 *
 * @param {object} engine The running engine, stopped first.
 * @param {Function} make
 * @returns {Promise<{again: object, failed: string|null}>}
 */
async function restartAndRestore(engine, make) {
  engine.terminate();
  const again = make();
  const failed = await again.restoreAtStart();
  return { again, failed };
}

/**
 * Every file in `dirs`, by path, with its bytes.
 *
 * @param {string[]} dirs
 * @returns {Promise<Map<string, Uint8Array>>}
 */
async function filesIn(dirs) {
  const files = new Map();
  for (const dir of dirs) {
    for (const path of await IOUtils.getChildren(dir)) {
      files.set(path, await IOUtils.read(path));
    }
  }
  return files;
}

function sameFiles(a, b) {
  return (
    a.size === b.size &&
    [...a].every(
      ([path, bytes]) => b.has(path) && sameBytes(bytes, b.get(path))
    )
  );
}

/**
 * A device holding {@link OLD_FILE} in its profile and in a shared folder,
 * as a build from before the update left them, that has moved to Loro and
 * met the folder.
 *
 * @param {string} name Distinguishes this task's folders.
 * @param {object} [options]
 * @param {boolean} [options.chosen] As `device` takes it.
 * @returns {Promise<object>} `{ engine, make, local, shared, profileDir,
 *   sharedDir, mine, moved }`: the running engine, a function that starts
 *   the device again, both roots, the document's directory in each, and
 *   the `.json` and `.loro` file names.
 */
async function movedDevice(name, { chosen = true } = {}) {
  const { local, shared } = await device(name);
  const make = (options = {}) => {
    const engine = new SvalEngine({
      root: local,
      sharedRoot: shared,
      keyBytes: OLD_KEY,
      deviceId: OLD_DEVICE,
      ...options,
    });
    registerCleanupFunction(() => engine.terminate());
    return engine;
  };
  const engine = make();
  const { prefix, mine, moved } = await engine.post("layout", [
    { workspace: WORKSPACE, keyBytes: OLD_KEY, deviceId: OLD_DEVICE },
  ]);
  const profileDir = resolve(local, prefix);
  const sharedDir = resolve(shared, prefix);
  for (const dir of [profileDir, sharedDir]) {
    await IOUtils.makeDirectory(dir);
    await IOUtils.write(PathUtils.join(dir, mine), OLD_BYTES);
  }
  // A backup and a move in each store, then the stub in the folder.
  for (let pass = 0; pass < 6; pass++) {
    await engine.sync(WORKSPACE, undefined, { shared: "wait" });
  }
  Assert.ok(
    await IOUtils.exists(PathUtils.join(profileDir, moved)),
    "the profile's document moved to Loro"
  );
  Assert.ok(
    await IOUtils.exists(PathUtils.join(sharedDir, moved)),
    "the device's document in the folder moved to Loro"
  );
  Assert.ok(
    !sameBytes(await IOUtils.read(PathUtils.join(sharedDir, mine)), OLD_BYTES),
    "the stub took the place of the folder's old-format file"
  );
  if (!chosen) {
    await IOUtils.remove(PathUtils.join(shared, TOP_DIR), { recursive: true });
  }
  return { engine, make, local, shared, profileDir, sharedDir, mine, moved };
}

function sameBytes(a, b) {
  return a.length === b.length && a.every((byte, at) => byte === b[at]);
}

/**
 * @param {string} dir
 * @param {string} moved The `.loro` file's name.
 * @returns {Promise<string[]>} the names in `dir` of this device's Loro
 *   files: the `.loro` file and every file named after it.
 */
async function loroFiles(dir, moved) {
  const names = (await IOUtils.getChildren(dir)).map(PathUtils.filename);
  return names.filter(name => name === moved || name.startsWith(`${moved}.`));
}

/**
 * @param {object} engine
 * @returns {Promise<string[]>} the ids of the nodes the engine holds.
 */
async function idsOf(engine) {
  return Object.keys((await engine.tree()).nodes);
}

/**
 * Writes the second copy of the profile's `.json` file, as a save of the
 * build before the update left it beside the file.
 *
 * @param {string} profileDir
 * @param {string} mine The `.json` file's name.
 * @returns {Promise<string[]>} the `.json` file and its second copy.
 */
async function writeSecondCopyOfJson(profileDir, mine) {
  const json = PathUtils.join(profileDir, mine);
  await IOUtils.write(`${json}.bak`, await IOUtils.read(json));
  return [json, `${json}.bak`];
}

async function allExist(paths) {
  for (const path of paths) {
    if (!(await IOUtils.exists(path))) {
      return false;
    }
  }
  return true;
}

async function noneExist(paths) {
  for (const path of paths) {
    if (await IOUtils.exists(path)) {
      return false;
    }
  }
  return true;
}

add_task(async function a_profile_born_in_loro_has_nothing_from_before() {
  const { make } = await device("born-in-loro");
  const engine = make();
  await engine.mutate({ kind: "addWorkspace", name: "New" });
  await engine.sync(WORKSPACE);
  Assert.ok(!(await engine.hasDataFromBeforeUpdate()), "no restore is offered");
});

/**
 * A directory beside `profileDir` for a document this session never opened,
 * holding this device's copy from before the move, its `.loro` file and a
 * backup of it. No pass reads them, so the bytes need not open.
 *
 * @param {string} profileDir
 * @param {string} name The directory's name.
 * @param {string} mine The `.json` file's name.
 * @param {string} moved The `.loro` file's name.
 * @returns {Promise<string>} the directory.
 */
async function unopenedDocument(profileDir, name, mine, moved) {
  const dir = PathUtils.join(PathUtils.parent(profileDir), name);
  await IOUtils.makeDirectory(dir);
  const stem = mine.slice(0, mine.lastIndexOf("."));
  await IOUtils.write(
    PathUtils.join(dir, `${stem}.premigration`),
    new Uint8Array([1, 2, 3])
  );
  await IOUtils.write(PathUtils.join(dir, moved), new Uint8Array([4]));
  await IOUtils.write(
    PathUtils.join(dir, `${moved}.backup-${Date.now()}`),
    new Uint8Array([5])
  );
  return dir;
}

add_task(
  async function a_restore_puts_both_stores_back_and_the_device_moves_again() {
    const { engine, make, profileDir, sharedDir, mine, moved } =
      await movedDevice("restore");
    Assert.ok(
      await engine.hasDataFromBeforeUpdate(),
      "the restore is offered while the copy from before the update is kept"
    );
    const since = await engine.mutate({ kind: "addWorkspace", name: "Since" });
    await engine.sync(WORKSPACE);
    Assert.ok((await idsOf(engine)).includes(since));
    // A backup of the Workspaces taken since the update, and a damaged
    // file set aside.
    const own = PathUtils.join(profileDir, moved);
    const backedUpAt = Date.now() - 1000;
    await IOUtils.write(`${own}.backup-${backedUpAt}`, await IOUtils.read(own));
    await IOUtils.write(`${own}.damaged-5`, new Uint8Array([9]));
    const week = await unopenedDocument(profileDir, "week", mine, moved);

    const { again, failed } = await restartAndRestore(engine, make);

    Assert.equal(failed, null);
    Assert.ok(!Services.prefs.prefHasUserValue(RESTORE_FAILED_PREF));
    for (const dir of [profileDir, sharedDir]) {
      Assert.ok(
        sameBytes(await IOUtils.read(PathUtils.join(dir, mine)), OLD_BYTES),
        `${dir}: the .json file is the one from before the update`
      );
    }
    Assert.deepEqual(
      await loroFiles(sharedDir, moved),
      [],
      "no Loro file of the device is left in the folder"
    );
    Assert.deepEqual(
      (await loroFiles(profileDir, moved)).sort(),
      [`${moved}.backup-${backedUpAt}`, `${moved}.damaged-5`].sort(),
      "the profile keeps only the backup and the file set aside"
    );
    Assert.ok(
      sameBytes(
        await IOUtils.read(PathUtils.join(week, mine)),
        new Uint8Array([1, 2, 3])
      ),
      "a document this session never opened goes back too"
    );
    Assert.deepEqual(
      (await loroFiles(week, moved)).filter(name => !name.includes(".backup-")),
      [],
      "and keeps no Loro file but its backup"
    );

    // The passes after the restore move the document again.
    await IOUtils.remove(week, { recursive: true });
    for (let pass = 0; pass < 6; pass++) {
      await again.sync(WORKSPACE, undefined, { shared: "wait" });
    }
    Assert.ok(await IOUtils.exists(own), "the document moved to Loro again");
    const held = await idsOf(again);
    Assert.ok(held.includes(OLD_KEPT), "the workspace from before is there");
    Assert.ok(
      !held.includes(since),
      "a change that reached no other device went with the restore"
    );
    Assert.ok(await again.hasDataFromBeforeUpdate(), "the copy is kept");
    Assert.ok(
      (await again.backups(WORKSPACE)).some(backup => backup.at === backedUpAt),
      "the backup taken since the update is still offered"
    );
  }
);

add_task(
  async function a_restore_is_asked_for_only_once_the_restart_is_granted() {
    const { engine, profileDir, sharedDir } = await movedDevice("granted");
    const before = await filesIn([profileDir, sharedDir]);

    // A restart asked for and then refused, by an observer or by a page
    // whose user stays on it, fires no grant.
    let disarm = engine.armRestoreFromBeforeUpdate();
    const asked = Cc["@mozilla.org/supports-PRBool;1"].createInstance(
      Ci.nsISupportsPRBool
    );
    Services.obs.notifyObservers(
      asked,
      "quit-application-requested",
      "restart"
    );
    disarm();
    Assert.ok(!Services.prefs.prefHasUserValue(RESTORE_REQUESTED_PREF));

    // Once disarmed, a later quit asks for nothing.
    quitGranted();
    Assert.ok(
      !Services.prefs.prefHasUserValue(RESTORE_REQUESTED_PREF),
      "a quit after the refusal asks for no restore"
    );

    engine.armRestoreFromBeforeUpdate();
    quitGranted();
    Assert.ok(
      Services.prefs.getBoolPref(RESTORE_REQUESTED_PREF, false),
      "the grant asks for the restore"
    );
    Assert.ok(
      sameFiles(await filesIn([profileDir, sharedDir]), before),
      "and touches nothing as Sval quits"
    );
    Assert.ok(SvalEngine.takeRestoreRequest(), "the next start takes it");
    Assert.ok(
      !SvalEngine.takeRestoreRequest(),
      "once, so a restore that fails is never tried again"
    );
  }
);

add_task(async function a_restore_the_folder_cannot_answer_changes_nothing() {
  const { engine, make, profileDir, moved } = await movedDevice("unreachable", {
    chosen: false,
  });
  const since = await engine.mutate({ kind: "addWorkspace", name: "Since" });
  await engine.sync(WORKSPACE, undefined, { shared: "skip" });
  engine.terminate();
  const again = make();

  let restored = false;
  const restoring = again.restoreAtStart().then(failed => {
    restored = true;
    return failed;
  });
  const first = await again.sync(WORKSPACE, undefined, { shared: "skip" });
  Assert.ok(restored, "the first pass waited for the restore");
  Assert.notEqual(first, null, "and ran");
  const failed = await restoring;
  Assert.ok(/did not answer/.test(failed), failed);
  Assert.ok(Services.prefs.getBoolPref(RESTORE_FAILED_PREF, false));
  Services.prefs.clearUserPref(RESTORE_FAILED_PREF);
  Assert.ok(
    (await loroFiles(profileDir, moved)).includes(moved),
    "the profile's document stays on Loro"
  );
  Assert.ok(
    (await idsOf(again)).includes(since),
    "with what was made since the update"
  );
  Assert.ok(await again.hasDataFromBeforeUpdate());
});

add_task(
  async function the_folder_copy_from_before_stays_while_a_restore_can_use_it() {
    const { engine, profileDir, sharedDir, mine } = await movedDevice("stale");
    const stem = mine.slice(0, mine.lastIndexOf("."));
    const backup = dir => PathUtils.join(dir, `${stem}.premigration`);
    // No other device in the folder is in the old format, so none needs the
    // folder's copy, but a restore would put it back.
    await engine.sync(WORKSPACE, undefined, { shared: "wait" });
    Assert.ok(
      await IOUtils.exists(backup(sharedDir)),
      "the folder keeps its copy while the profile can restore"
    );

    // Once the profile holds no copy, nothing can go back to the folder's.
    await IOUtils.remove(backup(profileDir));
    await engine.sync(WORKSPACE, undefined, { shared: "wait" });
    Assert.ok(
      !(await IOUtils.exists(backup(sharedDir))),
      "the folder's copy is deleted"
    );
  }
);

add_task(async function the_profile_copy_from_before_goes_after_thirty_days() {
  const DAY_MS = 24 * 60 * 60 * 1000;
  const timer = { at: Date.now() };
  const real = SvalClock.swapTimerNowForTests(() => timer.at);
  registerCleanupFunction(() => SvalClock.swapTimerNowForTests(real));
  const { engine, profileDir, mine } = await movedDevice("thirty-days");
  const stem = mine.slice(0, mine.lastIndexOf("."));
  const copy = PathUtils.join(profileDir, `${stem}.premigration`);
  const fromBefore = await writeSecondCopyOfJson(profileDir, mine);
  // Listing the backups ages every file the profile keeps beside them.
  await engine.backups(WORKSPACE, timer.at);

  timer.at += 30 * DAY_MS;
  await engine.backups(WORKSPACE, timer.at);
  Assert.ok(await IOUtils.exists(copy), "the copy is kept for 30 days");
  Assert.ok(await engine.hasDataFromBeforeUpdate(), "and the restore offered");
  Assert.ok(
    await allExist(fromBefore),
    "and so is the file the move began from"
  );

  timer.at += 1;
  await engine.backups(WORKSPACE, timer.at);
  Assert.ok(!(await IOUtils.exists(copy)), "then the copy goes");
  Assert.ok(
    !(await engine.hasDataFromBeforeUpdate()),
    "and the restore with it"
  );
  Assert.ok(
    await noneExist(fromBefore),
    "and the file the move began from, with its second copy"
  );
  SvalClock.swapTimerNowForTests(real);
});

add_task(async function the_profile_copy_from_before_goes_with_no_save() {
  const DAY_MS = 24 * 60 * 60 * 1000;
  const timer = { at: Date.now() };
  const real = SvalClock.swapTimerNowForTests(() => timer.at);
  registerCleanupFunction(() => SvalClock.swapTimerNowForTests(real));
  const { engine, profileDir, mine } = await movedDevice("thirty-idle-days");
  const stem = mine.slice(0, mine.lastIndexOf("."));
  const copy = PathUtils.join(profileDir, `${stem}.premigration`);
  await engine.sync(WORKSPACE, undefined, { shared: "wait" });

  // Passes that change nothing take no backup, and still age the copy.
  timer.at += 30 * DAY_MS + 1;
  await engine.sync(WORKSPACE, undefined, { shared: "wait" });
  Assert.ok(!(await IOUtils.exists(copy)), "the copy goes after 30 days");
  SvalClock.swapTimerNowForTests(real);
});

add_task(async function forgetting_deletes_both_copies_from_before() {
  const { engine, profileDir, sharedDir, mine } = await movedDevice("forget");
  const stem = mine.slice(0, mine.lastIndexOf("."));
  const copy = dir => PathUtils.join(dir, `${stem}.premigration`);
  Assert.ok(await IOUtils.exists(copy(sharedDir)), "the folder keeps a copy");
  Assert.ok(await IOUtils.exists(copy(profileDir)), "and so does the profile");
  const fromBefore = await writeSecondCopyOfJson(profileDir, mine);

  // Forget and Clear Recent History delete every backup this way.
  await engine.removeBackups(WORKSPACE);
  Assert.ok(!(await IOUtils.exists(copy(profileDir))), "the profile's goes");
  Assert.ok(
    await noneExist(fromBefore),
    "and so does the file the move began from, with its second copy"
  );
  Assert.ok(!(await engine.hasDataFromBeforeUpdate()), "no restore is offered");
  // The folder's goes with the next step that reaches the folder, once.
  await engine.sync(WORKSPACE, undefined, { shared: "wait" });
  Assert.ok(!(await IOUtils.exists(copy(sharedDir))), "and the folder's");
  Assert.ok(
    (await idsOf(engine)).includes(OLD_KEPT),
    "the Workspaces stay as they were"
  );
  Assert.ok(
    await noneExist(fromBefore),
    "and nothing moves them again from a file in the old format"
  );
  Assert.ok(
    !Services.prefs.prefHasUserValue(FOLDER_COPIES_OWED_PREF),
    "and nothing is owed after"
  );
});

add_task(
  async function forgetting_with_the_folder_out_of_reach_costs_no_pass() {
    const { engine, shared, profileDir, sharedDir, moved, mine } =
      await movedDevice("forget-away");
    const stem = mine.slice(0, mine.lastIndexOf("."));
    const copy = dir => PathUtils.join(dir, `${stem}.premigration`);
    // The folder goes out of reach, as a mount that is offline does.
    const top = PathUtils.join(shared, TOP_DIR);
    const aside = PathUtils.join(shared, "away");
    await IOUtils.move(top, aside);
    SvalEngine.setSharedInstance(engine);
    registerCleanupFunction(() => SvalEngine.setSharedInstance(null));

    Assert.ok(await SvalBackups.forget(), "Forget is met at once");
    Assert.ok(!(await IOUtils.exists(copy(profileDir))), "the profile's copy");
    Assert.ok(
      !Services.prefs.prefHasUserValue(BACKUPS_OWED_PREF),
      "nothing about the backups is owed"
    );
    Assert.ok(
      Services.prefs.getBoolPref(FOLDER_COPIES_OWED_PREF, false),
      "the folder's copies are"
    );

    // The day's backup, taken after the Forget, outlives the passes while
    // the folder stays out of reach.
    const own = PathUtils.join(profileDir, moved);
    const takenAt = Date.now();
    await IOUtils.write(`${own}.backup-${takenAt}`, await IOUtils.read(own));
    for (let pass = 0; pass < 3; pass++) {
      await engine.sync(WORKSPACE, undefined, { shared: "wait" });
    }
    Assert.ok(
      (await engine.backups(WORKSPACE)).some(backup => backup.at === takenAt),
      "the new backup is kept"
    );
    Assert.ok(
      Services.prefs.getBoolPref(FOLDER_COPIES_OWED_PREF, false),
      "and the folder's copies are still owed"
    );

    // The folder comes back, and its copy goes with the next step.
    await IOUtils.move(aside, top);
    await engine.sync(WORKSPACE, undefined, { shared: "wait" });
    Assert.ok(!(await IOUtils.exists(copy(sharedDir))), "the folder's copy");
    Assert.ok(
      !Services.prefs.prefHasUserValue(FOLDER_COPIES_OWED_PREF),
      "and nothing is owed after"
    );
    Assert.ok(
      (await engine.backups(WORKSPACE)).some(backup => backup.at === takenAt),
      "the backup is still kept"
    );
    SvalEngine.setSharedInstance(null);
  }
);

add_task(async function forgetting_with_no_folder_owes_the_folder_nothing() {
  Services.prefs.clearUserPref(FOLDER_COPIES_OWED_PREF);
  const { local } = await device("forget-no-folder");
  const engine = new SvalEngine({
    root: local,
    keyBytes: OLD_KEY,
    deviceId: OLD_DEVICE,
  });
  registerCleanupFunction(() => engine.terminate());
  await engine.sync(WORKSPACE, undefined, { shared: "skip" });

  await engine.removeBackups(WORKSPACE);
  await engine.removeBackupsNaming(WORKSPACE, ["https://gone.example/"]);
  Assert.ok(
    !Services.prefs.prefHasUserValue(FOLDER_COPIES_OWED_PREF),
    "nothing is owed"
  );
});

add_task(async function a_page_deleted_while_copies_are_owed_stays_one_page() {
  const { engine, profileDir, moved } = await movedDevice("one-page", {
    chosen: false,
  });
  await engine.removeBackups(WORKSPACE);
  Assert.ok(Services.prefs.getBoolPref(FOLDER_COPIES_OWED_PREF, false));
  const tab = await engine.mutate({
    kind: "addTab",
    parent: OLD_KEPT,
    name: "Gone",
    url: "https://gone.example/",
  });
  await engine.sync(WORKSPACE, undefined, { shared: "skip" });
  const own = PathUtils.join(profileDir, moved);
  const naming = Date.now() - 2000;
  await IOUtils.write(`${own}.backup-${naming}`, await IOUtils.read(own));
  await engine.mutate({ kind: "remove", id: tab });
  await engine.sync(WORKSPACE, undefined, { shared: "skip" });
  const other = Date.now() - 1000;
  await IOUtils.write(`${own}.backup-${other}`, await IOUtils.read(own));

  await engine.removeBackupsNaming(WORKSPACE, ["https://gone.example/"]);
  const left = (await engine.backups(WORKSPACE)).map(backup => backup.at);
  Assert.ok(!left.includes(naming), "the backup naming the page goes");
  Assert.ok(left.includes(other), "and the other stays");
  Assert.ok(
    !Services.prefs.prefHasUserValue(BACKUPS_OWED_PREF),
    "so the next page deleted is one page too"
  );
});

add_task(async function a_deleted_page_takes_the_file_the_move_began_from() {
  const { engine, profileDir, mine } = await movedDevice("page-before", {
    chosen: false,
  });
  const stem = mine.slice(0, mine.lastIndexOf("."));
  const fromBefore = [
    PathUtils.join(profileDir, `${stem}.premigration`),
    ...(await writeSecondCopyOfJson(profileDir, mine)),
  ];
  Assert.ok(await allExist(fromBefore), "the profile keeps all three");

  await engine.removeBackupsNaming(WORKSPACE, ["https://gone.example/"]);
  Assert.ok(
    await noneExist(fromBefore),
    "the copy and the file the move began from go"
  );
  await engine.sync(WORKSPACE, undefined, { shared: "skip" });
  Assert.ok(
    (await idsOf(engine)).includes(OLD_KEPT),
    "and the Workspaces stay"
  );
});
