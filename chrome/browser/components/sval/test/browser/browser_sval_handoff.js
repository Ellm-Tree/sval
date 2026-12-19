/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * A tab handed over from Sval on an iPhone goes to the same tab here, and one
 * this device hasn't synced yet is added as that tab. macOS hands Sval the
 * tab's `sval://tab` link, which `MacApplicationDelegate` passes on as a
 * command line holding `-url`.
 */

const HANDED_PAGE = "https://example.com/browser/?handoff";

/**
 * Hands a tab over, as the iPhone app's link names it.
 *
 * @param {object} params The link's parameters.
 */
function handOver(params) {
  runCommandLine(["-url", `sval://tab?${new URLSearchParams(params)}`]);
}

/** @returns {Promise<object>} the tree's nodes, by id. */
async function tree() {
  return (await SvalPanel.engine.tree()).nodes;
}

/**
 * Waits until this window shows the tab `id` names, at `url`.
 *
 * @param {string} id
 * @param {string} url
 */
async function showing(id, url) {
  await TestUtils.waitForCondition(
    () =>
      SvalPanel.observer.tabFor(id) === gBrowser.selectedTab &&
      gBrowser.selectedBrowser.currentURI.spec === url,
    "the handed-over tab is on screen at its page"
  );
  expectOpened(gBrowser.selectedTab);
}

/** Waits for what the panel has queued. */
function settled() {
  return within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
}

/**
 * @param {string} url
 * @returns {Promise<object>} a new tab, in front, with its page loaded.
 */
function opened(url) {
  return within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    20_000,
    "a new tab loading"
  );
}

/**
 * A tab open here, with another tab in front of it.
 *
 * @param {string} url
 * @returns {Promise<string>} its node's id.
 */
async function tabBehind(url) {
  const tab = await opened(url);
  await settled();
  const id = SvalPanel.observer.nodeIdFor(tab);
  const front = await opened("about:blank");
  await settled();
  atTaskEnd(() => {
    BrowserTestUtils.removeTab(front);
    BrowserTestUtils.removeTab(tab);
  });
  return id;
}

add_task(async function test_a_synced_tab_comes_to_the_front() {
  const id = await tabBehind(HANDED_PAGE);
  const tabs = gBrowser.tabs.length;
  handOver({ url: HANDED_PAGE, id, parent: SvalWindowWorkspace.of(window).id });
  await showing(id, HANDED_PAGE);
  Assert.equal(gBrowser.tabs.length, tabs, "no tab is added");
});

add_task(async function test_a_synced_tab_goes_to_the_iphones_page() {
  const id = await tabBehind(HANDED_PAGE);
  const moved = `${HANDED_PAGE}&q=1+2`;
  handOver({ url: moved, id, parent: SvalWindowWorkspace.of(window).id });
  await showing(id, moved);
});

/**
 * A page taller than any window: numbered paragraphs, each as tall as a
 * phone's screen.
 */
const LONG_PAGE =
  "https://example.com/document-builder.sjs?html=" +
  encodeURIComponent(
    Array.from(
      { length: 20 },
      (_, n) => `<p style="height:600px;margin:0">Paragraph number ${n}.</p>`
    ).join("")
  );

/**
 * Waits until paragraph `n` is the first on screen.
 *
 * @param {number} n
 */
async function readingParagraph(n) {
  let first = null;
  await TestUtils.waitForCondition(async () => {
    first = await SpecialPowers.spawn(gBrowser.selectedBrowser, [], () =>
      [...content.document.querySelectorAll("p")].findIndex(
        p => p.getBoundingClientRect().bottom > 2
      )
    );
    return first === n;
  }, `paragraph ${n} is first on screen`).catch(() => {});
  Assert.equal(first, n, "the page is where the iPhone was reading");
}

add_task(async function test_a_page_opens_where_the_iphone_was_reading() {
  const id = await tabBehind(HANDED_PAGE);
  const parent = SvalWindowWorkspace.of(window).id;
  const hand = { url: LONG_PAGE, id, parent, at: "0.1" };
  handOver({ ...hand, quote: "Paragraph number 7." });
  await showing(id, LONG_PAGE);
  await readingParagraph(7);

  info("The tab is on the page already: it scrolls in place.");
  handOver({ ...hand, quote: "Paragraph number 12." });
  await readingParagraph(12);

  info("At the iPhone's top, so is this page.");
  handOver({ ...hand, at: "0" });
  await readingParagraph(0);
});

