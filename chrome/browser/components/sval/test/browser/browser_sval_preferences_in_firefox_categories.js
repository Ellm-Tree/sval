/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * The settings Sval adds to Settings' categories (spec §10.8): the search
 * engine's one control in Search and Launcher, with the Launcher's
 * sections, ad blocking first in Privacy and protection with the
 * bookmarklets switch in its Advanced, the private windows' card in History
 * and data, the address bar's host and its buttons in Appearance, the
 * release candidates switch, the log level, about:config and the privacy
 * link in About, and what Firefox's own categories keep or lose.
 * `browser_sval_preferences_layout.js` and
 * `browser_sval_preferences_sync_and_agents.js` cover the rest of the page;
 * their shared helpers are in `sval_preferences_helpers.js`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { SearchService } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchService.sys.mjs"
);

/**
 * One topic, one place: the search engine is chosen only in Firefox's Search
 * category, and Kagi's card sits there beside it while Kagi is the engine.
 */
// No setting here logs an error in the window it is set from.
add_setup(failOnConsoleErrors);

add_task(async function the_search_engine_has_one_control() {
  await SearchService.init();
  const original = await SearchService.getDefault();
  registerCleanupFunction(() =>
    SearchService.setDefault(original, SearchService.CHANGE_REASON.UNKNOWN)
  );
  const kagiEngine = SearchService.getEngineById("kagi");
  await SearchService.setDefault(kagiEngine, SearchService.CHANGE_REASON.USER);
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("search");
  const engineControl = () => ui.view.setting("defaultEngineNormal");
  await TestUtils.waitForCondition(
    () =>
      engineControl()?.checkVisibility() &&
      ui.view.paneOf(engineControl()) === "search",
    "the Search category shows the engine control"
  );

  const doc = ui.page.document;
  Assert.equal(
    doc.querySelectorAll("#defaultEngineNormal").length,
    1,
    "the page has one default-engine control"
  );
  Assert.equal(
    doc.querySelectorAll(
      ':is(input[type="radio"], sval-choice)[name*="search"]'
    ).length,
    0,
    "and sval adds no second one"
  );
  Assert.equal(
    ui.view.nav().filter(entry => /search/i.test(entry.pane)).length,
    1,
    "one category is about search"
  );

  const kagi = doc.getElementById("sval-kagi-card");
  Assert.equal(
    ui.view.paneOf(kagi),
    "search",
    "Kagi's card is in the Search category"
  );
  await TestUtils.waitForCondition(
    () => kagi.checkVisibility(),
    "and showing there"
  );

  const other = (await SearchService.getVisibleEngines()).find(
    engine => engine.id !== kagiEngine.id
  );
  const changed = TestUtils.topicObserved(
    "browser-search-engine-modified",
    (_subject, data) => data === "engine-default"
  );
  await ui.view.choose("defaultEngineNormal", other.name);
  await within(changed, 10_000, "the default search engine changing");
  Assert.equal(
    (await SearchService.getDefault()).id,
    other.id,
    "the control changes the default engine"
  );
  await TestUtils.waitForCondition(
    () => !kagi.checkVisibility(),
    "and Kagi's card goes with Kagi"
  );
});

/**
 * Ad and tracker blocking is the first card in Privacy and protection, and
 * its level is the pref.
 */
add_task(async function ad_blocking_is_first_in_privacy_and_protection() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.adblock.level", "strict"]],
  });
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("privacy");
  await TestUtils.waitForCondition(
    () => ui.view.section("svalBlocking")?.checkVisibility(),
    "Privacy and protection is showing"
  );
  const first = ui.view.paneElement("privacy").querySelector(".sval-card");
  Assert.equal(
    ui.view.sectionOf(first),
    "svalBlocking",
    "blocking is the first card"
  );
  const level = first.querySelector('sval-choice[name="sval-blocking-level"]');
  await choiceDrawn(level);
  const checked = level.selectedOption;
  Assert.equal(checked?.value, "strict", "it shows the level in force");
  Assert.ok(choiceRadio(checked).checked, "its radio is checked");
  Assert.ok(checked.checkVisibility(), "where it can be seen");
});

