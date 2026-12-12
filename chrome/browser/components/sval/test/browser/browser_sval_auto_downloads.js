/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */
/* import-globals-from sval_private_helpers.js */

/**
 * Downloads Sval stops (`SvalAutoDownloads`): at Ask, a site's downloads
 * without a click after its first, and under Block every download, clicks
 * included. The Downloads panel of the tab's window opens by itself with a
 * row for the site, and the Downloads button shows its dot, until the user
 * answers. Allow Once downloads the stopped files and nothing more; Always
 * Allow and Never Allow set the site's permission; Site Settings opens the
 * site's page, where the setting is.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_private_helpers.js",
  this
);

const AUTOMATIC = "automatic-download";
const SITE = "https://example.com";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Starts the task with no site asked about yet, as Gecko keeps a site's
 * Ask once its first download went through, and ends it so.
 */
function freshSites() {
  Services.perms.removeByType(AUTOMATIC);
  atTaskEnd(() => Services.perms.removeByType(AUTOMATIC));
}

/**
 * @param {Window} win
 * @returns {Promise<Element>} A tab on the test page, in `win`.
 */
async function pageTab(win = window) {
  return within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, PAGE),
    10_000,
    "the page loading"
  );
}

/**
 * The page in `tab` downloads `name` on its own, with no click.
 *
 * @param {Element} tab
 * @param {string} name
 */
async function downloadsOnItsOwn(tab, name) {
  await SpecialPowers.spawn(
    tab.linkedBrowser,
    [`${DOWNLOAD_URL}?name=${name}`],
    url => {
      content.eval(`location.href = ${JSON.stringify(url)};`);
    }
  );
}

/**
 * The page in `tab` downloads `name` on a click from the user, which the
 * download uses up.
 *
 * @param {Element} tab
 * @param {string} name
 */
async function downloadsOnAClick(tab, name) {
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
}

/**
 * @param {string} name
 * @returns {Promise<?object>} The download of `name`, once it has finished.
 */
async function finished(name) {
  const all = async () => (await Downloads.getList(Downloads.ALL)).getAll();
  const { SvalAutoDownloads } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAutoDownloads.sys.mjs"
  );
  return explained(
    TestUtils.waitForCondition(
      async () =>
        (await all()).find(
          d => PathUtils.filename(d.target.path ?? "") === name && d.succeeded
        ),
      `${name} is downloaded`
    ),
    async () => ({
      downloads: (await all()).map(d => ({
        name: PathUtils.filename(d.target.path ?? ""),
        succeeded: d.succeeded,
        stopped: d.stopped,
        error: d.error?.message,
      })),
      stopped: SvalAutoDownloads.stopped(window),
    })
  );
}

/**
 * @param {string} name
 * @returns {Promise<boolean>} Whether a download of `name` is listed.
 */
async function listedAnywhere(name) {
  const list = await Downloads.getList(Downloads.ALL);
  return (await list.getAll()).some(
    d => PathUtils.filename(d.target.path ?? "") === name
  );
}

/**
 * Waits for the Downloads panel of `win` to open by itself with the row of
 * the stopped site, and gives the row.
 *
 * @param {Window} [win]
 * @param {string} [site]
 * @returns {Promise<Element>}
 */
async function stoppedRow(win = window, site = "example.com") {
  await TestUtils.waitForCondition(
    () => downloadsPanelState(win) === "open",
    "the Downloads panel opens by itself"
  );
  const row = await TestUtils.waitForCondition(
    () =>
      win.document.querySelector(
        `#sval-downloads-list > .sval-download-stopped[data-site="${site}"]`
      ),
    "with a row for the site"
  );
  await TestUtils.waitForCondition(
    () =>
      !win.document
        .getElementById("sval-downloads-list")
        .hasAttribute("data-held"),
    "its rows taking presses"
  );
  return row;
}

/**
 * @param {Window} [win]
 * @returns {boolean} Whether the Downloads button shows its dot.
 */
const dotShown = (win = window) =>
  win.document
    .getElementById("sval-downloads-button")
    .hasAttribute("attention");

/**
 * @param {Element} row
 * @param {string} action "once", "always", "dont", "never" or "settings".
 * @returns {Element}
 */
const actionIn = (row, action) =>
  row.querySelector(`sval-button[data-action="${action}"]`);

/**
 * @param {Element} row
 * @returns {string[]} The answers the row shows, in order.
 */
const answersIn = row =>
  [...row.querySelectorAll("sval-button[data-action]")]
    .filter(el => BrowserTestUtils.isVisible(el))
    .map(el => el.dataset.action);

/**
 * @param {Element} tab
 * @returns {number} The site's permission for its downloads.
 */
const siteSetting = tab =>
  Services.perms.testPermissionFromPrincipal(
    tab.linkedBrowser.contentPrincipal,
    AUTOMATIC
  );

