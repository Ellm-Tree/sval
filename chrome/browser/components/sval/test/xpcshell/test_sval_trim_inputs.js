/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * What each pass hands the engine to trim a document's files by (Loro sync
 * spec, "Trimming"): timer time once this session has a reading of the
 * clock, and none before, so a clock moved while Sval was closed decides
 * nothing; and whether this device has a shared folder.
 */

const { SvalClock } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalClock.sys.mjs"
);

/** The process's timer time, while `timer.at` holds one. */
const timer = { at: null };
const realTimerNow = SvalClock.swapTimerNowForTests(() => timer.at);
registerCleanupFunction(() => SvalClock.swapTimerNowForTests(realTimerNow));

/**
 * Runs `pass` with `engine`'s posts to the worker watched.
 *
 * @param {SvalEngine} engine
 * @param {Function} pass Resolves once the pass is done.
 * @returns {Promise<object[]>} the `trim` each pass and shared merge posted,
 *   as `{ call, trim }`.
 */
async function trimsPosted(engine, pass) {
  const posted = [];
  engine.post = (...args) => {
    if (["sync", "mergeSnapshot"].includes(args[0])) {
      posted.push({ call: args[0], trim: args[1][0].trim });
    }
    return SvalEngine.prototype.post.apply(engine, args);
  };
  try {
    await pass();
  } finally {
    delete engine.post;
  }
  return posted;
}

add_task(
  async function a_pass_hands_the_engine_timer_time_only_once_there_is_one() {
    const { make } = await device("trim-time");
    const engine = make();
    await engine.mutate({ kind: "addWorkspace", name: "Mine", now: 1000 });

    timer.at = null;
    const before = await trimsPosted(engine, () =>
      engine.sync(WORKSPACE, 2000, { shared: "wait" })
    );
    Assert.ok(
      before.some(({ call }) => call == "sync"),
      "the profile pass ran"
    );
    Assert.ok(
      before.some(({ call }) => call == "mergeSnapshot"),
      "the shared merge ran"
    );
    for (const { call, trim } of before) {
      Assert.strictEqual(trim.timerNow, undefined, `no time for ${call}`);
      Assert.strictEqual(trim.sharedFolder, true, `a folder for ${call}`);
    }

    timer.at = 1_800_000_000_000;
    const after = await trimsPosted(engine, () =>
      engine.sync(WORKSPACE, 3000, { shared: "fresh" })
    );
    Assert.greaterOrEqual(
      after.length,
      2,
      "a profile pass and a shared merge ran"
    );
    for (const { call, trim } of after) {
      Assert.strictEqual(trim.timerNow, timer.at, `the time for ${call}`);
    }
  }
);

add_task(async function a_device_with_no_folder_says_it_has_none() {
  const { make } = await device("trim-alone");
  const engine = make({ sharedRoot: null });
  timer.at = 1_800_000_000_000;
  await engine.mutate({ kind: "addWorkspace", name: "Mine", now: 1000 });
  const posted = await trimsPosted(engine, () =>
    engine.sync(WORKSPACE, 2000, { shared: "skip" })
  );
  Assert.ok(posted.length, "a pass ran");
  for (const { trim } of posted) {
    Assert.deepEqual(trim, {
      timerNow: timer.at,
      sharedFolder: false,
    });
  }
});
