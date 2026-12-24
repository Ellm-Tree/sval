/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Sval's session store across a launch: what it writes for a window and its
 * tabs' pages, and what a launch makes of that. A launch reads the profile's
 * file (`SvalSessionFile`), takes its page records and opens a window for
 * each saved window, which is what these tasks do with the file a save wrote.
 */

const { SvalTabs } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTabs.sys.mjs"
);
const { SvalSessionFile } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionFile.sys.mjs"
);
const { CURRENT_WORKSPACE_KEY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

const INPUT = ROOT + "sval_agent_input.html";
const SECOND = INPUT + "?second";

/** Forgets every closed window now and when the task ends. */
function forgetClosedWindows() {
  const forget = () => {
    for (const { closedId } of SvalSessionStore.getClosedWindowData()) {
      SvalSessionStore.forgetClosedWindowById(closedId);
    }
  };
  forget();
  atTaskEnd(forget);
}

async function openWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a new window's opening"
  );
  expectWorkspaceTabs(win);
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "its closing");
    }
  });
  await within(win.SvalPanel.started, 20_000, "the window's startup");
  return win;
}

/**
 * Opens `win` on the page, then the page again at another address, types
 * into its field and scrolls it, and waits for the store to hold all three.
 *
 * @param {Window} win
 * @returns {Promise<object>} the tab.
 */
async function aTabWithPageState(win) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, INPUT),
    10_000,
    "the page's load"
  );
  const browser = tab.linkedBrowser;
  const second = BrowserTestUtils.browserLoaded(browser, false, SECOND);
  BrowserTestUtils.startLoadingURIString(browser, SECOND);
  await within(second, 10_000, "the second page's load");
  await within(
    SpecialPowers.spawn(browser, [], async () => {
      const field = content.document.getElementById("field");
      field.value = "typed";
      field.dispatchEvent(new content.Event("input", { bubbles: true }));
      const scrolled = new Promise(resolve =>
        content.addEventListener("scroll", resolve, { once: true })
      );
      content.scrollTo(0, 1200);
      await scrolled;
    }),
    10_000,
    "typing and scrolling"
  );
  await within(TabStateFlusher.flush(browser), 10_000, "the tab's flush");
  await within(win.SvalPanel.observer.settled(), 10_000, "observer settling");
  return tab;
}

/**
 * Writes the session and reads it back as a launch reads it.
 *
 * @returns {Promise<object>} the saved state.
 */
async function saved() {
  await within(SvalSessionStore.saveForTests(), 10_000, "the session's write");
  const read = await within(SvalSessionFile.read(), 10_000, "the read");
  Assert.equal(read?.from, "file", "the session is read from its file");
  return read.state;
}

/**
 * Opens a window for a saved window's record, as a launch opens every saved
 * window, once the store holds the file's page records.
 *
 * @param {object} state The saved state.
 * @param {object} record One of its windows.
 * @returns {Promise<Window>}
 */
async function launchWindow(state, record) {
  SvalSessionStore.takeStateForTests({ pages: state.pages });
  const opening = BrowserTestUtils.waitForNewWindow();
  SvalSessionStore.openWindowForTests(record);
  const win = await within(opening, 10_000, "the saved window's opening");
  expectWorkspaceTabs(win);
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "its closing");
    }
  });
  await within(win.SvalPanel.started, 20_000, "the window's startup");
  await within(win.SvalPanel.observer.settled(), 10_000, "observer settling");
  return win;
}

/** Forgets the closed tabs every window the session saves shares. */
function forgetClosedTabs() {
  while (SvalSessionStore.getClosedTabCountForWindow(window)) {
    SvalSessionStore.forgetClosedTab(window, 0);
  }
}

