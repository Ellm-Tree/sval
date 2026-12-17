/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * The address bar's rows in sections (launcher spec §5): after the row
 * Enter takes, which is always what was typed, Open tabs, Pins and
 * Favorites, Commands, History and Search suggestions, each under its
 * heading and within its limit. A section whose best row matches more
 * closely comes first, and sections that match as closely keep the order
 * setting's order, and an agent's tabs come last. A page shows once, in the first section it qualifies
 * for, and a pin's open tab is its pin's row. With nothing typed the list
 * is the most recently used tabs of every workspace, then the frequent
 * sites.
 * ⇧Delete removes a history row. Enter pressed before the slow rows arrive
 * searches, and a late row never moves the open tab's.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);
const { SearchTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SearchTestUtils.sys.mjs"
);
SearchTestUtils.init(this);
const { SearchService } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchService.sys.mjs"
);
const { ProvidersManager } = ChromeUtils.importESModule(
  "moz-src:///browser/components/urlbar/UrlbarProvidersManager.sys.mjs"
);
const providersManager = ProvidersManager.getInstanceForSap("urlbar");
const { UrlbarResult } = ChromeUtils.importESModule(
  "chrome://browser/content/urlbar/UrlbarResult.mjs"
);
const { isPin } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPinTab.sys.mjs"
);

add_setup(failOnConsoleErrors);

let store;

add_setup(async function () {
  await PlacesUtils.history.clear();
  ({ store } = await favoritesFixture());
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await PlacesUtils.history.clear();
  });
});

/**
 * A served page titled `title`.
 *
 * @param {string} title
 * @returns {string}
 */
function titled(title) {
  return `${ROOT}sval_switcher_page.sjs?%3Ctitle%3E${percentEncoded(title)}%3C/title%3E`;
}

/**
 * Two workspaces, Work and Home, with this window on Work, and in Home a tab
 * for each of `titles`, never loaded.
 *
 * @param {string[]} titles
 * @returns {Promise<object>} `withSwitcherTabs`' result, plus `work`, `home`
 *   and `tabs`, the new tabs' nodes in order.
 */
async function workAndHome(titles) {
  const fixture = await withSwitcherTabs({ names: ["Work", "Home"] });
  const [work, home] = fixture.ids.workspaces;
  const tabs = [];
  for (const title of titles) {
    tabs.push(
      await fixture.engine.mutate({
        kind: "addTab",
        parent: home,
        name: title,
        url: titled(title),
        id: crypto.randomUUID(),
        now: Date.now(),
      })
    );
  }
  await SvalPanel.refresh();
  return { ...fixture, work, home, tabs };
}

/**
 * Favorites, deleted when the task ends; those in `pinned` are pins.
 *
 * @param {object[]} entries `{ title, url }`
 * @param {object[]} [pinned] Entries of `entries` that are pins instead.
 * @returns {Promise<string[]>} their guids.
 */
async function favorites(entries, pinned = []) {
  const plain = entries.filter(entry => !pinned.includes(entry));
  const pins = entries.filter(entry => pinned.includes(entry));
  const made = await store.insertTree(plain, { pins });
  const guids = entries.map(entry =>
    pinned.includes(entry)
      ? made[plain.length + pins.indexOf(entry)]
      : made[plain.indexOf(entry)]
  );
  atTaskEnd(async () => {
    for (const tab of Array.from(gBrowser.tabs)) {
      if (isPin(tab)) {
        gBrowser.removeTab(tab, { animate: false, skipSessionStore: true });
      }
    }
    for (const guid of guids) {
      await store.delete(guid);
    }
  });
  await TestUtils.waitForCondition(
    () =>
      pinned.every(entry =>
        SvalPanel.pins.slots.some(slot => slot.url === entry.url)
      ),
    "the pins show in the row"
  );
  return guids;
}

/**
 * Types `value` into the address bar and answers its rows once the query is
 * done, each with the l10n id of the heading drawn above it, or null.
 *
 * @param {string} value
 * @returns {Promise<object[]>} the rows, each with its `section`.
 */
