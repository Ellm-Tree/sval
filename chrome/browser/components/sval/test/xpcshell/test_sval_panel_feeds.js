/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from panel_model_head.js */

/**
 * A Satellite Feed in the Workspace panel (feeds spec §1.3, §4): its rows
 * name the feed and its items, the service decides what is in it, and an
 * item dragged out opens an ordinary tab where it lands.
 */

/** A Workspace with a feed of two items, a group and a loose tab. */
function feedDocument() {
  const nodes = {
    ws: node({ kind: "workspace", name: "Work", order: "80" }),
    feed: node({ kind: "group", name: "Notes", parent: "ws", order: "40" }),
    "i-1": node({
      kind: "tab",
      name: "First",
      parent: "feed",
      order: "40",
      url: "https://notes.example/1",
    }),
    "i-2": node({
      kind: "tab",
      name: "Second",
      parent: "feed",
      order: "80",
      url: "https://notes.example/2",
    }),
    group: node({ kind: "group", name: "Reading", parent: "ws", order: "80" }),
    loose: node({
      kind: "tab",
      name: "Loose",
      parent: "ws",
      order: "c0",
      url: "https://loose.example/",
    }),
  };
  nodes.feed.source = {
    service: "rss",
    host: "notes.example",
    query: "https://notes.example/feed.xml",
    every_minutes: 30,
  };
  nodes["i-1"].content.local = true;
  nodes["i-2"].content.local = true;
  return nodes;
}

add_task(function a_feeds_rows_name_the_feed_and_its_items() {
  const rows = SvalPanelModel.rows(feedDocument(), {
    isCollapsed: () => false,
    root: "ws",
  });
  const byId = Object.fromEntries(rows.map(row => [row.id, row]));
  Assert.equal(byId.feed.feed, "rss");
  Assert.equal(byId["i-1"].feedItem, "feed");
  Assert.equal(byId.group.feed, undefined);
  Assert.equal(byId.loose.feedItem, undefined);
});

add_task(function a_feed_offers_refresh_and_its_items_open_in_a_new_tab() {
  const { contextMenuItems } = SvalPanelModel;
  const feed = contextMenuItems(SvalTree.GROUP, { feed: true });
  Assert.ok(feed.includes("refresh"));
  Assert.ok(!feed.includes("addTab") && !feed.includes("addGroup"));
  Assert.ok(feed.includes("edit") && feed.includes("deleteGroup"));

  const item = contextMenuItems(SvalTree.TAB, { feedItem: true });
  Assert.ok(item.includes("openInNewTab"));
  Assert.ok(item.includes("backToItem"));
  for (const fixed of ["moveToGroup", "rename", "pin", "duplicate"]) {
    Assert.ok(!item.includes(fixed), fixed);
  }
  Assert.ok(item.includes("close"), "an item closes, which dismisses it");

  Assert.ok(!contextMenuItems(SvalTree.GROUP).includes("refresh"));
  Assert.ok(!contextMenuItems(SvalTree.TAB).includes("openInNewTab"));
});

add_task(function nothing_is_dropped_into_a_feed() {
  const nodes = feedDocument();
  const { dropTarget, dropTargets } = SvalPanelModel;
  Assert.equal(dropTarget(nodes, "loose", "feed", "into", "ws"), null);
  Assert.equal(dropTarget(nodes, "loose", "i-1", "after", "ws"), null);
  Assert.equal(dropTargets(nodes, ["loose"], "feed", "firstChild", "ws"), null);
  Assert.ok(
    dropTarget(nodes, "loose", "group", "into", "ws"),
    "a group of tabs still takes a drop"
  );
});

add_task(function an_item_is_never_moved() {
  const nodes = feedDocument();
  const { dropTarget, dropTargets } = SvalPanelModel;
  Assert.equal(dropTarget(nodes, "i-1", "i-2", "after", "ws"), null);
  Assert.equal(
    dropTargets(nodes, ["i-1", "loose"], "group", "into", "ws"),
    null
  );
});

add_task(function an_item_dragged_out_opens_an_ordinary_tab_where_it_lands() {
  const nodes = feedDocument();
  const { feedItemCopy } = SvalPanelModel;
  Assert.deepEqual(feedItemCopy(nodes, "i-1", "loose", "before", "ws", "new"), {
    kind: "addTab",
    parent: "ws",
    name: "First",
    url: "https://notes.example/1",
    id: "new",
    before: "group",
    after: "loose",
  });
  Assert.equal(
    feedItemCopy(nodes, "i-1", "i-2", "after", "ws", "new"),
    null,
    "not back into the feed"
  );
  Assert.equal(
    feedItemCopy(nodes, "loose", "group", "into", "ws", "new"),
    null,
    "only an item is copied"
  );
});
