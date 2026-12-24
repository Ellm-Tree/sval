/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The session file a launch reads, and the backup it falls back to when a
 * crash left the file unreadable.
 */

const { SvalSessionFile } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionFile.sys.mjs"
);
const { forgetInState } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs"
);
const { CURRENT_WORKSPACE_KEY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);

do_get_profile();

const FILE = PathUtils.join(PathUtils.profileDir, "sval-session.jsonlz4");
const BACKUP = PathUtils.join(
  PathUtils.profileDir,
  "sval-session-backup.jsonlz4"
);

const FIREFOX_FILE = PathUtils.join(
  PathUtils.profileDir,
  "sessionstore.jsonlz4"
);
const FIREFOX_BACKUPS = PathUtils.join(
  PathUtils.profileDir,
  "sessionstore-backups"
);

/** Removes Sval's session files and Firefox's, as a new profile has none. */
async function removeBoth() {
  await IOUtils.remove(FILE, { ignoreAbsent: true });
  await IOUtils.remove(BACKUP, { ignoreAbsent: true });
  await IOUtils.remove(FIREFOX_FILE, { ignoreAbsent: true });
  await IOUtils.remove(FIREFOX_BACKUPS, {
    ignoreAbsent: true,
    recursive: true,
  });
}

add_task(async function a_launch_reads_the_last_write() {
  await removeBoth();
  Assert.equal(await SvalSessionFile.read(), null, "no file reads as none");
  await SvalSessionFile.write({ windows: [{ values: { n: "1" } }] });
  await SvalSessionFile.write({ windows: [{ values: { n: "2" } }] });
  const read = await SvalSessionFile.read();
  Assert.equal(read.from, "file", "the file is read");
  Assert.equal(read.state.windows[0].values.n, "2", "as last written");
});

add_task(async function a_crash_recovers_from_the_backup() {
  await removeBoth();
  await SvalSessionFile.write({ windows: [{ values: { n: "1" } }] });
  await SvalSessionFile.write({ windows: [{ values: { n: "2" } }] });
  // What a crash in the middle of the disk's own write can leave.
  await IOUtils.writeUTF8(FILE, "not a session");
  const read = await SvalSessionFile.read();
  Assert.equal(read.from, "backup", "the backup is read");
  Assert.equal(read.state.windows[0].values.n, "1", "the write before");

  await IOUtils.remove(FILE);
  Assert.equal(
    (await SvalSessionFile.read()).from,
    "backup",
    "a missing file reads the backup too"
  );
});

/**
 * Writes `session` where Firefox's session store keeps it, as a Sval build
 * with that store left the profile.
 *
 * @param {object} session
 * @param {string[]} [parts] The file's path in the profile.
 */
async function writeFirefoxSession(session, parts = ["sessionstore.jsonlz4"]) {
  const path = PathUtils.join(PathUtils.profileDir, ...parts);
  await IOUtils.makeDirectory(PathUtils.parent(path));
  await IOUtils.writeJSON(path, session, { compress: true });
}

/** A Firefox session a Sval build with Firefox's session store wrote. */
function firefoxSession() {
  const page = (id, url) => ({
    entries: [
      { url: `${url}/first`, title: "First" },
      { url, title: "Second" },
    ],
    index: 2,
    formdata: { id: { note: "Dear team," } },
    extData: id ? { "sval-node-id": id } : {},
  });
  return {
    windows: [
      {
        tabs: [
          { ...page("pin", "https://pin.example"), pinned: true },
          page("a", "https://a.example"),
          page(null, "https://unfiled.example"),
        ],
        selected: 2,
        extData: { [CURRENT_WORKSPACE_KEY]: "work" },
        _closedTabs: [
          { state: page("c", "https://closed.example"), closedId: 7, pos: 1 },
        ],
        width: 1200,
        height: 800,
        screenX: 40,
        screenY: 30,
        sizemode: "normal",
        sidebar: { command: "sval-history", width: 300 },
      },
      { tabs: [page("p", "https://private.example")], isPrivate: true },
    ],
    _closedWindows: [
      {
        tabs: [page("w", "https://window.example")],
        selected: 1,
        extData: { [CURRENT_WORKSPACE_KEY]: "home" },
        _closedTabs: [],
        closedAt: 1000,
        title: "Window",
      },
      { tabs: [page("x", "https://none.example")], extData: {}, closedAt: 2 },
    ],
    cookies: [{ host: "a.example", name: "session", value: "1" }],
  };
}

