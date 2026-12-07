/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Sval's groups as extensions see them (extension compatibility spec §9):
 * the colour each reports, which group holds a tab, the order groups come
 * in, their ids, and what a change between two views reports.
 */

const {
  COLORS,
  changesBetween,
  emptiedGroupOps,
  extensionColorOf,
  groupOf,
  groupsIn,
  idOfGroup,
  newGroupPlace,
  svalColorOf,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionGroups.sys.mjs"
);

/**
 * A Workspace "ws" holding group "outer" (with group "inner" inside, which
 * holds tab "deep" and split "split" of tabs "pane1" and "pane2"), tab
 * "loose" after it, and group "second".
 *
 * @returns {object} The `nodes` map.
 */
function fixture() {
  const node = (kind, parent, order, extra = {}) => ({
    kind,
    placement: parent ? { parent, order } : undefined,
    content: { name: "" },
    ...extra,
  });
  return {
    ws: node("workspace", null, null),
    outer: node("group", "ws", "10", {
      content: { name: "Outer" },
      appearance: { color: "blue" },
    }),
    inner: node("group", "outer", "10", { appearance: { color: "black" } }),
    deep: node("tab", "inner", "10"),
    split: node("split", "inner", "20"),
    pane1: node("tab", "split", "10"),
    pane2: node("tab", "split", "20"),
    loose: node("tab", "ws", "20"),
    second: node("group", "ws", "30"),
  };
}

add_task(function each_firefox_colour_is_a_preset_of_sval() {
  for (const color of COLORS) {
    Assert.equal(
      extensionColorOf(svalColorOf(color)),
      color,
      `${color} reports as itself`
    );
  }
  Assert.equal(svalColorOf("grey"), "gray", "grey is Sval's gray");
  Assert.equal(extensionColorOf("gray"), "grey", "and gray reports as grey");
});

add_task(function other_colours_report_the_closest_of_the_nine() {
  Assert.equal(extensionColorOf("black"), "grey", "black is closest to grey");
  Assert.equal(extensionColorOf(null), "grey", "no colour is grey");
  Assert.equal(
    extensionColorOf({ h: 28, c: 0.15 }),
    "red",
    "a custom red is red"
  );
  Assert.equal(
    extensionColorOf({
      h: 300,
      c: 0.12,
      l: 0.5,
      to: { h: 140, c: 0.1, l: 0.5 },
    }),
    "purple",
    "a gradient goes by the colour it starts from"
  );
  Assert.equal(
    extensionColorOf({ h: 140, c: 0.005 }),
    "grey",
    "a colour with almost no chroma is grey"
  );
  Assert.equal(
    extensionColorOf("not a colour"),
    "grey",
    "a colour this build cannot draw is no colour"
  );
});

add_task(function a_tab_is_in_the_innermost_group_holding_it() {
  const nodes = fixture();
  Assert.equal(groupOf(nodes, "deep"), "inner", "a tab in a nested group");
  Assert.equal(groupOf(nodes, "pane1"), "inner", "a pane is in its split's");
  Assert.equal(groupOf(nodes, "loose"), null, "a tab of the Workspace");
  Assert.equal(groupOf(nodes, "inner"), "outer", "a group in a group");
  Assert.equal(groupOf(nodes, "gone"), null, "a node the tree lacks");
});

add_task(function a_workspaces_groups_come_in_the_panels_order() {
  Assert.deepEqual(
    groupsIn(fixture(), "ws"),
    ["outer", "inner", "second"],
    "depth first, in sibling order"
  );
});

add_task(function a_groups_id_holds_while_sval_runs() {
  const first = idOfGroup("a-group");
  Assert.equal(idOfGroup("a-group"), first, "the same node, the same id");
  Assert.notEqual(idOfGroup("another"), first, "another node, another id");
  Assert.ok(Number.isInteger(first) && first > 0, "a positive integer");
});

add_task(function a_change_between_two_views_reports_what_changed() {
  const before = { ws: "ws", nodes: fixture(), folded: new Set(["inner"]) };
  const nodes = fixture();
  nodes.outer.content = { name: "Renamed" };
  nodes.second.placement = { parent: "ws", order: "05" };
  delete nodes.inner;
  delete nodes.deep;
  delete nodes.split;
  delete nodes.pane1;
  delete nodes.pane2;
  nodes.third = {
    kind: "group",
    placement: { parent: "ws", order: "40" },
    content: { name: "" },
  };
  // "second" moves ahead of "outer", so it is reported in that order.
  const now = { ws: "ws", nodes, folded: new Set(["second"]) };
  Assert.deepEqual(
    changesBetween(before, now),
    {
      created: ["third"],
      removed: ["inner"],
      updated: ["second", "outer"],
      moved: ["second"],
    },
    "made, deleted, renamed, folded and moved"
  );
  Assert.deepEqual(
    changesBetween(before, before),
    { created: [], removed: [], updated: [], moved: [] },
    "the same view reports nothing"
  );
});

add_task(function a_window_showing_another_workspace_swaps_its_groups() {
  const nodes = fixture();
  nodes.other = { kind: "workspace", content: { name: "" } };
  nodes.elsewhere = {
    kind: "group",
    placement: { parent: "other", order: "10" },
    content: { name: "" },
  };
  const changes = changesBetween(
    { ws: "ws", nodes, folded: new Set() },
    { ws: "other", nodes, folded: new Set() }
  );
  Assert.deepEqual(changes.created, ["elsewhere"], "its groups appear");
  Assert.deepEqual(
    changes.removed,
    ["outer", "inner", "second"],
    "the other Workspace's go"
  );
  Assert.deepEqual(
    changesBetween(null, { ws: "ws", nodes, folded: new Set() }).created,
    ["outer", "inner", "second"],
    "a window that showed nothing gains every group"
  );
});

add_task(function a_group_a_move_leaves_empty_is_deleted() {
  const removes = (nodes, ids, to) =>
    emptiedGroupOps(
      nodes,
      ids.map(id => ({ id, newParent: to }))
    ).map(op => op.id);
  Assert.deepEqual(
    removes(fixture(), ["deep", "split"], "outer"),
    ["inner"],
    "a group whose last nodes leave goes, and the group they enter stays"
  );
  Assert.deepEqual(
    removes(fixture(), ["deep"], "outer"),
    [],
    "a group that still holds a split stays"
  );
  Assert.deepEqual(
    removes(fixture(), ["deep", "split"], "second"),
    ["inner", "outer"],
    "a group left empty by such a delete goes too"
  );
  const nodes = fixture();
  nodes.extra = {
    kind: "tab",
    placement: { parent: "outer", order: "20" },
    content: { name: "" },
  };
  Assert.deepEqual(
    removes(nodes, ["extra"], "ws"),
    [],
    "a group that still holds a group is not empty"
  );
});

add_task(function a_new_group_never_goes_inside_a_group() {
  Assert.deepEqual(
    newGroupPlace(fixture(), ["deep"]),
    { parent: "outer", before: "inner", after: null, members: ["deep"] },
    "a tab in a group gets a group right after that group"
  );
  Assert.deepEqual(
    newGroupPlace(fixture(), ["loose"]),
    { parent: "ws", before: "outer", after: "second", members: ["loose"] },
    "a tab in no group gets a group in its place"
  );
  const nodes = fixture();
  nodes.x = {
    kind: "tab",
    placement: { parent: "outer", order: "20" },
    content: { name: "" },
  };
  Assert.deepEqual(
    newGroupPlace(nodes, ["deep", "x"]),
    { parent: "outer", before: "inner", after: null, members: ["deep", "x"] },
    "a member beside the old group is no neighbour of the new one"
  );
});
