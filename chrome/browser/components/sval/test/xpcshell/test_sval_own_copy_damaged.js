/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * This device's own file in the profile is the copy Sval works from, and with
 * no sync folder the only one. A pass keeps a second copy beside it, and a
 * device whose own file will not open reads that copy (local-copy spec §4.7).
 * Each task damages the real file under a real engine.
 */

/**
 * What a damaged file holds, from the file as it was saved. A write is a
 * temp file and a rename, and a power cut can keep the rename while losing
 * some or all of the bytes behind it: the file system records a file's name
 * and length apart from its contents.
 */
const DAMAGE = {
  "zeros at its full length, the name kept and no bytes": healthy =>
    new Uint8Array(healthy.length),
  "nothing at all, the name kept and no length": () => new Uint8Array(0),
  "its first half, the length cut short": healthy =>
    healthy.slice(0, healthy.length >> 1),
  "its first half and then zeros, the later blocks lost": healthy =>
    Uint8Array.from(healthy).fill(0, healthy.length >> 1),
  "one bit turned over, as a failing disk leaves": healthy => {
    const flipped = Uint8Array.from(healthy);
    flipped[healthy.length >> 1] ^= 1;
    return flipped;
  },
  "other bytes": healthy =>
    crypto.getRandomValues(new Uint8Array(healthy.length)),
};

/**
 * A device with no sync folder that has saved one workspace.
 *
 * @param {string} name Distinguishes this task's profile.
 * @returns {Promise<object>} `{ engine, make, kept, own }`: the running
 *   engine, a function that starts the device again, the workspace's id and
 *   the path of this device's own file.
 */
async function savedDevice(name) {
  const root = await makeTempDir(`sval-own-copy-${name}`);
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  const deviceId = crypto.getRandomValues(new Uint8Array(16));
  const make = () => new SvalEngine({ root, keyBytes, deviceId });
  const engine = make();
  const kept = await engine.mutate({ kind: "addWorkspace", name: "Kept" });
  const saved = await engine.sync(WORKSPACE);
  Assert.notEqual(saved.wrote, null, "the device saved its copy");
  return { engine, make, kept, own: resolve(root, saved.wrote) };
}

/**
 * @param {string} own This device's own file.
 * @returns {Promise<string[]>} the other files Sval keeps beside it.
 */
async function besides(own) {
  return (await IOUtils.getChildren(PathUtils.parent(own))).filter(
    path => path !== own
  );
}

/**
 * @param {Uint8Array} a
 * @param {Uint8Array} b
 * @returns {boolean} whether the two hold the same bytes.
 */
function sameBytes(a, b) {
  return a.join(",") === b.join(",");
}

/**
 * @param {object} engine
 * @returns {Promise<string[]>} the ids of the nodes the engine holds.
 */
async function idsOf(engine) {
  return Object.keys((await engine.tree()).nodes);
}

add_task(async function a_damaged_own_file_opens_from_its_second_copy() {
  for (const [what, damage] of Object.entries(DAMAGE)) {
    const { engine, make, kept, own } = await savedDevice("damaged");
    engine.terminate();
    await IOUtils.write(own, damage(await IOUtils.read(own)));

    const restarted = make();
    let later;
    try {
      await restarted.sync(WORKSPACE);
      Assert.ok(
        (await idsOf(restarted)).includes(kept),
        `${what}: the workspace is there after a restart`
      );
      later = await restarted.mutate({ kind: "addWorkspace", name: "Later" });
      const saved = await restarted.sync(WORKSPACE);
      Assert.notEqual(saved.wrote, null, `${what}: the device saves again`);
    } finally {
      restarted.terminate();
    }

    const again = make();
    try {
      await again.sync(WORKSPACE);
      const ids = await idsOf(again);
      Assert.ok(
        ids.includes(kept) && ids.includes(later),
        `${what}: both workspaces are there after another restart`
      );
    } finally {
      again.terminate();
    }
  }
});

/**
 * A crash between a pass's two writes leaves the second copy and no own
 * file. Read as a first run, the device would begin again with nothing.
 */
add_task(async function a_missing_own_file_opens_from_its_second_copy() {
  const { engine, make, kept, own } = await savedDevice("missing");
  engine.terminate();
  await IOUtils.remove(own);

  const restarted = make();
  try {
    await restarted.sync(WORKSPACE);
    Assert.ok(
      (await idsOf(restarted)).includes(kept),
      "the workspace is there after a restart"
    );
  } finally {
    restarted.terminate();
  }
});

/**
 * A power cut before a write's rename leaves the file as it was, beside a
 * temp file holding part of what was being written. The device opens what
 * it had and saves again.
 */
add_task(async function a_write_cut_before_its_rename_loses_nothing() {
  const { engine, make, kept, own } = await savedDevice("before-rename");
  engine.terminate();
  const part = (await IOUtils.read(own)).slice(0, 16);
  for (const path of [own, ...(await besides(own))]) {
    await IOUtils.write(`${path}.tmp`, part);
  }

  const restarted = make();
  let later;
  try {
    await restarted.sync(WORKSPACE);
    Assert.ok(
      (await idsOf(restarted)).includes(kept),
      "the workspace is there after a restart"
    );
    later = await restarted.mutate({ kind: "addWorkspace", name: "Later" });
    const saved = await restarted.sync(WORKSPACE);
    Assert.notEqual(saved.wrote, null, "the device saves again");
  } finally {
    restarted.terminate();
  }

  const again = make();
  try {
    await again.sync(WORKSPACE);
    const ids = await idsOf(again);
    Assert.ok(
      ids.includes(kept) && ids.includes(later),
      "both workspaces are there after another restart"
    );
  } finally {
    again.terminate();
  }
});

