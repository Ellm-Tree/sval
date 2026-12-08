/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * An extension's tab groups are Sval's groups (extension compatibility spec
 * §9): `tabs.group` makes a group in the panel, `tabGroups` reads and edits
 * the groups of the Workspace a window shows, and its events report a
 * change from any source, a synced edit included.
 */

const SvalTree = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);
const { GROUP_COLORS_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionGroupColors.sys.mjs"
);

/**
 * @param {object} tab
 * @returns {number} The id an extension knows `tab` by.
 */
function extensionIdOf(tab) {
  return ExtensionParent.apiManager.global.tabTracker.getId(tab);
}

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Loads an extension that calls the API the test names, and keeps every
 * group event and every `groupId` change it hears for the test to take.
 *
 * @returns {Promise<object>}
 */
async function loadExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: "groups@sval.invalid" } },
      permissions: ["tabs", "tabGroups"],
    },
    background() {
      // What the extension heard since the test last took it, and the
      // test's wait for more, `[name, count]` pairs.
      const events = [];
      let waiting = null;
      const check = () => {
        if (
          waiting?.needs.every(
            ([name, count]) =>
              events.filter(each => each.name === name).length >= count
          )
        ) {
          waiting.resolve(events.splice(0));
          waiting = null;
        }
      };
      const record = event => {
        events.push(event);
        check();
      };
      for (const name of ["onCreated", "onUpdated", "onMoved", "onRemoved"]) {
        browser.tabGroups[name].addListener((group, info) =>
          record({ name, group, info: info ?? null })
        );
      }
      browser.tabs.onUpdated.addListener(
        (tabId, changeInfo) =>
          record({ name: "tab", tabId, groupId: changeInfo.groupId }),
        { properties: ["groupId"] }
      );
      browser.test.onMessage.addListener(async (path, args) => {
        try {
          if (path === "until") {
            const value = await new Promise(resolve => {
              waiting = { needs: args[0], resolve };
              check();
            });
            browser.test.sendMessage("result", { value });
            return;
          }
          const [space, name] = path.split(".");
          const value = await browser[space][name](...args);
          browser.test.sendMessage("result", { value: value ?? null });
        } catch (err) {
          browser.test.sendMessage("result", { error: err.message });
        }
      });
      browser.test.sendMessage("ready");
    },
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  await within(extension.awaitMessage("ready"), 10_000, "its listeners");
  atTaskEnd(() => within(extension.unload(), 10_000, "the extension's unload"));
  return extension;
}

/**
 * @param {object} extension
 * @param {string} path An API function, as "tabs.group".
 * @param {...*} args
 * @returns {Promise<*>} What it answered; a rejection fails the test.
 */
async function call(extension, path, ...args) {
  extension.sendMessage(path, args);
  const answer = await within(
    extension.awaitMessage("result"),
    10_000,
    `${path} answering`
  );
  Assert.ok(!("error" in answer), `${path} succeeds: ${answer.error}`);
  return answer.value;
}

/**
 * @param {object} extension
 * @param {string} path
 * @param {...*} args
 * @returns {Promise<string>} The error it rejected with.
 */
async function refused(extension, path, ...args) {
  extension.sendMessage(path, args);
  const answer = await within(
    extension.awaitMessage("result"),
    10_000,
    `${path} answering`
  );
  Assert.ok("error" in answer, `${path} is refused`);
  return answer.error;
}

/**
 * Takes the events the extension heard, once it has heard at least `needs`.
 *
 * @param {object} extension
 * @param {object} needs How many of each event, by name ("tab" for a
 *   `groupId` change).
 * @returns {Promise<object[]>} Every event since the last take, in order.
 */
function eventsUntil(extension, needs) {
  return call(extension, "until", Object.entries(needs));
}

/**
 * Opens a tab on `PAGE2?<name>` in the window's Workspace and waits for its
 * node.
 *
 * @param {object} extension
 * @param {string} name
 * @returns {Promise<{tab: object, node: string, id: number}>}
 */
