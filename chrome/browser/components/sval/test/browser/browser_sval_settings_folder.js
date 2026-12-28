/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Sval's settings page and the sync folder's harder states (spec §10.8): the
 * storage section, a folder that goes missing, a folder the page watches
 * while open, and stopping. `browser_sval_settings.js` holds choosing a
 * folder, `browser_sval_settings_sval_folder.js` Sval's own folder in it,
 * `browser_sval_settings_sync_now.js` syncing from the page, and
 * `browser_sval_settings_sync_key.js` the sync key; the helpers they share are
 * in `head.js`.
 */

const { SvalSharedFolder } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs"
);
const { SvalTestDeny } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestDeny.sys.mjs"
);

/* import-globals-from ../../sval-panel.js */

const MockFilePicker = SpecialPowers.MockFilePicker;

add_setup(async function () {
  MockFilePicker.init();
  registerCleanupFunction(() => MockFilePicker.cleanup());
});

/**
 * Takes the shared folder's `sval/` from this user's reach and runs a pass,
 * which finds access to it denied. The footer offers another folder for a
 * denied one at once (`syncIndicator` in SvalPanelModel.sys.mjs), where a
 * folder that is gone waits three minutes first. Access comes back when the
 * task ends.
 */
async function aFolderDenied() {
  const sval = PathUtils.join(SvalPanel.sharedRootSetting(), "sval");
  atTaskEnd(() => SvalTestDeny.allow(sval));
  await SvalTestDeny.read(sval);
  await within(SvalSharedFolder._whenIdle(), 45_000, "the helper's exit");
  Assert.equal(
    await SvalPanel.syncWithFolder(),
    "unreachable",
    "a pass cannot read the folder"
  );
  Assert.equal(
    SvalPanel._els.indicator.dataset.state,
    "folder-denied",
    "and the footer says access to it is denied"
  );
}

/**
 * The footer's indicator opens Settings › Sync and devices, where the Sync
 * card says the same state and holds its fix.
 */
add_task(async function the_indicator_opens_the_sync_card() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  await panelOnAFolder("notice", { shared: true });
  // The panel brings an open settings tab forward instead of opening another,
  // so an earlier task's tab would answer the click and open nothing new.
  await SvalSettingsTestUtils.closeAll();
  await aFolderDenied();
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, url =>
    SvalSettingsTestUtils.isSettingsURL(url)
  );
  SvalPanel._els.indicator.click();
  const tab = await within(opened, 10_000, "the folder's tab");
  registerCleanupFunction(() => BrowserTestUtils.removeTab(tab));
  Assert.equal(
    tab.linkedBrowser.currentURI.spec,
    SvalSettingsTestUtils.address("sync"),
    "the page opens on Sync and devices"
  );
  await TestUtils.waitForCondition(
    () =>
      tab.linkedBrowser.contentDocument?.getElementById("sval-storage")?.dataset
        .state === "folder-denied",
    "with the Sync card in the footer's state"
  );
});

/**
 * A settings tab already open and selected on another category answers the
 * indicator's click: it shows Sync and devices, with the caret in the page.
 */
add_task(async function the_indicator_brings_an_open_page_to_the_sync_card() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  await panelOnAFolder("open-page", { shared: true });
  await SvalSettingsTestUtils.closeAll();
  const page = await SvalSettingsTestUtils.openAt("general");
  await aFolderDenied();
  const { indicator } = SvalPanel._els;
  indicator.focus();
  Assert.ok(!page.document.hasFocus(), "the caret is on the indicator");
  indicator.click();
  await TestUtils.waitForCondition(
    () => page.shownPane === "sync",
    "the page shows Sync and devices"
  );
  Assert.equal(gBrowser.selectedTab, page.tab, "in the tab already open");
  await TestUtils.waitForCondition(
    () => page.document.hasFocus(),
    "with the caret in the page"
  );
  Assert.equal(
    page.document.getElementById("sval-storage").dataset.state,
    "folder-denied",
    "and the Sync card in the footer's state"
  );
});

