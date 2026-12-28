/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * A Satellite Feed's rows in the Workspace panel (feeds spec §4): its
 * items with their second line and unread dot, its status when it can't
 * fill, the line it shows when empty, and Open in New Tab.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

const { SvalFeeds } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFeeds.sys.mjs"
);

const SERVICE =
  getRootDirectory(gTestPath).replace(
    "chrome://mochitests/content",
    "https://example.com"
  ) + "sval_feed.sjs";

/**
 * A Workspace with an RSS Satellite Feed reading `query` of the test
 * service, fetched once.
 *
 * @param {string} query `posts`, `empty`, `signed-out` or `broken`.
 * @param {object} [options]
 * @param {boolean} [options.hideRead]
 * @param {?string} [options.color] The Satellite Feed's colour.
 * @returns {Promise<object>} `withFreshPanel`'s answer and the feed's id.
 */
async function aFeedRow(query, { hideRead = false, color = null } = {}) {
  const feed = crypto.randomUUID();
  const panel = await withFreshPanel({
    async before({ engine, settings, ids }) {
      await engine.mutate({
        kind: "batch",
        now: Date.now(),
        ops: [
          { kind: "addGroup", parent: ids.workspace, name: "Notes", id: feed },
          {
            kind: "setSource",
            id: feed,
            service: "rss",
            host: "example.com",
            query: `${SERVICE}?${query}`,
            everyMinutes: 30,
            hideRead,
          },
          ...(color
            ? [{ kind: "setAppearance", id: feed, color, emoji: null }]
            : []),
        ],
      });
      settings.setCollapsed(feed, false);
    },
  });
  const feeds = await within(
    SvalFeeds.startFor(SvalPanel.engine),
    10_000,
    "Satellite Feeds starting"
  );
  await within(feeds.refresh(feed), 10_000, "the feed's first fetch");
  await within(SvalPanel.refresh(), 10_000, "the panel redrawing");
  return { ...panel, feed, feeds };
}

/**
 * @param {DOMRect} rect
 * @returns {Promise<number>} how many colours the window draws in `rect`.
 */
async function coloursIn(rect) {
  const bitmap = await window.browsingContext.currentWindowGlobal.drawSnapshot(
    rect,
    1,
    "white"
  );
  const canvas = new OffscreenCanvas(bitmap.width, bitmap.height);
  const context = canvas.getContext("2d");
  context.drawImage(bitmap, 0, 0);
  const { data } = context.getImageData(0, 0, bitmap.width, bitmap.height);
  const colours = new Set();
  for (let i = 0; i < data.length; i += 4) {
    colours.add(`${data[i]},${data[i + 1]},${data[i + 2]}`);
  }
  return colours.size;
}

/** @param {string} id @returns {Element} */
function rowOf(id) {
  return SvalPanel._rowElementFor(id);
}

/**
 * @param {string} feed
 * @returns {Element[]} The feed's item rows, in the panel's order.
 */
function itemRows(feed) {
  return [
    ...SvalPanel._els.tree.querySelectorAll(".sval-row[data-feed-item]"),
  ].filter(
    row => SvalPanel.nodes[row.dataset.nodeId]?.placement?.parent === feed
  );
}

add_task(async function a_feeds_items_are_rows_with_a_second_line() {
  const { feed, feeds } = await aFeedRow("posts");
  Assert.equal(rowOf(feed).getAttribute("data-feed"), "rss");
  const items = itemRows(feed);
  Assert.deepEqual(
    items.map(row => SvalPanel.nodes[row.dataset.nodeId].content.url),
    ["https://example.com/newer", "https://example.com/older"],
    "the service's order, newest first"
  );
  const shown = feeds.itemOf(feed, items[0].dataset.nodeId);
  Assert.equal(shown.detail, "Ann", "the service's second line");
  Assert.equal(
    items[0].querySelector(".sval-row-detail").textContent,
    shown.detail,
    "drawn under the item's name"
  );
  Assert.ok(items.every(row => row.hasAttribute("data-unread")));
  Assert.ok(
    rowOf(feed).querySelector(".sval-row-feed-line").hidden,
    "a feed with items shows no line"
  );
});

