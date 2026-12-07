/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * Downloads belong to the workspace whose tab started them: the panel lists
 * the window's workspace's by default and every workspace's, labelled, on
 * request; a download opens the panel, or draws attention, only in a window
 * showing its workspace; and an agent's download does neither in a user's
 * window. Every download here is a page's, started from a tab of the window
 * whose workspace it is meant to be.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

add_task(async function a_download_is_listed_in_its_own_workspace() {
  await downloadsGoToATempFolder();
  await pageDownloads(window, "here.txt");
  const { win } = await secondWindow("Research");
  await pageDownloads(win, "there.txt");

  // The new window opened in front of this one. Where Windows finds a
  // window covered, Gecko ticks its refresh driver on a throttled timer
  // (`InactiveRefreshDriverTimer`), and an accessible is made only on a
  // refresh, so the panel is opened once this window is in front, as a
  // user's is.
  await within(SimpleTest.promiseFocus(window), 10_000, "this window's focus");
  await openDownloads();
  const views = document.getElementById("sval-downloads-views");
  await choiceDrawn(views);
  Assert.equal(views.look, "segments", "the switch is a track");
  Assert.equal(
    (await accessibleOf(fieldInner(views))).role,
    Ci.nsIAccessibleRole.ROLE_RADIO_GROUP,
    "and a radio group"
  );
  Assert.ok(segment(false).checked, "on This Workspace");
  await TestUtils.waitForCondition(
    () => listedNames().length === 1,
    "the panel lists this workspace's download"
  );
  Assert.deepEqual(listedNames(), ["here.txt"]);
  Assert.ok(
    !rowOf("here.txt").querySelector(".sval-downloads-from"),
    "a row says nothing of its workspace in its own workspace's view"
  );

  segment(true).click();
  await TestUtils.waitForCondition(
    () => listedNames().length === 2,
    "All Workspaces lists both"
  );
  Assert.deepEqual(listedNames(), ["there.txt", "here.txt"], "newest first");
  Assert.ok(segment(true).checked);
  const there = rowOf("there.txt");
  Assert.equal(
    there.querySelector(".sval-downloads-from-name").textContent,
    "Research"
  );
  Assert.ok(
    there.getAttribute("aria-description").includes("Research"),
    "its description names the workspace"
  );

  segment(false).click();
  await TestUtils.waitForCondition(
    () => listedNames().length === 1,
    "This Workspace lists its own again"
  );
  Assert.deepEqual(listedNames(), ["here.txt"]);

  await openDownloads(win);
  await TestUtils.waitForCondition(
    () => listedNames(win).length === 1,
    "the other window lists its own workspace's"
  );
  Assert.deepEqual(listedNames(win), ["there.txt"]);
});

add_task(async function the_empty_state_points_to_the_other_workspaces() {
  await downloadsGoToATempFolder();
  const { win } = await secondWindow("Research");
  await pageDownloads(win, "elsewhere.txt");
  await openDownloads();
  await TestUtils.waitForCondition(
    () => !empty().hidden,
    "the empty state shows"
  );
  Assert.deepEqual(listedNames(), []);
  Assert.ok(
    empty().hasAttribute("elsewhere"),
    "the empty state is the one for downloads in other workspaces"
  );
  const show = empty().querySelector(".sval-downloads-empty-show");
  Assert.ok(!show.hidden, "with a way to list them");
  show.click();
  await TestUtils.waitForCondition(
    () => listedNames().length === 1,
    "Show all Workspaces lists them"
  );
  Assert.deepEqual(listedNames(), ["elsewhere.txt"]);
  Assert.ok(segment(true).checked);
  Assert.ok(empty().hidden);
});

add_task(async function with_no_downloads_anywhere_the_panel_says_so() {
  await downloadsGoToATempFolder();
  const list = await Downloads.getList(Downloads.ALL);
  Assert.deepEqual(await list.getAll(), [], "the session has no downloads");
  await openDownloads();
  await TestUtils.waitForCondition(() => !empty().hidden, "the empty state");
  Assert.ok(
    !empty().hasAttribute("elsewhere"),
    "the empty state is the one for no downloads anywhere"
  );
  Assert.ok(empty().querySelector(".sval-downloads-empty-show").hidden);
  Assert.ok(
    BrowserTestUtils.isHidden(
      document.querySelector("#downloadsFooterButtons > toolbarseparator")
    ),
    "and no footer divider with no Clear list under it"
  );
});

