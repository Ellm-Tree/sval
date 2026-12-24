/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A tab copied from another is a node of its own, written to the Workspace
 * tree before the copy opens (`SvalTabBrowser.duplicateTab`); sharing its
 * original's node, the copy would be closed with it. Each task copies a tab
 * one of the ways Firefox does, or sets one tab's state from another's,
 * closes the original, and checks the copy stays as its own node, in the
 * window's own document through its own observer.
 */

const { SvalTabs } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTabs.sys.mjs"
);
const { childrenByParent } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { failEngineCalls, holdEngineCalls } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestFault.sys.mjs"
);
const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);

/* import-globals-from ../../sval-panel.js */

/**
 * A workspace of this task's in the window's own document, shown in the
 * window by its own switch, with the window's own observer filing into it.
 *
 * @returns {Promise<object>} `{ engine, workspace, observer }`.
 */
async function fixture() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const { engine } = SvalPanel;
  const workspace = await engine.mutate({
    kind: "addWorkspace",
    name: "Work",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();
  Assert.ok(
    await within(
      SvalWindowWorkspace.of(window).switchTo(workspace),
      10_000,
      "the switch to the task's workspace"
    ),
    "the window shows the task's workspace"
  );
  const { observer } = SvalPanel;
  await within(observer.settled(), 10_000, "observer settling");
  return { engine, workspace, observer };
}

/**
 * Opens `url` in a tab of `win` and waits for its load and its filing.
 *
 * @param {object} observer The observer on `win`.
 * @param {string} url
 * @param {DOMWindow} [win]
 */
async function openFiled(observer, url, win = window) {
  const tab = BrowserTestUtils.addTab(win.gBrowser, url);
  await within(
    BrowserTestUtils.browserLoaded(tab.linkedBrowser, false, url),
    10_000,
    "the tab's load"
  );
  await within(observer.settled(), 10_000, "observer settling");
  ok(taggedId(tab), "the tab is filed");
  return tab;
}

/**
 * Waits for `copy`'s state to have been restored into it, and for every
 * observer to have seen that.
 *
 * @param {object} copy A tab the session store is restoring.
 * @param {object[]} observers
 * @param {string} [event] What says the restore happened: `SSTabRestoring`
 *   for a tab left unloaded.
 */
async function restored(copy, observers, event = "SSTabRestored") {
  // A copy opens once its node is written, and can have restored by the
  // time its caller has it.
  if (event === "SSTabRestored") {
    await TestUtils.waitForCondition(
      () =>
        !copy.hasAttribute("pending") && !SvalSessionStore.isTabRestoring(copy),
      "the copy's restore"
    );
  } else {
    await within(
      BrowserTestUtils.waitForEvent(copy, event),
      10_000,
      "the copy's restore"
    );
  }
  for (const observer of observers) {
    await within(observer.settled(), 10_000, "observer settling");
  }
}

/**
 * Closes `original` and runs the orphan sweep a redraw runs, then checks
 * `copy` is still open, as a node of its own under `parent`.
 *
 * @param {object} options
 * @param {object} options.original The tab copied.
 * @param {object} options.copy Its copy.
 * @param {object[]} options.observers Every observer in the fixture.
 * @param {object} options.engine Their engine.
 * @param {string} options.parent Where the copy should be filed.
 */
async function closeOriginal({ original, copy, observers, engine, parent }) {
  const id = taggedId(original);
  Assert.notEqual(taggedId(copy), id, "the copy carries an id of its own");
  BrowserTestUtils.removeTab(original);
  for (const observer of observers) {
    await within(observer.settled(), 10_000, "observer settling");
  }
  const after = await nodes(engine);
  ok(!(id in after), "closing the original deleted its node");
  for (const observer of observers) {
    Assert.deepEqual(
      observer.closeOrphanTabs(after),
      [],
      "the orphan sweep closes nothing"
    );
  }
  ok(copy.documentGlobal.gBrowser.tabs.includes(copy), "the copy is open");
  const copyId = taggedId(copy);
  ok(copyId in after, "and is a node of the document");
  Assert.equal(
    after[copyId].placement.parent,
    parent,
    "filed beside where its original was"
  );
}

/** Duplicate, a copying drag in the strip, and Duplicate Tabs. */
add_task(async function a_duplicate_outlives_its_original() {
  const { engine, workspace, observer } = await fixture();
  const original = await openFiled(observer, "https://example.com/original");
  const later = await openFiled(observer, "https://example.com/later");

  const copy = await gBrowser.duplicateTab(original, true, {
    tabIndex: original._tPos + 1,
  });
  await restored(copy, [observer]);

  const ours = [taggedId(original), taggedId(copy), taggedId(later)];
  const order = childrenByParent(await nodes(engine))
    .get(workspace)
    .filter(id => ours.includes(id));
  Assert.deepEqual(order, ours, "the copy is filed right after its original");

  await closeOriginal({
    original,
    copy,
    observers: [observer],
    engine,
    parent: workspace,
  });
});

/**
 * A duplicate into another window: a copying drag onto it, or Back and
 * Forward middle-clicked into a new one. That window shows a workspace of
 * its own (spec §10.7), and the copy is filed there.
 */
add_task(async function a_duplicate_in_another_window_outlives_its_original() {
  const { engine, observer } = await fixture();
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  expectWorkspaceTabs(other);
  await within(other.SvalPanel.started, 20_000, "the other window's startup");
  const otherObserver = other.SvalPanel.observer;
  await within(otherObserver.settled(), 10_000, "otherObserver settling");
  const elsewhere = SvalWindowWorkspace.of(other).id;
  Assert.ok(elsewhere, "the other window shows a workspace");
  const original = await openFiled(observer, "https://example.com/original");

  const copy = await SvalSessionStore.duplicateTab(other, original);
  await restored(copy, [observer, otherObserver]);

  await closeOriginal({
    original,
    copy,
    observers: [observer, otherObserver],
    engine,
    parent: elsewhere,
  });
});

/**
 * A copy closed as soon as it opens takes only its own node with it, never
 * its original's: it opens carrying its own id.
 */
add_task(async function closing_a_fresh_copy_keeps_its_originals_node() {
  const { engine, observer } = await fixture();
  const original = await openFiled(observer, "https://example.com/original");
  const id = taggedId(original);
  const copy = await gBrowser.duplicateTab(original, true);
  Assert.ok(taggedId(copy), "the copy opens carrying an id");
  Assert.notEqual(taggedId(copy), id, "of its own");
  Assert.notEqual(
    SvalTabs.nodeIdOf(copy),
    id,
    "and never stands for its original's"
  );
  Assert.equal(observer.tabFor(id), original, "the node's tab is the original");
  BrowserTestUtils.removeTab(copy);
  await within(observer.settled(), 10_000, "observer settling");
  const after = await nodes(engine);
  ok(id in after, "the original keeps its node");
  Assert.deepEqual(observer.closeOrphanTabs(after), [], "and its tab");
});

/**
 * Another tab's state set onto a tab already filed, as `setTabState` does.
 * The tab keeps the node it had.
 */
add_task(async function a_tab_given_another_tabs_state_keeps_its_node() {
  const { engine, workspace, observer } = await fixture();
  const original = await openFiled(observer, "https://example.com/original");
  const copy = await openFiled(observer, "https://example.com/copy");
  const own = taggedId(copy);

  const restoring = restored(copy, [observer], "SSTabRestoring");
  SvalSessionStore.setTabState(copy, SvalSessionStore.getTabState(original));
  await restoring;
  Assert.equal(taggedId(copy), own, "the tab keeps its own node");

  await closeOriginal({
    original,
    copy,
    observers: [observer],
    engine,
    parent: workspace,
  });
});

/**
 * Undo Close Tab brings a closed tab back under its own id, and a duplicate
 * made of it before it closed is still a node of its own.
 */
add_task(async function a_reopened_tab_and_its_duplicate_are_two_nodes() {
  const { engine, workspace, observer } = await fixture();
  const original = await openFiled(observer, "https://example.com/original");
  const id = taggedId(original);
  const copy = await gBrowser.duplicateTab(original, true);
  await restored(copy, [observer]);

  await closeOriginal({
    original,
    copy,
    observers: [observer],
    engine,
    parent: workspace,
  });

  const reopened = SvalSessionStore.undoCloseTab(window, 0);
  await within(
    BrowserTestUtils.waitForEvent(reopened, "SSTabRestored"),
    10_000,
    "the reopened tab's restore"
  );
  await within(observer.settled(), 10_000, "observer settling");
  Assert.equal(taggedId(reopened), id, "the reopened tab has its id back");
  const after = await nodes(engine);
  ok(id in after, "and its node");
  ok(taggedId(copy) in after, "the duplicate keeps its own node");
  Assert.notEqual(taggedId(copy), id, "under an id of its own");
});

/**
 * A pass of lookups (`withTabLookups`) answers what each read alone answers:
 * a copy not yet given a node of its own stands for none, in this window or
 * another, and a tab carried to another window during the pass is found
 * there and no longer here.
 */
add_task(async function a_pass_of_lookups_answers_as_each_read_alone() {
  const { observer } = await fixture();
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  expectWorkspaceTabs(other);
  await within(other.SvalPanel.started, 20_000, "the other window's startup");
  await within(
    other.SvalPanel.observer.settled(),
    10_000,
    "the other window's observer settling"
  );
  const original = await openFiled(observer, "https://example.com/original");
  const second = await openFiled(observer, "https://example.com/second");
  const copy = await openFiled(observer, "https://example.com/copy");
  const carried = await openFiled(observer, "https://example.com/carried");
  await observer.unfile(copy);
  const id = taggedId(original);
  const secondId = taggedId(second);
  const carriedId = taggedId(carried);
  const alone = crypto.randomUUID();
  const elsewhereCopy = BrowserTestUtils.addTab(other.gBrowser, "about:blank");
  const elsewhereAlone = BrowserTestUtils.addTab(other.gBrowser, "about:blank");

  // Tagged as the session store tags a copy it makes.
  SvalSessionStore.setCustomTabValue(copy, SvalTabs.NODE_ID_KEY, id);
  SvalSessionStore.setCustomTabValue(
    elsewhereCopy,
    SvalTabs.NODE_ID_KEY,
    secondId
  );
  SvalSessionStore.setCustomTabValue(
    elsewhereAlone,
    SvalTabs.NODE_ID_KEY,
    alone
  );
  const tabs = [original, second, copy, elsewhereCopy, elsewhereAlone];
  const expected = [id, secondId, null, null, alone];
  Assert.deepEqual(
    tabs.map(tab => SvalTabs.nodeIdOf(tab)),
    expected,
    "each tab stands for its node, and each copy for none"
  );
  observer.withTabLookups(() => {
    Assert.deepEqual(
      tabs.map(tab => observer.nodeIdFor(tab)),
      expected,
      "and the pass answers the same"
    );
    Assert.equal(observer.tabFor(id), original, "the original holds its node");
    Assert.equal(observer.tabFor(alone), null, "a tab elsewhere is not here");

    Assert.equal(observer.tabFor(carriedId), carried, "a tab holds its node");
    const moved = other.gBrowser.adoptTab(carried);
    Assert.equal(
      observer.tabFor(carriedId),
      null,
      "and leaves the pass when carried to another window"
    );
    Assert.equal(
      observer.nodeIdFor(moved),
      carriedId,
      "where it stands for its node"
    );
  });

  await within(
    BrowserTestUtils.closeWindow(other),
    10_000,
    "the other window closing"
  );
});

/** The sign-in a task puts in a jar: one cookie of this name. */
const SIGN_IN = "sval-copy-sign-in";

/**
 * Signs in to `url`'s site in `jar`, with the sign-in gone when the task
 * ends wherever it was carried.
 *
 * @param {string} url
 * @param {number} jar
 */
function signIn(url, jar) {
  const host = new URL(url).hostname;
  Services.cookies.add(
    host,
    "/",
    SIGN_IN,
    "1",
    true,
    false,
    false,
    Date.now() + 3600 * 1000,
    { userContextId: jar },
    Ci.nsICookie.SAMESITE_LAX,
    Ci.nsICookie.SCHEME_HTTPS
  );
  atTaskEnd(() => {
    for (const cookie of Services.cookies.cookies) {
      if (cookie.name === SIGN_IN) {
        Services.cookies.remove(
          cookie.host,
          cookie.name,
          cookie.path,
          cookie.originAttributes
        );
      }
    }
  });
}

/** @returns {number[]} the jars holding the task's sign-in. */
function jarsSignedIn() {
  return Services.cookies.cookies
    .filter(cookie => cookie.name === SIGN_IN)
    .map(cookie => cookie.originAttributes.userContextId);
}

/**
 * @param {Function} [test] Takes an `addTab` operation.
 * @returns {Function} whether a `mutate` call's arguments add a tab node.
 */
function addsTab(test = () => true) {
  return ([op]) =>
    (op.kind === "addTab" && test(op)) ||
    (op.kind === "batch" &&
      op.ops.some(each => each.kind === "addTab" && test(each)));
}

/**
 * A copy of an isolated tab whose node the tree refuses opens nothing and
 * carries the original's sign-ins nowhere.
 */
add_task(async function a_refused_copy_of_an_isolated_tab_copies_no_sign_ins() {
  const { observer } = await fixture();
  const url = "https://example.com/isolated-original";
  const opened = await openFiled(observer, url);
  const id = taggedId(opened);
  await isolateFromRow(id);
  await within(observer.settled(), 10_000, "observer settling");
  let tab;
  await TestUtils.waitForCondition(() => {
    tab = observer.tabFor(id);
    return tab && tab.userContextId !== 0;
  }, "the tab reopening in a jar of its own");
  expectOpened(tab);
  const jar = tab.userContextId;
  signIn(url, jar);

  const fault = failEngineCalls(SvalPanel.engine, "mutate", {
    when: addsTab(op => op.id !== id),
    times: 1,
  });
  const count = gBrowser.tabs.length;
  const copy = await within(
    Promise.resolve(gBrowser.duplicateTab(tab, true)),
    10_000,
    "the copy"
  );
  if (copy) {
    expectOpened(copy);
  }
  await within(observer.settled(), 10_000, "observer settling");
  fault.mend();
  Assert.equal(gBrowser.tabs.length, count, "the refused copy opens nothing");
  Assert.deepEqual(jarsSignedIn(), [jar], "and carries no sign-in anywhere");
});

/**
 * A copy into a window showing an isolated workspace opens in that
 * workspace's jar and never in another.
 */
add_task(
  async function a_copy_into_an_isolated_workspace_never_loads_elsewhere() {
    const { engine, observer } = await fixture();
    const original = await openFiled(observer, "https://example.com/to-copy");
    const isolated = await engine.mutate({
      kind: "addWorkspace",
      name: "Isolated",
      isolated: true,
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    const other = await within(
      BrowserTestUtils.openNewBrowserWindow(),
      15_000,
      "a new window opening"
    );
    atTaskEnd(() =>
      within(BrowserTestUtils.closeWindow(other), 15_000, "the window closing")
    );
    expectWorkspaceTabs(other);
    await within(other.SvalPanel.started, 20_000, "its panel");
    await within(
      SvalWindowWorkspace.of(other).switchTo(isolated),
      10_000,
      "its switch to the isolated workspace"
    );
    await within(other.SvalPanel.observer.settled(), 10_000, "its observer");
    const jar = SvalWorkspaceJar.userContextIdFor(
      await nodes(engine),
      isolated
    );
    Assert.greater(jar, 0, "the workspace has a jar of its own");

    const jars = [];
    const onOpen = event => jars.push(event.target.userContextId);
    other.gBrowser.tabContainer.addEventListener("TabOpen", onOpen);
    atTaskEnd(() =>
      other.gBrowser.tabContainer.removeEventListener("TabOpen", onOpen)
    );
    await within(
      Promise.resolve(SvalSessionStore.duplicateTab(other, original)),
      10_000,
      "the copy"
    );
    await within(other.SvalPanel.observer.settled(), 10_000, "its observer");
    Assert.ok(jars.length, "the copy opens there");
    Assert.deepEqual(
      jars.filter(each => each !== jar),
      [],
      "only ever in the isolated workspace's jar"
    );
  }
);

/**
 * A copy into another window, whose original closes before the copy is
 * filed, is a node of its own: the closed original's id stays deleted.
 */
add_task(async function a_copy_never_brings_back_its_closed_originals_id() {
  const { engine, observer } = await fixture();
  const original = await openFiled(observer, "https://example.com/closing");
  const id = taggedId(original);
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 15_000, "the window closing")
  );
  expectWorkspaceTabs(other);
  await within(other.SvalPanel.started, 20_000, "its panel");
  await within(other.SvalPanel.observer.settled(), 10_000, "its observer");

  const copying = Promise.resolve(
    SvalSessionStore.duplicateTab(other, original)
  );
  BrowserTestUtils.removeTab(original);
  const copy = await within(copying, 10_000, "the copy");
  await within(observer.settled(), 10_000, "observer settling");
  await within(other.SvalPanel.observer.settled(), 10_000, "its observer");
  Assert.ok(copy && other.gBrowser.tabs.includes(copy), "the copy opens");
  const after = await nodes(engine);
  Assert.ok(!after[id], "the original's node stays deleted");
  Assert.notEqual(taggedId(copy), id, "and the copy carries an id of its own");
  Assert.ok(after[taggedId(copy)], "which the tree holds");
});

/** A copy the tree refuses opens nothing. */
add_task(async function a_refused_copy_opens_nothing() {
  const { observer } = await fixture();
  const original = await openFiled(observer, "https://example.com/refused");
  const fault = failEngineCalls(SvalPanel.engine, "mutate", {
    when: addsTab(),
    times: 1,
  });
  const count = gBrowser.tabs.length;
  Assert.equal(
    await within(gBrowser.duplicateTab(original, true), 10_000, "the copy"),
    null,
    "no copy is made"
  );
  fault.mend();
  Assert.equal(gBrowser.tabs.length, count, "and none opens");
});

/** A private window's copy opens once its node is written there. */
add_task(async function a_private_copy_opens_once_written() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  await within(win.SvalPanel.started, 20_000, "the private panel");
  const observer = win.SvalPanel.observer;
  const url = "https://example.com/private-original";
  const original = BrowserTestUtils.addTab(win.gBrowser, url);
  await within(
    BrowserTestUtils.browserLoaded(original.linkedBrowser, false, url),
    10_000,
    "the tab's load"
  );
  await within(observer.settled(), 10_000, "observer settling");
  Assert.ok(observer.nodeIdFor(original), "the tab is filed");
  const hold = holdEngineCalls(win.SvalPanel.engine, "mutate", {
    when: addsTab(),
  });
  atTaskEnd(() => {
    try {
      hold.release();
    } catch {}
  });
  const count = win.gBrowser.tabs.length;
  const copying = win.gBrowser.duplicateTab(original, true);
  await within(hold.held, 10_000, "the copy's node being written");
  Assert.equal(win.gBrowser.tabs.length, count, "no copy is open yet");
  hold.release();
  const copy = await within(copying, 10_000, "the copy");
  await within(observer.settled(), 10_000, "observer settling");
  const id = observer.nodeIdFor(copy);
  Assert.ok(
    id && id !== observer.nodeIdFor(original),
    "the copy is a node of its own"
  );
  Assert.ok(
    (await win.SvalPanel.engine.tree()).nodes[id],
    "in the private window's tree"
  );
});

