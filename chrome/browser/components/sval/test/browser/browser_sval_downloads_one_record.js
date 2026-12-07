/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * A finished download has one record, its visit in history, and the
 * Downloads panel lists that record: it lists the download after a restart,
 * in the Workspace it came from, and removing it from the panel deletes the
 * record. The panel is the one list of downloads: Tools › Downloads opens
 * it, and Firefox's page of downloads is gone.
 */

const { DownloadHistory } = ChromeUtils.importESModule(
  "resource://gre/modules/DownloadHistory.sys.mjs"
);

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

add_task(async function a_finished_download_is_listed_after_a_restart() {
  await downloadsGoToATempFolder();
  const download = await pageDownloads(window, "kept.txt");
  Assert.equal(
    (await historyOf(download.source.url)).downloads,
    1,
    "history holds the download"
  );
  await restart(download);
  await openDownloads();
  await TestUtils.waitForCondition(
    () => rowOf("kept.txt"),
    "the panel lists it after the restart"
  );
  Assert.deepEqual(listedNames(), ["kept.txt"], "once");
});

add_task(async function a_rows_remove_button_deletes_the_download() {
  await downloadsGoToATempFolder();
  const first = await pageDownloads(window, "first.txt");
  const second = await pageDownloads(window, "second.txt");
  await restart(second);
  await openDownloads();
  await TestUtils.waitForCondition(
    () => listedNames().length === 2,
    "the panel lists both"
  );
  for (const [name, download] of [
    ["first.txt", first],
    ["second.txt", second],
  ]) {
    await clickOn(
      rowOf(name).querySelector(".sval-downloads-remove"),
      `${name}'s remove button`
    );
    await TestUtils.waitForCondition(
      () => !rowOf(name),
      `${name} leaves the panel`
    );
    await TestUtils.waitForCondition(
      async () => !(await historyOf(download.source.url)).downloads,
      `${name} leaves history`
    );
    Assert.deepEqual(
      (await historyOf(download.source.url)).annotations,
      [],
      "with where it was saved"
    );
  }
  await TestUtils.waitForCondition(() => !empty().hidden, "the panel is empty");
});

add_task(async function clear_list_deletes_every_listed_download() {
  await downloadsGoToATempFolder();
  const here = await pageDownloads(window, "here.txt");
  const earlier = await pageDownloads(window, "earlier.txt");
  const { win } = await secondWindow("Research");
  const there = await pageDownloads(win, "there.txt");
  await openDownloads();
  await TestUtils.waitForCondition(
    () => listedNames().length === 2,
    "the panel lists this Workspace's downloads"
  );
  await clickOn(clearButton(), "Clear list");
  await TestUtils.waitForCondition(
    () => !empty().hidden,
    "this Workspace's list is empty"
  );
  for (const download of [here, earlier]) {
    await TestUtils.waitForCondition(
      async () => !(await historyOf(download.source.url)).downloads,
      "a cleared download leaves history"
    );
  }
  Assert.equal(
    (await historyOf(there.source.url)).downloads,
    1,
    "another Workspace's download stays"
  );
});

add_task(async function an_isolated_workspaces_download_stays_in_it() {
  await downloadsGoToATempFolder();
  const { win, workspace } = await secondWindow("Research");
  const download = await pageDownloads(win, "secret.txt");
  await restart(download);
  await openDownloads();
  await TestUtils.waitForCondition(
    () => !empty().hidden,
    "This Workspace has none of it"
  );
  Assert.ok(!rowOf("secret.txt"), "not listed in another Workspace");
  await clickOn(segment(true), "All Workspaces");
  await TestUtils.waitForCondition(
    () => rowOf("secret.txt"),
    "All Workspaces lists it"
  );
  Assert.equal(
    rowOf("secret.txt").querySelector(".sval-downloads-from-name").textContent,
    "Research",
    "from the Workspace it came from"
  );
  await openDownloads(win);
  await TestUtils.waitForCondition(
    () => rowOf("secret.txt", win),
    "its own Workspace lists it"
  );
  Assert.equal(SvalWindowWorkspace.of(win).id, workspace);
});

/**
 * A download history recorded with no Workspace, as it recorded every
 * download before it kept one, is listed under All Workspaces alone, and
 * Clear list there deletes it.
 */
add_task(async function a_download_with_no_workspace_is_listed_under_all() {
  await downloadsGoToATempFolder();
  const url = `${DOWNLOAD_URL}?name=old.txt`;
  const target = PathUtils.join(await makeTempDir("sval-downloads"), "old.txt");
  await IOUtils.writeUTF8(target, "old");
  const download = await Downloads.createDownload({
    source: url,
    target,
    succeeded: true,
  });
  download.startTime = new Date();
  await DownloadHistory.addDownloadToHistory(download);
  await DownloadHistory.updateMetaData(download);
  Assert.equal(SvalDownloadWorkspaces.workspaceOfDownload(download), null);
  await openDownloads();
  await TestUtils.waitForCondition(
    () => !empty().hidden,
    "This Workspace lists none of it"
  );
  await clickOn(segment(true), "All Workspaces");
  await TestUtils.waitForCondition(
    () => rowOf("old.txt"),
    "All Workspaces lists it"
  );
  await clickOn(clearButton(), "Clear list");
  await TestUtils.waitForCondition(
    async () => !(await historyOf(url)).downloads,
    "Clear list deletes it from history"
  );
  await TestUtils.waitForCondition(() => !rowOf("old.txt"), "and the panel");
});

add_task(async function a_private_download_never_reaches_history() {
  await downloadsGoToATempFolder();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window's opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  const download = await pageDownloads(win, "private.txt");
  Assert.ok(download.source.isPrivate);
  Assert.equal(
    (await historyOf(download.source.url)).downloads,
    0,
    "no record in history"
  );
  await openDownloads(win);
  await TestUtils.waitForCondition(
    () => rowOf("private.txt", win),
    "the private window lists it"
  );
});

add_task(async function tools_downloads_opens_the_panel() {
  const panel = document.getElementById("downloadsPanel");
  const before = gBrowser.tabs.length;
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  document.getElementById("Tools:Downloads").doCommand();
  await within(shown, 10_000, "the Downloads panel opening");
  Assert.equal(gBrowser.tabs.length, before, "and no tab");
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  DownloadsPanel.hidePanel();
  await within(hidden, 10_000, "the Downloads panel closing");
});

add_task(async function firefoxs_downloads_page_is_gone() {
  Assert.throws(
    () =>
      NetUtil.newChannel({
        uri: "about:downloads",
        loadUsingSystemPrincipal: true,
      }).open(),
    /NS_ERROR/,
    "about:downloads loads nothing"
  );
});
