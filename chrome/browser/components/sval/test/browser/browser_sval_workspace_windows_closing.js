/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_workspace_windows_helpers.js */

/**
 * What closing a window keeps of the workspace it showed: a new window's
 * untouched workspace goes, a used or emptied one and an agent's stay.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_workspace_windows_helpers.js",
  this
);

add_setup(failOnConsoleErrors);

/**
 * A window opened the way Cmd/Ctrl+N opens one while every workspace has a
 * window: this window shows the first, torn-off ones the second and the
 * profile's own, and the new window gets a new, nameless workspace with its
 * home tab filed in it.
 *
 * @returns {Promise<object>} `ids` and `engine` from the fixture, the new
 *   window `win`, its workspace `shown` and its home tab's node `home`.
 */
async function withNewWindowOnNewWorkspace() {
  const { ids, engine } = await withSwitcherPanel({
    tabUrl: TITLED_TAB_URL,
  });

  // `tearOff` closes its window when the task ends.
  await tearOff(ids.workspaces[1]);
  await tearOff(SvalTree.workspaceIds(SvalPanel.nodes)[0]);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window's opening"
  );
  await within(
    win.SvalPanel.started,
    20_000,
    "the new window's panel starting"
  );
  const shown = SvalWindowWorkspace.of(win).id;
  leftWhenTheTaskEnds([shown]);
  // Registered after, so it runs first: the window closes before its
  // workspace is deleted.
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the test window closing"
      );
    }
  });
  Assert.ok(
    shown && !ids.workspaces.includes(shown),
    "the new window shows a workspace of its own"
  );
  // The harness's windows open on a blank page, which stays unfiled (see
  // `isBlank`). A user's new window shows the home page, and that is filed.
  const [tab] = win.gBrowser.tabs;
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, "about:newtab");
  await TestUtils.waitForCondition(
    () => taggedId(tab),
    "the new window's home tab is filed"
  );
  await settleBoth(engine, win);
  const home = taggedId(tab);
  const nodes = JSON.parse(await treeJson(engine));
  Assert.equal(nodes[home]?.placement?.parent, shown, "in its new workspace");
  return { ids, engine, win, shown, home };
}

/**
 * Closing that window deletes its workspace and the home tab with it, because
 * nobody touched them. Left in the document, every such
 * window would add an empty workspace on every device.
 */
for (const how of ["window", "lastTab"]) {
  add_task(async function closing_a_new_windows_untouched_workspace_drops_it() {
    info(`closed by: ${how}`);
    const { ids, engine, win, shown, home } =
      await withNewWindowOnNewWorkspace();

    await closeWindowBy(win, how);

    const after = JSON.parse(await treeJson(engine));
    Assert.ok(!(shown in after), "the untouched workspace is gone");
    Assert.ok(!(home in after), "and so is its home tab");
    for (const id of [...ids.workspaces, ...ids.tabs]) {
      Assert.ok(id in after, `${id}, in a workspace with a window, is kept`);
    }
  });
}

/**
 * A closed window decides whether to delete its workspace in its last flush,
 * after it has left the window list, and the workspace is no other window's
 * to take until then: a window that took it would be left on a deleted one.
 */
add_task(async function a_closing_windows_workspace_is_held_until_its_flush() {
  const { win, shown } = await withNewWindowOnNewWorkspace();
  const { heldWhileClosing } = SvalPanel._modules.SvalPanelModel;

  // After the panel's own `unload` listener, which was added first.
  let heldAtUnload = false;
  win.addEventListener("unload", () => {
    heldAtUnload = heldWhileClosing().has(shown);
  });
  await closeWindowBy(win, "window");

  Assert.ok(heldAtUnload, "the workspace is held as its window unloads");
  Assert.ok(!heldWhileClosing().has(shown), "and let go once it is deleted");
});

/**
 * A window that starts while a workspace is held makes one of its own, where
 * it would otherwise take the held one, the first no window shows.
 */
add_task(async function a_new_window_does_not_take_a_held_workspace() {
  const { ids } = await withSwitcherPanel({
    tabUrl: TITLED_TAB_URL,
  });
  const free = ids.workspaces[1];
  // The profile's own workspace in a window, so the held one is the only one
  // no window shows.
  await tearOff(SvalTree.workspaceIds(SvalPanel.nodes)[0]);
  let release;
  SvalPanel._modules.SvalPanelModel.holdWhileClosing(
    free,
    new Promise(resolve => (release = resolve))
  );
  registerCleanupFunction(() => release());

  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window's opening"
  );
  registerCleanupFunction(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the test window closing"
      );
    }
  });
  await within(
    win.SvalPanel.started,
    20_000,
    "the new window's panel starting"
  );

  const shown = SvalWindowWorkspace.of(win).id;
  leftWhenTheTaskEnds([shown]);
  Assert.ok(shown, "the new window shows a workspace");
  Assert.notEqual(shown, free, "one of its own");
  release();
});