add_task(
  async function a_launch_brings_back_the_window_its_workspace_and_pages() {
    forgetClosedWindows();
    const win = await openWindow();
    const workspace = SvalWindowWorkspace.of(win).id;
    const tab = await aTabWithPageState(win);
    const id = taggedId(tab);
    Assert.ok(id, "the tab is filed");

    const state = await saved();
    const record = state.windows.find(
      w => w.values[CURRENT_WORKSPACE_KEY] === workspace
    );
    Assert.ok(
      record,
      "the session holds the window and the workspace it shows"
    );
    const page = state.pages[id];
    Assert.equal(page?.entries.length, 2, "and the tab's whole history");
    Assert.equal(page.formdata?.id?.field, "typed", "what was typed into it");
    Assert.ok(page.scroll, "and where it was scrolled to");

    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the window closing"
    );
    const back = await launchWindow(state, record);
    Assert.equal(
      SvalWindowWorkspace.of(back).id,
      workspace,
      "the window comes back on its workspace"
    );
    const maximized = back.windowState == back.STATE_MAXIMIZED;
    Assert.equal(
      maximized,
      record.sizemode == "maximized",
      "the window comes back maximized as it was, or not"
    );
    if (!maximized) {
      sameLength(back.outerWidth, record.width, "the window's width");
      sameLength(back.outerHeight, record.height, "the window's height");
    }
    const restored = back.gBrowser.tabs.find(t => taggedId(t) === id);
    Assert.ok(restored, "the tab comes back for its node");
    await selectTab(restored);
    await within(
      pageReady(restored.linkedBrowser, SECOND),
      10_000,
      "the restored page"
    );
    Assert.ok(restored.linkedBrowser.canGoBack, "with its history behind it");
    const [value, scrolled] = await within(
      SpecialPowers.spawn(restored.linkedBrowser, [], async () => {
        const field = content.document.getElementById("field");
        await ContentTaskUtils.waitForCondition(
          () => field.value === "typed" && content.scrollY > 0,
          "the restored form data and scroll"
        );
        return [field.value, content.scrollY];
      }),
      10_000,
      "the page's form data and scroll"
    );
    Assert.equal(value, "typed", "its typed text");
    Assert.greater(scrolled, 0, "and its scroll");
  }
);

add_task(async function undo_close_tab_reaches_across_a_launch() {
  forgetClosedWindows();
  forgetClosedTabs();
  const win = await openWindow();
  const workspace = SvalWindowWorkspace.of(win).id;
  const tab = await aTabWithPageState(win);
  // A tab of the workspace stays, so closing the page closes no window.
  await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, INPUT + "?stays"),
    10_000,
    "another page's load"
  );
  const closing = TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(win) == 1,
    "the closed tab is kept"
  );
  win.gBrowser.removeTab(tab);
  await within(closing, 10_000, "the closed tab");

  const state = await saved();
  const record = state.windows.find(
    w => w.values[CURRENT_WORKSPACE_KEY] === workspace
  );
  Assert.equal(state.closedTabs.length, 1, "the session keeps the closed tab");

  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  forgetClosedTabs();
  SvalSessionStore.takeStateForTests({ closedTabs: state.closedTabs });
  const back = await launchWindow(state, record);
  Assert.equal(
    SvalSessionStore.getClosedTabCountForWindow(back),
    1,
    "the closed tab comes back"
  );
  const reopened = SvalSessionStore.undoCloseTab(back, 0, back);
  expectOpened(reopened);
  await within(
    pageReady(reopened.linkedBrowser, SECOND),
    10_000,
    "the reopened page"
  );
  Assert.ok(reopened.linkedBrowser.canGoBack, "with its history");
});

add_task(async function a_private_window_is_never_written() {
  const url = `${INPUT}?private=${crypto.randomUUID()}`;
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    10_000,
    "a private window's opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "its closing")
  );
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, url),
    10_000,
    "the private page's load"
  );
  await within(TabStateFlusher.flush(tab.linkedBrowser), 10_000, "its flush");
  const closing = TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(win) == 1,
    "the private window keeps its closed tab"
  );
  win.gBrowser.removeTab(tab);
  await within(closing, 10_000, "the closed tab");

  const state = await saved();
  Assert.ok(
    !JSON.stringify(state).includes(url),
    "neither the page nor its closed tab is in the file"
  );
});

const BACKUP = PathUtils.join(
  PathUtils.profileDir,
  "sval-session-backup.jsonlz4"
);

/**
 * Tab nodes of a workspace no window shows, so the store keeps their page
 * state as it keeps a released tab's.
 *
 * @param {number} count
 * @returns {Promise<string[]>} their ids.
 */
