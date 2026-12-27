/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_agent_session_helpers.js */

/**
 * An agent closes its window when it is done, and its workspace keeps its
 * tabs for when it comes back. A workspace no agent has come back to for
 * longer than the setting is deleted once no window shows it.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_session_helpers.js",
  this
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
 * Pairs an agent and adds a workspace of the user's that no window shows,
 * which a window left without one would take.
 *
 * @returns {Promise<{agent: object, workspaceId: string, free: string}>}
 */
async function agentBesideAFreeWorkspace() {
  const agent = await connectAgent();
  const paired = await pairAgent(agent);
  const [{ workspaceId }] = paired.record.workspaces;
  const free = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "The user's own",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(free));
  await SvalPanel.refresh();
  return { agent, workspaceId, free };
}

/**
 * Closes `win` as the task ends, if it is still open.
 *
 * @param {Window} win
 */
function closeAtTaskEnd(win) {
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    }
  });
}

add_task(async function an_agents_window_closes_with_its_workspace() {
  const { windowForWorkspace } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentTabs.sys.mjs"
  );
  const { agent, workspaceId, free } = await agentBesideAFreeWorkspace();
  const win = expectOpened(
    await within(
      windowForWorkspace(workspaceId, { open: true }),
      20_000,
      "a window opening on the agent's workspace"
    )
  );
  closeAtTaskEnd(win);
  const closed = BrowserTestUtils.windowClosed(win);
  const reply = await agent.call("delete_workspace");
  Assert.ok(!reply.isError, "the agent deletes its workspace");
  await within(closed, 10_000, "the agent's window closing");
  Assert.ok(!window.closed, "the user's window stays open");
  Assert.equal(
    await windowForWorkspace(free),
    null,
    "and no window came up on the user's other workspace"
  );
});

add_task(async function a_users_window_outlives_the_agents_workspace() {
  const { agent, workspaceId, free } = await agentBesideAFreeWorkspace();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window of the user's opening"
  );
  closeAtTaskEnd(win);
  await within(win.SvalPanel.started, 20_000, "its panel's startup");
  const shown = SvalWindowWorkspace.of(win);
  const own = shown.id;
  await within(shown.switchTo(workspaceId), 10_000, "it switching");
  Assert.equal(shown.id, workspaceId, "the user watches the agent in it");

  const reply = await agent.call("delete_workspace");
  Assert.ok(!reply.isError, "the agent deletes its workspace");
  await within(
    TestUtils.waitForCondition(
      () => [own, free].includes(shown.id),
      "the window shows one of the user's workspaces"
    ),
    10_000,
    "the window moving on"
  );
  Assert.ok(!win.closed, "the user's window stays open");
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
  // Paired long ago, last used then, and held by no session since.
  const { agentId } = await SvalAgents.store.pair({
    label: "Old Agent",
    workspaceId,
    client: "claude-code",
    dir: "/work/sval",
    started: 1_700_000_000_000,
    lastUsed: 1_700_000_000_000,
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

const DAY_MS = 24 * 60 * 60 * 1000;

/**
 * The sweep spares every workspace while the setting is Never, one used
 * within the setting, and one a session holds, however long ago it was
 * made.
 */
add_task(async function the_sweep_keeps_a_recent_or_held_workspace() {
  const idle = await connectAgent();
  const paired = await pairAgent(idle);
  const [{ workspaceId: idleWs }] = paired.record.workspaces;
  const busy = await reconnectAgent(paired);
  await busy.call("set_task", { task: "Busy" });
  const workspaces = () =>
    SvalAgents.store
      .agents()
      .find(a => a.agentId === paired.agentId)
      .workspaces.map(w => w.workspaceId);
  const heldWs = workspaces().at(-1);
  Assert.notEqual(heldWs, idleWs, "the second session has its own");
  idle.client.close();
  const later = Date.now() + 31 * DAY_MS;
  const sweep = now =>
    within(SvalAgents.sweepIdleWorkspaces(now), 20_000, "the sweep");

  await SpecialPowers.pushPrefEnv({
    set: [[SvalAgents.WORKSPACE_RETENTION_PREF, 0]],
  });
  Assert.deepEqual(await sweep(later), [], "Never keeps every workspace");
  await SpecialPowers.popPrefEnv();
  Assert.deepEqual(
    await sweep(Date.now() + 29 * DAY_MS),
    [],
    "a workspace used within the setting stays"
  );
  // The idle session's close reaches Sval on a later turn, and a workspace
  // stays while its session holds it.
  let deleted;
  await TestUtils.waitForCondition(async () => {
    deleted = await sweep(later);
    return deleted.length;
  }, "the idle session's workspace goes once its session has closed");
  Assert.deepEqual(deleted, [idleWs], "and the held one stays");
  const { nodes } = await SvalPanel.engine.tree();
  Assert.ok(!(idleWs in nodes) && heldWs in nodes, "in the document too");
  Assert.deepEqual(workspaces(), [heldWs], "and on the agent's record");
});

/**
 * A workspace's age counts from its uses on record. One with no use on
 * record is kept, however long ago its session says it started.
 */
add_task(async function the_sweep_counts_only_recorded_uses() {
  const agent = await connectAgent();
  const paired = await pairAgent(agent);
  agent.client.close();
  // A workspace of the agent that no session has held, so only the record
  // decides.
  const legacy = await SvalPanel.engine.mutate({
    kind: "addAgentWorkspace",
    name: "Legacy",
    agentLabel: paired.record.label ?? "Agent",
    id: crypto.randomUUID(),
  });
  atTaskEnd(async () => {
    await removeWorkspace(legacy);
    await SvalAgents.store?.workspaceDeleted(legacy);
  });
  await SvalAgents.store.addWorkspace(paired.agentId, legacy, { started: 1 });
  const deleted = await within(
    SvalAgents.sweepIdleWorkspaces(Date.now() + 31 * DAY_MS),
    20_000,
    "the sweep"
  );
  Assert.ok(!deleted.includes(legacy), "no use on record: it stays");
});

/**
 * Unpairing keeps an agent's workspaces unless the user deletes them with
 * it. A kept one is still the sweep's to delete once it has gone unused.
 */
add_task(async function the_sweep_deletes_a_workspace_an_unpaired_agent_left() {
  const agent = await connectAgent();
  const paired = await pairAgent(agent);
  const [{ workspaceId }] = paired.record.workspaces;
  // The connection that paired finds no agent to take the workspace from
  // when the task ends.
  atTaskEnd(async () => {
    await removeWorkspace(workspaceId);
    await SvalAgents.store?.workspaceDeleted(workspaceId);
  });
  const kept = () => SvalAgents.store.keptWorkspaces().map(w => w.workspaceId);
  Assert.ok(await SvalAgents.unpair(paired.agentId), "it was paired");
  Assert.ok(
    workspaceId in (await SvalPanel.engine.tree()).nodes,
    "its workspace stays"
  );
  Assert.ok(kept().includes(workspaceId), "on record as kept");

  const later = Date.now() + 31 * DAY_MS;
  // Unpairing closes the agent's connection, which holds the workspace
  // until Sval has heard the close.
  let deleted;
  await TestUtils.waitForCondition(async () => {
    deleted = await within(
      SvalAgents.sweepIdleWorkspaces(later),
      20_000,
      "the sweep"
    );
    return deleted.length;
  }, "the sweep deletes it once it has gone unused");
  Assert.deepEqual(deleted, [workspaceId]);
  Assert.ok(
    !(workspaceId in (await SvalPanel.engine.tree()).nodes),
    "it is gone from the document"
  );
  Assert.ok(!kept().includes(workspaceId), "and from the record");
});
