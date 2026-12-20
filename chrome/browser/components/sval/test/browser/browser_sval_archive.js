/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_preferences_helpers.js */
/* import-globals-from sval_archive_helpers.js */
/* import-globals-from sval_history_helpers.js */

/**
 * Archiving idle tabs (idle-tab archive spec): off until Settings turns it
 * on; the tab on screen and a tab playing sound stay while an idle tab of a
 * workspace no window shows goes; what another device archived is listed in
 * the History panel's Archived Tabs, which a search filters and a click
 * restores from; and a private window offers none of it.
 *
 * Time is the one thing a task cannot wait out, so the archive these tasks
 * sweep with reads a timer time eight days ahead: every tab the device
 * has seen is then a week idle, unless something keeps it.
 */

// head.js's typing into a field, which the switcher's helpers' typing into
// a page takes the name of.
const typeIntoField = typeInto;

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_archive_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { SvalCtrlTab } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCtrlTab.sys.mjs"
);
const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const { SvalHistorySidebar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);
const { AUTO_ARCHIVE_PREF, RETENTION_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
);

add_setup(function the_choice_is_put_back() {
  registerCleanupFunction(async () => {
    await restoreProfileArchive();
    Services.prefs.clearUserPref(AUTO_ARCHIVE_PREF);
    Services.prefs.clearUserPref(RETENTION_PREF);
  });
});

/**
 * Turns on Archive idle tabs in Settings › Tabs, as a person does.
 *
 * @returns {Promise<object>} what the group shows: `{ after, keep }`.
 */
async function turnOnInSettings() {
  // From the default, whatever an earlier task chose.
  Services.prefs.clearUserPref(AUTO_ARCHIVE_PREF);
  const { view } = await openPane(
    "tabs",
    ({ view: v }) => v.setting("svalAutoArchive")?.checkVisibility(),
    "Idle tabs is showing in Tabs"
  );
  const control = id => view.setting(id);
  Assert.ok(
    control("svalAutoArchiveAfter").disabled,
    "the time waits for the box"
  );
  control("svalAutoArchive").click();
  await TestUtils.waitForCondition(
    () => Services.prefs.getStringPref(AUTO_ARCHIVE_PREF) === "7d",
    "checking the box chooses 7 days"
  );
  await TestUtils.waitForCondition(
    () => !control("svalAutoArchiveAfter").disabled,
    "and the time can be changed"
  );
  const shown = {
    after: control("svalAutoArchiveAfter").value,
    keep: control("svalArchiveRetention").value,
  };
  await SvalSettingsTestUtils.closeAll();
  return shown;
}

add_task(async function off_by_default_nothing_is_archived() {
  const fixture = await withSwitcherTabs();
  const archive = await archiveFor(fixture, {
    now: () => Date.now() + WEEK_AHEAD_MS,
  });
  Assert.equal(
    Services.prefs.getStringPref(AUTO_ARCHIVE_PREF),
    "never",
    "archiving starts off"
  );
  await passAndSweep(fixture.engine, archive);
  const nodes = (await fixture.engine.tree()).nodes;
  Assert.ok(
    fixture.ids.tabs.every(id => id in nodes),
    "every tab is still in its workspace"
  );
  Assert.deepEqual(await archive.entries(), [], "and none was archived");
});

