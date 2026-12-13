/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Clear Recent History is Sval's own dialog (`clear-history.xhtml`), drawn
 * with Sval's form elements on its dialog card, with one title. Firefox's
 * Clear Recent History command opens it, and so does Settings' Clear Data.
 * It asks whose history to clear, this device's every time, and clears
 * what is checked over the time range chosen.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);
const { SvalHistorySync } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs"
);

const { ContentBlockingAllowList } = ChromeUtils.importESModule(
  "resource://gre/modules/ContentBlockingAllowList.sys.mjs"
);
const { SvalSiteProtections, HTTPS_ONLY_PERMISSION } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
const { SvalSiteChoices } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSiteChoices.sys.mjs"
);
const { SvalJavascript } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalJavascript.sys.mjs"
);

const { SvalSettingsSync } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSettingsSync.sys.mjs"
);
const { SITE_BRANCH: PROTECTION_BRANCH } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
);

const CLEAR_URL = "chrome://browser/content/sval/clear-history.xhtml";
const ITEMS = [
  "browsingHistoryAndDownloads",
  "cookiesAndStorage",
  "cache",
  "formdata",
  "siteSettings",
];
const HOUR_MS = 60 * 60 * 1000;

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  // Opening the dialog brings Firefox's clearing prefs forward to its
  // current set (`Sanitizer.maybeMigratePrefs`), and an answer keeps them.
  keepPrefs(
    "privacy.clearHistory.",
    "privacy.clearSiteData.",
    "privacy.sanitize.",
    "privacy.cpd."
  );
  SvalHistorySync.watchClears();
});

/**
 * Runs Clear Recent History in this window, as its menu item and key do,
 * and waits for its items.
 *
 * @returns {Promise<Document>} the dialog's page.
 */
async function openClearHistory() {
  const opened = BrowserTestUtils.promiseAlertDialogOpen(null, CLEAR_URL, {
    isSubDialog: true,
  });
  document.getElementById("Tools:Sanitize").doCommand();
  const dialog = await within(opened, 10_000, "Clear Recent History opens");
  const doc = dialog.document;
  atTaskEnd(async () => {
    if (gDialogBox.isOpen) {
      const closed = TestUtils.waitForCondition(
        () => !gDialogBox.isOpen,
        "the dialog closing"
      );
      doc.getElementById("sval-ch-cancel").click();
      await within(closed, 10_000, "the dialog closing");
    }
  });
  await TestUtils.waitForCondition(
    () => doc.querySelectorAll("sval-checkbox").length === ITEMS.length,
    "its items are drawn"
  );
  return doc;
}

/**
 * @param {Document} doc
 * @param {string} item
 * @returns {Element} the item's checkbox.
 */
const boxOf = (doc, item) => doc.getElementById(`sval-ch-${item}`);

add_task(async function clear_recent_history_is_drawn_with_svals_elements() {
  const doc = await openClearHistory();
  Assert.equal(doc.documentURI, CLEAR_URL, "Sval's own page opens");
  Assert.equal(
    [...doc.querySelectorAll("h1, h2, h3")].filter(el => el.checkVisibility())
      .length,
    1,
    "with one title"
  );
  Assert.deepEqual(
    [...doc.querySelectorAll("sval-checkbox")].map(box =>
      box.id.replace("sval-ch-", "")
    ),
    ITEMS,
    "a Sval checkbox for each kind of data"
  );
  Assert.ok(
    doc.querySelector("sval-select#sval-ch-span").checkVisibility(),
    "a Sval select for the time range"
  );
  Assert.equal(
    doc.querySelector("sval-choice#sval-ch-scope").localName,
    "sval-choice",
    "and Sval's radios for whose history"
  );
  Assert.ok(
    !doc.querySelector("checkbox, radio, radiogroup, menulist"),
    "and none of Firefox's controls"
  );
  Assert.equal(
    doc.documentElement.dataset.mode,
    "browser",
    "in a browser window it clears recent history"
  );
});