async function rowsFor(value) {
  await within(
    SvalLauncherTestUtils.search(window, value),
    10_000,
    "the address bar's results"
  );
  const rows = await SvalLauncherTestUtils.rows(window);
  // The view fills in a heading's words after it draws the row.
  await TestUtils.waitForCondition(
    () => rows.every(r => r.headingId === null || r.heading !== null),
    "the headings have their words"
  );
  return rows;
}

async function close() {
  await within(
    SvalLauncherTestUtils.close(window),
    10_000,
    "the address bar's results closing"
  );
  gURLBar.handleRevert();
}

/**
 * The rows after the first, grouped under the heading each follows.
 *
 * @param {object[]} rows {@link rowsFor}'s.
 * @returns {Array<{heading: string, rows: object[]}>}
 */
function sections(rows) {
  const out = [];
  for (const row of rows.slice(1)) {
    if (row.section) {
      out.push({ heading: row.section, rows: [] });
    }
    out.at(-1)?.rows.push(row);
  }
  return out;
}

/**
 * Search suggestions on, as Sval ships them, from an engine this file serves.
 * The manifest and the harness's profile turn them off, so no test reaches
 * the network. The engine stays the default until the file ends, when
 * `SearchTestUtils` removes it.
 */
async function withSuggestions() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["browser.search.suggest.enabled", true],
      ["browser.urlbar.suggest.searches", true],
    ],
  });
  if (SearchService.getEngineByName("Sval Suggestions")) {
    return;
  }
  await SearchTestUtils.installSearchExtension(
    {
      name: "Sval Suggestions",
      search_url: "https://example.com/",
      suggest_url: `${ROOT}sval_launcher_suggestions.sjs`,
      suggest_url_get_params: "q={searchTerms}",
    },
    { setAsDefault: true }
  );
}

/**
 * For words that match open tabs, a pin, Favorites, a command, history and
 * suggestions, each section shows under its heading, in the default
 * order, with no more rows than its limit.
 */
add_task(async function the_sections_come_in_order_within_their_limits() {
  await withSuggestions();
  await workAndHome([1, 2, 3, 4, 5, 6].map(n => `Private window tab ${n}`));
  const pin = {
    title: "Private window pin",
    url: "https://example.com/private-window-pin",
  };
  await favorites(
    [
      pin,
      ...[1, 2, 3, 4].map(n => ({
        title: `Private window favorite ${n}`,
        url: `https://example.com/private-window-favorite-${n}`,
      })),
    ],
    [pin]
  );
  await PlacesTestUtils.addVisits(
    [1, 2, 3, 4, 5, 6, 7].map(n => ({
      uri: `https://example.com/private-window-history-${n}`,
      title: `Private window history ${n}`,
    }))
  );

  const rows = await rowsFor("private window");
  Assert.ok(rows[0].takesEnter, "the row Enter takes comes first");
  Assert.equal(rows[0].kind, "search");
  Assert.equal(rows[0].section, null, "under no heading");
  const shown = sections(rows);
  Assert.deepEqual(
    shown.map(s => s.heading),
    [
      "launcher-section-tabs",
      "launcher-section-favorites",
      "launcher-section-commands",
      "launcher-section-history",
      "launcher-section-suggestions",
    ],
    "the headings, in the default order"
  );
  const [tabs, pinsAndFavorites, commands, history, suggestions] = shown.map(
    s => s.rows
  );
  Assert.equal(tabs.length, 4, "four open tabs");
  Assert.ok(
    tabs.every(r => r.nodeId),
    "each one of the tree's tabs"
  );
  Assert.equal(pinsAndFavorites.length, 3, "three pins and Favorites");
  Assert.equal(pinsAndFavorites[0].url, pin.url, "pin first");
  Assert.ok(
    pinsAndFavorites.slice(1).every(r => /private-window-favorite/.test(r.url)),
    "then Favorites"
  );
  Assert.deepEqual(
    commands.map(r => r.commandId),
    ["private-window"],
    "the New private window command"
  );
  Assert.equal(history.length, 5, "five history rows");
  Assert.ok(
    history.every(r => /private-window-history/.test(r.url)),
    "all from history"
  );
  Assert.equal(suggestions.length, 3, "three suggestions");
  Assert.ok(
    suggestions.every(r => r.suggestion?.startsWith("private window ")),
    "all the engine's"
  );
  await close();
  await PlacesUtils.history.clear();
  await SpecialPowers.popPrefEnv();
});

