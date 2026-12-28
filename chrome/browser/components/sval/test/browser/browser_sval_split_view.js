/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * Split view in a real window (split-view spec §6, §9, §10): what the user
 * sees in the content area and the panel after acting through Firefox's own
 * split UI, and that the tree, which the next launch and every other device
 * read, holds the same splits. The writes themselves are
 * `test/xpcshell/test_sval_splits.js`'s.
 */

const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);
const SvalPanelModel = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const SvalTree = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);

/** A page with one link, to PAGE. */
const LINK_PAGE =
  "data:text/html,<title>Links</title>" +
  encodeURIComponent(`<a id="link" href="${PAGE}">A page</a>`);

/** The workspace the window shows between tasks. */
let home = null;

/**
 * The window's own panel, engine and tab observer, showing a workspace of
 * this file's own, so the tabs a task counts are this file's and what is
 * asserted is the real panel and observer.
 */
add_setup(async function () {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  home = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Home",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();
  Assert.ok(
    await within(
      SvalWindowWorkspace.of(window).switchTo(home),
      10_000,
      "the switch to Home"
    ),
    "the window shows this file's workspace"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "the observer filing the switch's tabs"
  );

  registerCleanupFunction(() => {
    // Firefox records the first split it shows, as its own tests clear.
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed");
    gBrowser.defaultUserContextId = 0;
  });
});

/**
 * Deletes the nodes of `ids` when the task ends. The harness takes a task's
 * tabs out of the window without closing them as a person does, so their
 * nodes stay, and the next switch home would bring them back.
 *
 * @param {Function} ids Answers the node ids, once the task has them.
 */
function forgetAtTaskEnd(ids) {
  atTaskEnd(async () => {
    const nodes = await settledNodes();
    const ops = ids()
      .filter(id => id && nodes[id])
      .map(id => ({ kind: "remove", id }));
    if (ops.length) {
      await SvalPanel.engine.mutate({ kind: "batch", ops, now: Date.now() });
    }
  });
}

/** @returns {Promise<object>} the tree's nodes once the window is quiet. */
async function settledNodes() {
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  return (await SvalPanel.engine.tree()).nodes ?? {};
}

/**
 * The split nodes of the tree, each as the node ids of its tabs in pane order.
 *
 * @param {object} nodes
 * @returns {string[][]}
 */
function treeSplits(nodes) {
  const byParent = SvalTree.childrenByParent(nodes);
  return Object.keys(nodes)
    .filter(id => nodes[id].kind === SvalTree.SPLIT)
    .map(id => byParent.get(id) ?? []);
}

/** @returns {string[][]} the window's splits, by node id. */
function windowSplits() {
  return gBrowser.splitViews
    .map(split => split.tabs.map(tab => SvalPanel.observer.nodeIdFor(tab)))
    .filter(ids => ids.length);
}

/**
 * Waits until the tree and the window hold the same splits, `expected`, of
 * the tabs this window holds. An earlier task's tabs leave the window with
 * the harness's cleanup and their nodes may stay.
 *
 * @param {string[][]} expected
 * @param {string} what
 */
async function untilSplits(expected, what) {
  const key = list => JSON.stringify(list.map(ids => ids.join(" ")).sort());
  const held = id =>
    gBrowser.tabs.some(tab => SvalPanel.observer.nodeIdFor(tab) === id);
  await TestUtils.waitForCondition(async () => {
    const nodes = await settledNodes();
    return (
      key(treeSplits(nodes).filter(panes => panes.some(held))) ===
        key(expected) && key(windowSplits()) === key(expected)
    );
  }, what);
}

/**
 * @returns {string[]} the node ids the panel draws, each pane of a split's
 *   row in its place.
 */
function drawnTabIds() {
  return Array.from(
    SvalPanel._els.tree.querySelectorAll(
      ".sval-row:not(.sval-row-leaving), .sval-split-pane"
    ),
    element => element.dataset.nodeId
  );
}

/** @returns {Element[]} the content area's panels on screen, left to right. */
function panesOnScreen() {
  return Array.from(
    gBrowser.tabpanels.querySelectorAll(".split-view-panel-active")
  ).sort(
    (a, b) => a.getBoundingClientRect().left - b.getBoundingClientRect().left
  );
}

/** @returns {number} the splitters on screen. */
function splittersOnScreen() {
  return Array.from(
    gBrowser.tabpanels.querySelectorAll(".split-view-splitter")
  ).filter(splitter => BrowserTestUtils.isVisible(splitter)).length;
}

/**
 * Opens `count` tabs on test pages in the workspace the window shows.
 *
 * @param {number} count
 * @returns {Promise<{tabs: object[], ids: string[]}>}
 */
async function openTabs(count) {
  const tabs = [];
  for (let i = 0; i < count; i++) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(
          gBrowser,
          // A page of its own origin, as a restore reopens no top-level data:.
          `${PAGE}?pane=${i}`
        ),
        10_000,
        "a tab opening"
      )
    );
  }
  await settledNodes();
  const ids = tabs.map(tab => SvalPanel.observer.nodeIdFor(tab));
  forgetAtTaskEnd(() => ids);
  return { tabs, ids };
}

/**
 * Writes a split of `ids` into the tree, as another device's pass or an
 * import brings one in, and redraws as a pass does.
 *
 * @param {string[]} ids Tab ids in the workspace the window shows.
 * @returns {Promise<string>} the split's id.
 */
