/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Where about:preferences puts each setting (spec §10.8): Sval's sections in
 * Firefox's categories, each of Firefox's moved groups in one category, and
 * the settings people look for in a category other than Firefox's. The rest
 * of the page's layout is in `browser_sval_preferences_layout.js`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

/**
 * The parts people open Settings for sit where the category's name says:
 * the panel's side in Appearance's Workspace panel card, and ad blocking at
 * the top of Privacy and protection.
 */
add_task(async function sval_sections_sit_in_their_categories() {
  await panelWithFolder(null);
  const ui = await openSettings();
  // Each with the place its card has among the category's cards: the
  // Workspace panel's follows the theme, and blocking comes first.
  for (const [pane, control, section, place] of [
    ["appearance", 'sval-choice[name="sval-side"]', "svalPanel", 1],
    ["privacy", 'sval-choice[name="sval-blocking-level"]', "svalBlocking", 0],
  ]) {
    await ui.view.show(pane);
    const el = () => ui.page.document.querySelector(control);
    await TestUtils.waitForCondition(
      () => el()?.checkVisibility(),
      `${control} shows in ${pane}`
    );
    Assert.equal(ui.view.sectionOf(el()), section, `in ${section}`);
    Assert.equal(ui.view.paneOf(el()), pane, "inside the category");
    Assert.equal(
      ui.view.sectionIds(pane).indexOf(section),
      place,
      `${section} is card ${place + 1} of ${pane}`
    );
  }
});

/**
 * Where each section is shown, Firefox's under Sval's own ids among them,
 * a category's Advanced sections included.
 */
const GROUPS = {
  general: [
    "svalDefaultBrowser",
    "svalHome",
    "svalConfirmations",
    "svalBrowserLanguage",
    "svalWebsiteLanguage",
    "translations",
    "svalSpelling",
    "svalMedia",
    "svalPerformance",
  ],
  appearance: [
    "svalAppearance",
    "svalPanel",
    "svalSwitcherCard",
    "svalAddressBar",
    "svalAddressDisplay",
    "svalAddressPins",
    "svalTextSize",
    "svalZoom",
    "svalFonts",
    "svalColors",
    "svalScrolling",
    "svalKeyboardNav",
  ],
  tabs: ["svalTabArchive", "svalTabSwitching"],
  links: ["svalLinksApps", "svalLinksInPages", "svalLinkRules"],
  search: ["svalSearchEngines", "svalLauncher", "svalAddressBarSuggestions"],
  downloads: ["svalDownloadFolder", "svalFileTypes"],
  privacy: [
    "svalBlocking",
    "svalTracking",
    "svalFingerprinting",
    "svalHttpsOnly",
    "svalSecureDns",
    "svalDangerous",
    "svalBreaches",
    "svalBookmarklets",
    "svalCertificates",
    "svalProxy",
  ],
  browsingData: ["svalHistory", "svalCookies", "svalPrivateWindows"],
  passwords: ["svalPasswords"],
  about: ["svalAppUpdates", "svalHelp", "svalImportExport"],
};

/**
 * Each section is in its category and in no other, and the groups Sval
 * shows nowhere are gone: Firefox Home's switches, the links between
 * categories, the link to a connection page of its own, Firefox Accounts
 * and their sync, Firefox's Tabs group, whose settings Sval keeps are in
 * General and Links, and each of Firefox's groups Sval shows under an id
 * of its own.
 */
add_task(async function each_group_is_in_its_category_alone() {
  await panelWithFolder(null);
  const ui = await openSettings();
  for (const [pane, groups] of Object.entries(GROUPS)) {
    await ui.view.show(pane);
    for (const id of groups) {
      await TestUtils.waitForCondition(() => {
        const section = ui.view.section(id);
        return section && ui.view.paneOf(section) === pane;
      }, `${id} is in ${pane}`);
      Assert.equal(ui.view.sectionCount(id), 1, `and nowhere else`);
    }
  }
  for (const id of [
    "home",
    "relatedSettings",
    "connectionLink",
    "accountDisabled",
    "account",
    "sync",
    "cookiesAndSiteData2",
    "permissions",
    "tabs",
    "browserLanguage",
    "media",
    "performance",
    "downloads",
    "applications",
    "zoom",
    "fonts",
    "contrast",
    "keyboardAndScrolling",
    "motionAndLink",
    "pageNavigation",
    "searchSuggestions",
    "searchShortcuts",
    "httpsOnly",
    "browsingProtection",
    "history2",
    "certificates",
    "networkProxy",
    "updates",
    "support",
    "importBrowserData",
  ]) {
    Assert.ok(!ui.view.section(id), `${id} is not shown`);
  }
  Assert.ok(
    ui.view.nav().every(entry => entry.separator || entry.pane),
    "Site permissions is no category: Sites holds its topic"
  );
});