add_task(async function the_storage_section_follows_the_folder_while_open() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const device = await panelOnAFolder("follows");
  const shared = await device.folder("shared");
  await SvalPanel.chooseSharedFolder(shared);
  const ui = await openSvalSettings();
  Assert.equal(ui.state, "synced");
  Assert.ok(!ui.els.storageReuse, "nothing to recover while it answers");

  const away = `${shared}-away`;
  await IOUtils.move(shared, away);
  // The first background step after the folder went, as the poll runs one
  // once the interval is up.
  const { SHARED_INTERVAL_MS } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
  );
  const { SYNC_DOCUMENT } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTree.sys.mjs"
  );
  await SvalPanel.engine.sync(SYNC_DOCUMENT, Date.now() + SHARED_INTERVAL_MS, {
    shared: "background",
  });
  await TestUtils.waitForCondition(
    () => SvalPanel.syncState.unreachableSince !== null,
    "the step that found the folder missing"
  );
  Assert.equal(SvalPanel.syncState.folderCause, "missing");
  await TestUtils.waitForCondition(
    () => ui.state === "folder-missing",
    "a missing folder shows on the first step"
  );
  Assert.ok(!ui.els.storageReuse, "with no folder to set up again");
  Assert.equal(
    ui.command("syncNow"),
    ui.els.syncButtons.querySelector('[type="primary"]'),
    "Sync now looks for the folder again"
  );
  Assert.ok(
    BrowserTestUtils.isVisible(ui.els.storageChange),
    "and Change… chooses the folder in a new place"
  );
  Assert.ok(
    BrowserTestUtils.isHidden(ui.els.folderReveal),
    "with no Finder for a folder that isn't there"
  );

  await IOUtils.move(away, shared);
  await syncFromSettings(ui);
  Assert.equal(ui.state, "synced", "Sync now finds the folder back at once");
});

/**
 * A folder Sval may not open offers another, through the same three ways a
 * first choice offers.
 */
add_task(async function a_denied_folder_offers_another() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  await panelOnAFolder("readout-choose", { shared: true });
  await aFolderDenied();
  const shown = new Promise(resolve => {
    MockFilePicker.showCallback = () => {
      resolve();
      return MockFilePicker.returnCancel;
    };
  });
  try {
    const ui = await openSvalSettings();
    Assert.equal(
      ui.state,
      "folder-denied",
      "the page says what the footer does"
    );
    const choose = ui.command("changeLocation");
    Assert.ok(choose && !choose.disabled, "and offers another folder");
    choose.click();
    const dialog = ui.page.document.getElementById("sval-location-dialog");
    Assert.ok(dialog.open, "asking where to sync");
    dialog.querySelector('button[data-command="chooseLocal"]').click();
    await within(shown, 10_000, "the folder picker");
  } finally {
    MockFilePicker.showCallback = null;
  }
});

/** Stop using this folder keeps every workspace and offers a folder again. */
add_task(async function stop_syncing_keeps_the_workspaces() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const device = await panelOnAFolder("stop", { shared: true });
  const ui = await openSvalSettings();
  ui.page.SvalStorageSettings._drawSyncPage();
  Assert.ok(!ui.els.storageStop.hidden, "Stop using this folder is offered");

  const chosen = device.settings.sharedFolder;
  ui.els.storageStop.click();
  Assert.ok(await ui.view.confirmation("stop"), "Sval asks first");
  await ui.view.answer("cancel", "stop");
  Assert.equal(
    device.settings.sharedFolder,
    chosen,
    "and Cancel keeps syncing"
  );
  ui.els.storageStop.click();
  await ui.view.answer("ok", "stop");
  await TestUtils.waitForCondition(
    () => ui.els.storageStop.hidden,
    "the page redrew once syncing stopped"
  );
  Assert.equal(device.settings.sharedFolder, null, "the setting is none");
  Assert.equal(device.engine.sharedRoot, null, "the engine shares nowhere");
  Assert.equal(SvalPanel.syncState.folderState, "none");
  Assert.equal(ui.state, "no-folder", "the card says sync is off");
  Assert.ok(
    BrowserTestUtils.isVisible(ui.els.storageChoose),
    "and offers the ways to choose a folder"
  );
  for (const id of [device.workspace, device.tab]) {
    Assert.ok(id in (await nodes(device.engine)), `the task's ${id} is kept`);
  }
});

/**
 * A Sync now that finds Sval's files gone from the folder says so at once,
 * as the footer's indicator does: the person pressing it asked what the
 * folder says (messages spec §3).
 */
