/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Settings › General › Sval's language (translation spec §7): a menu of the
 * release's languages, and a pack downloaded when one is chosen. Sval is in
 * the language once the pack is in place, the page with it, where it was,
 * and Website language is left as it was.
 */

/* import-globals-from head.js */
/* import-globals-from sval_languages_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_languages_helpers.js",
  this
);

/**
 * Opens Settings on General, in `win`.
 *
 * @param {Window} [win]
 * @returns {Promise<object>} `SvalSettingsTestUtils`' page.
 */
async function openGeneral(win = window) {
  const view = await SvalSettingsTestUtils.open({ win });
  atTaskEnd(() => view.close());
  await view.show("general");
  return view;
}

/**
 * @param {object} view
 * @returns {?Element} The row under the menu, while it shows.
 */
function statusRow(view) {
  const row = view.document.getElementById("sval-setting-svalLanguageStatus");
  return row && !row.hidden ? row.controlEl : null;
}

/**
 * Waits for the row under the menu to say `state`.
 *
 * @param {object} view
 * @param {?string} state Null for no row.
 * @returns {Promise<?Element>} The row.
 */
async function status(view, state) {
  await TestUtils.waitForCondition(
    () => (statusRow(view)?.dataset.state ?? null) === state,
    `the card says ${state}`
  );
  return statusRow(view);
}

/**
 * @param {Element} select The menu.
 * @returns {HTMLOptionElement[]} Its languages.
 */
const languagesIn = select => [...select.querySelectorAll("option")];

/**
 * Waits for the menu, with the release's languages in it.
 *
 * @param {object} view
 * @returns {Promise<Element>} The menu, a `sval-select`.
 */
async function menu(view) {
  await TestUtils.waitForCondition(
    () => view.offers("svalLanguage"),
    "the card offers its menu"
  );
  await TestUtils.waitForCondition(
    () => view.setting("svalLanguage")?.localName === "sval-select",
    "the menu is drawn"
  );
  const select = await view.settingDrawn("svalLanguage");
  await TestUtils.waitForCondition(
    () => languagesIn(select).length > 1,
    "the menu lists the languages"
  );
  return select;
}

/**
 * Presses the button of the row under the menu.
 *
 * @param {Element} row
 */
async function pressAction(row) {
  const button = row.querySelector("sval-button[action]");
  button.scrollIntoView({ block: "center" });
  await clickOn(button, "the card's button");
}

/**
 * Waits for the page to be built again in the language Sval changed to: a
 * new document in the same tab.
 *
 * @param {object} view
 * @param {Document} before The page's document before the change.
 */
async function rebuilt(view, before) {
  await TestUtils.waitForCondition(
    () =>
      view.document !== before &&
      view.document.documentElement?.dataset.svalSettings === "ready",
    "the page is built again"
  );
}

/**
 * @param {object} view
 * @returns {?Element} The element with the focus, inside whichever shadow
 *   tree holds it.
 */
function focused(view) {
  let el = view.document.activeElement;
  while (el?.shadowRoot?.activeElement) {
    el = el.shadowRoot.activeElement;
  }
  return el;
}

/**
 * @param {object} view
 * @returns {string} The words beside the card's menu.
 */
const menuLabel = view => view.settingLabel("svalLanguage").textContent.trim();

add_task(async function the_card_lists_the_release_languages() {
  const release = await languageRelease();
  await release.publish();
  const view = await openGeneral();
  const select = await menu(view);
  Assert.deepEqual(
    languagesIn(select).map(option => option.value),
    ["en-US", GERMAN],
    "English and the release's languages"
  );
  Assert.deepEqual(
    languagesIn(select).map(option => option.textContent.trim()),
    ["en-US", GERMAN].map(code => SvalLanguages.nameOf(code)),
    "each by its name in that language"
  );
  Assert.equal(select.value, "en-US", "the language Sval is in is selected");
  await status(view, null);

  const section = view.section("svalBrowserLanguage");
  Assert.ok(
    section.dataset.searchKeywords.includes("locale"),
    "the card keeps words to be found by"
  );
});

