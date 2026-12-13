/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// Archiving idle tabs (idle-tab archive spec, archive controls spec): two
// devices on one folder, each with its own archive over its own engine,
// swept as a pass ends. The global choice and Also archive tabs in groups
// and splits are the prefs Settings writes. No window is open, so no tab is
// on screen. For every way a tab leaves, a task shows it leaving when it
// should and one shows what keeps it.

const { makeTempDir, tempPath } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { AUTO_ARCHIVE_PREF, GROUPS_AND_SPLITS_PREF, SYNC_RULES, SvalArchive } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
  );
const { SvalSettingsRegistry } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSettingsRegistry.sys.mjs"
);
const { SvalLocalSettings } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs"
);
const { childrenByParent } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);

do_get_profile();

const TREE = "workspace-under-test";
const DAY_MS = 24 * 60 * 60 * 1000;
const LONG_AGO = Date.now() - 8 * DAY_MS;

/** Devices on one folder, each with its archive. */
function devices() {
  const root = makeTempDir("sval-archive");
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  const made = [];
  registerCleanupFunction(async () => {
    for (const device of made) {
      device.archive.stop();
      await device.engine.terminate();
    }
    SvalLocalSettings.forgetCachedValues();
  });
  return async ({ exempt = async () => [] } = {}) => {
    const engine = new SvalEngine({
      root: await root,
      keyBytes,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    await engine.sync(TREE, Date.now());
    const settings = await SvalLocalSettings.open(
      tempPath("sval-archive-settings", ".json")
    );
    const archive = new SvalArchive({
      engine,
      settings,
      exempt,
      requestPass: () => {},
    });
    await archive.start();
    const device = {
      engine,
      archive,
      settings,
      // A pass, and the sweep it may start.
      pass: async () => {
        await engine.sync(TREE, Date.now());
        await within(archive.whenIdle(), 10_000, "archive going idle");
      },
      nodes: async () => (await engine.tree()).nodes ?? {},
      add: (op, now = Date.now()) =>
        engine.mutate({ ...op, id: op.id ?? crypto.randomUUID(), now }),
    };
    made.push(device);
    return device;
  };
}

/** Turns archiving on as Settings' checkbox does, for this task. */
function archiveAfterSevenDays() {
  Services.prefs.setStringPref(AUTO_ARCHIVE_PREF, "7d");
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref(AUTO_ARCHIVE_PREF)
  );
}

/**
 * Turns on Also archive tabs in groups and splits as Settings' checkbox
 * does, for this task.
 */
function archiveGroupsAndSplits() {
  Services.prefs.setBoolPref(GROUPS_AND_SPLITS_PREF, true);
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref(GROUPS_AND_SPLITS_PREF)
  );
}

/** The id an entry with no workspace names: a Peek's. */
const NIL_ID = "00000000-0000-0000-0000-000000000000";

/**
 * A split of two tabs under `parent`, written in one batch at `now`.
 *
 * @param {object} device As `devices` makes it.
 * @param {string} parent A workspace or group.
 * @param {number} now
 * @returns {Promise<{split: string, panes: string[]}>}
 */
async function addSplit(device, parent, now) {
  const split = crypto.randomUUID();
  const panes = [crypto.randomUUID(), crypto.randomUUID()];
  await device.engine.mutate({
    kind: "batch",
    now,
    ops: [
      { kind: "addSplit", parent, id: split },
      ...panes.map((id, i) => ({
        kind: "addTab",
        parent: split,
        id,
        name: `Pane ${i}`,
        url: `https://pane${i}.example/`,
      })),
    ],
  });
  return { split, panes };
}

/**
 * The children of `parent`, in sibling order.
 *
 * @param {object} nodes The tree's nodes, by id.
 * @param {string} parent A node id.
 * @returns {string[]}
 */
function childrenOf(nodes, parent) {
  return childrenByParent(nodes).get(parent) ?? [];
}

