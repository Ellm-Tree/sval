/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_launcher_home_helpers.js */

/**
 * The Launcher's list holds still while the user types: the line under the
 * address bar's rows and what Enter does have their words as soon as they
 * are drawn, the engine button is left alone, and Home's list keeps its rows
 * until the ones that replace them are in.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_launcher_home_helpers.js",
  this
);

add_setup(failOnConsoleErrors);

add_setup(async function () {
  await PlacesUtils.history.clear();
  await PlacesTestUtils.addVisits(
    ["one", "two", "three", "four", "five"].map(title => ({
      uri: `https://example.com/moon-${title}`,
      title: `moon ${title}`,
    }))
  );
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await PlacesUtils.history.clear();
  });
});

add_task(async function the_address_bar_draws_its_words_at_once() {
  await BrowserTestUtils.withNewTab(PAGE, async () => {
    gURLBar.focus();
    await within(
      SvalLauncherTestUtils.search(window, "m"),
      10_000,
      "the Launcher's list"
    );

    const blanks = [];
    // Added after the view, so it hears each batch once the view drew it.
    const listener = {
      onQueryResults() {
        const { foot } = gURLBar.view.panel;
        const row = gURLBar.view.selectedElement;
        for (const el of [
          ...foot.querySelectorAll(
            ".sval-launcher-foot-label, .sval-launcher-foot-note"
          ),
          ...row.shadowRoot.querySelectorAll(".sval-launcher-hint-verb"),
        ]) {
          if (!el.textContent) {
            blanks.push(el.getAttribute("data-l10n-id"));
          }
        }
      },
    };
    gURLBar.controller.addListener(listener);
    const button = gURLBar.querySelector(".searchmode-switcher");
    const redrawn = [];
    const observer = new MutationObserver(records =>
      redrawn.push(
        ...records.map(
          r => `${r.type} ${r.attributeName} ${r.target.localName}`
        )
      )
    );
    observer.observe(button, {
      attributes: true,
      childList: true,
      subtree: true,
    });
    for (const text of ["mo", "moo", "moon"]) {
      await within(
        SvalLauncherTestUtils.search(window, text),
        10_000,
        "the Launcher's list"
      );
    }
    observer.disconnect();
    gURLBar.controller.removeListener(listener);

    Assert.deepEqual(blanks, [], "no words are left to come in later");
    Assert.deepEqual(redrawn, [], "the engine button is left alone");
  });
});

add_task(async function home_keeps_its_rows_until_new_ones_are_in() {
  const { tab } = await homeTab();
  const browser = tab.linkedBrowser;
  await typeInHomeField(browser, "moo");
  await TestUtils.waitForCondition(
    async () => (await homeList(browser)).items.length > 5,
    "Home's field lists the pages"
  );
  await SvalLauncherTestUtils.homeAtRest(browser);
  await SpecialPowers.spawn(browser, [], () => {
    const { document } = content;
    const list = document.querySelector(".suggestions");
    const count = () => list.querySelectorAll(".result").length;
    content.drawn = { before: count(), counts: [] };
    content.drawn.observer = new content.MutationObserver(() =>
      content.drawn.counts.push(count())
    );
    content.drawn.observer.observe(list, { childList: true, subtree: true });
  });
  await typeInHomeField(browser, "moon");
  await TestUtils.waitForCondition(async () => {
    const { items } = await homeList(browser);
    return items.length > 5 && items[0].includes("| moon |");
  }, "Home's field lists the pages for what was typed on");
  const { before, counts } = await SpecialPowers.spawn(browser, [], () => {
    content.drawn.observer.disconnect();
    return { before: content.drawn.before, counts: [...content.drawn.counts] };
  });
  Assert.greater(counts.length, 0, "the list was drawn again");
  Assert.equal(
    Math.min(...counts),
    before,
    `the list never drops a row it is about to show again (${counts})`
  );
});