add_task(async function a_new_language_downloads_then_shows_at_once() {
  const release = await languageRelease();
  await release.publish();
  Assert.ok(!Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE));
  const before = Services.locale.acceptLanguages;
  const view = await openGeneral();
  let select = await menu(view);
  const english = menuLabel(view);
  Assert.notEqual(english, GERMAN_LANGUAGE, "the card starts in English");

  const letGo = release.hold();
  await view.choose("svalLanguage", SvalLanguages.nameOf(GERMAN));
  await status(view, "downloading");
  Assert.ok(select.disabled, "no second choice while one downloads");
  Assert.equal(select.value, GERMAN, "the menu shows the language chosen");
  const place = view.scroller.scrollTop;
  const hadFocus = select.contains(focused(view)) || select === focused(view);
  let page = view.document;
  letGo();

  await rebuilt(view, page);
  Assert.equal(Services.locale.requestedLocale, GERMAN);
  Assert.equal(Services.locale.appLocaleAsBCP47, GERMAN, "Sval is in German");
  Assert.ok(await germanPack(), "the pack is installed");
  Assert.equal(
    Services.locale.acceptLanguages,
    before,
    "sites are asked for the same languages"
  );
  Assert.equal(
    Services.prefs.getStringPref(WEBSITE_LANGUAGE),
    before,
    "Website language holds them as its own"
  );
  select = await menu(view);
  Assert.equal(menuLabel(view), GERMAN_LANGUAGE, "the page is in German");
  Assert.equal(select.value, GERMAN);
  await status(view, null);
  Assert.equal(view.shownPane, "general", "on the category it was on");
  Assert.equal(view.scroller.scrollTop, place, "scrolled as far as it was");
  Assert.equal(
    select.contains(focused(view)) || select === focused(view),
    hadFocus,
    "with the focus where it was"
  );
  Assert.equal(
    view.document.getElementById("sval-settings-cover"),
    null,
    "and nothing over it"
  );

  // A language that is in place changes with no download.
  page = view.document;
  await view.choose("svalLanguage", SvalLanguages.nameOf("en-US"));
  await rebuilt(view, page);
  Assert.equal(Services.locale.requestedLocale, "en-US");
  Assert.equal(Services.locale.appLocaleAsBCP47, "en-US");
  await menu(view);
  Assert.equal(menuLabel(view), english, "the page is in English again");
  await status(view, null);
});

add_task(async function a_list_that_does_not_load_can_be_tried_again() {
  const release = await languageRelease();
  const view = await openGeneral();
  const row = await status(view, "list-failed");
  Assert.ok(!view.offers("svalLanguage"), "no menu with one language in it");
  Assert.equal(
    view.rowWords(row).label,
    SvalLanguages.nameOf("en-US"),
    "the card names the language Sval is in"
  );
  Assert.ok(view.rowWords(row).description, "and says the rest didn't load");

  await release.publish();
  await pressAction(row);
  const select = await menu(view);
  Assert.equal(languagesIn(select).length, 2);
  await status(view, null);
});

add_task(async function a_release_with_english_alone_names_it() {
  const release = await languageRelease();
  await release.publish({ packs: false });
  const view = await openGeneral();
  const row = await status(view, "only");
  Assert.ok(!view.offers("svalLanguage"));
  Assert.equal(row.querySelector("sval-button"), null, "nothing to press");
});

add_task(async function a_download_that_fails_can_be_tried_again() {
  const release = await languageRelease();
  await release.publish();
  release.withhold("de.xpi");
  const view = await openGeneral();
  const select = await menu(view);
  await view.choose("svalLanguage", SvalLanguages.nameOf(GERMAN));
  const row = await status(view, "download-failed");
  Assert.equal(select.value, "en-US", "the menu is back on Sval's language");
  Assert.ok(!select.disabled);
  Assert.equal(Services.locale.requestedLocale, "en-US", "nothing changed");
  Assert.ok(!Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE));

  await release.publish();
  const page = view.document;
  await pressAction(row);
  await rebuilt(view, page);
  Assert.equal(Services.locale.requestedLocale, GERMAN);
  Assert.equal(Services.locale.appLocaleAsBCP47, GERMAN);
  await menu(view);
  await status(view, null);
});
