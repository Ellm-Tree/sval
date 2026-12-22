/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * A step reuses the bytes of another device's file it merged before when the
 * file has not changed, and still takes in a change the moment one is
 * published.
 */

/**
 * Every listed entry a step's reads hand on, while `run` runs.
 *
 * @param {Function} run
 * @returns {Promise<object[]>} `{ name, sha256, file }` each; `file` is null
 *   for a file the helper did not copy because the browser held it.
 */
async function entriesRead(run) {
  const realReadDirs = SvalSharedFolder.readDirs;
  const entries = [];
  SvalSharedFolder.readDirs = function (args) {
    return realReadDirs.call(this, {
      ...args,
      consume: read => {
        for (const listed of read.dirs) {
          entries.push(...listed.entries);
        }
        return args.consume(read);
      },
    });
  };
  try {
    await run();
  } finally {
    SvalSharedFolder.readDirs = realReadDirs;
  }
  return entries;
}

add_task(
  async function an_unchanged_peer_file_is_reused_and_a_change_arrives() {
    const a = await device("held");
    const alice = a.make();
    const bob = new SvalEngine({
      root: await makeTempDir("sval-held-b-local"),
      sharedRoot: a.shared,
      keyBytes: a.keyBytes,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    registerCleanupFunction(() => bob.terminate());

    const one = await bob.mutate({
      kind: "addWorkspace",
      name: "One",
      now: 1000,
    });
    Assert.equal(
      (await bob.sync(WORKSPACE, 2000, { shared: "wait" })).shared,
      "reached",
      "bob publishes"
    );
    const first = await entriesRead(async () => {
      Assert.equal(
        (await alice.sync(WORKSPACE, 3000, { shared: "wait" })).shared,
        "reached"
      );
    });
    Assert.ok(
      first.length && first.every(entry => entry.file !== null),
      "a first step copies every file"
    );
    Assert.ok((await alice.tree()).nodes[one], "alice has bob's workspace");

    const again = await entriesRead(async () => {
      Assert.equal(
        (await alice.sync(WORKSPACE, 4000, { shared: "wait" })).shared,
        "reached"
      );
    });
    Assert.ok(
      again.some(entry => entry.file === null),
      "a step after it reuses a file nobody changed"
    );
    Assert.ok(
      (await alice.tree()).nodes[one],
      "and alice still has his workspace"
    );

    const two = await bob.mutate({
      kind: "addWorkspace",
      name: "Two",
      now: 5000,
    });
    Assert.equal(
      (await bob.sync(WORKSPACE, 6000, { shared: "wait" })).shared,
      "reached",
      "bob publishes a change"
    );
    Assert.equal(
      (await alice.sync(WORKSPACE, 7000, { shared: "wait" })).shared,
      "reached"
    );
    const nodes = (await alice.tree()).nodes;
    Assert.ok(nodes[two], "the change reaches alice");
    Assert.ok(nodes[one], "beside what she had");
  }
);

add_task(async function a_change_reaches_a_document_opened_again() {
  const SETTINGS = "settings";
  const a = await device("held-again");
  const alice = a.make();
  const bob = new SvalEngine({
    root: await makeTempDir("sval-held-again-b-local"),
    sharedRoot: a.shared,
    keyBytes: a.keyBytes,
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => bob.terminate());
  const set = (engine, key, now) =>
    engine.mutate({
      kind: "setSetting",
      document: SETTINGS,
      key,
      valueJson: "true",
      now,
    });
  const step = async (engine, now) =>
    Assert.equal(
      (await engine.sync(WORKSPACE, now, { shared: "wait" })).shared,
      "reached"
    );
  await alice.addDocument(SETTINGS);
  await bob.addDocument(SETTINGS);
  await set(alice, "hers", 1000);
  await set(bob, "his", 1000);
  await step(alice, 2000);
  await step(bob, 3000);
  await step(alice, 4000);
  await step(alice, 5000);
  Assert.deepEqual(await alice.settings(SETTINGS), { hers: true, his: true });

  await alice.removeDocument(SETTINGS);
  await set(bob, "later", 6000);
  await step(bob, 7000);
  await alice.addDocument(SETTINGS);
  await step(alice, 8000);
  Assert.deepEqual(
    await alice.settings(SETTINGS),
    { hers: true, his: true, later: true },
    "the first step after it opens again brings in bob's change"
  );
});