async function splitInTree(ids) {
  const nodes = await settledNodes();
  const split = crypto.randomUUID();
  const parent = nodes[ids[0]].placement.parent;
  const ops = [
    { kind: "addSplit", parent, id: split, before: null, after: ids[0] },
  ];
  let last = null;
  for (const id of ids) {
    ops.push({
      kind: "moveNode",
      id,
      newParent: split,
      before: last,
      after: null,
    });
    last = id;
  }
  await SvalPanel.engine.mutate({ kind: "batch", ops, now: Date.now() });
  await SvalPanel.refresh();
  return split;
}

/**
 * A second workspace, removed when the task ends with the window back home.
 *
 * @param {object} [options]
 * @param {boolean} [options.isolated]
 * @returns {Promise<string>}
 */
async function otherWorkspace({ isolated = false } = {}) {
  // Switching back materialises the workspace's tabs again.
  expectWorkspaceTabs();
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Elsewhere",
    isolated,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(home);
    await within(
      SvalPanel.observer.settled(),
      10_000,
      "SvalPanel.observer settling"
    );
    if ((await SvalPanel.engine.tree()).nodes?.[id]) {
      await removeWorkspace(id);
    }
    await SvalPanel.refresh();
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * Opens the content area's context menu on the link in `browser`'s page.
 *
 * @param {object} browser The page's browser.
 * @returns {Promise<{menu: Element, item: Element}>} the menu and its "Open
 *   Link in Split View".
 */
async function linkMenu(browser) {
  const menu = document.getElementById("contentAreaContextMenu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#link",
    { type: "contextmenu", button: 2 },
    browser
  );
  await within(shown, 10_000, "the link's context menu");
  return { menu, item: document.getElementById("context-openlinkinsplitview") };
}

/**
 * Opens the content area's context menu on PAGE's link and splits it.
 *
 * @param {object} browser The page's browser.
 * @returns {Promise<object>} the link's tab.
 */
async function openLinkInSplitView(browser) {
  const { menu, item } = await linkMenu(browser);
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, PAGE, true);
  Assert.ok(!item.hidden, "the link menu offers Open Link in Split View");
  menu.activateItem(item);
  return within(opened, 10_000, "the link's tab opening");
}

add_task(async function a_link_opened_in_split_view_shows_beside_its_page() {
  const page = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, LINK_PAGE),
    10_000,
    "the page opening"
  );
  const link = await openLinkInSplitView(page.linkedBrowser);
  const [pageId, linkId] = [page, link].map(tab =>
    SvalPanel.observer.nodeIdFor(tab)
  );
  forgetAtTaskEnd(() => [pageId, linkId]);

  await untilSplits([[pageId, linkId]], "the page and the link are a split");
  Assert.equal(
    panesOnScreen().length,
    2,
    "two pages are on screen, side by side"
  );
  Assert.equal(splittersOnScreen(), 1, "with a divider between them");
  Assert.deepEqual(
    drawnTabIds().filter(id => id === pageId || id === linkId),
    [pageId, linkId],
    "the panel shows both pages, in pane order"
  );
});

add_task(async function a_link_in_a_split_opens_as_its_next_pane() {
  const page = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, LINK_PAGE),
    10_000,
    "the page opening"
  );
  const {
    ids: [otherId],
  } = await openTabs(1);
  const pageId = SvalPanel.observer.nodeIdFor(page);
  const panes = [pageId, otherId];
  forgetAtTaskEnd(() => panes);
  await splitInTree(panes);
  await untilSplits([panes], "the page is in a split of two");
  await selectTab(page);

  for (const count of [3, 4]) {
    const link = await openLinkInSplitView(page.linkedBrowser);
    panes.push(SvalPanel.observer.nodeIdFor(link));
    await untilSplits([panes], `the link joins the split as pane ${count}`);
    Assert.equal(gBrowser.selectedTab, link, "the link's pane is active");
  }

  const { menu, item } = await linkMenu(page.linkedBrowser);
  Assert.ok(item.hidden, "a full split offers no Open Link in Split View");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the menu closing");
});

add_task(async function every_pane_shows_its_footer() {
  const { tabs, ids } = await openTabs(2);
  await splitInTree(ids);
  await untilSplits([ids], "the split is shown");
  const footerOf = tab =>
    gBrowser.getPanel(tab.linkedBrowser).querySelector("split-view-footer");
  await waitForCondition(
    () => tabs.every(tab => footerOf(tab)),
    "each pane has its footer"
  );
  for (const tab of tabs) {
    Assert.ok(
      BrowserTestUtils.isVisible(footerOf(tab)),
      `the ${tab.selected ? "active" : "other"} pane shows its footer`
    );
    Assert.ok(
      edgesMeet(
        tab.linkedBrowser.getBoundingClientRect().bottom,
        footerOf(tab).getBoundingClientRect().top
      ),
      "and its page ends where the footer starts"
    );
  }
  const [active, other] = tabs[0].selected ? tabs : tabs.toReversed();
  const bar = tab => getComputedStyle(footerOf(tab), "::before").content;
  const underline = tab =>
    getComputedStyle(footerOf(tab).querySelector(".split-view-uri"))
      .backgroundImage;
  Assert.notEqual(bar(active), "none", "the active pane's footer has its bar");
  Assert.equal(bar(other), "none", "the other pane's has none");
  Assert.notEqual(
    underline(active),
    "none",
    "the active pane's address is underlined"
  );
  Assert.equal(underline(other), "none", "the other pane's is not");
  Assert.notEqual(
    getComputedStyle(footerOf(active)).backgroundImage,
    getComputedStyle(footerOf(other)).backgroundImage,
    "and the active pane's footer wears a colour of its own"
  );

  // A light Workspace's window has dark text whichever theme pages take.
  SvalPanel.previewColor({ color: "yellow", transparency: 0 });
  atTaskEnd(() => SvalPanel.previewColor(null));
  const address = footerOf(other).querySelector(".split-view-uri");
  const inks = [];
  for (const [scheme, override] of [
    ["dark", 0],
    ["light", 1],
  ]) {
    await SpecialPowers.pushPrefEnv({
      set: [["layout.css.prefers-color-scheme.content-override", override]],
    });
    await waitForCondition(
      () =>
        window.matchMedia(`(prefers-color-scheme: ${scheme})`).matches &&
        document.documentElement.getAttribute("data-sval-ink") === "dark",
      `the yellow window has dark text in the ${scheme} theme`
    );
    inks.push(getComputedStyle(address).color);
    await SpecialPowers.popPrefEnv();
  }
  Assert.equal(
    inks[0],
    inks[1],
    "the other pane's address keeps the window's dark text in either theme"
  );
});

