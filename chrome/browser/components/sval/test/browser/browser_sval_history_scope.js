/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_archive_helpers.js */

/**
 * The History panel lists the history of the Workspace its window shows,
 * with the pages visited in no Workspace, and every page under All
 * Workspaces, where each page wears its Workspace's chip. The switch scopes
 * Archived Tabs the same way, by the Workspace each tab came from.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);
// head.js's typing into a field, which the switcher's helpers' typing into
// a page takes the name of.
const typeIntoField = typeInto;

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_archive_helpers.js",
  this
);

const { WINDOW_WORKSPACE_TOPIC } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const { SvalVisitWorkspaces } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalVisitWorkspaces.sys.mjs"
);

const HERE = "https://example.com/scope-here";
const THERE = "https://example.com/scope-there";
const BEFORE = "https://example.com/scope-before";
const GONE = "https://example.com/scope-gone";

/**
 * A workspace no window shows, removed when the task ends.
 *
 * @param {string} name
 * @returns {Promise<string>} Its id.
 */
async function otherWorkspace(name) {
  const id = crypto.randomUUID();
  await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    id,
    name,
    icon: null,
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (SvalPanel.nodes[id]) {
      await removeWorkspace(id);
    }
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * Visits each page a second apart, oldest first and all of them today,
 * each in the workspace it names, or in none for null.
 *
 * @param {Array<[string, string|null]>} pages
 */
async function visitIn(pages) {
  const start = Date.now() - pages.length * 1000;
  await PlacesTestUtils.addVisits(
    pages.map(([url], i) => ({
      uri: url,
      title: url.split("/").at(-1),
      visitDate: (start + i * 1000) * 1000,
    }))
  );
  atTaskEnd(() => PlacesUtils.history.clear());
  await SvalVisitWorkspaces.record(
    pages
      .map(([url, workspace], i) => ({
        url,
        visitedAt: start + i * 1000,
        workspace,
      }))
      .filter(each => each.workspace)
  );
}

/**
 * @param {Element} panel
 * @returns {string[]} The pages the panel lists, top first.
 */
function listed(panel) {
  return panel.rows.filter(row => row.type === "page").map(row => row.url);
}

/**
 * @param {Element} panel
 * @param {string} url
 * @returns {?string} The name on `url`'s chip, or null for none.
 */
function chipOf(panel, url) {
  const row = [...panel.querySelectorAll(".sval-history-page")].find(el =>
    el.dataset.key.endsWith(`p:${url}`)
  );
  return row?.querySelector(".sval-chip-name")?.textContent ?? null;
}

const segment = (panel, value) =>
  panel.querySelector(
    `#sval-history-scope > sval-choice-option[value="${value}"]`
  );

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await hideHistory();
    await PlacesUtils.history.clear();
  });
});

add_task(
  async function a_window_lists_its_workspaces_history_and_all_on_request() {
    const here = SvalWindowWorkspace.of(window).id;
    const there = await otherWorkspace("Research");
    await visitIn([
      [BEFORE, null],
      [THERE, there],
      [HERE, here],
    ]);
    const panel = await showHistory();
    atTaskEnd(() => hideHistory());
    const views = panel.querySelector("#sval-history-scope");
    await choiceDrawn(views);
    Assert.equal(views.look, "segments", "the switch is a track");
    Assert.ok(segment(panel, "here").checked, "on This Workspace");
    await TestUtils.waitForCondition(
      () => listed(panel).length === 2,
      "this workspace's pages and those of none"
    );
    Assert.deepEqual(listed(panel), [HERE, BEFORE]);
    await drawn(panel);
    Assert.equal(chipOf(panel, HERE), null, "no chip in its own view");

    await clickIn(segment(panel, "all"));
    await TestUtils.waitForCondition(
      () => listed(panel).length === 3,
      "All Workspaces lists every page"
    );
    Assert.deepEqual(listed(panel), [HERE, THERE, BEFORE], "newest first");
    await TestUtils.waitForCondition(
      () => chipOf(panel, THERE) === "Research",
      "a page wears its workspace's chip"
    );
    Assert.equal(chipOf(panel, BEFORE), null, "a page of none wears none");
    const row = await rowElement(panel, `p:${THERE}`);
    Assert.ok(
      row.querySelector(".sval-history-time").textContent,
      "each page keeps its visit time"
    );
    Assert.ok(
      row
        .querySelector(".sval-chip")
        .compareDocumentPosition(row.querySelector(".sval-history-time")) &
        Node.DOCUMENT_POSITION_FOLLOWING,
      "the chip comes before the time"
    );

    // The switch is a radio group: an arrow key moves and chooses.
    segment(panel, "all").focus();
    await keyOn(views, "KEY_ArrowLeft", "the scope switch");
    await TestUtils.waitForCondition(
      () => listed(panel).length === 2,
      "back to this workspace"
    );
  }
);