/**
 * The bookmarklets switch is a card of its own in Privacy and protection's
 * Advanced, and it is the pref.
 */
add_task(async function bookmarklets_are_an_advanced_setting() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("privacy");
  const advanced = () => ui.byId("sval-privacy-advanced");
  await TestUtils.waitForCondition(
    () => advanced() && ui.view.summaryOf(advanced()).checkVisibility(),
    "Privacy and protection shows its Advanced"
  );
  const bookmarklets = ui.byId("sval-bookmarklets");
  Assert.equal(ui.view.sectionOf(bookmarklets), "svalBookmarklets");
  Assert.equal(
    ui.view.advancedOf(bookmarklets),
    advanced(),
    "in the category's Advanced"
  );
  Assert.ok(!bookmarklets.checkVisibility(), "the switch is advanced");
  ui.view.summaryOf(advanced()).click();
  Assert.ok(bookmarklets.checkVisibility(), "and shows once Advanced opens");
  Assert.ok(bookmarklets.checked, "on by default");
  bookmarklets.click();
  Assert.ok(
    !Services.prefs.getBoolPref("browser.sval.favorites.bookmarklets"),
    "off writes the pref"
  );
  Services.prefs.clearUserPref("browser.sval.favorites.bookmarklets");
  await TestUtils.waitForCondition(
    () => bookmarklets.checked,
    "a change from elsewhere moves the switch"
  );
});

/**
 * History and data has a Private windows card, its last, whose switch is
 * Gecko's pref for notifications in private windows, off as Sval ships it.
 */
add_task(async function private_window_notifications_are_a_setting() {
  const PREF = "dom.webnotifications.privateBrowsing.enabled";
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("browsingData");
  const toggle = () => ui.byId("sval-private-notifications");
  await TestUtils.waitForCondition(
    () => toggle()?.checkVisibility(),
    "History and data shows the private windows switch"
  );
  Assert.equal(
    ui.view.sectionOf(toggle()),
    "svalPrivateWindows",
    "in the Private windows card"
  );
  Assert.deepEqual(
    ui.view.sectionIds("browsingData"),
    ["svalHistory", "svalCookies", "svalPrivateWindows"],
    "which comes after History and the cookies"
  );
  Assert.ok(!toggle().checked, "off by default");
  toggle().click();
  Assert.ok(Services.prefs.getBoolPref(PREF), "on writes the pref");
  Services.prefs.clearUserPref(PREF);
  await TestUtils.waitForCondition(
    () => !toggle().checked,
    "a change from elsewhere moves the switch"
  );
});

/**
 * The same card holds Gecko's choice to delete a private window's downloaded
 * files, off as Gecko ships it.
 */
add_task(async function deleting_private_downloads_is_a_setting() {
  const PREF = "browser.download.deletePrivate";
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("browsingData");
  const toggle = () => ui.byId("sval-private-delete-downloads");
  await TestUtils.waitForCondition(
    () => toggle()?.checkVisibility(),
    "History and data shows the switch"
  );
  Assert.equal(
    ui.view.sectionOf(toggle()),
    "svalPrivateWindows",
    "in the Private windows card"
  );
  Assert.ok(!toggle().checked, "off by default");
  toggle().click();
  Assert.ok(Services.prefs.getBoolPref(PREF), "on writes the pref");
  Services.prefs.clearUserPref(PREF);
  await TestUtils.waitForCondition(
    () => !toggle().checked,
    "the switch follows the pref"
  );
});

/**
 * Appearance holds the address bar's display choice, in the card after the
 * address bar's place, and each segment is the pref.
 */
