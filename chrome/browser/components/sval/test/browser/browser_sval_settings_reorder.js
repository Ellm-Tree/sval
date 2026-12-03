/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Settings' reorderable lists are Sval's `sval-list`s of `sval-row`s, with
 * `sval-button`s in their rows and no element of Firefox's: the website
 * languages, the search engines and the pages new windows open. Moving a
 * row by its keys or by a drag writes the new order where the list's
 * config keeps it: the accepted languages, the engines' order and the home
 * page.
 */

const { SearchService } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchService.sys.mjs"
);

add_setup(failOnConsoleErrors);

const LANGUAGES = "intl.accept_languages";
const HOME_PAGE = "browser.startup.homepage";

/**
 * Checks that list setting `id` draws its rows as Sval's: a reorderable
 * `sval-list` of `sval-row`s holding `sval-button`s, with none of
 * Firefox's elements in it.
 *
 * @param {object} view The settings page.
 * @param {string} id
 */
function drawnAsSvals(view, id) {
  const list = view.setting(id);
  Assert.equal(list.localName, "sval-list", `${id} is a sval-list`);
  Assert.ok(list.reorderable, "whose rows move");
  Assert.ok(
    view.rows(id).every(row => row.localName === "sval-row"),
    "its rows are sval-rows"
  );
  Assert.equal(
    [...list.querySelectorAll("*")].filter(el =>
      el.localName.startsWith("moz-")
    ).length,
    0,
    "none of Firefox's elements is in it"
  );
  for (const row of view.movableRows(id)) {
    Assert.ok(row.gripEl, `${row.label} has a grip`);
  }
}

/**
 * @param {object} view
 * @param {string} id
 * @returns {string[]} The labels of list `id`'s rows that move.
 */
const labelsOf = (view, id) => view.movableRows(id).map(row => row.label);

/**
 * Opens Settings in a tab of its own at category `pane`.
 *
 * @param {string} pane A name from `SvalSettingsTestUtils.PANES`.
 * @returns {Promise<object>} The settings page.
 */
async function openPane(pane) {
  await SvalSettingsTestUtils.closeAll();
  const view = await SvalSettingsTestUtils.open();
  await view.show(pane);
  return view;
}

add_task(async function website_languages_are_reordered() {
  await SpecialPowers.pushPrefEnv({ set: [[LANGUAGES, "en-US,en,fr"]] });
  const view = await openPane("general");
  const id = "websiteLanguageWrapper";
  await view.settingDrawn(id);
  await TestUtils.waitForCondition(
    () => view.movableRows(id).length === 3,
    "a row for each website language"
  );
  drawnAsSvals(view, id);
  // The setting writes the codes lower-cased (`acceptLanguages`).
  const languages = () => Services.prefs.getStringPref(LANGUAGES);

  await view.moveRowByKeys(id, 0, 1);
  await TestUtils.waitForCondition(
    () => languages() === "en,en-us,fr",
    "Ctrl+Shift+Down moves the first language down"
  );
  await TestUtils.waitForCondition(
    () => view.focusedRow(id) === view.movableRows(id)[1],
    "and the focus moves with its row"
  );

  await view.dragRow(id, 2, 0, "before");
  await TestUtils.waitForCondition(
    () => languages() === "fr,en,en-us",
    "a drag moves the last language first"
  );
  Assert.equal(labelsOf(view, id).length, 3, "the list shows all three");

  const remove = view
    .movableRows(id)[0]
    .querySelector('sval-button[action="remove"]');
  Assert.ok(
    remove?.checkVisibility(),
    "each language's row shows a Remove button"
  );
  remove.scrollIntoView({ block: "center" });
  EventUtils.synthesizeMouseAtCenter(remove, {}, view.window);
  await TestUtils.waitForCondition(
    () => languages() === "en,en-us",
    "Remove takes the language out"
  );
});