/**
 * The order and limits are settings: a section moves where the order puts
 * it, one the order leaves out is not shown, and a limit is kept.
 */
add_task(async function the_order_and_limits_are_settings() {
  // Each word starts a word of the titles, the whole text none, so every
  // row matches as loosely and the sections follow the order.
  await workAndHome([1, 2, 3, 4].map(n => `Tab ${n} lantern`));
  await PlacesTestUtils.addVisits(
    [1, 2, 3].map(n => ({
      uri: `https://example.com/lantern-history-${n}`,
      title: `Tab lantern history ${n}`,
    }))
  );
  await SpecialPowers.pushPrefEnv({
    set: [
      ["browser.sval.launcher.order", "history,tabs"],
      ["browser.sval.launcher.limit.tabs", 2],
      ["browser.sval.launcher.limit.history", 1],
    ],
  });
  const shown = sections(await rowsFor("lantern tab"));
  Assert.deepEqual(
    shown.map(s => [s.heading, s.rows.length]),
    [
      ["launcher-section-history", 1],
      ["launcher-section-tabs", 2],
    ],
    "History first, then two open tabs"
  );
  await close();
  await SpecialPowers.popPrefEnv();
  await PlacesUtils.history.clear();
});

/**
 * A section whose best row matches more closely comes first: a Favorite
 * whose title is what was typed above a tab whose address alone matches,
 * and a command typed in full above tabs and history whose titles start
 * with it. Sections that match as closely keep the order setting's order.
 */
add_task(async function sections_rank_by_their_closest_row() {
  const { engine, home } = await workAndHome(["Duplicate tab report"]);
  await engine.mutate({
    kind: "addTab",
    parent: home,
    name: "Field notes",
    url: "https://example.com/wombat-notes",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await SvalPanel.refresh();
  await favorites([
    { title: "Wombat", url: "https://example.com/sval-wombat-favorite" },
  ]);
  const exact = sections(await rowsFor("wombat"));
  Assert.deepEqual(
    exact.map(s => s.heading),
    ["launcher-section-favorites", "launcher-section-tabs"],
    "the Favorite named what was typed comes before the open tab"
  );
  await close();

  await PlacesTestUtils.addVisits([
    {
      uri: "https://example.com/sval-duplicate-tab-notes",
      title: "Duplicate tab notes",
    },
  ]);
  const command = sections(await rowsFor("duplicate tab"));
  Assert.deepEqual(
    command.map(s => s.heading),
    [
      "launcher-section-commands",
      "launcher-section-tabs",
      "launcher-section-history",
    ],
    "the command typed in full first, then the others in their order"
  );
  Assert.deepEqual(
    command[0].rows.map(r => r.commandId),
    ["duplicate"],
    "Duplicate tab"
  );
  await close();

  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.launcher.order", "history,commands,tabs"]],
  });
  const reordered = sections(await rowsFor("duplicate tab"));
  Assert.deepEqual(
    reordered.map(s => s.heading),
    [
      "launcher-section-commands",
      "launcher-section-history",
      "launcher-section-tabs",
    ],
    "the command still first, then History and Open tabs in the new order"
  );
  await close();
  await SpecialPowers.popPrefEnv();
  await PlacesUtils.history.clear();
});

/**
 * In Pins and Favorites, a Favorite whose name starts with what was typed
 * comes before one that matches only in its address's path, though that one
 * was visited more.
 */
add_task(async function a_name_match_leads_a_path_match_in_a_section() {
  const deep = {
    title: "Inbox",
    url: "https://example.com/mail/?service=platypus",
  };
  const named = {
    title: "Platypus notes",
    url: "https://example.org/sval-notes",
  };
  await favorites([deep, named]);
  await PlacesTestUtils.addVisits(Array(5).fill(deep.url));
  const found = sections(await rowsFor("platypus"));
  const section = found.find(s => s.heading === "launcher-section-favorites");
  Assert.deepEqual(
    section.rows.map(r => r.url),
    [named.url, deep.url],
    "the name's match first, then the address's"
  );
  await close();
  await PlacesUtils.history.clear();
});

