/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from panel_model_head.js */

/**
 * The context menu's item set per row kind, spec §10.5's F2/dblclick rename
 * plus right-click: a tab is a leaf and gets no "New group"; a group and a
 * workspace both get it, filed inside the row it was opened on. No kind
 * offers "New workspace": the switcher is where a workspace is made.
 */
add_task(function context_menu_items_depend_on_row_kind() {
  const { contextMenuItems } = SvalPanelModel;
  const { TAB, GROUP, WORKSPACE } = SvalTree;

  Assert.deepEqual(
    contextMenuItems(TAB),
    [
      "rename",
      "clearLabel",
      "duplicate",
      "copyMarkdownLink",
      "copyCleanAddress",
      "keepSeparator",
      "pin",
      "pinHere",
      "favorite",
      "moveSeparator",
      "moveToGroup",
      "moveToWorkspace",
      "moveToPeek",
      "createSplit",
      "addToSplit",
      "loadSeparator",
      "media",
      "unload",
      "keepLoaded",
      "neverArchive",
      "isolateTab",
      "shareTab",
      "closeSeparator",
      "archive",
      "close",
      "reopenTab",
    ],
    "a tab's name and copies, where it is kept, where it goes, how it " +
      "runs, and what takes it away, each block after a separator"
  );
  Assert.deepEqual(
    contextMenuItems(TAB, { bar: true }).filter(item =>
      item.startsWith("move")
    ),
    [
      "moveSeparator",
      "moveBefore",
      "moveAfter",
      "moveToGroup",
      "moveToWorkspace",
      "moveToPeek",
    ],
    "the menu bar's Tab menu moves a tab up and down too"
  );
  Assert.deepEqual(
    contextMenuItems(GROUP),
    [
      "addTab",
      "addGroup",
      "nameSeparator",
      "edit",
      "keepSeparator",
      "pin",
      "pinHere",
      "moveGroupToFavorites",
      "moveSeparator",
      "moveBefore",
      "moveAfter",
      "moveToGroup",
      "moveToWorkspace",
      "loadSeparator",
      "media",
      "unload",
      "closeSeparator",
      "deleteGroup",
    ],
    "a group can also hold a new group, and is a place, so it is edited " +
      "in its dialog; it is deleted, never closed; a block it offers " +
      "nothing from has no separator"
  );
  Assert.deepEqual(
    contextMenuItems(WORKSPACE),
    [
      "addTab",
      "addGroup",
      "nameSeparator",
      "edit",
      "closeSeparator",
      "deleteWorkspace",
    ],
    "a workspace has no moves: it is not a row, so it has no siblings here " +
      "to move among. It is deleted, never closed: closing its window is " +
      "what closes it"
  );
  Assert.deepEqual(
    contextMenuItems(TAB, { temporary: true }),
    [
      "duplicate",
      "copyMarkdownLink",
      "copyCleanAddress",
      "moveSeparator",
      "moveToGroup",
      "moveToPeek",
      "createSplit",
      "addToSplit",
      "loadSeparator",
      "media",
      "unload",
      "keepLoaded",
      "closeSeparator",
      "close",
      "reopenTab",
    ],
    "a private window's tab keeps its blocks without what that window " +
      "lacks, a name of the user's included, and the Archive"
  );
  for (const options of [{ agent: true }, { agent: true, several: true }]) {
    Assert.ok(
      !contextMenuItems(TAB, options).some(item =>
        ["archive", "neverArchive"].includes(item)
      ),
      "an agent's tab is never archived, so its menu offers neither entry"
    );
  }
  for (const options of [{ agent: true }, { temporary: true }]) {
    Assert.ok(
      !contextMenuItems(TAB, options).some(item =>
        ["isolateTab", "shareTab"].includes(item)
      ),
      "an agent's tab and a private window's keep their Workspace's jar"
    );
  }
  for (const command of ["archive", "neverArchive"]) {
    Assert.ok(
      contextMenuItems(TAB, { several: true }).includes(command),
      `a selection of tabs offers ${command}`
    );
  }
  Assert.ok(
    contextMenuItems(TAB, { pane: true }).includes("archive"),
    "a pane archives its split"
  );
  Assert.deepEqual(
    contextMenuItems(WORKSPACE, { temporary: true }),
    ["addTab", "addGroup", "nameSeparator", "edit"],
    "a block left empty takes its separator with it, at the end too"
  );
  Assert.ok(
    !contextMenuItems(WORKSPACE, { temporary: true }).includes(
      "deleteWorkspace"
    ),
    "a private window cannot delete its one workspace"
  );
  Assert.ok(
    !contextMenuItems(TAB, { temporary: true }).includes("moveToWorkspace"),
    "a private window has no other workspace to move a row to"
  );
  Assert.ok(
    !contextMenuItems(TAB, { temporary: true }).some(item =>
      item.startsWith("pin")
    ),
    "a private window shows no pins, so none is made there"
  );
  Assert.ok(
    !contextMenuItems(TAB, { temporary: true }).includes("favorite"),
    "WebDriver's window files nothing in Favorites"
  );
  Assert.ok(
    contextMenuItems(TAB, { temporary: true, showsFavorites: true }).includes(
      "favorite"
    ),
    "a private window's page can be a favorite"
  );
  Assert.ok(
    contextMenuItems(TAB, { pane: true }).includes("favorite"),
    "a pane's page can be a favorite, as the favorite button makes it"
  );
  Assert.ok(
    !contextMenuItems(TAB, { pane: true }).some(item => item.startsWith("pin")),
    "a pane is its split's, and is not pinned"
  );
  for (const options of [{ temporary: true }, { feed: true }]) {
    Assert.ok(
      !contextMenuItems(GROUP, options).some(item =>
        ["pin", "pinHere", "moveGroupToFavorites"].includes(item)
      ),
      "a private window's group and a Satellite Feed are kept as neither " +
        "pins nor favorites"
    );
  }
  for (const kind of [TAB, GROUP, WORKSPACE]) {
    Assert.ok(
      !contextMenuItems(kind).includes("addWorkspace"),
      `${kind} does not offer a new workspace: the switcher does`
    );
  }

  for (const kind of [GROUP, WORKSPACE]) {
    Assert.ok(
      contextMenuItems(kind).includes("addTab"),
      `${kind} offers a new tab inside it`
    );
  }
});

