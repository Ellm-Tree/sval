/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_panel_startup_helpers.js */

/**
 * A launch whose sync fails (spec §6): a failed pass is tried again on a
 * backing-off clock, a missing shared folder still draws everything, and a
 * folder that goes away is quiet.
 *
 * Each task opens windows on a fresh profile over temporary folders, which
 * start as a launch's windows do, and makes the failure for real: this
 * device's own file refuses its reads, or the shared folder is not there.
 * `browser_sval_startup_workspace.js` covers which workspace a launch shows;
 * the fixture they share is in `sval_panel_startup_helpers.js`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_startup_helpers.js",
  this
);

const { SvalIdentity } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIdentity.sys.mjs"
);
const SvalPanelModel = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const SvalTree = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { SvalCritical } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCritical.sys.mjs"
);
const { SvalTestDeny } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestDeny.sys.mjs"
);

/**
 * Publishes a workspace with one tab as this device, into `root`, its own
 * location, so the profile holds this device's own copy.
 *
 * @param {object} fixture `freshProfile`'s `publish` argument.
 * @param {string} fixture.root
 * @param {object} fixture.keys
 * @returns {Promise<object>} `{ ws, tab, file }`: the ids, and the path of
 *   the file the pass wrote.
 */
async function publishOwnCopy({ root, keys }) {
  const mine = new SvalEngine({
    root,
    ...keys,
    deviceId: await SvalIdentity.deviceId(),
  });
  try {
    const ws = await mine.mutate({
      kind: "addWorkspace",
      name: "Kept on this device",
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    const tab = await mine.mutate({
      kind: "addTab",
      parent: ws,
      name: "A page",
      url: "https://example.com/offline",
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    const report = await mine.sync(SvalTree.SYNC_DOCUMENT, Date.now());
    Assert.notEqual(report.wrote, null, "this device's copy was written");
    return {
      ws,
      tab,
      file: PathUtils.join(root, ...report.wrote.split("/")),
    };
  } finally {
    await stopEngine(mine);
  }
}

/**
 * A fresh profile whose own copy refuses its reads, as a cloud folder's file
 * still downloading or held open by another process does (spec §6.4), and a
 * window opened on it.
 *
 * @returns {Promise<object>} `{ win, planted, allow }`: `allow` gives the
 *   file its reads back.
 */
async function aLaunchWhoseOwnCopyRefusesReads() {
  let planted = null;
  const profile = await freshProfile({
    async publish(fixture) {
      planted = await publishOwnCopy(fixture);
      await SvalTestDeny.read(planted.file);
    },
  });
  const allow = () => SvalTestDeny.allow(planted.file);
  atTaskEnd(allow);
  const win = await profile.open();
  return { win, planted, allow };
}

/**
 * The clock that runs sync passes belongs to the tab observer, and the
 * observer only attaches once a pass has succeeded, so a first pass that
 * failed and was never retried would be the last pass of the session. Every
 * failure this is about clears by itself (spec §6.4), and a folder that is
 * merely slow wants the early tries close together, so the wait doubles.
 * The wait's ceiling, a minute, lies past this file's time limit.
 */
add_task(async function a_failed_startup_pass_is_tried_again_backing_off() {
  const { win, planted, allow } = await aLaunchWhoseOwnCopyRefusesReads();
  const panel = win.SvalPanel;

  Assert.strictEqual(
    SvalWindowWorkspace.of(win).id,
    null,
    "nothing was created: a device that cannot read its copy must not " +
      "decide it holds nothing"
  );
  Assert.ok(!panel.observer, "and no tab observer runs a clock");
  Assert.notStrictEqual(
    panel._startRetryTimer,
    null,
    "so startup has a try of its own waiting"
  );
  Assert.equal(
    panel._startRetryWaitMs,
    panel._startRetryMs * 2,
    "and the try after it waits twice as long"
  );

  await TestUtils.waitForCondition(
    () => panel._startRetryWaitMs === panel._startRetryMs * 4,
    "the device tried again by itself, failed, and doubled its wait",
    100,
    150
  );
  Assert.strictEqual(
    SvalWindowWorkspace.of(win).id,
    null,
    "still creating nothing"
  );

  await allow();
  await TestUtils.waitForCondition(
    () => SvalWindowWorkspace.of(win).id,
    "the next try reads the copy and shows its workspace",
    100,
    250
  );
  Assert.equal(
    SvalWindowWorkspace.of(win).id,
    planted.ws,
    "the one this device kept"
  );
  Assert.strictEqual(
    panel._startRetryWaitMs,
    null,
    "with the wait back where it started, so a launch that reads its " +
      "folder once does not carry a minute's patience into the next failure"
  );
});

/**
 * A fresh profile whose own copy holds bytes that do not open, as a file
 * the disk damaged does, and a window opened on it.
 *
 * @param {object} options
 * @param {boolean} options.secondCopy Whether the second copy Sval keeps
 *   beside the file is left as it was saved.
 * @returns {Promise<object>} `{ win, planted }`.
 */
async function aLaunchWhoseOwnCopyIsDamaged({ secondCopy }) {
  let planted = null;
  const profile = await freshProfile({
    async publish(fixture) {
      planted = await publishOwnCopy(fixture);
      const damaged = crypto.getRandomValues(
        new Uint8Array((await IOUtils.read(planted.file)).length)
      );
      const beside = await IOUtils.getChildren(PathUtils.parent(planted.file));
      for (const path of secondCopy ? [planted.file] : beside) {
        await IOUtils.write(path, damaged);
      }
    },
  });
  const win = await profile.open();
  atTaskEnd(() => SvalCritical.clear(win));
  return { win, planted };
}

/**
 * With no sync folder the profile's copy is all there is of the user's
 * Workspaces, so a launch that finds it damaged opens them from the second
 * copy, and says nothing.
 */
add_task(async function a_launch_whose_own_copy_is_damaged_shows_it() {
  const { win, planted } = await aLaunchWhoseOwnCopyIsDamaged({
    secondCopy: true,
  });
  Assert.equal(
    SvalWindowWorkspace.of(win).id,
    planted.ws,
    "the window shows the workspace this device kept"
  );
  Assert.ok(planted.tab in win.SvalPanel.nodes, "with its tab");
  Assert.strictEqual(SvalCritical.current(win), null, "and nothing is wrong");
});

/**
 * A launch with no copy that opens says that Sval cannot open the user's
 * Workspaces. Starting on a new one would show an empty Sval that never
 * saves, with nothing said.
 */
add_task(async function a_launch_with_no_copy_that_opens_says_so() {
  const { win } = await aLaunchWhoseOwnCopyIsDamaged({ secondCopy: false });
  await TestUtils.waitForCondition(
    () => SvalCritical.current(win),
    "the critical dialog says the copy does not open"
  );
  Assert.equal(
    SvalCritical.current(win).kind,
    "open",
    "as a copy that cannot be opened, at the first failed pass"
  );
  Assert.strictEqual(
    SvalWindowWorkspace.of(win).id,
    null,
    "and no workspace was created in its place"
  );
});

/** Spec §6 test 1. */
add_task(
  async function a_launch_with_the_shared_folder_missing_draws_everything() {
    const missing = tempPath("sval-missing");
    let planted = null;
    const profile = await freshProfile({
      shared: missing,
      publish: async fixture => {
        planted = await publishOwnCopy(fixture);
      },
    });
    const win = await profile.open();
    const panel = win.SvalPanel;
    Assert.equal(
      SvalWindowWorkspace.of(win).id,
      planted.ws,
      "the window shows the workspace from the profile copy"
    );
    Assert.ok(
      planted.tab in panel.nodes,
      "with its tab, which is what restore opens tabs from"
    );
    // The launch's background step can wait its turn behind a helper an
    // earlier task's folder still holds, then a step's allowance.
    await TestUtils.waitForCondition(
      () => panel.syncState.folderState === "unreachable",
      "the launch's background step finds the folder missing",
      100,
      450
    );
    Assert.strictEqual(
      panel._startRetryTimer,
      null,
      "and startup is not waiting for the folder"
    );
  }
);

/**
 * Spec §6 test 8, as messages spec §3 draws it: a folder that is not there
 * shows at once, and clears the moment it answers.
 */
add_task(async function a_missing_folder_shows_and_clears_when_back() {
  const profile = await freshProfile();
  const win = await profile.open();
  const panel = win.SvalPanel;
  const missing = tempPath("sval-missing");
  await within(
    panel.chooseSharedFolder(missing),
    45_000,
    "choosing a folder that is not there"
  );

  const { indicator, syncLabel } = panel._els;
  Assert.equal(
    panel.syncState.folderState,
    "unreachable",
    "the folder is away"
  );
  Assert.equal(
    panel.syncState.folderProblem,
    "gone",
    "because it is not there"
  );
  Assert.equal(
    indicator.dataset.state,
    "folder-missing",
    "a folder that is not there shows at once"
  );
  Assert.ok(syncLabel.textContent, "with a label");

  // The folder comes back as the chosen one, holding `sval/`.
  await IOUtils.makeDirectory(PathUtils.join(missing, "sval"));
  await TestUtils.waitForCondition(async () => {
    await within(SvalSharedFolder._whenIdle(), 45_000, "the helper's exit");
    return (await panel.syncWithFolder()) === "reached";
  }, "the folder answers again");
  Assert.equal(panel.syncState.folderState, "reached", "the panel knows");
  Assert.equal(indicator.dataset.severity, "synced", "and the moon is back");
  Assert.equal(syncLabel.textContent, "", "with no label");
});

/**
 * A window whose start failed has no workspace, and the session's tabs are
 * still open in it. New workspace gives it one, and its tabs stay: a tab
 * tagged for a node the unread copy holds is filed in the new workspace
 * under its own id, beside a page opened since. The tree this window
 * attaches to has never held the copy's nodes, so a node missing from it is
 * no sign that anyone closed the tab.
 */
add_task(async function new_workspace_after_a_failed_start_keeps_the_tabs() {
  const { SvalTabs } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTabs.sys.mjs"
  );
  const { win, planted, allow } = await aLaunchWhoseOwnCopyRefusesReads();
  const panel = win.SvalPanel;
  Assert.ok(!panel.observer, "the window has no observer yet");

  // As the session brings a tab back: open, and tagged with its node's id.
  const session = BrowserTestUtils.addTab(
    win.gBrowser,
    "https://example.com/offline"
  );
  SessionStore.setCustomTabValue(session, SvalTabs.NODE_ID_KEY, planted.tab);
  const since = BrowserTestUtils.addTab(win.gBrowser, "https://example.org/");
  await explained(
    within(
      BrowserTestUtils.browserLoaded(since.linkedBrowser),
      10_000,
      "the load of the page opened since"
    ),
    () => {
      const { currentURI, documentURI, browsingContext } = since.linkedBrowser;
      return {
        shown: currentURI?.spec,
        // An error page's address names the error.
        document: documentURI?.spec,
        loading: browsingContext?.webProgress?.isLoadingDocument,
        busy: since.hasAttribute("busy"),
        pending: since.hasAttribute("pending"),
        open: since.isConnected,
      };
    }
  );

  const made = panel.run("addWorkspace", null);
  let dialog;
  await TestUtils.waitForCondition(() => {
    dialog = win.gDialogBox.dialog;
    return dialog && !dialog._isClosing;
  }, "the New workspace dialog opens");
  await dialogShown(dialog, "the dialog's load");
  const doc = dialog._frame.contentDocument;
  await TestUtils.waitForCondition(
    () => doc.querySelector(".sval-nw-create"),
    "the dialog has drawn its button"
  );
  await typeInto(doc.querySelector(".sval-nw-name"), "Made");
  await clickOn(doc.querySelector(".sval-nw-create"), "Create");
  await within(made, 20_000, "the new workspace");
  await within(panel.observer.settled(), 10_000, "the window's observer");

  const workspace = SvalWindowWorkspace.of(win).id;
  Assert.ok(workspace, "the window shows the new workspace");
  Assert.ok(
    win.gBrowser.tabs.includes(session),
    "the tab the session had open is still open"
  );
  Assert.ok(
    win.gBrowser.tabs.includes(since),
    "and so is the page opened since"
  );
  Assert.equal(taggedId(session), planted.tab, "it keeps its node's id");
  const filed = (await panel.engine.tree()).nodes;
  Assert.equal(
    filed[planted.tab]?.placement.parent,
    workspace,
    "and is filed in the new workspace"
  );
  Assert.equal(
    filed[taggedId(since)]?.placement.parent,
    workspace,
    "beside the page opened since"
  );

  await allow();
  await TestUtils.waitForCondition(
    async () => (await panel.syncWithFolder()) !== null,
    "a pass that reads this device's copy"
  );
  await within(panel.observer.settled(), 10_000, "the window's observer");
  const read = (await panel.engine.tree()).nodes;
  Assert.ok(win.gBrowser.tabs.includes(session), "the tab stays open");
  Assert.equal(
    read[planted.tab]?.placement.parent,
    workspace,
    "and its node stays where the user has it open"
  );
  Assert.equal(
    read[planted.ws]?.kind,
    "workspace",
    "with the workspace the copy held back beside the new one"
  );
});