async function nodesNoWindowShows(count) {
  const { engine } = SvalPanel;
  const workspace = await engine.mutate({
    kind: "addWorkspace",
    name: "",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const ids = [];
  for (let i = 0; i < count; i++) {
    ids.push(
      await engine.mutate({
        kind: "addTab",
        parent: workspace,
        name: "Kept",
        url: `${INPUT}?kept=${i}`,
        id: crypto.randomUUID(),
        now: Date.now(),
      })
    );
  }
  // The store judges which nodes are gone from the tree as last read.
  await engine.tree();
  return ids;
}

/**
 * A page state at `url` in jar `userContextId`, as the store keeps one.
 *
 * @param {string} url
 * @param {number} userContextId
 * @returns {object}
 */
function pageAt(url, userContextId) {
  return {
    entries: [{ url, triggeringPrincipal_base64: "" }],
    index: 1,
    userContextId,
  };
}

/**
 * What the session file and its backup hold once every write queued so far
 * has run, as text.
 *
 * @returns {Promise<string>}
 */
async function onDisk() {
  const read = await within(SvalSessionFile.read(), 10_000, "the file's read");
  const backup = (await IOUtils.exists(BACKUP))
    ? await IOUtils.readJSON(BACKUP, { decompress: true })
    : null;
  return JSON.stringify([read?.state ?? null, backup]);
}

add_task(async function clearing_a_jars_data_leaves_none_of_its_pages() {
  forgetClosedWindows();
  const JAR = 7;
  const mark = crypto.randomUUID();
  const kept = `${INPUT}?jar-kept=${mark}`;
  const gone = `${INPUT}?jar-gone=${mark}`;
  const [inJar, outside] = await nodesNoWindowShows(2);
  SvalSessionStore.takeStateForTests({
    pages: { [inJar]: pageAt(gone, JAR), [outside]: pageAt(kept, 0) },
    closedWindows: [
      {
        values: {},
        closedAt: Date.now(),
        tabs: [pageAt(gone, JAR)],
        closedTabs: [{ state: pageAt(gone, JAR), title: "", closedAt: 1 }],
      },
    ],
  });
  // Written with the jar's pages, so the backup holds them too.
  await within(SvalSessionStore.saveForTests(), 10_000, "a write");
  await within(SvalSessionStore.saveForTests(), 10_000, "another write");
  Assert.ok((await onDisk()).includes(gone), "the file holds the jar's pages");

  Services.obs.notifyObservers(
    null,
    "clear-origin-attributes-data",
    JSON.stringify({ userContextId: JAR })
  );
  Assert.equal(
    SvalSessionStore.getClosedWindowCount(),
    0,
    "a closed window left with nothing of its own goes"
  );
  Assert.ok(
    !JSON.stringify(SvalSessionStore.getClosedWindowData()).includes(gone),
    "no closed window holds the jar's page"
  );
  Assert.equal(
    SvalSessionStore.pageFor(inJar, gone, JAR),
    null,
    "nor does the store keep its page state"
  );
  const disk = await onDisk();
  Assert.ok(!disk.includes(gone), "neither the file nor its backup holds it");
  Assert.ok(disk.includes(kept), "another jar's page stays");
});

add_task(async function clearing_history_leaves_no_page_and_no_closed_tab() {
  forgetClosedWindows();
  const mark = crypto.randomUUID();
  const page = `${INPUT}?purged=${mark}`;
  forgetClosedTabs();
  const win = await openWindow();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, page),
    10_000,
    "the page's load"
  );
  await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, INPUT + "?stays"),
    10_000,
    "another page's load"
  );
  const closing = TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(win) == 1,
    "the closed tab is kept"
  );
  win.gBrowser.removeTab(tab);
  await within(closing, 10_000, "the closed tab");
  const [kept] = await nodesNoWindowShows(1);
  SvalSessionStore.takeStateForTests({
    pages: { [kept]: pageAt(page, 0) },
    closedWindows: [
      {
        values: {},
        closedAt: Date.now(),
        tabs: [pageAt(page, 0)],
        closedTabs: [],
      },
    ],
  });
  await within(SvalSessionStore.saveForTests(), 10_000, "a write");
  await within(SvalSessionStore.saveForTests(), 10_000, "another write");
  Assert.ok((await onDisk()).includes(page), "the file holds the page");

  Services.obs.notifyObservers(null, "browser:purge-session-history");
  Assert.equal(
    SvalSessionStore.getClosedTabCountForWindow(win),
    0,
    "no closed tab is left"
  );
  Assert.equal(
    SvalSessionStore.getClosedWindowCount(),
    0,
    "nor any closed window"
  );
  Assert.equal(
    SvalSessionStore.pageFor(kept, page, 0),
    null,
    "nor the page state of a tab no window holds"
  );
  Assert.ok(
    !(await onDisk()).includes(page),
    "neither the file nor its backup holds the page"
  );
});