add_task(async function an_idle_tab_is_archived_and_listed_on_every_device() {
  archiveAfterSevenDays();
  const device = devices();
  const laptop = await device();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const idle = await laptop.add(
    {
      kind: "addTab",
      parent: home,
      name: "Idle page",
      url: "https://idle.example/",
    },
    LONG_AGO
  );
  const fresh = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Fresh page",
    url: "https://fresh.example/",
  });
  // The first sweep runs after this session's first pass.
  await laptop.pass();

  const nodes = await laptop.nodes();
  Assert.ok(!(idle in nodes), "the tab nobody used for 8 days left the tree");
  Assert.ok(fresh in nodes, "a tab opened today stays");
  const [entry, ...others] = await laptop.archive.entries();
  Assert.equal(others.length, 0, "one tab archived");
  Assert.equal(entry.url, "https://idle.example/");
  Assert.equal(entry.title, "Idle page");
  Assert.equal(entry.workspaceName, "Home", "named by its workspace");
  Assert.ok(!entry.restored);

  // The pass the sweep asks for publishes the tree's removal.
  await laptop.pass();
  // The desktop keeps the tab itself, so what it learns comes from the
  // laptop.
  const desktop = await device({ exempt: async () => [idle] });
  await desktop.pass();
  Assert.ok(
    !(idle in (await desktop.nodes())),
    "the other device's tree lost it too"
  );
  Assert.deepEqual(
    (await desktop.archive.entries()).map(each => [
      each.id,
      each.workspaceName,
    ]),
    [[entry.id, "Home"]],
    "and its Archive lists it"
  );
});

add_task(async function a_tab_looked_at_while_a_sweep_checks_the_tabs_stays() {
  archiveAfterSevenDays();
  let laptop;
  let idle;
  // The user selects the tab while the sweep is still asking each open tab
  // whether it is in use, after the sweep has passed this one.
  laptop = await devices()({
    exempt: async () => {
      if (idle) {
        laptop.settings.setLastActive(idle, Date.now());
      }
      return [];
    },
  });
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  idle = await laptop.add(
    {
      kind: "addTab",
      parent: home,
      name: "Idle page",
      url: "https://idle.example/",
    },
    LONG_AGO
  );
  await laptop.pass();

  Assert.ok(
    idle in (await laptop.nodes()),
    "the tab the user had just selected stays in the tree"
  );
  Assert.deepEqual(await laptop.archive.entries(), [], "and nothing archived");
});

add_task(async function a_groups_tab_and_an_agents_tab_are_never_archived() {
  archiveAfterSevenDays();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const group = await laptop.add(
    { kind: "addGroup", parent: home, name: "Kept" },
    LONG_AGO
  );
  const grouped = await laptop.add(
    {
      kind: "addTab",
      parent: group,
      name: "In a group",
      url: "https://g.example/",
    },
    LONG_AGO
  );
  const agents = await laptop.add(
    { kind: "addAgentWorkspace", name: "Agent", agentLabel: "Helper" },
    LONG_AGO
  );
  const agentTab = await laptop.add(
    {
      kind: "addTab",
      parent: agents,
      name: "Agent's",
      url: "https://a.example/",
    },
    LONG_AGO
  );
  await laptop.pass();

  const nodes = await laptop.nodes();
  Assert.ok(grouped in nodes, "a tab in a group stays");
  Assert.ok(agentTab in nodes, "an agent's tab stays");
  Assert.deepEqual(await laptop.archive.entries(), [], "nothing was archived");
});

add_task(async function a_restored_tab_goes_back_between_its_neighbours() {
  archiveAfterSevenDays();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const tab = (name, now) =>
    laptop.add(
      {
        kind: "addTab",
        parent: home,
        name,
        url: `https://${name.toLowerCase()}.example/`,
      },
      now
    );
  const first = await tab("First");
  await tab("Middle", LONG_AGO);
  const last = await tab("Last");
  // Ordered as made: the idle one sits between the other two.
  await laptop.pass();
  Assert.deepEqual(childrenOf(await laptop.nodes(), home), [first, last]);

  const [entry] = await laptop.archive.entries();
  const restored = await laptop.archive.restore(entry.id, home);
  const nodes = await laptop.nodes();
  Assert.deepEqual(
    childrenOf(nodes, home),
    [first, restored.tabs[0], last],
    "the restored tab is back between its neighbours"
  );
  Assert.equal(nodes[restored.tabs[0]].content.url, "https://middle.example/");
  Assert.ok(
    (await laptop.archive.entries())[0].restored,
    "and its entry says it was restored"
  );
});