/**
 * A copy of a page on this device, a file's, into a window showing a
 * workspace with another jar opens at that address there, under the one
 * node written for it.
 */
add_task(async function a_copy_of_a_local_page_into_another_jar_opens() {
  const { engine, observer } = await fixture();
  const path = tempPath("sval-copy", ".html");
  await IOUtils.writeUTF8(path, "<title>On this device</title>");
  const url = PathUtils.toFileURI(path);
  const original = await openFiled(observer, url);
  const isolated = await engine.mutate({
    kind: "addWorkspace",
    name: "Isolated",
    isolated: true,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 15_000, "the window closing")
  );
  expectWorkspaceTabs(other);
  await within(other.SvalPanel.started, 20_000, "its panel");
  await within(
    SvalWindowWorkspace.of(other).switchTo(isolated),
    10_000,
    "its switch to the isolated workspace"
  );
  await within(other.SvalPanel.observer.settled(), 10_000, "its observer");

  const copy = await within(
    SvalSessionStore.duplicateTab(other, original),
    10_000,
    "the copy"
  );
  Assert.ok(copy && other.gBrowser.tabs.includes(copy), "the copy opens");
  await within(other.SvalPanel.observer.settled(), 10_000, "its observer");
  const all = await nodes(engine);
  const here = Object.keys(all).filter(
    id => all[id].content?.url === url && all[id].placement?.parent === isolated
  );
  Assert.equal(here.length, 1, "the tree holds one node for it there");
  Assert.equal(
    other.SvalPanel.observer.nodeIdFor(copy),
    here[0],
    "which the copy stands for"
  );
  Assert.equal(SvalTabs.openingUrl(copy), url, "at the file's address");
});