/**
 * A second download a page starts on its own, and the site's files, show
 * how the panel answers.
 *
 * @param {Element} tab
 * @param {string} first
 * @param {string} second
 * @returns {Promise<Element>} The site's row, once the second is stopped.
 */
async function secondStopped(tab, first, second) {
  const win = tab.documentGlobal;
  await downloadsOnItsOwn(tab, first);
  await finished(first);
  // The first may have opened the panel, as a download does.
  await closeDownloadsPanel(win);
  await downloadsOnItsOwn(tab, second);
  return stoppedRow(win);
}

add_task(async function a_second_download_on_its_own_waits_in_the_panel() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const row = await secondStopped(tab, "first.txt", "second.txt");
  atTaskEnd(() => closeDownloadsPanel());
  Assert.ok(!(await listedAnywhere("second.txt")), "the file is not saved");
  Assert.equal(row.dataset.blocked, "false", "Ask stopped it");
  Assert.ok(dotShown(), "the Downloads button shows its dot");
  Assert.deepEqual(
    answersIn(row),
    ["once", "always", "dont", "never", "settings"],
    "Allow Once, Always Allow, Don't Allow, Never Allow and Site Settings"
  );
  Assert.equal(
    document.activeElement,
    row,
    "the keyboard waits on the row, on none of its answers"
  );
  // A key the page timed for the panel's opening answers nothing.
  await keyOn(row, "KEY_Enter", "the stopped row");
  await keyOn(row, " ", "the stopped row");
  Assert.ok(row.isConnected, "the row still waits for an answer");

  await clickOn(actionIn(row, "once"), "Allow Once");
  await finished("second.txt");
  Assert.ok(!row.isConnected, "the row goes once answered");
  Assert.notEqual(
    button().getAttribute("attention"),
    "warning",
    "and the button's dot for it"
  );
  Assert.equal(
    siteSetting(tab),
    Services.perms.PROMPT_ACTION,
    "the site stays at Ask"
  );
  await closeDownloadsPanel();
  await downloadsOnItsOwn(tab, "third.txt");
  await stoppedRow();
  Assert.ok(
    !(await listedAnywhere("third.txt")),
    "Allow Once lets nothing more through"
  );
});

add_task(async function one_click_starts_one_download() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await downloadsOnAClick(tab, "clicked.txt");
  await finished("clicked.txt");
  await closeDownloadsPanel();
  const clickStillRecent = await SpecialPowers.spawn(
    tab.linkedBrowser,
    [],
    () =>
      SpecialPowers.wrap(content.document)
        .hasValidTransientUserGestureActivation
  );
  Assert.ok(!clickStillRecent, "the download used the click up");
  await downloadsOnItsOwn(tab, "after-the-click.txt");
  await stoppedRow();
  atTaskEnd(() => closeDownloadsPanel());
  Assert.ok(
    !(await listedAnywhere("after-the-click.txt")),
    "the page's next download waits for an answer"
  );
});

const button = () => document.getElementById("sval-downloads-button");

add_task(async function closing_the_tab_takes_its_row_away() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  const row = await secondStopped(tab, "one.txt", "two.txt");
  await closeDownloadsPanel();
  BrowserTestUtils.removeTab(tab);
  Assert.ok(!row.isConnected, "closing the tab takes its row away");
  Assert.notEqual(
    button().getAttribute("attention"),
    "warning",
    "with the button's dot"
  );
  Assert.ok(!(await listedAnywhere("two.txt")), "and its file is not saved");
});

add_task(async function always_allow_sets_the_sites_permission() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const row = await secondStopped(tab, "a.txt", "b.txt");
  atTaskEnd(() => closeDownloadsPanel());
  await clickOn(actionIn(row, "always"), "Always Allow");
  await finished("b.txt");
  const principal = tab.linkedBrowser.contentPrincipal;
  Assert.equal(
    Services.perms.testPermissionFromPrincipal(principal, AUTOMATIC),
    Services.perms.ALLOW_ACTION,
    "the site may download files on its own"
  );
  Assert.equal(
    Services.perms.getPermissionObject(principal, AUTOMATIC, true).expireType,
    Services.perms.EXPIRE_NEVER,
    "from then on"
  );
  await closeDownloadsPanel();
  await downloadsOnItsOwn(tab, "c.txt");
  await finished("c.txt");
});

