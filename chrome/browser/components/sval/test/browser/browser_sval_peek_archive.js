/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_archive_helpers.js */

/**
 * A Peek left unused for Auto-archive Peeks after (archive controls spec
 * §7): its page moves to Archived tabs, listed under "Peek", and the Peek
 * closes. A page in use keeps it open, as it keeps a tab, and so does the
 * setting at Never. A Peek with no page closes with nothing kept, and so
 * does a private Peek. An archived Peek's row opens a Peek again.
 *
 * Time is moved forward through `SvalPeek._now`, as a computer's sleep
 * moves it past the timer, and each check is the one a wake runs.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_archive_helpers.js",
  this
);

const { IDLE_PREF, SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);

const INPUT = ROOT + "sval_agent_input.html";

/** Six hours and a second: past the default idle time. */
const PAST_IDLE_MS = 6 * 60 * 60 * 1000 + 1000;

add_setup(forgetsItsEntries);

/**
 * A link from another app, and the Peek it opened, loaded, with the main
 * window focused again so the Peek's idle time runs.
 *
 * @param {string} url
 * @returns {Promise<Window>}
 */
async function idlePeekOn(url) {
  const opened = BrowserTestUtils.waitForNewWindow({ url });
  runCommandLine(["-url", url]);
  const win = await within(opened, 20_000, "the Peek");
  await SimpleTest.promiseFocus(window);
  return win;
}

/**
 * Moves the clock past the idle time for the rest of the task.
 *
 * @param {number} [ms] How far.
 */
function sleepPast(ms = PAST_IDLE_MS) {
  const realNow = SvalPeek._now;
  const later = Date.now() + ms;
  SvalPeek._now = () => later;
  atTaskEnd(() => {
    SvalPeek._now = realNow;
  });
}

/**
 * Runs `win`'s idle check, as a wake does, and waits for what it decided.
 *
 * @param {Window} win A Peek.
 * @returns {Promise<boolean>} whether the check asked the Peek's page, as it
 *   does only past the idle time.
 */
async function checkIdle(win) {
  const asked = SvalPeek._checkIdle(win);
  await within(Promise.resolve(asked), 10_000, "the Peek's idle check");
  return !!asked;
}

/**
 * @param {string} url
 * @returns {Promise<object[]>} the Archive's entries for `url`.
 */
async function entriesFor(url) {
  const archive = SvalArchive.instance;
  await within(archive.whenIdle(), 10_000, "archive going idle");
  return (await archive.entries()).filter(entry => entry.url === url);
}

/**
 * Closes a Peek a task kept open.
 *
 * @param {Window} win
 */
async function closePeek(win) {
  if (!win.closed) {
    await within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing");
  }
}

add_task(async function an_idle_peek_moves_to_archived_tabs() {
  const url = `${PAGE}?idle-${crypto.randomUUID()}`;
  const win = await idlePeekOn(url);
  const title = win.gBrowser.selectedTab.label;
  const closed = BrowserTestUtils.domWindowClosed(win);
  sleepPast();
  Services.obs.notifyObservers(null, "wake_notification");
  await within(closed, 10_000, "the idle Peek closing");

  const [entry, ...more] = await entriesFor(url);
  Assert.equal(more.length, 0, "its page is in the Archive once");
  Assert.equal(entry?.workspaceName, "Peek", "listed under Peek");
  Assert.equal(entry.title, title, "with its title");
  Assert.equal(entry.peek?.jar ?? null, null, "from the shared jar");
  Assert.equal(entry.restoreIds, 0, "with no tab to restore it into");
});

add_task(async function a_peek_used_within_its_time_stays() {
  const url = `${PAGE}?fresh-${crypto.randomUUID()}`;
  const win = await idlePeekOn(url);
  sleepPast(PAST_IDLE_MS - 60 * 1000);
  await checkIdle(win);
  Assert.ok(!win.closed, "a minute short of its time, it stays open");
  Assert.deepEqual(await entriesFor(url), [], "and nothing is archived");
  await closePeek(win);
});

