/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * An extension's omnibox keyword in the Launcher, which draws the address
 * bar's results (launcher-view.patch): the extension's suggestions for what
 * follows the keyword show as rows, and picking one hands the extension
 * that suggestion's content.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);

const KEYWORD = "svalkw";
const SUGGESTIONS = [
  { content: "first-content", description: "First suggestion" },
  { content: "second-content", description: "Second suggestion" },
];

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
  });
});

add_task(async function its_suggestions_show_and_picking_one_reaches_it() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { omnibox: { keyword: KEYWORD } },
    background() {
      browser.omnibox.onInputChanged.addListener((text, suggest) => {
        suggest([
          { content: "first-content", description: "First suggestion" },
          { content: "second-content", description: "Second suggestion" },
        ]);
      });
      browser.omnibox.onInputEntered.addListener((content, disposition) =>
        browser.test.sendMessage("entered", { content, disposition })
      );
      browser.test.sendMessage("ready");
    },
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  await within(extension.awaitMessage("ready"), 10_000, "its background");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));

  await SvalLauncherTestUtils.search(window, `${KEYWORD} words`);
  await TestUtils.waitForCondition(
    () =>
      SvalLauncherTestUtils.shownRows(window).filter(
        row => row.kind === "omnibox" && !row.selected
      ).length >= SUGGESTIONS.length,
    "the extension's suggestions arriving"
  );
  const rows = (await SvalLauncherTestUtils.rows(window)).filter(
    row => row.kind === "omnibox" && row.visible
  );
  const second = rows.find(row =>
    row.shownTitle?.includes(SUGGESTIONS[1].description)
  );
  Assert.ok(
    rows.some(row => row.shownTitle?.includes(SUGGESTIONS[0].description)),
    "the first suggestion shows as a row"
  );
  Assert.ok(second, "and the second");

  await SvalLauncherTestUtils.pick(window, second.index);
  Assert.deepEqual(
    await within(extension.awaitMessage("entered"), 10_000, "the pick"),
    { content: SUGGESTIONS[1].content, disposition: "currentTab" },
    "picking the row hands the extension its suggestion's content"
  );
  await SvalLauncherTestUtils.close(window);
  gURLBar.handleRevert();
});