add_task(async function dont_allow_drops_the_files_and_asks_again() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  let row = await secondStopped(tab, "d1.txt", "d2.txt");
  atTaskEnd(() => closeDownloadsPanel());
  await clickOn(actionIn(row, "dont"), "Don't Allow");
  Assert.ok(!row.isConnected, "the row goes");
  Assert.notEqual(
    button().getAttribute("attention"),
    "warning",
    "with the button's dot"
  );
  Assert.ok(!(await listedAnywhere("d2.txt")), "the file is not saved");
  Assert.equal(
    Services.perms.testPermissionFromPrincipal(
      tab.linkedBrowser.contentPrincipal,
      AUTOMATIC
    ),
    Services.perms.PROMPT_ACTION,
    "the site stays at Ask"
  );
  await closeDownloadsPanel();
  await downloadsOnItsOwn(tab, "d3.txt");
  row = await stoppedRow();
  Assert.ok(!(await listedAnywhere("d3.txt")), "and its next one waits again");
});

add_task(async function never_allow_sets_the_site_to_block() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  let row = await secondStopped(tab, "e1.txt", "e2.txt");
  atTaskEnd(() => closeDownloadsPanel());
  await clickOn(actionIn(row, "never"), "Never Allow");
  Assert.ok(!row.isConnected, "the row goes");
  Assert.ok(!(await listedAnywhere("e2.txt")), "the file is not saved");
  const principal = tab.linkedBrowser.contentPrincipal;
  Assert.equal(
    siteSetting(tab),
    Services.perms.DENY_ACTION,
    "the site is set to Block"
  );
  Assert.equal(
    Services.perms.getPermissionObject(principal, AUTOMATIC, true).expireType,
    Services.perms.EXPIRE_NEVER,
    "from then on"
  );
  await closeDownloadsPanel();
  await downloadsOnItsOwn(tab, "e3.txt");
  row = await stoppedRow();
  Assert.equal(row.dataset.blocked, "true", "Block stops the next one");
  Assert.deepEqual(
    answersIn(row),
    ["once", "settings"],
    "and its row offers Allow Once and Site Settings alone"
  );
});

add_task(async function a_sites_row_answers_for_every_address_it_holds() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const row = await secondStopped(tab, "f1.txt", "f2.txt");
  atTaskEnd(() => closeDownloadsPanel());
  await closeDownloadsPanel();

  // The same site at another address, which takes the site's Ask, so its
  // download joins the site's row. The row is listed already, so the panel
  // stays closed and the keyboard stays the user's.
  const other = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      PAGE.replace("://example.com/", "://test1.example.com/")
    ),
    10_000,
    "the other address loading"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(other));
  const { SvalAutoDownloads } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAutoDownloads.sys.mjs"
  );
  const joined = new Promise(resolve =>
    SvalAutoDownloads.watch(window, resolve)
  );
  await downloadsOnItsOwn(other, "f3.txt");
  await within(joined, 10_000, "the second address's file joining the row");
  Assert.notEqual(
    downloadsPanelState(window),
    "open",
    "a row already listed opens no panel"
  );
  Assert.ok(row.isConnected, "the site keeps its one row");

  await clickOn(button(), "the Downloads button");
  await TestUtils.waitForCondition(
    () => downloadsPanelState(window) === "open",
    "the Downloads panel opening"
  );
  await clickOn(actionIn(row, "never"), "Never Allow");
  // Each address holds its own Block, as a subdomain set apart would.
  for (const blocked of [tab, other]) {
    Assert.equal(
      Services.perms.getPermissionObject(
        blocked.linkedBrowser.contentPrincipal,
        AUTOMATIC,
        true
      )?.capability,
      Services.perms.DENY_ACTION,
      `${blocked.linkedBrowser.currentURI.host} is set to Block`
    );
  }
});

add_task(async function block_stops_a_click_and_allow_once_keeps_block() {
  await downloadsGoToATempFolder();
  freshSites();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  Services.perms.addFromPrincipal(
    tab.linkedBrowser.contentPrincipal,
    AUTOMATIC,
    Services.perms.DENY_ACTION
  );
  await downloadsOnAClick(tab, "clicked.txt");
  let row = await stoppedRow();
  atTaskEnd(() => closeDownloadsPanel());
  Assert.equal(row.dataset.blocked, "true", "Block stopped a click's download");
  Assert.ok(!(await listedAnywhere("clicked.txt")), "nothing is downloaded");
  Assert.deepEqual(
    answersIn(row),
    ["once", "settings"],
    "the row offers Allow Once and Site Settings"
  );
  await closeDownloadsPanel();
  // The site's row is listed already, so its next stopped download joins
  // the row and leaves the panel closed.
  const { SvalAutoDownloads } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAutoDownloads.sys.mjs"
  );
  const joined = new Promise(resolve =>
    SvalAutoDownloads.watch(window, resolve)
  );
  await downloadsOnItsOwn(tab, "on-its-own.txt");
  await within(joined, 10_000, "the download joining the site's row");
  Assert.notEqual(downloadsPanelState(window), "open", "the panel stays shut");
  Assert.ok(
    !(await listedAnywhere("on-its-own.txt")),
    "a download without a click is stopped too"
  );
  await clickOn(button(), "the Downloads button");
  await TestUtils.waitForCondition(
    () => downloadsPanelState(window) === "open",
    "the Downloads panel opening"
  );

  await clickOn(actionIn(row, "once"), "Allow Once");
  await finished("clicked.txt");
  await finished("on-its-own.txt");
  Assert.ok(!row.isConnected, "the row goes once answered");
  Assert.equal(
    siteSetting(tab),
    Services.perms.DENY_ACTION,
    "the site stays set to Block"
  );
  await closeDownloadsPanel();
  await downloadsOnAClick(tab, "clicked-again.txt");
  await stoppedRow();
  Assert.ok(
    !(await listedAnywhere("clicked-again.txt")),
    "and its next download is stopped"
  );
});

