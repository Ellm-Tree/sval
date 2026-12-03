/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Settings › Search and Launcher's default engine is a `sval-select` whose
 * choices show the engines' icons: the closed select shows the default
 * engine's, its list shows each engine's, and a choice made from the list
 * with the keyboard becomes the default engine.
 */

const { SearchService } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchService.sys.mjs"
);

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

add_task(async function the_default_engine_is_chosen_from_its_icons() {
  const original = await SearchService.getDefault();
  atTaskEnd(() =>
    SearchService.setDefault(original, SearchService.CHANGE_REASON.UNKNOWN)
  );
  const view = await openPane("search");
  const control = await view.settingDrawn("defaultEngineNormal");
  Assert.equal(control.localName, "sval-select", "a sval-select");
  await TestUtils.waitForCondition(
    () => control.value === original.id && control.hasIcons,
    "showing the default engine, with the engines' icons"
  );
  const button = control.nativeControl;
  Assert.ok(
    button.querySelector("img")?.getAttribute("src"),
    "the closed select shows the default engine's icon"
  );

  const engines = await SearchService.getVisibleEngines();
  const list = await view.openList("defaultEngineNormal");
  atTaskEnd(() => list.hidePopup());
  const items = [...list.querySelectorAll(":scope > menuitem")];
  Assert.deepEqual(
    items.map(item => item.getAttribute("label")),
    engines.map(engine => engine.name),
    "its list holds every engine"
  );
  Assert.ok(
    items.every(item => item.getAttribute("image")),
    "each with its icon"
  );
  Assert.equal(
    items
      .find(item => item.getAttribute("selected") === "true")
      ?.getAttribute("label"),
    original.name,
    "the default one marked"
  );

  const last = engines.at(-1);
  Assert.notEqual(last.id, original.id, "the test picks another engine");
  const changed = TestUtils.topicObserved(
    "browser-search-engine-modified",
    (_subject, data) => data === "engine-default"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(list, "hidden");
  EventUtils.synthesizeKey("KEY_End", {}, view.window);
  EventUtils.synthesizeKey("KEY_Enter", {}, view.window);
  await within(hidden, 10_000, "the list closing");
  await within(changed, 10_000, "the default engine changing");
  Assert.equal(
    (await SearchService.getDefault()).id,
    last.id,
    "End and Enter make the last engine the default"
  );
  await TestUtils.waitForCondition(
    () => control.value === last.id,
    "and the select shows it"
  );
});