add_task(async function an_upgrade_carries_over_the_previous_session() {
  await removeBoth();
  await writeFirefoxSession(firefoxSession());

  const read = await SvalSessionFile.read();
  Assert.equal(read.from, "firefox", "the previous session is read");
  const { windows, closedWindows, pages, cookies } = read.state;
  Assert.equal(windows.length, 1, "with its window, the private one left out");
  const [win] = windows;
  Assert.equal(
    win.values[CURRENT_WORKSPACE_KEY],
    "work",
    "the window shows its Workspace"
  );
  Assert.deepEqual(
    [win.width, win.height, win.screenX, win.screenY, win.sizemode],
    [1200, 800, 40, 30, "normal"],
    "in its place"
  );
  Assert.deepEqual(win.sidebar, { command: "sval-history" }, "and sidebar");
  Assert.equal(win.closedTabs.length, 1, "it keeps its closed tab");
  Assert.ok(!("closedId" in win.closedTabs[0]), "which gets a new id");
  Assert.deepEqual(
    Object.keys(pages).sort(),
    ["a", "w", "x"],
    "each filed tab keeps its page, a pin's tab none"
  );
  Assert.equal(pages.a.index, 2, "with its history");
  Assert.equal(pages.a.formdata.id.note, "Dear team,", "and the text typed");
  Assert.equal(
    closedWindows.length,
    1,
    "a closed window that showed a Workspace comes back"
  );
  Assert.equal(closedWindows[0].title, "Window", "with its title");
  Assert.equal(cookies.length, 1, "and the session's cookies");
});

add_task(async function an_upgrade_reads_the_files_in_firefoxs_order() {
  await removeBoth();
  const named = name => ({ windows: [{ tabs: [], extData: { name } }] });
  await writeFirefoxSession(named("recovery"), [
    "sessionstore-backups",
    "recovery.jsonlz4",
  ]);
  let read = await SvalSessionFile.read();
  Assert.equal(
    read.state.windows[0].values.name,
    "recovery",
    "a crash's recovery file is read"
  );
  await writeFirefoxSession(named("clean"));
  read = await SvalSessionFile.read();
  Assert.equal(
    read.state.windows[0].values.name,
    "clean",
    "the file a clean quit wrote comes first"
  );
});

/**
 * Dates each of Firefox's session files `days` days back, as a profile last
 * run that long ago by a build with Firefox's session store leaves them.
 *
 * @param {number} days
 */
async function ageFirefoxSession(days) {
  const at = Date.now() - days * 24 * 60 * 60 * 1000;
  for (const path of [
    FIREFOX_FILE,
    PathUtils.join(FIREFOX_BACKUPS, "recovery.jsonlz4"),
  ]) {
    if (await IOUtils.exists(path)) {
      await IOUtils.setModificationTime(path, at);
    }
  }
}

add_task(async function sval_s_own_newer_file_wins_over_the_previous_session() {
  await removeBoth();
  await writeFirefoxSession(firefoxSession());
  await ageFirefoxSession(1);
  await SvalSessionFile.write({ windows: [{ values: { n: "sval" } }] });
  const read = await SvalSessionFile.read();
  Assert.equal(read.from, "file", "Sval's file is read");
  Assert.equal(read.state.windows[0].values.n, "sval", "as written");
});

add_task(async function a_write_keeps_the_previous_session_for_14_days() {
  await removeBoth();
  await writeFirefoxSession(firefoxSession());
  await writeFirefoxSession(firefoxSession(), [
    "sessionstore-backups",
    "recovery.jsonlz4",
  ]);
  const read = await SvalSessionFile.read();
  await ageFirefoxSession(13);
  await SvalSessionFile.write(read.state);
  Assert.ok(
    await IOUtils.exists(FIREFOX_FILE),
    "the old file stays for a return to the previous build"
  );
  Assert.equal((await SvalSessionFile.read()).from, "file", "Sval's is read");

  await ageFirefoxSession(15);
  await SvalSessionFile.write(read.state);
  Assert.ok(!(await IOUtils.exists(FIREFOX_FILE)), "once 14 days old it goes");
  Assert.ok(!(await IOUtils.exists(FIREFOX_BACKUPS)), "and so do its backups");
});