/**
 * Add language is one button. It opens a picker of the languages not yet
 * in the list, with a search field, focused, that narrows it; picking one
 * puts the language first. Firefox's select and its + button, which did
 * nothing until a language was chosen in the select, are gone.
 */
add_task(async function add_language_opens_a_picker_with_search() {
  await SpecialPowers.pushPrefEnv({ set: [[LANGUAGES, "en-US,en"]] });
  const view = await openPane("general");
  const add = await view.settingDrawn("svalAddWebsiteLanguage");
  Assert.equal(add.localName, "sval-button", "Add language is a button");
  Assert.ok(
    !view.holds("websiteLanguagePicker") ||
      !view.setting("websiteLanguagePicker")?.checkVisibility(),
    "and no select stands beside it"
  );
  add.scrollIntoView({ block: "center" });
  add.click();

  // The picker is modal to the window, so a failure would leave it over
  // every task after this one.
  let dialog;
  atTaskEnd(async () => {
    if (window.gDialogBox.dialog === dialog) {
      dialog.close();
      await TestUtils.waitForCondition(
        () => !window.gDialogBox.isOpen,
        "the picker closes at the task's end"
      );
    }
  });
  await TestUtils.waitForCondition(() => {
    dialog = window.gDialogBox.dialog;
    return dialog?._frame?.contentDocument?.querySelector(".sval-lp");
  }, "the language picker opens");
  await dialogShown(dialog, "the language picker's load");
  const doc = dialog._frame.contentDocument;
  const search = doc.getElementById("sval-lp-search");
  await TestUtils.waitForCondition(
    () => doc.activeElement === search,
    "its search field takes the focus"
  );
  const items = () =>
    [...doc.querySelectorAll(".sval-lp-item")].filter(el => !el.hidden);
  Assert.ok(
    !items().some(el => ["en-us", "en"].includes(el.dataset.value)),
    "the languages already in the list are left out"
  );
  search.value = "french";
  search.dispatchEvent(new doc.defaultView.Event("input", { bubbles: true }));
  Assert.ok(
    items().length && items().every(el => el.dataset.value.startsWith("fr")),
    "the search narrows the list to the French languages"
  );
  const fr = items().find(el => el.dataset.value === "fr");
  Assert.ok(fr, "French is offered");
  // The screen reader's view of the field, there before the mark moves:
  // the accessibility service follows only the changes it is running for.
  await accessibleOf(search.nativeControl);
  EventUtils.synthesizeKey("KEY_ArrowDown", {}, doc.defaultView);
  const marked = items()[1];
  Assert.equal(
    marked.getAttribute("aria-selected"),
    "true",
    "the Down key marks the next language"
  );
  await search.updateComplete;
  Assert.equal(
    search.nativeControl.ariaActiveDescendantElement,
    marked,
    "which is the field's own active descendant"
  );
  const option = await accessibleOf(marked);
  Assert.equal(option.role, Ci.nsIAccessibleRole.ROLE_OPTION, "an option");
  await TestUtils.waitForCondition(() => {
    const states = {};
    option.getState(states, {});
    return states.value & Ci.nsIAccessibleStates.STATE_FOCUSED;
  }, "the marked language has the screen reader's focus");
  const closed = TestUtils.waitForCondition(
    () => window.gDialogBox.dialog !== dialog,
    "the picker closes"
  );
  fr.click();
  await within(closed, 10_000, "the picker closing");
  await TestUtils.waitForCondition(
    () => Services.prefs.getStringPref(LANGUAGES) === "fr,en-us,en",
    "picking a language puts it first in the list"
  );
  await TestUtils.waitForCondition(
    () => view.movableRows("websiteLanguageWrapper").length === 3,
    "with a row of its own"
  );
});