async function openTab(extension, name) {
  const url = `${PAGE2}?${name}`;
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    `tab ${name} opening`
  );
  await within(SvalPanel.observer.settled(), 10_000, "the tab filed");
  return {
    tab,
    node: SvalPanel.observer.nodeIdFor(tab),
    id: extensionIdOf(tab),
  };
}

/** @returns {object} The tree's nodes, read now. */
async function nodes() {
  return (await SvalPanel.engine.tree()).nodes ?? {};
}

/**
 * Removes group `id`, keeping what it holds, when the task ends.
 *
 * @param {string} id
 */
function removeAtTaskEnd(id) {
  atTaskEnd(async () => {
    if (id && id in (await nodes())) {
      await SvalPanel.engine.mutate({ kind: "remove", id, now: Date.now() });
      await SvalPanel.refresh();
    }
  });
}

/**
 * @param {object} tree
 * @param {string} id
 * @returns {string[]} The children of `id`, in order.
 */
function childrenOf(tree, id) {
  return SvalTree.childrenByParent(tree).get(id) ?? [];
}

/**
 * The group node a `tabs.group` answer names: the group the first tab is in.
 *
 * @param {object} tree
 * @param {string} tabNode
 * @returns {string}
 */
function groupNodeOf(tree, tabNode) {
  return tree[tabNode].placement.parent;
}

add_task(async function an_extension_groups_and_ungroups_tabs_in_the_panel() {
  const extension = await loadExtension();
  const a = await openTab(extension, "a");
  const b = await openTab(extension, "b");
  const c = await openTab(extension, "c");
  const parent = (await nodes())[a.node].placement.parent;
  const place = childrenOf(await nodes(), parent).indexOf(a.node);

  const groupId = await call(extension, "tabs.group", { tabIds: [a.id, b.id] });
  let tree = await nodes();
  const group = groupNodeOf(tree, a.node);
  removeAtTaskEnd(group);
  Assert.equal(tree[group].kind, "group", "a real group holds the tabs");
  Assert.equal(tree[group].content?.name ?? "", "", "with no name of its own");
  Assert.deepEqual(childrenOf(tree, group), [a.node, b.node], "both, in order");
  Assert.equal(
    childrenOf(tree, parent).indexOf(group),
    place,
    "in the first tab's place"
  );
  const row = SvalPanel._rowElementFor(group);
  Assert.ok(row, "the panel draws the group");
  Assert.equal(row.getAttribute("aria-expanded"), "true", "open");

  const events = await eventsUntil(extension, { onCreated: 1, tab: 2 });
  const created = events.find(each => each.name === "onCreated");
  Assert.equal(created?.group.id, groupId, "onCreated names the group");
  Assert.deepEqual(
    events
      .filter(each => each.name === "tab")
      .map(each => [each.tabId, each.groupId]),
    [
      [a.id, groupId],
      [b.id, groupId],
    ],
    "tabs.onUpdated reports each tab's groupId"
  );

  Assert.deepEqual(
    await call(extension, "tabGroups.get", groupId),
    {
      collapsed: false,
      color: "grey",
      id: groupId,
      title: "",
      windowId: await call(extension, "windows.getCurrent").then(w => w.id),
    },
    "tabGroups.get reports it"
  );
  const members = await call(extension, "tabs.query", { groupId });
  Assert.deepEqual(
    members.map(each => each.id).sort(),
    [a.id, b.id].sort(),
    "tabs.query finds its tabs by groupId"
  );

  Assert.equal(
    await call(extension, "tabs.group", { tabIds: [c.id], groupId }),
    groupId,
    "adding a tab answers the group"
  );
  tree = await nodes();
  Assert.deepEqual(
    childrenOf(tree, group),
    [a.node, b.node, c.node],
    "the tab joins the group at its end"
  );

  await call(extension, "tabs.ungroup", [b.id]);
  tree = await nodes();
  Assert.deepEqual(childrenOf(tree, group), [a.node, c.node], "b leaves");
  const siblings = childrenOf(tree, parent);
  Assert.equal(
    siblings[siblings.indexOf(group) + 1],
    b.node,
    "to just after the group"
  );
  Assert.equal(
    (await call(extension, "tabs.get", b.id)).groupId,
    -1,
    "and is in no group"
  );

  // Firefox deletes a group the moment it holds no tab, and so does an
  // extension's move that leaves one empty.
  const otherId = await call(extension, "tabs.group", { tabIds: [b.id] });
  const other = groupNodeOf(await nodes(), b.node);
  removeAtTaskEnd(other);
  await call(extension, "tabs.group", { tabIds: [b.id], groupId });
  tree = await nodes();
  Assert.ok(!(other in tree), "the group a tab leaves empty is deleted");
  Assert.equal(tree[b.node].placement.parent, group, "the tab joins");
  let removed = await eventsUntil(extension, { onRemoved: 1 });
  Assert.deepEqual(
    removed
      .filter(each => each.name === "onRemoved")
      .map(each => each.group.id),
    [otherId],
    "onRemoved names the emptied group"
  );

  await call(extension, "tabs.ungroup", [a.id, b.id, c.id]);
  tree = await nodes();
  Assert.ok(!(group in tree), "ungrouping every tab deletes the group");
  Assert.deepEqual(
    [a.node, b.node, c.node].map(id => tree[id].placement.parent),
    [parent, parent, parent],
    "and its tabs stay in its place"
  );
  Assert.ok(
    !SvalPanel._rowElementFor(group),
    "the panel no longer draws the group"
  );
  removed = await eventsUntil(extension, { onRemoved: 1 });
  Assert.deepEqual(
    removed
      .filter(each => each.name === "onRemoved")
      .map(each => each.group.id),
    [groupId],
    "onRemoved names it"
  );
});