add_task(async function an_idle_split_stays_while_groups_and_splits_are_off() {
  archiveAfterSevenDays();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const loose = await laptop.add(
    { kind: "addTab", parent: home, name: "Loose", url: "https://l.example/" },
    LONG_AGO
  );
  const { split, panes } = await addSplit(laptop, home, LONG_AGO);
  await laptop.pass();

  const nodes = await laptop.nodes();
  Assert.ok(!(loose in nodes), "the idle loose tab beside it left");
  Assert.deepEqual(
    [split, ...panes].filter(id => id in nodes),
    [split, ...panes],
    "the idle split and both its panes stay"
  );
  Assert.deepEqual(
    (await laptop.archive.entries()).map(entry => entry.title),
    ["Loose"],
    "and only the loose tab is in the Archive"
  );
});

add_task(async function a_split_is_archived_whole_and_restored_as_a_split() {
  archiveAfterSevenDays();
  archiveGroupsAndSplits();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const kept = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Kept",
    url: "https://kept.example/",
  });
  const split = crypto.randomUUID();
  const panes = [crypto.randomUUID(), crypto.randomUUID()];
  await laptop.engine.mutate({
    kind: "batch",
    now: LONG_AGO,
    ops: [
      // With no neighbour named, each goes last.
      { kind: "addSplit", parent: home, id: split },
      ...panes.map((id, i) => ({
        kind: "addTab",
        parent: split,
        id,
        name: `Pane ${i}`,
        url: `https://pane${i}.example/`,
      })),
    ],
  });
  await laptop.pass();

  let nodes = await laptop.nodes();
  Assert.deepEqual(
    [split, ...panes].filter(id => id in nodes),
    [],
    "the split and both its panes left the tree together"
  );
  Assert.deepEqual(childrenOf(nodes, home), [kept], "the tab beside it stays");
  const entries = await laptop.archive.entries();
  Assert.deepEqual(
    entries.map(entry => entry.pane).sort(),
    [0, 1],
    "each pane has its entry"
  );

  const restored = await laptop.archive.restore(entries[0].id, home);
  nodes = await laptop.nodes();
  Assert.equal(nodes[restored.split]?.kind, "split", "a split came back");
  Assert.deepEqual(
    childrenOf(nodes, restored.split).map(id => nodes[id].content.url),
    ["https://pane0.example/", "https://pane1.example/"],
    "with both panes, in their order"
  );
  Assert.deepEqual(
    (await laptop.archive.entries()).map(entry => entry.restored),
    [true, true],
    "and both entries are marked restored"
  );
});

add_task(async function archive_now_takes_a_tab_in_use_and_lists_it() {
  // Archiving idle tabs is off, as it is by default, and the tab is in use.
  const device = devices();
  const laptop = await device({ exempt: async () => [tab] });
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const tab = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Reading",
    url: "https://reading.example/",
  });
  const swept = await laptop.archive.archiveNow([tab]);

  Assert.deepEqual(swept.tabs, [tab]);
  Assert.ok(!(tab in (await laptop.nodes())), "the tab left the tree");
  const [entry, ...others] = await laptop.archive.entries();
  Assert.equal(others.length, 0);
  Assert.equal(entry.url, "https://reading.example/");
  Assert.equal(entry.workspaceName, "Home");
});