add_task(async function a_purge_removes_the_previous_session() {
  await removeBoth();
  await writeFirefoxSession(firefoxSession());
  const read = await SvalSessionFile.read();
  await ageFirefoxSession(1);
  await SvalSessionFile.write(read.state, { dropBackup: true });
  Assert.ok(
    !(await IOUtils.exists(FIREFOX_FILE)),
    "Forget and Clear Recent History leave no old copy"
  );
  Assert.equal((await SvalSessionFile.read()).from, "file", "Sval's is read");
});

add_task(async function a_return_from_the_previous_build_carries_over_again() {
  await removeBoth();
  await SvalSessionFile.write({ windows: [{ values: { n: "before" } }] });
  await IOUtils.setModificationTime(FILE, Date.now() - 60 * 60 * 1000);
  await writeFirefoxSession(firefoxSession());
  const read = await SvalSessionFile.read();
  Assert.equal(
    read.from,
    "firefox",
    "the session the previous build wrote since is carried over"
  );
  Assert.equal(
    read.state.windows[0].values[CURRENT_WORKSPACE_KEY],
    "work",
    "with its windows"
  );
});

add_task(async function a_purge_leaves_neither_file() {
  await SvalSessionFile.write({ windows: [] });
  await SvalSessionFile.write({ windows: [] });
  await removeBoth();
  Assert.equal(await SvalSessionFile.read(), null, "nothing is left to read");
});

add_task(async function a_launch_leaves_out_an_agents_window() {
  const { SvalSessionStore } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs"
  );
  const { AGENT_WINDOW_KEY } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
  );
  const { within } = ChromeUtils.importESModule(
    "resource://testing-common/SvalTestWait.sys.mjs"
  );
  await removeBoth();
  await SvalSessionFile.write({
    windows: [
      { values: { n: "agent", [AGENT_WINDOW_KEY]: "1" } },
      { values: { n: "user" } },
    ],
  });
  SvalSessionStore.init();
  await within(
    SvalSessionStore.promiseInitialized,
    10_000,
    "the session's read"
  );
  Assert.equal(
    SvalSessionStore.willOverrideHomepage,
    true,
    "the user's window comes back"
  );
  // No window takes the session here, so the write keeps the windows the
  // launch would bring back.
  await SvalSessionStore.saveForTests();
  const { state } = await SvalSessionFile.read();
  Assert.deepEqual(
    state.windows.map(record => record.values.n),
    ["user"],
    "the agent's window is not among them"
  );
});

add_task(async function a_purge_after_the_quit_write_keeps_the_windows() {
  await removeBoth();
  const page = (url, userContextId = 0) => ({
    entries: [{ url }],
    index: 1,
    userContextId,
  });
  // The session the quit wrote, as the store keeps it once its windows close.
  const state = {
    windows: [
      {
        values: { [CURRENT_WORKSPACE_KEY]: "w" },
      },
    ],
    closedTabs: [
      { state: page("https://kept.example/") },
      { state: page("https://jar.example/", 7) },
    ],
    closedWindows: [
      {
        values: { [CURRENT_WORKSPACE_KEY]: "w" },
        tabs: [page("https://jar.example/a", 7)],
      },
      {
        values: { [CURRENT_WORKSPACE_KEY]: "w" },
        tabs: [
          page("https://kept.example/b"),
          page("https://jar.example/c", 7),
        ],
      },
    ],
    pages: { a: page("https://kept.example/"), b: page("https://x/", 7) },
    cookies: [],
    devtools: {},
  };
  forgetInState(state, tab => (tab?.userContextId || 0) == 7);
  await SvalSessionFile.write(state, { dropBackup: true });
  const read = (await SvalSessionFile.read()).state;

  Assert.equal(read.windows.length, 1, "the window the quit wrote stays");
  Assert.deepEqual(
    read.closedTabs.map(tab => tab.state.entries[0].url),
    ["https://kept.example/"],
    "only the jar's closed tab goes"
  );
  Assert.equal(
    read.closedWindows.length,
    1,
    "a closed window left with nothing goes"
  );
  Assert.equal(read.closedWindows[0].tabs.length, 1, "its jar's tab goes");
  Assert.deepEqual(Object.keys(read.pages), ["a"], "the jar's page goes");
  Assert.ok(!(await IOUtils.exists(BACKUP)), "no backup holds what went");
});