/**
 * A post shown for less than its wait keeps its dot: Firefox showing it on
 * its own is no reading. The wait itself is waited out by
 * a_read_post_closes_when_the_user_moves_on.
 */
add_task(async function a_post_shown_briefly_keeps_its_dot() {
  const { feed } = await aFeedRow("posts");
  const [first] = itemRows(feed);
  const id = first.dataset.nodeId;
  await within(
    SvalPanel.activate({ id, kind: "tab", feedItem: feed }),
    10_000,
    "showing the item"
  );
  await switchDone();
  const other = BrowserTestUtils.addTab(gBrowser, "about:blank");
  await selectTab(other);
  await within(SvalPanel.refresh(), 10_000, "the panel redrawing");
  Assert.ok(rowOf(id).hasAttribute("data-unread"), "the dot stays");
  BrowserTestUtils.removeTab(other);
});

add_task(async function open_in_new_tab_leaves_the_item_in_its_feed() {
  const { feed, ids } = await aFeedRow("posts");
  const [first] = itemRows(feed);
  const item = first.dataset.nodeId;
  const menu = await openContextMenu(first);
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  await chooseMenuItem(
    menu.querySelector('[data-sval-menu-id="openInNewTab"]'),
    menu,
    "Open in New Tab"
  );
  await within(hidden, 10_000, "the menu closing");
  await TestUtils.waitForCondition(
    () =>
      Object.values(SvalPanel.nodes).some(
        node =>
          node.placement?.parent === ids.workspace &&
          node.content?.url === "https://example.com/newer"
      ),
    "an ordinary tab at the item's address"
  );
  const opened = Object.entries(SvalPanel.nodes).find(
    ([, node]) =>
      node.placement?.parent === ids.workspace &&
      node.content?.url === "https://example.com/newer"
  );
  Assert.ok(!opened[1].content.local, "the new tab syncs");
  const feedMenu = await openContextMenu(rowOf(feed));
  for (const command of ["refresh", "showHidden", "openFeedSite"]) {
    Assert.ok(
      !feedMenu.querySelector(`[data-sval-menu-id="${command}"]`).hidden,
      `a feed's menu offers ${command}`
    );
  }
  const feedHidden = BrowserTestUtils.waitForPopupEvent(feedMenu, "hidden");
  feedMenu.hidePopup();
  await within(feedHidden, 10_000, "the feed's menu closing");
  Assert.ok(SvalPanel.nodes[item], "the item stays in its feed");
  const siblings = SvalTree.childrenByParent(SvalPanel.nodes).get(
    ids.workspace
  );
  Assert.equal(
    siblings[siblings.indexOf(feed) + 1],
    opened[0],
    "the new tab comes right after the feed"
  );
});

/**
 * An item tab the user or a site took off its item's page goes back to it
 * from the row's refresh button or Go to Original Page, as a pin goes back to its
 * saved page.
 */
add_task(async function an_item_tab_off_its_page_goes_back_to_it() {
  const { feed } = await aFeedRow("posts");
  const [first] = itemRows(feed);
  const id = first.dataset.nodeId;
  const itemUrl = SvalPanel.nodes[id].content.url;
  const backOffered = async () => {
    const menu = await openContextMenu(rowOf(id));
    const offered = !menu.querySelector('[data-sval-menu-id="backToItem"]')
      .hidden;
    const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
    menu.hidePopup();
    await within(hidden, 10_000, "the item's menu closing");
    return offered;
  };
  await clickOn(first, "the first post");
  await switchDone();
  const browser = gBrowser.selectedBrowser;
  await committed(browser, itemUrl);
  Assert.ok(!(await backOffered()), "on its page, the item offers no way back");
  Assert.ok(!rowOf(id).hasAttribute("data-off-item"));

  const elsewhere = "https://example.com/elsewhere";
  BrowserTestUtils.startLoadingURIString(browser, elsewhere);
  await committed(browser, elsewhere);
  await TestUtils.waitForCondition(
    () => rowOf(id)?.hasAttribute("data-off-item"),
    "the row marks the item tab as off its page"
  );
  Assert.ok(await backOffered(), "its menu offers Go to Original Page");

  await clickOn(
    rowOf(id).querySelector(".sval-row-item-back"),
    "the item's refresh button"
  );
  await committed(browser, itemUrl);
  await TestUtils.waitForCondition(
    () => !rowOf(id)?.hasAttribute("data-off-item"),
    "the row is back on its item"
  );
  Assert.ok(SvalPanel.nodes[id], "the item stays in its feed");
});