add_task(
  async function archive_now_takes_a_grouped_tab_and_restores_it_there() {
    const laptop = await devices()();
    const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
    const group = await laptop.add({
      kind: "addGroup",
      parent: home,
      name: "Trip",
    });
    const inner = await laptop.add({
      kind: "addGroup",
      parent: group,
      name: "Hotels",
    });
    const tab = (parent, name) =>
      laptop.add({
        kind: "addTab",
        parent,
        name,
        url: `https://${name.toLowerCase()}.example/`,
      });
    const before = await tab(inner, "Before");
    const flights = await tab(inner, "Flights");
    const after = await tab(inner, "After");
    const swept = await laptop.archive.archiveNow([flights]);
    Assert.deepEqual(swept.tabs, [flights], "a tab in a nested group goes");
    Assert.deepEqual(
      childrenOf(await laptop.nodes(), inner),
      [before, after],
      "and leaves its group"
    );
    const [entry] = await laptop.archive.entries();
    Assert.equal(entry.group, inner, "its entry names the group it was in");

    const restored = await laptop.archive.restore(entry.id, home);
    Assert.deepEqual(
      childrenOf(await laptop.nodes(), inner),
      [before, restored.tabs[0], after],
      "a restore puts it back in the group, between its neighbours"
    );

    // With the group gone, the next restore goes to the workspace's end.
    await laptop.archive.archiveNow([restored.tabs[0]]);
    await laptop.engine.mutate({ kind: "remove", id: group, now: Date.now() });
    const [again] = (await laptop.archive.entries()).filter(e => !e.restored);
    const back = await laptop.archive.restore(again.id, home);
    Assert.deepEqual(
      childrenOf(await laptop.nodes(), home),
      [back.tabs[0]],
      "with its group deleted it lands at the workspace's top level"
    );
  }
);

add_task(async function archive_now_takes_several_tabs_and_splits_at_once() {
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const group = await laptop.add({ kind: "addGroup", parent: home, name: "G" });
  const loose = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Loose",
    url: "https://loose.example/",
  });
  const grouped = await laptop.add({
    kind: "addTab",
    parent: group,
    name: "Grouped",
    url: "https://grouped.example/",
  });
  const { split, panes } = await addSplit(laptop, group, Date.now());
  const kept = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Kept",
    url: "https://kept.example/",
  });

  // Both panes of one split, named one after the other, archive it once.
  const swept = await laptop.archive.archiveNow([
    loose,
    grouped,
    panes[1],
    panes[0],
  ]);
  Assert.equal(swept.tabs.length, 4, "every tab named, each pane once");
  const nodes = await laptop.nodes();
  Assert.deepEqual(
    [loose, grouped, split, ...panes].filter(id => id in nodes),
    [],
    "they all left the tree, the split with its panes"
  );
  Assert.ok(kept in nodes, "a tab nobody named stays");
  Assert.ok(group in nodes, "and the emptied group stays");
  Assert.deepEqual(
    (await laptop.archive.entries()).map(e => e.title).sort(),
    ["Grouped", "Loose", "Pane 0", "Pane 1"],
    "each has its entry"
  );
});

add_task(async function archive_now_with_one_pane_takes_its_whole_split() {
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const { split, panes } = await addSplit(laptop, home, Date.now());
  const swept = await laptop.archive.archiveNow([panes[0]]);
  Assert.deepEqual(swept.tabs.sort(), [...panes].sort(), "both panes go");
  Assert.ok(!(split in (await laptop.nodes())), "with the split");
});

add_task(
  async function archive_now_refuses_an_agents_tab_and_changes_nothing() {
    const laptop = await devices()();
    const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
    const mine = await laptop.add({
      kind: "addTab",
      parent: home,
      name: "Mine",
      url: "https://mine.example/",
    });
    const agents = await laptop.add({
      kind: "addAgentWorkspace",
      name: "Agent",
      agentLabel: "Helper",
    });
    const agentTab = await laptop.add({
      kind: "addTab",
      parent: agents,
      name: "Agent's",
      url: "https://a.example/",
    });
    await Assert.rejects(
      laptop.archive.archiveNow([mine, agentTab]),
      /an agent's workspace is never archived/,
      "a list naming an agent's tab is refused"
    );
    await Assert.rejects(
      laptop.archive.archiveNow([home]),
      /not a tab/,
      "and so is one naming a workspace"
    );
    const nodes = await laptop.nodes();
    Assert.ok(mine in nodes && agentTab in nodes, "both tabs stay");
    Assert.deepEqual(
      await laptop.archive.entries(),
      [],
      "nothing was archived"
    );
  }
);