add_task(async function two_splits_made_as_their_tabs_open_both_stay() {
  // As Firefox's own callers do, splitting tabs whose filing is still
  // queued, with one split's write still to come when the next is made.
  const tabs = [1, 2, 3, 4].map(i =>
    BrowserTestUtils.addTab(
      gBrowser,
      `data:text/html,<title>Quick ${i}</title>`
    )
  );
  gBrowser.addTabSplitView([tabs[0], tabs[2]]);
  gBrowser.addTabSplitView([tabs[1], tabs[3]]);
  await settledNodes();
  const id = tab => SvalPanel.observer.nodeIdFor(tab);
  const ids = tabs.map(id);
  forgetAtTaskEnd(() => ids);
  await untilSplits(
    [
      [id(tabs[0]), id(tabs[2])],
      [id(tabs[1]), id(tabs[3])],
    ],
    "both splits are on screen and in the tree"
  );
});

add_task(async function reverse_and_separate_from_the_split_menu() {
  const { tabs, ids } = await openTabs(2);
  await splitInTree(ids);
  await untilSplits([ids], "the split is shown");
  await within(
    BrowserTestUtils.switchTab(gBrowser, tabs[0]),
    10_000,
    "the tab switch"
  );

  document.getElementById("splitViewCmd_reverseTabs").doCommand();
  await untilSplits([ids.toReversed()], "Reverse swaps the panes");
  Assert.deepEqual(
    panesOnScreen().map(panel =>
      gBrowser.getTabForBrowser(panel.querySelector("browser"))
    ),
    tabs.toReversed(),
    "on screen too"
  );

  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await untilSplits([], "Separate leaves no split");
  const nodes = await settledNodes();
  for (const id of ids) {
    Assert.equal(
      nodes[id]?.placement.parent,
      home,
      "each page is an ordinary tab of the workspace"
    );
  }
  Assert.ok(
    !gBrowser.tabpanels.hasAttribute("splitview"),
    "and one page fills the content area"
  );
});

add_task(async function separate_leaves_the_tabs_where_the_split_was() {
  const { tabs, ids } = await openTabs(4);
  const [, b, c] = ids;
  // A split of the middle two, between the first tab and the last.
  const nodes = await settledNodes();
  const split = crypto.randomUUID();
  await SvalPanel.engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      { kind: "addSplit", parent: home, id: split, before: ids[0], after: b },
      { kind: "moveNode", id: b, newParent: split, before: null, after: null },
      { kind: "moveNode", id: c, newParent: split, before: b, after: null },
    ],
  });
  Assert.equal(nodes[ids[0]].placement.parent, home, "in the workspace");
  await SvalPanel.refresh();
  await untilSplits([[b, c]], "the split is shown");
  await within(
    BrowserTestUtils.switchTab(gBrowser, tabs[1]),
    10_000,
    "the tab switch"
  );
  const order = all =>
    SvalTree.childrenByParent(all)
      .get(home)
      .filter(id => ids.includes(id) || id === split);
  Assert.deepEqual(
    order(await settledNodes()),
    [ids[0], split, ids[3]],
    "the split stands between the first tab and the last"
  );

  document.getElementById("splitViewCmd_reverseTabs").doCommand();
  await untilSplits([[c, b]], "Reverse swaps the panes");
  Assert.deepEqual(
    order(await settledNodes()),
    [ids[0], split, ids[3]],
    "and the split stays where it stood"
  );

  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await untilSplits([], "Separate leaves no split");
  Assert.deepEqual(
    order(await settledNodes()),
    [ids[0], c, b, ids[3]],
    "its tabs stand where it stood, in its order"
  );
  Assert.deepEqual(
    drawnTabIds().filter(id => ids.includes(id)),
    [ids[0], c, b, ids[3]],
    "and the panel draws them there"
  );
  Assert.deepEqual(
    gBrowser.tabs.filter(tab => tabs.includes(tab)),
    [tabs[0], tabs[2], tabs[1], tabs[3]],
    "as the window holds them"
  );
});