add_task(async function the_answer_needs_something_to_clear() {
  const doc = await openClearHistory();
  const ok = doc.getElementById("sval-ch-ok");
  const scope = doc.getElementById("sval-ch-scope");
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (!box.checked) {
      await clickOn(box, item);
    }
  }
  Assert.ok(!ok.disabled, "Clear can run with every kind checked");
  Assert.ok(!scope.disabled, "and whose history is open with history");
  await clickOn(boxOf(doc, ITEMS[0]), "the history's checkbox");
  Assert.ok(scope.disabled, "whose history closes without history");
  for (const item of ITEMS.slice(1)) {
    await clickOn(boxOf(doc, item), item);
  }
  Assert.ok(ok.disabled, "and Clear waits for something to clear");
});

add_task(async function whose_history_is_this_devices_every_time() {
  let doc = await openClearHistory();
  const scope = doc.getElementById("sval-ch-scope");
  Assert.equal(scope.value, "device", "this device's is the default");
  Assert.equal(
    scope.nextElementSibling?.id,
    "sval-ch-scope-note",
    "a note under the choice says what a clear leaves on other devices"
  );
  scope.value = "all";
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "Cancel closing the dialog"
  );
  await clickOn(doc.getElementById("sval-ch-cancel"), "Cancel");
  await within(closed, 10_000, "Cancel closing the dialog");
  Assert.equal(
    SvalHistorySync.nextClearScope,
    "device",
    "a cancelled dialog leaves the next clear to this device"
  );
  doc = await openClearHistory();
  Assert.equal(
    doc.getElementById("sval-ch-scope").value,
    "device",
    "and the next one asks again from this device's"
  );
});

add_task(async function clear_clears_the_time_range_chosen() {
  const recent = "https://example.com/clear-recent";
  const older = "https://example.com/clear-older";
  await PlacesTestUtils.addVisits([
    { uri: recent, visitDate: Date.now() * 1000 },
    { uri: older, visitDate: (Date.now() - 3 * HOUR_MS) * 1000 },
  ]);
  atTaskEnd(() => PlacesUtils.history.clear());
  const doc = await openClearHistory();
  const span = doc.getElementById("sval-ch-span");
  span.value = "1";
  span.dispatchEvent(new doc.defaultView.Event("change"));
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (box.checked !== (item === ITEMS[0])) {
      await clickOn(box, item);
    }
  }
  const cleared = TestUtils.topicObserved("sanitizer-sanitization-complete");
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "the dialog closing once it has cleared"
  );
  await clickOn(doc.getElementById("sval-ch-ok"), "Clear");
  await within(cleared, 20_000, "the clear");
  await within(closed, 10_000, "the dialog closing");
  Assert.ok(
    !(await PlacesUtils.history.hasVisits(recent)),
    "the last hour's page is cleared"
  );
  Assert.ok(
    await PlacesUtils.history.hasVisits(older),
    "and an older one stays"
  );
});

add_task(async function settings_clear_data_opens_it() {
  const ui = await openSettings();
  atTaskEnd(() => BrowserTestUtils.removeTab(ui.tab));
  await ui.view.show("browsingData");
  const button = await TestUtils.waitForCondition(
    () => ui.view.section("svalCookies")?.querySelector("#clearSiteDataButton"),
    "Settings' Clear Data"
  );
  button.scrollIntoView({ block: "center" });
  await clickOn(
    button.querySelector(":scope > .sval-setting-box-end"),
    "Clear Data"
  );
  const dialog = await TestUtils.waitForCondition(
    () =>
      ui.page.gSubDialog._topDialog?._frame.contentDocument?.documentURI ===
        CLEAR_URL && ui.page.gSubDialog._topDialog,
    "Clear Data opens Sval's dialog"
  );
  await dialogShown(dialog, "Clear Data's dialog loading");
  const doc = dialog._frame.contentDocument;
  await TestUtils.waitForCondition(
    () => doc.documentElement.dataset.mode,
    "the dialog draws its mode"
  );
  Assert.equal(
    doc.documentElement.dataset.mode,
    "clearSiteData",
    "for Settings' own choices"
  );
  dialog.close();
});

/**
 * Leaves the profile with one backup of the Workspaces: a save takes one of
 * the file it replaces when the profile has none.
 *
 * @returns {Promise<Function>} answers how many backups Sval offers.
 */