add_task(async function a_deleted_workspaces_download_says_so() {
  await downloadsGoToATempFolder();
  const { win, workspace } = await secondWindow("Research");
  await pageDownloads(win, "orphan.txt");
  await removeWorkspace(workspace);
  await SvalPanel.refresh();
  await openDownloads();
  segment(true).click();
  await TestUtils.waitForCondition(() => rowOf("orphan.txt"), "it is listed");
  const label = rowOf("orphan.txt").querySelector(".sval-downloads-from");
  Assert.equal(label.dataset.kind, "deleted");
  Assert.ok(
    label.querySelector(".sval-downloads-from-name").textContent,
    "the label names where it came from"
  );
  Assert.ok(
    rowOf("orphan.txt").getAttribute("aria-description"),
    "and the row describes it"
  );
});

/**
 * A download starting in a workspace a window shows opens that window's
 * panel; one starting in another window's workspace leaves this window's
 * panel and button alone.
 */
add_task(async function a_download_is_announced_only_where_its_workspace_is() {
  await downloadsGoToATempFolder();
  const panel = document.getElementById("downloadsPanel");
  const button = document.getElementById("downloads-button");
  const { win } = await secondWindow("Research");
  // This window is the one in front, which Firefox alone would tell.
  await within(SimpleTest.promiseFocus(window), 10_000, "this window's focus");
  // What the button shows is told by its attributes; a download of another
  // workspace sets none of them. An earlier download's announcement in this
  // window can still be ending, and clearing them.
  const changed = [];
  const watch = new MutationObserver(records =>
    changed.push(
      ...records
        .filter(r => button.hasAttribute(r.attributeName))
        .map(r => r.attributeName)
    )
  );
  watch.observe(button, { attributeFilter: ["attention", "notification"] });
  await pageDownloads(win, "elsewhere.txt");
  watch.disconnect();
  Assert.equal(panel.state, "closed", "this window's panel stays closed");
  Assert.deepEqual(changed, [], "and nothing is announced on its button");

  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  await pageDownloads(window, "here.txt");
  await within(shown, 10_000, "this workspace's download opening the panel");
  await openDownloads();
  Assert.deepEqual(listedNames(), ["here.txt"]);
});

/**
 * An agent's download, started in its own window behind the user's, is
 * listed under All Workspaces with the agent's name, and never opens the
 * panel or draws attention in the user's window.
 */
add_task(async function an_agents_download_stays_out_of_the_users_window() {
  await downloadsGoToATempFolder();
  const panel = document.getElementById("downloadsPanel");
  const button = document.getElementById("downloads-button");
  const setup = await agentSetup({ sites: { "example.com": "full" } });
  await setup.store.setFilePermission(
    setup.agent.agentId,
    "downloads",
    "example.com",
    "allow"
  );
  const { tab } = await setup.call("open_tab", { url: PAGE });
  const { browser } = await setup.tabs.tabIn(setup.agent, tab);
  const list = await Downloads.getList(Downloads.ALL);
  await SpecialPowers.spawn(
    browser,
    [`${DOWNLOAD_URL}?name=agent.txt`],
    url => {
      content.eval(`location.href = ${JSON.stringify(url)};`);
    }
  );
  await TestUtils.waitForCondition(
    async () =>
      (await list.getAll()).some(
        d =>
          PathUtils.filename(d.target.path ?? "") === "agent.txt" && d.succeeded
      ),
    "the agent's download finishes"
  );
  Assert.equal(panel.state, "closed", "the user's panel stays closed");
  Assert.ok(!button.hasAttribute("attention"), "and the button is quiet");

  await SvalPanel.refresh();
  await openDownloads();
  Assert.ok(!rowOf("agent.txt"), "not this workspace's");
  segment(true).click();
  await TestUtils.waitForCondition(() => rowOf("agent.txt"), "it is listed");
  const label = rowOf("agent.txt").querySelector(".sval-downloads-from");
  Assert.equal(label.dataset.kind, "agent");
  Assert.equal(
    label.querySelector(".sval-downloads-from-name").textContent,
    "Test Agent"
  );
  Assert.ok(
    rowOf("agent.txt").getAttribute("aria-description").includes("Test Agent"),
    "the row's description names the agent"
  );
});

/** A paused download comes back from a restart to its workspace. */
add_task(async function a_download_keeps_its_workspace_through_a_restart() {
  await downloadsGoToATempFolder();
  const { win, workspace } = await secondWindow("Research");
  const download = await pageDownloads(win, "kept.txt");
  const restored = await Downloads.createDownload(
    JSON.parse(JSON.stringify(download.toSerializable()))
  );
  Assert.equal(SvalDownloadWorkspaces.workspaceOfDownload(restored), workspace);
});

/**
 * A download whose tab is gone by the time it joins the list is of no
 * workspace: listed only under All Workspaces, and announced nowhere, never
 * taken for the focused window's.
 */