/**
 * Each setting sits in the category people look for it in: General has the
 * home page's Pins switch in New tabs; Appearance has the rows of pins in
 * the Workspace panel's card, the address bar buttons after the address
 * bar's cards, and an Accessibility heading over Firefox's accessibility
 * groups; Tabs has idle tabs, Satellite Feeds, then switching; About Sval has import and
 * export with the complete export; Links has the pins' Quick Peek switch;
 * Search and Launcher has the Launcher's sections.
 */
add_task(async function moved_settings_sit_where_people_look() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const doc = ui.page.document;
  const follows = (first, second) =>
    !!(
      first.compareDocumentPosition(second) & Node.DOCUMENT_POSITION_FOLLOWING
    );
  const shownIn = async (pane, selector) => {
    await ui.view.show(pane);
    const el = await TestUtils.waitForCondition(() => {
      const found = doc.querySelector(selector);
      return found?.checkVisibility() && found;
    }, `${selector} shows in ${pane}`);
    Assert.equal(ui.view.paneOf(el), pane, `${selector} is in ${pane}`);
    return el;
  };
  const group = id => ui.view.section(id);

  const favorites = await shownIn("general", "#sval-home-favorites");
  Assert.ok(
    group("svalHome").contains(favorites),
    "the home page's Pins switch is in New tabs"
  );
  const pins = await shownIn("appearance", "#sval-pins-lines");
  Assert.ok(
    group("svalPanel").contains(pins),
    "the rows of pins are in the Workspace panel's card"
  );
  await ui.view.show("tabs");
  Assert.deepEqual(
    ui.view.sectionIds("tabs"),
    ["svalTabArchive", "svalFeeds", "svalTabSwitching"],
    "Tabs has idle tabs, Satellite Feeds, then switching"
  );

  const exportAll = await shownIn("about", "#data-export-all");
  Assert.ok(
    group("svalImportExport").contains(exportAll),
    "the complete export is in the import and export group"
  );
  Assert.ok(!doc.getElementById("sval-export-all"), "and nowhere else");
  Assert.ok(
    follows(group("svalHelp"), group("svalImportExport")),
    "import and export come after Help"
  );
  exportAll.click();
  const exportPage = await TestUtils.waitForCondition(() => {
    const d = gDialogBox.isOpen
      ? gDialogBox.dialog?._frame.contentDocument
      : null;
    return d?.querySelector(".sval-ex-target") ? d : null;
  }, "the export page opens over the window");
  Assert.equal(
    exportPage.querySelector(".sval-ex-targets").value,
    "sval",
    "it exports the complete data"
  );
  exportPage.querySelector(".sval-ex-cancel").click();
  await TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "the export page closes"
  );

  await shownIn("links", "#sval-pins-quick-peek");
  await shownIn("search", "#sval-launcher-sections");

  await shownIn("appearance", "#sval-address-pin-javascript");
  Assert.deepEqual(
    ui.view
      .sectionIds("appearance")
      .filter(id =>
        ["svalAddressBar", "svalAddressDisplay", "svalAddressPins"].includes(id)
      ),
    ["svalAddressBar", "svalAddressDisplay", "svalAddressPins"],
    "the address bar buttons follow the address bar's cards"
  );
  const [heading] = ui.view.headings("appearance");
  Assert.ok(heading?.checkVisibility(), "Appearance shows a heading");
  const sections = ui.view.sections("appearance");
  Assert.equal(
    sections.find(section => follows(heading, section)),
    group("svalTextSize"),
    "over the text size"
  );
  for (const id of ["svalFonts", "svalColors", "svalScrolling"]) {
    Assert.ok(follows(heading, group(id)), `${id} is under it`);
  }
  Assert.ok(follows(heading, group("svalKeyboardNav")), "with the keyboard");
});

/**
 * General has one default-browser section and no Startup section, and the
 * check for the default at launch is a switch in that section, open whether
 * or not Sval is the default, that sets `browser.shell.checkDefaultBrowser`.
 */