add_task(async function separate_in_a_group_leaves_the_tabs_in_it() {
  const { tabs, ids } = await openTabs(4);
  const group = crypto.randomUUID();
  const split = crypto.randomUUID();
  const [a, b, c, d] = ids;
  await SvalPanel.engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      {
        kind: "addGroup",
        parent: home,
        name: "G",
        id: group,
        before: a,
        after: null,
      },
      { kind: "moveNode", id: a, newParent: group, before: null, after: null },
      { kind: "addSplit", parent: group, id: split, before: a, after: null },
      { kind: "moveNode", id: b, newParent: split, before: null, after: null },
      { kind: "moveNode", id: c, newParent: split, before: b, after: null },
      { kind: "moveNode", id: d, newParent: group, before: split, after: null },
    ],
  });
  forgetAtTaskEnd(() => [group]);
  await SvalPanel.refresh();
  await untilSplits([[b, c]], "the split is shown");
  await within(
    BrowserTestUtils.switchTab(gBrowser, tabs[1]),
    10_000,
    "the tab switch"
  );
  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await untilSplits([], "Separate leaves no split");
  const nodes = await settledNodes();
  Assert.deepEqual(
    SvalTree.childrenByParent(nodes).get(group),
    ids,
    "its tabs stand in the group where it stood, in its order"
  );
  Assert.deepEqual(
    drawnTabIds().filter(id => ids.includes(id)),
    ids,
    "and the panel draws them there"
  );
});

add_task(async function a_split_made_in_a_group_stays_in_it() {
  const { tabs, ids } = await openTabs(4);
  const group = crypto.randomUUID();
  const [a, b, c, d] = ids;
  await SvalPanel.engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      {
        kind: "addGroup",
        parent: home,
        name: "G",
        id: group,
        before: a,
        after: null,
      },
      { kind: "moveNode", id: a, newParent: group, before: null, after: null },
      { kind: "moveNode", id: b, newParent: group, before: a, after: null },
      { kind: "moveNode", id: c, newParent: group, before: b, after: null },
    ],
  });
  forgetAtTaskEnd(() => [group]);
  await SvalPanel.refresh();
  await settledNodes();
  await within(
    BrowserTestUtils.switchTab(gBrowser, tabs[1]),
    10_000,
    "the tab switch"
  );
  document.getElementById("Browser:AddTabSplitView").doCommand();
  await TestUtils.waitForCondition(
    () => tabs[1].splitview?.tabs.length === 2,
    "the picker beside the tab"
  );
  const picker = tabs[1].splitview.tabs[1];
  expectOpened(picker);
  await committed(picker.linkedBrowser, "about:opentabs");
  tabs[1].splitview.replaceTab(picker, tabs[3]);
  await untilSplits([[b, d]], "the picked tab takes the pane");
  let nodes = await settledNodes();
  const split = nodes[b].placement.parent;
  Assert.deepEqual(
    SvalTree.childrenByParent(nodes).get(group),
    [a, split, c],
    "the split stands in the group where the tab stood"
  );

  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await untilSplits([], "Separate leaves no split");
  nodes = await settledNodes();
  Assert.deepEqual(
    SvalTree.childrenByParent(nodes).get(group),
    [a, b, d, c],
    "and its tabs stand there once separated"
  );
});

add_task(async function a_split_a_workspace_brings_separates_in_place() {
  const ws = await otherWorkspace();
  const group = crypto.randomUUID();
  const split = crypto.randomUUID();
  const ids = [1, 2, 3, 4, 5].map(() => crypto.randomUUID());
  const url = i => `${PAGE}?seeded=${i}`;
  const add = (id, i, parent, before) => ({
    kind: "addTab",
    parent,
    name: `Seeded ${i}`,
    url: url(i),
    id,
    before,
    after: null,
  });
  await SvalPanel.engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      {
        kind: "addGroup",
        parent: ws,
        name: "G",
        id: group,
        before: null,
        after: null,
      },
      { kind: "addSplit", parent: group, id: split, before: null, after: null },
      add(ids[0], 0, split, null),
      add(ids[1], 1, split, ids[0]),
      add(ids[2], 2, group, split),
      add(ids[3], 3, ws, group),
      add(ids[4], 4, ws, ids[3]),
    ],
  });
  await SvalWindowWorkspace.of(window).switchTo(ws);
  await settledNodes();
  const tabOf = id =>
    gBrowser.tabs.find(tab => SvalPanel.observer.nodeIdFor(tab) === id);
  await TestUtils.waitForCondition(
    () => tabOf(ids[0])?.splitview?.tabs.length === 2,
    "the workspace's split shown"
  );
  await selectTab(tabOf(ids[0]));
  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await TestUtils.waitForCondition(
    () => !tabOf(ids[0])?.splitview,
    "Separate taking the tabs apart"
  );
  const nodes = await settledNodes();
  const byParent = SvalTree.childrenByParent(nodes);
  Assert.deepEqual(
    byParent.get(group),
    ids.slice(0, 3),
    "its tabs stand in the group where it stood"
  );
  Assert.deepEqual(
    byParent.get(ws),
    [group, ids[3], ids[4]],
    "and the workspace's order holds"
  );
});

