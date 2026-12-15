/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */
/* globals browser */

/**
 * A download's visit is the Downloads list's record of the download, and no
 * page of history: History lists none in either view, under any grouping or
 * search, the History menu's recent pages hold none, and the Launcher offers
 * none. The Downloads list still lists the download.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  DownloadHistory: "resource://gre/modules/DownloadHistory.sys.mjs",
});
const { PANEL_URL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);
const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);

const PAGE_VISITED = "https://example.com/history-without-downloads";
const DOWNLOADED = "https://download-only.example/secretfile.zip";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await hideHistory();
    await PlacesUtils.history.clear();
    Services.xulStore.removeDocument(PANEL_URL);
  });
});

/**
 * A page visited, and a download history records as Sval records one, in
 * the Workspace this window shows, both today.
 */
async function aPageAndADownload() {
  await visit([{ uri: PAGE_VISITED, title: "secretfile page" }]);
  const download = await Downloads.createDownload({
    source: DOWNLOADED,
    target: PathUtils.join(
      await makeTempDir("sval-downloads"),
      "secretfile.zip"
    ),
    succeeded: true,
  });
  download.startTime = new Date();
  download._unknownProperties = {
    svalWorkspace: SvalWindowWorkspace.of(window).id,
  };
  await DownloadHistory.addDownloadToHistory(download);
  await DownloadHistory.updateMetaData(download);
  atTaskEnd(() => Services.xulStore.removeDocument(PANEL_URL));
}

/**
 * @param {Element} panel
 * @returns {string[]} The keys of every row the panel lists, folders and
 *   pages, open or not.
 */
const keys = panel => panel.rows.map(row => row.key);

/**
 * Chooses `id` from the panel's Group By menu.
 *
 * @param {Element} panel
 * @param {string} id
 */
async function groupBy(panel, id) {
  const button = panel.querySelector("#sval-history-group-by");
  const menu = await popupOpened(panel, "sval-history-group-by-menu", () =>
    clickIn(button)
  );
  await chooseMenuItem(
    menu.querySelector(`[data-sval-menu-id="${id}"]`),
    menu,
    id
  );
}

add_task(async function history_lists_no_download() {
  await aPageAndADownload();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  for (const scope of ["here", "all"]) {
    await clickIn(
      panel.querySelector(
        `#sval-history-scope > sval-choice-option[value="${scope}"]`
      )
    );
    for (const [id, grouping, shows] of [
      ["group-none", "none", `p:${PAGE_VISITED}`],
      ["group-date", "date", `p:${PAGE_VISITED}`],
      ["group-site", "site", "s:example.com"],
      ["group-dateSite", "dateSite", "s:example.com"],
    ]) {
      await groupBy(panel, id);
      await TestUtils.waitForCondition(
        () =>
          panel.scope === scope &&
          panel.groupBy === grouping &&
          keys(panel).some(key => key.endsWith(shows)),
        `the page listed, in ${scope} by ${grouping}`
      );
      Assert.ok(
        !keys(panel).some(key => key.includes("download-only.example")),
        `no download in ${scope} by ${grouping}`
      );
    }
    await typeInto(panel.searchField, "secretfile");
    await TestUtils.waitForCondition(
      () =>
        panel.term === "secretfile" &&
        keys(panel).some(key => key.endsWith(`p:${PAGE_VISITED}`)),
      `a search in ${scope} finds the page`
    );
    Assert.ok(
      !keys(panel).some(key => key.includes("download-only.example")),
      `and no download in ${scope}`
    );
    panel.searchField.focus();
    await keyOn(panel.searchField, "KEY_Escape", "the search field");
    await TestUtils.waitForCondition(() => panel.term === "", "cleared");
  }
});

add_task(async function the_history_menus_recent_pages_hold_no_download() {
  await aPageAndADownload();
  const popup = document.getElementById("historyMenuPopup");
  popup.dispatchEvent(new Event("popupshowing"));
  Assert.deepEqual(
    [...popup.querySelectorAll(":scope > [data-page]")].map(el =>
      el.getAttribute("data-page")
    ),
    [PAGE_VISITED],
    "the page, and no download"
  );
});

/** Places' quick query of recent pages, which no Workspace narrows. */
add_task(async function the_quick_recent_pages_query_holds_no_download() {
  await aPageAndADownload();
  const query = {};
  const options = {};
  PlacesUtils.history.queryStringToQuery(
    "place:sort=4&maxResults=15",
    query,
    options
  );
  const root = PlacesUtils.history.executeQuery(
    query.value,
    options.value
  ).root;
  root.containerOpen = true;
  const uris = [];
  for (let i = 0; i < root.childCount; i++) {
    uris.push(root.getChild(i).uri);
  }
  root.containerOpen = false;
  Assert.deepEqual(uris, [PAGE_VISITED], "the page, and no download");
});

add_task(async function the_launcher_offers_no_download() {
  await aPageAndADownload();
  await within(
    SvalLauncherTestUtils.search(window, "secretfile"),
    10_000,
    "the Launcher's rows"
  );
  const rows = await SvalLauncherTestUtils.rows(window);
  Assert.ok(
    !rows.some(row => row.url?.includes("download-only.example")),
    "no row for the download"
  );
  await keyOn(gURLBar.inputField, "KEY_Escape", "the Launcher");
});

add_task(async function the_downloads_list_keeps_the_download() {
  await aPageAndADownload();
  const list = await DownloadHistory.getList();
  await TestUtils.waitForCondition(
    async () =>
      (await list.getAll()).some(
        download => download.source.url === DOWNLOADED
      ),
    "history's list of downloads holds it"
  );
});

/**
 * An extension's history.search finds the visited page and leaves out the
 * download, and its history.getVisits lists the page's visit and none of
 * the download's.
 */
add_task(async function an_extensions_history_search_holds_no_download() {
  await aPageAndADownload();
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { permissions: ["history"] },
    background() {
      browser.test.onMessage.addListener(async (question, url) => {
        if (question === "search") {
          const items = await browser.history.search({
            text: "",
            startTime: 0,
          });
          browser.test.sendMessage(
            "search",
            items.map(item => item.url)
          );
        } else {
          const visits = await browser.history.getVisits({ url });
          browser.test.sendMessage("visits", visits.length);
        }
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));

  extension.sendMessage("search");
  const urls = await within(
    extension.awaitMessage("search"),
    10_000,
    "the search's answer"
  );
  Assert.ok(urls.includes(PAGE_VISITED), "the visited page is found");
  Assert.ok(!urls.includes(DOWNLOADED), "the download is not");
  extension.sendMessage("visits", PAGE_VISITED);
  Assert.equal(
    await within(extension.awaitMessage("visits"), 10_000, "the visits"),
    1,
    "the page's visit is listed"
  );
  extension.sendMessage("visits", DOWNLOADED);
  Assert.equal(
    await within(extension.awaitMessage("visits"), 10_000, "the visits"),
    0,
    "and the download's visit is not"
  );
});
