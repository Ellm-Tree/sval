/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */
/* import-globals-from history_head.js */
/* import-globals-from history_shared_head.js */

// A week written while the shared folder was away counts as published only
// once a step has reached the folder with it (history-sync spec §3).

add_task(async function a_week_written_offline_reaches_a_peer_once_back() {
  const a = await device("hist-offline");
  const away = `${a.shared}-away`;
  await IOUtils.move(a.shared, away);

  // A visit from three weeks ago, which only the seed writes, so its week is
  // never the current one and is let go once published.
  const old = Date.now() - 3 * WEEK_MS;
  const alice = a.make();
  const aliceSync = await historyOn(
    alice,
    new FakeHistory([
      { url: "https://offline.example/", visitedAt: old, title: "Offline" },
    ])
  );
  // Enough steps for the week to have been let go twice over, had they
  // counted: once after its write, once after the index named it.
  for (let i = 0; i < 6; i++) {
    Assert.equal(
      (await step(alice, aliceSync)).shared,
      "unreachable",
      "the folder is away"
    );
  }

  await IOUtils.move(away, a.shared);
  for (let i = 0; i < 3; i++) {
    Assert.equal(
      (await step(alice, aliceSync)).shared,
      "reached",
      "the folder is back"
    );
  }

  const bobHistory = new FakeHistory();
  const bob = new SvalEngine({
    root: await makeTempDir("sval-hist-offline-b-local"),
    sharedRoot: a.shared,
    keyBytes: a.keyBytes,
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => bob.terminate());
  const bobSync = await historyOn(bob, bobHistory);
  for (let i = 0; i < 3; i++) {
    await step(bob, bobSync);
  }

  Assert.ok(
    bobHistory.has("https://offline.example/", old),
    "the visit made while the folder was away reached the other device"
  );
});

/**
 * A cloud client can put a device's index in the folder before the week's
 * file the index announces. The week is merged once that file is there, and
 * never counted as merged without it.
 */
add_task(async function a_week_announced_before_its_file_is_merged_later() {
  const { old, bob, putBack } = await aWeekWhoseFileHasNotArrived(
    "hist-announced-first"
  );
  const bobHistory = new FakeHistory();
  const bobSync = await historyOn(bob, bobHistory);
  for (let i = 0; i < 4; i++) {
    await step(bob, bobSync);
  }
  Assert.ok(
    !bobHistory.has("https://late.example/", old),
    "the visit has not arrived, since its week's file has not"
  );

  await putBack();
  for (let i = 0; i < 3; i++) {
    await step(bob, bobSync);
  }
  Assert.ok(
    bobHistory.has("https://late.example/", old),
    "the visit arrives once the week's file does"
  );
});

/**
 * A folder with a week of one device's in it, and that device's file for
 * the week taken out, as a cloud client that has delivered the index alone
 * leaves it.
 *
 * @param {string} label Distinguishes this task's folder.
 * @returns {Promise<object>} `{ a, alice, week, old, bob, putBack }`: the
 *   folder, the device whose file it is, the week and a time in it, a second
 *   device that has loaded nothing, and a function that puts the file back.
 */
async function aWeekWhoseFileHasNotArrived(label) {
  const a = await device(label);
  const old = Date.now() - 3 * WEEK_MS;
  const week = weekOf(old);
  const alice = a.make();
  const aliceSync = await historyOn(
    alice,
    new FakeHistory([
      { url: "https://late.example/", visitedAt: old, title: "Late" },
    ])
  );
  for (let i = 0; i < 4; i++) {
    await step(alice, aliceSync);
  }
  const bob = new SvalEngine({
    root: await makeTempDir(`sval-${label}-b-local`),
    sharedRoot: a.shared,
    keyBytes: a.keyBytes,
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => bob.terminate());
  // An engine that has loaded nothing names the week's directory alone.
  const [dir] = await bob.workspaceDirsOf(a.keyBytes, [week]);
  // The file Alice keeps the week in: her `.loro` file, since she holds no
  // data in the old format.
  let inFolder = null;
  for (const name of await bob.filesOf(week, alice.deviceIdHex)) {
    const path = PathUtils.join(a.shared, "sval", "ws", dir, name);
    if (await IOUtils.exists(path)) {
      inFolder = path;
    }
  }
  Assert.ok(inFolder, "the week's file is in the folder");
  const notYet = `${a.shared}-not-yet`;
  await IOUtils.move(inFolder, notYet);
  return {
    a,
    alice,
    week,
    old,
    bob,
    putBack: () => IOUtils.move(notYet, inFolder),
  };
}

/**
 * What this device wrote to a week is announced while the week still waits
 * for another device's file: a delete carried into it must reach the others
 * either way.
 */
add_task(
  async function a_week_that_waits_still_announces_this_devices_writes() {
    const { week, old, bob } = await aWeekWhoseFileHasNotArrived("hist-waits");
    const { HISTORY_INDEX } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs"
    );
    // A visit of this device's own in the same week, which its seed writes.
    const bobSync = await historyOn(
      bob,
      new FakeHistory([
        { url: "https://mine.example/", visitedAt: old + 1000, title: "Mine" },
      ])
    );
    for (let i = 0; i < 6; i++) {
      await step(bob, bobSync);
    }
    Assert.ok(bob.hasDocument(week), "the week still waits for the other file");
    const announced = (await bob.shards(HISTORY_INDEX)).find(
      shard => shard.name === week
    );
    Assert.equal(
      announced.changedBy,
      bob.deviceIdHex,
      "and the index names this device's write to it"
    );
  }
);

/**
 * A file that has not come after a week of waiting is taken for one that
 * will not, and the week is let go.
 */
add_task(async function a_week_stops_waiting_for_a_file_that_never_comes() {
  const { week, bob } = await aWeekWhoseFileHasNotArrived("hist-never");
  let clock = Date.now();
  const bobSync = new SvalHistorySync({
    engine: bob,
    places: new FakeHistory(),
    storage: memoryStorage(),
    requestPass: () => {},
    sessions: new FakeSessions(),
    now: () => clock,
  });
  registerCleanupFunction(() => bobSync.stop());
  await bobSync.start();
  for (let i = 0; i < 4; i++) {
    await step(bob, bobSync);
  }
  Assert.ok(bob.hasDocument(week), "the week waits for the other file");

  clock += 8 * 24 * 60 * 60 * 1000;
  for (let i = 0; i < 3; i++) {
    await step(bob, bobSync);
  }
  Assert.ok(!bob.hasDocument(week), "and is let go after a week of waiting");
});