add_task(async function test_a_tab_not_synced_yet_keeps_its_id_and_place() {
  const before = await tabBehind(HANDED_PAGE);
  const { childrenByParent } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTree.sys.mjs"
  );
  const synced = await tree();
  const { parent } = synced[before].placement;
  const places = childrenByParent(synced).get(parent);
  const after = places[places.indexOf(before) + 1] ?? "";
  const id = crypto.randomUUID();
  const url = `${HANDED_PAGE}&new`;
  handOver({ url, title: "From the iPhone", id, parent, before, after });
  await showing(id, url);
  const nodes = await tree();
  Assert.equal(nodes[id].placement.parent, parent, "it is in the same place");
  const siblings = childrenByParent(nodes).get(parent);
  Assert.equal(
    siblings[siblings.indexOf(before) + 1],
    id,
    "it follows the tab it follows on the iPhone"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

add_task(async function test_a_tab_of_another_workspace_never_loaded_here() {
  const home = SvalWindowWorkspace.of(window).id;
  const workspace = crypto.randomUUID();
  const id = crypto.randomUUID();
  const now = Date.now();
  await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Phone",
    id: workspace,
    now,
  });
  await SvalPanel.engine.mutate({
    kind: "addTab",
    parent: workspace,
    name: "Phone's tab",
    url: HANDED_PAGE,
    id,
    now,
  });
  await SvalPanel.refresh();
  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(home);
    await settled();
    expectOpened(...gBrowser.tabs);
    await removeWorkspace(workspace);
    await SvalPanel.refresh();
  });

  const moved = `${HANDED_PAGE}&moved`;
  handOver({ url: moved, id, parent: workspace });
  await showing(id, moved);
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    workspace,
    "the window shows the tab's workspace"
  );
  Assert.ok(
    !gBrowser.canGoBack,
    "the page this device last knew never loaded first"
  );
});

add_task(async function test_a_page_that_is_no_tab_opens_in_a_new_tab() {
  const loaded = BrowserTestUtils.waitForNewTab(gBrowser, HANDED_PAGE, true);
  handOver({ url: HANDED_PAGE });
  const tab = expectOpened(await within(loaded, 20_000, "the page"));
  Assert.equal(gBrowser.selectedTab, tab, "the page is on screen");
  BrowserTestUtils.removeTab(tab);
});

add_task(async function test_a_tab_this_device_cannot_place_still_scrolls() {
  const loaded = BrowserTestUtils.waitForNewTab(gBrowser, LONG_PAGE, true);
  handOver({
    url: LONG_PAGE,
    id: crypto.randomUUID(),
    parent: crypto.randomUUID(),
    at: "0.4",
    quote: "Paragraph number 7.",
  });
  const tab = expectOpened(await within(loaded, 20_000, "the page"));
  await readingParagraph(7);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function test_an_isolated_tab_it_cannot_place_stays_isolated() {
  const loaded = BrowserTestUtils.waitForNewTab(gBrowser, LONG_PAGE, true);
  handOver({
    url: LONG_PAGE,
    id: crypto.randomUUID(),
    parent: crypto.randomUUID(),
    at: "0.4",
    quote: "Paragraph number 7.",
    apart: "1",
  });
  const tab = expectOpened(await within(loaded, 20_000, "the page"));
  await settled();
  const id = SvalPanel.observer.nodeIdFor(tab);
  Assert.ok((await tree())[id].lifecycle.isolated, "its tab is isolated");
  Assert.notEqual(tab.userContextId, 0, "it has sign-ins of its own");
  await readingParagraph(7);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function test_a_tab_brings_the_workspace_and_group_it_is_in() {
  const home = SvalWindowWorkspace.of(window).id;
  const workspace = crypto.randomUUID();
  const group = crypto.randomUUID();
  const id = crypto.randomUUID();
  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(home);
    await settled();
    expectOpened(...gBrowser.tabs);
    await removeWorkspace(workspace);
    await SvalPanel.refresh();
  });
  handOver({
    url: HANDED_PAGE,
    id,
    parent: group,
    in: JSON.stringify([
      {
        id: workspace,
        kind: "workspace",
        name: "Trip + more",
        emoji: "🏔️",
        color: "blue",
        isolated: true,
        before: home,
      },
      {
        id: group,
        kind: "group",
        parent: workspace,
        name: "Hotels",
        isolated: false,
      },
    ]),
  });
  await showing(id, HANDED_PAGE);
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    workspace,
    "the window shows the iPhone's new workspace"
  );
  const nodes = await tree();
  Assert.equal(nodes[id].placement.parent, group, "the tab is in its group");
  Assert.equal(nodes[group].placement.parent, workspace, "in its workspace");
  Assert.equal(nodes[group].content.name, "Hotels");
  Assert.equal(nodes[workspace].content.name, "Trip + more");
  Assert.equal(nodes[workspace].appearance.color, "blue");
  Assert.equal(nodes[workspace].appearance.emoji, "🏔️");
  Assert.ok(nodes[workspace].lifecycle.isolated, "it is isolated");
  Assert.notEqual(
    gBrowser.selectedTab.userContextId,
    0,
    "its tab has the workspace's sign-ins"
  );
});

add_task(async function test_a_tab_in_a_new_split_opens_without_it() {
  const loaded = BrowserTestUtils.waitForNewTab(gBrowser, HANDED_PAGE, true);
  const id = crypto.randomUUID();
  handOver({
    url: HANDED_PAGE,
    id,
    parent: crypto.randomUUID(),
    in: JSON.stringify([
      { id: SvalWindowWorkspace.of(window).id, kind: "workspace", name: "" },
    ]),
  });
  const tab = expectOpened(await within(loaded, 20_000, "the page"));
  await settled();
  Assert.ok(!(await tree())[id], "nothing is filed under the iPhone's id");
  BrowserTestUtils.removeTab(tab);
});