/**
 * An item tab that unloads while off its item's page loads the item when it
 * loads again, as an unloaded pin loads its saved page.
 */
add_task(async function an_unloaded_item_tab_loads_its_original_page() {
  const { feed } = await aFeedRow("posts");
  const [first] = itemRows(feed);
  const id = first.dataset.nodeId;
  const itemUrl = SvalPanel.nodes[id].content.url;
  await clickOn(first, "the first post");
  await switchDone();
  const tab = gBrowser.selectedTab;
  await pageReady(tab.linkedBrowser, itemUrl);
  const elsewhere = "https://example.com/elsewhere";
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, elsewhere);
  await committed(tab.linkedBrowser, elsewhere);
  await TestUtils.waitForCondition(
    () => SvalPanel.nodes[id]?.content?.url === elsewhere,
    "the item's node follows the tab"
  );

  const other = BrowserTestUtils.addTab(gBrowser, "about:blank");
  await selectTab(other);
  await within(
    gBrowser.explicitUnloadTabs([tab]),
    10_000,
    "the item's tab unloading"
  );
  Assert.ok(!tab.linkedPanel, "the item's tab unloaded");
  await TestUtils.waitForCondition(
    () => SvalPanel.nodes[id]?.content?.url === itemUrl,
    "the unloaded item's node goes back to its original page"
  );
  Assert.ok(!rowOf(id).hasAttribute("data-off-item"));

  await selectTab(tab);
  await committed(tab.linkedBrowser, itemUrl);
  BrowserTestUtils.removeTab(other);
});

add_task(async function a_refused_sign_in_marks_the_row() {
  const { feed } = await aFeedRow("signed-out");
  const row = rowOf(feed);
  Assert.equal(row.getAttribute("data-feed-status"), "signed-out");
  Assert.ok(!row.querySelector(".sval-row-feed-mark").hidden);
  const fix = row.querySelector(".sval-row-feed-fix");
  Assert.ok(!fix.hidden);
  Assert.equal(fix.getAttribute("data-command"), "feedSignIn");
});

add_task(async function a_failing_service_marks_the_row_with_its_glyph() {
  const { feed } = await aFeedRow("broken");
  const row = rowOf(feed);
  Assert.equal(row.getAttribute("data-feed-status"), "service-error");
  const mark = row.querySelector(".sval-row-feed-mark");
  Assert.ok(!mark.hidden);
  // The mark's glyph, inside its tinted circle, draws more than the tint.
  const box = mark.getBoundingClientRect();
  const size = parseFloat(getComputedStyle(mark, "::before").width);
  const glyph = new DOMRect(
    box.left + (box.width - size) / 2,
    box.top + (box.height - size) / 2,
    size,
    size
  );
  Assert.greater(await coloursIn(glyph), 1, "the mark draws its glyph");
});

/**
 * A post nobody has opened shows its feed's website's icon, which Sval
 * fetches, and an opened post's icon stays that post's alone.
 */
add_task(async function an_unopened_post_shows_the_websites_icon() {
  const { feed, feeds } = await aFeedRow("with-site");
  const [newer, older] = itemRows(feed);
  const iconOf = row =>
    rowOf(row.dataset.nodeId)
      .querySelector(".sval-row-icon")
      .getAttribute("src");
  await TestUtils.waitForCondition(
    () => iconOf(older),
    "the unopened post takes its website's icon"
  );
  const icon = feeds.iconOf(feed);
  Assert.ok(icon.startsWith("data:image/png;base64,"), "kept as a PNG");
  Assert.equal(iconOf(older), icon);

  const page = Services.io.newURI(
    SvalPanel.nodes[newer.dataset.nodeId].content.url
  );
  await PlacesTestUtils.addVisits(page);
  registerCleanupFunction(() => PlacesUtils.history.clear());
  await PlacesUtils.favicons.setFaviconForPage(
    page,
    Services.io.newURI("https://example.com/icon.svg"),
    Services.io.newURI(
      "data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' width='16' height='16'/>"
    )
  );
  await TestUtils.waitForCondition(
    () => iconOf(newer) !== icon,
    "the opened post takes its own icon"
  );
  Assert.equal(iconOf(older), icon, "the unopened post keeps its website's");
});

