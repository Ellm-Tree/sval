/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from tabs_head.js */

const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { failEngineCalls, holdEngineCalls } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestFault.sys.mjs"
);

/**
 * The tab observer's cases that run on a fake window (`tabs_head.js`): what
 * a poll hands its pass, the shutdown blocker waiting for a closing window,
 * a close racing another window's write, and the window's acts on its tabs
 * waiting on the tree. A fake window cannot prove that the real
 * `SessionStore` and the real `TabOpen`/`TabClose` events behave as the
 * adapter assumes; the browser tests cover that. The other tasks need no
 * window and run a real engine alone.
 */

/**
 * An engine with one workspace and a fake window attached to it.
 *
 * Polling is off unless a test asks for it, so no pass is asked for on a
 * clock of its own.
 *
 * @param {object} [options] Passed through to `SvalTabs.attach`.
 * @returns {Promise<object>} `{ engine, window, observer, workspace }`.
 */
async function harness(options = {}) {
  const root = await makeTempDir("sval-tabs");
  const engine = new SvalEngine({
    root,
    keyBytes: crypto.getRandomValues(new Uint8Array(32)),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  const workspace = crypto.randomUUID();
  await engine.mutate({
    kind: "addWorkspace",
    name: "Work",
    id: workspace,
    now: Date.now(),
  });

  const window = new FakeWindow();
  const observer = await SvalTabs.attach(window, {
    engine,
    workspaceId: workspace,
    adapter: fakeAdapter,
    ...options,
  });
  registerCleanupFunction(async () => {
    await observer.detach();
    engine.terminate();
  });

  return { engine, window, observer, workspace };
}

/**
 * Whether `a` sorts before `b`. Placement order is a fractional index, a
 * string compared lexicographically, so the numeric assertions cannot judge it.
 *
 * @param {string} a A placement order.
 * @param {string} b Another placement order.
 * @returns {boolean} whether `a` comes first.
 */
function sortsBefore(a, b) {
  return a < b;
}

/**
 * The document's nodes, keyed by id.
 *
 * @param {object} engine The engine to read.
 */
async function nodes(engine) {
  return (await engine.tree()).nodes;
}

/**
 * The profile engine's clock has each window write what its tabs hold
 * before its pass, so a page's new title is published with nobody asking.
 */
add_task(async function the_engines_clock_writes_what_a_windows_tabs_hold() {
  const document = "sval-clock-content";
  const { engine, window, observer } = await harness({
    syncDocument: document,
  });
  SvalEngine.setSharedInstance(engine);

  try {
    const tab = window.openTab("Loading", "https://example.com/");
    await within(observer.settled(), 10_000, "observer settling");
    const id = fakeAdapter.nodeId(tab);
    await engine.sync(document);

    const passed = new Promise(resolve => {
      const forget = engine.addPassListener(() => {
        forget();
        resolve();
      });
    });
    window.retitle(tab, "Example");
    await within(passed, 10_000, "the pass the clock ran for the title");
    Assert.equal(
      (await publishedNodes(engine, document))[id].content.name,
      "Example",
      "the pass published the title the tab held"
    );
  } finally {
    SvalEngine.setSharedInstance(null);
    await observer.detach();
  }
});

/**
 * A caller that means to sync without a document name is told what is
 * missing, instead of a TypeError from the wasm glue about a property on an
 * undefined argument.
 */
add_task(async function syncing_without_a_document_name_says_so() {
  const root = await makeTempDir("sval-sync-no-name");
  const engine = new SvalEngine({
    root,
    keyBytes: crypto.getRandomValues(new Uint8Array(32)),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });

  for (const bad of [undefined, null, ""]) {
    await Assert.rejects(
      engine.sync(bad),
      err =>
        err.message.includes("document") && !err.message.includes("length"),
      `sync(${JSON.stringify(bad)}) rejects, naming the document rather ` +
        "than failing in the wasm glue"
    );
  }

  await engine.terminate();
  await IOUtils.remove(root, { recursive: true });
});

/**
 * What the folder holds for `document`, read through a scratch document so the
 * engine's own in-memory copy cannot answer for it.
 *
 * @param {object} engine The engine whose folder and key to read with.
 * @param {string} document The document name.
 * @returns {Promise<object>} the published `nodes` map.
 */
async function publishedNodes(engine, document) {
  return JSON.parse(await engine.publishedTree(document)).nodes;
}

/**
 * A window that closes as the application quits hands its last flush to the
 * profile's shutdown blocker, which waits for it.
 *
 * The detach is not awaited here: during a real quit nothing awaits it, and
 * the barrier is the only thing standing between the flush and process exit.
 */
add_task(async function the_shutdown_blocker_waits_for_a_detach_in_flight() {
  const { AsyncShutdown } = ChromeUtils.importESModule(
    "resource://gre/modules/AsyncShutdown.sys.mjs"
  );
  const document = "sval-detach-shutdown";
  const barrier = new AsyncShutdown.Barrier("sval test: detach at shutdown");
  SvalEngine.setShutdownClient(barrier.client);
  const { engine, window, observer } = await harness({
    syncDocument: document,
  });
  SvalEngine.setSharedInstance(engine);

  try {
    const tab = window.openTab("Example", "https://example.com/");
    await within(observer.settled(), 10_000, "observer settling");
    const id = fakeAdapter.nodeId(tab);

    window.closeTab(tab);
    const lastFlush = observer.detach();
    await barrier.wait();
    await lastFlush;

    Assert.ok(
      !(id in (await publishedNodes(engine, document))),
      "the close was published before the barrier let shutdown go on"
    );
  } finally {
    SvalEngine.setSharedInstance(null);
    SvalEngine.setShutdownClient(null);
    await engine.terminate();
  }
});

/**
 * A window closed straight after a page loads in its new workspace keeps
 * that workspace when another window's flush took the page's address and
 * is still writing it as the close judges the workspace.
 */
add_task(
  async function a_close_waits_for_its_commit_written_by_another_window() {
    const { engine, window, observer } = await harness({});
    const untouched = await engine.mutate({
      kind: "addWorkspace",
      name: "",
      now: Date.now(),
    });
    const closing = new FakeWindow();
    const home = closing.openTab("New Tab", "about:home");
    const closingObserver = await SvalTabs.attach(closing, {
      engine,
      workspaceId: untouched,
      adapter: fakeAdapter,
    });
    await within(closingObserver.settled(), 10_000, "closingObserver settling");
    const homeId = fakeAdapter.nodeId(home);

    // Both windows have a commit waiting to be written.
    const tab = window.openTab("Example", "https://example.com/");
    await within(observer.settled(), 10_000, "observer settling");
    window.navigate(tab, "https://example.org/");
    closing.navigate(home, "https://example.com/browsed");

    // The other window's flush takes every commit waiting and starts
    // writing, and the window closes before that write lands.
    const read = Promise.withResolvers();
    const tree = engine.tree.bind(engine);
    engine.tree = (...args) => {
      read.resolve();
      return tree(...args);
    };
    const otherFlush = within(
      observer.settled(),
      10_000,
      "the other observer settling"
    );
    await read.promise;
    delete engine.tree;
    await closingObserver.detach({ dropUntouched: true });
    await otherFlush;

    const after = await nodes(engine);
    Assert.equal(
      after[untouched]?.kind,
      "workspace",
      "the browsed workspace was kept"
    );
    Assert.equal(
      after[homeId]?.content?.url,
      "https://example.com/browsed",
      "with its tab where it was browsed"
    );
  }
);

/**
 * An engine whose document holds a workspace nobody has touched: unnamed,
 * with the home tab a new window files in it, and published once, so the
 * next pass sees whether it has been touched since.
 *
 * @param {string} document The document's name.
 * @returns {Promise<object>} `{ engine, workspace, root, keyBytes }`.
 */
async function untouchedWorkspace(document) {
  const root = await makeTempDir(document);
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  const engine = new SvalEngine({
    root,
    keyBytes,
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => engine.terminate());
  await engine.mutate({ kind: "addWorkspace", name: "Work", now: Date.now() });
  const workspace = await engine.mutate({
    kind: "addWorkspace",
    name: "",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await engine.mutate({
    kind: "addTab",
    parent: workspace,
    name: "New Tab",
    url: "about:home",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await engine.sync(document);
  return { engine, workspace, root, keyBytes };
}

/**
 * A rename that touches a workspace leaves its look alone: a recolour made
 * elsewhere still wins on merit.
 */
add_task(async function a_rename_that_touches_a_workspace_leaves_its_look() {
  const document = "sval-rename-touches";
  const { engine, workspace } = await untouchedWorkspace(document);
  const before = (await nodes(engine))[workspace];
  Assert.equal(before.touched_at, undefined, "test setup: never touched");

  await engine.mutate({
    kind: "rename",
    id: workspace,
    name: "Named",
    now: before.content_at + 1,
  });
  await engine.sync(document);

  const after = (await nodes(engine))[workspace];
  Assert.greater(after.touched_at, 0, "the rename touched the workspace");
  Assert.equal(
    after.appearance_at,
    before.appearance_at,
    "the workspace's look is not rewritten"
  );
});

/**
 * A tab opened into an untouched workspace is an edit to the workspace too,
 * stamped by the pass that publishes the tab.
 */
add_task(async function a_tab_that_touches_a_workspace_stamps_it() {
  const document = "sval-tab-touches";
  const { engine, workspace } = await untouchedWorkspace(document);
  const before = (await nodes(engine))[workspace];

  await engine.mutate({
    kind: "addTab",
    parent: workspace,
    name: "Example",
    url: "https://example.com/",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await engine.sync(document);

  const after = (await nodes(engine))[workspace];
  Assert.equal(before.touched_at, undefined, "it was never touched before");
  Assert.greater(after.touched_at, 0, "the workspace is touched");
  Assert.ok(after.touched_by, "by this device");
  const groups = { ...after };
  delete groups.touched_at;
  delete groups.touched_by;
  Assert.deepEqual(groups, before, "and no fact group moved");
});

/**
 * The touch costs no edit made elsewhere. Device A colours W
 * and gives it an emoji while device B, offline, browses in it. When the two
 * sync, W keeps A's colour and emoji, and carries B's touch.
 */
add_task(async function a_touch_keeps_a_look_set_on_another_device() {
  const document = "sval-touch-keeps-look";
  const {
    engine: a,
    workspace: w,
    root,
    keyBytes,
  } = await untouchedWorkspace(document);
  const b = new SvalEngine({
    root,
    keyBytes,
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  registerCleanupFunction(() => b.terminate());
  await b.sync(document);

  await b.mutate({
    kind: "addTab",
    parent: w,
    name: "Example",
    url: "https://example.org/",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await a.mutate({
    kind: "setAppearance",
    id: w,
    color: "blue",
    emoji: "🌊",
    now: Date.now(),
  });
  await a.sync(document);
  await b.sync(document);
  await a.sync(document);

  for (const [device, engine] of [
    ["B", b],
    ["A", a],
  ]) {
    const node = (await nodes(engine))[w];
    Assert.deepEqual(
      node.appearance,
      { color: "blue", emoji: "🌊" },
      `A's colour and emoji survive on ${device}`
    );
    Assert.greater(node.touched_at, 0, `and W is touched on ${device}`);
  }
});

/**
 * A harness whose window hands its acts on tabs to the observer, as
 * `SvalTabBrowser.setTreeWriter` does in a real window.
 *
 * @returns {Promise<object>} as {@link harness}, with `act(act)`, which
 *   hands an act over and answers the observer's promise.
 */
async function actingHarness() {
  let onAct = null;
  const adapter = {
    ...fakeAdapter,
    writeTreeActs(window, given) {
      onAct = given;
      return () => {
        onAct = null;
      };
    },
  };
  const fixture = await harness({ adapter });
  return { ...fixture, act: act => onAct(act) };
}

/**
 * An act that makes one split of `tabs`, recording what the observer ran.
 *
 * @param {object[]} tabs
 * @returns {{act: object, ran: string[]}}
 */
function splitOf(tabs) {
  const ran = [];
  return {
    ran,
    act: {
      kind: "split",
      tabs,
      plan: () => ({ splits: [tabs], moved: tabs, closed: [] }),
      apply: () => ran.push("apply"),
      refuse: () => ran.push("refuse"),
    },
  };
}

add_task(async function a_tree_act_waits_for_the_tabs_it_names_to_be_filed() {
  const { engine, window, observer, act } = await actingHarness();
  const a = window.openTab("A", "https://a.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const b = window.openTab("B", "https://b.example/");
  Assert.ok(!fakeAdapter.nodeId(b), "the second tab is still being filed");

  const { act: split, ran } = splitOf([a, b]);
  Assert.ok(await within(act(split), 10_000, "the act"), "the act is made");
  Assert.deepEqual(ran, ["apply"], "in the window, once");
  const tree = await nodes(engine);
  const [idA, idB] = [a, b].map(tab => fakeAdapter.nodeId(tab));
  const parent = tree[idA].placement.parent;
  Assert.equal(tree[parent].kind, "split", "the tree holds the split");
  Assert.equal(
    tree[idB].placement.parent,
    parent,
    "with the tab that was being filed"
  );
});

add_task(async function a_tree_act_naming_no_filed_tab_is_made_at_once() {
  const { act } = await actingHarness();
  const { act: split, ran } = splitOf([
    new FakeTab("A", "https://a.example/"),
    new FakeTab("B", "https://b.example/"),
  ]);
  const made = act(split);
  Assert.deepEqual(ran, ["apply"], "the act is made as it is asked for");
  Assert.ok(await made, "and answers that it was");
});

add_task(async function a_refused_tree_act_is_not_made() {
  const { engine, window, observer, act } = await actingHarness();
  const tabs = [
    window.openTab("A", "https://a.example/"),
    window.openTab("B", "https://b.example/"),
  ];
  await within(observer.settled(), 10_000, "observer settling");

  const fault = failEngineCalls(engine, "mutate", {
    when: ([op]) => op.kind === "batch",
    times: 1,
  });
  const { act: split, ran } = splitOf(tabs);
  const made = await within(act(split), 10_000, "the act");
  fault.mend();
  Assert.ok(!made, "the act answers that it was not made");
  Assert.deepEqual(ran, ["refuse"], "the window takes it back");
  const tree = await nodes(engine);
  Assert.ok(
    !Object.values(tree).some(node => node.kind === "split"),
    "and the tree holds no split"
  );
});

add_task(async function a_tree_act_queued_as_the_window_closes_is_not_made() {
  const { window, observer, act } = await actingHarness();
  const tabs = [
    window.openTab("A", "https://a.example/"),
    window.openTab("B", "https://b.example/"),
  ];
  await within(observer.settled(), 10_000, "observer settling");

  const { act: split, ran } = splitOf(tabs);
  const made = act(split);
  // As a real window's reads once it has closed.
  window.closed = true;
  await within(observer.detach(), 10_000, "the observer detaching");
  Assert.ok(!(await made), "the act answers that it was not made");
  Assert.deepEqual(ran, [], "and nothing runs in the closing window");
});

/**
 * A close of `tabs`, recording what the observer ran.
 *
 * @param {object[]} tabs
 * @returns {{act: object, ran: string[]}}
 */
function closeOf(tabs) {
  const ran = [];
  return {
    ran,
    act: {
      kind: "close",
      tabs,
      plan: () => ({ closed: tabs }),
      apply: () => ran.push("apply"),
      refuse: () => ran.push("refuse"),
    },
  };
}

add_task(async function a_close_deletes_its_nodes_before_it_is_made() {
  const { engine, window, observer, act } = await actingHarness();
  const tabs = [
    window.openTab("A", "https://a.example/"),
    window.openTab("B", "https://b.example/"),
  ];
  await within(observer.settled(), 10_000, "observer settling");
  const ids = tabs.map(tab => fakeAdapter.nodeId(tab));

  const { act: close, ran } = closeOf([tabs[0]]);
  close.apply = async () => {
    ran.push("apply");
    Assert.ok(
      !(await nodes(engine))[ids[0]],
      "the node is gone before the tab closes"
    );
    window.closeTab(tabs[0]);
  };
  Assert.ok(await within(act(close), 10_000, "the close"), "the close lands");
  Assert.deepEqual(ran, ["apply"], "and is made in the window");
  await within(observer.settled(), 10_000, "observer settling");
  const tree = await nodes(engine);
  Assert.ok(!tree[ids[0]], "the closed tab's node is gone");
  Assert.ok(tree[ids[1]], "and the other tab's stays");
});

add_task(async function a_close_queued_as_the_window_closes_still_lands() {
  const { engine, window, observer, act } = await actingHarness();
  const tabs = [
    window.openTab("A", "https://a.example/"),
    window.openTab("B", "https://b.example/"),
  ];
  await within(observer.settled(), 10_000, "observer settling");
  const id = fakeAdapter.nodeId(tabs[0]);

  const { act: close, ran } = closeOf([tabs[0]]);
  const made = act(close);
  // As a real window's reads once it has closed.
  window.closed = true;
  await within(observer.detach(), 10_000, "the observer detaching");
  Assert.ok(await made, "the close lands");
  Assert.deepEqual(ran, [], "with nothing run in the closing window");
  Assert.ok(!(await nodes(engine))[id], "and the node is gone");
});

add_task(
  async function a_close_queued_as_another_observer_takes_over_is_made() {
    const { engine, window, observer, act } = await actingHarness();
    const tabs = [
      window.openTab("A", "https://a.example/"),
      window.openTab("B", "https://b.example/"),
    ];
    await within(observer.settled(), 10_000, "observer settling");
    const id = fakeAdapter.nodeId(tabs[0]);

    const { act: close, ran } = closeOf([tabs[0]]);
    const made = act(close);
    await within(observer.detach(), 10_000, "the observer detaching");
    Assert.ok(await made, "the close lands");
    Assert.deepEqual(ran, ["apply"], "and the open window makes it");
    Assert.ok(!(await nodes(engine))[id], "with the node gone");
  }
);

add_task(async function a_move_reorders_the_node_before_the_window_shows_it() {
  const { engine, window, observer, act } = await actingHarness();
  const first = window.openTab("First", "https://one.example/");
  const second = window.openTab("Second", "https://two.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const [firstId, secondId] = [first, second].map(tab =>
    fakeAdapter.nodeId(tab)
  );

  const shown = [];
  const made = await within(
    act({
      kind: "move",
      tabs: [second],
      plan: () => ({ moved: second, index: 0 }),
      apply: byTree => shown.push(byTree),
    }),
    10_000,
    "the move"
  );
  Assert.ok(made, "the move lands");
  Assert.deepEqual(shown, [true], "and the observer shows it in the window");
  const tree = await nodes(engine);
  Assert.ok(
    sortsBefore(tree[secondId].placement.order, tree[firstId].placement.order),
    "the second tab's node comes first"
  );
});

/**
 * @param {string} id
 * @returns {Function} whether a `mutate` call's arguments delete `id`.
 */
function deletes(id) {
  return ([op]) =>
    (op.kind === "remove" && op.id === id) ||
    (op.kind === "batch" &&
      op.ops.some(each => each.kind === "remove" && each.id === id));
}

add_task(async function an_unfiled_tab_keeps_its_node_until_the_delete_lands() {
  const { engine, window, observer } = await harness();
  const tab = window.openTab("A", "https://a.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const id = fakeAdapter.nodeId(tab);

  const hold = holdEngineCalls(engine, "mutate", { when: deletes(id) });
  const unfiled = observer.unfile(tab);
  await within(hold.held, 10_000, "the delete being written");
  Assert.equal(
    observer.nodeIdFor(tab),
    id,
    "the tab stands for its node while the delete waits"
  );
  hold.release();
  Assert.ok(await within(unfiled, 10_000, "the unfile"), "the unfile lands");
  Assert.equal(observer.nodeIdFor(tab), null, "and the tab stands for none");
  Assert.ok(!(await nodes(engine))[id], "with its node gone");
});

add_task(async function a_refused_unfile_leaves_the_tab_filed() {
  const { engine, window, observer } = await harness();
  const tab = window.openTab("A", "https://a.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const id = fakeAdapter.nodeId(tab);

  const fault = failEngineCalls(engine, "mutate", {
    when: deletes(id),
    times: 1,
  });
  const unfiled = await within(observer.unfile(tab), 10_000, "the unfile");
  fault.mend();
  Assert.ok(!unfiled, "the unfile answers that it did not land");
  Assert.equal(observer.nodeIdFor(tab), id, "the tab stands for its node");
  Assert.ok((await nodes(engine))[id], "which the tree still holds");
});

/**
 * A copy of `tab`, recording what the observer ran and gave the window.
 *
 * @param {object} tab
 * @returns {{act: object, ran: Array}}
 */
function copyOf(tab) {
  const ran = [];
  return {
    ran,
    act: {
      kind: "duplicate",
      tabs: [tab],
      plan: () => ({
        original: tab,
        url: tab.url,
        title: tab.label,
        userContextId: 0,
      }),
      apply: (_, made) => {
        ran.push(made);
        return null;
      },
      refuse: () => ran.push("refuse"),
    },
  };
}

add_task(async function a_copy_is_written_beside_its_original_first() {
  const { engine, window, observer, act } = await actingHarness();
  const tabs = [
    window.openTab("A", "https://a.example/"),
    window.openTab("B", "https://b.example/"),
  ];
  await within(observer.settled(), 10_000, "observer settling");
  const [a, b] = tabs.map(tab => fakeAdapter.nodeId(tab));

  const { act: copy, ran } = copyOf(tabs[0]);
  Assert.ok(await within(act(copy), 10_000, "the copy"), "the copy lands");
  const made = ran[0];
  Assert.ok(made?.nodeId, "the window is given the copy's node id");
  Assert.ok(![a, b].includes(made.nodeId), "a node of its own");
  const tree = await nodes(engine);
  Assert.ok(tree[made.nodeId], "which the tree holds as the copy opens");
  Assert.ok(
    sortsBefore(tree[a].placement.order, tree[made.nodeId].placement.order) &&
      sortsBefore(tree[made.nodeId].placement.order, tree[b].placement.order),
    "right after its original"
  );
});

add_task(async function a_refused_copy_is_not_made() {
  const { engine, window, observer, act } = await actingHarness();
  const tab = window.openTab("A", "https://a.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const before = Object.keys(await nodes(engine)).length;

  const fault = failEngineCalls(engine, "mutate", {
    when: ([op]) =>
      op.kind === "batch" && op.ops.some(each => each.kind === "addTab"),
    times: 1,
  });
  const { act: copy, ran } = copyOf(tab);
  const made = await within(act(copy), 10_000, "the copy");
  fault.mend();
  Assert.ok(!made, "the copy answers that it was not made");
  Assert.deepEqual(ran, ["refuse"], "and nothing opens");
  Assert.equal(
    Object.keys(await nodes(engine)).length,
    before,
    "the tree gains no node"
  );
});

add_task(async function a_copy_queued_as_the_window_closes_is_not_made() {
  const { engine, window, observer, act } = await actingHarness();
  const tab = window.openTab("A", "https://a.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const before = Object.keys(await nodes(engine)).length;

  const { act: copy, ran } = copyOf(tab);
  const made = act(copy);
  window.closed = true;
  await within(observer.detach(), 10_000, "the observer detaching");
  Assert.ok(!(await made), "the copy is not made");
  Assert.deepEqual(ran, [], "and nothing runs in the closing window");
  Assert.equal(
    Object.keys(await nodes(engine)).length,
    before,
    "the tree gains no node"
  );
});

/**
 * A workspace can hold tabs no tab in the window stands for yet, such as
 * those a restore has not opened. A tab opened at the start of the strip
 * goes ahead of them, with an order none of them has.
 */
add_task(async function a_tab_opened_first_goes_ahead_of_unopened_tabs() {
  const { engine, window, observer, workspace } = await harness();
  const open = window.openTab("Open", "https://open.example/");
  await within(observer.settled(), 10_000, "observer settling");
  const openId = fakeAdapter.nodeId(open);
  const unopened = await engine.mutate({
    kind: "addTab",
    parent: workspace,
    name: "Unopened",
    url: "https://unopened.example/",
    id: crypto.randomUUID(),
    before: null,
    after: openId,
    now: Date.now(),
  });
  // Read, as a sync pass reads what it merged.
  await nodes(engine);

  const first = window.openTab("First", "https://first.example/", 0);
  await within(observer.settled(), 10_000, "observer settling");

  const tree = await nodes(engine);
  const order = id => tree[id].placement.order;
  const firstId = fakeAdapter.nodeId(first);
  Assert.equal(
    tree[firstId].placement.parent,
    workspace,
    "test setup: filed in the workspace"
  );
  Assert.ok(
    sortsBefore(order(firstId), order(unopened)),
    "the tab opened first sorts ahead of the tab not opened"
  );
  Assert.ok(
    sortsBefore(order(unopened), order(openId)),
    "which keeps its place ahead of the open tab"
  );
});

/**
 * A Satellite Feed's item whose tab the user takes to another page of the
 * item and back stays in the feed: its node keeps the `local` mark, and the
 * feed's next fetch keeps it as the item (feeds spec §1.2, §1.3).
 */
add_task(async function a_feed_items_tab_stays_in_the_feed_as_it_navigates() {
  const { reconcile } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFeeds.sys.mjs"
  );
  const { engine, window, observer } = await harness();
  const workspace = Object.entries(await nodes(engine)).find(
    ([, node]) => node.kind === "workspace"
  )[0];
  const itemUrl = "https://git.example/o/r/pulls/7";
  const tab = window.openTab("Pull request 7", itemUrl);
  await within(observer.settled(), 10_000, "the item's tab filed");
  const item = fakeAdapter.nodeId(tab);
  const feed = crypto.randomUUID();
  await engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      { kind: "addGroup", parent: workspace, name: "Reviews", id: feed },
      {
        kind: "setSource",
        id: feed,
        service: "rss",
        host: "git.example",
        query: "https://git.example/feed.xml",
        everyMinutes: 30,
      },
      { kind: "moveNode", id: item, newParent: feed },
      { kind: "setLocal", id: item, local: true },
    ],
  });

  window.navigate(tab, `${itemUrl}/files`, "Files changed");
  await within(observer.settled(), 10_000, "the other page written");
  Assert.ok(
    (await nodes(engine))[item].content.local,
    "the item stays local at another page"
  );
  window.navigate(tab, itemUrl, "Pull request 7");
  await within(observer.settled(), 10_000, "the item's page written");

  const after = await nodes(engine);
  Assert.equal(after[item].placement.parent, feed, "the tab is in the feed");
  Assert.ok(after[item].content.local, "and still local");
  const { ops } = reconcile(
    after,
    feed,
    [{ key: "7", title: "Pull request 7", url: itemUrl, detail: "" }],
    { items: { 7: { node: item, title: "Pull request 7", url: itemUrl } } },
    () => crypto.randomUUID()
  );
  Assert.ok(
    !ops.some(
      op => op.kind === "moveNode" && op.id === item && op.newParent !== feed
    ),
    "the next fetch keeps the tab in the feed"
  );
  Assert.ok(
    !ops.some(op => op.kind === "remove" && op.id === item),
    "and keeps it as the item"
  );
});