add_task(async function a_download_from_a_closed_tab_is_of_no_workspace() {
  await downloadsGoToATempFolder();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
    10_000,
    "a tab opening"
  );
  const contextId = tab.linkedBrowser.browsingContext.id;
  BrowserTestUtils.removeTab(tab);
  const list = await Downloads.getList(Downloads.PUBLIC);
  const download = await Downloads.createDownload({
    source: {
      url: `${DOWNLOAD_URL}?name=gone.txt`,
      browsingContextId: contextId,
    },
    target: PathUtils.join(await makeTempDir("sval-downloads"), "gone.txt"),
    succeeded: true,
  });
  await list.add(download);
  Assert.equal(
    SvalDownloadWorkspaces.workspaceOfDownload(download),
    SvalDownloadWorkspaces.UNKNOWN_WORKSPACE
  );
  Assert.equal(SvalDownloadWorkspaces.windowToTell(download, false), null);
  await openDownloads();
  await TestUtils.waitForCondition(() => !empty().hidden, "not listed here");
  segment(true).click();
  await TestUtils.waitForCondition(() => rowOf("gone.txt"), "listed under All");
  Assert.equal(
    rowOf("gone.txt").querySelector(".sval-downloads-from").dataset.kind,
    "unknown"
  );
});

/** Switching the window to another workspace goes back to This Workspace. */
add_task(async function a_switch_lists_the_new_workspaces_downloads() {
  await downloadsGoToATempFolder();
  const here = SvalWindowWorkspace.of(window).id;
  const { win, workspace } = await secondWindow("Research");
  await pageDownloads(win, "there.txt");
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the other window closing"
  );
  await openDownloads();
  segment(true).click();
  await TestUtils.waitForCondition(() => listedNames().length === 1);
  // A workspace with no window is shown with a new tab, on the way there and
  // back.
  const opened = event => expectOpened(event.target);
  gBrowser.tabContainer.addEventListener("TabOpen", opened);
  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(here);
    gBrowser.tabContainer.removeEventListener("TabOpen", opened);
  });
  await SvalWindowWorkspace.of(window).switchTo(workspace);
  await TestUtils.waitForCondition(
    () => segment(false).checked,
    "the switch goes back to This Workspace"
  );
  Assert.deepEqual(listedNames(), ["there.txt"], "of the workspace now shown");
});

add_task(async function a_rows_remove_button_takes_it_off_the_list() {
  await downloadsGoToATempFolder();
  await pageDownloads(window, "first.txt");
  await pageDownloads(window, "second.txt");
  await openDownloads();
  await TestUtils.waitForCondition(
    () => listedNames().length === 2,
    "the panel lists both"
  );
  const remove = rowOf("first.txt").querySelector(".sval-downloads-remove");
  Assert.ok(BrowserTestUtils.isVisible(remove), "a finished row has one");
  Assert.ok(remove.getAttribute("aria-label"), "it is named for a reader");
  remove.click();
  await TestUtils.waitForCondition(
    () => listedNames().length === 1,
    "the row leaves the list"
  );
  Assert.deepEqual(listedNames(), ["second.txt"]);
  const list = await Downloads.getList(Downloads.ALL);
  Assert.ok(
    !(await list.getAll()).some(
      d => PathUtils.filename(d.target.path ?? "") === "first.txt"
    ),
    "and the session's list"
  );
});

add_task(async function clear_list_clears_only_the_listed_downloads() {
  await downloadsGoToATempFolder();
  await pageDownloads(window, "here.txt");
  const { win } = await secondWindow("Research");
  await pageDownloads(win, "there.txt");
  await openDownloads();
  await TestUtils.waitForCondition(
    () => listedNames().length === 1,
    "the panel lists this workspace's download"
  );
  Assert.ok(BrowserTestUtils.isVisible(clearButton()), "Clear list shows");
  Assert.ok(
    BrowserTestUtils.isVisible(
      document.querySelector("#downloadsFooterButtons > toolbarseparator")
    ),
    "under the footer's divider"
  );

  clearButton().doCommand();
  await TestUtils.waitForCondition(
    () => !empty().hidden,
    "this workspace's list is empty"
  );
  Assert.ok(BrowserTestUtils.isHidden(clearButton()), "Clear list hides");
  Assert.ok(
    BrowserTestUtils.isHidden(
      document.querySelector("#downloadsFooterButtons > toolbarseparator")
    ),
    "with its divider"
  );
  Assert.ok(empty().hasAttribute("elsewhere"), "the other's is kept");

  segment(true).click();
  await TestUtils.waitForCondition(
    () => listedNames().length === 1,
    "All Workspaces lists the other workspace's"
  );
  Assert.deepEqual(listedNames(), ["there.txt"]);
  clearButton().doCommand();
  await TestUtils.waitForCondition(
    () => listedNames().length === 0,
    "All Workspaces clears every workspace's"
  );
});
