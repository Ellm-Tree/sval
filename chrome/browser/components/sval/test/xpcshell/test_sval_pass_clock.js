/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * The passes the profile's engine runs with nobody asking: one after a
 * burst of changes, and one whenever a shared step falls due while a window
 * is attached. Each task makes its engine the profile's, as a window's start
 * does.
 */

const { failEngineCalls } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestFault.sys.mjs"
);

const BACKGROUND_PREF = "browser.sval.sync.background.enabled";

/**
 * Makes `engine` the profile's until the task ends.
 *
 * @param {SvalEngine} engine
 */
function asProfileEngine(engine) {
  SvalEngine.setSharedInstance(engine);
  registerCleanupFunction(() => {
    if (SvalEngine.sharedInstance === engine) {
      SvalEngine.setSharedInstance(null);
    }
  });
}

/** The profile has no engine again, as before the task. */
function noProfileEngine() {
  SvalEngine.setSharedInstance(null);
}

/**
 * Resolves with the report of the next pass `engine` runs.
 *
 * @param {SvalEngine} engine
 * @returns {Promise<object>}
 */
function nextPass(engine) {
  return new Promise(resolve => {
    const forget = engine.addPassListener(report => {
      forget();
      resolve(report);
    });
  });
}

/**
 * A change waits for the changes after it, and no longer than the cap from
 * the first of them. The engine's clock is the test's: the first change's
 * pass is a minute away, and a change made just short of the cap moves it
 * to the cap, which is then milliseconds off.
 */
add_task(async function a_burst_waits_for_its_last_change_up_to_the_cap() {
  const mine = await device("clock-cap", { chosen: false });
  let at = 1_000;
  const engine = mine.make({
    sharedRoot: null,
    monotonic: () => at,
    passDelayMs: 60_000,
    passDelayMaxMs: 60_050,
  });
  asProfileEngine(engine);
  await engine.sync(WORKSPACE);

  const passed = nextPass(engine);
  const first = await engine.mutate({ kind: "addWorkspace", name: "First" });
  at += 60_040;
  const last = await engine.mutate({ kind: "addWorkspace", name: "Last" });
  const report = await within(passed, 10_000, "the pass for the burst");
  Assert.ok(report.wrote, "one pass wrote the burst");
  Assert.equal(await engine.publishPending(), null, "and left nothing over");
  const nodes = await readBack(mine.local, mine.keyBytes);
  Assert.ok(nodes[first] && nodes[last], "the file holds both changes");
  noProfileEngine();
});

/**
 * A window writes what its tabs hold before the pass, so the pass that
 * publishes a page's address is the one that was asked for it.
 */
add_task(async function what_a_window_holds_is_written_before_the_pass() {
  const mine = await device("clock-flush", { chosen: false });
  const engine = mine.make({ sharedRoot: null, passDelayMs: 20 });
  asProfileEngine(engine);
  await engine.sync(WORKSPACE);

  const flushed = [];
  let written = null;
  const forget = engine.addFlusher(async ({ idle }) => {
    flushed.push(idle);
    if (written === null) {
      written = await engine.mutate({ kind: "addWorkspace", name: "Held" });
    }
  });
  const passed = nextPass(engine);
  engine.contentWaiting();
  const report = await within(passed, 10_000, "the pass after the flush");
  forget();
  Assert.ok(
    flushed.length && flushed.every(idle => !idle),
    "the flusher ran for a change, before the pass"
  );
  Assert.ok(report.wrote, "and the pass wrote a file");
  const nodes = await readBack(mine.local, mine.keyBytes);
  Assert.ok(nodes[written], "which holds what the flusher wrote");
  noProfileEngine();
});

/**
 * With the passes Sval runs on its own turned off, a change still has the
 * windows write what they hold, and no pass runs for it.
 */