add_task(async function the_address_bar_display_is_a_setting() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("appearance");
  const radio = value => {
    const option = ui.page.document.querySelector(
      `sval-choice[name="sval-urlbar-display"] > sval-choice-option[value="${value}"]`
    );
    return option?.shadowRoot && choiceRadio(option);
  };
  await TestUtils.waitForCondition(
    () => radio("domain")?.checkVisibility(),
    "Appearance shows the choice"
  );
  const sections = ui.view.sectionIds("appearance");
  const own = ui.view.sectionOf(radio("domain").getRootNode().host);
  Assert.equal(own, "svalAddressDisplay", "in a card of its own");
  Assert.equal(
    sections[sections.indexOf(own) - 1],
    "svalAddressBar",
    "after the address bar's place"
  );
  const exampleTail = () =>
    ui.byId("sval-urlbar-example").querySelector(".sval-urlbar-tail")
      .textContent;
  Assert.ok(radio("domain").checked, "the site name by default");
  Assert.equal(exampleTail(), "", "the example shows the site alone");
  radio("path").click();
  Assert.equal(
    Services.prefs.getStringPref("browser.sval.urlbar.display"),
    "path",
    "a segment writes the pref"
  );
  Assert.ok(exampleTail(), "the example shows its path");
  Assert.ok(!/[?#]/.test(exampleTail()), "and nothing after it");
  radio("full").click();
  Assert.ok(exampleTail().includes("?"), "the full address has its query");
  Services.prefs.clearUserPref("browser.sval.urlbar.display");
  await TestUtils.waitForCondition(
    () => radio("domain").checked && exampleTail() === "",
    "a change from elsewhere moves the choice"
  );
});

/**
 * Search and Launcher lists the Launcher's sections in their order (launcher
 * spec §5), each with how many rows it lists and a switch: moving a row
 * writes the order, a limit writes the section's pref, a switch takes the
 * section out of the order and turns off the sources it suggests from, and
 * a change from elsewhere redraws the list.
 */
add_task(async function the_launchers_sections_are_settings() {
  const ORDER = "browser.sval.launcher.order";
  const LIMIT = "browser.sval.launcher.limit.";
  const PRIVATE = "browser.search.suggest.enabled.private";
  // Firefox's prefs for whether the Launcher suggests from a section's
  // source at all.
  const SOURCES = {
    tabs: ["browser.urlbar.suggest.openpage"],
    favorites: ["browser.urlbar.suggest.bookmark"],
    commands: [],
    history: ["browser.urlbar.suggest.history"],
    suggestions: [
      "browser.search.suggest.enabled",
      "browser.urlbar.suggest.searches",
    ],
  };
  const KEYS = Object.keys(SOURCES);
  const sourcedNow = key =>
    SOURCES[key].map(name => Services.prefs.getBoolPref(name));
  const touched = [
    ORDER,
    PRIVATE,
    ...KEYS.map(key => LIMIT + key),
    ...Object.values(SOURCES).flat(),
  ];
  // The switches write these through the page, so the task puts each back
  // as it found it. The harness's profile turns search suggestions off.
  const found = touched.map(name => [
    name,
    Services.prefs.prefHasUserValue(name) ? userValueOf(name) : undefined,
  ]);
  atTaskEnd(() => {
    for (const [name, value] of found) {
      if (value === undefined) {
        Services.prefs.clearUserPref(name);
      } else {
        setUserValue(name, value);
      }
    }
  });
  Assert.deepEqual(
    sourcedNow("suggestions"),
    [false, false],
    "the harness starts with search suggestions off"
  );
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("search");
  const ID = "sval-launcher-sections";
  const list = () => ui.byId(ID);
  const row = key =>
    list().querySelector(`.sval-launcher-section[data-section="${key}"]`);
  const toggle = key =>
    row(key)?.querySelector('sval-switch[data-role="show"]');
  const limit = key =>
    row(key)?.querySelector('sval-select[data-role="limit"]');
  const order = () => Services.prefs.getCharPref(ORDER);
  const sourced = sourcedNow;
  /** Each section's row, top to bottom: its key and the limit it shows. */
  const rows = () =>
    [...list().querySelectorAll(".sval-launcher-section")]
      .filter(el => KEYS.includes(el.dataset.section))
      .map(el => [
        el.dataset.section,
        limit(el.dataset.section).hidden
          ? null
          : limit(el.dataset.section).value,
      ]);
  const flip = async (key, what) => {
    const control = toggle(key);
    control.scrollIntoView({ block: "center" });
    await clickOn(control, what);
  };
  // The list draws again after each pref a switch writes, on a later turn,
  // so a section's row is read once the list shows it on or off: its
  // switch, and its limit, which only a section that is on offers.
  const drawnAs = (key, on, what) =>
    TestUtils.waitForCondition(
      () =>
        toggle(key)?.checked === on &&
        limit(key).hidden === !on &&
        ui.view.movableRows(ID).includes(row(key)) ===
          order().split(",").includes(key),
      what
    );
  await TestUtils.waitForCondition(
    () => list()?.checkVisibility() && rows().length === KEYS.length,
    "Search and Launcher lists the sections"
  );
  Assert.equal(
    ui.view.sectionOf(list()),
    "svalLauncher",
    "in the Launcher's card"
  );
  Assert.deepEqual(
    rows(),
    [
      ["tabs", "4"],
      ["favorites", "3"],
      ["commands", "3"],
      ["history", "5"],
      ["suggestions", null],
    ],
    "in the default order, with the default limits of those switched on"
  );
  for (const key of KEYS) {
    Assert.equal(
      toggle(key).checked,
      key !== "suggestions",
      `${key}'s switch says whether the Launcher lists it`
    );
    Assert.deepEqual(
      limit(key).choices.map(([value]) => value),
      ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"],
      `${key} lists one row to ten, and no choice of none`
    );
    Assert.ok(
      !row(key).querySelector("sval-button, button"),
      `${key}'s row has no button to move, show or hide it`
    );
  }

  const at = key =>
    ui.view.movableRows(ID).findIndex(el => el.dataset.section === key);
  await ui.view.moveRowByKeys(ID, at("history"), -1);
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,history,commands,suggestions",
    "moving History up writes the order"
  );
  await TestUtils.waitForCondition(
    () => rows()[2][0] === "history",
    "the list follows"
  );
  await TestUtils.waitForCondition(
    () => ui.view.focusedRow(ID)?.dataset.section === "history",
    "and the focus stays on History's row"
  );

  await pickOption(limit("history"), "1");
  Assert.equal(
    Services.prefs.getIntPref(`${LIMIT}history`),
    1,
    "a limit writes its section's pref"
  );

  Services.prefs.clearUserPref(ORDER);
  Services.prefs.clearUserPref(`${LIMIT}history`);
  await TestUtils.waitForCondition(
    () => rows()[3][0] === "history" && rows()[3][1] === "5",
    "a change from elsewhere redraws the list"
  );

  // A section's switch takes it out of the Launcher: out of the order, and
  // off at its source, so it is suggested nowhere.
  await flip("history", "History's switch");
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,commands,suggestions",
    "off leaves History out of the order"
  );
  Assert.deepEqual(sourced("history"), [false], "and turns its source off");
  await drawnAs(
    "history",
    false,
    "the list draws History off, with no limit to choose"
  );
  Assert.deepEqual(
    rows().map(([key]) => key),
    ["tabs", "favorites", "commands", "suggestions", "history"],
    "a section left out is listed last"
  );
  Assert.ok(
    !ui.view.movableRows(ID).includes(row("history")),
    "and has no place to be moved to"
  );
  await flip("history", "History's switch");
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,commands,suggestions,history",
    "on lists it again, after the others"
  );
  Assert.deepEqual(sourced("history"), [true], "from its source");
  await drawnAs("history", true, "with its limit back");

  // Sval's commands have no source of Firefox's: the order alone.
  await flip("commands", "the commands' switch");
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,suggestions,history",
    "off leaves the commands out of the order"
  );
  await drawnAs("commands", false, "the list draws the commands off");
  await flip("commands", "the commands' switch");
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,suggestions,history,commands",
    "and on lists them again"
  );
  await drawnAs("commands", true, "the list draws the commands on");

  // Search suggestions write both of Firefox's prefs, and hold the choice
  // for private windows while they are on.
  const privately = () => row("suggestions-private");
  Assert.ok(!privately(), "suggestions that are off offer no private row");
  await flip("suggestions", "the suggestions' switch");
  await TestUtils.waitForCondition(
    () => sourced("suggestions").every(Boolean),
    "on turns suggestions on at both sources"
  );
  Assert.equal(
    order(),
    "tabs,favorites,suggestions,history,commands",
    "at the place they kept in the order"
  );
  await drawnAs("suggestions", true, "the list draws suggestions on");
  await TestUtils.waitForCondition(
    () => privately()?.checkVisibility(),
    "with a row for private windows under them"
  );
  Assert.equal(limit("suggestions").value, "3", "three rows by default");
  Assert.ok(
    !privately().querySelector("sval-select"),
    "the private windows' row is a switch alone"
  );
  const inPrivate = privately().querySelector('sval-switch[data-role="show"]');
  Assert.ok(!inPrivate.checked, "off as Firefox ships it");
  inPrivate.scrollIntoView({ block: "center" });
  await clickOn(inPrivate, "the private windows' switch");
  await TestUtils.waitForCondition(
    () => Services.prefs.getBoolPref(PRIVATE),
    "on shows suggestions in private windows"
  );
  Assert.equal(
    order(),
    "tabs,favorites,suggestions,history,commands",
    "and leaves the order alone"
  );

  // The list draws again with the private windows' choice.
  await TestUtils.waitForCondition(() => {
    const again = privately()?.querySelector('sval-switch[data-role="show"]');
    return again && again !== inPrivate && again.checked;
  }, "the private windows' switch is drawn on");
  await flip("suggestions", "the suggestions' switch");
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,history,commands",
    "off leaves suggestions out of the order"
  );
  Assert.deepEqual(sourced("suggestions"), [false, false], "at both sources");
  await TestUtils.waitForCondition(
    () => !privately(),
    "and the private windows' row goes"
  );
  await drawnAs("suggestions", false, "the list draws suggestions off");
  await flip("suggestions", "the suggestions' switch");
  await TestUtils.waitForCondition(
    () => order() === "tabs,favorites,history,commands,suggestions",
    "on lists suggestions again, after the others"
  );
  Assert.deepEqual(sourced("suggestions"), [true, true], "from both sources");
});