add_task(async function reverse_then_separate_at_once_keeps_the_place() {
  const { tabs, ids } = await openTabs(4);
  const [a, b, c, d] = ids;
  const split = crypto.randomUUID();
  await SvalPanel.engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      { kind: "addSplit", parent: home, id: split, before: a, after: b },
      { kind: "moveNode", id: b, newParent: split, before: null, after: null },
      { kind: "moveNode", id: c, newParent: split, before: b, after: null },
    ],
  });
  await SvalPanel.refresh();
  await untilSplits([[b, c]], "the split is shown");
  await selectTab(tabs[1]);
  document.getElementById("splitViewCmd_reverseTabs").doCommand();
  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await untilSplits([], "Separate leaves no split");
  Assert.deepEqual(
    SvalTree.childrenByParent(await settledNodes())
      .get(home)
      .filter(id => ids.includes(id)),
    [a, c, b, d],
    "its tabs stand where it stood, turned round"
  );
});

add_task(async function a_picked_split_separates_where_it_stood() {
  const { tabs, ids } = await openTabs(5);
  await within(
    BrowserTestUtils.switchTab(gBrowser, tabs[2]),
    10_000,
    "the tab switch"
  );
  document.getElementById("Browser:AddTabSplitView").doCommand();
  await TestUtils.waitForCondition(
    () => tabs[2].splitview?.tabs.length === 2,
    "the picker beside the tab"
  );
  const picker = tabs[2].splitview.tabs[1];
  expectOpened(picker);
  await committed(picker.linkedBrowser, "about:opentabs");
  // As the picker does with the tab the user picks, here one above.
  tabs[2].splitview.replaceTab(picker, tabs[0]);
  await untilSplits([[ids[2], ids[0]]], "the picked tab takes the pane");
  const order = all =>
    SvalTree.childrenByParent(all)
      .get(home)
      .filter(id => ids.includes(id));
  Assert.deepEqual(
    order(await settledNodes()),
    [ids[1], ids[3], ids[4]],
    "the split's tabs are in it"
  );

  document.getElementById("splitViewCmd_reverseTabs").doCommand();
  await untilSplits([[ids[0], ids[2]]], "Reverse swaps the panes");
  document.getElementById("splitViewCmd_separateTabs").doCommand();
  await untilSplits([], "Separate leaves no split");
  Assert.deepEqual(
    order(await settledNodes()),
    [ids[1], ids[0], ids[2], ids[3], ids[4]],
    "its tabs stand where it stood, in its order"
  );
  Assert.deepEqual(
    drawnTabIds().filter(id => ids.includes(id)),
    [ids[1], ids[0], ids[2], ids[3], ids[4]],
    "and the panel draws them there"
  );
});

add_task(async function the_picker_lists_the_tab_used_last_first() {
  const { tabs } = await openTabs(4);
  const [a, b, c, d] = tabs;
  for (const tab of [c, a, d]) {
    await selectTab(tab);
  }
  document.getElementById("Browser:AddTabSplitView").doCommand();
  await TestUtils.waitForCondition(
    () => d.splitview?.tabs.length === 2,
    "the picker beside the tab"
  );
  const picker = d.splitview.tabs[1];
  expectOpened(picker);
  await committed(picker.linkedBrowser, "about:opentabs");

  const listed = () =>
    Array.from(
      picker.linkedBrowser.contentDocument?.querySelector("splitview-opentabs")
        ?.sidebarTabList?.rowEls ?? [],
      row => row.tabElement
    ).filter(tab => tabs.includes(tab));
  await TestUtils.waitForCondition(
    () => listed().length === 3,
    "the picker lists the other tabs"
  );
  Assert.deepEqual(
    listed().map(tab => tabs.indexOf(tab)),
    [a, c, b].map(tab => tabs.indexOf(tab)),
    "the tabs stand in the order they were last used"
  );

  BrowserTestUtils.removeTab(picker);
  await untilSplits([], "closing the picker leaves no split");
});

add_task(async function closing_one_pane_of_two_leaves_one_page() {
  const { tabs, ids } = await openTabs(2);
  await splitInTree(ids);
  await untilSplits([ids], "the split is shown");

  BrowserTestUtils.removeTab(tabs[0]);
  await untilSplits([], "the split is gone");
  const nodes = await settledNodes();
  Assert.ok(!nodes[ids[0]], "the closed pane's tab is closed");
  Assert.equal(
    nodes[ids[1]].placement.parent,
    home,
    "the other is an ordinary tab"
  );
  Assert.ok(drawnIds().includes(ids[1]), "with a row of its own");
});

/**
 * A pane Firefox's recently-closed list hands back is one tab again, under
 * its own node: the tree and the window agree on the split it is in, and no
 * second node holds its page.
 */
add_task(async function a_reopened_pane_comes_back_once_in_one_split() {
  const { tabs, ids } = await openTabs(3);
  await splitInTree(ids);
  await untilSplits([ids], "the split of three is shown");

  const closedBefore = SvalSessionStore.getClosedTabCountForWindow(window);
  BrowserTestUtils.removeTab(tabs[1]);
  await untilSplits([[ids[0], ids[2]]], "the split of two is left");
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(window) > closedBefore,
    "Firefox keeps the closed pane"
  );

  const reopened = SvalSessionStore.undoCloseTab(window, 0);
  await within(
    BrowserTestUtils.waitForEvent(reopened, "SSTabRestored"),
    10_000,
    "the reopened pane's restore"
  );
  expectOpened(reopened);
  const nodes = await settledNodes();
  Assert.equal(
    SvalPanel.observer.nodeIdFor(reopened),
    ids[1],
    "it comes back as its own node"
  );
  const url = nodes[ids[1]]?.content?.url;
  Assert.equal(
    Object.values(nodes).filter(node => node.content?.url === url).length,
    1,
    "one node holds its page"
  );
  const key = list => JSON.stringify(list.map(p => p.join(" ")).sort());
  const held = id =>
    gBrowser.tabs.some(tab => SvalPanel.observer.nodeIdFor(tab) === id);
  await TestUtils.waitForCondition(
    async () =>
      key(treeSplits(await settledNodes()).filter(p => p.some(held))) ===
      key(windowSplits()),
    "the tree and the window hold the same splits"
  );
});

