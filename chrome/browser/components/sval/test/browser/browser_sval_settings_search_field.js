/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' own fields of Firefox's are Sval's: the search box is a search
 * `sval-field` (`settings.xhtml`) that searches as typed,
 * empties with its clear button and takes the focus with its text selected
 * from Find in Settings; the address a new tab opens is a `sval-field`
 * that keeps the address it holds. No rule of Firefox's sheets reaches
 * either.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

/**
 * Asserts that `el` looks the same with Firefox's sheets in its page on and
 * off, at rest, under the pointer and focused.
 *
 * @param {Element} el
 * @param {string} what
 */
function assertNoFirefoxSheet(el, what) {
  const doc = el.ownerDocument;
  const sheets = InspectorUtils.getAllStyleSheets(doc, true).filter(s =>
    /\/(in-content\/common|global)(-shared)?\.css$/.test(s.href ?? "")
  );
  Assert.ok(sheets.length, `${what}: the page has Firefox's sheets`);
  const inner = fieldInner(el);
  const look = () =>
    [[], [":hover"], [":focus-visible"]].map(locks => {
      locks.forEach(l => InspectorUtils.addPseudoClassLock(inner, l));
      const cs = inner.documentGlobal.getComputedStyle(inner);
      const out = [
        "color",
        "background-color",
        "border-top-color",
        "border-top-width",
        "border-top-left-radius",
        "min-height",
        "font-size",
        "font-family",
        "outline-style",
        "appearance",
      ].map(p => cs.getPropertyValue(p));
      locks.forEach(l => InspectorUtils.removePseudoClassLock(inner, l));
      return out;
    });
  const withSheets = look();
  sheets.forEach(s => (s.disabled = true));
  const without = look();
  sheets.forEach(s => (s.disabled = false));
  Assert.deepEqual(
    without,
    withSheets,
    `${what}: no rule of Firefox's sheets reaches the field`
  );
}

add_task(async function settings_search_is_a_sval_field() {
  const ui = await openSettings();
  const input = ui.view.searchField;
  await fieldDrawn(input);
  Assert.equal(input.localName, "sval-field", "the search box is a sval-field");
  Assert.equal(input.type, "search", "of the search kind");
  await translated(input);
  Assert.ok(input.placeholder, "Fluent gives it its placeholder");
  assertNoFirefoxSheet(input, "the search box");

  let searched = ui.view.searched("cookies");
  await typeInto(input, "cookies");
  await searched;
  Assert.ok(ui.view.showsSearchResults, "typing searches Settings");

  const clear = input.shadowRoot.getElementById("clear");
  await fieldDrawn(input);
  Assert.ok(clear.checkVisibility(), "the clear button shows");
  searched = ui.view.searched("");
  // The clear button stays out of the Tab order, because Escape empties a
  // search from the keyboard.
  AccessibilityUtils.setEnv({ focusableRule: false });
  await clickOn(clear, "the clear");
  AccessibilityUtils.resetEnv();
  await searched;
  Assert.equal(input.value, "", "its press empties the search");
  Assert.equal(
    ui.page.document.activeElement,
    input,
    "and keeps the focus there"
  );

  await typeInto(input, "home");
  input.blur();
  ui.view.findInSettings();
  Assert.equal(
    ui.page.document.activeElement,
    input,
    "Find in Settings focuses the search"
  );
  Assert.deepEqual(
    [input.selectionStart, input.selectionEnd],
    [0, 4],
    "with its text selected"
  );
});

add_task(async function the_new_tab_address_is_a_sval_field() {
  const NEW_TAB_URL = "browser.sval.newTab.url";
  await SpecialPowers.pushPrefEnv({
    set: [
      [NEW_TAB_URL, "https://example.com/"],
      ["browser.startup.homepage", "https://example.com/"],
    ],
  });
  const ui = await openSettings();
  await ui.view.show("general");
  const field = await TestUtils.waitForCondition(
    () =>
      ui.byId("sval-new-tab-address")?.checkVisibility() &&
      ui.byId("sval-new-tab-address"),
    "the address a new tab opens"
  );
  await fieldDrawn(field);
  Assert.equal(field.localName, "sval-field", "the address is a sval-field");
  Assert.equal(field, ui.view.setting("svalNewTabAddress"), "the setting's");
  Assert.ok(field.placeholder, "with an example for its placeholder");
  Assert.equal(field.value, "https://example.com/", "holding the address");
  assertNoFirefoxSheet(field, "the address");
  await typeInto(field, "https://example.org/start");
  await keyOn(field, "KEY_Enter", "the address field");
  await TestUtils.waitForCondition(
    () =>
      Services.prefs.getStringPref(NEW_TAB_URL) === "https://example.org/start",
    "Enter keeps the address typed"
  );
  await TestUtils.waitForCondition(
    () => field.value === "https://example.org/start",
    "and the field shows it"
  );
});
