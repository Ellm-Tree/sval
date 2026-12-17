/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */
/* import-globals-from sval_launcher_home_helpers.js */

/**
 * With nothing typed, the Launcher lists the most recently used tabs under
 * Recent tabs, then the user's top sites under Frequent sites, which the
 * topsites module answers in its order, then the user's recent searches
 * under Recent searches (launcher spec §5). A site open in a tab of any
 * workspace is left out of Frequent sites, ⇧Delete removes a recent search,
 * Settings' Recent searches switch shows and hides them, and the home page's
 * empty field lists the same rows.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_launcher_home_helpers.js",
  this
);

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);
const { TopSites } = ChromeUtils.importESModule(
  "resource:///modules/topsites/TopSites.sys.mjs"
);
const { FREQUENT_SITES, RECENT_TABS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLauncherTabs.sys.mjs"
);
const { FormHistory } = ChromeUtils.importESModule(
  "resource://gre/modules/FormHistory.sys.mjs"
);
const { DEFAULT_FORM_HISTORY_PARAM } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchSuggestionController.sys.mjs"
);
const { SearchService } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchService.sys.mjs"
);

const RECENT_HEADING = "launcher-section-recent-tabs";
const FREQUENT_HEADING = "launcher-section-frequent-sites";
const SEARCHES_HEADING = "launcher-section-recent-searches";
/** How many recent searches the empty address bar lists. */
const RECENT_SEARCHES = UrlbarPrefs.get("recentsearches.maxResults");

/**
 * Forgets every search the address bar remembers, which an earlier file's
 * searches leave behind.
 *
 * @returns {Promise<void>}
 */
function forgetSearches() {
  return FormHistory.update({
    op: "remove",
    fieldname: DEFAULT_FORM_HISTORY_PARAM,
  });
}

/**
 * Remembers `values` as searches made with the default engine, the first
 * most recently, as the address bar remembers a search it makes
 * (`UrlbarUtils.addToFormHistory`); forgotten when the task ends.
 *
 * @param {string[]} values
 */
async function searchedFor(values) {
  const { name } = await SearchService.getDefault();
  // Form history keeps times in microseconds.
  const now = Date.now() * 1000;
  await FormHistory.update(
    values.map((value, i) => ({
      op: "add",
      fieldname: DEFAULT_FORM_HISTORY_PARAM,
      value,
      source: name,
      lastUsed: now - i * 1000,
    }))
  );
  atTaskEnd(forgetSearches);
}

add_setup(failOnConsoleErrors);
add_setup(pinsSetup);
add_setup(async function () {
  await PlacesUtils.history.clear();
  await forgetSearches();
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await PlacesUtils.history.clear();
  });
});

/**
 * Leaves the tree holding this window's tab alone, so the Launcher lists
 * only the tabs a task adds, whatever an earlier file left in the profile's
 * document.
 */
async function onlyThisTab() {
  const own = SvalPanel.observer.nodeIdFor(gBrowser.selectedTab);
  for (const [id, node] of Object.entries(SvalPanel.nodes)) {
    if (node?.kind === "tab" && id !== own) {
      await SvalPanel.engine.mutate({ kind: "remove", id, now: Date.now() });
    }
  }
  await SvalPanel.refresh();
}

/**
 * A site's front page, each a site of its own (`siteOf`).
 *
 * @param {number} n
 * @returns {string}
 */
function site(n) {
  return `https://sval-frequent-${n}.test/`;
}

/**
 * Waits out a refresh already running. `TopSites.refresh` returns at once
 * while one runs, and that one may have read history before the latest
 * visits, so its notification says nothing about them.
 */
async function settledRefresh() {
  if (TopSites._refreshing) {
    await within(
      TestUtils.topicObserved("topsites-refreshed"),
      10_000,
      "the refresh already running"
    );
  }
}

/**
 * What Places holds of the sites visited, as the connection that writes it
 * and the one the module reads through each see it. They differ while a
 * transaction is open on the first.
 *
 * @returns {Promise<string>}
 */
async function placesSays() {
  const read = async db =>
    (
      await db.execute(
        `SELECT url, frecency, recalc_frecency, visit_count
         FROM moz_places WHERE url LIKE 'https://sval-%'`
      )
    ).map(row => [0, 1, 2, 3].map(i => row.getResultByIndex(i)));
  return JSON.stringify({
    threshold: PlacesUtils.history.pageFrecencyThreshold(30, 5, false),
    reader: await read(await PlacesUtils.promiseDBConnection()),
    writer: await read(await PlacesUtils.promiseUnsafeWritableDBConnection()),
  });
}