/**
 * An agent's tabs come last: in Open tabs, after the user's own tab that
 * matches only by its address, though the agent's tab is named what was
 * typed; and an Open tabs of an agent's tab alone after a Favorite whose
 * title only starts with what was typed.
 */
add_task(async function an_agents_tabs_come_last() {
  const { engine, home } = await workAndHome([]);
  const now = Date.now();
  const notes = await engine.mutate({
    kind: "addTab",
    parent: home,
    name: "Field notes",
    url: "https://example.com/wombat-notes",
    id: crypto.randomUUID(),
    now,
  });
  const agentWs = await engine.mutate({
    kind: "addAgentWorkspace",
    name: "Test Agent",
    agentLabel: "Test Agent",
    id: crypto.randomUUID(),
    now,
  });
  leftWhenTheTaskEnds([agentWs]);
  const agentTab = name =>
    engine.mutate({
      kind: "addTab",
      parent: agentWs,
      name,
      url: titled(name),
      id: crypto.randomUUID(),
      now,
    });
  const wombat = await agentTab("Wombat");
  const quokka = await agentTab("Quokka");
  await SvalPanel.refresh();

  const tabs = sections(await rowsFor("wombat")).find(
    s => s.heading === "launcher-section-tabs"
  );
  Assert.deepEqual(
    tabs.rows.map(r => r.nodeId),
    [notes, wombat],
    "the user's tab, then the agent's"
  );
  await close();

  await favorites([
    { title: "Quokka field guide", url: "https://example.com/sval-quokka" },
  ]);
  const ranked = sections(await rowsFor("quokka"));
  Assert.deepEqual(
    ranked.map(s => s.heading),
    ["launcher-section-favorites", "launcher-section-tabs"],
    "the Favorite before the agent's tab named what was typed"
  );
  Assert.deepEqual(
    ranked[1].rows.map(r => r.nodeId),
    [quokka],
    "the agent's tab is still listed"
  );
  await close();
});

/**
 * A page open as a tab, a Favorite and in history shows once, as its tab.
 */
add_task(async function a_page_shows_once_as_its_tab() {
  const { tabs } = await workAndHome(["Quokka board"]);
  const url = titled("Quokka board");
  await favorites([{ title: "Quokka board", url }]);
  await PlacesTestUtils.addVisits([{ uri: url, title: "Quokka board" }]);

  const rows = await rowsFor("quokka");
  const forPage = rows.filter(r => r.url === url);
  Assert.deepEqual(
    forPage.map(r => r.nodeId),
    [tabs[0]],
    "one row, the open tab's"
  );
  await close();
  await PlacesUtils.history.clear();
});

/**
 * A pin whose page is open is listed once, as the pin, under Pins and
 * Favorites, and Enter on it shows the pin's page, as a click on the pin
 * does, opening no tab.
 */
add_task(async function a_pins_open_tab_is_its_pin_row() {
  await workAndHome([]);
  const shown = gBrowser.selectedTab;
  const url = titled("Pinned notes");
  const entry = { title: "Pinned notes", url };
  const [guid] = await favorites([entry], [entry]);
  const pin = SvalPanel.pins.slots.find(slot => slot.guid === guid);
  SvalPanel.pins.select(pin);
  const pinTab = gBrowser.selectedTab;
  await committed(pinTab.linkedBrowser, url);
  await selectTab(shown);
  const tabsBefore = gBrowser.tabs.length;

  const rows = await rowsFor("pinned");
  const forPage = rows.filter(r => r.url === url);
  Assert.equal(forPage.length, 1, "one row for the pin's page");
  Assert.equal(forPage[0].kind, "url", "the pin's own row");
  Assert.ok(!forPage[0].takesEnter, "below the row Enter takes");
  Assert.equal(forPage[0].section, "launcher-section-favorites");

  while (
    SvalLauncherTestUtils.selectedIndex(window) !== rows.indexOf(forPage[0])
  ) {
    EventUtils.synthesizeKey("KEY_ArrowDown");
  }
  EventUtils.synthesizeKey("KEY_Enter");
  await TestUtils.waitForCondition(
    () => gBrowser.selectedTab === pinTab,
    "the pin's page shows"
  );
  Assert.equal(gBrowser.tabs.length, tabsBefore, "no tab opened");
  await selectTab(shown);
});

