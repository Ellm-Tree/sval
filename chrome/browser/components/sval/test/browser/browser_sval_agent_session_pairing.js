/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_agent_session_helpers.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * Pairing an agent over Sval's listener and what its session answers once
 * paired (agent-control spec §3.2): the secret goes to sval-mcp alone, the
 * task names the workspace, connections of one launch share one pairing,
 * and every refusal is a tool error the agent can read.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_session_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);
const { MAX_WAITING_CALLS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs"
);
const { POLITE_RATE_PREF, politeRules } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentPolite.sys.mjs"
);
const { politeSentence } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentToolsWorkspace.sys.mjs"
);

const { isIsolated } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);
const { SESSION_TOOLS, TOOLS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentToolTable.sys.mjs"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

const bodyOf = result => JSON.parse(result.content[0].text);
const errorOf = result => bodyOf(result).error;

/**
 * Asks to pair from each of `agents` at once, and waits for the one alert
 * they share.
 *
 * @param {object[]} agents What `connectAgent` returned, each.
 * @returns {Promise<{ids: number[], doc: Document}>}
 */
async function pairTogether(agents) {
  for (const agent of agents) {
    agent.identify({ name: AGENT_LABEL });
  }
  const ids = agents.map(agent => agent.pairing());
  return { ids, doc: await pairingAlert() };
}

add_task(
  async function allowing_pairs_and_hands_the_secret_to_the_bridge_only() {
    const agent = await connectAgent();
    const before = await agentsWorkspaces();
    const { result, secret, record } = await pairAgent(agent, {
      clientInfo: { name: "Claude Code" },
    });
    Assert.ok(!result.isError);
    Assert.ok(/^[0-9a-f]{64}$/.test(secret), "sval-mcp gets the secret");
    Assert.ok(
      !JSON.stringify(result).includes(secret),
      "the secret never reaches the model"
    );
    const frames = agent.client.frames;
    Assert.less(
      frames.findIndex(f => f.ctl?.paired),
      frames.findIndex(f => f.mcp?.id === 1),
      "secret before result"
    );
    Assert.ok(
      frames.some(f => f.mcp?.method === "notifications/tools/list_changed")
    );
    Assert.equal(record.label, "Claude Code");
    Assert.deepEqual(
      (await agentsWorkspaces()).filter(ws => !before.includes(ws)),
      record.workspaces.map(w => w.workspaceId),
      "one workspace made, the session's"
    );
    Assert.stringContains(
      result.content[0].text,
      record.workspaces[0].workspaceId,
      "and the agent is given its id"
    );

    const { result: list } = await agent.request("tools/list");
    const names = list.tools.map(t => t.name);
    Assert.deepEqual(names.slice(0, 5), [
      "list_tabs",
      "set_task",
      "use_workspace",
      "close_window",
      "delete_workspace",
    ]);
    Assert.ok(names.includes("open_tab"), "and the agent's tools");
    Assert.deepEqual(
      list.tools[0].annotations,
      { readOnlyHint: true },
      "list_tabs is read-only"
    );
  }
);

add_task(async function denying_pairs_nothing() {
  const agent = await connectAgent();
  const before = await agentsWorkspaces();
  const id = agent.pairing();
  (await pairingAlert()).querySelector('[data-choice="deny"]').click();
  const { result } = await agent.reply(id);
  Assert.equal(errorOf(result), "pairing_denied");
  Assert.ok(!agent.client.frames.some(f => f.ctl?.paired), "no secret");
  Assert.deepEqual(await agentsWorkspaces(), before, "no workspace");
});

add_task(async function concurrent_pairing_requests_share_one_alert() {
  const agent = await connectAgent();
  const alerts = countAlerts();
  const first = agent.pairing();
  const second = agent.pairing();
  await pair(await pairingAlert());
  for (const id of [first, second]) {
    Assert.ok(!(await agent.reply(id)).result.isError, `request ${id}`);
  }
  Assert.equal(alerts.opened, 1, "one alert");
  Assert.equal(
    agent.client.frames.filter(f => f.ctl?.paired).length,
    1,
    "one secret"
  );
});

add_task(async function a_paired_agent_lists_its_own_workspace() {
  const agent = await connectAgent();
  const { agentId, record } = await pairAgent(agent, {
    args: { task: "Compare prices" },
  });
  const { result } = await agent.request("tools/call", {
    name: "list_tabs",
    arguments: {},
  });
  Assert.deepEqual(bodyOf(result), {
    workspace: "Compare prices",
    workspace_id: record.workspaces[0].workspaceId,
    tabs: [],
    polite: politeRules(agentId),
  });
});

/**
 * A refused call is a tool error: JSON carrying its code, and the tab it
 * names once its arguments are checked.
 */
add_task(async function every_refusal_is_a_tool_error_naming_its_tab() {
  const agent = await connectAgent();
  await pairAgent(agent);
  const call = async (name, args) =>
    (await agent.request("tools/call", { name, arguments: args })).result;

  const unchecked = await call("get_snapshot", {});
  Assert.ok(unchecked.isError);
  Assert.equal(errorOf(unchecked), "invalid_arguments");
  Assert.equal(bodyOf(unchecked).tab, undefined, "unchecked names no tab");

  const elsewhere = await call("get_snapshot", { tab: "no-such-tab" });
  Assert.ok(elsewhere.isError);
  Assert.equal(errorOf(elsewhere), "not_controlled");
  Assert.equal(bodyOf(elsewhere).tab, "no-such-tab", "checked names its tab");

  Assert.equal(errorOf(await call("nope", {})), "unknown_tool");
});

/**
 * The user tells agents apart by what each is doing, so the task names the
 * workspace, and the client names the agent wherever Sval says what it does.
 */
add_task(
  async function the_task_names_the_workspace_and_the_client_the_agent() {
    const agent = await connectAgent({
      launch: freshLaunch({ dir: "/work/sval", started: 1_700_000_000_000 }),
    });
    const { record } = await pairAgent(agent, {
      args: { task: "Fix login redirect" },
      clientInfo: { name: "claude-code" },
    });
    Assert.equal(record.label, "claude-code", "the client names the agent");
    Assert.equal(record.client, "claude-code");
    const [workspace] = record.workspaces;
    Assert.equal(workspace.task, "Fix login redirect");
    Assert.equal(workspace.dir, "/work/sval");
    Assert.equal(workspace.started, 1_700_000_000_000);
    const { nodes } = await SvalPanel.engine.tree();
    Assert.equal(
      nodes[workspace.workspaceId].content.name,
      "Fix login redirect",
      "the task names the workspace"
    );
    const { result } = await agent.request("tools/call", {
      name: "list_tabs",
      arguments: {},
    });
    Assert.equal(bodyOf(result).workspace, "Fix login redirect");
  }
);

add_task(async function the_agent_is_named_by_its_clients_title() {
  const title = "Claude Code";
  const model = "Opus 5.5";
  const agent = await connectAgent();
  const { record } = await pairAgent(agent, {
    args: { task: "Compare prices", model },
    clientInfo: { name: "claude-code", title },
  });
  Assert.equal(record.label, title, "one agent, whatever model a session runs");
  Assert.equal(record.client, title);
  Assert.equal(record.workspaces[0].model, model, "kept with its workspace");
});

/**
 * A paired agent renames its workspace when it moves on to other work, and
 * a pairing tool called once paired does the same.
 */
add_task(async function a_paired_agent_renames_its_workspace_for_a_new_task() {
  const agent = await connectAgent();
  const { record } = await pairAgent(agent, { args: { task: "First job" } });
  const nameNow = async () =>
    (await SvalPanel.engine.tree()).nodes[record.workspaces[0].workspaceId]
      .content.name;
  for (const [tool, task] of [
    ["set_task", "Second job"],
    ["request_shared_pairing", "Third job"],
  ]) {
    const { result } = await agent.request("tools/call", {
      name: tool,
      arguments: { task },
    });
    Assert.ok(!result.isError, tool);
    Assert.equal(await nameNow(), task, `${tool} renames the workspace`);
    const listed = await agent.request("tools/call", {
      name: "list_tabs",
      arguments: {},
    });
    Assert.equal(bodyOf(listed.result).workspace, task);
    const bad = await agent.request("tools/call", {
      name: tool,
      arguments: { task: "‮" },
    });
    Assert.equal(errorOf(bad.result), "invalid_arguments");
    Assert.equal(await nameNow(), task, "a task Sval cannot show renames none");
  }
});

/**
 * Connections that say one launch id are sessions of one app: they raise one
 * alert between them, Allow pairs them as one agent, and each has a
 * workspace of its own. Two ids are two apps, and pair as two.
 */
add_task(async function one_launch_pairs_once_and_two_pair_twice() {
  const launch = freshLaunch();
  const same = [await connectAgent({ launch }), await connectAgent({ launch })];
  const alerts = countAlerts();
  const { ids, doc } = await pairTogether(same);
  await pair(doc);
  for (const [i, agent] of same.entries()) {
    Assert.ok(!(await agent.reply(ids[i])).result.isError);
  }
  const [a, b] = await Promise.all(same.map(agent => agent.paired()));
  Assert.equal(a.agentId, b.agentId, "one agent");
  Assert.equal(alerts.opened, 1, "one alert");
  Assert.equal(
    SvalAgents.store.agents().find(x => x.agentId === a.agentId).workspaces
      .length,
    2,
    "a workspace for each session"
  );

  const two = [await connectAgent(), await connectAgent()];
  for (const agent of two) {
    await pairAgent(agent);
  }
  const [c, d] = await Promise.all(two.map(agent => agent.paired()));
  Assert.notEqual(c.agentId, d.agentId, "two apps pair as two");
  Assert.notEqual(
    c.record.workspaces[0].workspaceId,
    d.record.workspaces[0].workspaceId
  );
});

/**
 * An app whose sval-mcp lost its secret pairs again as the agent it was, so
 * Settings lists it once and its rules still apply.
 */
add_task(async function an_app_that_pairs_again_keeps_its_agent() {
  const launch = freshLaunch();
  const first = await pairAgent(await connectAgent({ launch }));
  await SvalAgents.store.setSiteOpen(first.agentId, "example.com", "allow");
  await SvalAgents.store.setFilePermission(
    first.agentId,
    "changes",
    "example.com",
    "allow"
  );
  const again = await pairAgent(await connectAgent({ launch }));
  Assert.equal(again.agentId, first.agentId, "the same agent");
  Assert.equal(
    SvalAgents.store.agents().filter(a => a.agentId === first.agentId).length,
    1
  );
  const kept = SvalAgents.store.policyOf(first.agentId);
  Assert.equal(kept.sites["example.com"], "allow", "its rules stay");
  Assert.equal(kept.changes["example.com"], "allow");
});

add_task(async function a_denied_shared_pairing_denies_both() {
  const launch = freshLaunch();
  const agents = [
    await connectAgent({ launch }),
    await connectAgent({ launch }),
  ];
  const before = await agentsWorkspaces();
  const { ids, doc } = await pairTogether(agents);
  doc.querySelector('[data-choice="deny"]').click();
  for (const [i, agent] of agents.entries()) {
    Assert.equal(errorOf((await agent.reply(ids[i])).result), "pairing_denied");
  }
  Assert.deepEqual(await agentsWorkspaces(), before, "no workspace");
});

/** One connection leaving does not stop the other from pairing. */
add_task(async function a_shared_pairing_survives_one_side_closing() {
  const launch = freshLaunch();
  const agents = [
    await connectAgent({ launch }),
    await connectAgent({ launch }),
  ];
  const before = await agentsWorkspaces();
  const { ids, doc } = await pairTogether(agents);
  agents[0].client.close();
  await pair(doc);
  Assert.ok(!(await agents[1].reply(ids[1])).result.isError);
  const { record } = await agents[1].paired();
  Assert.ok(record, "the open side is paired");
  Assert.deepEqual(
    (await agentsWorkspaces()).filter(ws => !before.includes(ws)).sort(),
    record.workspaces.map(w => w.workspaceId).sort(),
    "the workspaces made are the agent's"
  );
});

/**
 * Sites' tools join a paired agent's list when the user lets sites offer
 * them, and the agent is told its tools changed (site-tools spec §5.1).
 */
add_task(async function site_tools_come_and_go_with_list_changed() {
  await SpecialPowers.pushPrefEnv({
    set: [[SvalAgents.PAGE_TOOLS_PREF, false]],
  });
  const agent = await connectAgent();
  await pairAgent(agent);
  const names = async () =>
    (await agent.request("tools/list")).result.tools.map(t => t.name);
  const changed = () =>
    agent.client.frames.filter(
      f => f.mcp?.method === "notifications/tools/list_changed"
    ).length;
  Assert.ok(!(await names()).includes("list_page_tools"));
  const before = changed();
  await SpecialPowers.pushPrefEnv({
    set: [[SvalAgents.PAGE_TOOLS_PREF, true]],
  });
  await agent.client.waitFor(
    () => changed() > before,
    10_000,
    "the agent is told its tools changed"
  );
  Assert.ok((await names()).includes("list_page_tools"), "they join the list");
  await SpecialPowers.popPrefEnv();
  await agent.client.waitFor(
    () => changed() > before + 1,
    10_000,
    "and again as they go"
  );
  Assert.ok(!(await names()).includes("list_page_tools"), "they leave it");
});

/**
 * The agent is told the rules Be polite holds it to: in list_tabs's result
 * and description, and, when the user changes them, by list_changed.
 */
add_task(async function the_polite_rules_are_told_and_a_change_is_announced() {
  await SpecialPowers.pushPrefEnv({ clear: [[POLITE_RATE_PREF]] });
  const agent = await connectAgent();
  const { agentId } = await pairAgent(agent);
  const description = async () =>
    (await agent.request("tools/list")).result.tools.find(
      t => t.name === "list_tabs"
    ).description;
  const changed = () =>
    agent.client.frames.filter(
      f => f.mcp?.method === "notifications/tools/list_changed"
    ).length;
  const first = await description();
  Assert.ok(first.endsWith(politeSentence(politeRules(agentId))));
  const { result } = await agent.request("tools/call", {
    name: "list_tabs",
    arguments: {},
  });
  Assert.deepEqual(bodyOf(result).polite, politeRules(agentId));

  const before = changed();
  await SpecialPowers.pushPrefEnv({ set: [[POLITE_RATE_PREF, 2]] });
  await agent.client.waitFor(
    () => changed() > before,
    10_000,
    "a new rate is announced"
  );
  const second = await description();
  Assert.ok(second.endsWith(politeSentence(politeRules(agentId))));
  Assert.notEqual(second, first, "and the description says it");
});

/**
 * At most `MAX_WAITING_CALLS` calls of one connection wait for the user at
 * once. One more that would wait answers awaiting_approval at once, and a
 * call that does not wait still runs.
 */
add_task(async function a_ninth_waiting_call_answers_awaiting_approval() {
  const agent = await connectAgent();
  agent.identify({ name: AGENT_LABEL });
  const waiting = [];
  for (let i = 0; i < MAX_WAITING_CALLS; i++) {
    waiting.push(
      agent.send("tools/call", {
        name: "request_shared_pairing",
        arguments: { task: AGENT_LABEL },
        _meta: { progressToken: `wait-${i}` },
      })
    );
  }
  const doc = await pairingAlert();
  await agent.client.waitFor(
    () =>
      waiting.every(id =>
        agent.client.frames.some(
          f =>
            f.mcp?.method === "notifications/progress" &&
            f.mcp.params.progressToken === `wait-${waiting.indexOf(id)}`
        )
      ),
    10_000,
    "every call waiting for the user"
  );
  const { result } = await agent.reply(agent.pairing());
  Assert.equal(
    errorOf(result),
    "awaiting_approval",
    "one more answers at once"
  );
  Assert.ok(
    (await agent.request("tools/list")).result,
    "a request that does not wait"
  );
  await pair(doc);
  for (const id of waiting) {
    Assert.ok(!(await agent.reply(id)).result.isError, "those waiting pair");
  }
});

/**
 * An agent's sval-mcp keeps the secret and connects with it from then on:
 * paired from its handshake, with no alert, and given the tools the session
 * that paired was, each with the description and schema its model reads.
 */
add_task(async function a_paired_agent_connects_again_with_its_secret() {
  const first = await connectAgent();
  const paired = await pairAgent(first);
  const given = (await first.request("tools/list")).result.tools;
  first.client.close();

  const alerts = countAlerts();
  const again = await reconnectAgent(paired);
  Assert.deepEqual(again.answer, { ctl: { ready: "paired" } });
  const { tools } = (await again.request("tools/list")).result;
  Assert.equal(alerts.opened, 0, "with no alert");
  const names = tools.map(t => t.name);
  Assert.deepEqual(
    names,
    given.map(t => t.name),
    "it is given the tools its first session was"
  );
  for (const tool of TOOLS.filter(t => !t.when && !SESSION_TOOLS.includes(t))) {
    Assert.ok(names.includes(tool.name), `${tool.name} is listed`);
  }
  for (const tool of tools) {
    Assert.equal(typeof tool.description, "string", tool.name);
    Assert.greater(tool.description.length, 0, `${tool.name}'s description`);
    Assert.equal(tool.inputSchema.type, "object", `${tool.name}'s schema`);
  }
});

/**
 * Pairing adds a workspace, which the engine's one pass publishes for the
 * process. A window that hears of the change draws it and runs no pass of
 * its own.
 */
add_task(async function one_pairing_runs_one_sync_pass() {
  const agent = await connectAgent();
  let passes = 0;
  atTaskEnd(SvalPanel.engine.addPassListener(() => passes++));
  let told = 0;
  atTaskEnd(SvalAgents.addChangeListener(() => told++));
  const { record } = await pairAgent(agent);
  const [{ workspaceId }] = record.workspaces;
  await TestUtils.waitForCondition(() => told > 0, "the windows are told");
  // The window's own redraw for the change has started by now, and this one
  // ends after it, so a pass that redraw ran would have been counted.
  await SvalPanel.refresh();
  Assert.ok(workspaceId in SvalPanel.nodes, "the window draws the workspace");
  Assert.equal(told, 1, "once");
  Assert.equal(passes, 0, "and no window ran a pass for it");
  Assert.ok(
    await SvalPanel.engine.publishPending(),
    "the workspace waits for the engine's pass"
  );
  Assert.equal(passes, 1, "which is one pass");
});

/**
 * Every session of an app connects as the one agent the user allowed, with
 * no alert, and has no workspace until it makes one: its own, beside the
 * first session's, of the kind the user has chosen for the agent by then.
 */
add_task(async function a_second_session_makes_a_workspace_of_its_own() {
  const first = await connectAgent();
  const paired = await pairAgent(first);
  const [{ workspaceId: firstWs }] = paired.record.workspaces;
  const alerts = countAlerts();
  const second = await reconnectAgent(paired);
  Assert.deepEqual(second.answer, { ctl: { ready: "paired" } });
  Assert.equal(
    errorOf(await second.call("list_tabs")),
    "no_workspace",
    "it has none yet"
  );
  const before = await agentsWorkspaces();
  const made = await second.call("set_task", { task: "Second job" });
  Assert.ok(!made.isError, "set_task makes one");
  const [secondWs, ...others] = (await agentsWorkspaces()).filter(
    ws => !before.includes(ws)
  );
  Assert.ok(secondWs && !others.length, "one workspace is made");
  Assert.notEqual(secondWs, firstWs, "a workspace of its own");
  Assert.stringContains(made.content[0].text, secondWs, "its id");
  Assert.equal(alerts.opened, 0, "with no pairing alert");
  const isolated = async id =>
    isIsolated((await SvalPanel.engine.tree()).nodes, id);
  Assert.equal(await isolated(secondWs), false, "of the kind the user chose");

  // Connected before the user's change, so its workspace takes the kind as
  // it is when the workspace is made.
  const third = await reconnectAgent(paired);
  await SvalAgents.store.setIsolated(firstWs, true);
  await third.call("set_task", { task: "Third job" });
  const { workspaces } = SvalAgents.store
    .agents()
    .find(a => a.agentId === paired.agentId);
  Assert.deepEqual(workspaces.map(w => [w.workspaceId, w.task]).slice(0, 2), [
    [firstWs, AGENT_LABEL],
    [secondWs, "Second job"],
  ]);
  Assert.equal(workspaces.length, 3, "a workspace for each session");
  Assert.equal(workspaces[2].task, "Third job");
  Assert.equal(
    await isolated(workspaces[2].workspaceId),
    true,
    "and of the kind the user changed it to since"
  );
});

/**
 * While one session holds a workspace, another cannot take it, and once
 * that session is gone it can. A session that names the workspace it held
 * in its handshake has it back at its first call. A workspace of the user's
 * own is no session's to take.
 */
add_task(async function a_held_workspace_is_one_sessions_at_a_time() {
  const first = await connectAgent();
  const paired = await pairAgent(first);
  const [{ workspaceId }] = paired.record.workspaces;
  const other = await reconnectAgent(paired);
  Assert.equal(
    errorOf(await other.call("use_workspace", { workspace: workspaceId })),
    "workspace_in_use",
    "the first session has it"
  );
  first.client.close();
  await TestUtils.waitForCondition(
    async () =>
      !(await other.call("use_workspace", { workspace: workspaceId })).isError,
    "the workspace is free once its session is gone"
  );
  other.client.close();

  const back = await reconnectAgent(paired, { workspace: workspaceId });
  Assert.equal(
    bodyOf(await back.call("list_tabs")).workspace_id,
    workspaceId,
    "a session that names its workspace gets it back"
  );
  const users = await back.call("use_workspace", {
    workspace: SvalWindowWorkspace.of(window).id,
  });
  Assert.equal(errorOf(users), "not_found", "the user's own is not its");
});

/**
 * Deleting an agent's workspace, by the user or by the agent, leaves the
 * agent paired: its session has no workspace until it makes one, and its
 * next connection needs no alert.
 */
add_task(async function a_deleted_workspace_leaves_its_session_paired() {
  const agent = await connectAgent();
  const paired = await pairAgent(agent);
  const [{ workspaceId }] = paired.record.workspaces;
  await SvalPanel.refresh();
  await chooseOnWorkspace(workspaceId, "deleteWorkspace");
  await answerDialog();
  await dismissUndoMessage();
  Assert.equal(
    errorOf(await agent.call("list_tabs")),
    "no_workspace",
    "the user deleted it"
  );

  const before = await agentsWorkspaces();
  await agent.call("set_task", { task: "Again" });
  const [made] = (await agentsWorkspaces()).filter(ws => !before.includes(ws));
  Assert.ok(made, "set_task makes another");
  const deleted = await agent.call("delete_workspace");
  Assert.ok(!deleted.isError, "the agent deletes its own");
  Assert.ok(!(await agentsWorkspaces()).includes(made), "and it is gone");
  Assert.equal(errorOf(await agent.call("list_tabs")), "no_workspace");
  Assert.deepEqual(
    SvalAgents.store.agents().find(a => a.agentId === paired.agentId)
      .workspaces,
    [],
    "the agent is on record with no workspace"
  );
  agent.client.close();

  const alerts = countAlerts();
  const again = await reconnectAgent(paired);
  Assert.deepEqual(again.answer, { ctl: { ready: "paired" } }, "still paired");
  Assert.equal(
    errorOf(await again.call("list_tabs")),
    "no_workspace",
    "its next session is answered"
  );
  Assert.equal(alerts.opened, 0, "with no alert");
});

/**
 * Unpairing an agent closes its live connections, so it can do nothing more
 * after the user has removed it, and its secret is refused from then on.
 * Other agents' connections stay open.
 */
add_task(async function unpairing_closes_the_agents_connections() {
  const first = await connectAgent();
  const paired = await pairAgent(first);
  const [{ workspaceId }] = paired.record.workspaces;
  // Unpairing keeps the workspace on record, and the connection that paired
  // finds no agent to take it from when the task ends.
  atTaskEnd(async () => {
    await removeWorkspace(workspaceId);
    await SvalAgents.store?.workspaceDeleted(workspaceId);
  });
  const own = await reconnectAgent(paired);
  Assert.deepEqual(own.answer, { ctl: { ready: "paired" } });
  const other = await connectAgent();

  Assert.ok(await SvalAgents.unpair(paired.agentId), "it was paired");
  await first.client.closed;
  await own.client.closed;
  Assert.ok(
    (await other.request("tools/list")).result.tools,
    "another agent is still answered"
  );

  const again = await reconnectAgent(paired);
  Assert.deepEqual(again.answer, { ctl: { refused: "unknown_agent" } });
  await again.client.closed;
  Assert.ok(
    !(await SvalAgents.unpair(paired.agentId)),
    "nothing is left to unpair"
  );
});

/**
 * A `caller` speaks for a tailnet session only: an agent the user paired
 * here connects as itself, whatever its handshake says of a caller.
 */
add_task(async function an_agent_paired_here_is_never_labelled_by_a_caller() {
  const first = await connectAgent();
  const paired = await pairAgent(first, {
    clientInfo: { name: "Local Agent" },
  });
  const again = await reconnectAgent(paired, {
    caller: {
      login: "someone@example.com",
      node: "nDevbox",
      device: "devbox",
      tags: ["tag:agents"],
      client: "Cursor",
    },
  });
  Assert.deepEqual(again.answer, { ctl: { ready: "paired" } });
  const before = await agentsWorkspaces();
  const made = await again.call("set_task", { task: "Local job" });
  Assert.ok(!made.isError, "set_task makes a workspace");
  const [id] = (await agentsWorkspaces()).filter(ws => !before.includes(ws));
  const { nodes } = await SvalPanel.engine.tree();
  Assert.equal(nodes[id].agent.label, "Local Agent", "labelled for the agent");
  Assert.ok(
    !SvalAgents.store.workspaceOf(paired.agentId, id).caller,
    "no caller is kept"
  );
});
