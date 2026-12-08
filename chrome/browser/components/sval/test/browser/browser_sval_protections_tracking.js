/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Firefox's tracking protection in Settings (fingerprinting spec §3): Sval's
 * cards replace Enhanced Tracking Protection, every pref its pages reached
 * is a control of Sval's, in the Fingerprinting card, History and data's
 * Cookies and site data or the Tracking card's Advanced, their addresses
 * land on the Tracking card, and none of its UI shows anywhere else.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const CATEGORY = "browser.contentblocking.category";

/** The prefs the tracking controls write, cleared before each task. */
const SWITCH_PREFS = [
  "privacy.fingerprintingProtection",
  "privacy.fingerprintingProtection.pbmode",
  "network.cookie.cookieBehavior",
  "privacy.query_stripping.enabled",
  "privacy.query_stripping.enabled.pbmode",
  "privacy.bounceTrackingProtection.mode",
  "network.http.referer.disallowCrossSiteRelaxingDefault.top_navigation",
];

function clearSwitchPrefs() {
  for (const name of SWITCH_PREFS) {
    Services.prefs.clearUserPref(name);
  }
  Services.prefs.clearUserPref(CATEGORY);
}

// As this file found them, with the record Firefox keeps of a change to its
// category (`UrlClassifierExceptionListService`).
keepPrefs(
  ...SWITCH_PREFS,
  CATEGORY,
  "privacy.trackingprotection.allow_list.hasUserInteractedWithETPSettings"
);

/**
 * Opens settings on Privacy and protection, with its Advanced closed.
 *
 * @returns {Promise<object>} `openSettings`' result, with `doc`.
 */
async function openProtections() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("privacy");
  await TestUtils.waitForCondition(
    () => ui.view.section("svalFingerprinting")?.checkVisibility(),
    "Privacy and protection is showing"
  );
  ui.page.document.getElementById("sval-privacy-advanced").open = false;
  return { ...ui, doc: ui.page.document };
}

/** Every setting group of Enhanced Tracking Protection's, by id. */
const ETP_GROUPS = [
  "etpStatus",
  "etpBanner",
  "etpAdvanced",
  "etpReset",
  "etpCustomize",
  "securityPrivacyStatus",
];

/**
 * @param {object} ui From `openProtections`.
 * @returns {Element[]} Enhanced Tracking Protection's sections and status
 *   card on the page.
 */
function etpSurfaces(ui) {
  return [
    ...ETP_GROUPS.map(id => ui.view.section(id)),
    ui.doc.querySelector("security-privacy-card"),
  ].filter(Boolean);
}

/**
 * Enhanced Tracking Protection's groups, pages and status card are nowhere:
 * not in Privacy and protection, and not in settings search.
 */
add_task(async function tracking_protection_is_gone() {
  const ui = await openProtections();
  await TestUtils.waitForCondition(
    () => ui.view.section("svalHttpsOnly"),
    "Firefox's groups are drawn"
  );
  Assert.deepEqual(etpSurfaces(ui), [], "none in Privacy and protection");

  await ui.view.search("enhanced tracking protection");
  Assert.deepEqual(etpSurfaces(ui), [], "search finds none");
  Assert.ok(
    !ui.view.section("svalTracking").checkVisibility(),
    "and does not take its name for Sval's tracking settings"
  );

  await ui.view.search("tracking parameters");
  const card = ui.view.section("svalTracking");
  Assert.ok(card.checkVisibility(), "sval's tracking settings are found");
  Assert.equal(ui.view.paneOf(card), "privacy", "under Privacy and protection");
  Assert.ok(
    ui.byId("sval-query-stripping").checkVisibility(),
    "with the card's Advanced open on the setting found"
  );
  Assert.deepEqual(etpSurfaces(ui), [], "and nothing of its");
  await ui.view.show("privacy");
});

/**
 * What Enhanced Tracking Protection's pages reached is Sval's, each a control
 * of Sval's: fingerprinting protection in the Fingerprinting card, the cookie
 * choice in History and data's Cookies and site data, and a switch for each
 * other pref in the Tracking card's Advanced. What ran on Disconnect's
 * lists is not offered, since Sval runs none of them. Firefox's level reads
 * custom once a pref moves, and never moves one back.
 */
