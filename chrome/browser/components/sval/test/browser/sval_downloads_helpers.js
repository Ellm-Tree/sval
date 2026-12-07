/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the Downloads panel's browser tests share: a folder for the task's
 * downloads, a second window on a Workspace of its own, a page's download,
 * the panel and its rows, a download's record in history, and a restart's
 * effect on the list.
 */

const SvalDownloadWorkspaces = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDownloadWorkspaces.sys.mjs"
);

const DOWNLOAD_URL = ROOT + "sval_agent_download.sjs";

/**
 * Takes every download off the session's list, and every download's record
 * out of history.
 */
async function forgetEveryDownload() {
  const list = await Downloads.getList(Downloads.ALL);
  for (const download of await list.getAll()) {
    await download.finalize(true).catch(() => {});
    await list.remove(download);
  }
  await PlacesUtils.history.removeVisitsByFilter({
    transition: PlacesUtils.history.TRANSITIONS.DOWNLOAD,
  });
}

/**
 * Starts the task with no download anywhere, saves the task's downloads in
 * a folder of its own, and forgets every download the task made when it
 * ends.
 */
async function downloadsGoToATempFolder() {
  await forgetEveryDownload();
  const dir = await makeTempDir("sval-downloads");
  await SpecialPowers.pushPrefEnv({
    set: [
      ["browser.download.dir", dir],
      ["browser.download.folderList", 2],
    ],
  });
  atTaskEnd(async () => {
    await forgetEveryDownload();
    // The folder stays for scripts/test.sh to remove with the run's
    // temporary directory: on Windows another process, such as a virus
    // scanner, can still hold a file just downloaded, and the folder then
    // cannot be removed.
    await SpecialPowers.popPrefEnv();
  });
}

/**
 * A second window, which opens on a workspace of its own, as a user's does;
 * the workspace is named `name` and deleted when the task ends.
 *
 * @param {string} name
 * @returns {Promise<{win: Window, workspace: string}>}
 */
async function secondWindow(name) {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window's opening"
  );
  await within(win.SvalPanel.started, 20_000, "its panel starting");
  const workspace = SvalWindowWorkspace.of(win).id;
  Assert.notEqual(workspace, SvalWindowWorkspace.of(window).id);
  await SvalPanel.engine.mutate({
    kind: "rename",
    id: workspace,
    name,
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (SvalPanel.nodes[workspace]) {
      await removeWorkspace(workspace);
    }
  });
  await SvalPanel.refresh();
  await win.SvalPanel.refresh();
  return { win, workspace };
}

/**
 * A page in a new tab of `win` downloads `name`, and the download finishes.
 *
 * @param {Window} win
 * @param {string} name
 * @returns {Promise<object>} The download.
 */
async function pageDownloads(win, name) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, PAGE),
    10_000,
    "the page loading"
  );
  const list = await Downloads.getList(Downloads.ALL);
  const found = () =>
    list
      .getAll()
      .then(all =>
        all.find(d => PathUtils.filename(d.target.path ?? "") === name)
      );
  await SpecialPowers.spawn(
    tab.linkedBrowser,
    [`${DOWNLOAD_URL}?name=${name}`],
    url => {
      content.eval(`location.href = ${JSON.stringify(url)};`);
    }
  );
  let download;
  await TestUtils.waitForCondition(
    async () => (download = await found())?.succeeded,
    `${name} is downloaded`
  );
  return download;
}

/**
 * Opens `win`'s Downloads panel if it is not open already, and closes it
 * when the task ends.
 *
 * @param {Window} [win]
 */
async function openDownloads(win = window) {
  const panel = win.document.getElementById("downloadsPanel");
  atTaskEnd(async () => {
    if (!win.closed) {
      // A window keeps its view while it shows the same workspace.
      win.document
        .querySelector('#sval-downloads-views > [value="false"]')
        ?.click();
    }
    if (!win.closed && panel.state !== "closed") {
      const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
      win.DownloadsPanel.hidePanel();
      await within(hidden, 10_000, "the downloads panel closing");
    }
  });
  if (panel.state === "open") {
    return;
  }
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  win.DownloadsPanel.showPanel();
  await within(shown, 10_000, "the downloads panel opening");
}

/**
 * @param {Window} [win]
 * @returns {string[]} The file names `win`'s panel lists, top first.
 */
const listedNames = (win = window) =>
  [...win.DownloadsView.richListBox.itemChildren].map(row =>
    row.querySelector(".downloadTarget").getAttribute("value")
  );

/**
 * @param {string} name
 * @param {Window} [win]
 * @returns {Element} The row listing the file `name`.
 */
const rowOf = (name, win = window) =>
  [...win.DownloadsView.richListBox.itemChildren].find(
    row => row.querySelector(".downloadTarget").getAttribute("value") === name
  );

const segment = (all, win = window) =>
  win.document.querySelector(
    `#sval-downloads-views > sval-choice-option[value="${all}"]`
  );

const empty = (win = window) =>
  win.document.getElementById("sval-downloads-empty");

const clearButton = (win = window) =>
  win.document.getElementById("sval-downloads-clear");

/**
 * @param {string} url
 * @returns {Promise<{downloads: number, annotations: string[]}>} How many
 *   download visits history holds for `url`, and the names of the notes
 *   it keeps on the page.
 */
async function historyOf(url) {
  const page = await PlacesUtils.history.fetch(url, {
    includeVisits: true,
    includeAnnotations: true,
  });
  return {
    downloads: (page?.visits ?? []).filter(
      v => v.transition === PlacesUtils.history.TRANSITIONS.DOWNLOAD
    ).length,
    annotations: [...(page?.annotations?.keys() ?? [])],
  };
}

/**
 * Does to the finished `download` what quitting Sval and starting it again
 * does: the session's list keeps a download through a restart only while it
 * can go on (`DownloadIntegration.shouldPersistDownload`), so a finished one
 * leaves the list and history alone holds it.
 *
 * @param {object} download
 */
async function restart(download) {
  Assert.ok(
    !DownloadIntegration.shouldPersistDownload(download),
    "a restart keeps no session copy of a finished download"
  );
  const list = await Downloads.getList(Downloads.PUBLIC);
  await list.remove(download);
  await download.finalize();
}

/**
 * Checks that the finished `download` has its record in history, at the
 * address history keeps it under, and that after a restart the panel of
 * `win` still lists it, under All Workspaces when `all` is set.
 *
 * @param {object} download
 * @param {string} name The file's name.
 * @param {object} [options]
 * @param {Window} [options.win]
 * @param {boolean} [options.all]
 */
async function keptAfterRestart(download, name, { win = window, all } = {}) {
  const { DownloadHistory } = ChromeUtils.importESModule(
    "resource://gre/modules/DownloadHistory.sys.mjs"
  );
  const record = DownloadHistory.historyUrlOf(download);
  await TestUtils.waitForCondition(
    async () => (await historyOf(record)).downloads === 1,
    `${name} has its record in history`
  );
  await TestUtils.waitForCondition(
    async () =>
      (await historyOf(record)).annotations.includes("downloads/metaData"),
    `with what became of it`
  );
  await restart(download);
  await openDownloads(win);
  if (all) {
    await clickOn(segment(true, win), "All Workspaces");
  }
  await TestUtils.waitForCondition(
    () => rowOf(name, win),
    `${name} is listed after a restart`
  );
}