add_task(
  async function the_pref_off_writes_what_windows_hold_and_runs_no_pass() {
    const mine = await device("clock-pref", { chosen: false });
    const engine = mine.make({ sharedRoot: null, passDelayMs: 20 });
    asProfileEngine(engine);
    await engine.sync(WORKSPACE);
    const passes = [];
    const forgetPasses = engine.addPassListener(report => passes.push(report));

    Services.prefs.setBoolPref(BACKGROUND_PREF, false);
    registerCleanupFunction(() =>
      Services.prefs.clearUserPref(BACKGROUND_PREF)
    );
    const flushed = Promise.withResolvers();
    const forget = engine.addFlusher(() => flushed.resolve());
    await engine.mutate({ kind: "addWorkspace", name: "Kept back" });
    await within(flushed.promise, 10_000, "the flush with the pref off");
    // The clock reads the pref in the turn its flushers settle in, and an
    // answer from the worker comes in a later one.
    await engine.tree();

    // A pass the clock had run for the first change would be heard before
    // the one for this change: the engine runs its passes in order.
    Services.prefs.clearUserPref(BACKGROUND_PREF);
    const passed = nextPass(engine);
    await engine.mutate({ kind: "addWorkspace", name: "Published" });
    await within(passed, 10_000, "the pass with the pref on");
    forget();
    forgetPasses();
    Assert.equal(
      passes.length,
      1,
      "one pass ran, for the change made with it on"
    );
    Assert.equal(await engine.publishPending(), null, "and published both");
    noProfileEngine();
  }
);

/**
 * A pass that could not save this device's copy is run again while a
 * window is attached, with no change to ask for it, so the copy is saved
 * once the profile can be written.
 */
add_task(
  async function a_failed_pass_is_run_again_while_a_window_is_attached() {
    const mine = await device("clock-retry", { chosen: false });
    const engine = mine.make({
      sharedRoot: null,
      passDelayMs: 20,
      passDelayMaxMs: 40,
    });
    asProfileEngine(engine);
    await engine.sync(WORKSPACE);
    const forget = engine.addFlusher(() => {});
    const failures = [];
    const forgetFailures = engine.addFailureListener(err => failures.push(err));
    const fault = failEngineCalls(engine, "sync");

    await engine.mutate({ kind: "addWorkspace", name: "Unsaved" });
    await waitForCondition(
      () => failures.length >= 2,
      "the pass failed, and failed again when run again"
    );
    const passed = nextPass(engine);
    fault.mend();
    await within(passed, 10_000, "the pass once the profile can be written");
    forget();
    forgetFailures();
    Assert.equal(await engine.publishPending(), null, "the change is saved");
    noProfileEngine();
  }
);

/**
 * The folder is exchanged when a step falls due, with nobody asking, which
 * is how another device's change arrives on an idle one. It is exchanged
 * only while a window is attached: with none, no step runs on its own.
 */
add_task(
  async function the_folder_is_exchanged_only_while_a_window_is_attached() {
    const mine = await device("clock-idle");
    const engine = mine.make({
      passDelayMs: 20,
      sharedIntervalMs: 1,
      sharedRetryMs: 1,
    });
    asProfileEngine(engine);
    Assert.equal(
      (await engine.sync(WORKSPACE, Date.now(), { shared: "wait" })).shared,
      "reached",
      "this device reaches the folder"
    );
    const steps = [];
    const forgetSteps = engine.addSharedListener(report => steps.push(report));

    // The other device's pass waits on a step of its own, which takes many
    // times the interval this device's steps are due at.
    const peer = new SvalEngine({
      root: await makeTempDir("sval-clock-idle-peer"),
      sharedRoot: mine.shared,
      keyBytes: mine.keyBytes,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    registerCleanupFunction(() => peer.terminate());
    await peer.sync(WORKSPACE, Date.now(), { shared: "wait" });
    const theirs = await peer.mutate({ kind: "addWorkspace", name: "Theirs" });
    await peer.sync(WORKSPACE, Date.now(), { shared: "wait" });
    Assert.deepEqual(steps, [], "no step ran with no window attached");
    Assert.ok(
      !(theirs in ((await engine.tree()).nodes ?? {})),
      "so the other device's change has not arrived"
    );

    // The window goes as its first step ends, in the turn the step's
    // listeners are told in: the clock's next step is set from a step's end,
    // and one more would still be running when the file ends.
    let exchanged = false;
    let forget = () => {};
    const forgetExchange = engine.addSharedListener(report => {
      if (report.shared === "reached") {
        exchanged = true;
        forget();
        forgetExchange();
      }
    });
    forget = engine.addFlusher(() => {});
    await waitForStep(
      () => exchanged,
      "a step running on its own with a window attached"
    );
    forgetSteps();
    Assert.ok(
      theirs in ((await engine.tree()).nodes ?? {}),
      "and the other device's change arrived with it"
    );
    noProfileEngine();
    await waitForStep(() => !SvalSharedFolder.busy, "the step's helper going");
  }
);
