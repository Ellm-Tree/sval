/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A tab's node carries its Back and Forward lists, read from the tab's
 * session history as each page commits, so another device opens the tab
 * with Back working. `browser_sval_restore.js` covers that opening.
 */

/* import-globals-from head.js */

const pageAt = n => `https://example.com/?trail-${n}`;

/**
 * The trail `tab`'s node holds once the observer has written what the tab
 * committed, as `{back, forward}` lists of addresses.
 *
 * @param {object} tab
 * @returns {Promise<{back: string[], forward: string[]}>}
 */
async function trailOf(tab) {
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const id = SvalPanel.observer.nodeIdFor(tab);
  const node = (await nodes(SvalPanel.engine))[id];
  const trail = node?.content?.trail;
  const urls = steps => (steps ?? []).map(step => step.url);
  return trail?.url === node?.content?.url
    ? { back: urls(trail.back), forward: urls(trail.forward) }
    : { back: [], forward: [] };
}

/**
 * Waits for `tab`'s node to hold `expected`.
 *
 * @param {object} tab
 * @param {{back: string[], forward: string[]}} expected
 * @param {string} what
 */
async function trailBecomes(tab, expected, what) {
  let held;
  await TestUtils.waitForCondition(async () => {
    held = await trailOf(tab);
    return JSON.stringify(held) === JSON.stringify(expected);
  }, what).catch(err => {
    Assert.deepEqual(held, expected, what);
    throw err;
  });
  Assert.deepEqual(held, expected, what);
}

/**
 * Loads `url` in `tab` as a link would, and waits for its page.
 *
 * @param {object} tab
 * @param {string} url
 */
async function go(tab, url) {
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, url);
  await pageReady(tab.linkedBrowser, url);
}

add_task(async function a_tab_writes_its_back_and_forward_pages() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, pageAt(2));
  await go(tab, pageAt(3));
  await trailBecomes(
    tab,
    { back: [pageAt(2), pageAt(1)], forward: [] },
    "the node holds the pages behind the tab's, nearest first"
  );

  const back = BrowserTestUtils.waitForLocationChange(gBrowser, pageAt(2));
  gBrowser.goBack();
  await within(back, 10_000, "going back");
  await trailBecomes(
    tab,
    { back: [pageAt(1)], forward: [pageAt(3)] },
    "Back moves a page into the Forward list"
  );
});

add_task(async function a_trail_holds_six_pages_each_way() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(0));
  await filedAt(tab);
  for (let n = 1; n <= 8; n++) {
    await go(tab, pageAt(n));
  }
  await trailBecomes(
    tab,
    { back: [7, 6, 5, 4, 3, 2].map(pageAt), forward: [] },
    "the six nearest pages back, the older ones left out"
  );
});

add_task(async function a_page_that_stays_on_the_device_is_left_out() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage("about:license");
  await go(tab, pageAt(1));
  await go(tab, pageAt(2));
  await trailBecomes(
    tab,
    { back: [pageAt(1)], forward: [] },
    "an about: page is no page another device opens"
  );
});

add_task(async function no_trail_while_the_device_keeps_no_history() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  await SpecialPowers.pushPrefEnv({
    set: [["places.history.enabled", false]],
  });
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, pageAt(2));
  await TestUtils.waitForCondition(async () => {
    await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
    const node = (await nodes(SvalPanel.engine))[
      SvalPanel.observer.nodeIdFor(tab)
    ];
    return node?.content?.url === pageAt(2);
  }, "the node follows the tab");
  Assert.deepEqual(
    await trailOf(tab),
    { back: [], forward: [] },
    "the node holds no pages behind it"
  );
  await SpecialPowers.popPrefEnv();
});

add_task(async function a_commit_that_leaves_the_trail_writes_nothing() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, pageAt(2));
  await trailBecomes(
    tab,
    { back: [pageAt(1)], forward: [] },
    "the node holds the page behind the tab's"
  );
  const id = SvalPanel.observer.nodeIdFor(tab);
  const engine = SvalPanel.engine;
  const writes = [];
  const mutate = engine.mutate;
  engine.mutate = function (op) {
    writes.push(op);
    return mutate.call(this, op);
  };
  atTaskEnd(() => {
    delete engine.mutate;
    if (engine.mutate !== mutate) {
      engine.mutate = mutate;
    }
  });
  const contentWrites = () =>
    writes.filter(op => op.kind === "setContent" && op.id === id);

  // A new document at the same address, in the same entry.
  const replaced = BrowserTestUtils.browserLoaded(
    tab.linkedBrowser,
    false,
    pageAt(2)
  );
  await SpecialPowers.spawn(tab.linkedBrowser, [pageAt(2)], url => {
    content.location.replace(url);
  });
  await within(replaced, 10_000, "the page loading again");
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  Assert.deepEqual(
    contentWrites(),
    [],
    "the same page and trail write nothing"
  );

  await go(tab, pageAt(3));
  await trailBecomes(
    tab,
    { back: [pageAt(2), pageAt(1)], forward: [] },
    "a new page moves the trail"
  );
  Assert.ok(contentWrites().length, "which the observer writes");
});

add_task(async function a_page_in_reader_view_is_the_article_it_shows() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const article =
    "https://example.com/browser/browser/components/sval/test/browser/sval_reader_article.html";
  const reader = `about:reader?url=${encodeURIComponent(article)}`;
  const tab = await openPage(pageAt(1));
  await filedAt(tab);
  await go(tab, reader);
  await go(tab, pageAt(2));
  await trailBecomes(
    tab,
    { back: [article, pageAt(1)], forward: [] },
    "the trail holds the article's own address"
  );
});