async function aBackupOfTheWorkspaces() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  const { engine } = SvalPanel;
  const name = SvalPanel._modules.SvalTree.SYNC_DOCUMENT;
  const change = () =>
    engine.mutate({
      kind: "addWorkspace",
      name: "Backed up",
      id: crypto.randomUUID(),
      now: Date.now(),
    });
  // Deleting the backups saves the Workspaces, and the next save backs up
  // that file.
  await engine.removeBackups(name);
  atTaskEnd(() => engine.removeBackups(name));
  await change();
  Assert.ok((await SvalPanel.syncNow())?.wrote, "a pass saves the Workspaces");
  const offered = async () => (await engine.backups(name)).length;
  Assert.equal(await offered(), 1, "one backup to begin with");
  return offered;
}

add_task(async function clearing_browsing_history_deletes_the_backups() {
  const offered = await aBackupOfTheWorkspaces();
  const doc = await openClearHistory();
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (box.checked !== (item === ITEMS[0])) {
      await clickOn(box, item);
    }
  }
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "the dialog closing once it has cleared"
  );
  await clickOn(doc.getElementById("sval-ch-ok"), "Clear");
  await within(closed, 20_000, "the dialog closing");
  Assert.equal(
    await offered(),
    0,
    "a backup holds the tabs of its day, so none is left"
  );
});

// A site with protections off, one whose http pages open without HTTPS-Only
// Mode's warning, and one with JavaScript off.
const UNPROTECTED_SITE = "example.net";
const PLAIN_SITE = "example.org";
const SCRIPTLESS_SITE = "example.com";

/**
 * Makes a choice for each of the three sites, as their pages and Settings
 * do, and opens the unprotected one.
 *
 * @returns {Promise<{protectionsOff: Function, plainAllowed: Function}>}
 *   what Gecko enforces: whether the open page goes without protections,
 *   and whether the plain site's http origin is excepted from HTTPS-Only
 *   Mode.
 */
async function sitesWithChoices() {
  atTaskEnd(() => {
    for (const site of [UNPROTECTED_SITE, PLAIN_SITE, SCRIPTLESS_SITE]) {
      SvalSiteChoices.reset(site);
    }
  });
  SvalSiteProtections.setProtections(UNPROTECTED_SITE, "off");
  SvalSiteProtections.setInsecure(PLAIN_SITE, true);
  SvalJavascript.setEnabled(SCRIPTLESS_SITE, false);
  const tab = await openPage(`https://${UNPROTECTED_SITE}/`);
  const plain = Services.scriptSecurityManager.createContentPrincipal(
    // eslint-disable-next-line sdl/no-insecure-url
    Services.io.newURI(`http://${PLAIN_SITE}/`),
    {}
  );
  const enforced = {
    protectionsOff: () => ContentBlockingAllowList.includes(tab.linkedBrowser),
    plainAllowed: () =>
      Services.perms.testExactPermissionFromPrincipal(
        plain,
        HTTPS_ONLY_PERMISSION
      ) === Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW,
  };
  Assert.ok(enforced.protectionsOff(), "the page goes without protections");
  Assert.ok(enforced.plainAllowed(), "and the plain site opens over http");
  return enforced;
}

/**
 * Clears Site settings alone over a time range.
 *
 * @param {number} timespan One of `Sanitizer`'s timespans.
 * @param {"all"|"range"} note Which note the item shows for that range.
 */
async function clearSiteSettings(timespan, note) {
  const doc = await openClearHistory();
  const span = doc.getElementById("sval-ch-span");
  span.value = String(timespan);
  span.dispatchEvent(new doc.defaultView.Event("change"));
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (box.checked !== (item === "siteSettings")) {
      await clickOn(box, item);
    }
  }
  Assert.equal(
    doc.querySelector('[data-item="siteSettings"]').dataset.note,
    note,
    "the item says what a clear of this range resets"
  );
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "the dialog closing once it has cleared"
  );
  await clickOn(doc.getElementById("sval-ch-ok"), "Clear");
  await within(closed, 20_000, "the dialog closing");
}

