/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * The layout of about:preferences (spec §10.8): Sval's categories in the nav, in
 * order, each opening its pane, with a plain open landing on Sync and old
 * addresses landing where their topic is. Advanced settings are Advanced
 * disclosures at each category's or card's foot, and settings search finds
 * moved and advanced settings.
 * `browser_sval_preferences_placement.js`,
 * `browser_sval_preferences_sync_and_agents.js` and
 * `browser_sval_preferences_in_firefox_categories.js` cover the rest of the
 * page; their shared helpers are in `sval_preferences_helpers.js`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const CATEGORIES = ["sync", "links", "sites", "extensions", "agents"];

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

add_task(async function sval_categories_are_in_the_preferences_nav() {
  await panelWithFolder(null);
  const ui = await openSettings();
  Assert.ok(
    SvalSettingsTestUtils.isSettingsURL(ui.tab.linkedBrowser.currentURI.spec),
    "settings is the settings page"
  );
  const nav = ui.view.nav().map(entry => entry.pane);
  for (const pane of CATEGORIES) {
    Assert.ok(nav.includes(pane), `${pane} is in the nav`);
  }

  for (const pane of CATEGORIES) {
    await ui.view.show(pane);
    await TestUtils.waitForCondition(
      () => ui.view.isShown(pane),
      `${pane} shows its pane`
    );
    Assert.ok(ui.view.paneTitle(pane), "with its title");
    for (const other of CATEGORIES.filter(o => o !== pane)) {
      Assert.ok(!ui.view.isShown(other), `and hides ${other}`);
    }
    Assert.equal(ui.view.shownPane, pane, "and every other category");
  }
});

add_task(async function a_plain_open_lands_on_svals_sync_category() {
  await SvalSettingsTestUtils.closeAll();
  await panelWithFolder(null);
  const view = await SvalSettingsTestUtils.open();
  Assert.equal(
    view.tab.linkedBrowser.currentURI.spec,
    SvalSettingsTestUtils.address("sync")
  );
  await TestUtils.waitForCondition(
    () => view.isShown("sync"),
    "at Sval's Sync category"
  );
  await TestUtils.waitForCondition(
    () => view.document.activeElement === view.paneTitle("sync"),
    "with the caret on the pane's title"
  );
});

/**
 * The nav, top to bottom: the categories a person sees, then About after a
 * separator.
 */
const NAV = [
  "general",
  "appearance",
  "tabs",
  "links",
  "search",
  "downloads",
  "privacy",
  "browsingData",
  "passwords",
  "sites",
  "extensions",
  "agents",
  "sync",
  "keyboard",
];

/**
 * The nav holds Sval's categories in order, with About last after a
 * separator, and none of the categories Sval folds into others.
 */
add_task(async function the_nav_is_in_order() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const nav = ui.view.nav();
  Assert.deepEqual(
    nav.map(entry => (entry.separator ? "separator" : entry.pane)),
    [...NAV, "separator", "about"],
    "the categories in order, then About after one separator, and no other"
  );
  Assert.ok(
    nav.find(entry => entry.pane === "sync").label,
    "Sync and devices is named"
  );
});

add_task(async function every_nav_category_opens() {
  await panelWithFolder(null);
  const ui = await openSettings();
  for (const { pane } of ui.view.nav().filter(entry => !entry.separator)) {
    await ui.view.show(pane);
    await TestUtils.waitForCondition(
      () => ui.view.isShown(pane),
      `${pane} shows its pane`
    );
  }
});

/**
 * An address naming a category Sval folded into another lands on that
 * category, with the section it named, and one naming a card by the
 * category that held it before lands on the category that holds the card.
 */