/**
 * Deleting a container with its contents deletes outright (spec §5.4: no
 * closed state, no tombstone), so the count offered before confirming is
 * every descendant the delete would take with it, at any depth.
 */
add_task(function descendant_count_is_every_descendant_not_just_children() {
  const { descendantCount } = SvalPanelModel;
  const nodes = nestedDocument();

  Assert.equal(
    descendantCount(nodes, "t-1"),
    0,
    "a leaf tab has no descendants"
  );
  Assert.equal(
    descendantCount(nodes, "g-a"),
    3,
    "the first group's three tabs are its descendants"
  );
  Assert.equal(
    descendantCount(nodes, "ws"),
    6,
    "the workspace's descendants are both groups and all four tabs"
  );

  const deep = {
    ...nodes,
    "g-c": node({ kind: "group", name: "Nested", parent: "g-b", order: "80" }),
    "t-5": node({ kind: "tab", name: "Five", parent: "g-c", order: "80" }),
  };
  Assert.equal(
    descendantCount(deep, "g-b"),
    3,
    "a group nested inside another group still counts as a live descendant"
  );
  Assert.equal(
    descendantCount(deep, "ws"),
    8,
    "and so does everything under it, transitively"
  );
});

add_task(function delete_workspace_text_says_the_tabs_go_too() {
  const { deleteWorkspaceText } = SvalPanelModel;

  const five = deleteWorkspaceText("Work", 5, 2);
  const empty = deleteWorkspaceText("Work", 0, 0);
  Assert.stringContains(five.title, "Work", "the workspace is named");
  Assert.stringContains(five.body, "5", "its tabs are counted");
  Assert.ok(!five.body.includes("2"), "without the groups");
  Assert.notEqual(five.body, empty.body, "the text says the tabs go with it");
  Assert.stringContains(
    deleteWorkspaceText("Work", 1, 0).body,
    "1",
    "one tab is counted"
  );
  const groupsOnly = deleteWorkspaceText("Work", 0, 2).body;
  Assert.stringContains(
    groupsOnly,
    "2",
    "with no tabs inside, the groups are what would be lost"
  );
  Assert.notEqual(
    groupsOnly,
    deleteWorkspaceText("Work", 2, 0).body,
    "and are told as groups"
  );
  Assert.equal(empty.title, five.title, "an empty workspace asks the same");
  Assert.ok(!/\d/.test(empty.body), "and names nothing inside it");
});