/**
 * A switch to a workspace a closed window may still delete goes there once
 * that window has decided to keep it, and a pass in the meantime does not
 * take the window off it.
 */
add_task(async function a_switch_to_a_held_workspace_waits_for_its_window() {
  const { ids } = await withSwitcherPanel({
    tabUrl: TITLED_TAB_URL,
  });
  const held = ids.workspaces[1];
  let release;
  SvalPanel._modules.SvalPanelModel.holdWhileClosing(
    held,
    new Promise(resolve => (release = resolve))
  );
  registerCleanupFunction(() => release());

  const switched = SvalWindowWorkspace.of(window).switchTo(held);
  // The engine answers in order, so by the second answer the switch has read
  // the tree it goes by.
  await SvalPanel.engine.tree();
  await SvalPanel.engine.tree();
  await SvalPanel.refresh();
  Assert.notEqual(
    SvalWindowWorkspace.of(window).id,
    held,
    "the window waits while the workspace is held"
  );
  release();
  Assert.ok(
    await within(switched, 10_000, "the switch"),
    "the window switches once it is let go"
  );
  await SvalPanel.refresh();
  Assert.equal(SvalWindowWorkspace.of(window).id, held, "and stays there");
});

/**
 * The same window, used: a workspace whose tab went somewhere, or that was
 * given a name, a colour or an emoji, or isolated, is the user's, and closing
 * its window keeps it (spec §5.4).
 */
for (const touch of ["browse", "rename", "colour", "emoji", "isolate"]) {
  add_task(async function closing_a_new_windows_used_workspace_keeps_it() {
    info(`touched by: ${touch}`);
    const { engine, win, shown, home } = await withNewWindowOnNewWorkspace();

    if (touch === "browse") {
      // Closed straight after the load, which is usually inside the
      // observer's debounce: the closing flush writes the address before the
      // workspace is judged.
      const browser = win.gBrowser.selectedBrowser;
      const url = "data:text/html,%3Ctitle%3EBrowsed%3C/title%3E";
      const loaded = BrowserTestUtils.browserLoaded(browser, false, url);
      BrowserTestUtils.startLoadingURIString(browser, url);
      await within(loaded, 15_000, "the data page loading in the window");
    } else if (touch === "rename") {
      await engine.mutate({
        kind: "rename",
        id: shown,
        name: "Kept",
        now: Date.now(),
      });
    } else if (touch === "isolate") {
      await engine.mutate({
        kind: "setIsolation",
        id: shown,
        isolated: true,
        now: Date.now(),
      });
    } else {
      await engine.mutate({
        kind: "setAppearance",
        id: shown,
        color: touch === "colour" ? "blue" : null,
        emoji: touch === "emoji" ? "🌊" : null,
        now: Date.now(),
      });
    }

    await closeWindowBy(win, "window");

    const after = JSON.parse(await treeJson(engine));
    Assert.ok(shown in after, "the workspace was kept");
    Assert.ok(home in after, "and so was its tab");
  });
}

/**
 * A window the session brings back still owns the workspace it created, so
 * closing it deletes that workspace if nobody touched it. The
 * session store carries the record, as it carries the workspace the window
 * shows; Sval stopping without closing the window is the case it is for.
 * `undoCloseWindow` brings the window back the same way, through its
 * `extData`.
 */
