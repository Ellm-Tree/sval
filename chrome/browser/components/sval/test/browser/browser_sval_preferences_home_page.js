/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings › General › New tabs (spec §10.8): one choice sets what a new
 * tab opens with and Firefox's home page together, since a Workspace with
 * no tabs starts with a new tab. A page of the user's own is an address
 * Sval keeps and syncs (`SvalHomePage.watchNewTabAddress`), which only a
 * web page's address passes. Firefox Home's own switches and its list of
 * home pages are shown nowhere.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { NEW_TAB_URL_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHomePage.sys.mjs"
);

const BLANK = "chrome://browser/content/blanktab.html";
const HOME_PREF = "browser.startup.homepage";
const NEW_TAB_PAGE_PREF = "browser.newtabpage.enabled";

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    set: [
      [HOME_PREF, "about:home"],
      [NEW_TAB_PAGE_PREF, true],
      [NEW_TAB_URL_PREF, ""],
    ],
  });
});

const homePage = () => Services.prefs.getStringPref(HOME_PREF);
const newTabAddress = () => Services.prefs.getStringPref(NEW_TAB_URL_PREF);

/**
 * Opens Settings on General once New tabs shows its choice.
 *
 * @returns {Promise<object>} {@link openSettings}'s answer.
 */
function openNewTabs() {
  return openPane(
    "general",
    ui => ui.view.setting("svalNewTabs")?.checkVisibility(),
    "New tabs shows its choice"
  );
}

/**
 * Puts Sval Home back for new tabs and the home page, as the task found
 * them, whatever the task chose.
 */
function homeAtTaskEnd() {
  atTaskEnd(() => {
    Services.prefs.setStringPref(NEW_TAB_URL_PREF, "");
    Services.prefs.setStringPref(HOME_PREF, "about:home");
    Services.prefs.setBoolPref(NEW_TAB_PAGE_PREF, true);
  });
}

add_task(async function new_tabs_is_one_card_in_general() {
  const ui = await openNewTabs();
  const { view } = ui;
  Assert.equal(view.paneOf(view.section("svalHome")), "general", "in General");
  for (const id of ["svalNewTabs", "svalHomeFavorites"]) {
    Assert.equal(
      view.sectionOf(view.setting(id)),
      "svalHome",
      `${id} is there`
    );
    Assert.ok(view.setting(id).checkVisibility(), "and shows");
  }
  for (const id of ["home", "svalHomepage", "svalCustomHomepage"]) {
    Assert.ok(!view.section(id), `no ${id} section`);
  }
  for (const id of [
    "homepageNewWindows",
    "homepageRestoreDefaults",
    "homepageGoToCustomHomepageUrlPanel",
  ]) {
    Assert.ok(
      !view.byId(`sval-setting-${id}`),
      `Firefox's ${id} row is not drawn`
    );
  }
  Assert.ok(
    !view.byId("sval-pane-customHomepage"),
    "and no page of home page addresses"
  );
  const choice = await view.settingDrawn("svalNewTabs");
  const values = choice.choices.map(([value]) => value);
  for (const value of ["home", "blank", "custom"]) {
    Assert.ok(values.includes(value), `the choice offers ${value}`);
  }
  Assert.equal(choice.value, "home", "Sval Home to start with");
  Assert.ok(
    !view.offers("svalNewTabAddress"),
    "the address waits for a page of your own"
  );
});

add_task(async function the_choice_sets_new_tabs_and_the_home_page() {
  homeAtTaskEnd();
  const { view } = await openNewTabs();
  const choice = await view.settingDrawn("svalNewTabs");

  await pickOption(choice, "blank");
  await TestUtils.waitForCondition(
    () =>
      !Services.prefs.getBoolPref(NEW_TAB_PAGE_PREF) && homePage() === BLANK,
    "a blank page for new tabs and for the home page"
  );
  Assert.equal(AboutNewTab.newTabURL, "about:newtab", "with no address set");

  await pickOption(choice, "home");
  await TestUtils.waitForCondition(
    () =>
      Services.prefs.getBoolPref(NEW_TAB_PAGE_PREF) &&
      homePage() === "about:home",
    "Sval Home for both again"
  );
});