add_task(async function the_rest_is_in_privacy_and_protection() {
  clearSwitchPrefs();
  const ui = await openProtections();
  Assert.ok(!ui.view.section("svalMoreTracking"), "no card of their own");
  const more = ui.byId("sval-query-stripping");
  Assert.ok(!more.checkVisibility(), "the tracking settings are advanced");
  const advanced = ui.view.advancedOf(more);
  Assert.equal(
    ui.view.sectionOf(advanced),
    "svalTracking",
    "in the Tracking card's own Advanced"
  );
  ui.view.summaryOf(advanced).click();
  Assert.ok(more.checkVisibility(), "opening it shows them");

  for (const id of [
    "sval-mozilla-trackers",
    "sval-cryptominers",
    "sval-known-fingerprinters",
    "sval-mozilla-exceptions",
    "sval-mozilla-convenience",
    "sval-strict-list",
    "sval-consent-private",
  ]) {
    Assert.ok(
      !ui.byId(id),
      `${id} is not offered: it ran on Disconnect's lists`
    );
  }

  const fp = ui.byId("sval-fp-windows");
  Assert.equal(
    ui.view.sectionOf(fp),
    "svalFingerprinting",
    "fingerprinting protection's windows are in the Fingerprinting section"
  );
  Assert.equal(fp.value, "all", "fingerprinting protection in every window");
  await pickOption(fp, "private");
  Assert.ok(
    !Services.prefs.getBoolPref("privacy.fingerprintingProtection") &&
      Services.prefs.getBoolPref("privacy.fingerprintingProtection.pbmode"),
    "private windows only"
  );

  await ui.view.show("browsingData");
  const group = await TestUtils.waitForCondition(
    () => ui.view.section("svalCookies"),
    "History and data draws the cookies' card"
  );
  Assert.equal(ui.view.paneOf(group), "browsingData", "in History and data");
  const cookies = await TestUtils.waitForCondition(
    () => group.querySelector("sval-select#svalCookieBehavior"),
    "the cookie choice is drawn"
  );
  Assert.ok(
    group.querySelector("#clearSiteDataButton") &&
      group.querySelector("#deleteOnClose"),
    "with Firefox's site data settings in one card"
  );
  Assert.ok(
    !group.querySelector("#cookieExceptions") &&
      !group.querySelector("#siteDataSettings"),
    "and no cookie exceptions or site data list: Sites holds both"
  );
  Assert.ok(
    !ui.view.section("cookiesAndSiteData2"),
    "and none of Firefox's own group beside it"
  );
  Assert.equal(
    Number(cookies.value),
    Services.prefs.getIntPref("network.cookie.cookieBehavior"),
    "cookies read their behaviour"
  );
  await pickOption(
    cookies,
    String(Ci.nsICookieService.BEHAVIOR_REJECT_FOREIGN)
  );
  Assert.equal(
    Services.prefs.getIntPref("network.cookie.cookieBehavior"),
    Ci.nsICookieService.BEHAVIOR_REJECT_FOREIGN,
    "and write it"
  );
  clearSwitchPrefs();
  await ui.view.show("privacy");

  Assert.equal(Services.prefs.getStringPref(CATEGORY), "standard");
  const stripping = ui.byId("sval-query-stripping");
  Assert.ok(stripping.checked, "the blocking level strips by default");
  stripping.click();
  Assert.ok(!Services.prefs.getBoolPref("privacy.query_stripping.enabled"));
  Assert.ok(
    !Services.prefs.getBoolPref("privacy.query_stripping.enabled.pbmode"),
    "in every window"
  );
  Assert.equal(
    Services.prefs.getStringPref(CATEGORY),
    "custom",
    "Firefox's level reads custom"
  );
  stripping.click();
  Assert.ok(
    !Services.prefs.prefHasUserValue("privacy.query_stripping.enabled") &&
      !Services.prefs.prefHasUserValue(
        "privacy.query_stripping.enabled.pbmode"
      ),
    "on is the level's default again"
  );
  Assert.equal(
    Services.prefs.getStringPref(CATEGORY),
    "custom",
    "and Firefox's level stays custom without moving a pref"
  );

  const bounce = ui.byId("sval-bounce-tracking");
  const defaultMode = Services.prefs.getIntPref(
    "privacy.bounceTrackingProtection.mode"
  );
  Assert.equal(
    bounce.checked,
    defaultMode === Ci.nsIBounceTrackingProtection.MODE_ENABLED,
    "bounce tracking protection reads its mode"
  );
  Services.prefs.clearUserPref(CATEGORY);
  bounce.click();
  Assert.equal(
    Services.prefs.getStringPref(CATEGORY),
    "custom",
    "a pref Firefox's level does not observe still moves it to custom"
  );
  Assert.equal(
    Services.prefs.getIntPref("privacy.bounceTrackingProtection.mode"),
    bounce.checked
      ? Ci.nsIBounceTrackingProtection.MODE_ENABLED
      : Ci.nsIBounceTrackingProtection.MODE_ENABLED_DRY_RUN,
    "and writes it"
  );
  bounce.click();
  Assert.ok(
    !Services.prefs.prefHasUserValue("privacy.bounceTrackingProtection.mode"),
    "back is the default again"
  );

  clearSwitchPrefs();
});

/**
 * Enhanced Tracking Protection's addresses, from a bookmark or Firefox's own
 * code, land on Privacy and protection with Sval's tracking settings
 * showing.
 */
add_task(async function its_addresses_land_on_the_tracking_settings() {
  const ui = await openProtections();
  for (const address of [
    "privacy-trackingprotection",
    "etp",
    "etpCustomize",
    "etp-etp-strict-control",
    "svalProtections-tracking",
  ]) {
    ui.byId("sval-privacy-advanced").open = false;
    await ui.view.show("search");
    await TestUtils.waitForCondition(
      () => ui.view.shownPane === "search",
      "away first"
    );
    await ui.view.visit(address, "privacy");
    await TestUtils.waitForCondition(
      () => ui.view.section("svalTracking").checkVisibility(),
      `#${address} shows the tracking settings`
    );
  }
});

/**
 * The address bar has no padlock: Sval's Privacy and Security button stands
 * in for it.
 */
add_task(async function the_address_bar_shows_none_of_it() {
  await BrowserTestUtils.withNewTab("https://example.com/", async () => {
    Assert.ok(
      !document.getElementById("trust-icon-container"),
      "the address bar has no padlock"
    );
    Assert.ok(
      document.getElementById("sval-protection-button").checkVisibility(),
      "sval's button shows in their place"
    );
  });
});

/**
 * Sval has no Report broken site, whose report offers to send what tracking
 * protection blocked to webcompat.com, a Mozilla service (Sval spec §10.9).
 */
add_task(async function report_broken_site_is_absent() {
  for (const id of ["cmd_reportBrokenSite", "help_reportBrokenSite"]) {
    Assert.ok(!document.getElementById(id), `the window has no ${id}`);
  }
});
