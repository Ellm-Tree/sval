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

const { DownloadIntegration } = ChromeUtils.importESModule(
  "resource://gre/modules/DownloadIntegration.sys.mjs"
);

const DOWNLOAD_URL = ROOT + "sval_agent_download.sjs";
const HELD_URL = ROOT + "sval_download_held.sjs";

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
  // A person's click, as a person downloads: a download a page starts on
  // its own is asked about after its site's first (`SvalAutoDownloads`).
  await SpecialPowers.spawn(
    tab.linkedBrowser,
    [`${DOWNLOAD_URL}?name=${name}`],
    url => {
      SpecialPowers.wrap(content.document).notifyUserGestureActivation();
      const link = content.document.createElement("a");
      link.href = url;
      content.document.body.append(link);
      link.click();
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
 * @param {Window} [win]
 * @returns {?Element} `win`'s Downloads panel, once it has opened once.
 */
const downloadsPopup = (win = window) =>
  win.document.getElementById(DOWNLOADS_PANEL_ID);

/**
 * Opens `win`'s Downloads panel as the downloads button does, if it is not
 * open already, waits until its rows take a press, and closes it when the
 * task ends.
 *
 * @param {Window} [win]
 * @param {object} [options] `SvalDownloadsPanel.open`'s.
 */
async function openDownloads(win = window, options = { manual: true }) {
  atTaskEnd(async () => {
    if (!win.closed) {
      // A window keeps its view while it shows the same workspace.
      SvalDownloadWorkspaces.listAll(win, false);
    }
    await closeDownloadsPanel(win);
  });
  if (downloadsPopup(win)?.state !== "open") {
    const shown = downloadsPanelEvent(win);
    win.SvalDownloadsPanel.open(win, options);
    await within(shown, 10_000, "the downloads panel opening");
  }
  if (options.manual) {
    // A download that opened the panel first holds its rows, which drop a
    // press meanwhile (`SvalDownloadsPanel`, hold).
    const list = win.document.getElementById("sval-downloads-list");
    await TestUtils.waitForCondition(
      () => !list.hasAttribute("data-held"),
      "the rows taking presses"
    );
  }
}

/**
 * @param {Window} [win]
 * @returns {Element[]} The rows `win`'s panel lists, top first.
 */
const downloadRows = (win = window) => [
  ...(win.document.getElementById("sval-downloads-list")?.children ?? []),
];

/**
 * @param {Window} [win]
 * @returns {string[]} The file names `win`'s panel lists, top first.
 */
const listedNames = (win = window) =>
  downloadRows(win).map(
    row => row.querySelector(".sval-download-name").textContent
  );

/**
 * @param {string} name
 * @param {Window} [win]
 * @returns {Element} The row listing the file `name`.
 */
const rowOf = (name, win = window) =>
  downloadRows(win).find(
    row => row.querySelector(".sval-download-name").textContent === name
  );

/**
 * @param {string} name
 * @param {Window} [win]
 * @returns {Promise<string>} What a reader hears of the row listing `name`
 *   after its name.
 */
async function descriptionOf(name, win = window) {
  const main = rowOf(name, win).querySelector(".sval-download-main");
  return (await accessibleOf(main)).description;
}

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

/**
 * Starts a download of `name` that stops halfway until `release` is called,
 * from a server that lets it go on after a pause.
 *
 * @param {string} name
 * @returns {Promise<{download: object, release: Function}>}
 */
async function heldDownload(name) {
  const key = `${name}-${Date.now()}`;
  const dir = Services.prefs.getStringPref("browser.download.dir");
  const path = PathUtils.join(dir, name);
  const download = await Downloads.createDownload({
    source: `${HELD_URL}?hold=${key}&name=${name}`,
    target: { path, partFilePath: `${path}.part` },
  });
  download.tryToKeepPartialData = true;
  const list = await Downloads.getList(Downloads.PUBLIC);
  await list.add(download);
  download.start().catch(() => {});
  const release = () => fetch(`${HELD_URL}?release=${key}`);
  atTaskEnd(release);
  await TestUtils.waitForCondition(
    () => download.currentBytes > 0,
    `${name} is under way`
  );
  return { download, release };
}