/**
 * About holds the release candidates switch after Firefox's update settings,
 * on a build that updates itself on the release channel, and it is the pref.
 */
add_task(async function release_candidates_is_a_setting_in_about() {
  useUpdateChannel("release");
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.sval.update.releaseCandidates")
  );
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("about");
  const toggle = () => ui.byId("sval-release-candidates");
  await TestUtils.waitForCondition(
    () => toggle()?.checkVisibility(),
    "About shows the switch"
  );
  const sections = ui.view.sectionIds("about");
  Assert.equal(
    sections[sections.indexOf(ui.view.sectionOf(toggle())) - 1],
    "svalAppUpdates",
    "after Firefox's update settings"
  );
  Assert.ok(!toggle().checked, "off by default");
  toggle().click();
  Assert.ok(
    Services.prefs.getBoolPref("browser.sval.update.releaseCandidates"),
    "on writes the pref"
  );
  Services.prefs.clearUserPref("browser.sval.update.releaseCandidates");
  await TestUtils.waitForCondition(
    () => !toggle().checked,
    "a change from elsewhere moves the switch"
  );
});

add_task(async function about_has_the_log_level_in_its_advanced() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("about");
  const summary = () => {
    const advanced = ui.view.advanced("about");
    return advanced && ui.view.summaryOf(advanced);
  };
  await TestUtils.waitForCondition(
    () => summary()?.checkVisibility(),
    "About shows its Advanced"
  );
  const select = ui.byId("sval-loglevel");
  Assert.ok(!select.checkVisibility(), "the log level is advanced");
  summary().click();
  Assert.ok(select.checkVisibility(), "and shows once Advanced opens");
  Assert.equal(select.value, "Warn", "at Sval's default");
  await pickOption(select, "Debug");
  Assert.equal(Services.prefs.getStringPref("browser.sval.loglevel"), "Debug");
  Services.prefs.clearUserPref("browser.sval.loglevel");
  await TestUtils.waitForCondition(
    () => select.value === "Warn",
    "a change from elsewhere moves the select"
  );
});

