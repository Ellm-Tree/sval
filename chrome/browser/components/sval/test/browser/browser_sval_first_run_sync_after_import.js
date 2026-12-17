/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The welcome's Set up sync shows Settings › Sync and devices in front when
 * the Workspace first run leaves already holds tabs, as one an import filled
 * does: the window restores that Workspace's tabs first, and Settings opens
 * after them.
 */

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_first_run_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_helpers.js",
  this
);

add_task(async function set_up_sync_shows_settings_over_restored_tabs() {
  keepFirstRunPrefs();
  const doc = await firstRunShown();
  await toQuestion(doc);
  await settled(doc);
  button(doc, "later").click();
  await TestUtils.waitForCondition(
    () => shownStep(doc) === STEPS.welcome,
    "Skip setup shows the welcome"
  );

  // Skip setup made the first Workspace, and an import fills it with tabs
  // while the welcome shows.
  const engine = SvalPanel.engine;
  const made = await workspacesInEngine();
  Assert.equal(made.length, 1, "the flow made one Workspace");
  const workspace = made[0];
  const imported = await engine.mutate({
    kind: "addTab",
    parent: workspace,
    name: "An imported page",
    url: "https://example.com/imported",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();

  const welcome = shownSection(doc);
  await settled(doc);
  welcome.querySelector(".sval-fr-set-up-sync").click();
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const isSettings = tab =>
    tab.linkedBrowser.currentURI.spec.startsWith("about:preferences");
  await TestUtils.waitForCondition(
    () => [...gBrowser.tabs].some(isSettings),
    "Set up sync opens Settings"
  );
  const settings = [...gBrowser.tabs].find(isSettings);
  expectOpened(settings);

  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    workspace,
    "the window shows the Workspace that holds the imported tab"
  );
  Assert.ok(
    [...gBrowser.tabs].some(
      tab => SvalPanel._modules.SvalTabs.nodeIdOf(tab) === imported
    ),
    "and has restored its tab"
  );
  Assert.equal(gBrowser.selectedTab, settings, "Settings is the tab shown");

  // The task's end closes the imported tab and keeps its node, so a row
  // closed on while its page loads turns its loading mark for good, and the
  // harness fails a file that ends with an animation running
  // (`ensureVsyncDisabled`).
  await TestUtils.waitForCondition(
    () =>
      SvalPanel.observer.isLoaded(imported) &&
      !SvalPanel.observer.isBusy(imported),
    "the imported page has loaded"
  );
});