/**
 * With nothing typed, the list starts with the most recently used tabs of
 * every workspace, at most five, newest first, each named with its
 * workspace.
 */
add_task(async function the_empty_launcher_lists_recent_tabs() {
  const { work, tabs, engine, observer } = await workAndHome(
    [1, 2, 3, 4, 5, 6, 7].map(n => `Recent ${n}`)
  );
  const workTab = await engine.mutate({
    kind: "addTab",
    parent: work,
    name: "Recent in Work",
    url: titled("Recent in Work"),
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await SvalPanel.refresh();
  // Newest first: Home's tabs in reverse, with Work's between.
  const now = Date.now();
  const order = [tabs[6], tabs[5], workTab, tabs[4], tabs[3], tabs[2]];
  order.forEach((id, i) => SvalPanel.settings.setLastActive(id, now - i));
  const shownId = observer.nodeIdFor(gBrowser.selectedTab);

  // Any frequent sites follow the tabs (browser_sval_launcher_top_sites.js).
  const rows = (await rowsFor("")).filter(r => r.nodeId);
  Assert.deepEqual(
    rows.map(r => r.nodeId),
    order.slice(0, 5),
    "five tabs, the most recently used first"
  );
  Assert.ok(!rows.some(r => r.nodeId === shownId), "without the tab on screen");
  Assert.equal(
    rows[0].section,
    "launcher-section-recent-tabs",
    "under Recent tabs"
  );
  Assert.ok(
    rows.slice(1).every(r => !r.section),
    "one heading for the list"
  );
  Assert.equal(
    SvalLauncherTestUtils.selectedIndex(window),
    -1,
    "nothing selected"
  );
  Assert.deepEqual(
    rows.map(r => r.workspaceName),
    ["Home", "Home", "Work", "Home", "Home"],
    "each named with its workspace"
  );
  await close();
});

/**
 * ⇧Delete on a history row removes the page from history, and retyping does
 * not bring it back. On an open tab's row or a Favorite's it removes
 * nothing.
 */
add_task(async function shift_delete_removes_a_history_row() {
  const { tabs, engine } = await workAndHome(["Zebra tab", "Zebra stripes"]);
  const favorite = "https://example.com/sval-zebra-favorite";
  const [guid] = await favorites([{ title: "Zebra favorite", url: favorite }]);
  const page = "https://example.com/sval-zebra-crossing";
  await PlacesTestUtils.addVisits([{ uri: page, title: "Zebra crossing" }]);

  const shiftDelete = predicate => {
    const index = SvalLauncherTestUtils.shownRows(window).findIndex(predicate);
    Assert.greater(index, 0, "the row is listed");
    SvalLauncherTestUtils.select(window, index);
    EventUtils.synthesizeKey("KEY_Delete", { shiftKey: true });
  };
  const isTab = r => r.nodeId && !r.takesEnter;
  const isFavorite = r => r.url === favorite;
  const isPage = r => r.url === page;

  const rows = await rowsFor("zebra");
  shiftDelete(isTab);
  shiftDelete(isFavorite);
  const removed = PlacesTestUtils.waitForNotification("page-removed", events =>
    events.some(e => e.url === page)
  );
  shiftDelete(isPage);
  await within(removed, 10_000, "the page leaving history");
  await TestUtils.waitForCondition(
    () => !SvalLauncherTestUtils.shownRows(window).some(isPage),
    "its row goes"
  );
  Assert.equal(
    SvalLauncherTestUtils.rowCount(window),
    rows.length - 1,
    "only that row goes"
  );
  Assert.ok(
    SvalLauncherTestUtils.shownRows(window).some(isTab),
    "the open tab's row stays"
  );
  Assert.ok(
    SvalLauncherTestUtils.shownRows(window).some(isFavorite),
    "and the Favorite's"
  );
  const nodes = (await engine.tree()).nodes;
  Assert.ok(
    tabs.every(id => nodes[id]),
    "the tabs stay"
  );
  Assert.ok(store.get(guid), "and so does the Favorite");
  await close();

  const again = await rowsFor("zebra");
  Assert.ok(
    !again.some(r => r.url === page),
    "retyping does not bring it back"
  );
  await close();
  await PlacesUtils.history.clear();
});

/**
 * Enter pressed in the same turn as the typing searches for what was typed,
 * even with an open tab matching it and a history row still to come.
 */
add_task(async function an_early_enter_searches() {
  const { work } = await workAndHome(["Calendar"]);
  await withSuggestions();
  const here = gBrowser.selectedTab;
  const late = Promise.withResolvers();
  const provider = new SvalLauncherTestUtils.TestProvider({
    results: [
      new UrlbarResult({
        type: UrlbarUtils.RESULT_TYPE.URL,
        source: UrlbarUtils.RESULT_SOURCE.HISTORY,
        payload: {
          url: "https://example.com/sval-calendar-history",
          title: "Calendar history",
        },
      }),
    ],
    delayResultsPromise: late.promise,
  });
  providersManager.registerProvider(provider);
  atTaskEnd(() => providersManager.unregisterProvider(provider));

  // Typed and then Enter before any row has drawn.
  const searched = BrowserTestUtils.browserLoaded(
    here.linkedBrowser,
    false,
    url => URL.parse(url)?.host === "example.com"
  );
  gURLBar.focus();
  gURLBar.select();
  EventUtils.sendString("ca");
  EventUtils.synthesizeKey("KEY_Enter");
  await within(searched, 10_000, "the search loading in this tab");
  Assert.equal(gBrowser.selectedTab, here, "this tab stays selected");
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    work,
    "and this window stays on Work"
  );
  late.resolve();
  await SpecialPowers.popPrefEnv();
});

/**
 * The open tab stays right after the first row when a slow provider answers
 * after it.
 */
add_task(async function a_late_row_does_not_move_the_first() {
  const { tabs } = await workAndHome(["Calendar"]);
  const [calendar] = tabs;
  const late = Promise.withResolvers();
  const provider = new SvalLauncherTestUtils.TestProvider({
    results: [
      new UrlbarResult({
        type: UrlbarUtils.RESULT_TYPE.URL,
        source: UrlbarUtils.RESULT_SOURCE.HISTORY,
        payload: {
          url: "https://example.com/sval-calendar-history",
          title: "Calendar history",
        },
      }),
    ],
    delayResultsPromise: late.promise,
  });
  providersManager.registerProvider(provider);
  atTaskEnd(() => providersManager.unregisterProvider(provider));

  gURLBar.focus();
  gURLBar.select();
  EventUtils.sendString("ca");
  // The query is not done while the slow provider waits, so the rows are
  // read from the view as they show.
  await TestUtils.waitForCondition(
    () => SvalLauncherTestUtils.shownRows(window)[1]?.nodeId === calendar,
    "Calendar shows after the first row"
  );
  late.resolve();
  await TestUtils.waitForCondition(
    () =>
      SvalLauncherTestUtils.shownRows(window).some(
        r => r.url === "https://example.com/sval-calendar-history"
      ),
    "the late row arrives"
  );
  Assert.equal(
    SvalLauncherTestUtils.shownRows(window)[1].nodeId,
    calendar,
    "Calendar stays there"
  );
  Assert.equal(
    SvalLauncherTestUtils.selectedIndex(window),
    0,
    "and the first row stays selected"
  );
  await close();
});

/**
 * The site that fills in is the row Enter takes even when an open tab
 * matches the same letters strongly, and Open tabs follows it.
 */
add_task(async function the_open_tabs_follow_the_autofilled_site() {
  const { tabs } = await workAndHome(["Calendar"]);
  const site = "https://calendar.example.com/";
  await PlacesTestUtils.addVisits(
    Array(3).fill({
      uri: site,
      title: "Calendar site",
      transition: PlacesUtils.history.TRANSITIONS.TYPED,
    })
  );
  // Autofill reads the frecency Places works out after the visits.
  await Cc["@mozilla.org/places/frecency-recalculator;1"]
    .getService(Ci.nsIObserver)
    .wrappedJSObject.recalculateAnyOutdatedFrecencies();
  const rows = await rowsFor("ca");
  Assert.equal(rows[0].url, site, "the site first");
  Assert.ok(rows[0].takesEnter, "as the row Enter takes");
  Assert.ok(rows[0].fillsIn, "filled in");
  Assert.equal(rows[1].nodeId, tabs[0], "then the tab");
  Assert.equal(rows[1].section, "launcher-section-tabs", "under Open tabs");
  Assert.equal(
    rows.filter(r => r.url === site).length,
    1,
    "the site is not listed again in History"
  );
  Assert.equal(SvalLauncherTestUtils.selectedIndex(window), 0, "selected");
  await close();
  await PlacesUtils.history.clear();
});

/**
 * A page picked before for the same letters stays in the top area, above
 * the sections, as Firefox lists it, and is not repeated in History.
 */
add_task(async function a_page_picked_before_is_in_the_top_area() {
  await workAndHome([]);
  const picked = "https://example.com/sval-otter-notes";
  await PlacesTestUtils.addVisits([
    { uri: picked, title: "Otter notes" },
    { uri: "https://example.com/sval-otter-history", title: "Otter history" },
  ]);
  await UrlbarUtils.addToInputHistory(picked, "otter");
  const rows = await rowsFor("otter");
  const at = rows.findIndex(r => r.url === picked);
  Assert.equal(
    rows[at]?.provider,
    "UrlbarProviderInputHistory",
    "the picked page is listed from input history"
  );
  const firstHeading = rows.findIndex(r => r.section);
  Assert.less(at, firstHeading, "above the sections");
  Assert.ok(!rows[at].section, "under no heading");
  Assert.equal(rows.filter(r => r.url === picked).length, 1, "and only there");
  Assert.equal(
    rows[firstHeading].section,
    "launcher-section-history",
    "History follows"
  );
  await close();
  await PlacesUtils.history.clear();
});

/**
 * Firefox's row for an open pin's page stays where the pin's own row does
 * not list it, as after `%`, which lists only open tabs.
 */
add_task(async function an_open_pin_is_listed_after_percent() {
  await workAndHome([]);
  const shown = gBrowser.selectedTab;
  const url = titled("Pinned notes");
  const entry = { title: "Pinned notes", url };
  const [guid] = await favorites([entry], [entry]);
  SvalPanel.pins.select(SvalPanel.pins.slots.find(s => s.guid === guid));
  const pinTab = gBrowser.selectedTab;
  await committed(pinTab.linkedBrowser, url);
  await selectTab(shown);
  const rows = await rowsFor("% pinned");
  Assert.ok(
    rows.some(r => r.url === url),
    "the pin's page is listed"
  );
  await close();
});

/**
 * `%` with nothing after it lists every open tab, beyond the five recent
 * ones.
 */
add_task(async function percent_alone_lists_every_open_tab() {
  const { observer } = await workAndHome(
    [1, 2, 3, 4, 5, 6, 7, 8].map(n => `Tab ${n}`)
  );
  const nodes = (await SvalPanel.engine.tree()).nodes;
  const shownId = observer.nodeIdFor(gBrowser.selectedTab);
  const others = Object.entries(nodes).filter(
    ([id, n]) => n.kind === "tab" && n.content?.url && id !== shownId
  );
  const rows = await rowsFor("% ");
  const listed = rows.filter(r => r.nodeId);
  Assert.equal(listed.length, others.length, "every other tab is listed");
  Assert.greater(listed.length, 6, "more than the empty address bar's five");
  Assert.equal(listed[0].section, "launcher-section-tabs", "under Open tabs");
  await close();
});

/**
 * The web search for what was typed shows once, as the row Enter takes,
 * even when the engine suggests the same words.
 */
add_task(async function the_typed_search_shows_once() {
  const { tabs } = await workAndHome(["Calendar"]);
  await withSuggestions();
  const echo = on => fetch(`${ROOT}sval_launcher_suggestions.sjs?echo=${on}`);
  await echo("on");
  atTaskEnd(() => echo("off"));
  const rows = await rowsFor("ca");
  Assert.equal(rows[1].nodeId, tabs[0], "the tab second");
  const typed = rows.filter(
    r => r.kind === "search" && (r.suggestion ?? r.query) === "ca"
  );
  Assert.equal(typed.length, 1, "one row searches for “ca”");
  Assert.ok(
    rows.some(r => r.suggestion === "ca alpha"),
    "beside the engine's other suggestions"
  );
  await close();
  await SpecialPowers.popPrefEnv();
});