/**
 * Duplicate from a private window's row menu makes one copy: one more tab
 * and one more row.
 */
add_task(async function a_private_rows_duplicate_makes_one_copy() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  await within(win.SvalPanel.started, 20_000, "the private panel");
  const panel = win.SvalPanel;
  const observer = panel.observer;
  const url = "https://example.com/private-row-original";
  const original = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, url),
    10_000,
    "the original"
  );
  await within(observer.settled(), 10_000, "observer settling");
  const id = observer.nodeIdFor(original);
  Assert.ok(id, "the tab is filed");
  await TestUtils.waitForCondition(
    () => panel._rowFor(id),
    "the original's row"
  );
  const tabs = win.gBrowser.tabs.length;
  const rows = panel._rows.length;
  const opened = BrowserTestUtils.waitForEvent(
    win.gBrowser.tabContainer,
    "TabOpen"
  );
  await panel.run("duplicate", panel._rowFor(id));
  const { target: copy } = await within(opened, 10_000, "the copy opening");
  expectOpened(copy);
  await within(
    BrowserTestUtils.browserLoaded(copy.linkedBrowser, false, url),
    10_000,
    "the copy's load"
  );
  await within(observer.settled(), 10_000, "observer settling");
  await panel.refresh();
  Assert.equal(win.gBrowser.tabs.length, tabs + 1, "one more tab");
  Assert.equal(panel._rows.length, rows + 1, "one more row");
  const nodes = (await panel.engine.tree()).nodes;
  const copies = Object.values(nodes).filter(
    node => node.kind === "tab" && node.content?.url === url
  );
  Assert.equal(copies.length, 2, "the original and one copy in the tree");
});
