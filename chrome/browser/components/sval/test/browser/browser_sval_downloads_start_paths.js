/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * Every finished download outside a private window has its record in
 * history and is listed after a restart, however it started: a link, PDF.js's
 * Save, a page's file made in the page (a blob: address), Save Page As, an
 * extension's `downloads.download` and an agent's download.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

const PDF = ROOT + "sval_agent_doc.pdf";
const FRAME_PAGE = PAGE.replace("://example.com/", "://example.org/");

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Answers every save-as picker of the task with `name` in a folder of its
 * own.
 *
 * @returns {Promise<{pickers: () => number}>}
 */
async function pickerSaves() {
  const dir = await makeTempDir("sval-downloads-picked");
  const MockFilePicker = SpecialPowers.MockFilePicker;
  MockFilePicker.init(window.browsingContext);
  let pickers = 0;
  MockFilePicker.showCallback = picker => {
    pickers++;
    const file = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
    file.initWithPath(PathUtils.join(dir, picker.defaultString));
    MockFilePicker.setFiles([file]);
    // `kSaveAsType_URL` in contentAreaUtils.js: the page's HTML alone.
    MockFilePicker.filterIndex = 1;
  };
  MockFilePicker.returnValue = MockFilePicker.returnOK;
  atTaskEnd(() => MockFilePicker.cleanup());
  return { pickers: () => pickers };
}

/**
 * @param {(download: object) => boolean} test
 * @returns {Promise<object>} The first download on the session's list that
 *   passes `test`, once it has finished.
 */
async function finished(test) {
  const list = await Downloads.getList(Downloads.ALL);
  let download;
  let seen = [];
  await explained(
    TestUtils.waitForCondition(
      async () => {
        const all = await list.getAll();
        seen = all.map(d => ({
          file: PathUtils.filename(d.target.path ?? ""),
          scheme: d.source.url.split(":")[0],
          originalUrl: d.source.originalUrl,
          succeeded: d.succeeded,
          error: d.error?.message ?? null,
        }));
        download = all.find(test);
        return download?.succeeded;
      },
      "the download finishing",
      100,
      150
    ),
    () => ({ seen })
  );
  return download;
}

const named = name => download =>
  PathUtils.filename(download.target.path ?? "") === name;

add_task(async function a_link_download_is_kept() {
  await downloadsGoToATempFolder();
  const download = await pageDownloads(window, "link.txt");
  await keptAfterRestart(download, "link.txt");
});

add_task(async function a_pdf_viewer_save_is_kept() {
  await downloadsGoToATempFolder();
  await pickerSaves();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PDF),
    10_000,
    "the PDF opening"
  );
  const browser = tab.linkedBrowser;
  await TestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(browser, [], () =>
        Boolean(content.wrappedJSObject.PDFViewerApplication?.pdfDocument)
      ),
    "PDF.js shows the PDF"
  );
  await SpecialPowers.spawn(browser, [], () => {
    content.document.querySelector("#downloadButton").click();
  });
  const download = await finished(d => d.source.originalUrl === PDF);
  Assert.ok(
    download.source.url.startsWith("blob:"),
    "PDF.js saves from a blob: address"
  );
  Assert.ok(
    !PlacesUtils.history.canAddURI(Services.io.newURI(download.source.url)),
    "which history cannot keep"
  );
  await keptAfterRestart(download, PathUtils.filename(download.target.path));
});

/**
 * The user clicks a link to a file the page in `tab` made. A click, since
 * Sval asks about the later downloads a site starts on its own.
 *
 * @param {Element} tab
 * @param {string} name
 */
async function clicksAMadeFile(tab, name) {
  await SpecialPowers.spawn(tab.linkedBrowser, [name], fileName => {
    SpecialPowers.wrap(content.document).notifyUserGestureActivation();
    const a = content.document.createElement("a");
    a.href = content.URL.createObjectURL(
      new content.Blob(["made here"], { type: "text/plain" })
    );
    a.download = fileName;
    content.document.body.append(a);
    a.click();
  });
}