add_task(
  async function the_shown_and_the_playing_tab_stay_and_an_idle_one_goes() {
    const fixture = await withSwitcherTabs();
    const { engine, observer, ids } = fixture;
    const [shownTab, idleTab] = ids.tabs;
    await SpecialPowers.pushPrefEnv({
      // Settings › Sites: "Allow sites to play video and audio" Always allow.
      set: [["media.autoplay.site-permission-only.default", 1]],
    });

    const shown = gBrowser.selectedTab;
    const noisy = BrowserTestUtils.addTab(
      gBrowser,
      "data:text/html,%3Ctitle%3ENoisy%3C/title%3E"
    );
    await within(
      BrowserTestUtils.switchTab(gBrowser, noisy),
      10_000,
      "the playing tab showing"
    );
    await within(
      BrowserTestUtils.browserLoaded(noisy.linkedBrowser),
      10_000,
      "its page"
    );
    await SpecialPowers.spawn(noisy.linkedBrowser, [], async () => {
      const context = new content.AudioContext();
      const oscillator = context.createOscillator();
      const gain = context.createGain();
      gain.gain.value = 0.2;
      oscillator.connect(gain).connect(context.destination);
      oscillator.start();
      await context.resume();
    });
    await TestUtils.waitForCondition(
      () => noisy.hasAttribute("soundplaying"),
      "the tab is playing audio"
    );
    await within(
      BrowserTestUtils.switchTab(gBrowser, shown),
      10_000,
      "the first tab showing again"
    );
    await quiet(engine, observer);
    const noisyId = taggedId(noisy);
    Assert.ok(noisyId, "the playing tab is filed");

    const choice = await turnOnInSettings();
    Assert.deepEqual(
      choice,
      { after: "7d", keep: "30" },
      "Settings shows 7 days, and keeps archived tabs for 30"
    );
    await quiet(engine, observer);

    const archive = await archiveFor(fixture, {
      now: () => Date.now() + WEEK_AHEAD_MS,
    });
    await passAndSweep(engine, archive);
    const nodes = (await engine.tree()).nodes;
    Assert.ok(shownTab in nodes, "the tab on screen stays");
    Assert.ok(noisyId in nodes, "and so does the tab playing audio");
    Assert.ok(
      !(idleTab in nodes),
      "the idle tab of the workspace no window shows was archived"
    );
    // The profile's own workspace is one no window shows too, so its idle
    // tabs are archived beside this task's.
    Assert.deepEqual(
      (await archive.entries())
        .filter(entry => ids.workspaces.includes(entry.workspace))
        .map(entry => [entry.title, entry.workspaceName]),
      [["Tab in 2", "Workspace 2"]],
      "and is in the Archive under its workspace's name"
    );

    BrowserTestUtils.removeTab(noisy);
    await quiet(engine, observer);
  }
);