add_task(async function an_empty_feed_says_so() {
  const { feed, ids } = await aFeedRow("empty");
  const row = rowOf(feed);
  Assert.ok(!row.hasAttribute("data-feed-status"));
  Assert.ok(!row.querySelector(".sval-row-feed-line").hidden);
  Assert.ok(row.querySelector(".sval-row-feed-fix").hidden);
  // The line under it leaves its glyph as far down its row as a group's
  // folder is in the group's row.
  const group = SvalPanel._rowElementFor(ids.groupA);
  const middle = (el, within) => {
    const box = el.getBoundingClientRect();
    return (box.top + box.bottom) / 2 - within.getBoundingClientRect().top;
  };
  sameLength(
    middle(row.querySelector(".sval-row-feed"), row),
    middle(group.querySelector(".sval-row-folder"), group),
    "the glyph's place in its row"
  );
});

add_task(async function the_feeds_glyph_refreshes_it() {
  const { feed, feeds } = await aFeedRow("posts");
  const before = feeds.statusOf(feed).updatedAt;
  const glyph = rowOf(feed).querySelector(".sval-row-feed");
  Assert.equal(glyph.getAttribute("data-command"), "refresh");
  const colours = await coloursIn(glyph.getBoundingClientRect());
  Assert.greater(colours, 1, "the glyph draws over the row");
  const turned = BrowserTestUtils.waitForEvent(glyph, "animationiteration");
  await clickOn(glyph, "the feed's glyph");
  await TestUtils.waitForCondition(
    () => feeds.statusOf(feed).updatedAt > before,
    "the feed fetched again"
  );
  Assert.ok(
    rowOf(feed).hasAttribute("data-busy"),
    "the glyph keeps turning after a quick refresh"
  );
  await within(turned, 10_000, "the glyph's first whole turn");
  await TestUtils.waitForCondition(
    () => !rowOf(feed).hasAttribute("data-busy"),
    "the glyph stops after its turn"
  );
});

/**
 * In a coloured group, the post above a closing last post joins it with no
 * gap until the closing post is gone.
 */
add_task(async function the_last_post_leaves_with_no_gap_above_it() {
  const { feed } = await aFeedRow("posts", { color: "red" });
  const rows = itemRows(feed);
  const last = rows.at(-1);
  const aboveId = rows.at(-2).dataset.nodeId;
  await SvalPanel._close(last.dataset.nodeId);
  // The close draws the post's exit in the same render, so the edges are
  // read as the exit starts.
  Assert.ok(last.classList.contains("sval-row-leaving"), "the post leaving");
  const gap =
    last.getBoundingClientRect().top -
    rowOf(aboveId).getBoundingClientRect().bottom;
  Assert.ok(edgesMeet(gap, 0), `the post above meets the leaving post: ${gap}`);
  await TestUtils.waitForCondition(() => !last.isConnected, "the post gone");
});

add_task(async function a_read_post_closes_when_the_user_moves_on() {
  const { feed } = await aFeedRow("posts", { hideRead: true });
  const [first, second] = itemRows(feed);
  const id = first.dataset.nodeId;
  const next = second.dataset.nodeId;
  await clickOn(first, "the first post");
  // The one task that waits out the 3 seconds a post takes to count as
  // opened.
  await TestUtils.waitForCondition(
    () => SvalPanel._readingItem?.id === id,
    "the post is being read",
    100,
    100
  );
  Assert.ok(!rowOf(id).hasAttribute("data-unread"), "its dot clears");
  // Firefox shows the next post, as it does when the shown tab closes, and
  // the user moves on at once.
  await within(
    SvalPanel.activate({ id: next, kind: "tab", feedItem: feed }),
    10_000,
    "showing the next post"
  );
  await switchDone();
  const other = BrowserTestUtils.addTab(gBrowser, "about:blank");
  await selectTab(other);
  Assert.ok(
    rowOf(id).hasAttribute("data-read-leaving"),
    "the read post dims before it goes"
  );
  Assert.ok(
    !rowOf(next).hasAttribute("data-read-leaving"),
    "the post shown only a moment is not read"
  );
  EventUtils.synthesizeMouseAtCenter(
    gBrowser.selectedBrowser,
    { type: "mousemove" },
    window
  );
  await TestUtils.waitForCondition(
    () => !SvalPanel.nodes[id] && !rowOf(id),
    "the read post leaves once the pointer leaves it"
  );
  Assert.ok(rowOf(next), "and the other stays, unread");
  Assert.ok(rowOf(next).hasAttribute("data-unread"));
  BrowserTestUtils.removeTab(other);
});