add_task(async function a_file_a_page_makes_is_kept() {
  await downloadsGoToATempFolder();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE),
    10_000,
    "the page loading"
  );
  await clicksAMadeFile(tab, "made.txt");
  const download = await finished(named("made.txt"));
  Assert.ok(download.source.url.startsWith("blob:"), "from a blob: address");
  Assert.ok(
    !PlacesUtils.history.canAddURI(Services.io.newURI(download.source.url)),
    "which history cannot keep"
  );
  await keptAfterRestart(download, "made.txt");
});

/**
 * Has a page of the test site download the file `name` that `start` makes
 * in it, restarts, and checks that Forget About This Site deletes the
 * download, with its record in history, by `site`.
 *
 * @param {string} name
 * @param {(tab: Element, name: string) => Promise} start
 * @param {string} [site] The page's site by default.
 */
async function forgottenAfterRestart(
  name,
  start,
  site = new URL(PAGE).hostname
) {
  await downloadsGoToATempFolder();
  const { SvalForgetSite } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs"
  );
  const { DownloadHistory } = ChromeUtils.importESModule(
    "resource://gre/modules/DownloadHistory.sys.mjs"
  );
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE),
    10_000,
    "the page loading"
  );
  // Each start is the site's first download, which goes through without
  // a click (`SvalAutoDownloads`).
  Services.perms.removeByType("automatic-download");
  await start(tab, name);
  const download = await finished(named(name));
  Assert.ok(
    !PlacesUtils.history.canAddURI(Services.io.newURI(download.source.url)),
    "its address names no site history can keep"
  );
  await keptAfterRestart(download, name);
  Assert.equal(
    (await SvalForgetSite.countsFor(site)).downloads,
    1,
    "Forget counts it"
  );
  await within(
    SvalForgetSite.retry(site, ["downloads"]),
    10_000,
    "the site's downloads forgetting"
  );
  await TestUtils.waitForCondition(
    () => !rowOf(name),
    "the download leaves the list"
  );
  Assert.equal(
    (await historyOf(DownloadHistory.historyUrlOf(download))).downloads,
    0,
    "and history"
  );
}

/** Forget About This Site finds a file a page of the site made. */
add_task(async function forgetting_the_site_deletes_a_file_its_page_made() {
  await forgottenAfterRestart("forgotten.txt", (tab, name) =>
    SpecialPowers.spawn(tab.linkedBrowser, [name], fileName => {
      const a = content.document.createElement("a");
      a.href = content.URL.createObjectURL(
        new content.Blob(["made here"], { type: "text/plain" })
      );
      a.download = fileName;
      content.document.body.append(a);
      a.click();
    })
  );
});

/** And a data: download, whose address names no origin at all. */
add_task(async function forgetting_the_site_deletes_its_data_download() {
  await forgottenAfterRestart("data.txt", (tab, name) =>
    SpecialPowers.spawn(tab.linkedBrowser, [name], fileName => {
      const a = content.document.createElement("a");
      a.href = "data:text/plain,from%20a%20data%20address";
      a.download = fileName;
      content.document.body.append(a);
      a.click();
    })
  );
});

/**
 * Has a frame of another site, in a page of the test site, download a file
 * it makes from a blob: address of its own origin.
 *
 * @param {Element} tab
 * @param {string} name
 */
async function crossSiteFrameDownloads(tab, name) {
  await SpecialPowers.spawn(tab.linkedBrowser, [FRAME_PAGE], async src => {
    const frame = content.document.createElement("iframe");
    frame.src = src;
    const loaded = new Promise(resolve =>
      frame.addEventListener("load", resolve, { once: true })
    );
    content.document.body.append(frame);
    await loaded;
  });
  await SpecialPowers.spawn(
    tab.linkedBrowser.browsingContext.children.at(-1),
    [name],
    fileName => {
      content.document.notifyUserGestureActivation();
      const a = content.document.createElement("a");
      a.href = content.URL.createObjectURL(
        new content.Blob(["framed"], { type: "text/plain" })
      );
      a.download = fileName;
      content.document.body.append(a);
      a.click();
    }
  );
}

