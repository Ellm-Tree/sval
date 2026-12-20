/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * A device publishes at once whether or not it has a time reading, since a
 * stamp is a label no merge reads. In a Loro document the first reading
 * leaves every stamp as it was written: pulling one back would write its
 * group again, and that write would beat a concurrent edit.
 */

const { SKEW_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalClock.sys.mjs"
);
const { CLOCK_READING_FILE } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { SvalKeyJoin } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeyJoin.sys.mjs"
);
const { SvalIdentity } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIdentity.sys.mjs"
);
const { SvalSecretStore, MemoryKeyStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs"
);
const { SYNC_DOCUMENT } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);

registerCleanupFunction(() => Services.prefs.setIntPref(SKEW_PREF, 0));

/**
 * The workspace `ws` in this device's file in `shared` keeps the stamp
 * `at` it was written with.
 *
 * @param {object} me As `device` answers.
 * @param {string} ws
 * @param {number} at
 */
async function assertWrittenAt(me, ws, at) {
  const node = (await readBack(me.shared, me.keyBytes))[ws];
  Assert.ok(node, "the folder holds the workspace");
  Assert.equal(node.content_at, at, "its stamp is the one it was written with");
}

add_task(async function a_device_with_no_reading_publishes_a_close_at_once() {
  // Remote Settings never answers this device: it has no reading.
  Services.prefs.clearUserPref(SKEW_PREF);
  const me = await device("no-reading");
  const engine = me.make();
  const other = new SvalEngine({
    root: await makeTempDir("sval-no-reading-other"),
    sharedRoot: me.shared,
    keyBytes: me.keyBytes,
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => other.terminate());
  // A wall clock an hour ahead, which the device stamps its labels with.
  const ahead = Date.now() + 3_600_000;
  const ws = await engine.mutate({
    kind: "addWorkspace",
    name: "W",
    now: ahead,
  });
  const tab = await engine.mutate({
    kind: "addTab",
    parent: ws,
    name: "T",
    url: "https://example.com/",
    now: ahead + 1,
  });

  const first = await engine.sync(WORKSPACE, ahead + 2);
  Assert.equal(first.shared, "reached", "the step reached the folder");
  Assert.ok(first.sharedWrote, "and published at once");
  Assert.ok(
    (await readBack(me.shared, me.keyBytes))[tab],
    "the folder holds the tab"
  );
  for (let pass = 0; pass < 2; pass++) {
    await other.sync(WORKSPACE);
  }
  Assert.ok((await other.tree()).nodes[tab], "the other device has the tab");

  await engine.mutate({ kind: "remove", id: tab, now: ahead + 3 });
  const closed = await engine.sync(WORKSPACE, ahead + 4);
  Assert.ok(closed.sharedWrote, "the close is published at once");
  for (let pass = 0; pass < 2; pass++) {
    await other.sync(WORKSPACE);
    await engine.sync(WORKSPACE, ahead + 5 + pass);
  }
  Assert.ok(
    !(await other.tree()).nodes[tab],
    "the tab is closed on the other device"
  );
  Assert.ok(!(await engine.tree()).nodes[tab], "and stays closed here");
});

add_task(async function a_restart_after_a_reading_keeps_the_stamps_written() {
  Services.prefs.clearUserPref(SKEW_PREF);
  const me = await device("restart-reading");
  const first = me.make();
  const ahead = Date.now() + 3_600_000;
  const ws = await first.mutate({
    kind: "addWorkspace",
    name: "W",
    now: ahead,
  });
  await first.sync(WORKSPACE, ahead + 1);

  Services.prefs.setIntPref(SKEW_PREF, 0);
  const file = PathUtils.join(me.local, TOP_DIR, CLOCK_READING_FILE);
  await within(
    (async () => {
      while (!(await IOUtils.exists(file))) {
        await new Promise(resolve => Services.tm.dispatchToMainThread(resolve));
      }
    })(),
    5000,
    "the reading's file"
  );
  first.terminate();

  const second = me.make();
  await second.sync(WORKSPACE);
  await assertWrittenAt(me, ws, ahead);
});

/**
 * A first reading can arrive while the engine started early at launch has no
 * profile folder yet. The next launch leaves the stamps this device took
 * before that reading as they were written.
 */
add_task(async function a_reading_before_the_profile_is_known_keeps_stamps() {
  Services.prefs.clearUserPref(SKEW_PREF);
  const me = await device("prestart-reading");
  const earlier = me.make();
  const ahead = Date.now() + 3_600_000;
  const ws = await earlier.mutate({
    kind: "addWorkspace",
    name: "W",
    now: ahead,
  });
  await earlier.sync(WORKSPACE, ahead + 1);
  earlier.terminate();

  SvalEngine.setShutdownClient({
    addBlocker() {},
    removeBlocker() {
      return true;
    },
  });
  registerCleanupFunction(() => {
    SvalEngine.setSharedInstance(null);
    SvalEngine.setShutdownClient(null);
  });
  SvalEngine.prestart();
  Services.prefs.setIntPref(SKEW_PREF, 0);
  const launched = SvalEngine.forProfile({
    root: me.local,
    sharedRoot: me.shared,
    keyBytes: me.keyBytes,
    deviceId: me.deviceId,
  });
  const file = PathUtils.join(me.local, TOP_DIR, CLOCK_READING_FILE);
  await within(
    (async () => {
      while (!(await IOUtils.exists(file))) {
        await new Promise(resolve => Services.tm.dispatchToMainThread(resolve));
      }
    })(),
    5000,
    "the reading's file"
  );
  SvalEngine.setSharedInstance(null);
  launched.terminate();

  const next = me.make();
  await next.sync(WORKSPACE);
  await assertWrittenAt(me, ws, ahead);
});

/**
 * Resolves once this device's first reading is on file in `local`.
 *
 * @param {string} local The profile.
 */
async function readingSaved(local) {
  const file = PathUtils.join(local, TOP_DIR, CLOCK_READING_FILE);
  await within(
    (async () => {
      while (!(await IOUtils.exists(file))) {
        await new Promise(resolve => Services.tm.dispatchToMainThread(resolve));
      }
    })(),
    5000,
    "the reading's file"
  );
}

/**
 * While a move to Loro waits on a peer's file, the folder pass is the old
 * format's, and devices still on it weigh the stamps this device's `.json`
 * file there carries. The first reading pulls back the ones a fast clock
 * took, so those devices' edits still win.
 */
add_task(async function a_waiting_move_publishes_no_stamp_past_the_reading() {
  Services.prefs.clearUserPref(SKEW_PREF);
  const { local, shared } = await device("waiting-reading");
  const engine = new SvalEngine({
    root: local,
    sharedRoot: shared,
    keyBytes: OLD_KEY,
    deviceId: OLD_DEVICE,
  });
  registerCleanupFunction(() => engine.terminate());
  const layout = deviceId =>
    engine.post("layout", [
      { workspace: WORKSPACE, keyBytes: OLD_KEY, deviceId },
    ]);
  const { prefix, mine, moved } = await layout(OLD_DEVICE);
  const peer = await layout(new Uint8Array(16).fill(0x33));
  const old = Uint8Array.from(atob(OLD_FILE), c => c.charCodeAt(0));
  for (const root of [local, shared]) {
    const dir = resolve(root, prefix);
    await IOUtils.makeDirectory(dir);
    await IOUtils.write(PathUtils.join(dir, mine), old);
  }
  // A peer's `.loro` file that never reads holds the reconcile back.
  const sharedDir = resolve(shared, prefix);
  await IOUtils.write(
    PathUtils.join(sharedDir, peer.moved),
    new Uint8Array([1, 2, 3])
  );

  // A clock four days fast, before any reading.
  const ahead = Date.now() + 4 * 24 * 3_600_000;
  for (let pass = 0; pass < 3; pass++) {
    await engine.sync(WORKSPACE, ahead + pass);
  }
  Assert.ok(
    await IOUtils.exists(PathUtils.join(resolve(local, prefix), moved)),
    "the profile's document moved to Loro"
  );
  await engine.mutate({
    kind: "rename",
    id: OLD_KEPT,
    name: "Renamed",
    now: ahead + 10,
  });
  await engine.sync(WORKSPACE, ahead + 11);

  const folderStamp = async () => {
    const copy = await makeTempDir("sval-waiting-reading-copy");
    const dir = resolve(copy, prefix);
    await IOUtils.makeDirectory(dir);
    await IOUtils.copy(
      PathUtils.join(sharedDir, mine),
      PathUtils.join(dir, mine)
    );
    return (await readBack(copy, OLD_KEY, OLD_DEVICE))[OLD_KEPT].content_at;
  };
  Assert.equal(
    await folderStamp(),
    ahead + 10,
    "the waiting pass published the rename with the fast stamp"
  );

  Services.prefs.setIntPref(SKEW_PREF, 0);
  await readingSaved(local);
  for (let pass = 0; pass < 2; pass++) {
    await engine.sync(WORKSPACE);
  }
  Assert.lessOrEqual(
    await folderStamp(),
    Date.now(),
    "the folder's file holds no stamp past the reading"
  );

  // Every folder pass pulls back again, and leaves a later change's stamp.
  const later = Date.now();
  await engine.mutate({
    kind: "rename",
    id: OLD_KEPT,
    name: "Renamed again",
    now: later,
  });
  for (let pass = 0; pass < 2; pass++) {
    await engine.sync(WORKSPACE);
  }
  Assert.equal(
    await folderStamp(),
    later,
    "a change made since the reading keeps its stamp"
  );
});

add_task(async function a_join_without_a_reading_publishes_at_once() {
  Services.prefs.clearUserPref(SKEW_PREF);
  const previous = {
    path: SvalIdentity.path,
    localKeyPath: SvalIdentity.localKeyPath,
    secrets: SvalSecretStore.path,
    keyStore: SvalSecretStore.keyStore,
  };
  const dir = await makeTempDir("sval-join-reading-identity");
  SvalIdentity.path = PathUtils.join(dir, "sval-identity.json");
  SvalIdentity.localKeyPath = PathUtils.join(dir, "sval-local-key");
  SvalSecretStore.path = PathUtils.join(dir, "sval-secrets.json");
  SvalSecretStore.keyStore = new MemoryKeyStore();
  SvalIdentity.forgetCachedValues();
  registerCleanupFunction(() => {
    Object.assign(SvalIdentity, {
      path: previous.path,
      localKeyPath: previous.localKeyPath,
    });
    SvalSecretStore.path = previous.secrets;
    SvalSecretStore.keyStore = previous.keyStore;
    SvalIdentity.forgetCachedValues();
  });
  await SvalIdentity.localKey();

  const me = await device("join-reading");
  const engine = me.make();
  const ws = await engine.mutate({ kind: "addWorkspace", name: "W" });
  const key = crypto.getRandomValues(new Uint8Array(32));
  const published = async () => {
    const reader = new SvalEngine({
      root: me.shared,
      keyBytes: key,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    try {
      return JSON.parse(await reader.publishedTree(SYNC_DOCUMENT)).nodes;
    } finally {
      reader.terminate();
    }
  };

  const joined = await SvalKeyJoin.join(engine, key);
  Assert.equal(joined.outcome, "adopted", `joined: ${joined.reason}`);
  Assert.ok(sameKey(engine.syncKey, key), "the engine is on the new key");
  await engine.sync(SYNC_DOCUMENT);
  Assert.ok(
    (await published())[ws],
    "this device's workspace is published with no reading"
  );
});

/**
 * @param {Uint8Array} a
 * @param {Uint8Array} b
 * @returns {boolean}
 */
function sameKey(a, b) {
  return a.length === b.length && a.every((byte, i) => byte === b[i]);
}
