/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * An agent closes its window when it is done, and its workspace keeps its
 * tabs for when it comes back. A workspace no agent has come back to for
 * longer than the setting is deleted once no window shows it.
 */

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

add_task(async function an_agent_closes_its_window_and_keeps_its_tabs() {
  const { win, ws, call, raw, tabs } = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  const { tab } = await call("open_tab", { url: PAGE });
  const closed = BrowserTestUtils.windowClosed(win);
  const reply = await raw("close_window");
  Assert.ok(!reply.isError, "close_window succeeds");
  await within(closed, 10_000, "the agent's window closing");
  Assert.equal(await tabs.windowFor(ws), null, "no window shows the workspace");
  Assert.ok(!window.closed, "the user's window stays open");

  const { tabs: listed } = await call("list_tabs");
  Assert.deepEqual(
    listed.map(t => [t.tab, t.url]),
    [[tab, PAGE]],
    "the workspace keeps its tab"
  );

  const { snapshot } = await call("get_snapshot", { tab });
  Assert.ok(snapshot.length, "the agent can act in its tab again");
  const reopened = await tabs.windowFor(ws);
  Assert.ok(reopened && reopened !== window, "in a window of its own");
});

/**
 * The daily sweep deletes an agent workspace no session has held for longer
 * than the setting. One a window shows is in front of the user, who may be
 * reading its tabs, so it stays until that window has closed.
 */
add_task(async function the_sweep_keeps_an_agent_workspace_a_window_shows() {
  const { windowForWorkspace } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentTabs.sys.mjs"
  );
  await SpecialPowers.pushPrefEnv({ set: [[SvalAgents.PREF, true]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await TestUtils.waitForCondition(() => SvalAgents.store, "access is open");
  const { engine } = SvalPanel;
  const workspaceId = await engine.mutate({
    kind: "addAgentWorkspace",
    name: "Old Agent",
    agentLabel: "Old Agent",
    id: crypto.randomUUID(),
    now: Date.now(),
    isolated: false,
  });
  await SvalPanel.refresh();
  // Paired long ago, and held by no session since.
  const { agentId } = await SvalAgents.store.pair({
    label: "Old Agent",
    workspaceId,
    client: "claude-code",
    dir: "/work/sval",
    started: 1_700_000_000_000,
  });
  atTaskEnd(async () => {
    await SvalAgents.unpair(agentId);
    if (workspaceId in ((await engine.tree()).nodes ?? {})) {
      await removeWorkspace(workspaceId);
    }
    await SvalAgents.store?.workspaceDeleted(workspaceId);
    await SvalPanel.refresh();
  });

  const win = expectOpened(
    await within(
      windowForWorkspace(workspaceId, { open: true }),
      20_000,
      "a window opening on the agent's workspace"
    )
  );
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    }
  });
  await within(win.SvalPanel.started, 20_000, "its panel's startup");

  Assert.deepEqual(
    await within(
      SvalAgents.sweepIdleWorkspaces(Date.now()),
      20_000,
      "the sweep"
    ),
    [],
    "the sweep deletes nothing while a window shows the workspace"
  );
  Assert.ok(
    workspaceId in ((await engine.tree()).nodes ?? {}),
    "the workspace is still there"
  );
  Assert.ok(!win.closed, "and so is its window");

  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  Assert.deepEqual(
    await within(
      SvalAgents.sweepIdleWorkspaces(Date.now()),
      20_000,
      "the sweep"
    ),
    [workspaceId],
    "with no window showing it, the next sweep deletes it"
  );
});