add_task(async function a_peek_playing_sound_stays_open() {
  await SpecialPowers.pushPrefEnv({
    // Settings › Sites: "Allow sites to play video and audio" Always allow.
    set: [["media.autoplay.site-permission-only.default", 1]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const url = `${PAGE}?sound-${crypto.randomUUID()}`;
  const win = await idlePeekOn(url);
  const tab = win.gBrowser.selectedTab;
  await pageReady(tab.linkedBrowser, url);
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const context = new content.AudioContext();
    const oscillator = context.createOscillator();
    const gain = context.createGain();
    gain.gain.value = 0.2;
    oscillator.connect(gain).connect(context.destination);
    oscillator.start();
    await context.resume();
  });
  await TestUtils.waitForCondition(
    () => tab.hasAttribute("soundplaying"),
    "the Peek is playing audio"
  );
  sleepPast();
  Assert.ok(await checkIdle(win), "past its time, its page is asked");
  Assert.ok(!win.closed, "and it stays open");
  Assert.deepEqual(await entriesFor(url), [], "and nothing is archived");
  await closePeek(win);
});

add_task(async function a_peek_holding_form_data_stays_open() {
  const url = `${INPUT}?form-${crypto.randomUUID()}`;
  const win = await idlePeekOn(url);
  const browser = win.gBrowser.selectedBrowser;
  await pageReady(browser, url);
  await within(
    SpecialPowers.spawn(browser, [], () => {
      const field = content.document.getElementById("field");
      field.value = "half a reply";
      field.dispatchEvent(new content.Event("input", { bubbles: true }));
    }),
    10_000,
    "typing into the field"
  );
  sleepPast();
  Assert.ok(await checkIdle(win), "past its time, its page is asked");
  Assert.ok(!win.closed, "and it stays open");
  Assert.deepEqual(await entriesFor(url), [], "and nothing is archived");
  await closePeek(win);
});

add_task(async function a_peek_stays_open_with_the_setting_at_never() {
  await SpecialPowers.pushPrefEnv({ set: [[IDLE_PREF, 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const url = `${PAGE}?never-${crypto.randomUUID()}`;
  const win = await idlePeekOn(url);
  sleepPast(30 * 24 * 60 * 60 * 1000);
  await checkIdle(win);
  Assert.ok(!win.closed, "a month on, it is open");
  Assert.deepEqual(await entriesFor(url), [], "and nothing is archived");
  await closePeek(win);
});

add_task(async function a_peek_with_no_page_closes_and_keeps_nothing() {
  const count = (await SvalArchive.instance.entries()).length;
  const opened = BrowserTestUtils.waitForNewWindow();
  SvalPeek.openEmpty(window);
  const win = await within(opened, 20_000, "a new Peek");
  await SimpleTest.promiseFocus(window);
  const closed = BrowserTestUtils.domWindowClosed(win);
  sleepPast();
  await checkIdle(win);
  await within(closed, 10_000, "the empty Peek closing");
  Assert.equal(
    (await SvalArchive.instance.entries()).length,
    count,
    "the Archive gains nothing"
  );
});

add_task(async function a_private_peek_closes_and_keeps_nothing() {
  const host = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(host), 10_000, "its closing")
  );
  const url = `${PAGE}?private-${crypto.randomUUID()}`;
  const opened = BrowserTestUtils.waitForNewWindow();
  SvalPeek.openEmpty(host);
  const win = await within(opened, 20_000, "a private Peek");
  Assert.ok(PrivateBrowsingUtils.isWindowPrivate(win), "it is private");
  BrowserTestUtils.startLoadingURIString(win.gBrowser.selectedBrowser, url);
  await pageReady(win.gBrowser.selectedBrowser, url);
  await SimpleTest.promiseFocus(window);
  const closed = BrowserTestUtils.domWindowClosed(win);
  sleepPast();
  await checkIdle(win);
  await within(closed, 10_000, "the private Peek closing");
  Assert.deepEqual(await entriesFor(url), [], "nothing is archived");
});

add_task(async function an_isolated_workspaces_peek_keeps_its_jar() {
  const workspace = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Isolated",
    isolated: true,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(workspace));
  const jar = SvalWorkspaceJar.userContextIdFor(
    (await SvalPanel.engine.tree()).nodes,
    workspace
  );
  Assert.notEqual(jar, 0, "the Workspace has a jar of its own");
  const url = `${PAGE}?jar-${crypto.randomUUID()}`;
  const opened = BrowserTestUtils.waitForNewWindow({ url });
  SvalPeek.open(Services.io.newURI(url), {
    userContextId: jar,
    fromExternal: false,
  });
  const peek = await within(opened, 20_000, "a Peek in the Workspace's jar");
  await SimpleTest.promiseFocus(window);
  const closed = BrowserTestUtils.domWindowClosed(peek);
  sleepPast();
  await checkIdle(peek);
  await within(closed, 10_000, "the idle Peek closing");
  const [entry] = await entriesFor(url);
  Assert.equal(entry?.peek?.jar, workspace, "its entry names the Workspace");

  const reopened = BrowserTestUtils.waitForNewWindow({ url });
  await within(
    SvalArchive.instance.restore(entry.id, SvalWindowWorkspace.of(window).id),
    10_000,
    "the restore"
  );
  const win = await within(reopened, 20_000, "a Peek on its page");
  atTaskEnd(() => closePeek(win));
  Assert.equal(
    win.gBrowser.selectedTab.userContextId,
    jar,
    "a restore opens it in that Workspace's jar"
  );
});

add_task(async function an_entry_no_web_page_could_open_stays_shut() {
  // A synced entry's address loads as a tree tab's would: `view-source:`
  // syncs, and no web page may open it.
  const url = `view-source:${PAGE}?refused-${crypto.randomUUID()}`;
  const id = await within(
    SvalArchive.instance.archivePeek({ title: "Refused", url }),
    10_000,
    "the entry written"
  );
  let opened = false;
  const onOpen = () => (opened = true);
  Services.obs.addObserver(onOpen, "domwindowopened");
  atTaskEnd(() => Services.obs.removeObserver(onOpen, "domwindowopened"));
  await Assert.rejects(
    within(
      SvalArchive.instance.restore(id, SvalWindowWorkspace.of(window).id),
      10_000,
      "the restore"
    ),
    error => error.code === "refused_entry",
    "the restore refuses the address"
  );
  Assert.ok(!opened, "no Peek opens for it");
  const [entry] = await entriesFor(url);
  Assert.ok(!entry.restored, "and the entry is not marked restored");
});

add_task(async function an_archived_peeks_row_opens_a_peek_again() {
  const url = `${PAGE}?row-${crypto.randomUUID()}`;
  const first = await idlePeekOn(url);
  const closed = BrowserTestUtils.domWindowClosed(first);
  sleepPast();
  await checkIdle(first);
  await within(closed, 10_000, "the idle Peek closing");
  const [entry] = await entriesFor(url);
  Assert.ok(entry, "its page is archived");

  const { doc, tree } = await showArchivedTabs(
    (await SvalArchive.instance.entries()).length
  );
  const cellAt = (row, id) =>
    tree.view.getCellText(row, tree.columns.getNamedColumn(id));
  const row = Array.from({ length: tree.view.rowCount }, (_, i) => i).find(
    i => (tree.view.wrappedJSObject ?? tree.view).rows[i].id === entry.id
  );
  Assert.greaterOrEqual(row, 0, "Archived tabs lists it");
  Assert.equal(
    cellAt(row, "sval-archived-workspace"),
    "Peek",
    "under Peek where a tab's Workspace goes"
  );

  const opened = BrowserTestUtils.waitForNewWindow({ url });
  const tabs = gBrowser.tabs.length;
  tree.view.selection.select(row);
  tree.focus();
  EventUtils.synthesizeKey("KEY_Enter", {}, doc.defaultView);
  const win = await within(opened, 20_000, "a Peek on its page");
  atTaskEnd(() => closePeek(win));
  Assert.ok(SvalPeek.isPeek(win), "Enter on its row opens a Peek");
  Assert.equal(win.gBrowser.selectedTab.userContextId, 0, "in the shared jar");
  Assert.equal(gBrowser.tabs.length, tabs, "and the window gains no tab");
  await TestUtils.waitForCondition(
    () => cellAt(row, "sval-archived-closed").endsWith(", restored"),
    "the row says it was restored"
  );
  SidebarController.hide();
  await TestUtils.waitForCondition(
    () => !SidebarController.isOpen,
    "the sidebar closes"
  );
});

add_task(async function a_peek_the_archive_cannot_take_stays_open() {
  const url = `${PAGE}?unready-${crypto.randomUUID()}`;
  const win = await idlePeekOn(url);
  await SvalArchive.stopShared();
  atTaskEnd(() =>
    within(
      SvalArchive.startFor(SvalPanel.engine),
      10_000,
      "the profile's Archive again"
    )
  );
  sleepPast();
  Assert.ok(await checkIdle(win), "past its time, its page is asked");
  Assert.ok(!win.closed, "with no Archive to take it, the Peek stays open");
  await closePeek(win);
});