/**
 * Visits `count` sites, the first most, each past the five visits that make
 * a page a top site (`TopSites.getLinksWithDefaults`' frecency threshold),
 * and has the module read history again (`TopSites.refresh`).
 *
 * @param {number} count
 * @returns {Promise<string[]>} the module's sites, in its order.
 */
async function visitSites(count) {
  const visits = [];
  for (let n = 0; n < count; n++) {
    visits.push(
      ...Array(6 + 2 * (count - n)).fill({ uri: site(n), title: `Site ${n}` })
    );
  }
  await PlacesTestUtils.addVisits(visits);
  await settledRefresh();
  TopSites.frecentCache.expire();
  await within(TopSites.refresh(), 10_000, "the top sites refreshing");
  const sites = (await TopSites.getSites()).map(s => s.url);
  if (sites.length !== count) {
    info(`Places when the module missed a site: ${await placesSays()}`);
  }
  Assert.deepEqual(
    sites,
    Array.from({ length: count }, (_, n) => site(n)),
    "the module ranks the sites visited more first"
  );
  return sites;
}

/**
 * Tabs of Work, which the window does not show, each used by this device,
 * the first most recently; removed when the task ends.
 *
 * @param {number} count
 * @returns {Promise<string[]>} their nodes.
 */
async function recentWorkTabs(count) {
  const ids = [];
  const now = Date.now();
  for (let n = 0; n < count; n++) {
    const id = await treeTab(
      pinsFixture.work,
      `Recent ${n}`,
      `https://sval-recent-${n}.example.org/`
    );
    // Recent tabs lists only the tabs this device has used.
    SvalPanel.settings.setLastActive(id, now - n);
    atTaskEnd(() => SvalPanel.settings.forgetNode(id));
    ids.push(id);
  }
  return ids;
}

/**
 * The address bar's rows with nothing typed, once the view has the words of
 * their headings.
 *
 * @returns {Promise<object[]>} `{ url, nodeId, suggestion, providerName,
 *   heading }` per row, `heading` the Fluent id of the heading above it or
 *   null.
 */
async function emptyQueryRows() {
  await within(
    SvalLauncherTestUtils.search(window, ""),
    10_000,
    "the address bar's results"
  );
  const rows = await SvalLauncherTestUtils.rows(window);
  await TestUtils.waitForCondition(
    () => rows.every(r => r.headingId === null || r.heading !== null),
    "the headings have their words"
  );
  return rows.map(r => ({
    url: r.url,
    nodeId: r.nodeId ?? null,
    suggestion: r.suggestion ?? null,
    providerName: r.provider,
    heading: r.section,
  }));
}

add_task(async function recent_tabs_come_first_then_frequent_sites() {
  await onlyThisTab();
  const sites = await visitSites(FREQUENT_SITES + 2);
  const tabs = await recentWorkTabs(RECENT_TABS + 1);

  const rows = await emptyQueryRows();
  const recent = rows.slice(0, RECENT_TABS);
  const frequent = rows.slice(RECENT_TABS);
  Assert.deepEqual(
    recent.map(r => r.nodeId),
    tabs.slice(0, RECENT_TABS),
    "the most recently used tabs come first, as many as Recent tabs lists"
  );
  Assert.deepEqual(
    frequent.map(r => [r.providerName, r.url]),
    sites.slice(0, FREQUENT_SITES).map(url => ["UrlbarProviderTopSites", url]),
    "then the module's first sites, in its order, as many as Frequent sites lists"
  );
  Assert.deepEqual(
    rows.map(r => r.heading),
    [
      RECENT_HEADING,
      ...Array(RECENT_TABS - 1).fill(null),
      FREQUENT_HEADING,
      ...Array(FREQUENT_SITES - 1).fill(null),
    ],
    "each group under its own heading"
  );
  await closeUrlbarWithItems();
  await PlacesUtils.history.clear();
});

/**
 * A site with a tab in the tree is left out of Frequent sites, whether or not
 * Recent tabs lists the tab, and whichever of the site's pages it shows. A
 * site with no tab stays.
 */