/**
 * The second copy is written without a flush, so a power cut can leave it
 * as zeros beside an own file that is whole. The next launch writes it
 * again, and it is there when the own file is the one damaged later.
 */
add_task(async function a_damaged_second_copy_is_written_again_at_launch() {
  const { engine, make, kept, own } = await savedDevice("copy");
  engine.terminate();
  const zeros = DAMAGE["zeros at its full length, the name kept and no bytes"];
  for (const path of await besides(own)) {
    await IOUtils.write(path, zeros(await IOUtils.read(path)));
  }

  const restarted = make();
  try {
    await restarted.sync(WORKSPACE);
    Assert.ok(
      (await idsOf(restarted)).includes(kept),
      "the workspace is there after a restart"
    );
  } finally {
    restarted.terminate();
  }

  await IOUtils.write(own, zeros(await IOUtils.read(own)));
  const again = make();
  try {
    await again.sync(WORKSPACE);
    Assert.ok(
      (await idsOf(again)).includes(kept),
      "and after the own file is damaged in its turn"
    );
  } finally {
    again.terminate();
  }
});

/**
 * The second copy holds what the own file holds and nothing older, so what
 * the user deleted does not come back from it.
 */
add_task(async function the_second_copy_holds_nothing_the_user_deleted() {
  const { engine, make, kept, own } = await savedDevice("deleted");
  const deleted = await engine.mutate({
    kind: "addWorkspace",
    name: "Deleted",
  });
  await engine.sync(WORKSPACE);
  await engine.mutate({ kind: "remove", id: deleted });
  await engine.sync(WORKSPACE);
  engine.terminate();
  await IOUtils.write(own, DAMAGE["other bytes"](await IOUtils.read(own)));

  const restarted = make();
  try {
    await restarted.sync(WORKSPACE);
    const ids = await idsOf(restarted);
    Assert.ok(ids.includes(kept), "the workspace the user kept is there");
    Assert.ok(!ids.includes(deleted), "the one they deleted is not");
  } finally {
    restarted.terminate();
  }
});

/**
 * With no copy that opens, the pass fails and says why, so the panel can say
 * that Sval cannot open the user's Workspaces. Beginning again with nothing
 * would show an empty Sval and never save. Nothing on disk changes: the
 * damaged files may be all there is.
 */
add_task(async function with_no_copy_that_opens_the_pass_fails() {
  const { engine, make, kept, own } = await savedDevice("none");
  engine.terminate();
  const healthy = await IOUtils.read(own);
  const damaged = DAMAGE["other bytes"](healthy);
  const copies = await besides(own);
  Assert.notEqual(copies.length, 0, "the device kept a second copy");
  for (const path of [own, ...copies]) {
    await IOUtils.write(path, damaged);
  }

  const restarted = make();
  try {
    await Assert.rejects(
      restarted.sync(WORKSPACE),
      err => err.reason === "own_file_damaged",
      "the pass rejected over this device's own file"
    );
    Assert.deepEqual(await idsOf(restarted), [], "it began nothing of its own");
    for (const path of [own, ...copies]) {
      Assert.ok(
        sameBytes(await IOUtils.read(path), damaged),
        "the files are as they were"
      );
    }

    await IOUtils.write(own, healthy);
    await restarted.sync(WORKSPACE);
    Assert.ok(
      (await idsOf(restarted)).includes(kept),
      "the workspace is there once the file opens again"
    );
  } finally {
    restarted.terminate();
  }
});

/**
 * A running device holds the document, so it writes its file again. The
 * damaged file is kept beside it.
 */
add_task(async function an_own_file_damaged_while_running_is_written_again() {
  const { engine, make, kept, own } = await savedDevice("running");
  const damaged = DAMAGE["other bytes"](await IOUtils.read(own));
  await IOUtils.write(own, damaged);
  const later = await engine.mutate({ kind: "addWorkspace", name: "Later" });
  const saved = await engine.sync(WORKSPACE);
  Assert.notEqual(saved.wrote, null, "the device saved its copy again");
  engine.terminate();

  const held = await Promise.all(
    (await besides(own)).map(path => IOUtils.read(path))
  );
  Assert.ok(
    held.some(bytes => sameBytes(bytes, damaged)),
    "the damaged file is kept"
  );

  const restarted = make();
  try {
    await restarted.sync(WORKSPACE);
    const ids = await idsOf(restarted);
    Assert.ok(
      ids.includes(kept) && ids.includes(later),
      "both workspaces are there after a restart"
    );
  } finally {
    restarted.terminate();
  }
});

/**
 * A file a newer build wrote is intact, and that build's to read: the device
 * is told to update, and the file stays as it is.
 */
add_task(async function a_newer_builds_own_file_is_left_alone() {
  const { engine, make, own } = await savedDevice("newer");
  engine.terminate();
  // The byte after the magic is the format version (`crypto::open`).
  const newer = Uint8Array.from(await IOUtils.read(own));
  newer[3] += 1;
  await IOUtils.write(own, newer);

  const restarted = make();
  try {
    const report = await restarted.sync(WORKSPACE);
    Assert.ok(
      report.schemaTooNew.some(file => file.own),
      "the report names it as from a newer build"
    );
    Assert.ok(
      sameBytes(await IOUtils.read(own), newer),
      "the file stays in place"
    );
  } finally {
    restarted.terminate();
  }
});