add_task(async function old_addresses_land_where_their_topic_is() {
  await panelWithFolder(await makeTempDir("sval-shared"));
  const ui = await openSettings();
  const landings = [
    ["svalDevices", "sync"],
    ["svalDevices-offer", "sync"],
    ["svalDevices-claim", "sync"],
    ["svalAds", "privacy"],
    ["svalProtections", "privacy"],
    ["svalProtections-secureDns", "privacy"],
    ["svalProtections-sites", "sites"],
    ["permissionsData", "sites"],
    ["privacy-permissions", "sites"],
    ["svalWorkspaces", "tabs"],
    ["workspaces", "tabs"],
    ["home", "general"],
    ["languages", "general"],
    ["downloads", "downloads"],
    ["accessibility", "appearance"],
    ["privacy-trackingprotection", "privacy"],
    ["privacy-sitedata", "browsingData"],
    ["passwordsAutofill", "passwords"],
    ["tabsBrowsing", "tabs"],
    ["privacy-logins", "passwords"],
  ];
  // Each address is tried, so one that lands elsewhere is named with where
  // it went, beside every other.
  const landed = [];
  for (const [address] of landings) {
    await ui.view.show("search");
    await TestUtils.waitForCondition(
      () => ui.view.shownPane === "search",
      "away first"
    );
    // The page goes to the address on its hashchange, which comes on a
    // later task.
    const shown = BrowserTestUtils.waitForEvent(
      ui.page.document,
      "sval-settings-shown"
    );
    ui.page.location.hash = address;
    await within(shown, 10_000, `#${address} showing a category`);
    landed.push([address, ui.view.shownPane]);
    // With no code to enter in this state, the address it named puts the
    // caret on the Sync card's way forward.
    if (address === "svalDevices-claim") {
      await TestUtils.waitForCondition(
        () => ui.byId("sval-storage").contains(ui.page.document.activeElement),
        "with the section it named"
      );
    }
  }
  Assert.deepEqual(
    landed,
    landings,
    "each address lands on the category that holds its topic"
  );
});

/**
 * A site page's address under Protections, from a bookmark or a restored
 * tab, opens the site's page in Sites.
 */
add_task(async function a_site_pages_old_address_opens_it_in_sites() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("search");
  await ui.view.visit("svalProtections-site?host=example.com", "sites");
  await TestUtils.waitForCondition(
    () => ui.byId("sval-site-page").checkVisibility(),
    "the site's page shows"
  );
  Assert.equal(ui.byId("sval-site-title").textContent, "example.com");
  Assert.equal(
    ui.view.address,
    SvalSettingsTestUtils.address("sites", "site?host=example.com"),
    "at its address in Sites"
  );
});

/**
 * A page under a category is an entry of its own in the tab's history, so
 * the browser's Back returns from it to the category that opened it, and
 * to no category shown before that one.
 */
add_task(async function back_from_a_categorys_page_returns_to_the_category() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const doc = ui.page.document;
  const shows = pane =>
    within(
      BrowserTestUtils.waitForEvent(
        doc,
        "sval-settings-shown",
        false,
        event => event.detail.pane === pane
      ),
      10_000,
      `${pane} showing`
    );
  await ui.view.show("sync");
  await ui.view.show("browsingData");
  Assert.equal(ui.view.shownPane, "browsingData", "History and data shows");

  // As Firefox's settings open History's page (`gotoPref`).
  const opened = shows("history");
  ui.page.gotoPref("history");
  await opened;
  const page = ui.byId("sval-pane-history");
  Assert.ok(page.checkVisibility(), "History's page shows");
  Assert.ok(!ui.view.isShown("browsingData"), "in the category's place");
  Assert.equal(
    ui.view.navEntry("browsingData").getAttribute("aria-current"),
    "page",
    "with its category still the nav's current one"
  );

  const back = shows("browsingData");
  ui.page.history.back();
  await back;
  await TestUtils.waitForCondition(
    () => ui.view.isShown("browsingData"),
    "Back returns to History and data"
  );
  Assert.ok(!page.checkVisibility(), "from History's page");
  Assert.equal(
    ui.view.address,
    SvalSettingsTestUtils.address("browsingData"),
    "at the category's address"
  );
});

/**
 * Advanced settings are one pattern: a collapsed Advanced disclosure at the
 * foot of each category that has them, or of the card whose controls they
 * change, which the keyboard opens. No page-wide switch remains.
 */