add_task(async function sync_now_answers_with_a_gone_folder() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const device = await panelOnAFolder("unavailable", { shared: true });
  const ui = await openSvalSettings();
  await syncFromSettings(ui);
  Assert.equal(ui.state, "synced");
  Assert.equal(ui.els.syncState.dataset.state, "synced");

  await keyCopyIn(
    device.settings.sharedFolder,
    "the step that reached the folder left the key"
  );
  await IOUtils.remove(PathUtils.join(device.settings.sharedFolder, "sval"), {
    recursive: true,
  });
  await syncFromSettings(ui);
  Assert.equal(SvalPanel.syncState.folderProblem, "gone", "the folder is gone");
  Assert.equal(ui.state, "folder-gone", "and the card says so at once");
  Assert.equal(
    SvalPanel.syncIndicator().state,
    "folder-gone",
    "as the footer does"
  );
  Assert.equal(ui.els.storageStatus.textContent, "", "with no line of its own");
});

/**
 * The sentence about a folder Sval could not reach goes when the folder
 * answers, without the page being reloaded.
 */
add_task(
  async function the_unreachable_sentence_clears_when_the_folder_answers() {
    await within(SvalPanel.started, 40_000, "the panel's startup");
    const device = await panelOnAFolder("clears");
    const later = tempPath("sval-later");
    const ui = await openSvalSettings();

    MockFilePicker.useDirectory(later);
    ui.els.storageChoose.click();
    await TestUtils.waitForCondition(
      () =>
        ui.els.storageStatus.hasAttribute("data-unreachable") &&
        ui.els.storageStatus.textContent,
      "the page says the folder cannot be reached yet"
    );

    // An empty directory where the folder was is what a share that is not
    // mounted looks like, so it stays unavailable until the user says it is
    // the folder.
    await IOUtils.makeDirectory(later);
    await SvalSharedFolder._whenIdle();
    Assert.equal(await SvalPanel.syncWithFolder(), "unreachable");
    Assert.deepEqual(await IOUtils.getChildren(later), [], "nothing written");
    outageRepeats();
    await TestUtils.waitForCondition(
      () => ui.els.storageReuse,
      "Set up this folder again is offered once the footer says so too"
    );
    Assert.equal(
      ui.els.storageStatus.textContent,
      "",
      "in place of the sentence the state replaced"
    );
    ui.els.storageReuse.click();
    await TestUtils.waitForCondition(
      () => ui.state === "synced",
      "the open page shows the folder syncing once it answered"
    );
    Assert.equal(SvalPanel.syncState.folderState, "reached");
    Assert.equal(ui.els.folderPath.textContent, later);
    Assert.equal(ui.els.storageStatus.textContent, "", "with nothing to add");

    const reuse = await device.folder("reuse-clears");
    await SvalPanel.chooseSharedFolder(reuse);
    await keyCopyIn(reuse, "the step that reached the folder left the key");
    await IOUtils.remove(PathUtils.join(reuse, "sval"), { recursive: true });
    await SvalPanel.syncWithFolder();
    outageRepeats();
    await TestUtils.waitForCondition(
      () => ui.els.storageReuse,
      "the gone folder offers to be set up again"
    );
    await IOUtils.remove(reuse, { recursive: true });
    ui.els.storageReuse.click();
    await TestUtils.waitForCondition(
      () =>
        ui.els.storageStatus.hasAttribute("data-unreachable") &&
        ui.els.storageStatus.textContent,
      "Use this folder again says the folder is still away"
    );
    // The folder comes back as the chosen one, holding `sval/`.
    await IOUtils.makeDirectory(PathUtils.join(reuse, "sval"));
    await TestUtils.waitForCondition(
      async () => (await SvalPanel.syncWithFolder()) === "reached",
      "the folder answers once it is back"
    );
    await TestUtils.waitForCondition(
      () => ui.els.storageStatus.textContent === "",
      "and that sentence is withdrawn too"
    );
  }
);

/**
 * Restore data from before the upgrade… shows while the profile keeps
 * this device's copy from before the move to Loro, and its one dialog asks
 * before anything changes. The copy is planted beside the profile's own
 * `.loro` file of a document; no build of this engine writes the old
 * format, so the profile has none of its own.
 */