add_task(async function site_settings_opens_the_sites_page_with_the_setting() {
  await downloadsGoToATempFolder();
  freshSites();
  const ui = await SvalSettingsTestUtils.open();
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const row = await secondStopped(tab, "x.txt", "y.txt");
  atTaskEnd(() => closeDownloadsPanel());
  await clickOn(actionIn(row, "settings"), "Site Settings");
  await TestUtils.waitForCondition(
    () =>
      ui.byId("sval-site-page")?.checkVisibility() &&
      ui.byId("sval-site-title")?.textContent === "example.com",
    "the site's page in Settings"
  );
  const select = await TestUtils.waitForCondition(
    () =>
      ui.document.querySelector(
        `[data-sval-key="site-perm:example.com:${AUTOMATIC}"]`
      ),
    "with the setting for downloads the site starts on its own"
  );
  Assert.equal(select.value, "", "on its default, Ask");
  Assert.equal(
    ui.byId("sval-site-scope-select").value,
    "example.com",
    "at the address the files came from"
  );
  Assert.ok(row.isConnected, "the row waits for an answer still");
});

add_task(async function a_private_windows_answers_stay_private() {
  await downloadsGoToATempFolder();
  freshSites();
  const win = await openPrivate();
  atTaskEnd(() => closePrivate(win));
  const tab = await pageTab(win);
  const principal = tab.linkedBrowser.contentPrincipal;
  Assert.greater(principal.privateBrowsingId, 0, "the page is private");
  const normal =
    Services.scriptSecurityManager.createContentPrincipalFromOrigin(SITE);
  let row = await secondStopped(tab, "p1.txt", "p2.txt");
  Assert.equal(
    downloadsPanelState(),
    "closed",
    "this window's panel stays shut"
  );
  await clickOn(actionIn(row, "once"), "Allow Once");
  await finished("p2.txt");
  await closeDownloadsPanel(win);

  // The site asks again, and Always Allow there lasts for the private
  // session.
  const other = await pageTab(win);
  await downloadsOnItsOwn(other, "p3.txt");
  row = await stoppedRow(win);
  await clickOn(actionIn(row, "always"), "Always Allow");
  Assert.equal(
    Services.perms.testPermissionFromPrincipal(principal, AUTOMATIC),
    Services.perms.ALLOW_ACTION,
    "the private session's site may download on its own"
  );
  Assert.equal(
    Services.perms.getPermissionObject(principal, AUTOMATIC, true).expireType,
    Services.perms.EXPIRE_SESSION,
    "until the session ends"
  );
  Assert.equal(
    Services.perms.testPermissionFromPrincipal(normal, AUTOMATIC),
    Services.perms.UNKNOWN_ACTION,
    "and outside private windows nothing changes"
  );
  await closeDownloadsPanel(win);
});

add_task(async function an_allowed_file_asks_where_to_save_when_set_so() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.download.useDownloadDir", false]],
  });
  await downloadsGoToATempFolder();
  freshSites();
  const dir = await makeTempDir("sval-auto-picked");
  const MockFilePicker = SpecialPowers.MockFilePicker;
  MockFilePicker.init(window.browsingContext);
  atTaskEnd(() => MockFilePicker.cleanup());
  const asked = [];
  MockFilePicker.showCallback = picker => {
    asked.push(picker.defaultString);
    const file = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
    file.initWithPath(PathUtils.join(dir, picker.defaultString));
    MockFilePicker.setFiles([file]);
  };
  MockFilePicker.returnValue = MockFilePicker.returnOK;
  const tab = await pageTab();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const row = await secondStopped(tab, "where1.txt", "where2.txt");
  atTaskEnd(() => closeDownloadsPanel());
  await clickOn(actionIn(row, "once"), "Allow Once");
  const download = await finished("where2.txt");
  Assert.ok(asked.includes("where2.txt"), "Sval asks where to save it");
  Assert.equal(
    PathUtils.parent(download.target.path),
    dir,
    "and saves it where the user chose"
  );
});