add_task(async function a_file_with_closed_tabs_in_its_windows_keeps_them() {
  forgetClosedWindows();
  forgetClosedTabs();
  atTaskEnd(() => {
    forgetClosedWindows();
    forgetClosedTabs();
  });
  const workspace = SvalWindowWorkspace.of(window).id;
  const url = `${INPUT}?in-a-closed-window=${crypto.randomUUID()}`;
  const latest = `${INPUT}?in-the-list=${crypto.randomUUID()}`;
  const closed = (page, closedAt) => ({
    state: pageAt(page, 0),
    title: "",
    closedAt,
  });
  SvalSessionStore.takeStateForTests({
    closedTabs: [closed(latest, 2)],
    closedWindows: [
      {
        values: { [CURRENT_WORKSPACE_KEY]: workspace },
        closedAt: 1,
        tabs: [],
        closedTabs: [closed(url, 1)],
      },
    ],
  });
  const tabs = SvalSessionStore.getClosedTabDataForWindow(window);
  Assert.deepEqual(
    tabs.map(tab => tab.state.entries.at(-1).url),
    [latest, url],
    "the closed window's closed tab joins the list, the latest first"
  );
  Assert.equal(
    tabs[1].state.extData[SvalTabs.FORMER_WORKSPACE_KEY],
    workspace,
    "and belongs to the Workspace its window showed"
  );
});

const { UNSAVED_KEY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs"
);

add_task(async function an_unsaved_window_keeps_its_closed_tabs_to_itself() {
  const win = await openWindow();
  SvalSessionStore.setCustomWindowValue(win, UNSAVED_KEY, "1");
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      win.gBrowser,
      `${INPUT}?unsaved=${crypto.randomUUID()}`
    ),
    10_000,
    "the page's load"
  );
  await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, INPUT + "?stays"),
    10_000,
    "another page's load"
  );
  const closing = TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(win) == 1,
    "the closed tab is kept"
  );
  win.gBrowser.removeTab(tab);
  await within(closing, 10_000, "the closed tab");
  const [{ closedId }] = SvalSessionStore.getClosedTabDataForWindow(win);

  Assert.equal(
    SvalSessionStore.getWindowForTabClosedId(closedId, true),
    undefined,
    "no other window finds the closed tab"
  );
  Assert.ok(
    !SvalSessionStore.getClosedTabData(window).some(
      entry => entry.closedId == closedId
    ),
    "nor lists it"
  );
  Assert.equal(
    SvalSessionStore.undoCloseById(closedId, true, window),
    undefined,
    "nor reopens it"
  );
  Assert.equal(
    SvalSessionStore.getClosedTabCountForWindow(win),
    1,
    "the window keeps it for itself"
  );
});

/**
 * A launch whose saved session no window has taken yet, for one task.
 *
 * @returns {Promise<void>}
 */
async function aLaunchNotYetTaken() {
  const workspace = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  SvalSessionStore.relaunchForTests([
    { values: { [CURRENT_WORKSPACE_KEY]: workspace }, closedTabs: [] },
  ]);
  atTaskEnd(() => SvalSessionStore.relaunchForTests(null));
}

add_task(async function a_window_marked_unsaved_as_it_opens_takes_no_session() {
  await aLaunchNotYetTaken();
  // As a WebDriver client's window is marked, before the store tracks it.
  const mark = subject => SvalSessionStore.markUnsaved(subject);
  Services.obs.addObserver(mark, "domwindowopened");
  let unsaved;
  try {
    unsaved = await openWindow();
  } finally {
    Services.obs.removeObserver(mark, "domwindowopened");
  }
  Assert.equal(
    SvalSessionStore.getCustomWindowValue(unsaved, UNSAVED_KEY),
    "1",
    "the window is unsaved from the start"
  );
  Assert.strictEqual(
    SvalSessionStore.willOverrideHomepage,
    true,
    "and the saved session waits for the user's window"
  );
  await openWindow();
  Assert.strictEqual(
    SvalSessionStore.willOverrideHomepage,
    false,
    "which takes it"
  );
});