add_task(
  async function the_restore_from_before_the_update_shows_while_a_copy_is_kept() {
    await within(SvalPanel.started, 40_000, "the panel's startup");
    const { engine } = SvalPanel;
    let ui = await openSvalSettings();
    const card = () => ui.page.document.getElementById("sval-before-update");
    await within(
      ui.page.SvalStorageSettings._readBeforeUpdate(),
      10_000,
      "the page asking for the copy"
    );
    Assert.ok(card().hidden, "with nothing from before the update, no restore");
    await ui.view.close();

    const ws = PathUtils.join(engine.root, "sval", "ws");
    let planted = null;
    for (const dir of await IOUtils.getChildren(ws)) {
      const loro = (await IOUtils.getChildren(dir)).find(path =>
        path.endsWith(".loro")
      );
      if (loro) {
        planted = loro.replace(/\.loro$/, ".premigration");
        break;
      }
    }
    Assert.ok(planted, "the profile holds a document that moved to Loro");
    await IOUtils.write(planted, new Uint8Array([1]));
    atTaskEnd(() => IOUtils.remove(planted, { ignoreAbsent: true }));

    ui = await openSvalSettings();
    await TestUtils.waitForCondition(
      () => !card().hidden,
      "the restore shows once the copy is kept"
    );
    const button = ui.page.document.getElementById(
      "sval-before-update-restore"
    );
    // In a small window the card sits below the fold.
    button.scrollIntoView({ block: "center" });
    await clickOn(button, "Restore data from before the upgrade…");
    Assert.ok(
      await ui.view.confirmation("restore-before-update"),
      "one dialog asks first"
    );
    await ui.view.answer("cancel", "restore-before-update");
    const loro = planted.replace(/\.premigration$/, ".loro");
    Assert.ok(await IOUtils.exists(planted), "Cancel keeps the copy");
    Assert.ok(await IOUtils.exists(loro), "and the document where it moved");

    // A restart something refuses, as a download in progress may: the
    // restore never begins, and passes run on.
    const { SYNC_DOCUMENT } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalTree.sys.mjs"
    );
    let asked = 0;
    const veto = subject => {
      asked++;
      subject.QueryInterface(Ci.nsISupportsPRBool).data = true;
    };
    Services.obs.addObserver(veto, "quit-application-requested");
    atTaskEnd(() =>
      Services.obs.removeObserver(veto, "quit-application-requested")
    );
    button.scrollIntoView({ block: "center" });
    await clickOn(button, "Restore data from before the upgrade…");
    await ui.view.answer("ok", "restore-before-update");
    const refused = await svalDialogAsking(
      window,
      "restore-before-update-not-restarted"
    );
    Assert.equal(asked, 1, "the restart was asked for first");
    Assert.ok(await IOUtils.exists(loro), "the document stays where it moved");
    Assert.ok(await IOUtils.exists(planted), "with its copy kept");
    await clickOn(refused.ok, "OK");
    await svalDialogClosed(window, refused, "the dialog closing");
    Assert.notEqual(
      await engine.sync(SYNC_DOCUMENT, Date.now(), { shared: "skip" }),
      null,
      "passes run on"
    );
    await ui.view.close();
  }
);

/**
 * The profile's own `.loro` file of a document, with a copy from before
 * the update planted beside it, so Settings offers the restore. The copy
 * goes when the task ends.
 *
 * @param {object} engine The profile's engine.
 * @returns {Promise<{planted: string, loro: string}>}
 */
async function copyFromBeforeUpdate(engine) {
  const ws = PathUtils.join(engine.root, "sval", "ws");
  for (const dir of await IOUtils.getChildren(ws)) {
    const loro = (await IOUtils.getChildren(dir)).find(path =>
      path.endsWith(".loro")
    );
    if (loro) {
      const planted = loro.replace(/\.loro$/, ".premigration");
      await IOUtils.write(planted, new Uint8Array([1]));
      atTaskEnd(() => IOUtils.remove(planted, { ignoreAbsent: true }));
      return { planted, loro };
    }
  }
  throw new Error("the profile holds no document that moved to Loro");
}

/**
 * A page whose user chooses to stay on it refuses the restart, as
 * `nsAppStartup::Quit` asks every window's `CanClose`: the restore is
 * never asked for, and no file changes.
 */