add_task(async function general_has_one_default_browser_section() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("general");
  const doc = ui.page.document;
  const checkbox = () => {
    const el = ui.view.setting("svalAlwaysCheckDefault");
    return el && ui.view.sectionOf(el) === "svalDefaultBrowser" ? el : null;
  };
  await TestUtils.waitForCondition(
    () => checkbox()?.checkVisibility(),
    "the default-browser section shows its check at launch"
  );

  const groups = ui.view
    .sections("general", { hidden: true })
    .filter(g => g.contains(ui.view.setting("svalIsDefault")));
  Assert.deepEqual(
    groups.map(g => ui.view.sectionId(g)),
    ["svalDefaultBrowser"],
    "General has one default-browser section"
  );
  Assert.ok(!ui.view.section("startupHome"), "and no Startup section");
  Assert.equal(
    doc.querySelectorAll("#svalAlwaysCheckDefault").length,
    1,
    "the check at launch is shown once"
  );

  // The check is open whether or not Sval is the default, so a user who has
  // made it the default can ask to be told if another browser takes over.
  Assert.ok(!checkbox().disabled, "the check at launch can be changed");
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.shell.checkDefaultBrowser")
  );
  const before = Services.prefs.getBoolPref(
    "browser.shell.checkDefaultBrowser"
  );
  Assert.equal(checkbox().checked, before, "the checkbox shows the pref");
  checkbox().click();
  await TestUtils.waitForCondition(
    () =>
      Services.prefs.getBoolPref("browser.shell.checkDefaultBrowser") !==
      before,
    "ticking it sets the pref"
  );
  checkbox().click();
  await TestUtils.waitForCondition(
    () =>
      Services.prefs.getBoolPref("browser.shell.checkDefaultBrowser") ===
      before,
    "and unticking it clears it"
  );
});

/**
 * The settings Sval keeps from Firefox's Tabs group sit where people look for
 * them: General's Confirmations asks before the quit key quits, where there
 * is one, and offers the many-tabs warning back once it was turned off, and
 * Links' "Links in pages" chooses whether a new tab takes the focus. Each
 * sets Firefox's own pref.
 */
add_task(async function the_tab_settings_sval_keeps_sit_where_people_look() {
  await panelWithFolder(null);
  await SpecialPowers.pushPrefEnv({
    set: [
      ["browser.tabs.warnOnOpen", false],
      ["browser.warnOnQuitShortcut", true],
      ["browser.tabs.loadInBackground", true],
    ],
  });
  const ui = await openSettings();
  await ui.view.show("general");
  const inWarnings = id => {
    const el = ui.view.setting(id);
    return el && ui.view.sectionOf(el) === "svalConfirmations" ? el : null;
  };
  const many = await TestUtils.waitForCondition(
    () =>
      inWarnings("warnOpenMany")?.checkVisibility() &&
      inWarnings("warnOpenMany"),
    "the many-tabs warning, turned off, can be turned back on in General"
  );
  Assert.equal(ui.view.paneOf(many), "general", "in General");
  many.click();
  await TestUtils.waitForCondition(
    () => Services.prefs.getBoolPref("browser.tabs.warnOnOpen"),
    "which sets Firefox's pref"
  );
  const quit = inWarnings("warnOnQuitKey");
  if (AppConstants.platform == "win") {
    Assert.ok(!quit?.checkVisibility(), "Windows has no quit key to ask about");
  } else {
    Assert.ok(quit.checkVisibility(), "General asks before the quit key quits");
    Assert.ok(quit.checked, "as the pref says");
    quit.click();
    await TestUtils.waitForCondition(
      () => !Services.prefs.getBoolPref("browser.warnOnQuitShortcut"),
      "and unticking it stops asking"
    );
  }

  await ui.view.show("links");
  const switchTo = await TestUtils.waitForCondition(
    () =>
      ui.byId("sval-switch-to-new-tabs")?.checkVisibility() &&
      ui.byId("sval-switch-to-new-tabs"),
    "Links offers to switch to a new tab"
  );
  Assert.equal(
    ui.view.sectionOf(switchTo),
    "svalLinksInPages",
    "in Links in pages"
  );
  Assert.ok(!switchTo.checked, "off while new tabs load in the background");
  switchTo.click();
  await TestUtils.waitForCondition(
    () => !Services.prefs.getBoolPref("browser.tabs.loadInBackground"),
    "on, a new tab takes the focus"
  );
});
