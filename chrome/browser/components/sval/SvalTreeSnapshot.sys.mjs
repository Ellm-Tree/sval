/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The latest tree each engine has handed out, for readers that must answer
 * at once and cannot wait for the engine: a content policy, a channel's
 * redirect, a file picker. Every read of an engine's tree passes through
 * `SvalEngine.tree`, which notes what it read here, so the copy is the tree
 * as of the latest read. Whoever writes the tree reads it back once the
 * write has landed (`SvalTabs`' observer does after each change), so the copy
 * holds every write that has landed and been read.
 *
 * Every reader of one engine is handed the same parsed tree until the
 * engine answers a different one, so a reader never edits the tree it is
 * handed, and two reads that hand out the same `nodes` object read the same
 * document.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

/** @type {WeakMap<object, {json: string, tree: object, nodes: object, afterPass: boolean}>} */
const latest = new WeakMap();

/**
 * Engines a pass has read this device's copy for. A tree an engine answers
 * before that holds what the engine had loaded so far, which can be nothing,
 * so a node missing from it says nothing of a close.
 *
 * @type {WeakSet<object>}
 */
const copyRead = new WeakSet();

/** Told each time a tree that differs from the last one is noted. */
const listeners = new Set();

/**
 * Notes the tree `engine` just answered, and parses it unless it is the
 * tree last noted for the engine.
 *
 * @param {object} engine
 * @param {string} json The tree as the engine serialised it.
 * @returns {object} The tree, parsed: the object the last call returned
 *   when `json` is what that call was given.
 */
export function noteTree(engine, json) {
  const afterPass = copyRead.has(engine);
  const kept = latest.get(engine);
  const same = kept?.json === json;
  if (same && kept.afterPass === afterPass) {
    return kept.tree;
  }
  const tree = same ? kept.tree : JSON.parse(json);
  latest.set(engine, { json, tree, nodes: tree.nodes ?? {}, afterPass });
  for (const listener of listeners) {
    try {
      listener(engine);
    } catch (err) {
      SvalLog.warn(`a tree listener failed: ${SvalLog.errorName(err)}`);
    }
  }
  return tree;
}

/**
 * @param {object} engine
 * @returns {object|null} The `nodes` of the latest tree read from `engine`,
 *   or null before its first read.
 */
export function latestNodes(engine) {
  return latest.get(engine)?.nodes ?? null;
}

/**
 * @param {object} engine
 * @returns {object|null} The `nodes` of the latest tree read from `engine`
 *   after a pass read this device's copy ({@link markCopyRead}), or null. A
 *   node a document held leaves it only by a close, so a node missing from
 *   this is closed.
 */
export function readNodes(engine) {
  const known = latest.get(engine);
  return known?.afterPass ? known.nodes : null;
}

/**
 * Records that a pass has read this device's copy for `engine`.
 *
 * @param {object} engine
 */
export function markCopyRead(engine) {
  copyRead.add(engine);
}

/**
 * @param {object} engine
 * @returns {boolean} Whether a pass has read this device's copy for `engine`.
 */
export function isCopyRead(engine) {
  return copyRead.has(engine);
}

/**
 * Tells `listener` of each tree that differs from the last one noted for
 * its engine.
 *
 * @param {(engine: object) => void} listener
 */
export function onTree(listener) {
  listeners.add(listener);
}