add_task(function delete_group_text_names_what_the_group_holds() {
  const { deleteGroupText } = SvalPanelModel;

  Assert.deepEqual(
    deleteGroupText("Reading", 3, 0),
    {
      title: "Delete “Reading”?",
      body: "Keep or close the 3 tabs inside.",
      keep: "Keep tabs",
      remove: "Close tabs",
    },
    "a group of tabs asks whether to keep or close them"
  );
  Assert.deepEqual(
    deleteGroupText("Reading", 1, 0),
    {
      title: "Delete “Reading”?",
      body: "Keep or close the tab inside.",
      keep: "Keep tab",
      remove: "Close tab",
    },
    "one tab is named as the tab"
  );
  Assert.deepEqual(
    deleteGroupText("Projects", 0, 2),
    {
      title: "Delete “Projects”?",
      body: "Keep or delete the 2 groups inside.",
      keep: "Keep groups",
      remove: "Delete groups",
    },
    "a group holding only groups names the groups"
  );
  Assert.deepEqual(
    deleteGroupText("Projects", 3, 1),
    {
      title: "Delete “Projects”?",
      body: "Keep or delete the 3 tabs and 1 group inside.",
      keep: "Keep all",
      remove: "Delete all",
    },
    "a group holding both names both"
  );
});

/**
 * The delete questions count tabs. A workspace of three groups each holding
 * two tabs has nine descendants and six tabs.
 */
add_task(function the_close_count_is_tabs_and_not_every_node() {
  const { descendantTabCount, descendantCount } = SvalPanelModel;
  const nodes = nestedDocument();

  Assert.equal(
    descendantCount(nodes, "ws"),
    6,
    "the workspace has six descendants: two groups and four tabs"
  );
  Assert.equal(
    descendantTabCount(nodes, "ws"),
    4,
    "but only four tabs, so the groups do not inflate the count"
  );
  Assert.equal(
    descendantTabCount(nodes, "t-1"),
    0,
    "a leaf tab has no tabs under it"
  );

  const empty = {
    ...nodes,
    "g-c": node({ kind: "group", name: "Empty", parent: "g-b", order: "e0" }),
  };
  Assert.equal(
    descendantTabCount(empty, "g-c"),
    0,
    "and a container holding nothing has none either"
  );

  // A group holding only groups has no tab to count, and deleting it still
  // destroys what the user made.
  const { descendantGroupCount } = SvalPanelModel;
  Assert.equal(
    descendantGroupCount(nodes, "ws"),
    2,
    "the workspace's two groups are counted as groups"
  );
  Assert.equal(
    descendantGroupCount(empty, "g-b"),
    1,
    "and so is a group nested inside a group"
  );
  Assert.equal(
    descendantGroupCount(nodes, "g-a"),
    0,
    "a group holding only tabs has no groups in it"
  );
});

/**
 * Archive and Never Archive act on the row's tab or on every row of its
 * selection, at any depth, and on nothing when a row of it is no tab
 * (archive controls spec §6). Archive is named for what it takes, and Never
 * archive is checked only when every tab carries the mark.
 */
