/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * What a read of the engine's tree hands out (`SvalEngine.tree`,
 * `SvalTreeSnapshot`): the same object for as long as the document is the
 * same, which is how a window tells that a pass changed nothing, and a new
 * one once it differs, with the earlier object left as it was read.
 */

const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { latestNodes } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

do_get_profile();

add_task(async function a_read_answers_a_new_tree_only_once_it_changed() {
  const engine = new SvalEngine({
    root: await makeTempDir("sval-tree-reads"),
    keyBytes: crypto.getRandomValues(new Uint8Array(32)),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => engine.terminate());
  const first = crypto.randomUUID();
  await engine.mutate({
    kind: "addWorkspace",
    id: first,
    name: "One",
    icon: null,
  });

  const read = await engine.tree();
  Assert.ok(read.nodes[first], "the tree holds what was written");
  Assert.strictEqual(
    await engine.tree(),
    read,
    "an unchanged document is the tree already read"
  );
  Assert.strictEqual(
    latestNodes(engine),
    read.nodes,
    "and what a reader that can't wait is given"
  );

  const second = crypto.randomUUID();
  await engine.mutate({
    kind: "addWorkspace",
    id: second,
    name: "Two",
    icon: null,
  });
  const next = await engine.tree();
  Assert.notStrictEqual(next.nodes, read.nodes, "a change is a new tree");
  Assert.ok(next.nodes[second], "holding the change");
  Assert.ok(!(second in read.nodes), "and the earlier tree is as it was read");
  Assert.strictEqual(latestNodes(engine), next.nodes, "the latest is the new");
});