add_task(async function grouping_a_grouped_tab_keeps_the_groups_flat() {
  const extension = await loadExtension();
  const a = await openTab(extension, "flat-a");
  const parent = (await nodes())[a.node].placement.parent;

  // As an extension that files each tab by its site does when the tab
  // moves from one site to the next: each time, a new group of the tab.
  const made = [];
  for (const title of ["System", "Duckduckgo", "Wikipedia"]) {
    const groupId = await call(extension, "tabs.group", { tabIds: [a.id] });
    await call(extension, "tabGroups.update", groupId, { title });
    const tree = await nodes();
    const group = groupNodeOf(tree, a.node);
    removeAtTaskEnd(group);
    made.push({ groupId, group });
    Assert.equal(
      tree[group].placement.parent,
      parent,
      `${title} stands beside the tab's old group, inside none`
    );
    Assert.deepEqual(childrenOf(tree, group), [a.node], `${title} holds it`);
  }
  const tree = await nodes();
  Assert.deepEqual(
    made.slice(0, -1).filter(({ group }) => group in tree),
    [],
    "each old group, left empty, is deleted"
  );
  Assert.deepEqual(
    SvalTree.descendantIds(tree, parent).filter(
      id => tree[id].kind === "group" && tree[id].placement.parent !== parent
    ),
    [],
    "no group is inside another"
  );
  const events = await eventsUntil(extension, { onRemoved: 2 });
  Assert.deepEqual(
    events
      .filter(each => each.name === "onRemoved")
      .map(each => each.group.title),
    ["System", "Duckduckgo"],
    "onRemoved reports each old group"
  );
});