add_task(async function a_page_that_asks_to_stay_refuses_the_restart() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const { engine } = SvalPanel;
  const { RESTORE_REQUESTED_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
  );
  const { PromptTestUtils } = ChromeUtils.importESModule(
    "resource://testing-common/PromptTestUtils.sys.mjs"
  );
  await SpecialPowers.pushPrefEnv({
    set: [["dom.require_user_interaction_for_beforeunload", false]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const { planted, loro } = await copyFromBeforeUpdate(engine);
  const before = await IOUtils.read(loro);

  const dir = getChromeDir(getResolvedURI(gTestPath));
  dir.append("sval_prompts_page.html");
  dir.normalize();
  const page = await openPage(Services.io.newFileURI(dir).spec);
  const browser = page.linkedBrowser;
  await SpecialPowers.spawn(browser, [], () => {
    content.document.getElementById("leave").checked = true;
  });
  atTaskEnd(() =>
    SpecialPowers.spawn(browser, [], () => {
      content.document.getElementById("leave").checked = false;
    })
  );

  const ui = await openSvalSettings();
  const card = ui.page.document.getElementById("sval-before-update");
  await TestUtils.waitForCondition(
    () => !card.hidden,
    "the restore shows once the copy is kept"
  );
  // The user stays on the page when it asks.
  const asked = PromptTestUtils.waitForPrompt(browser, {
    modalType: Services.prompt.MODAL_TYPE_CONTENT,
    promptType: "confirmEx",
  }).then(async dialog => {
    const doc = dialog.ui.button0.ownerDocument;
    await clickOn(doc.querySelector("dialog").getButton("cancel"), "Stay");
  });
  const restore = ui.page.document.getElementById("sval-before-update-restore");
  restore.scrollIntoView({ block: "center" });
  await clickOn(restore, "Restore data from before the upgrade…");
  await ui.view.answer("ok", "restore-before-update");
  await within(asked, 20_000, "the page asking to stay");
  const refused = await svalDialogAsking(
    window,
    "restore-before-update-not-restarted"
  );
  Assert.ok(
    !Services.prefs.prefHasUserValue(RESTORE_REQUESTED_PREF),
    "no restore was asked for"
  );
  Assert.ok(await IOUtils.exists(planted), "the copy is kept");
  Assert.ok(
    (await IOUtils.read(loro)).every((byte, at) => byte === before[at]),
    "and the document's file is as it was"
  );
  await clickOn(refused.ok, "OK");
  await svalDialogClosed(window, refused, "the dialog closing");
  await ui.view.close();
});

/**
 * A restore that failed at this start is said once, in the first window
 * drawn.
 */
add_task(async function the_start_says_when_the_restore_failed() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const { RESTORE_FAILED_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
  );
  Services.prefs.setBoolPref(RESTORE_FAILED_PREF, true);
  atTaskEnd(() => Services.prefs.clearUserPref(RESTORE_FAILED_PREF));
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window's opening"
  );
  expectWorkspaceTabs(win);
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  const told = await svalDialogAsking(win, "restore-before-update-failed");
  Assert.ok(!Services.prefs.prefHasUserValue(RESTORE_FAILED_PREF), "said once");
  await clickOn(told.ok, "OK");
  await svalDialogClosed(win, told, "the dialog closing");
});

add_task(async function a_first_sync_that_runs_out_of_time_goes_on() {
  const causes = ["timeout", "timeout", null];
  const since = Date.now();
  let cause;
  const panel = {
    _modules: SvalPanel._modules,
    sharedRootSetting: () => "onedrive:/Sval",
    syncWithFolder: async () => {
      cause = causes.shift();
      return cause ? "unreachable" : "reached";
    },
    indicatorState: () => ({
      folder: cause
        ? { problem: "offline", cause, since, asked: true }
        : { problem: null },
      lastSynced: cause ? null : since,
      now: since + 1,
    }),
  };
  Assert.equal(
    await SvalPanel._firstSyncWithFolder.call(panel),
    "reached",
    "choosing a folder waits for the step that finishes"
  );
  Assert.equal(causes.length, 0, "through each that ran out of time");

  causes.push("io-error", null);
  Assert.equal(
    await SvalPanel._firstSyncWithFolder.call(panel),
    "unreachable",
    "a folder that fails is not waited for"
  );
});