add_task(async function search_engines_are_reordered() {
  const names = async () =>
    (await SearchService.getEngines()).map(engine => engine.name);
  const before = await names();
  atTaskEnd(async () => {
    for (const [index, name] of before.entries()) {
      await SearchService.moveEngine(
        SearchService.getEngineByName(name),
        index
      );
    }
  });
  const view = await openPane("search");
  const id = "engineList";
  await view.settingDrawn(id);
  await TestUtils.waitForCondition(
    () => view.movableRows(id).length === before.length,
    "a row that moves for each engine"
  );
  drawnAsSvals(view, id);
  Assert.deepEqual(
    labelsOf(view, id),
    before,
    "the rows that move are the engines, in their order"
  );
  Assert.greater(
    view.rows(id).length,
    before.length,
    "and the search modes after them keep their place"
  );
  for (const engine of await SearchService.getEngines()) {
    const edit = view.byId(`editEngine-${engine.id}`);
    Assert.equal(edit?.localName, "sval-button", `${engine.name}'s Edit`);
  }

  await view.moveRowByKeys(id, 0, 1);
  const swapped = [before[1], before[0], ...before.slice(2)];
  await TestUtils.waitForCondition(
    async () => (await names()).join() === swapped.join(),
    "Ctrl+Shift+Down moves the first engine down"
  );
  await TestUtils.waitForCondition(
    () => labelsOf(view, id).join() === swapped.join(),
    "and the list shows the new order"
  );

  // The engines and the search modes after them are taller than the
  // window, so the drag is between rows the window shows together.
  await view.dragRow(id, 2, 0, "before");
  const dragged = [swapped[2], swapped[0], swapped[1], ...swapped.slice(3)];
  await TestUtils.waitForCondition(
    async () => (await names()).join() === dragged.join(),
    "a drag moves the third engine first"
  );
});

add_task(async function pages_for_new_windows_are_added_moved_and_removed() {
  const pages = [
    "https://example.com/first",
    "https://example.com/second",
    "https://example.com/third",
  ];
  await SpecialPowers.pushPrefEnv({ set: [[HOME_PAGE, pages.join("|")]] });
  const view = await openPane("homepage");
  const id = "customHomepageBoxGroup";
  await view.settingDrawn(id);
  await TestUtils.waitForCondition(
    () => view.movableRows(id).length === 3,
    "a row for each page"
  );
  drawnAsSvals(view, id);
  const homePage = () => Services.prefs.getStringPref(HOME_PAGE).split("|");

  await view.moveRowByKeys(id, 2, -1);
  await TestUtils.waitForCondition(
    () => homePage().join() === [pages[0], pages[2], pages[1]].join(),
    "Ctrl+Shift+Up moves the last page up"
  );
  await TestUtils.waitForCondition(
    () => view.focusedRow(id) === view.movableRows(id)[1],
    "and the focus moves with its row, drawn afresh at its place"
  );

  await view.dragRow(id, 0, 2, "after");
  await TestUtils.waitForCondition(
    () => homePage().join() === [pages[2], pages[1], pages[0]].join(),
    "a drag moves the first page last"
  );

  const field = view.byId("customHomepageAddUrlInput");
  field.value = "https://example.com/added";
  field.dispatchEvent(new view.window.Event("change", { bubbles: true }));
  view.byId("customHomepageAddAddressButton").click();
  await TestUtils.waitForCondition(
    () => homePage().includes("https://example.com/added"),
    "an address typed is added"
  );
  await TestUtils.waitForCondition(
    () => view.movableRows(id).length === 4,
    "with a row of its own"
  );

  const remove = view
    .movableRows(id)[0]
    .querySelector('sval-button[data-action="delete"]');
  Assert.ok(remove?.checkVisibility(), "each page's row shows a Remove button");
  const was = homePage();
  remove.scrollIntoView({ block: "center" });
  EventUtils.synthesizeMouseAtCenter(remove, {}, view.window);
  await TestUtils.waitForCondition(
    () => homePage().join() === was.slice(1).join(),
    "Remove takes the page out"
  );
});