add_task(async function a_window_marked_unsaved_later_gives_the_session_back() {
  await aLaunchNotYetTaken();
  const opening = BrowserTestUtils.waitForNewWindow();
  OpenBrowserWindow();
  const win = await within(opening, 10_000, "the window's opening");
  expectWorkspaceTabs(win);
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "its closing");
    }
  });
  Assert.strictEqual(
    SvalSessionStore.willOverrideHomepage,
    false,
    "the window takes the saved session"
  );
  SvalSessionStore.setCustomWindowValue(win, UNSAVED_KEY, "1");
  Assert.strictEqual(
    SvalSessionStore.willOverrideHomepage,
    true,
    "and gives it back once it is marked unsaved"
  );
  await within(win.SvalPanel.started, 20_000, "the window's startup");
});

add_task(async function the_dock_icon_brings_back_the_last_closed_window() {
  forgetClosedWindows();
  const win = await openWindow();
  const workspace = SvalWindowWorkspace.of(win).id;
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, INPUT),
    10_000,
    "the page's load"
  );
  await within(win.SvalPanel.observer.settled(), 10_000, "observer settling");
  const id = taggedId(tab);
  Assert.ok(id, "the tab is filed");
  // A size of its own, which a new window would not have.
  const width = window.outerWidth - 120;
  const height = window.outerHeight - 90;
  win.resizeTo(width, height);
  await TestUtils.waitForCondition(
    () =>
      lengthsMatch(win.outerWidth, width) &&
      lengthsMatch(win.outerHeight, height),
    "the window's new size"
  );
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  Assert.equal(
    SvalSessionStore.getClosedWindowCount(),
    1,
    "the window is a recently closed window"
  );

  const opening = BrowserTestUtils.waitForNewWindow();
  // What macOS runs when the Dock icon is clicked with no window open
  // (nsNativeAppSupportCocoa::ReOpen).
  runCommandLine([], Ci.nsICommandLine.STATE_REMOTE_EXPLICIT);
  const back = await within(opening, 10_000, "the window's reopening");
  expectWorkspaceTabs(back);
  atTaskEnd(async () => {
    if (!back.closed) {
      await within(BrowserTestUtils.closeWindow(back), 10_000, "its closing");
    }
  });
  await within(back.SvalPanel.started, 20_000, "the window's startup");
  await within(back.SvalPanel.observer.settled(), 10_000, "observer settling");
  Assert.equal(
    SvalWindowWorkspace.of(back).id,
    workspace,
    "the window comes back on its workspace"
  );
  sameLength(back.outerWidth, width, "the window's width");
  sameLength(back.outerHeight, height, "the window's height");
  Assert.ok(
    back.gBrowser.tabs.some(t => taggedId(t) === id),
    "with the workspace's tab"
  );
  Assert.equal(
    SvalSessionStore.getClosedWindowCount(),
    0,
    "and is no longer a recently closed window"
  );
});

add_task(async function a_window_closed_before_it_shows_a_workspace_is_gone() {
  forgetClosedWindows();
  const win = await openWindow();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, INPUT),
    10_000,
    "the page's load"
  );
  await within(win.SvalPanel.observer.settled(), 10_000, "observer settling");
  Assert.ok(taggedId(tab), "the tab is filed");
  // The panel starts once the window's delayed startup has finished
  // (`SvalWindow.delayedStartup`) and shows a workspace only after its first
  // awaits, so a window closed on that notification has shown none.
  const started = new Promise(resolve => {
    const close = subject => {
      Services.obs.removeObserver(close, "browser-delayed-startup-finished");
      const closing = within(
        BrowserTestUtils.closeWindow(subject),
        10_000,
        "the torn-off window closing"
      );
      resolve({ closing });
    };
    Services.obs.addObserver(close, "browser-delayed-startup-finished");
  });
  win.gBrowser.replaceTabWithWindow(tab);
  const { closing } = await within(
    started,
    10_000,
    "the torn-off window's startup"
  );
  await closing;
  Assert.equal(
    SvalSessionStore.getClosedWindowCount(),
    0,
    "the torn-off window is no recently closed window"
  );
});