/**
 * A pane another tab replaces closes as a pane the user closes does, so
 * Undo Close Tab brings its page back.
 */
add_task(async function a_replaced_pane_comes_back_with_undo_close_tab() {
  const { tabs, ids } = await openTabs(3);
  await splitInTree([ids[0], ids[1]]);
  await untilSplits([[ids[0], ids[1]]], "the split is shown");

  const closedBefore = SvalSessionStore.getClosedTabCountForWindow(window);
  tabs[0].splitview.replaceTab(tabs[1], tabs[2]);
  await untilSplits([[ids[0], ids[2]]], "the other tab takes the pane");
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(window) > closedBefore,
    "Firefox keeps the replaced pane"
  );

  const reopened = SvalSessionStore.undoCloseTab(window, 0);
  await within(
    BrowserTestUtils.waitForEvent(reopened, "SSTabRestored"),
    10_000,
    "the reopened pane's restore"
  );
  expectOpened(reopened);
  const nodes = await settledNodes();
  Assert.equal(
    reopened.linkedBrowser.currentURI.spec,
    `${PAGE}?pane=1`,
    "the replaced pane's page comes back"
  );
  const id = SvalPanel.observer.nodeIdFor(reopened);
  forgetAtTaskEnd(() => [id]);
  Assert.ok(nodes[id], "in the Workspace");
});

/**
 * Reopens the tab closed last, as Reopen Last Closed Tab and its key do.
 *
 * @returns {Promise<object>} the reopened tab, filed.
 */
async function reopenLastClosed() {
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  document
    .getElementById("History:RestoreLastClosedTabOrWindowOrSession")
    .doCommand();
  const { target: tab } = await within(opened, 10_000, "the tab reopening");
  expectOpened(tab);
  await settledNodes();
  return tab;
}

/**
 * Waits for Firefox to record `tab`'s close in its recently-closed list.
 *
 * @param {number} before The window's closed tab count before the close.
 */
async function closeRecorded(before) {
  await TestUtils.waitForCondition(
    () => SvalSessionStore.getClosedTabCountForWindow(window) > before,
    "Firefox keeps the closed tab"
  );
}

add_task(async function a_reopened_pane_of_two_makes_its_split_again() {
  const { tabs, ids } = await openTabs(2);
  const split = await splitInTree(ids);
  await SvalPanel.engine.mutate({
    kind: "setContent",
    id: split,
    name: "Research",
    shares: [30, 70],
    now: Date.now(),
  });
  await SvalPanel.refresh();
  await untilSplits([ids], "the split of two is shown");

  const before = SvalSessionStore.getClosedTabCountForWindow(window);
  BrowserTestUtils.removeTab(tabs[1]);
  await untilSplits([], "closing one pane of two ends the split");
  await closeRecorded(before);

  const reopened = await reopenLastClosed();
  Assert.equal(
    SvalPanel.observer.nodeIdFor(reopened),
    ids[1],
    "the tab comes back as its own node"
  );
  await untilSplits([ids], "and makes the split again, in its order");
  const nodes = await settledNodes();
  const made = nodes[nodes[ids[0]].placement.parent];
  Assert.equal(made.content.name, "Research", "with its name");
  Assert.deepEqual(made.content.shares, [30, 70], "and its widths");
  forgetAtTaskEnd(() => [nodes[ids[0]].placement.parent]);
});

add_task(async function a_closed_split_comes_back_one_reopen_at_a_time() {
  const { tabs, ids } = await openTabs(3);
  const split = await splitInTree(ids);
  await untilSplits([ids], "the split of three is shown");

  const before = SvalSessionStore.getClosedTabCountForWindow(window);
  await within(SvalPanel.closeSplit(split), 10_000, "Close All");
  // The tabs unload while the Undo message shows, as a person waits it out.
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !tab.linkedPanel),
    "the closed tabs unloading behind the message"
  );
  await within(SvalPanel.undo.commit(), 10_000, "the close being made");
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !tab.isConnected),
    "every pane's tab closing"
  );
  await closeRecorded(before + 2);
  for (const { state } of SvalSessionStore.getClosedTabDataForWindow(
    window
  ).slice(0, 3)) {
    Assert.ok(
      state.extData?.["sval-former-split"],
      "each closed tab keeps its split"
    );
  }

  const first = SvalPanel.observer.nodeIdFor(await reopenLastClosed());
  await reopenLastClosed();
  const nodes = await settledNodes();
  const back = ids.filter(id => nodes[id]);
  Assert.ok(back.includes(first), "each reopen brings a pane back");
  await untilSplits([back], "the second makes a split of the two");
  await reopenLastClosed();
  await untilSplits([ids], "the third joins it, in the split's order");
  await TestUtils.waitForCondition(
    () => panesOnScreen().length === 3,
    "the split's three pages on screen"
  );
  const after = await settledNodes();
  forgetAtTaskEnd(() => [after[ids[0]].placement.parent]);
});