/**
 * About's Advanced holds the way to advanced preferences, which opens
 * about:config.
 */
add_task(async function about_config_is_in_abouts_advanced() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("about");
  const summary = () => {
    const advanced = ui.view.advanced("about");
    return advanced && ui.view.summaryOf(advanced);
  };
  await TestUtils.waitForCondition(
    () => summary()?.checkVisibility(),
    "About shows its Advanced"
  );
  const button = ui.byId("sval-advanced-open");
  Assert.equal(
    ui.view.paneOf(button),
    "about",
    "the way to about:config is in About"
  );
  Assert.ok(!button.checkVisibility(), "in its Advanced");
  summary().click();
  Assert.ok(button.checkVisibility(), "and shows once Advanced opens");
  const config = BrowserTestUtils.waitForNewTab(gBrowser, "about:config");
  button.click();
  BrowserTestUtils.removeTab(
    await within(config, 10_000, "about:config opening")
  );
});

/**
 * About's Advanced holds the way to troubleshooting information, which
 * opens about:support, as Firefox's Help menu did.
 */
add_task(async function troubleshooting_information_is_in_abouts_advanced() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("about");
  const summary = () => {
    const advanced = ui.view.advanced("about");
    return advanced && ui.view.summaryOf(advanced);
  };
  await TestUtils.waitForCondition(
    () => summary()?.checkVisibility(),
    "About shows its Advanced"
  );
  const button = ui.byId("sval-troubleshooting-open");
  Assert.equal(ui.view.paneOf(button), "about", "it is in About");
  Assert.ok(!button.checkVisibility(), "in its Advanced");
  summary().click();
  Assert.ok(button.checkVisibility(), "and shows once Advanced opens");
  const support = BrowserTestUtils.waitForNewTab(gBrowser, "about:support");
  button.click();
  BrowserTestUtils.removeTab(
    await within(support, 10_000, "about:support opening")
  );
});