add_task(function archive_entries_fit_the_tabs_they_act_on() {
  const { archiveTabs, archiveTakes, neverArchived } = SvalPanelModel;
  const { TAB, GROUP, SPLIT, WORKSPACE } = SvalTree;
  const node = (kind, parent, extra = {}) => ({
    kind,
    placement: { parent },
    ...extra,
  });
  const marked = { lifecycle: { never_archive: true } };
  const nodes = {
    ws: node(WORKSPACE, null),
    loose: node(TAB, "ws", marked),
    group: node(GROUP, "ws"),
    grouped: node(TAB, "group"),
    deeper: node(GROUP, "group"),
    deep: node(TAB, "deeper", marked),
    split: node(SPLIT, "group"),
    left: node(TAB, "split"),
    right: node(TAB, "split", marked),
  };

  Assert.deepEqual(archiveTabs(nodes, "grouped", null), ["grouped"]);
  Assert.deepEqual(
    archiveTabs(nodes, "loose", ["loose", "deep", "left"]),
    ["loose", "deep", "left"],
    "a selection of tabs at any depth"
  );
  Assert.equal(
    archiveTabs(nodes, "loose", ["loose", "group"]),
    null,
    "a selection holding a group offers neither"
  );
  Assert.equal(archiveTabs(nodes, "group", null), null, "nor does a group");

  Assert.equal(archiveTakes(nodes, ["loose"]), "tab");
  Assert.equal(archiveTakes(nodes, ["deep"]), "tab", "a tab in a group");
  Assert.equal(archiveTakes(nodes, ["right"]), "split", "a pane, its split");
  Assert.equal(
    archiveTakes(nodes, ["left", "right"]),
    "split",
    "both panes of one split are one split"
  );
  Assert.equal(archiveTakes(nodes, ["loose", "grouped"]), "tabs");
  Assert.equal(
    archiveTakes(nodes, ["loose", "left"]),
    "tabs",
    "a tab and a split are more than one"
  );

  Assert.ok(neverArchived(nodes, ["loose"]), "a marked tab is checked");
  Assert.ok(!neverArchived(nodes, ["grouped"]), "an unmarked one is clear");
  Assert.ok(
    neverArchived(nodes, ["loose", "deep", "right"]),
    "a selection all marked is checked"
  );
  Assert.ok(
    !neverArchived(nodes, ["loose", "grouped"]),
    "a mixed selection is clear, so choosing it marks them all"
  );
});

/**
 * A group kept as a folder of pins or favorites keeps its shape: its groups
 * become folders and its tabs favorites, in the order the panel draws them.
 * A split's tabs stand in its place, a tab's own name wins over its page's,
 * a group with no name takes the untitled name, and a tab with no page to
 * keep, or with another device's file, is left out.
 */
add_task(function a_group_becomes_a_folder_of_its_contents() {
  const { favoritesTreeOf } = SvalPanelModel;
  const { TAB, GROUP, SPLIT, WORKSPACE } = SvalTree;
  const node = (kind, parent, order, extra = {}) => ({
    kind,
    placement: { parent, order },
    ...extra,
  });
  const tab = (parent, order, url, name, label, local) =>
    node(TAB, parent, order, {
      content: { url, name, local },
      ...(label ? { appearance: { label } } : {}),
    });
  const nodes = {
    ws: node(WORKSPACE, null, "a"),
    group: node(GROUP, "ws", "a", { content: { name: "Research" } }),
    first: tab("group", "a", "https://a.example/", "A page"),
    named: tab("group", "b", "https://b.example/", "B page", "My B"),
    home: tab("group", "c", "about:home", "Home"),
    inner: node(GROUP, "group", "d", { content: {} }),
    deep: tab("inner", "a", "file:///notes.txt", "Notes", null, true),
    elsewhere: tab("inner", "c", "file:///theirs.txt", "Theirs"),
    empty: node(GROUP, "inner", "b", { content: { name: "Empty" } }),
    split: node(SPLIT, "group", "e"),
    left: tab("split", "a", "https://l.example/", "Left"),
    right: tab("split", "b", "https://r.example/", "Right"),
    outside: tab("ws", "b", "https://o.example/", "Outside"),
  };

  Assert.deepEqual(favoritesTreeOf(nodes, "group", "Untitled group"), {
    title: "Research",
    children: [
      { title: "A page", url: "https://a.example/" },
      { title: "My B", url: "https://b.example/" },
      {
        title: "Untitled group",
        children: [
          { title: "Notes", url: "file:///notes.txt", local: true },
          { title: "Empty", children: [] },
        ],
      },
      { title: "Left", url: "https://l.example/" },
      { title: "Right", url: "https://r.example/" },
    ],
  });
});
