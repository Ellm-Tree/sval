/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */

/**
 * Firefox's container extension API on Sval (isolated tabs spec §6): a
 * container is an isolated Workspace of the user's. An extension makes,
 * lists, renames, recolours, orders and deletes them, hears of each change,
 * and opens and finds their tabs by `cookieStoreId`. An isolated tab is no
 * container, and reports its Workspace's store.
 */

const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);

const OTHER_PAGE = ROOT + "sval_agent_page2.html";

add_setup(async function () {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  expectWorkspaceTabs();
});

/**
 * An extension with the containers and tabs APIs, answering each message by
 * calling what it names.
 *
 * @returns {Promise<{ask: Function, events: Function}>}
 */
async function containersExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      browser_specific_settings: { gecko: { id: "containers@sval.invalid" } },
      permissions: ["contextualIdentities", "cookies", "tabs"],
    },
    background() {
      const { browser } = this;
      const ci = browser.contextualIdentities;
      const heard = [];
      for (const event of ["onCreated", "onUpdated", "onRemoved"]) {
        ci[event].addListener(({ contextualIdentity }) =>
          heard.push([event, contextualIdentity.name])
        );
      }
      browser.test.onMessage.addListener(async (what, ...args) => {
        const calls = {
          create: details => ci.create(details),
          query: details => ci.query(details),
          get: id => ci.get(id),
          update: (id, details) => ci.update(id, details),
          move: (ids, position) => ci.move(ids, position),
          remove: id => ci.remove(id),
          heard: async () => heard.splice(0),
          open: async (url, cookieStoreId) => {
            const tab = await browser.tabs.create({ url, cookieStoreId });
            return { id: tab.id, cookieStoreId: tab.cookieStoreId };
          },
          openWindow: async (url, cookieStoreId) => {
            const win = await browser.windows.create({ url, cookieStoreId });
            return win.tabs
              .filter(tab => tab.active)
              .map(tab => tab.cookieStoreId);
          },
          byStore: async cookieStoreId =>
            (await browser.tabs.query({ cookieStoreId })).map(tab => tab.id),
          shownStore: async () =>
            (
              await browser.tabs.query({ active: true, currentWindow: true })
            ).map(tab => tab.cookieStoreId),
        };
        try {
          browser.test.sendMessage(what, { value: await calls[what](...args) });
        } catch (error) {
          browser.test.sendMessage(what, { error: String(error?.message) });
        }
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => extension.unload());
  const ask = async (what, ...args) => {
    extension.sendMessage(what, ...args);
    return within(extension.awaitMessage(what), 10_000, `the ${what} answer`);
  };
  return { ask };
}

/** @returns {Promise<object>} the document's nodes. */
async function treeNodes() {
  return (await SvalPanel.engine.tree()).nodes ?? {};
}

/**
 * @param {object} tree
 * @param {string} name
 * @returns {string|undefined} the Workspace named `name`.
 */
function workspaceNamed(tree, name) {
  return Object.keys(tree).find(
    id => tree[id].kind === "workspace" && tree[id].content?.name === name
  );
}

add_task(async function a_container_is_an_isolated_workspace() {
  const { ask } = await containersExtension();
  const made = await ask("create", {
    name: "Work",
    color: "turquoise",
    icon: "briefcase",
  });
  Assert.ok(made.value, `create answers ${JSON.stringify(made)}`);
  let tree = await treeNodes();
  const work = workspaceNamed(tree, "Work");
  atTaskEnd(async () => {
    if ((await treeNodes())[work]) {
      await removeWorkspace(work);
    }
  });
  Assert.ok(tree[work]?.lifecycle?.isolated, "the Workspace is isolated");
  Assert.equal(tree[work].appearance?.color, "cyan", "in the nearest colour");
  const store = made.value.cookieStoreId;
  Assert.equal(
    store,
    `firefox-container-${SvalWorkspaceJar.userContextIdFor(tree, work)}`,
    "its store names the Workspace's jar"
  );
  Assert.equal(made.value.color, "cyan", "the container reads its colour");

  const listed = await ask("query", {});
  Assert.ok(
    listed.value.some(c => c.cookieStoreId === store && c.name === "Work"),
    "query lists it"
  );
  Assert.equal((await ask("get", store)).value?.name, "Work", "get finds it");
  Assert.ok(
    (await ask("get", "firefox-container-1")).error,
    "Firefox's default containers are none of Sval's"
  );

  const renamed = await ask("update", store, { name: "Office", color: "red" });
  Assert.equal(renamed.value?.name, "Office", "update renames it");
  tree = await treeNodes();
  Assert.equal(tree[work].content.name, "Office", "the Workspace is renamed");
  Assert.equal(tree[work].appearance.color, "red", "and recoloured");

  const second = await ask("create", {
    name: "Bank",
    color: "green",
    icon: "dollar",
  });
  const bank = workspaceNamed(await treeNodes(), "Bank");
  atTaskEnd(async () => {
    if ((await treeNodes())[bank]) {
      await removeWorkspace(bank);
    }
  });
  await ask("move", second.value.cookieStoreId, 0);
  const order = (await ask("query", {})).value.map(c => c.name);
  Assert.less(
    order.indexOf("Bank"),
    order.indexOf("Office"),
    "move orders them"
  );

  const opened = await ask("open", OTHER_PAGE, store);
  Assert.equal(
    opened.value?.cookieStoreId,
    store,
    "the tab is in the container"
  );
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    work,
    "the tab opened in the Workspace's window"
  );
  Assert.ok(
    (await ask("byStore", store)).value.includes(opened.value.id),
    "a query by its store finds it"
  );

  const removed = await ask("remove", second.value.cookieStoreId);
  Assert.equal(removed.value?.name, "Bank", "remove answers the container");
  Assert.ok(!(await treeNodes())[bank], "the Workspace is deleted");
});