add_task(async function advanced_is_a_disclosure_at_each_foot() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const doc = ui.page.document;
  Assert.ok(
    !doc.querySelector(".sval-advanced-switch, [data-sval-advanced]"),
    "no page-wide Show advanced"
  );

  await ui.view.show("privacy");
  await TestUtils.waitForCondition(
    () => ui.view.section("svalBlocking").checkVisibility(),
    "Privacy and protection is showing"
  );
  const advancedName = ui.view.advancedName(doc.querySelector("sval-advanced"));
  Assert.ok(advancedName, "an Advanced is named");
  // A disclosure a card names itself, such as Agents' setup instructions,
  // holds no advanced settings, so it is no Advanced.
  const advanceds = [...doc.querySelectorAll("sval-advanced")].filter(
    advanced => !advanced.hasAttribute("label")
  );
  for (const advanced of advanceds) {
    const name = advanced.id || ui.view.sectionOf(advanced);
    Assert.ok(!advanced.open, `${name} is closed at first`);
    Assert.equal(
      ui.view.advancedName(advanced),
      advancedName,
      `${name} is named Advanced, as every other is`
    );
    Assert.equal(
      [...advanced.parentElement.children]
        .filter(el => el.localName !== "dialog")
        .at(-1),
      advanced,
      `${name} is at the foot of what holds it`
    );
  }

  const blocking = ui.view.advancedOf(ui.byId("sval-my-filters"));
  const summary = ui.view.summaryOf(blocking);
  const filters = ui.byId("sval-my-filters");
  Assert.ok(!filters.checkVisibility(), "what it holds is out of sight");
  await within(SimpleTest.promiseFocus(ui.page), 10_000, "the page's focus");
  summary.focus();
  EventUtils.synthesizeKey("KEY_Enter", {}, ui.page);
  await TestUtils.waitForCondition(() => blocking.open, "Enter opens it");
  Assert.ok(filters.checkVisibility(), "and shows what it holds");
  EventUtils.synthesizeKey(" ", {}, ui.page);
  await TestUtils.waitForCondition(() => !blocking.open, "Space closes it");
});

/**
 * Settings search finds a moved group under its new category, and finds an
 * advanced one, opening the Advanced that holds it.
 */
add_task(async function search_finds_moved_and_advanced_settings() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const search = query => ui.view.search(query);

  await search("zoom");
  const zoom = ui.view.section("svalZoom");
  Assert.ok(zoom.checkVisibility(), "a moved group is found");
  Assert.equal(ui.view.paneOf(zoom), "appearance", "under its new category");

  await search("certificates");
  const certificates = ui.view.section("svalCertificates");
  Assert.ok(certificates.checkVisibility(), "an advanced group is found");
  Assert.ok(
    ui.byId("sval-privacy-advanced").open,
    "with the Advanced that holds it open"
  );

  await search("webdriver");
  Assert.ok(
    ui.byId("sval-webdriver-cookies").checkVisibility(),
    "and an advanced card of Sval's"
  );

  await ui.view.show("privacy");
  const advanced = ui.byId("sval-privacy-advanced");
  await TestUtils.waitForCondition(
    () => ui.view.paneElement("privacy").contains(advanced),
    "Privacy and security's Advanced in place"
  );
  Assert.equal(
    ui.view.advancedOf(certificates),
    advanced,
    "Firefox's certificates group is in Privacy and security's Advanced"
  );
  const groups = ui.view
    .sections("privacy", { hidden: true })
    .filter(section => !advanced.contains(section));
  Assert.ok(
    groups.every(
      group =>
        group.compareDocumentPosition(advanced) &
        Node.DOCUMENT_POSITION_FOLLOWING
    ),
    "after every other group in the category"
  );
  advanced.open = false;
  Assert.ok(!certificates.checkVisibility(), "and closing it hides it");
});

/**
 * Settings search finds no setting that no category shows. Firefox's browser
 * layout is the workspace panel's in Sval, and Sval shows no recommendations
 * as the user browses, so neither has a category.
 */
add_task(async function search_finds_nothing_no_category_shows() {
  await panelWithFolder(null);
  const ui = await openSettings();
  for (const query of [
    "vertical tabs",
    "browser layout",
    "recommend extensions",
    "recommend features",
  ]) {
    await ui.view.search(query);
    Assert.ok(ui.view.foundNothing, `"${query}" finds nothing`);
  }
  for (const id of ["browserLayout", "recommendations"]) {
    Assert.ok(!ui.view.section(id), `no category has ${id}`);
  }
});
