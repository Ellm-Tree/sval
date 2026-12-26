/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * A Workspace panel tree with more rows than it shows: a tab selected from
 * outside the panel brings its row into sight, and an overlay scrollbar
 * draws clear of the rows.
 */

/**
 * Opens enough tabs that the tree scrolls, and waits for their rows to
 * unfold. A row unfolds from no height, so one still opening can lie in
 * sight before the panel has scrolled to it. Each tab's own row is waited
 * for, since the tree can still hold rows of tabs an earlier task closed.
 *
 * @returns {Promise<Element>} the tree.
 */
async function withScrollingTree() {
  for (let i = 0; i < 40; i++) {
    BrowserTestUtils.addTab(gBrowser, `https://example.com/scroll/${i}`, {
      createLazyBrowser: true,
    });
  }
  const tree = document.querySelector(".sval-tree");
  await TestUtils.waitForCondition(
    () =>
      gBrowser.tabs.every(tab =>
        SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(tab))
      ),
    "a row for every tab"
  );
  await rowsSettled();
  Assert.greater(
    tree.scrollHeight,
    tree.clientHeight,
    "the tree holds more rows than it shows"
  );
  return tree;
}

/**
 * @param {Element} tree
 * @param {MozTabbrowserTab} tab
 * @returns {boolean} whether `tab`'s row lies wholly inside the tree's box.
 */
function rowInSight(tree, tab) {
  const row = SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(tab));
  if (!row) {
    return false;
  }
  const box = tree.getBoundingClientRect();
  const rect = row.getBoundingClientRect();
  return rect.top >= box.top - 1 && rect.bottom <= box.bottom + 1;
}

add_task(async function the_rows_end_clear_of_an_overlay_scrollbar() {
  const short = document.querySelector(".sval-tree");
  Assert.ok(
    !short.hasAttribute("sval-scrolls"),
    "a tree that shows all its rows keeps no room"
  );
  const tree = await withScrollingTree();
  await TestUtils.waitForCondition(
    () => tree.hasAttribute("sval-scrolls"),
    "the tree marked as scrolling"
  );
  Assert.ok(tree.hasAttribute("sval-scrolls"), "a tree that scrolls has room");
  if (matchMedia("(-moz-overlay-scrollbars)").matches) {
    const room = parseFloat(
      getComputedStyle(tree).getPropertyValue("--sval-scrollbar-room")
    );
    const row = tree.querySelector('[role="treeitem"]');
    const end =
      tree.getBoundingClientRect().right - row.getBoundingClientRect().right;
    Assert.greaterOrEqual(
      end,
      room - 1,
      "the rows end before the scrollbar's room"
    );
  }
});

add_task(async function a_tab_selected_outside_the_panel_scrolls_to_its_row() {
  const tree = await withScrollingTree();
  const last = gBrowser.tabs.at(-1);
  const first = gBrowser.tabs[0];
  await selectTab(first);
  tree.scrollTop = 0;
  Assert.ok(!rowInSight(tree, last), "the last tab's row starts out of sight");

  await selectTab(last);
  await TestUtils.waitForCondition(
    () => rowInSight(tree, last),
    "the last tab's row scrolled into sight"
  );
  Assert.ok(rowInSight(tree, last), "the selected tab's row shows");

  const top = tree.scrollTop;
  await selectTab(gBrowser.tabs.at(-2));
  Assert.equal(tree.scrollTop, top, "a row already in sight scrolls nothing");

  await selectTab(first);
  await TestUtils.waitForCondition(
    () => rowInSight(tree, first),
    "the first tab's row scrolled back into sight"
  );
  Assert.ok(rowInSight(tree, first), "and back up to the first");
});