add_task(async function the_key_pressed_quickly_brings_a_closed_split_back() {
  const { tabs, ids } = await openTabs(3);
  gBrowser.addTabSplitView(tabs);
  await untilSplits([ids], "the split the user made is written");
  const split = (await settledNodes())[ids[0]].placement.parent;

  const before = SvalSessionStore.getClosedTabCountForWindow(window);
  await within(
    SvalPanel.run("closeSplit", SvalPanel._rowFor(ids[0]) ?? { split }),
    10_000,
    "Close All"
  );
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !tab.linkedPanel),
    "the closed tabs unloading behind the message"
  );
  SvalPanel.undo.dismiss();
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !tab.isConnected),
    "every pane's tab closing"
  );
  await closeRecorded(before + 2);
  await settledNodes();

  const opened = [];
  const onOpen = event => opened.push(event.target);
  gBrowser.tabContainer.addEventListener("TabOpen", onOpen);
  // Each press as soon as the tab before it opens, without waiting for it
  // to be filed.
  for (let i = 0; i < 3; i++) {
    document
      .getElementById("History:RestoreLastClosedTabOrWindowOrSession")
      .doCommand();
    await TestUtils.waitForCondition(
      () => opened.length === i + 1,
      "the tab reopening"
    );
  }
  gBrowser.tabContainer.removeEventListener("TabOpen", onOpen);
  opened.forEach(tab => expectOpened(tab));
  await untilSplits([ids], "the split comes back whole");
  await TestUtils.waitForCondition(
    () => panesOnScreen().length === 3,
    "the split's three pages on screen"
  );
  const after = await settledNodes();
  forgetAtTaskEnd(() => [after[ids[0]].placement.parent]);
});

add_task(async function three_and_four_panes_show_side_by_side() {
  for (const count of [3, 4]) {
    const { tabs, ids } = await openTabs(count);
    await splitInTree(ids);
    await untilSplits([ids], `the split of ${count} is shown`);
    await within(
      BrowserTestUtils.switchTab(gBrowser, tabs[1]),
      10_000,
      "the tab switch"
    );
    await TestUtils.waitForCondition(
      () => panesOnScreen().length === count,
      `${count} pages on screen`
    );
    Assert.deepEqual(
      panesOnScreen().map(panel =>
        gBrowser.getTabForBrowser(panel.querySelector("browser"))
      ),
      tabs,
      "in pane order, left to right"
    );
    Assert.equal(
      splittersOnScreen(),
      count - 1,
      "with a divider between each two"
    );
    Assert.deepEqual(
      drawnTabIds().filter(id => ids.includes(id)),
      ids,
      "and the panel shows every pane in order"
    );
    for (const tab of tabs) {
      BrowserTestUtils.removeTab(tab);
    }
    await untilSplits([], "the split's tabs are closed");
  }
});

add_task(async function a_split_comes_back_whole_after_switching_away() {
  const { tabs, ids } = await openTabs(2);
  await splitInTree(ids);
  await untilSplits([ids], "the split is shown");
  Assert.equal(gBrowser.selectedTab, tabs[1], "a pane is on screen");
  const before = JSON.stringify(await settledNodes());

  const elsewhere = await otherWorkspace();
  Assert.ok(
    await SvalWindowWorkspace.of(window).switchTo(elsewhere),
    "the window switched away"
  );
  await settledNodes();
  Assert.ok(
    tabs.every(tab => !gBrowser.visibleTabs.includes(tab)),
    "the split went out of sight with its workspace"
  );

  Assert.ok(await SvalWindowWorkspace.of(window).switchTo(home), "and back");
  await untilSplits([ids], "the split is back, both panes in order");
  await TestUtils.waitForCondition(
    () => gBrowser.selectedTab.splitview,
    "the split is on screen"
  );
  Assert.equal(panesOnScreen().length, 2, "both pages on screen");
  const after = await settledNodes();
  Assert.deepEqual(
    treeSplits(after),
    treeSplits(JSON.parse(before)),
    "and the switch wrote no change to it"
  );
});

add_task(async function a_divider_let_go_keeps_its_place_after_a_switch() {
  const { tabs, ids } = await openTabs(2);
  const split = await splitInTree(ids);
  await untilSplits([ids], "the split is shown");
  await within(
    BrowserTestUtils.switchTab(gBrowser, tabs[0]),
    10_000,
    "the tab switch"
  );
  await TestUtils.waitForCondition(
    () => splittersOnScreen() === 1,
    "the divider is on screen"
  );

  // Dragged as Firefox's own splitter tests drag it
  // (`browser_tab_splitview_resize.js`).
  const splitter = gBrowser.tabpanels.splitViewSplitter;
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  EventUtils.synthesizeMouseAtCenter(splitter, { type: "mousedown" });
  EventUtils.synthesizeMouse(splitter, 150, 0, { type: "mousemove" });
  EventUtils.synthesizeMouse(splitter, 0, 0, { type: "mouseup" });
  AccessibilityUtils.resetEnv();
  await TestUtils.waitForCondition(
    async () => (await settledNodes())[split]?.content?.shares,
    "the widths are written"
  );
  const [left, right] = (await settledNodes())[split].content.shares;
  Assert.greater(left, right + 5, "the left page is the wider");
  Assert.less(Math.abs(left + right - 100), 0.1, "and the two make 100");

  const elsewhere = await otherWorkspace();
  await SvalWindowWorkspace.of(window).switchTo(elsewhere);
  await settledNodes();
  await SvalWindowWorkspace.of(window).switchTo(home);
  await untilSplits([ids], "the split is back");
  const shown = gBrowser.tabs.find(
    tab => SvalPanel.observer.nodeIdFor(tab) === ids[0]
  );
  if (gBrowser.selectedTab !== shown) {
    await within(
      BrowserTestUtils.switchTab(gBrowser, shown),
      10_000,
      "the tab switch"
    );
  }
  await TestUtils.waitForCondition(() => {
    const [a, b] = panesOnScreen().map(p => p.getBoundingClientRect().width);
    return a && b && Math.abs((a / (a + b)) * 100 - left) < 1;
  }, "the left page has the share it was given");
});

