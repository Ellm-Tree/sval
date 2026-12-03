/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What a search engine adds to the Launcher's list (launcher spec §5): a
 * rich suggestion with the engine's picture and words, and a tail
 * suggestion that shows only how it ends what was typed.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { SearchTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SearchTestUtils.sys.mjs"
);
SearchTestUtils.init(this);
const { FormHistory } = ChromeUtils.importESModule(
  "resource://gre/modules/FormHistory.sys.mjs"
);
const { DEFAULT_FORM_HISTORY_PARAM } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchSuggestionController.sys.mjs"
);

const ENGINE = "Sval Rich Suggestions";

add_setup(failOnConsoleErrors);

add_setup(async function () {
  // Suggestions on, as Sval ships them, from an engine this file serves.
  // The manifest turns them off so no other test reaches the network.
  await SpecialPowers.pushPrefEnv({
    set: [
      ["browser.search.suggest.enabled", true],
      ["browser.urlbar.suggest.searches", true],
    ],
  });
  await SearchTestUtils.installSearchExtension(
    {
      name: ENGINE,
      search_url: "https://example.com/",
      suggest_url: `${ROOT}sval_launcher_rich_suggestions.sjs`,
      suggest_url_get_params: "q={searchTerms}",
    },
    { setAsDefault: true }
  );
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await FormHistory.update({
      op: "remove",
      fieldname: DEFAULT_FORM_HISTORY_PARAM,
    });
  });
});

/**
 * Types `text` and answers the list's rows.
 *
 * @param {string} text
 * @returns {Promise<object[]>}
 */
async function rowsFor(text) {
  await within(
    SvalLauncherTestUtils.search(window, text),
    10_000,
    "the Launcher's rows"
  );
  return SvalLauncherTestUtils.rows(window);
}

/**
 * A rich suggestion shows the engine's picture and words under its title,
 * and Enter on it searches for it.
 */
add_task(async function a_rich_suggestion_shows_its_picture_and_words() {
  const rows = await rowsFor("lantern");
  const rich = rows.find(row => row.suggestion == "lantern rich");
  Assert.ok(rich, "the engine's rich suggestion is listed");
  Assert.ok(
    decodeURIComponent(rich.iconSrc ?? "").includes("data:image/svg+xml"),
    "with the engine's picture"
  );
  Assert.equal(
    rich.shownDescription,
    "A suggestion with its picture",
    "and its words"
  );
  Assert.ok(rich.selectable, "the keys reach it");

  const loaded = BrowserTestUtils.browserLoaded(
    gBrowser.selectedBrowser,
    false,
    url => url.includes("lantern%20rich") || url.includes("lantern+rich")
  );
  SvalLauncherTestUtils.select(window, rich.index);
  EventUtils.synthesizeKey("KEY_Enter");
  await within(loaded, 10_000, "the search for the suggestion");
  gURLBar.handleRevert();
});

/**
 * A tail suggestion shows how it ends what was typed, after the engine's
 * mark, and a screen reader hears the whole suggestion without the mark.
 */
add_task(async function a_tail_suggestion_shows_its_ending() {
  const rows = await rowsFor("lantern tail");
  const tail = rows.find(row => row.suggestion == "lantern tail ending");
  Assert.ok(tail, "the engine's tail suggestion is listed");
  Assert.equal(tail.shownTitle, "tail ending", "its title is the ending");
  Assert.equal(tail.shownTailMark, "… ", "after the engine's mark");

  const option = await accessibleOf(document.getElementById(tail.optionId));
  await TestUtils.waitForCondition(
    () => option.name?.includes("lantern tail ending"),
    "a screen reader hears the whole suggestion"
  );
  Assert.ok(!option.name.includes("\u2026"), "and not the engine's mark");
  await SvalLauncherTestUtils.close(window);
  gURLBar.handleRevert();
});
