/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A tree read before a pass has read this device's copy can hold nothing
 * yet, so a reader that takes a missing node for a closed one waits for a
 * tree read after that pass.
 */

const { noteTree, latestNodes, readNodes, markCopyRead, isCopyRead } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs"
  );

const note = (engine, nodes) => noteTree(engine, JSON.stringify({ nodes }));

add_task(function a_tree_read_before_the_pass_tells_no_close() {
  const engine = {};
  note(engine, {});
  Assert.deepEqual(latestNodes(engine), {}, "the read is kept");
  Assert.equal(readNodes(engine), null, "but it tells nothing gone");

  markCopyRead(engine);
  Assert.ok(isCopyRead(engine), "the pass has read the copy");
  Assert.equal(
    readNodes(engine),
    null,
    "a tree read before the pass still tells nothing"
  );

  note(engine, {});
  Assert.deepEqual(
    readNodes(engine),
    {},
    "the same tree read again after the pass counts"
  );
  note(engine, { a: { kind: "tab" } });
  Assert.deepEqual(
    Object.keys(readNodes(engine)),
    ["a"],
    "and every later one"
  );
});

add_task(function each_engine_has_its_own_pass() {
  const read = {};
  const fresh = {};
  markCopyRead(read);
  note(read, { a: { kind: "tab" } });
  note(fresh, { b: { kind: "tab" } });
  Assert.ok(readNodes(read), "the engine whose pass ran answers");
  Assert.equal(readNodes(fresh), null, "a new engine waits for its own pass");
});