add_task(async function a_site_open_in_a_tab_is_left_out() {
  await onlyThisTab();
  const sites = await visitSites(3);
  // A tab this device never showed, so no recent tab, at another page of
  // the second site.
  await treeTab(pinsFixture.work, "Open page", `${sites[1]}some/page`);

  const rows = await emptyQueryRows();
  Assert.ok(
    rows.every(r => r.providerName === "UrlbarProviderTopSites"),
    "Recent tabs lists no tab this device never used"
  );
  Assert.deepEqual(
    rows.map(r => r.url),
    [sites[0], sites[2]],
    "Frequent sites leaves out the site with a tab, and keeps the others"
  );
  Assert.equal(rows[0].heading, FREQUENT_HEADING, "under Frequent sites");
  await closeUrlbarWithItems();
  await PlacesUtils.history.clear();
});

/**
 * A page the user visits often after the list was first read joins it while
 * the browser runs: Places' rank change after each visit has the module read
 * the list again (`topsites-refresh-on-rank-change.patch`).
 */
add_task(async function a_site_made_frequent_later_joins_the_launcher() {
  await onlyThisTab();
  await visitSites(2);
  const later = "https://sval-later.example.com/";
  await PlacesTestUtils.addVisits(
    Array(15).fill({ uri: later, title: "Later" })
  );
  // Places announces the visits' rank change before it commits them
  // (`InsertVisitedURIs::Run`), so the refresh that change starts may read
  // history without them, and any read fills the module's cache. Every
  // frecency and refresh settles before the cache expires, so the refresh
  // the rank change below starts is the one that reads history.
  await Cc["@mozilla.org/places/frecency-recalculator;1"]
    .getService(Ci.nsIObserver)
    .wrappedJSObject.recalculateAnyOutdatedFrecencies();
  await settledRefresh();
  // The module's history cache answers for `LinksCache`'s expiration time;
  // expiring it stands for that time passing.
  TopSites.frecentCache.expire();
  const refreshed = TestUtils.topicObserved("topsites-refreshed");
  PlacesObservers.notifyListeners([new PlacesRanking()]);
  await within(refreshed, 10_000, "the top sites refreshing after the visits");
  Assert.ok(
    (await TopSites.getSites()).some(s => s.url === later),
    "the page is a top site"
  );
  const rows = await emptyQueryRows();
  Assert.ok(
    rows.some(r => r.url === later),
    "the Launcher lists it with nothing typed"
  );
  await closeUrlbarWithItems();
  await PlacesUtils.history.clear();
});

/**
 * The searches the user made last with the default engine follow the
 * frequent sites, newest first, as many as Recent searches lists. ⇧Delete
 * forgets one, and it does not come back.
 */
add_task(async function recent_searches_follow_the_frequent_sites() {
  await onlyThisTab();
  const sites = await visitSites(1);
  const searches = Array.from(
    { length: RECENT_SEARCHES + 1 },
    (_, n) => `sval recent search ${n}`
  );
  await searchedFor(searches);

  const rows = await emptyQueryRows();
  Assert.deepEqual(
    rows.map(r => [r.providerName, r.url ?? r.suggestion]),
    [
      ["UrlbarProviderTopSites", sites[0]],
      ...searches
        .slice(0, RECENT_SEARCHES)
        .map(value => ["UrlbarProviderRecentSearches", value]),
    ],
    "the frequent site, then the newest searches, as many as the list holds"
  );
  Assert.deepEqual(
    rows.map(r => r.heading),
    [
      FREQUENT_HEADING,
      SEARCHES_HEADING,
      ...Array(RECENT_SEARCHES - 1).fill(null),
    ],
    "the searches under Recent searches"
  );

  const isGone = r => r.suggestion === searches[0];
  const index = SvalLauncherTestUtils.shownRows(window).findIndex(isGone);
  SvalLauncherTestUtils.select(window, index);
  EventUtils.synthesizeKey("KEY_Delete", { shiftKey: true });
  await TestUtils.waitForCondition(
    () => !SvalLauncherTestUtils.shownRows(window).some(isGone),
    "⇧Delete takes the search's row away"
  );
  await TestUtils.waitForCondition(
    async () =>
      !(await FormHistory.count({
        fieldname: DEFAULT_FORM_HISTORY_PARAM,
        value: searches[0],
      })),
    "and forgets the search"
  );
  await closeUrlbarWithItems();

  const again = await emptyQueryRows();
  Assert.deepEqual(
    again
      .filter(r => r.providerName === "UrlbarProviderRecentSearches")
      .map(r => r.suggestion),
    searches.slice(1),
    "reopening lists the other searches, without the one forgotten"
  );
  await closeUrlbarWithItems();
  await PlacesUtils.history.clear();
});

