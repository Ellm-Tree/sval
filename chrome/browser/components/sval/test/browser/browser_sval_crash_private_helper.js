/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * The crash helper writes a crashed child's minidump into the profile's
 * minidumps folder, and the parent collects it from there later. While
 * private browsing is in use the helper writes none for a process every
 * window shares, so no copy of its memory touches the disk even for a
 * moment. The parent also removes such a minidump when it collects one, and
 * to see the helper's part alone this file makes the folder append-only
 * (`chflags uappnd`): files can be made in it, and none removed or moved
 * out. A minidump the helper wrote would then stay for the test to find.
 * With no private window open, one does.
 */

const { Subprocess } = ChromeUtils.importESModule(
  "resource://gre/modules/Subprocess.sys.mjs"
);

const utilityProcessTest = Cc[
  "@mozilla.org/utility-process-test;1"
].createInstance(Ci.nsIUtilityProcessTest);

/** @returns {string} The folder the crash helper writes minidumps to. */
function dumpsDir() {
  const dir = Services.dirsvc.get("ProfD", Ci.nsIFile);
  dir.append("minidumps");
  return dir.path;
}

/** @returns {Promise<string[]>} The minidumps in `dumpsDir()`. */
async function minidumps() {
  return (await IOUtils.getChildren(dumpsDir()))
    .filter(path => path.endsWith(".dmp"))
    .sort();
}

/** @param {string[]} args Arguments to chflags. */
async function chflags(...args) {
  const proc = await Subprocess.call({
    command: "/usr/bin/chflags",
    arguments: args,
  });
  const { exitCode } = await within(proc.wait(), 10_000, "chflags exiting");
  Assert.equal(exitCode, 0, `chflags ${args[0]} succeeds`);
}

/** Crashes a utility process, starting one when none runs. */
async function crashUtilityProcess() {
  const pid = await within(
    utilityProcessTest.startProcess(),
    15_000,
    "a utility process starting"
  );
  SimpleTest.expectChildProcessCrash();
  const gone = TestUtils.topicObserved(
    "ipc:utility-shutdown",
    (subject, data) => parseInt(data, 10) === pid
  );
  Cc["@mozilla.org/processtools-service;1"]
    .getService(Ci.nsIProcessToolsService)
    .crash(pid);
  await within(gone, 30_000, "the utility process crashing");
  utilityProcessTest.noteIntentionalCrash(pid);
}

add_task(async function the_helper_writes_no_minidump_while_private() {
  await IOUtils.makeDirectory(dumpsDir(), { ignoreExisting: true });
  const before = await minidumps();
  const files = await IOUtils.getChildren(dumpsDir());
  await chflags("uappnd", dumpsDir());
  atTaskEnd(async () => {
    await chflags("nouappnd", dumpsDir());
    for (const path of await IOUtils.getChildren(dumpsDir())) {
      if (!files.includes(path)) {
        await IOUtils.remove(path);
      }
    }
  });

  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  await crashUtilityProcess();
  Assert.deepEqual(
    await minidumps(),
    before,
    "with a private window open, the helper writes no minidump"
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
  await crashUtilityProcess();
  Assert.equal(
    (await minidumps()).filter(path => !before.includes(path)).length,
    1,
    "with none open, the helper's minidump stays in the folder"
  );
});