/**
 * A group left inside a Satellite Feed drags out of it as any group does.
 */
add_task(async function a_group_inside_a_feed_drags_out() {
  const { engine, feed, ids } = await aFeedRow("posts");
  await engine.mutate({
    kind: "moveNode",
    id: ids.groupB,
    newParent: feed,
    before: null,
    after: null,
    now: Date.now(),
  });
  await within(SvalPanel.refresh(), 10_000, "the panel redrawing");
  const target = SvalPanel._rowElementFor(ids.groupA);
  const rect = target.getBoundingClientRect();
  Assert.equal(
    EventUtils.synthesizeDrop(
      rowOf(ids.groupB),
      target,
      null,
      "move",
      window,
      window,
      { clientY: rect.top + rect.height * 0.1 }
    ),
    "move",
    "the drop is taken"
  );
  await TestUtils.waitForCondition(
    () => SvalPanel.nodes[ids.groupB]?.placement?.parent === ids.workspace,
    "the group leaves the feed"
  );
  // The moved row flashes where it lands; the task ends once it has.
  await within(
    Promise.all(
      rowOf(ids.groupB)
        .getAnimations()
        .map(a => a.finished)
    ),
    10_000,
    "the moved row's flash"
  );
});

/**
 * A copy of an item's tab is an ordinary tab, filed beside the feed: a feed
 * holds the items its service lists alone, and drops anything else.
 */
add_task(async function a_copy_of_an_items_tab_goes_beside_the_feed() {
  const { feed, ids } = await aFeedRow("posts");
  const [first] = itemRows(feed);
  const id = first.dataset.nodeId;
  await within(
    SvalPanel.activate({ id, kind: "tab", feedItem: feed }),
    10_000,
    "opening the item"
  );
  const copy = await gBrowser.duplicateTab(gBrowser.selectedTab, true);
  atTaskEnd(() => BrowserTestUtils.removeTab(copy));
  // Sval files a copy when it opens, whatever its page is doing, so the
  // test waits for the filing and never for the page's load.
  await TestUtils.waitForCondition(() => {
    const filed = SvalSessionStore.getCustomTabValue(copy, "sval-node-id");
    return filed && filed !== id;
  }, "the copy is filed under a node of its own");
  await within(SvalPanel.observer.settled(), 10_000, "the copy's filing");
  const copyId = SvalSessionStore.getCustomTabValue(copy, "sval-node-id");
  Assert.ok(copyId && copyId !== id, "the copy is a node of its own");
  await TestUtils.waitForCondition(
    () => SvalPanel.nodes[copyId],
    "the panel holds the copy"
  );
  Assert.equal(
    SvalPanel.nodes[copyId].placement.parent,
    ids.workspace,
    "beside the feed, never inside it"
  );
});

/**
 * A group added while a feed's item is open goes beside the feed.
 */
add_task(async function a_group_added_beside_an_item_goes_beside_its_feed() {
  const { feed, ids } = await aFeedRow("posts");
  const [first] = itemRows(feed);
  const id = first.dataset.nodeId;
  await within(
    SvalPanel.activate({ id, kind: "tab", feedItem: feed }),
    10_000,
    "opening the item"
  );
  await TestUtils.waitForCondition(
    () => SvalPanel.selection.selectedId() === id,
    "the item is selected"
  );
  Assert.equal(
    SvalPanel._newGroupParent(),
    ids.workspace,
    "beside the feed, never inside it"
  );
});
