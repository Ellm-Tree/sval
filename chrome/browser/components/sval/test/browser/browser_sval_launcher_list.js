/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * The Launcher's list as Sval draws it (`SvalLauncherView`): typing on
 * keeps the rows a provider still answers with in place, so the list does
 * not flicker, and a screen reader follows the selected row from the
 * address field.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);

add_setup(failOnConsoleErrors);

add_setup(async function () {
  await PlacesUtils.history.clear();
  await PlacesTestUtils.addVisits(
    [1, 2, 3].map(n => ({
      uri: `https://example.com/lantern-page-${n}`,
      title: `Lantern page ${n}`,
    }))
  );
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await PlacesUtils.history.clear();
  });
});

/**
 * Typing another letter keeps each row the same provider answers again,
 * with its new words, where a rebuilt row would blink out and in.
 */
add_task(async function typing_on_keeps_the_rows_in_place() {
  await within(
    SvalLauncherTestUtils.search(window, "lantern"),
    10_000,
    "the list for the first word"
  );
  const before = await SvalLauncherTestUtils.rows(window);
  const pages = before.filter(row => row.provider === "UrlbarProviderPlaces");
  Assert.equal(pages.length, 3, "a row for each page");

  await within(
    SvalLauncherTestUtils.search(window, "lantern p"),
    10_000,
    "the list for the longer text"
  );
  const after = await SvalLauncherTestUtils.rows(window);
  for (const page of pages) {
    const now = after[page.index];
    Assert.ok(now.sameRowAs(page), `row ${page.index} stays in place`);
    Assert.equal(
      now.provider,
      "UrlbarProviderPlaces",
      "showing the same provider's page"
    );
  }
  await SvalLauncherTestUtils.close(window);
  gURLBar.handleRevert();
});

/**
 * The field names the selected row's option as its active item, and the
 * option is what a screen reader has focus on.
 */
add_task(async function the_field_names_the_selected_row() {
  await within(
    SvalLauncherTestUtils.search(window, "lantern"),
    10_000,
    "the list"
  );
  // The screen reader's view of the field, there before the selection moves.
  await accessibleOf(gURLBar.inputField);
  EventUtils.synthesizeKey("KEY_ArrowDown");
  const selected = SvalLauncherTestUtils.selectedRow(window);
  Assert.ok(selected, "a row is selected");
  const id = gURLBar.inputField.getAttribute("aria-activedescendant");
  Assert.equal(id, selected.optionId, "the field names the row's option");
  const option = document.getElementById(id);
  Assert.ok(option, "the option is in the field's tree");

  const accessible = await accessibleOf(option);
  Assert.equal(accessible.role, Ci.nsIAccessibleRole.ROLE_OPTION, "an option");
  await TestUtils.waitForCondition(() => {
    const states = {};
    accessible.getState(states, {});
    return states.value & Ci.nsIAccessibleStates.STATE_FOCUSED;
  }, "the option has the screen reader's focus");
  await SvalLauncherTestUtils.close(window);
  gURLBar.handleRevert();
});
