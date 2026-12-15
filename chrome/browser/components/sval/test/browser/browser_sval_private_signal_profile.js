/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Any process of the user's may send Sval SIGUSR2, which stops a running
 * profiler and writes its profile to disk (`profiler_dump_and_stop`). A
 * profile names the pages each process has open, so while a private window
 * is open the signal stops the profiler and writes nothing. With none open,
 * the profile is written. The profiler writes to MOZ_UPLOAD_DIR, which
 * `scripts/test.sh` sets to a folder of the run's own.
 */

const { Subprocess } = ChromeUtils.importESModule(
  "resource://gre/modules/Subprocess.sys.mjs"
);

/** @returns {Promise<string[]>} The profiles in the folder the signal writes to. */
async function profiles() {
  const dir = Services.env.get("MOZ_UPLOAD_DIR");
  if (!(await IOUtils.exists(dir))) {
    return [];
  }
  return (await IOUtils.getChildren(dir))
    .filter(path => /\/profile_[^/]*\.json$/.test(path))
    .sort();
}

/**
 * Starts the profiler, then stops it with SIGUSR2 sent from another process.
 *
 * @returns {Promise<string[]>} The profiles the signal wrote.
 */
async function profilesTheSignalWrites() {
  Assert.ok(!Services.profiler.IsActive(), "the profiler starts stopped");
  const before = await profiles();
  await within(
    Services.profiler.StartProfiler(1_000_000, 1, ["js"], ["GeckoMain"]),
    10_000,
    "the profiler starting"
  );
  atTaskEnd(
    () => Services.profiler.IsActive() && Services.profiler.StopProfiler()
  );
  const kill = await Subprocess.call({
    command: "/bin/kill",
    arguments: ["-USR2", String(Services.appinfo.processID)],
  });
  const { exitCode } = await within(kill.wait(), 10_000, "kill exiting");
  Assert.equal(exitCode, 0, "the signal is sent");
  // The profiler stops once a profile it writes is on disk. While private
  // it stops from the thread that took the signal, which fires no
  // "profiler-stopped" in this process, so the test reads its state.
  await within(
    TestUtils.waitForCondition(
      () => !Services.profiler.IsActive(),
      "the profiler stopping"
    ),
    30_000,
    "the signal stopping the profiler"
  );
  const written = (await profiles()).filter(path => !before.includes(path));
  for (const path of written) {
    await IOUtils.remove(path);
  }
  return written;
}

add_task(async function the_signal_writes_no_profile_while_private() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(
    () =>
      !win.closed &&
      within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  Assert.deepEqual(
    await profilesTheSignalWrites(),
    [],
    "with a private window open, the signal writes no profile"
  );

  const lastPrivateContextGone = TestUtils.topicObserved(
    "last-pb-context-exited"
  );
  await within(
    BrowserTestUtils.closeWindow(win),
    15_000,
    "the private window closing"
  );
  await within(
    lastPrivateContextGone,
    15_000,
    "the last private browsing context going"
  );
  Assert.equal(
    (await profilesTheSignalWrites()).length,
    1,
    "with none open, the signal writes the profile"
  );
});