add_task(async function an_extension_edits_and_moves_a_group() {
  const extension = await loadExtension();
  const a = await openTab(extension, "edit-a");
  const b = await openTab(extension, "edit-b");
  const groupId = await call(extension, "tabs.group", { tabIds: [a.id] });
  const group = groupNodeOf(await nodes(), a.node);
  removeAtTaskEnd(group);

  const updated = await call(extension, "tabGroups.update", groupId, {
    title: "Reading",
    color: "blue",
    collapsed: true,
  });
  Assert.deepEqual(
    [updated.title, updated.color, updated.collapsed],
    ["Reading", "blue", true],
    "the update answers the group as it stands"
  );
  let tree = await nodes();
  Assert.equal(tree[group].content.name, "Reading", "renamed in the tree");
  // An extension's colour is drawn over the group's own on this device, and
  // never written into the tree (`SvalExtensionGroupColors`).
  const drawn = () => SvalPanel.extensionGroupColors().get(group)?.color;
  atTaskEnd(() => Services.prefs.clearUserPref(GROUP_COLORS_PREF));
  Assert.equal(drawn(), "blue", "recoloured on this device");
  Assert.equal(
    tree[group].appearance?.color ?? null,
    null,
    "and not in the tree"
  );
  Services.prefs.clearUserPref(GROUP_COLORS_PREF);

  await SvalPanel.engine.mutate({
    kind: "setAppearance",
    id: group,
    color: { h: 30, c: 0.15 },
    emoji: null,
    now: Date.now(),
  });
  await SvalPanel.refresh();
  const custom = await call(extension, "tabGroups.get", groupId);
  Assert.equal(custom.color, "red", "a custom colour reports the closest");
  await call(extension, "tabGroups.update", groupId, { color: custom.color });
  Assert.equal(
    drawn(),
    undefined,
    "naming back the colour it reports keeps the custom one"
  );
  await call(extension, "tabGroups.update", groupId, { color: "grey" });
  tree = await nodes();
  Assert.equal(drawn(), "gray", "grey is Sval's gray");
  Assert.equal(
    SvalPanel._rowElementFor(group).getAttribute("aria-expanded"),
    "false",
    "folded in the panel"
  );
  Assert.ok(SvalPanel.settings.isCollapsed(group), "on this device");

  const parent = tree[group].placement.parent;
  Assert.notEqual(
    childrenOf(tree, parent).at(-1),
    group,
    "the group starts ahead of the tab after it"
  );
  await call(extension, "tabGroups.move", groupId, { index: -1 });
  tree = await nodes();
  Assert.equal(childrenOf(tree, parent).at(-1), group, "moved last");
  Assert.less(
    childrenOf(tree, parent).indexOf(b.node),
    childrenOf(tree, parent).indexOf(group),
    "after the tab"
  );

  const events = await eventsUntil(extension, { onMoved: 1 });
  Assert.ok(
    events.some(
      each => each.name === "onUpdated" && each.group.title === "Reading"
    ),
    "onUpdated reports the name"
  );
  Assert.ok(
    events.some(each => each.name === "onUpdated" && each.group.collapsed),
    "and the fold"
  );
  Assert.equal(
    events.find(each => each.name === "onMoved").group.id,
    groupId,
    "onMoved names the group"
  );

  const otherWindow = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  await within(otherWindow.SvalPanel.started, 10_000, "its panel's startup");
  const other = (await call(extension, "windows.getAll")).find(
    each => each.id !== updated.windowId
  );
  Assert.ok(
    await refused(extension, "tabGroups.move", groupId, {
      index: 0,
      windowId: other.id,
    }),
    "a group stays in its window's Workspace"
  );
});