add_task(async function a_page_of_your_own_opens_in_new_tabs() {
  homeAtTaskEnd();
  const { view } = await openNewTabs();
  const choice = await view.settingDrawn("svalNewTabs");

  await pickOption(choice, "custom");
  const field = await view.settingDrawn("svalNewTabAddress");
  await TestUtils.waitForCondition(
    () => view.offers("svalNewTabAddress") && field.checkVisibility(),
    "choosing a page of your own shows the address field"
  );
  Assert.equal(
    view.sectionOf(field),
    "svalHome",
    "under the choice, in the same card"
  );
  Assert.equal(newTabAddress(), "", "choosing alone sets no address");
  Assert.equal(AboutNewTab.newTabURL, "about:newtab", "and changes no tab");

  await typeInto(field, "example.com/start");
  Assert.equal(newTabAddress(), "", "typing alone keeps nothing");
  await keyOn(field, "KEY_Enter", "the address field");
  await TestUtils.waitForCondition(
    () => AboutNewTab.newTabURL === "https://example.com/start",
    "new tabs open the address, with https where none was typed"
  );
  Assert.equal(
    newTabAddress(),
    "https://example.com/start",
    "the setting keeps the whole address"
  );
  Assert.equal(
    homePage(),
    "https://example.com/start",
    "and a Workspace with no tabs starts on the same page"
  );
  await TestUtils.waitForCondition(
    () => field.value === "https://example.com/start",
    "the field shows the address as kept"
  );
  Assert.equal(choice.value, "custom", "the choice stays on the page");

  await typeInto(field, "javascript:alert(1)");
  await keyOn(field, "KEY_Enter", "the address field");
  await TestUtils.waitForCondition(
    () => AboutNewTab.newTabURL === "about:newtab",
    "an address that is no web page's is no address"
  );
  Assert.equal(newTabAddress(), "", "and is not kept");
  Assert.notEqual(homePage(), "javascript:alert(1)", "nor made the home page");

  // eslint-disable-next-line sdl/no-insecure-url
  const plain = "http://example.org/";
  await typeInto(field, plain);
  await keyOn(field, "KEY_Enter", "the address field");
  await TestUtils.waitForCondition(
    () => AboutNewTab.newTabURL === plain,
    "an http address is kept as typed"
  );

  await typeInto(field, "example.com:8080/start");
  await keyOn(field, "KEY_Enter", "the address field");
  await TestUtils.waitForCondition(
    () => AboutNewTab.newTabURL === "https://example.com:8080/start",
    "an address with a port keeps its port"
  );

  await pickOption(choice, "home");
  await TestUtils.waitForCondition(
    () =>
      AboutNewTab.newTabURL === "about:newtab" &&
      homePage() === "about:home" &&
      Services.prefs.getBoolPref(NEW_TAB_PAGE_PREF),
    "Sval Home again takes the address back from both"
  );
  Assert.equal(newTabAddress(), "", "and the setting holds none");
  await TestUtils.waitForCondition(
    () => !view.offers("svalNewTabAddress"),
    "the address field goes"
  );
});

/**
 * The address syncs and can be edited by hand, so the setting's value is
 * applied only when it is a web page's address.
 */
add_task(async function only_a_web_address_reaches_new_tabs() {
  homeAtTaskEnd();
  Assert.equal(AboutNewTab.newTabURL, "about:newtab", "Sval Home to start");
  for (const value of [
    "javascript:alert(1)",
    "chrome://browser/content/browser.xhtml",
    "data:text/html,<h1>Sign in</h1>",
    "file:///Users/me/start.html",
    "about:config",
    "example.com",
  ]) {
    Services.prefs.setStringPref(NEW_TAB_URL_PREF, value);
    Assert.equal(
      AboutNewTab.newTabURL,
      "about:newtab",
      `${value} is not applied`
    );
    Assert.ok(!AboutNewTab.newTabURLOverridden, "and new tabs stay Sval's");
  }

  // The same pref, once it holds a web page's address, is followed.
  Services.prefs.setStringPref(NEW_TAB_URL_PREF, "https://example.org/start");
  Assert.equal(
    AboutNewTab.newTabURL,
    "https://example.org/start",
    "a web page's address is applied as it arrives"
  );

  // A page opened while the setting holds an address shows the address.
  const { view } = await openNewTabs();
  const choice = await view.settingDrawn("svalNewTabs");
  Assert.equal(choice.value, "custom", "Settings reads a page of your own");
  const field = await view.settingDrawn("svalNewTabAddress");
  Assert.ok(field.checkVisibility(), "with its address field");
  Assert.equal(field.value, "https://example.org/start", "holding the address");

  Services.prefs.setStringPref(NEW_TAB_URL_PREF, "javascript:alert(1)");
  Assert.equal(
    AboutNewTab.newTabURL,
    "about:newtab",
    "a value that stops being a web address takes the address back"
  );
});