/**
 * Turns Recent searches in Settings › Search and Launcher › Launcher
 * suggestions on or off, as a person does, and closes Settings.
 *
 * @param {boolean} on
 */
async function recentSearchesInSettings(on) {
  // In a tab of its own. Settings opened by its address loads in the
  // selected tab when that tab is empty, and closing it would then close
  // this window's last tab.
  const view = await SvalSettingsTestUtils.open();
  await view.show("search");
  const control = await view.settingDrawn("enableRecentSearches");
  Assert.equal(
    view.sectionOf(control),
    "svalAddressBarSuggestions",
    "Recent searches is in Launcher suggestions"
  );
  Assert.equal(control.localName, "sval-switch", "as a switch");
  Assert.notEqual(control.checked, on, "the switch is the other way");
  control.scrollIntoView({ block: "center" });
  await clickOn(control, "the control");
  await TestUtils.waitForCondition(
    () => UrlbarPrefs.get("suggest.recentsearches") === on,
    `the switch turns Recent searches ${on ? "on" : "off"}`
  );
  await SvalSettingsTestUtils.closeAll();
}

/**
 * Settings' Recent searches switch shows and hides the empty Launcher's
 * Recent searches section.
 */
add_task(async function the_recent_searches_switch_shows_and_hides_them() {
  atTaskEnd(() =>
    Services.prefs.clearUserPref("browser.urlbar.suggest.recentsearches")
  );
  await onlyThisTab();
  // A frequent site, so the list has a row with the searches turned off:
  // with no row at all the address bar's view stays closed.
  const sites = await visitSites(1);
  await searchedFor(["sval switch search 0", "sval switch search 1"]);
  // Recent tabs may list the Settings tab the switch is turned in, which
  // this window showed; the task reads the other groups.
  const listed = rows =>
    rows
      .filter(r => r.providerName !== "SvalLauncherTabs")
      .map(r => [r.providerName, r.url ?? r.suggestion, r.heading]);

  await recentSearchesInSettings(false);
  Assert.deepEqual(
    listed(await emptyQueryRows()),
    [["UrlbarProviderTopSites", sites[0], FREQUENT_HEADING]],
    "turned off, the Launcher lists the frequent site and no recent search"
  );
  await closeUrlbarWithItems();

  await recentSearchesInSettings(true);
  Assert.deepEqual(
    listed(await emptyQueryRows()),
    [
      ["UrlbarProviderTopSites", sites[0], FREQUENT_HEADING],
      [
        "UrlbarProviderRecentSearches",
        "sval switch search 0",
        SEARCHES_HEADING,
      ],
      ["UrlbarProviderRecentSearches", "sval switch search 1", null],
    ],
    "turned on, it lists the searches under Recent searches"
  );
  await closeUrlbarWithItems();
  await PlacesUtils.history.clear();
});

add_task(async function the_home_field_lists_the_same_groups() {
  await onlyThisTab();
  await visitSites(2);
  await recentWorkTabs(2);
  await searchedFor(["sval home search"]);
  const { tab } = await homeTab();
  const browser = tab.linkedBrowser;

  await within(
    SvalLauncherTestUtils.opened(window, () =>
      EventUtils.synthesizeMouseAtCenter(gURLBar.inputField, {})
    ),
    10_000,
    "a click opens the address bar's view"
  );
  await SvalLauncherTestUtils.answered(window);
  const urlbar = await closeUrlbarWithItems();
  const heading = id =>
    `## ${fluentText("sval/launcher.ftl", id, { attribute: "label" })}`;
  Assert.deepEqual(
    urlbar.filter(item => item.startsWith("## ")),
    [
      heading(RECENT_HEADING),
      heading(FREQUENT_HEADING),
      heading(SEARCHES_HEADING),
    ],
    "the address bar lists Recent tabs, Frequent sites, then Recent searches"
  );
  Assert.ok(
    urlbar.some(item => item.includes("sval-frequent-0.test")),
    "with the top site"
  );
  Assert.ok(
    urlbar.some(item => item.includes("sval home search")),
    "and the search"
  );

  await BrowserTestUtils.synthesizeMouseAtCenter(".search input", {}, browser);
  const home = await untilHomeLists(browser, urlbar);
  Assert.deepEqual(home.items, urlbar, "the field lists the same rows");
  await PlacesUtils.history.clear();
});
