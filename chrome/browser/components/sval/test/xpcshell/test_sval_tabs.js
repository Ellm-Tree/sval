/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from tabs_head.js */

const { waitForCondition, within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);

/**
 * The tab observer's cases that run on a fake window (`tabs_head.js`): what
 * a poll hands its pass, the shutdown blocker waiting for a closing window,
 * and a close racing another window's write. A fake window cannot prove that the real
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
 * @returns {Promise<object>} `{ engine, window, observer }`.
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
    pollMs: 0,
    onFlush: given => {
      Assert.equal(
        typeof given?.idleWithinMs,
        "number",
        "onFlush is given { idleWithinMs }"
      );
    },
    ...options,
  });
  registerCleanupFunction(async () => {
    await observer.detach();
    engine.terminate();
  });

  return { engine, window, observer };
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
 * A poll that had nothing to write says it is idle, for one poll interval, so
 * the engine can skip it when another window has just run a pass. A poll that
 * writes a changed tab, and a flush after tab activity, never do.
 */
add_task(async function a_poll_says_whether_it_has_anything_to_publish() {
  const idle = [];
  const { window, observer } = await harness({
    pollMs: 20,
    onFlush: ({ idleWithinMs }) => idle.push(idleWithinMs),
  });

  try {
    await waitForCondition(() => idle.length, "a poll ran");
    Assert.equal(idle[0], 20, "a poll with nothing to write is idle");

    const tab = window.openTab("Loading", "https://example.com/");
    await within(observer.settled(), 10_000, "observer settling");
    const before = idle.length;
    window.retitle(tab, "Example");
    await waitForCondition(
      () => idle.slice(before).includes(0),
      "a poll wrote the retitled tab and said it was not idle"
    );
  } finally {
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
    onFlush: undefined,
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
      pollMs: 0,
    });
    await within(closingObserver.settled(), 10_000, "closingObserver settling");
    const homeId = fakeAdapter.nodeId(home);

    // Both windows have a commit waiting on their debounce.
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