add_task(async function imported_tabs_are_listed_restored_and_synced() {
  const device = devices();
  const laptop = await device();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const closedAt = Date.now() - 2 * DAY_MS;
  const ids = await laptop.archive.importEntries([
    {
      title: "Kept",
      url: "https://kept.example/",
      workspace: home,
      workspaceName: "Home",
      closedAt,
    },
    {
      title: "Orphan",
      url: "https://orphan.example/",
      workspace: crypto.randomUUID(),
      workspaceName: "",
      closedAt,
    },
  ]);
  Assert.equal(ids.length, 2);
  const entries = await laptop.archive.entries();
  Assert.deepEqual(
    entries.map(e => [e.url, e.workspaceName, e.closedAt, e.restored]).sort(),
    [
      ["https://kept.example/", "Home", closedAt, false],
      ["https://orphan.example/", "", closedAt, false],
    ]
  );

  // The other device lists them once a pass has carried them over.
  const desktop = await device();
  await laptop.pass();
  await desktop.pass();
  Assert.deepEqual((await desktop.archive.entries()).map(e => e.url).sort(), [
    "https://kept.example/",
    "https://orphan.example/",
  ]);

  // An entry whose workspace no tree holds restores into the current one.
  const work = await laptop.add({ kind: "addWorkspace", name: "Work" });
  const orphan = entries.find(e => e.url === "https://orphan.example/");
  const restored = await laptop.archive.restore(orphan.id, work);
  Assert.equal(restored.workspace, work);
  const kept = entries.find(e => e.url === "https://kept.example/");
  Assert.equal((await laptop.archive.restore(kept.id, work)).workspace, home);
});

add_task(async function forgotten_entries_leave_every_device() {
  const device = devices();
  const laptop = await device();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const entry = url => ({
    title: "Page",
    url,
    workspace: home,
    workspaceName: "Home",
    closedAt: Date.now() - DAY_MS,
  });
  await laptop.archive.importEntries([
    entry("https://forgotten.example/a"),
    entry("https://forgotten.example/b"),
    entry("https://kept.example/"),
  ]);
  const desktop = await device();
  await laptop.pass();
  await desktop.pass();
  Assert.equal((await desktop.archive.entries()).length, 3, "all arrived");

  const removed = await laptop.archive.forget(row =>
    row.url.startsWith("https://forgotten.example/")
  );
  Assert.equal(removed.length, 2);
  const urls = async archive => (await archive.entries()).map(e => e.url);
  Assert.deepEqual(await urls(laptop.archive), ["https://kept.example/"]);

  // The desktop still holds the entries, and its next writes must not bring
  // them back to the laptop.
  await laptop.pass();
  await desktop.pass();
  Assert.deepEqual(await urls(desktop.archive), ["https://kept.example/"]);
  await laptop.pass();
  Assert.deepEqual(await urls(laptop.archive), ["https://kept.example/"]);
  Assert.deepEqual(
    await laptop.archive.forget(() => false),
    [],
    "nothing to forget removes nothing"
  );
});