add_task(async function another_devices_archived_tab_is_listed_and_restores() {
  // The Archive keeps what earlier tasks archived, under the same tab
  // titles, so this task's workspace has a name of its own.
  const place = `Archived ${crypto.randomUUID().slice(0, 8)}`;
  const fixture = await withSwitcherTabs({ names: ["Workspace 1", place] });
  const { engine, observer, ids } = fixture;
  const archive = await archiveFor(fixture);
  await turnOnInSettings();
  await quiet(engine, observer);
  await engine.sync(SYNC_DOCUMENT, Date.now());

  // The other device: the same folder and key, its own archive and clock.
  const peer = new SvalEngine({
    root: fixture.root,
    ...fixture.keys,
    deviceId: randomBytes(16),
  });
  const peerArchive = new SvalArchive({
    engine: peer,
    settings: await SvalLocalSettings.open(
      tempPath("sval-archive-peer-settings", ".json")
    ),
    // That device shows every tab but this task's idle one.
    exempt: async () =>
      Object.keys((await peer.tree()).nodes).filter(id => id !== ids.tabs[1]),
    now: () => Date.now() + WEEK_AHEAD_MS,
    timerNow: () => Date.now() + WEEK_AHEAD_MS,
    requestPass: () => {},
  });
  registerCleanupFunction(async () => {
    peerArchive.stop();
    await stopEngine(peer);
  });
  await peerArchive.start();
  await passAndSweep(peer, peerArchive);
  Assert.deepEqual(
    (await peerArchive.entries())
      .filter(entry => ids.workspaces.includes(entry.workspace))
      .map(entry => entry.title),
    ["Tab in 2"],
    "the other device archived the idle tab"
  );
  // Its next pass writes the tree's removal, as the sweep asks for one.
  await peer.sync(SYNC_DOCUMENT, Date.now());

  // This device's next pass merges it.
  await engine.sync(SYNC_DOCUMENT, Date.now());
  await within(archive.whenIdle(), 10_000, "archive going idle");
  const ours = (await archive.entries()).find(
    entry => entry.workspace === ids.workspaces[1]
  );
  const { panel, row } = await showArchivedTabs(ours.id, { all: true });
  Assert.equal(panel.list, "archived", "Archived Tabs is the list showing");
  Assert.ok(
    panel.querySelector(
      '#sval-history-lists > sval-choice-option[value="archived"]'
    ).checked,
    "and the switch says so"
  );
  Assert.ok(
    panel.querySelector("#sval-history-group-by").checkVisibility(),
    "with Group By, as History has"
  );
  Assert.equal(
    row.querySelector(".sval-history-title").textContent,
    "Tab in 2"
  );
  // A site's icon can be far larger than a favicon.
  Assert.equal(
    row.querySelector(".sval-history-icon").getBoundingClientRect().height,
    16,
    "its icon is drawn at favicon size"
  );
  Assert.ok(!row.hasAttribute("data-restored"), "not restored yet");

  const search = panel.searchField;
  await fieldDrawn(search);
  const listedTitles = () =>
    panel.rows.filter(each => each.type === "archived").map(each => each.title);
  const searchFor = async (text, listed, what) => {
    if (text) {
      await typeIntoField(search, text);
    } else {
      search.focus();
      await keyOn(search, "KEY_Escape", "the search field");
    }
    await TestUtils.waitForCondition(
      () =>
        panel.term === text.trim() &&
        listed === listedTitles().includes("Tab in 2"),
      what
    );
    await drawn(panel);
  };
  await searchFor(
    "nothing like it",
    false,
    "a search that matches no title hides it"
  );
  Assert.equal(
    panel.querySelector("#sval-history-empty").dataset.empty,
    "matches",
    "and says nothing matches"
  );
  await searchFor("TAB IN 2", true, "one that matches, in any case, shows it");
  await searchFor("", true, "no search lists it under its day again");
  // A search lists its rows flat until the list is read again under its
  // days, which draws each row anew under its day's key.
  const shown = await TestUtils.waitForCondition(
    () =>
      [...panel.querySelectorAll(".sval-history-row")].find(el =>
        el.dataset.key.endsWith(`/a:${ours.id}`)
      ),
    "the row is drawn under its day again"
  );

  // A click on the row brings the tab back in the Workspace it came from.
  const inWorkspace2 = async () => {
    const { nodes } = await engine.tree();
    return Object.values(nodes).some(
      node =>
        node.kind === "tab" && node.placement?.parent === ids.workspaces[1]
    );
  };
  Assert.ok(!(await inWorkspace2()), "Workspace 2 holds no tab before");
  await clickIn(shown);
  await TestUtils.waitForCondition(
    inWorkspace2,
    "the click brings the tab back into Workspace 2"
  );
  await quiet(engine, observer);

  await within(window.SvalSidebar.hide(), 10_000, "the sidebar closes");
});