/**
 * A file a frame of another site made is that site's download, and its
 * page's: Forget About This Site deletes it by either.
 */
add_task(async function forgetting_a_frames_site_deletes_its_file() {
  await forgottenAfterRestart(
    "framed.txt",
    crossSiteFrameDownloads,
    new URL(FRAME_PAGE).hostname
  );
});

add_task(async function forgetting_the_page_deletes_its_frames_file() {
  await forgottenAfterRestart("framed-page.txt", crossSiteFrameDownloads);
});

/**
 * And a file a sandboxed frame made, whose blob: address has an opaque
 * origin: the download is the site of the tab's page.
 */
add_task(async function forgetting_the_site_deletes_an_opaque_frames_file() {
  await forgottenAfterRestart("opaque.txt", async (tab, name) => {
    await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
      const frame = content.document.createElement("iframe");
      frame.sandbox = "allow-scripts allow-downloads";
      frame.srcdoc = "<body></body>";
      const loaded = new Promise(resolve =>
        frame.addEventListener("load", resolve, { once: true })
      );
      content.document.body.append(frame);
      await loaded;
    });
    // The frame's page makes the file and downloads it, as on a click.
    await SpecialPowers.spawn(
      tab.linkedBrowser.browsingContext.children.at(-1),
      [name],
      fileName => {
        content.document.notifyUserGestureActivation();
        const a = content.document.createElement("a");
        a.href = content.URL.createObjectURL(
          new content.Blob(["opaque"], { type: "text/plain" })
        );
        a.download = fileName;
        content.document.body.append(a);
        a.click();
      }
    );
  });
});

add_task(async function save_page_as_is_kept() {
  await downloadsGoToATempFolder();
  // Save Page As keeps the format chosen for the next save.
  keepPrefs("browser.download.save_converter_index");
  const { pickers } = await pickerSaves();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE),
    10_000,
    "the page loading"
  );
  saveBrowser(tab.linkedBrowser);
  const download = await finished(d => d.source.url === PAGE);
  Assert.equal(pickers(), 1, "Save Page As asked where");
  await keptAfterRestart(download, PathUtils.filename(download.target.path));
});

add_task(async function an_extensions_download_is_kept() {
  await downloadsGoToATempFolder();
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { permissions: ["downloads"] },
    background() {
      const { browser } = this;
      browser.test.onMessage.addListener(async () => {
        try {
          const id = await browser.downloads.download({
            url: URL.createObjectURL(
              new Blob(["from an extension"], { type: "text/plain" })
            ),
            filename: "extension.txt",
            saveAs: false,
          });
          browser.test.sendMessage("started", `id ${id}`);
        } catch (e) {
          browser.test.sendMessage("started", `error ${e.message}`);
        }
      });
    },
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  const started = extension.awaitMessage("started");
  extension.sendMessage("go");
  Assert.stringMatches(
    await within(started, 10_000, "the extension's answer"),
    /^id /,
    "the extension's download starts"
  );
  const download = await finished(named("extension.txt"));
  Assert.ok(download.source.url.startsWith("blob:"), "from a blob: address");
  await keptAfterRestart(download, "extension.txt", { all: true });
});

add_task(async function an_agents_download_is_kept() {
  await downloadsGoToATempFolder();
  const setup = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  await setup.store.setFilePermission(
    setup.agent.agentId,
    "downloads",
    "example.com",
    "allow"
  );
  const { tab } = await setup.call("open_tab", { url: PAGE });
  const { browser } = await setup.tabs.tabIn(setup.agent, tab);
  await pageRuns(browser, download("agent.txt"));
  const finishedDownload = await finished(named("agent.txt"));
  await SvalPanel.refresh();
  await keptAfterRestart(finishedDownload, "agent.txt", { all: true });
  Assert.equal(
    rowOf("agent.txt").querySelector(".sval-downloads-from").dataset.kind,
    "agent",
    "from the agent's Workspace"
  );
});