add_task(async function an_import_waits_for_the_archive_to_open() {
  const root = await makeTempDir("sval-archive-waits");
  const engine = new SvalEngine({
    root,
    keyBytes: crypto.getRandomValues(new Uint8Array(32)),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  await engine.sync(TREE, Date.now());
  let mayBegin = false;
  const archive = new SvalArchive({
    engine,
    canBegin: () => mayBegin,
    settings: await SvalLocalSettings.open(
      tempPath("sval-archive-settings", ".json")
    ),
    requestPass: () => {},
  });
  registerCleanupFunction(async () => {
    archive.stop();
    await engine.terminate();
  });
  await archive.start();
  Assert.ok(!archive.ready, "first run holds the archive back");
  const adding = archive.importEntries([
    {
      title: "Later",
      url: "https://later.example/",
      workspace: crypto.randomUUID(),
      workspaceName: "",
      closedAt: Date.now() - DAY_MS,
    },
  ]);
  mayBegin = true;
  await engine.sync(TREE, Date.now());
  const ids = await within(
    adding,
    10000,
    "the import after the archive opened"
  );
  Assert.equal(ids.length, 1);
  Assert.deepEqual(
    (await archive.entries()).map(e => e.url),
    ["https://later.example/"]
  );
});

add_task(async function nothing_leaves_before_the_time_is_corrected() {
  archiveAfterSevenDays();
  const engine = new SvalEngine({
    root: await makeTempDir("sval-archive-no-reading"),
    keyBytes: crypto.getRandomValues(new Uint8Array(32)),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  await engine.sync(TREE, Date.now());
  // Entries expire only once a pass has merged the settings.
  await engine.openDocument(SvalSettingsRegistry.SETTINGS_DOCUMENT, () => {});
  let corrected = false;
  const archive = new SvalArchive({
    engine,
    settings: await SvalLocalSettings.open(
      tempPath("sval-archive-settings", ".json")
    ),
    exempt: async () => [],
    hasReading: () => corrected,
    requestPass: () => {},
  });
  registerCleanupFunction(async () => {
    archive.stop();
    await engine.terminate();
  });
  await archive.start();
  const pass = async () => {
    await engine.sync(TREE, Date.now());
    await within(archive.whenIdle(), 10_000, "archive going idle");
  };
  const add = (op, now = Date.now()) =>
    engine.mutate({ ...op, id: crypto.randomUUID(), now });

  const home = await add({ kind: "addWorkspace", name: "Home" });
  const idle = await add(
    {
      kind: "addTab",
      parent: home,
      name: "Idle page",
      url: "https://idle.example/",
    },
    LONG_AGO
  );
  await archive.importEntries([
    {
      title: "Closed last year",
      url: "https://old.example/",
      workspace: home,
      workspaceName: "Home",
      closedAt: Date.now() - 400 * DAY_MS,
    },
  ]);
  const listed = async () => (await archive.entries()).map(e => e.url);

  // More passes than the settings take to count as merged.
  await pass();
  await pass();
  await pass();
  Assert.ok(
    idle in ((await engine.tree()).nodes ?? {}),
    "the idle tab stays while the time is the computer's clock alone"
  );
  Assert.deepEqual(
    await listed(),
    ["https://old.example/"],
    "and the entry past its period stays"
  );

  corrected = true;
  await pass();
  await pass();
  Assert.ok(
    !(idle in ((await engine.tree()).nodes ?? {})),
    "with the time corrected, the idle tab is archived"
  );
  Assert.deepEqual(
    await listed(),
    ["https://idle.example/"],
    "and the entry past its period is gone"
  );
});

add_task(async function groups_and_splits_on_takes_idle_tabs_at_any_depth() {
  archiveAfterSevenDays();
  archiveGroupsAndSplits();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const group = await laptop.add(
    { kind: "addGroup", parent: home, name: "Trip" },
    LONG_AGO
  );
  const inner = await laptop.add(
    { kind: "addGroup", parent: group, name: "Hotels" },
    LONG_AGO
  );
  const tab = (parent, name, now) =>
    laptop.add(
      {
        kind: "addTab",
        parent,
        name,
        url: `https://${name.toLowerCase()}.example/`,
      },
      now
    );
  const grouped = await tab(group, "Grouped", LONG_AGO);
  const nested = await tab(inner, "Nested", LONG_AGO);
  const fresh = await tab(group, "Fresh");
  const { split, panes } = await addSplit(laptop, inner, LONG_AGO);
  await laptop.pass();

  const nodes = await laptop.nodes();
  Assert.ok(!(grouped in nodes), "an idle tab in a group left");
  Assert.ok(!(nested in nodes), "and one in a nested group");
  Assert.ok(
    ![split, ...panes].some(id => id in nodes),
    "and an idle split in a group, whole"
  );
  Assert.ok(fresh in nodes, "a tab opened today stays");
  Assert.ok(inner in nodes, "the emptied nested group stays");
  Assert.deepEqual(childrenOf(nodes, inner), [], "empty");
  Assert.ok(group in nodes, "and so does its group");
  const entries = await laptop.archive.entries();
  Assert.deepEqual(
    entries.map(e => [e.title, e.group === null ? null : e.group]).sort(),
    [
      ["Grouped", group],
      ["Nested", inner],
      ["Pane 0", inner],
      ["Pane 1", inner],
    ],
    "each entry names the group it was in"
  );
});

add_task(async function a_split_with_one_pane_in_use_stays_whole() {
  archiveAfterSevenDays();
  archiveGroupsAndSplits();
  const device = devices();
  let panes = [];
  // A window keeps one pane, as the pane it shows.
  const laptop = await device({ exempt: async () => [panes[1]] });
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  let split;
  ({ split, panes } = await addSplit(laptop, home, LONG_AGO));
  await laptop.pass();
  const nodes = await laptop.nodes();
  Assert.deepEqual(
    [split, ...panes].filter(id => id in nodes),
    [split, ...panes],
    "the split and both panes stay"
  );
  Assert.deepEqual(await laptop.archive.entries(), []);
});

add_task(async function the_live_checks_keep_a_grouped_tab_with_groups_on() {
  archiveAfterSevenDays();
  archiveGroupsAndSplits();
  const device = devices();
  let playing = null;
  const laptop = await device({ exempt: async () => [playing] });
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const group = await laptop.add({ kind: "addGroup", parent: home, name: "G" });
  playing = await laptop.add(
    {
      kind: "addTab",
      parent: group,
      name: "Playing",
      url: "https://playing.example/",
    },
    LONG_AGO
  );
  await laptop.pass();
  Assert.ok(playing in (await laptop.nodes()), "a tab a window keeps stays");
  Assert.deepEqual(await laptop.archive.entries(), []);
});

add_task(async function never_archive_keeps_a_tab_from_the_sweep() {
  archiveAfterSevenDays();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const marked = await laptop.add(
    { kind: "addTab", parent: home, name: "Marked", url: "https://m.example/" },
    LONG_AGO
  );
  const unmarked = await laptop.add(
    { kind: "addTab", parent: home, name: "Plain", url: "https://p.example/" },
    LONG_AGO
  );
  await laptop.archive.setNeverArchive([marked], true);
  Assert.equal(
    (await laptop.nodes())[marked].lifecycle?.never_archive,
    true,
    "the tab carries the mark"
  );
  await laptop.pass();
  let nodes = await laptop.nodes();
  Assert.ok(marked in nodes, "the marked idle tab stays");
  Assert.ok(!(unmarked in nodes), "the unmarked one beside it left");

  // Clearing the mark lets the next sweep take it.
  await laptop.archive.setNeverArchive([marked], false);
  Assert.ok(
    !(await laptop.nodes())[marked].lifecycle?.never_archive,
    "the mark is cleared"
  );
  await laptop.archive.sweep();
  nodes = await laptop.nodes();
  Assert.ok(!(marked in nodes), "and the next sweep archives the tab");
});

add_task(async function never_archive_keeps_grouped_tabs_and_splits() {
  archiveAfterSevenDays();
  archiveGroupsAndSplits();
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const group = await laptop.add(
    { kind: "addGroup", parent: home, name: "G" },
    LONG_AGO
  );
  const marked = await laptop.add(
    {
      kind: "addTab",
      parent: group,
      name: "Marked",
      url: "https://m.example/",
    },
    LONG_AGO
  );
  const { split, panes } = await addSplit(laptop, home, LONG_AGO);
  await laptop.archive.setNeverArchive([marked, panes[0]], true);
  await laptop.pass();
  const nodes = await laptop.nodes();
  Assert.ok(marked in nodes, "a marked tab in a group stays");
  Assert.deepEqual(
    [split, ...panes].filter(id => id in nodes),
    [split, ...panes],
    "a split with one marked pane stays whole"
  );
  Assert.deepEqual(await laptop.archive.entries(), []);
});

add_task(async function archive_now_takes_a_tab_set_to_never_archive() {
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const marked = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Marked",
    url: "https://m.example/",
  });
  await laptop.archive.setNeverArchive([marked], true);
  const swept = await laptop.archive.archiveNow([marked]);
  Assert.deepEqual(swept.tabs, [marked], "archiving by hand still takes it");
  const [entry] = await laptop.archive.entries();
  const restored = await laptop.archive.restore(entry.id, home);
  Assert.ok(
    !(await laptop.nodes())[restored.tabs[0]].lifecycle?.never_archive,
    "the restored tab carries no mark"
  );
});

add_task(async function never_archive_refuses_a_group_and_changes_nothing() {
  const laptop = await devices()();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const group = await laptop.add({ kind: "addGroup", parent: home, name: "G" });
  const tab = await laptop.add({
    kind: "addTab",
    parent: home,
    name: "Tab",
    url: "https://t.example/",
  });
  await Assert.rejects(
    laptop.archive.setNeverArchive([tab, group], true),
    /not a tab/,
    "a list naming a group is refused"
  );
  Assert.ok(
    !(await laptop.nodes())[tab].lifecycle?.never_archive,
    "and the tab named beside it is not marked"
  );
});

add_task(async function never_archive_reaches_the_other_device() {
  archiveAfterSevenDays();
  const device = devices();
  const laptop = await device();
  const home = await laptop.add({ kind: "addWorkspace", name: "Home" });
  const marked = await laptop.add(
    { kind: "addTab", parent: home, name: "Marked", url: "https://m.example/" },
    LONG_AGO
  );
  await laptop.archive.setNeverArchive([marked], true);
  await laptop.pass();
  const desktop = await device();
  await desktop.pass();
  Assert.equal(
    (await desktop.nodes())[marked]?.lifecycle?.never_archive,
    true,
    "the other device's tree has the mark"
  );
  Assert.ok(
    marked in (await desktop.nodes()),
    "and its sweep keeps the tab too"
  );
});

add_task(async function a_peeks_page_is_listed_under_peek_on_every_device() {
  const device = devices();
  const laptop = await device();
  const isolated = await laptop.add({ kind: "addWorkspace", name: "Work" });
  const shared = await laptop.archive.archivePeek({
    title: "Shared page",
    url: "https://shared.example/",
    icon: "https://shared.example/icon.png",
  });
  const jarred = await laptop.archive.archivePeek({
    title: "Work page",
    url: "https://work.example/",
    jar: isolated,
  });
  const byId = async archive =>
    Object.fromEntries((await archive.entries()).map(e => [e.id, e]));
  let entries = await byId(laptop.archive);
  Assert.deepEqual(
    [shared, jarred].map(id => [
      entries[id].title,
      entries[id].workspace,
      entries[id].workspaceName,
      entries[id].peek,
      entries[id].restoreIds,
      entries[id].restored,
    ]),
    [
      ["Shared page", NIL_ID, "Peek", { jar: null }, 0, false],
      ["Work page", NIL_ID, "Peek", { jar: isolated }, 0, false],
    ],
    "each is listed under Peek, with the jar its Peek used"
  );
  Assert.equal(entries[shared].icon, "https://shared.example/icon.png");
  Assert.deepEqual(
    Object.keys(await laptop.nodes()).filter(id => id !== isolated),
    [],
    "and nothing was written to the tree"
  );

  await laptop.pass();
  const desktop = await device();
  await desktop.pass();
  entries = await byId(desktop.archive);
  Assert.equal(entries[shared]?.workspaceName, "Peek", "the other device too");
  Assert.ok(!entries[shared].refused, "and may open it");
});

add_task(async function a_peeks_page_at_a_file_stays_on_its_device() {
  const device = devices();
  const laptop = await device();
  const id = await laptop.archive.archivePeek({
    title: "Notes",
    url: "file:///Users/me/notes.html",
  });
  Assert.ok(
    !(await laptop.archive.entries()).find(e => e.id === id).refused,
    "this device opens its own file again"
  );
  await laptop.pass();
  const desktop = await device();
  await desktop.pass();
  const there = (await desktop.archive.entries()).find(e => e.id === id);
  Assert.ok(!there || there.refused, "the other device never opens it");
});

add_task(function groups_and_splits_syncs_as_a_setting() {
  Assert.ok(
    SvalSettingsRegistry.SYNCED_PREFS.includes(GROUPS_AND_SPLITS_PREF),
    "the pref syncs"
  );
  const rule = SYNC_RULES[GROUPS_AND_SPLITS_PREF];
  Assert.ok(rule.accepts(true) && rule.accepts(false), "as a bool");
  Assert.ok(!rule.accepts("yes") && !rule.accepts(1), "and as nothing else");
  Assert.equal(
    Services.prefs.getDefaultBranch("").getBoolPref(GROUPS_AND_SPLITS_PREF),
    false,
    "off by default"
  );
});