add_task(async function a_click_restores_an_archived_tab_where_it_was() {
  const fixture = await withSwitcherTabs();
  const archive = await archiveFor(fixture);
  const url = "https://example.com/where-it-was";
  const [entryId] = await archive.importEntries([
    {
      title: "Where it was",
      url,
      workspace: fixture.ids.workspaces[0],
      workspaceName: "Workspace 1",
      closedAt: Date.now() - 1000,
    },
  ]);
  atTaskEnd(() => archive.forget(entry => entry.id === entryId));
  const { panel, row } = await showArchivedTabs(entryId);
  atTaskEnd(() => hideHistory());
  const windows = BrowserWindowTracker.orderedWindows.length;
  await clickIn(row);
  const tab = await TestUtils.waitForCondition(
    () =>
      gBrowser.tabs.find(
        each =>
          each.linkedBrowser.currentURI?.spec === url ||
          each.label === "Where it was"
      ),
    "the click brings the tab back in this window"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  Assert.equal(
    BrowserWindowTracker.orderedWindows.length,
    windows,
    "and opens no Peek"
  );
  await TestUtils.waitForCondition(
    () =>
      [...panel.querySelectorAll(".sval-history-row")]
        .find(el => el.dataset.key.endsWith(`a:${entryId}`))
        ?.hasAttribute("data-restored"),
    "the row says it was restored"
  );
});

add_task(async function open_in_this_workspace_restores_an_archived_tab_here() {
  const place = `Archived ${crypto.randomUUID().slice(0, 8)}`;
  const fixture = await withSwitcherTabs({ names: ["Workspace 1", place] });
  const { ids } = fixture;
  const archive = await archiveFor(fixture);
  const [entryId] = await archive.importEntries([
    {
      title: "From elsewhere",
      url: "https://example.com/from-elsewhere",
      workspace: ids.workspaces[1],
      workspaceName: place,
      closedAt: Date.now() - 1000,
    },
  ]);
  atTaskEnd(() => archive.forget(entry => entry.id === entryId));
  const { panel, row } = await showArchivedTabs(entryId, { all: true });
  atTaskEnd(() => hideHistory());
  const menu = await popupOpened(panel, "sval-history-row-menu", () => {
    for (const type of ["mousedown", "contextmenu"]) {
      EventUtils.synthesizeMouseAtCenter(
        row,
        { type, button: 2 },
        panel.documentGlobal
      );
    }
  });
  const there = menu.querySelector(
    '[data-sval-menu-id="sval-history-open-there"]'
  );
  Assert.equal(
    there.getAttribute("label"),
    `Open in ${place}`,
    "it offers the Workspace it came from"
  );
  const opened = BrowserTestUtils.waitForNewTab(
    gBrowser,
    "https://example.com/from-elsewhere"
  );
  await chooseMenuItem(
    menu.querySelector('[data-sval-menu-id="sval-history-open-here"]'),
    menu,
    "Open in This Workspace"
  );
  const tab = await within(opened, 10_000, "a tab on its page");
  expectOpened(tab);
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    ids.workspaces[0],
    "in the Workspace the window shows"
  );
  await TestUtils.waitForCondition(
    async () =>
      (await archive.entries()).find(entry => entry.id === entryId)?.restored,
    "and the entry is marked restored"
  );
});

