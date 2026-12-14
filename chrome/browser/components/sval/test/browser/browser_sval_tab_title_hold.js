/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A title held back reaches the document when its hold ends
 * (`TITLE_HOLD_MS` in `SvalTitleHold.sys.mjs`), with nothing waiting on the
 * observer. This is the one task that waits the hold out, in a file of its
 * own because the wait is most of the usual limit.
 */

requestLongerTimeout(2);

add_task(async function a_held_title_is_written_when_its_hold_ends() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const { engine, observer } = SvalPanel;
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.com/"),
    15_000,
    "the new tab opening and loading"
  );
  await within(observer.settled(), 10_000, "the window's observer settling");
  const id = taggedId(tab);
  const shown = () =>
    SvalPanel._rowElementFor(id)?.querySelector(".sval-row-name")?.textContent;
  await TestUtils.waitForCondition(
    () => SvalPanel._rowElementFor(id),
    "the tab's row is drawn"
  );

  // The title the page loaded with started the hold, so this one is held.
  const title = "Inbox (1)";
  const started = performance.now();
  await SpecialPowers.spawn(tab.linkedBrowser, [title], t => {
    content.document.title = t;
  });
  await TestUtils.waitForCondition(
    () => shown() === title,
    "the row shows the title"
  );
  isnot(
    (await nodes(engine))[id].content.name,
    title,
    "the document has not taken the held title"
  );

  let said = 0;
  await TestUtils.waitForCondition(
    async () => {
      const passed = performance.now() - started;
      // Said every ten seconds, so the harness does not take the wait for
      // a stall (`Tester` in browser-test.js).
      if (passed - said >= 10_000) {
        said = passed;
        info(`the title has been held for ${Math.round(passed / 1000)} s`);
      }
      return (await nodes(engine))[id].content.name === title;
    },
    "the held title is written once its hold ends",
    250,
    180
  );
});
