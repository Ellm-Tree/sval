/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * What the Launcher offers from other workspaces (launcher spec §5): an
 * isolated workspace's and an agent's history stays in that workspace, a
 * pin limited to another workspace has no row, and a pin's open page is an
 * open tab with its workspace's chip.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { SvalVisitWorkspaces } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalVisitWorkspaces.sys.mjs"
);

const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);
const PlacesFrecencyRecalculator = Cc[
  "@mozilla.org/places/frecency-recalculator;1"
].getService(Ci.nsIObserver).wrappedJSObject;

add_setup(pinsSetup);

add_setup(async function () {
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await PlacesUtils.history.clear();
  });
});

/**
 * A workspace, removed when the task ends with the window back on Home.
 *
 * @param {object} what `addWorkspace`'s or `addAgentWorkspace`'s fields.
 * @returns {Promise<string>} its id.
 */
async function addWorkspace(what) {
  const { engine, home } = pinsFixture;
  const id = await engine.mutate({
    kind: "addWorkspace",
    id: crypto.randomUUID(),
    now: Date.now(),
    ...what,
  });
  atTaskEnd(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await showWorkspace(home);
    if ((await engine.tree()).nodes?.[id]) {
      await removeWorkspace(id);
    }
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * Visits each page often enough to be filled in, in the workspaces named.
 *
 * @param {Array<[string, Array<string|null>]>} pages
 */
async function visitIn(pages) {
  const start = Date.now() - 60_000;
  const visits = pages.flatMap(([url, workspaces], i) =>
    workspaces.map((workspace, j) => ({
      url,
      workspace,
      visitedAt: start + i * 1000 + j * 100,
    }))
  );
  await PlacesTestUtils.addVisits(
    visits.map(({ url, visitedAt }) => ({
      uri: url,
      title: `Quokka ${url.split("/").at(-1)}`,
      visitDate: visitedAt * 1000,
      transition: PlacesUtils.history.TRANSITION_TYPED,
    }))
  );
  atTaskEnd(() => PlacesUtils.history.clear());
  await SvalVisitWorkspaces.record(visits.filter(v => v.workspace));
  await PlacesFrecencyRecalculator.recalculateAnyOutdatedFrecencies();
}

/**
 * @param {string} value
 * @returns {Promise<object[]>} the Launcher's rows for `value`.
 */
async function rowsFor(value) {
  await within(
    SvalLauncherTestUtils.search(window, value),
    10_000,
    "the address bar's results"
  );
  const rows = await SvalLauncherTestUtils.rows(window);
  return rows;
}

/**
 * @param {string} value
 * @returns {Promise<string[]>} the history pages listed, by name, sorted.
 */
async function pagesListed(value) {
  return (await rowsFor(value))
    .filter(row => row.kind === "url" && row.source === "history")
    .map(row => row.url.split("/").at(-1))
    .sort();
}

add_task(async function history_of_an_isolated_workspace_stays_there() {
  const { home, work } = pinsFixture;
  const isolated = await addWorkspace({ name: "Client", isolated: true });
  const other = await addWorkspace({ name: "Bank", isolated: true });
  const base = "https://example.org/sval-ws/";
  await visitIn([
    [`${base}client`, [isolated]],
    [`${base}bank`, [other]],
    [`${base}work`, [work]],
    [`${base}none`, [null]],
    [`${base}both`, [isolated, home]],
  ]);

  Assert.deepEqual(
    await pagesListed("quokka"),
    ["both", "none", "work"],
    "Home lists no page visited only in an isolated workspace"
  );
  await showWorkspace(isolated);
  Assert.deepEqual(
    await pagesListed("quokka"),
    ["both", "client", "none"],
    "an isolated workspace lists its own pages and no other workspace's"
  );
});

add_task(async function a_page_picked_before_and_a_filled_in_site_stay_too() {
  const isolated = await addWorkspace({ name: "Client", isolated: true });
  const url = "https://quokkabank.example/login";
  await visitIn([
    [url, [isolated, isolated, isolated]],
    ["https://quokkabank.example/", [isolated, isolated, isolated]],
  ]);
  await UrlbarUtils.addToInputHistory(url, "quokkab");

  let rows = await rowsFor("quokkab");
  Assert.ok(!rows.some(row => row.fillsIn), "Home fills in no site");
  Assert.ok(!rows.some(row => row.url === url), "and lists no page of it");

  await showWorkspace(isolated);
  rows = await rowsFor("quokkab");
  Assert.ok(rows[0].fillsIn, "its own workspace fills it in");
});

add_task(async function history_of_an_agents_workspace_stays_there() {
  const agent = await addWorkspace({
    kind: "addAgentWorkspace",
    name: "Agent",
    agentLabel: "Agent",
    isolated: false,
  });
  Assert.ok(SvalPanel.nodes[agent]?.agent, "the workspace is an agent's");
  await visitIn([
    ["https://example.org/sval-ws/agents", [agent]],
    ["https://example.org/sval-ws/mine", [pinsFixture.home]],
  ]);
  Assert.deepEqual(await pagesListed("quokka"), ["mine"]);
});

add_task(async function a_pin_of_another_workspace_has_no_row() {
  const { work, home, store } = pinsFixture;
  const guid = await pinFavorite(PAGE, "Quokka board");
  const listed = async () =>
    (await rowsFor("quokka board")).some(row => row.source === "favorites");
  Assert.ok(await listed(), "a pin of every workspace has a row");

  await store.setPinScope(guid, [work]);
  await TestUtils.waitForCondition(
    () => !SvalPanel.pins.pinOf(guid),
    "the pin leaves Home's row"
  );
  Assert.ok(!(await listed()), "limited to Work, it has none in Home");
  await showWorkspace(work);
  Assert.ok(await listed(), "and has one in Work");
  await showWorkspace(home);
});

add_task(async function a_pins_open_page_is_an_open_tab_with_its_workspace() {
  const { home, store } = pinsFixture;
  const isolated = await addWorkspace({ name: "Client", isolated: true });
  const guid = await pinFavorite(PAGE, "Mail");
  await store.setPinScope(guid, [isolated]);
  expectWorkspaceTabs();
  await showWorkspace(isolated);
  const page = await clickTile(guid, PAGE);
  // The page moves off the pin's address, as a mail inbox does.
  const inbox = `${PAGE}?quokka-inbox`;
  const loaded = BrowserTestUtils.browserLoaded(page.linkedBrowser, {
    wantLoad: inbox,
  });
  BrowserTestUtils.startLoadingURIString(page.linkedBrowser, inbox);
  await within(loaded, 10_000, "the pin's page moving on");
  await showWorkspace(home);

  const rows = (await rowsFor("quokka-inbox")).filter(r => r.url === inbox);
  Assert.equal(rows.length, 1, "the page has one row");
  const [row] = rows;
  Assert.equal(row.kind, "tab");
  Assert.equal(row.provider, "SvalLauncherTabs", "in Open tabs");
  Assert.equal(row.workspaceName, "Client", "with its workspace's chip");

  while (SvalLauncherTestUtils.selectedIndex(window) !== row.index) {
    await keyOn(gURLBar.inputField, "KEY_ArrowDown", "the address bar");
  }
  await keyOn(gURLBar.inputField, "KEY_Enter", "the address bar");
  await TestUtils.waitForCondition(
    () =>
      SvalWindowWorkspace.of(window).id === isolated &&
      gBrowser.selectedTab === page,
    "Enter goes to the pin in its workspace"
  );
});

add_task(async function a_tab_past_the_limit_is_no_history_row() {
  const { engine, work } = pinsFixture;
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.launcher.limit.tabs", 1]],
  });
  const urls = ["one", "two"].map(n => `https://example.org/sval-ws/${n}`);
  for (const url of urls) {
    const id = await engine.mutate({
      kind: "addTab",
      parent: work,
      name: `Quokka ${url.split("/").at(-1)}`,
      url,
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    atTaskEnd(async () => {
      await engine.mutate({ kind: "remove", id });
    });
  }
  await SvalPanel.refresh();
  await visitIn(urls.map(url => [url, [work]]));
  const rows = (await rowsFor("quokka")).filter(r => urls.includes(r.url));
  Assert.deepEqual(
    rows.map(row => row.kind),
    ["tab"],
    "the second tab is not offered as a page to load again"
  );
  await SpecialPowers.popPrefEnv();
});