add_task(async function a_change_from_outside_reaches_the_extension() {
  const extension = await loadExtension();
  const a = await openTab(extension, "outside-a");
  const tree = await nodes();
  const parent = tree[a.node].placement.parent;
  const outer = crypto.randomUUID();
  const inner = crypto.randomUUID();
  removeAtTaskEnd(outer);
  // As a pass merging another device's edit writes it: straight to the
  // tree, then the window redraws.
  await SvalPanel.engine.mutate({
    kind: "batch",
    ops: [
      { kind: "addGroup", parent, name: "Outer", id: outer },
      { kind: "addGroup", parent: outer, name: "Inner", id: inner },
      { kind: "setAppearance", id: inner, color: "black", emoji: null },
      {
        kind: "moveNode",
        id: a.node,
        newParent: inner,
        before: null,
        after: null,
      },
    ],
    now: Date.now(),
  });
  await SvalPanel.refresh();
  let events = await eventsUntil(extension, { onCreated: 2, tab: 1 });
  const made = events.filter(each => each.name === "onCreated");
  Assert.deepEqual(
    made.map(each => each.group.title),
    ["Outer", "Inner"],
    "both groups, nested ones too, in the panel's order"
  );
  const innerGroup = made[1].group;
  Assert.equal(innerGroup.color, "grey", "black reports the closest colour");
  Assert.equal(
    events.find(each => each.name === "tab").groupId,
    innerGroup.id,
    "the tab's group is the innermost"
  );
  const listed = await call(extension, "tabGroups.query", {});
  Assert.ok(
    made.every(each => listed.some(group => group.id === each.group.id)),
    "tabGroups.query lists both"
  );

  await SvalPanel.engine.mutate({
    kind: "rename",
    id: inner,
    name: "Renamed",
    now: Date.now(),
  });
  await SvalPanel.refresh();
  events = await eventsUntil(extension, { onUpdated: 1 });
  Assert.equal(
    events.find(each => each.name === "onUpdated").group.title,
    "Renamed",
    "a rename from outside is reported"
  );

  await SvalPanel.engine.mutate({ kind: "remove", id: outer, now: Date.now() });
  await SvalPanel.refresh();
  events = await eventsUntil(extension, { onRemoved: 2 });
  Assert.deepEqual(
    events
      .filter(each => each.name === "onRemoved")
      .map(each => [each.group.title, each.info.isWindowClosing])
      .sort(),
    [
      ["Outer", false],
      ["Renamed", false],
    ],
    "a group deleted with its contents is reported, the one inside too"
  );
});

add_task(async function only_the_shown_workspaces_groups_are_seen() {
  const extension = await loadExtension();
  const workspace = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Elsewhere",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(workspace));
  const group = crypto.randomUUID();
  await SvalPanel.engine.mutate({
    kind: "batch",
    ops: [
      { kind: "addGroup", parent: workspace, name: "Hidden", id: group },
      {
        kind: "addTab",
        parent: group,
        name: "Kept",
        url: `${PAGE2}?kept`,
        id: crypto.randomUUID(),
      },
    ],
    now: Date.now(),
  });
  await SvalPanel.refresh();
  let listed = await call(extension, "tabGroups.query", { title: "Hidden" });
  Assert.deepEqual(listed, [], "a Workspace no window shows shows no group");

  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  await within(
    SvalWindowWorkspace.of(win).switchTo(workspace),
    10_000,
    "the switch"
  );
  await within(win.SvalPanel.observer.settled(), 10_000, "its tabs filed");
  const events = await eventsUntil(extension, { onCreated: 1 });
  const shown = events.find(each => each.name === "onCreated").group;
  Assert.equal(shown.title, "Hidden", "showing it reports its group");
  listed = await call(extension, "tabGroups.query", { title: "Hidden" });
  Assert.equal(listed.length, 1, "and lists it");
  Assert.equal(listed[0].windowId, shown.windowId, "in the window showing it");
  const current = await call(extension, "tabGroups.query", {
    windowId: (await call(extension, "windows.getAll")).find(
      each => each.id !== shown.windowId
    ).id,
  });
  Assert.ok(
    current.every(each => each.title !== "Hidden"),
    "the first window lists only its own Workspace's"
  );

  const kept = win.gBrowser.tabs.find(
    tab => win.SvalPanel.observer.nodeIdFor(tab) !== null
  );
  Assert.ok(kept, "the Workspace's tab is open in its window");
  const tabId = extensionIdOf(kept);
  Assert.equal(
    (await call(extension, "tabs.get", tabId)).groupId,
    shown.id,
    "its tab is in the group"
  );
  Assert.ok(
    await refused(extension, "tabs.group", {
      tabIds: [tabId],
      createProperties: {
        windowId: (await call(extension, "windows.getAll")).find(
          each => each.id !== shown.windowId
        ).id,
      },
    }),
    "a tab is grouped only in its own window"
  );

  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  const closing = await eventsUntil(extension, { onRemoved: 1 });
  Assert.ok(
    closing.find(each => each.name === "onRemoved").info.isWindowClosing,
    "its groups go with the window"
  );
});