add_task(async function another_devices_entry_at_a_file_offers_no_restore() {
  const fixture = await withSwitcherTabs();
  const { engine, observer, ids } = fixture;
  const archive = await archiveFor(fixture);
  await turnOnInSettings();
  await quiet(engine, observer);
  await engine.sync(SYNC_DOCUMENT, Date.now());

  // The other device: the same folder and key, its own archive and clock,
  // and a tab of its own at a file, which it archives with the idle one.
  const peerDevice = randomBytes(16);
  const peer = new SvalEngine({
    root: fixture.root,
    ...fixture.keys,
    deviceId: peerDevice,
  });
  const peerArchive = new SvalArchive({
    engine: peer,
    settings: await SvalLocalSettings.open(
      tempPath("sval-archive-peer-settings", ".json")
    ),
    // That device shows every tab but this task's idle one and its own
    // tab at a file.
    exempt: async () =>
      Object.entries((await peer.tree()).nodes)
        .filter(
          ([id, node]) => id !== ids.tabs[1] && node.content?.name !== "Notes"
        )
        .map(([id]) => id),
    now: () => Date.now() + WEEK_AHEAD_MS,
    timerNow: () => Date.now() + WEEK_AHEAD_MS,
    requestPass: () => {},
  });
  registerCleanupFunction(async () => {
    peerArchive.stop();
    await stopEngine(peer);
  });
  await peer.sync(SYNC_DOCUMENT, Date.now());
  // A device whose build syncs every address: it writes the tab at a file
  // without the mark that keeps it in its own copy, so its Archive entry
  // reaches this device unmarked, which only the reader refuses.
  await peer.post("mutate", [
    {
      kind: "addTab",
      parent: ids.workspaces[1],
      name: "Notes",
      url: "file:///Users/me/notes.html",
      local: false,
      now: Date.now(),
      deviceId: peerDevice,
    },
  ]);
  // That device sees its new tab, a week before its sweep.
  await peer.sync(SYNC_DOCUMENT, Date.now());
  await peerArchive.start();
  await passAndSweep(peer, peerArchive);
  await peer.sync(SYNC_DOCUMENT, Date.now());

  await engine.sync(SYNC_DOCUMENT, Date.now());
  await within(archive.whenIdle(), 10_000, "archive going idle");
  const entries = await archive.entries();
  const notes = entries.find(entry => entry.title === "Notes");
  Assert.ok(notes?.refused, "the file's entry is listed, refused");
  Assert.ok(!entries.find(entry => entry.title === "Tab in 2").refused);
  await Assert.rejects(
    archive.restore(notes.id, ids.workspaces[0]),
    err => err.code === "refused_entry",
    "and is not restored"
  );

  const { panel, row } = await showArchivedTabs(notes.id, { all: true });
  Assert.equal(
    row.getAttribute("draggable"),
    "false",
    "its row can't be dragged"
  );
  const menu = await popupOpened(panel, "sval-history-row-menu", () => {
    for (const type of ["mousedown", "contextmenu"]) {
      EventUtils.synthesizeMouseAtCenter(
        row,
        { type, button: 2 },
        panel.documentGlobal
      );
    }
  });
  for (const id of [
    "sval-history-open-here",
    "sval-history-open-there",
    "sval-history-open-peek",
    "sval-history-open-quick-peek",
    "sval-history-split",
  ]) {
    Assert.ok(
      menu.querySelector(`[data-sval-menu-id="${id}"]`).disabled,
      `and its menu offers no ${id}`
    );
  }
  await closePopup(menu);
  row.focus();
  await keyOn(row, "KEY_Enter", "the entry's row");
  await within(archive.whenIdle(), 10_000, "archive going idle");
  Assert.ok(
    !(await archive.entries()).find(entry => entry.id === notes.id).restored,
    "Enter on its row restores nothing"
  );
  const nodes = (await engine.tree()).nodes;
  Assert.ok(
    !Object.values(nodes).some(
      node => node.kind === "tab" && node.content.url?.startsWith("file:")
    ),
    "and no tab is made at its address"
  );
  await within(window.SvalSidebar.hide(), 10_000, "the sidebar closes");
});

add_task(async function a_private_window_offers_no_archive_and_adds_none() {
  const fixture = await withSwitcherTabs();
  const archive = await archiveFor(fixture, {
    now: () => Date.now() + WEEK_AHEAD_MS,
  });
  await turnOnInSettings();
  await quiet(fixture.engine, fixture.observer);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  const privateTab = await within(
    BrowserTestUtils.openNewForegroundTab(
      win.gBrowser,
      "data:text/html,%3Ctitle%3EPrivate%3C/title%3E"
    ),
    10_000,
    "a private tab"
  );
  Assert.ok(privateTab, "the private window has a tab of its own");
  Assert.ok(
    win.document.getElementById(ARCHIVE_MENU_ID).hidden,
    "its History menu has no Archive"
  );

  const panel = await showHistory(win);
  Assert.ok(
    !panel.querySelector("#sval-history-lists"),
    "and its History panel no Archived Tabs"
  );
  SvalHistorySidebar.showArchived(win);
  Assert.equal(panel.list, "history", "which nothing can show");
  await hideHistory(win);

  await passAndSweep(fixture.engine, archive);
  Assert.ok(
    (await archive.entries()).every(entry => entry.title !== "Private"),
    "a sweep archives nothing of a private window's"
  );
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the private window closing"
  );
});

