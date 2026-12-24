/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

// Quitting hides the windows and then waits for each tab's latest state
// (`SvalSessionStore.quit`). A page that is stuck must not hold
// the quit, must not cost the other tabs what was typed in them, and must
// come back itself on the page it was showing. A test cannot quit the browser it runs in, so this drives the wait itself.

const { SvalQuitFlush } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalQuitFlush.sys.mjs"
);

const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

/**
 * Where the stuck tab goes just before it gets stuck, as a single-page site
 * does: without loading a page. Its process reports that only on the session
 * store's timer, where a page load is saved within moments.
 */
const NEXT_PAGE = `${ORG_PAGE}?next`;

/** How long the stuck page's script runs: well past the quit's limit. */
const STUCK_MS = 6000;

/**
 * @param {MozTabbrowserTab} tab
 * @returns {string|undefined} The text the session would restore in the
 *   tab's #quit-text field.
 */
function savedText(tab) {
  return JSON.parse(SvalSessionStore.getTabState(tab)).formdata?.id?.[
    "quit-text"
  ];
}

/**
 * @param {MozTabbrowserTab} tab
 * @returns {string} The address the session would restore the tab on.
 */
function savedAddress(tab) {
  const { entries, index } = JSON.parse(SvalSessionStore.getTabState(tab));
  return entries[index - 1].url;
}

/**
 * Adds a field to the tab's page and types in it.
 *
 * @param {MozTabbrowserTab} tab
 * @param {string} text
 */
async function typeIn(tab, text) {
  await SpecialPowers.spawn(tab.linkedBrowser, [text], typed => {
    const field = content.document.createElement("input");
    field.id = "quit-text";
    content.document.body.append(field);
    field.setUserInput(typed);
  });
}

add_task(async function a_stuck_page_does_not_hold_the_quit() {
  const working = await openPage(PAGE);
  const stuck = await openPage(ORG_PAGE);
  Assert.notEqual(
    working.linkedBrowser.browsingContext.currentWindowGlobal.osPid,
    stuck.linkedBrowser.browsingContext.currentWindowGlobal.osPid,
    "the two pages run in processes of their own"
  );
  await typeIn(working, "kept");
  await within(
    TabStateFlusher.flush(stuck.linkedBrowser),
    10_000,
    "the first page being saved"
  );
  await SpecialPowers.spawn(stuck.linkedBrowser, [NEXT_PAGE], url => {
    content.history.pushState({}, "", url);
  });
  await committed(stuck.linkedBrowser, NEXT_PAGE);
  Assert.notEqual(
    savedAddress(stuck),
    NEXT_PAGE,
    "the stuck tab's new address is not saved yet"
  );

  let free = false;
  // Heard once the script holds the page: nothing asked of the page after it
  // is answered until the script ends.
  const stuckNow = BrowserTestUtils.waitForContentEvent(
    stuck.linkedBrowser,
    "SvalTestStuck",
    { capture: true, wantUntrusted: true }
  );
  const freed = SpecialPowers.spawn(
    stuck.linkedBrowser,
    [STUCK_MS],
    async ms => {
      content.setTimeout(() => {
        content.document.dispatchEvent(
          new content.CustomEvent("SvalTestStuck", { bubbles: true })
        );
        const end = Date.now() + ms;
        while (Date.now() < end) {
          // Holds the page's main thread.
        }
        content.document.documentElement.dataset.freed = "true";
      }, 0);
      await ContentTaskUtils.waitForCondition(
        () => content.document.documentElement.dataset.freed,
        "the stuck script ended"
      );
    }
  ).then(() => (free = true));

  await within(stuckNow, 10_000, "the page's script starting");

  const quit = new SvalQuitFlush();
  await within(
    quit.withinLimit(quit.flush([working.linkedBrowser, stuck.linkedBrowser])),
    STUCK_MS,
    "the wait for the tabs ending"
  );
  Assert.ok(!free, "the wait ended while the page was still stuck");
  Assert.equal(quit.end(), 1, "only the stuck tab missed the limit");
  Assert.equal(
    savedAddress(stuck),
    NEXT_PAGE,
    "the stuck tab is saved on the page it was showing"
  );
  Assert.equal(savedText(working), "kept", "the working tab's text is saved");

  await within(freed, STUCK_MS * 2, "the stuck script ending");
});

add_task(async function tabs_that_answer_are_all_waited_for() {
  const tab = await openPage(PAGE);
  await typeIn(tab, "typed last");

  const quit = new SvalQuitFlush();
  await within(
    quit.withinLimit(quit.flush([tab.linkedBrowser])),
    10_000,
    "the wait for the tabs ending"
  );
  Assert.equal(quit.end(), 0, "every tab answered");
  Assert.equal(savedText(tab), "typed last", "the latest text is saved");
});