add_task(async function a_narrow_row_keeps_its_title_over_the_chips_name() {
  const there = await otherWorkspace("Research Projects");
  await visitIn([[THERE, there]]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  await choiceDrawn(panel.querySelector("#sval-history-scope"));
  await clickIn(segment(panel, "all"));
  await TestUtils.waitForCondition(
    () => chipOf(panel, THERE) === "Research Projects",
    "the page wears its Workspace's chip"
  );
  const box = document.getElementById("sval-sidebar");
  const width = box.style.width;
  atTaskEnd(() => {
    box.style.width = width;
  });
  const rowAt = async px => {
    // The box's width holds the window's margin beside the page.
    box.style.width = `${px}px`;
    await TestUtils.waitForCondition(
      () => lengthsMatch(box.getBoundingClientRect().width, px),
      `the sidebar at ${px}px`
    );
    await drawn(panel);
    return rowElement(panel, `p:${THERE}`);
  };
  let row = await rowAt(500);
  const nameWidth = () =>
    row.querySelector(".sval-chip-name").getBoundingClientRect().width;
  Assert.greater(nameWidth(), 20, "a wide row shows the chip's name");
  row = await rowAt(280);
  Assert.lessOrEqual(nameWidth(), 1, "a narrow row leaves the name out");
  Assert.greater(
    row.querySelector(".sval-chip-glyph").getBoundingClientRect().width,
    0,
    "and keeps the chip's mark"
  );
  Assert.equal(
    row.querySelector(".sval-chip").title,
    "Research Projects",
    "which names its Workspace in its tooltip"
  );
  const title = row.querySelector(".sval-history-title");
  Assert.greater(
    title.getBoundingClientRect().width,
    60,
    "and keeps room to be read"
  );
  const time = row.querySelector(".sval-history-time");
  Assert.lessOrEqual(
    time.scrollWidth,
    time.clientWidth + 1,
    "the time shows whole"
  );
});

add_task(async function a_search_keeps_to_the_workspace() {
  const there = await otherWorkspace("Research");
  await visitIn([
    [THERE, there],
    [HERE, SvalWindowWorkspace.of(window).id],
  ]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const search = panel.searchField;
  await typeIntoField(search, "scope");
  await TestUtils.waitForCondition(
    () => panel.term === "scope" && listed(panel).length === 1,
    "the search finds this workspace's page"
  );
  Assert.deepEqual(listed(panel), [HERE]);
  await clickIn(segment(panel, "all"));
  await TestUtils.waitForCondition(
    () => listed(panel).length === 2,
    "and every workspace's under All Workspaces"
  );
  search.focus();
  await keyOn(search, "KEY_Escape", "the search field");
});

add_task(async function a_deleted_workspaces_pages_show_only_under_all() {
  await visitIn([
    [GONE, crypto.randomUUID()],
    [HERE, SvalWindowWorkspace.of(window).id],
  ]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  await TestUtils.waitForCondition(
    () => listed(panel).includes(HERE),
    "this workspace's history is listed"
  );
  Assert.deepEqual(listed(panel), [HERE], "no workspace shows the other");
  await clickIn(segment(panel, "all"));
  await TestUtils.waitForCondition(
    () => chipOf(panel, GONE) === "Deleted Workspace",
    "All Workspaces lists it as a deleted workspace's"
  );
});

add_task(async function showing_another_workspace_lists_its_history() {
  const there = await otherWorkspace("Research");
  await visitIn([
    [THERE, there],
    [HERE, SvalWindowWorkspace.of(window).id],
  ]);
  const here = SvalWindowWorkspace.of(window).id;
  const tabsBefore = new Set(gBrowser.tabs);
  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(here);
    // An empty workspace is shown with a new tab of its own.
    for (const tab of gBrowser.tabs) {
      if (!tabsBefore.has(tab)) {
        expectOpened(tab);
      }
    }
  });
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  await clickIn(segment(panel, "all"));
  await TestUtils.waitForCondition(
    () => listed(panel).length === 2,
    "All Workspaces"
  );
  await SvalWindowWorkspace.of(window).switchTo(there);
  await TestUtils.waitForCondition(
    () => listed(panel).length === 1 && listed(panel)[0] === THERE,
    "the window's other workspace lists its own"
  );
  await drawn(panel);
  Assert.ok(segment(panel, "here").checked, "back on This Workspace");
});

add_task(async function archived_tabs_keep_to_the_workspace() {
  const fixture = await withSwitcherTabs({ names: ["Here", "Research"] });
  const archive = await archiveFor(fixture);
  // The fixture's engine goes with the task.
  atTaskEnd(restoreProfileArchive);
  const [here, there] = fixture.ids.workspaces;
  Assert.equal(SvalWindowWorkspace.of(window).id, here, "the window shows one");
  // The profile's engine keeps tabs earlier files archived.
  await archive.forget(() => true);
  await archive.importEntries([
    {
      title: "Archived here",
      url: "https://example.com/archived-here",
      workspace: here,
      workspaceName: "Here",
      closedAt: Date.now() - 1000,
    },
    {
      title: "Archived there",
      url: "https://example.com/archived-there",
      workspace: there,
      workspaceName: "Research",
      closedAt: Date.now() - 2000,
    },
  ]);
  atTaskEnd(() => archive.forget(() => true));
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  await choiceDrawn(panel.querySelector("#sval-history-scope"));
  panel.showList("archived");
  const archived = () =>
    panel.rows.filter(row => row.type === "archived").map(row => row.title);
  await TestUtils.waitForCondition(
    () => archived().length === 1,
    "This Workspace lists the tab archived from it"
  );
  Assert.deepEqual(archived(), ["Archived here"]);
  await drawn(panel);
  Assert.ok(!panel.querySelector(".sval-chip"), "with no chip");
  await clickIn(segment(panel, "all"));
  await explained(
    TestUtils.waitForCondition(
      () => archived().length === 2,
      "All Workspaces lists every archived tab"
    ),
    async () => ({
      scope: panel.scope,
      checked: segment(panel, "all").checked,
      groupBy: panel.groupBy,
      rows: panel.rows.map(row => `${row.type}:${row.key}`),
      shown: SvalWindowWorkspace.of(window).id,
      entries: (await archive.entries()).map(entry => entry.workspace),
      ids: [here, there],
    })
  );
  await TestUtils.waitForCondition(
    () =>
      [...panel.querySelectorAll(".sval-history-page .sval-chip-name")]
        .map(chip => chip.textContent)
        .includes("Research"),
    "each wearing its Workspace's chip"
  );
});

add_task(async function a_private_window_lists_every_page_with_no_switch() {
  await visitIn([
    [HERE, SvalWindowWorkspace.of(window).id],
    [BEFORE, null],
  ]);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window's opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  Assert.ok(!panel.querySelector("#sval-history-scope"), "no scope switch");
  Assert.ok(!panel.querySelector("#sval-history-lists"), "no Archived Tabs");
  await TestUtils.waitForCondition(
    () => listed(panel).includes(HERE) && listed(panel).includes(BEFORE),
    "every page"
  );
  const count = listed(panel).length;
  await drawn(panel);
  Assert.ok(!panel.querySelector(".sval-chip"), "and no chips");

  // The window comes to show another workspace, and the panel reads its
  // list again, keeping every page.
  Object.defineProperty(win.SvalPanel, "workspaceId", {
    get: () => "another workspace",
    configurable: true,
  });
  Services.obs.notifyObservers(win, WINDOW_WORKSPACE_TOPIC);
  await drawn(panel);
  Assert.equal(listed(panel).length, count, "and it still lists every page");
});