/**
 * The Edit dialog's document, once its page's script has drawn it.
 *
 * The page's markup parses before its script fills in the archive choice on
 * `DOMContentLoaded`, so a control in the markup says nothing about whether
 * the dialog is drawn. `SubDialog`'s `_dialogReady` resolves after the
 * frame's load, by when that script has run.
 *
 * @returns {Promise<Document>}
 */
async function editDialog() {
  let dialog;
  await TestUtils.waitForCondition(
    () => (dialog = gDialogBox.dialog),
    "the Edit dialog opens"
  );
  await dialogShown(dialog, "the Edit dialog's load");
  return dialog._frame.contentDocument;
}

add_task(async function a_workspace_takes_its_own_choice_in_its_edit_dialog() {
  const fixture = await withSwitcherTabs();
  const [shown] = fixture.ids.workspaces;
  await turnOnInSettings();

  const edited = SvalPanel.run("edit", { id: shown });
  const doc = await editDialog();
  const field = doc.querySelector(".sval-nw-archive");
  Assert.ok(!field.hidden, "a workspace's dialog offers Archive idle tabs");
  const select = doc.querySelector(".sval-nw-archive-choice");
  await fieldDrawn(select);
  const options = [...fieldInner(select).options];
  Assert.deepEqual(
    options.map(option => option.value),
    ["", "12h", "24h", "7d", "30d", "never"],
    "the global choice first, then each time and Never"
  );
  const sevenDays = options.find(option => option.value === "7d");
  Assert.ok(
    options[0].textContent.includes(sevenDays.textContent),
    "the default option names the global choice"
  );
  Assert.equal(select.value, "", "following the default");
  await pickOption(select, "30d");
  doc.querySelector(".sval-nw-create").click();
  await within(edited, 10_000, "the edit being saved");
  Assert.equal(
    (await fixture.engine.tree()).nodes[shown].lifecycle?.auto_archive,
    "30d",
    "the workspace archives after 30 days of its own"
  );
});

/**
 * When `id`'s node was last touched, as the engine holds it.
 *
 * @param {SvalEngine} engine
 * @param {string} id
 * @returns {Promise<number>}
 */
async function touchedAt(engine, id) {
  return (await engine.tree()).nodes[id]?.touched_at ?? 0;
}

add_task(async function a_tab_the_user_goes_to_is_marked_used() {
  const fixture = await withSwitcherTabs();
  const { engine, observer } = fixture;
  const second = BrowserTestUtils.addTab(
    gBrowser,
    "data:text/html,%3Ctitle%3ESecond%3C/title%3E"
  );
  await quiet(engine, observer);
  const [shownId, secondId] = [
    taggedId(gBrowser.selectedTab),
    taggedId(second),
  ];
  Assert.equal(await touchedAt(engine, secondId), 0, "never used yet");

  // Ctrl+Tab, the key for the tab used last, which a tab opened beside this
  // one is (`SvalCtrlTab`). It selects as Ctrl comes up.
  const handled = [];
  const listen = () =>
    handled.push(
      window.windowUtils.isHandlingUserInput || SvalCtrlTab.of(window).selecting
    );
  gBrowser.tabContainer.addEventListener("TabSelect", listen);
  const selected = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabSelect"
  );
  EventUtils.synthesizeKey("VK_TAB", { ctrlKey: true });
  EventUtils.synthesizeKey("VK_CONTROL", { type: "keyup" });
  await within(selected, 10_000, "Ctrl+Tab's selection");
  Assert.equal(gBrowser.selectedTab, second, "Ctrl+Tab went to the new tab");
  Assert.deepEqual(handled, [true], "as the user's own input");
  await TestUtils.waitForCondition(
    async () => (await touchedAt(engine, secondId)) > 0,
    "the tab Ctrl+Tab went to is marked used"
  );

  // A click on the panel's row for the first tab.
  handled.length = 0;
  const row = SvalPanel._els.tree.querySelector(`[data-node-id="${shownId}"]`);
  const back = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabSelect"
  );
  await clickOn(row, "the row");
  await within(back, 10_000, "the row click's selection");
  gBrowser.tabContainer.removeEventListener("TabSelect", listen);
  Assert.deepEqual(
    handled,
    [false],
    "a row selects its tab after an await, so the panel marks the use itself"
  );
  await TestUtils.waitForCondition(
    async () => (await touchedAt(engine, shownId)) > 0,
    "the tab whose row was clicked is marked used"
  );

  BrowserTestUtils.removeTab(second);
  await quiet(engine, observer);
});