/**
 * A container's window is its isolated Workspace's own, so its page never
 * loads with the user's other sign-ins.
 */
add_task(async function a_containers_window_shows_its_workspace() {
  const { ask } = await containersExtension();
  const made = await ask("create", {
    name: "Work",
    color: "blue",
    icon: "briefcase",
  });
  const store = made.value.cookieStoreId;
  const work = workspaceNamed(await treeNodes(), "Work");
  const showing = () =>
    BrowserWindowTracker.orderedWindows.filter(
      win => SvalWindowWorkspace.of(win).id === work
    );
  Assert.equal(showing().length, 0, "no window shows the Workspace yet");

  Assert.deepEqual(
    await ask("openWindow", OTHER_PAGE, store),
    { value: [store] },
    "the extension is given its page, in the container"
  );
  const [win] = showing();
  Assert.ok(win && win !== window, "a new window shows the Workspace");
  atTaskEnd(async () => {
    await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    if ((await treeNodes())[work]) {
      await removeWorkspace(work);
    }
  });
  const jar = SvalWorkspaceJar.userContextIdFor(await treeNodes(), work);
  const pages = () =>
    win.gBrowser.tabs.filter(
      tab => tab.linkedBrowser.currentURI.spec === OTHER_PAGE
    );
  await pageReady(win.gBrowser.selectedBrowser, OTHER_PAGE);
  await within(win.SvalPanel.observer.settled(), 10_000, "its tabs settling");
  Assert.deepEqual(
    pages().map(tab => tab.userContextId),
    [jar],
    "its page is in the Workspace's jar"
  );

  const windows = BrowserWindowTracker.orderedWindows.length;
  await ask("openWindow", OTHER_PAGE, store);
  await TestUtils.waitForCondition(
    () => pages().length === 2,
    "a second page opening in the Workspace's window"
  );
  Assert.equal(
    BrowserWindowTracker.orderedWindows.length,
    windows,
    "with no window more"
  );
  Assert.ok(
    pages().every(tab => tab.userContextId === jar),
    "both in its jar"
  );
});

/**
 * The extension hears of a container made, changed or deleted, by itself
 * or by the user.
 */
add_task(async function the_extension_hears_of_each_change() {
  // A read of the tree notes the containers deleted before this extension
  // listens, which it would otherwise hear of at the first read after.
  await SvalPanel.refresh();
  const { ask } = await containersExtension();
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Heard",
    isolated: true,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await SvalPanel.refresh();
  await SvalPanel.engine.mutate({
    kind: "rename",
    id,
    name: "Heard again",
    now: Date.now(),
  });
  await SvalPanel.refresh();
  await removeWorkspace(id);
  await SvalPanel.refresh();
  let heard = [];
  await TestUtils.waitForCondition(async () => {
    heard = heard.concat((await ask("heard")).value);
    return heard.length >= 3;
  }, "the extension hears every change");
  Assert.deepEqual(heard, [
    ["onCreated", "Heard"],
    ["onUpdated", "Heard again"],
    ["onRemoved", "Heard again"],
  ]);
});

/** An isolated tab is no container: it reports its Workspace's store. */
add_task(async function an_isolated_tab_reports_its_workspaces_store() {
  const { ask } = await containersExtension();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, OTHER_PAGE),
    10_000,
    "the tab opening"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const id = SvalPanel.observer.nodeIdFor(tab);
  await isolateFromRow(id);
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  let isolated;
  await TestUtils.waitForCondition(() => {
    isolated = SvalPanel.observer.tabFor(id);
    return isolated && isolated.userContextId;
  }, "the tab is isolated");
  expectOpened(isolated);
  const shared = SvalWorkspaceJar.userContextIdFor(
    SvalPanel.nodes,
    SvalWindowWorkspace.of(window).id
  );
  Assert.deepEqual(
    (await ask("shownStore")).value,
    [shared ? `firefox-container-${shared}` : "firefox-default"],
    "the tab reports its Workspace's store"
  );
  const listed = (await ask("query", {})).value.map(c => c.cookieStoreId);
  Assert.ok(
    !listed.includes(`firefox-container-${isolated.userContextId}`),
    "and its jar is no container"
  );
});