/**
 * About links to Sval's privacy policy, beside Get help. The test opens no
 * tab: the harness allows no connection to a host off its own server.
 */
add_task(async function about_links_to_the_privacy_policy() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("about");
  const link = () => ui.byId("supportPrivacy");
  await TestUtils.waitForCondition(
    () => link()?.checkVisibility(),
    "About shows the privacy link"
  );
  Assert.equal(ui.view.sectionOf(link()), "svalHelp", "in the support links");
  const { href, newTab } = ui.view.link("supportPrivacy");
  Assert.equal(
    href,
    "https://sval.app/privacy/",
    "it leads to the privacy policy"
  );
  Assert.ok(newTab, "in a new tab");
});

/**
 * About links to r/Sval and Sval's Bluesky beside the privacy policy, each
 * with its service's logo.
 */
add_task(async function about_links_to_sval_on_reddit_and_bluesky() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("about");
  for (const [id, url, logo] of [
    ["svalReddit", "https://www.reddit.com/r/Sval/", "reddit.svg"],
    [
      "svalBluesky",
      "https://bsky.app/profile/sval-browser.bsky.social",
      "bluesky.svg",
    ],
  ]) {
    await TestUtils.waitForCondition(
      () => ui.byId(id)?.checkVisibility(),
      `About shows ${id}`
    );
    Assert.equal(ui.view.sectionOf(ui.byId(id)), "svalHelp", "in Help");
    const { href, newTab } = ui.view.link(id);
    Assert.equal(href, url, `${id} leads to its page`);
    Assert.ok(newTab, "in a new tab");
    Assert.ok(
      ui.byId(id).querySelector(".sval-setting-icon")?.src.endsWith(logo),
      `${id} shows its logo`
    );
  }
});