add_task(
  async function a_restored_window_still_drops_its_untouched_workspace() {
    const { engine, win, shown } = await withNewWindowOnNewWorkspace();
    Assert.equal(
      SessionStore.getCustomWindowValue(win, SvalPanelModel.MADE_WORKSPACE_KEY),
      shown,
      "the window records the workspace it made"
    );

    // A second history entry, still a home page, so the session keeps the
    // closed window (`_shouldSaveTabState`) and the workspace stays untouched.
    const browser = win.gBrowser.selectedBrowser;
    const loaded = BrowserTestUtils.browserLoaded(browser, false, "about:home");
    BrowserTestUtils.startLoadingURIString(browser, "about:home");
    await within(loaded, 15_000, "the home page loading");
    await settleBoth(engine, win);

    // Named, so this close keeps it; nameless again before the window returns.
    await engine.mutate({
      kind: "rename",
      id: shown,
      name: "Kept",
      now: Date.now(),
    });
    await closeWindowBy(win, "window");
    await engine.mutate({
      kind: "rename",
      id: shown,
      name: "",
      now: Date.now(),
    });
    await SvalPanel.refresh();

    const opening = BrowserTestUtils.domWindowOpenedAndLoaded();
    SessionStore.undoCloseWindow(0);
    const reopened = await within(opening, 20_000, "the window reopening");
    registerCleanupFunction(async () => {
      if (!reopened.closed) {
        await within(
          BrowserTestUtils.closeWindow(reopened),
          10_000,
          "the test window closing"
        );
      }
    });
    await within(
      reopened.SvalPanel.started,
      20_000,
      "the reopened window's panel starting"
    );
    Assert.equal(
      SvalWindowWorkspace.of(reopened).id,
      shown,
      "the reopened window shows its workspace"
    );
    await settleBoth(engine, reopened);

    await closeWindowBy(reopened, "window");

    const after = JSON.parse(await treeJson(engine));
    Assert.ok(!(shown in after), "the untouched workspace is gone");
  }
);

/**
 * A nameless, empty workspace the user made outlives the window it was opened
 * in: only a workspace a window created for itself is its own to delete.
 */