add_task(async function a_picked_pane_in_an_isolated_workspace_stays_split() {
  const isolated = await otherWorkspace({ isolated: true });
  await SvalWindowWorkspace.of(window).switchTo(isolated);
  const { tabs, ids } = await openTabs(1);
  Assert.equal(gBrowser.selectedTab, tabs[0], "the tab is on screen");

  // The command the add-split shortcut runs, which opens the picker as the
  // second pane in the default jar (split-view spec §4.2, §9.3).
  document.getElementById("Browser:AddTabSplitView").doCommand();
  const jar = SvalWorkspaceJar.userContextIdFor(await settledNodes(), isolated);
  Assert.greater(jar, 0, "the workspace has a jar of its own");
  await TestUtils.waitForCondition(() => {
    const panes = gBrowser.selectedTab.splitview?.tabs ?? [];
    return panes.length === 2 && panes.every(tab => tab.userContextId === jar);
  }, "both panes are in the workspace's jar, still split");
  expectOpened(...gBrowser.selectedTab.splitview.tabs);
  const panes = gBrowser.selectedTab.splitview.tabs.map(tab =>
    SvalPanel.observer.nodeIdFor(tab)
  );
  Assert.equal(panes[0], ids[0], "the tab is the left pane");
  await untilSplits([panes], "and the tree holds the split");
});

add_task(async function a_private_window_splits_and_writes_nothing() {
  // The profile's own window goes on writing its tabs' titles meanwhile, so
  // what is compared is which nodes the profile's tree holds, and what the
  // private window's nodes are.
  const before = Object.keys(await settledNodes()).sort();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window's opening"
  );
  await within(win.SvalPanel.started, 10_000, "the private panel's startup");
  const page = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, LINK_PAGE),
    10_000,
    "the page opening"
  );
  const menu = win.document.getElementById("contentAreaContextMenu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#link",
    { type: "contextmenu", button: 2 },
    page.linkedBrowser
  );
  await within(shown, 10_000, "the link's context menu");
  const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, PAGE, true);
  menu.activateItem(win.document.getElementById("context-openlinkinsplitview"));
  await within(opened, 10_000, "the link's tab opening");

  await TestUtils.waitForCondition(async () => {
    await within(
      win.SvalPanel.observer.settled(),
      10_000,
      "win.SvalPanel.observer settling"
    );
    const nodes = (await win.SvalPanel.engine.tree()).nodes ?? {};
    return treeSplits(nodes).some(panes => panes.length === 2);
  }, "the private window's tree holds the split");
  Assert.equal(
    win.gBrowser.selectedTab.splitview?.tabs.length,
    2,
    "and shows it"
  );
  const priv = (await win.SvalPanel.engine.tree()).nodes ?? {};
  const profile = await settledNodes();
  Assert.deepEqual(
    Object.keys(profile).sort(),
    before,
    "the profile's tree gained no node"
  );
  Assert.deepEqual(
    Object.keys(priv).filter(id => id in profile),
    [],
    "and holds none of the private window's"
  );
  Assert.ok(
    !Object.values(profile).some(node =>
      [LINK_PAGE, PAGE].includes(node.content?.url)
    ),
    "nor a page the private window opened"
  );
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
});

add_task(async function a_pane_in_full_screen_shows_no_footer() {
  const { tabs, ids } = await openTabs(2);
  await splitInTree(ids);
  await untilSplits([ids], "the split is shown");
  const browser = gBrowser.selectedBrowser;
  Assert.ok(
    tabs.some(tab => tab.linkedBrowser === browser),
    "a pane of the split is viewed"
  );
  const footer = gBrowser.getPanel(browser).querySelector("split-view-footer");
  await waitForCondition(
    () => BrowserTestUtils.isVisible(footer),
    "the pane shows its footer"
  );
  const entered = BrowserTestUtils.waitForEvent(
    window,
    "MozDOMFullscreen:Entered"
  );
  await within(
    SpecialPowers.spawn(browser, [], () => {
      content.document.notifyUserGestureActivation();
      content.document.documentElement.requestFullscreen();
    }),
    10_000,
    "the page asking for full screen"
  );
  await within(entered, 10_000, "the page going full screen");
  try {
    Assert.ok(
      BrowserTestUtils.isHidden(footer),
      "full screen hides the footer"
    );
    sameLength(
      browser.getBoundingClientRect().height,
      window.innerHeight,
      "the page fills the window's height"
    );
  } finally {
    const exited = BrowserTestUtils.waitForEvent(
      window,
      "MozDOMFullscreen:Exited"
    );
    document.exitFullscreen();
    await within(exited, 10_000, "full screen ending");
  }
  await waitForCondition(
    () => BrowserTestUtils.isVisible(footer),
    "the footer comes back after it"
  );
});