/**
 * Appearance links to no Firefox Home, and the default browser is offered
 * once in General, not again beside the home page's settings.
 */
add_task(async function no_firefox_home_link_and_one_default_browser() {
  await BrowserTestUtils.withNewTab("about:preferences", async browser => {
    const view = await SvalSettingsTestUtils.ready(
      gBrowser.getTabForBrowser(browser)
    );
    // Each pane's groups render after the pane shows, so a group of the
    // same pane drawn first proves a missing one is left out.
    const drawn = id =>
      within(
        TestUtils.waitForCondition(() => view.section(id)?.checkVisibility()),
        10_000,
        `the ${id} group showing`
      );
    await view.show("appearance");
    await drawn("svalAppearance");
    const home = view.byId("related-settings-home-link");
    Assert.ok(!home?.checkVisibility(), "no link to Firefox Home");

    await view.show("general");
    await drawn("svalHome");
    Assert.ok(
      !view.section("defaultBrowserHome"),
      "the home page's settings offer no default browser"
    );
    Assert.equal(
      view.sectionCount("svalDefaultBrowser"),
      1,
      "which General offers once"
    );
  });
});

/**
 * Text you select in Settings is what Copy copies, though Settings opens
 * with its search box focused.
 */
add_task(async function copy_copies_the_text_you_select() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("appearance");
  // A card's line of words: its heading starts with the card's icon, which
  // a click would land on.
  const text = () =>
    ui.view
      .section("svalPanel")
      ?.querySelector(".sval-settings-section-description");
  await TestUtils.waitForCondition(
    () => text()?.checkVisibility(),
    "Appearance shows its cards"
  );
  // A person scrolls to text below the window's bottom before clicking it.
  text().scrollIntoView({ block: "center", behavior: "instant" });
  ui.view.searchField.focus();
  // A click on text selects it; the text is no control, which the a11y
  // checks require of whatever a click lands on.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  for (let clickCount = 1; clickCount <= 3; clickCount++) {
    EventUtils.synthesizeMouse(text(), 4, 4, { clickCount }, ui.page);
  }
  AccessibilityUtils.resetEnv();
  const selected = ui.page.getSelection().toString();
  Assert.ok(selected.trim(), "a triple-click selects the text");
  await SimpleTest.promiseClipboardChange(selected, () =>
    document.getElementById("menu_copy").doCommand()
  );
});

/**
 * Never remember history turns off history and form history, and leaves every
 * window as it is.
 */
add_task(async function never_remember_history_is_not_private_browsing() {
  const HISTORY = "places.history.enabled";
  const FORMS = "browser.formfill.enable";
  const ALWAYS_PRIVATE = "browser.sval.privateWindows.always";
  await SpecialPowers.pushPrefEnv({
    set: [
      [HISTORY, true],
      [FORMS, true],
      [ALWAYS_PRIVATE, false],
      ["privacy.history.custom", false],
    ],
  });
  const ui = await openSettings();
  await ui.view.show("browsingData");
  const group = () => ui.view.setting("historyMode");
  const radio = value => {
    const option = group()?.querySelector(
      `sval-choice-option[value="${value}"]`
    );
    return option?.shadowRoot && choiceRadio(option);
  };
  await TestUtils.waitForCondition(
    () => radio("dontremember")?.checkVisibility(),
    "History shows its choices"
  );
  // Sval empties its cache as it quits, which Firefox's code counts among
  // the custom choices.
  Assert.equal(group().value, "custom", "Sval's defaults are custom");
  radio("dontremember").click();
  await TestUtils.waitForCondition(
    () => !Services.prefs.getBoolPref(HISTORY),
    "Never remember history turns history off"
  );
  Assert.ok(!Services.prefs.getBoolPref(FORMS), "and form history");
  Assert.ok(
    !Services.prefs.getBoolPref(ALWAYS_PRIVATE),
    "and new windows stay normal"
  );
  await TestUtils.waitForCondition(
    () => group().value === "dontremember",
    "and stays the choice shown"
  );
  await SpecialPowers.popPrefEnv();
});