for (const how of ["window", "lastTab"]) {
  add_task(async function closing_a_made_empty_workspaces_window_keeps_it() {
    info(`closed by: ${how}`);
    const { engine } = await withSwitcherTabs();
    const made = await engine.mutate({
      kind: "addWorkspace",
      name: "",
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    leftWhenTheTaskEnds([made]);
    await engine.sync(SYNC_DOCUMENT, Date.now());
    await SvalPanel.refresh();

    const win = await tearOff(made);
    Assert.equal(SvalWindowWorkspace.of(win).id, made, "it shows it");
    await settleBoth(engine, win);

    await closeWindowBy(win, how);
    await within(
      SvalPanel.observer?.settled(),
      10_000,
      "SvalPanel.observer settling"
    );

    const after = JSON.parse(await treeJson(engine));
    Assert.ok(made in after, "the workspace was kept");
  });
}

/**
 * Closing an agent's window deletes nothing either. An agent's workspace is a
 * workspace, and its window closes the same way (spec §5.4).
 */
add_task(async function closing_an_agents_window_keeps_its_workspace() {
  const { engine } = await withSwitcherTabs();

  const agentWs = crypto.randomUUID();
  const agentTab = crypto.randomUUID();
  const now = Date.now();
  await engine.mutate({
    kind: "addAgentWorkspace",
    name: "Test Agent",
    agentLabel: "Test Agent",
    id: agentWs,
    now,
  });
  leftWhenTheTaskEnds([agentWs]);
  await engine.mutate({
    kind: "addTab",
    parent: agentWs,
    name: "Agent page",
    url: `${ROOT}sval_switcher_page.sjs?%3Ctitle%3EAgent%20page%3C/title%3E`,
    id: agentTab,
    now,
  });
  await SvalPanel.refresh();

  const win = await tearOff(agentWs);
  await settleBoth(engine, win);
  Assert.equal(
    SvalWindowWorkspace.of(win).id,
    agentWs,
    "the window shows the agent's workspace"
  );

  await closeWindowBy(win, "window");
  const after = JSON.parse(await treeJson(engine));
  Assert.ok(agentWs in after, "the agent's workspace was kept");
  Assert.ok(agentTab in after, "and so was its tab");
});

/**
 * A window on a workspace of the task's, beside this one, with everything
 * either window had to write in the document.
 *
 * @returns {Promise<object>} `engine`, the window `win`, and the workspace's
 *   `tab` there with its node `id`.
 */
async function withTornOffWindow() {
  const { ids, engine } = await withSwitcherTabs();
  const win = await tearOff(ids.workspaces[1]);
  await settleBoth(engine, win);
  const [, id] = ids.tabs;
  const tab = win.SvalPanel.observer.tabFor(id);
  Assert.ok(tab, "the torn-off window holds its workspace's tab");
  return { engine, win, tab, id };
}

/**
 * What the profile's folder holds for the tree, which is what the next
 * launch reads: the engine's own copy in memory cannot answer for it.
 *
 * @param {object} engine A `SvalEngine`.
 * @returns {Promise<object>} the published nodes, by id.
 */
async function publishedNodes(engine) {
  return JSON.parse(await engine.publishedTree(SYNC_DOCUMENT)).nodes;
}

/**
 * A tab closed just before its window is still closed at the next launch.
 * The passes Sval runs on its own are off here, so the window's last flush
 * is the one thing that can publish the close.
 */
add_task(async function a_tab_closed_as_its_window_closes_is_published() {
  const { engine, win } = await withTornOffWindow();
  const extra = await within(
    BrowserTestUtils.openNewForegroundTab(
      win.gBrowser,
      "https://example.com/extra"
    ),
    10_000,
    "a second tab's load"
  );
  await settleBoth(engine, win);
  const id = taggedId(extra);
  await engine.sync(SYNC_DOCUMENT, Date.now());
  Assert.ok(
    id in (await publishedNodes(engine)),
    "test setup: the open tab was published"
  );

  win.gBrowser.removeTab(extra);
  await closeWindowBy(win, "window");

  Assert.ok(
    !(id in (await publishedNodes(engine))),
    "the close reached the folder as the window went"
  );
});

/**
 * The same for a page: the address a tab committed as its window closed is
 * the one the next launch restores.
 */
add_task(async function a_page_opened_as_its_window_closes_is_published() {
  const { engine, win, tab, id } = await withTornOffWindow();
  const url = "https://example.org/last";

  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, url);
  await committed(tab.linkedBrowser, url);
  await closeWindowBy(win, "window");

  Assert.equal(
    (await publishedNodes(engine))[id]?.content?.url,
    url,
    "the new address reached the folder as the window went"
  );
});

/**
 * When a tab was last looked at is kept on this device alone, and a tab
 * selected just before its window closes has that written too.
 */
add_task(async function a_tab_selected_as_its_window_closes_is_remembered() {
  const { engine, win, tab, id } = await withTornOffWindow();
  const { settings } = win.SvalPanel;
  await within(
    BrowserTestUtils.openNewForegroundTab(
      win.gBrowser,
      "https://example.com/front"
    ),
    10_000,
    "the load of a tab in front"
  );
  await settleBoth(engine, win);
  await settings.flushPending();
  const before = (await IOUtils.readJSON(settings.path)).lastActive[id] ?? 0;

  await selectTab(tab);
  await closeWindowBy(win, "window");

  Assert.greater(
    (await IOUtils.readJSON(settings.path)).lastActive[id],
    before,
    "the settings file holds the selection once the window has gone"
  );
});

/**
 * A workspace another device took up and worked in while offline survives
 * this device closing its window on it untouched. The close deletes the
 * workspace, because nothing this device can see has touched it. The other
 * device's browsing is an edit to the workspace this one never saw, so once
 * the two sync the workspace is back with that device's tabs in it.
 */
add_task(
  async function a_workspace_another_device_worked_in_survives_the_close() {
    const { engine, win, shown, home } = await withNewWindowOnNewWorkspace();
    const keys = await svalKeys();
    await engine.sync(SYNC_DOCUMENT, Date.now());
    const peer = new SvalEngine({
      root: engine.root,
      ...keys,
      deviceId: randomBytes(16),
    });
    atTaskEnd(() => stopEngine(peer));
    await peer.sync(SYNC_DOCUMENT, Date.now());
    Assert.ok(
      shown in (await nodes(peer)),
      "test setup: the other device has the workspace"
    );

    // The other device browses in the workspace and runs no pass, so this
    // device's close cannot have seen it.
    await peer.mutate({
      kind: "setContent",
      id: home,
      name: "Example",
      url: "https://example.com/",
      icon: null,
      now: Date.now(),
    });
    const opened = await peer.mutate({
      kind: "addTab",
      parent: shown,
      name: "Example",
      url: "https://example.org/",
      id: crypto.randomUUID(),
      now: Date.now(),
    });

    await closeWindowBy(win, "window");
    Assert.ok(
      !(shown in (await nodes(engine))),
      "the close deleted the workspace this device saw untouched"
    );

    await peer.sync(SYNC_DOCUMENT, Date.now());
    await engine.sync(SYNC_DOCUMENT, Date.now());
    await SvalPanel.refresh();

    for (const [device, held] of [
      ["the other device", await nodes(peer)],
      ["this device", await nodes(engine)],
    ]) {
      Assert.equal(
        held[shown]?.kind,
        "workspace",
        `the workspace is one on ${device}`
      );
      Assert.equal(
        held[opened]?.placement.parent,
        shown,
        `with the tab opened there, on ${device}`
      );
      Assert.equal(
        held[home]?.placement.parent,
        shown,
        `and the tab browsed in, on ${device}`
      );
      Assert.equal(
        held[home]?.content.url,
        "https://example.com/",
        `where it was taken, on ${device}`
      );
    }
  }
);