add_task(async function a_click_in_the_shown_page_marks_its_tab_used() {
  const { engine, observer } = await withSwitcherTabs();
  // Opened by the test, the tab is selected with no input of the user's, so
  // nothing has marked it used.
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "data:text/html,%3Ctitle%3EReading%3C/title%3E%3Cp%3Etext"
    ),
    10_000,
    "the tab opening"
  );
  await quiet(engine, observer);
  const id = taggedId(tab);
  Assert.equal(await touchedAt(engine, id), 0, "never used yet");

  // A press the platform delivers, as a person's click arrives, reaches the
  // parent before the page's process. It lands on the page's `<browser>`,
  // which is no control and has no accessible of its own to operate.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  atTaskEnd(() => AccessibilityUtils.resetEnv());
  await moveWindowOnScreen();
  const rect = tab.linkedBrowser.getBoundingClientRect();
  const point = {
    screenX: window.mozInnerScreenX + rect.left + rect.width / 2,
    screenY: window.mozInnerScreenY + rect.top + rect.height / 2,
  };
  await nativeMouse({
    type: "mousemove",
    target: tab.linkedBrowser,
    ...point,
    eventTargetToListen: window,
  });
  for (const type of ["mousedown", "mouseup"]) {
    await nativeMouse({ type, target: tab.linkedBrowser, ...point });
  }
  await TestUtils.waitForCondition(
    async () => (await touchedAt(engine, id)) > 0,
    "the tab clicked in is marked used"
  );

  BrowserTestUtils.removeTab(tab);
  await quiet(engine, observer);
});

add_task(async function a_tab_passed_on_the_way_to_another_is_not_used() {
  const { engine, observer } = await withSwitcherTabs();
  const second = BrowserTestUtils.addTab(
    gBrowser,
    "data:text/html,%3Ctitle%3ESecond%3C/title%3E"
  );
  await quiet(engine, observer);
  const [shownId, secondId] = [
    taggedId(gBrowser.selectedTab),
    taggedId(second),
  ];
  Assert.equal(await touchedAt(engine, shownId), 0, "never used yet");

  // Ctrl+Tab to the new tab and straight back, as a person who overshoots.
  for (const to of [second, gBrowser.selectedTab]) {
    const selected = BrowserTestUtils.waitForEvent(
      gBrowser.tabContainer,
      "TabSelect"
    );
    EventUtils.synthesizeKey("VK_TAB", { ctrlKey: true });
    EventUtils.synthesizeKey("VK_CONTROL", { type: "keyup" });
    await within(selected, 10_000, "Ctrl+Tab's selection");
    Assert.equal(gBrowser.selectedTab, to, "Ctrl+Tab went where expected");
  }

  // The tab returned to is marked once it has been shown long enough, which
  // is later than the tab passed would have been.
  await TestUtils.waitForCondition(
    async () => (await touchedAt(engine, shownId)) > 0,
    "the tab returned to is marked used"
  );
  Assert.equal(
    await touchedAt(engine, secondId),
    0,
    "the tab passed on the way is not"
  );

  BrowserTestUtils.removeTab(second);
  await quiet(engine, observer);
});