add_task(async function clearing_all_site_settings_resets_each_sites_choices() {
  const enforced = await sitesWithChoices();
  await clearSiteSettings(Sanitizer.TIMESPAN_EVERYTHING, "all");
  const reading = SvalSiteChoices.read();
  for (const site of [UNPROTECTED_SITE, PLAIN_SITE, SCRIPTLESS_SITE]) {
    Assert.deepEqual(
      reading.at(site),
      {},
      `Settings lists no choice for ${site}`
    );
  }
  Assert.equal(
    SvalSiteProtections.protectionsFor(UNPROTECTED_SITE),
    "on",
    "the protection panel shows the site protected"
  );
  Assert.ok(!enforced.protectionsOff(), "and the page is protected");
  Assert.ok(
    !SvalSiteProtections.insecureFor(PLAIN_SITE),
    "the plain site is no longer allowed over http"
  );
  Assert.ok(!enforced.plainAllowed(), "and HTTPS-Only Mode warns for it");
});

add_task(
  async function clearing_recent_site_settings_keeps_each_sites_choices() {
    const enforced = await sitesWithChoices();
    await clearSiteSettings(Sanitizer.TIMESPAN_HOUR, "range");
    Assert.equal(
      SvalSiteProtections.protectionsFor(UNPROTECTED_SITE),
      "off",
      "the protection panel still shows protections off"
    );
    Assert.ok(enforced.protectionsOff(), "and the page goes without them");
    Assert.ok(
      SvalSiteProtections.insecureFor(PLAIN_SITE),
      "the plain site is still allowed over http"
    );
    Assert.ok(enforced.plainAllowed(), "and HTTPS-Only Mode lets it open");
    Assert.equal(
      SvalJavascript.rules().get(SCRIPTLESS_SITE),
      "block",
      "and JavaScript stays off for its site"
    );
  }
);

/**
 * @returns {Promise<object>} what the settings document, which syncs, holds
 *   for the unprotected site and the plain one, once every change on its
 *   way there has landed.
 */
async function syncedChoices() {
  const { engine, sync } = SvalSettingsSync.shared;
  await within(sync.whenIdle(), 10_000, "the choices reaching the document");
  const synced = await engine.settings("settings");
  return [UNPROTECTED_SITE, PLAIN_SITE].map(
    site => synced[PROTECTION_BRANCH + site] ?? null
  );
}

/**
 * Clear When Sval Closes clears all time, so with Site settings checked it
 * resets each site's choices as a clear of Everything does, here and in the
 * document the other devices read.
 */
add_task(async function clearing_site_settings_as_sval_closes_resets_choices() {
  const enforced = await sitesWithChoices();
  Assert.deepEqual(
    await syncedChoices(),
    [
      JSON.stringify({ protections: "off" }),
      JSON.stringify({ insecure: true }),
    ],
    "the choices are in the document that syncs"
  );
  await SpecialPowers.pushPrefEnv({
    set: [
      ["privacy.sanitize.sanitizeOnShutdown", true],
      ["privacy.clearOnShutdown_v2.siteSettings", true],
      ["privacy.clearOnShutdown_v2.browsingHistoryAndDownloads", false],
      ["privacy.clearOnShutdown_v2.cookiesAndStorage", false],
      ["privacy.clearOnShutdown_v2.cache", false],
      ["privacy.clearOnShutdown_v2.formdata", false],
    ],
  });
  await within(
    Sanitizer.runSanitizeOnShutdown(),
    20_000,
    "the clear Sval runs as it closes"
  );
  const reading = SvalSiteChoices.read();
  for (const site of [UNPROTECTED_SITE, PLAIN_SITE, SCRIPTLESS_SITE]) {
    Assert.deepEqual(reading.at(site), {}, `no choice is stored for ${site}`);
  }
  Assert.ok(!enforced.protectionsOff(), "the unprotected site is protected");
  Assert.ok(!enforced.plainAllowed(), "and HTTPS-Only Mode warns again");
  const { engine } = SvalSettingsSync.shared;
  const synced = await engine.settings("settings");
  Assert.deepEqual(
    Object.keys(synced).filter(key =>
      [UNPROTECTED_SITE, PLAIN_SITE, SCRIPTLESS_SITE].some(site =>
        key.endsWith(`.${site}`)
      )
    ),
    [],
    "the document has no key naming a site as the clear ends"
  );
});
