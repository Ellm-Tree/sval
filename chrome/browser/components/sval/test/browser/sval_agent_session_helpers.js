/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the agent session files share: a connection to Sval's listener as
 * sval-mcp opens one, below `agentSetup`, for tasks about the protocol and
 * pairing themselves. Each file loads this with `loadSubScript` into its own
 * scope.
 */

/* exported SvalAgents, connectAgent, reconnectAgent, credentialsOf,
            pairAgent, freshLaunch, pairingAlert, agentsWorkspaces,
            alertOpenAnywhere */

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { SvalTestAgentClient } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestAgentClient.sys.mjs"
);

/**
 * What sval-mcp says of a launch of its own: a fresh one names a new agent.
 *
 * @param {object} [fields] Replaces its fields.
 * @returns {{id: string, dir: string, started: number}}
 */
function freshLaunch(fields = {}) {
  return {
    id: crypto.randomUUID().replaceAll("-", "").slice(0, 16),
    dir: "",
    started: Date.now(),
    ...fields,
  };
}

/**
 * Opens a connection to Sval's listener, past the handshake, unpaired. It
 * closes when the task ends, and every agent it paired is unpaired and its
 * workspace removed.
 *
 * @param {object} [options]
 * @param {object|null} [options.launch] What sval-mcp says of its launch.
 * @returns {Promise<object>} `client`; `identify(info)`, which says who the
 *   agent's client is on every request after, as sval-mcp does from the
 *   agent's MCP session; `send(method, params)`, which sends a
 *   request and returns its id; `reply(id)`; `request(method, params)`,
 *   which sends one and waits for its reply; `call(name, args)`, which
 *   calls a tool and answers its result; `notify(method, params)`;
 *   `pairing(args, tool)`, which sends a pairing call and returns its id;
 *   and `paired()`, the agent its `ctl.paired` frame names, once it has
 *   come.
 */
async function connectAgent({ launch = freshLaunch() } = {}) {
  const { port, token } = await agentAccessForTask();
  const client = await SvalTestAgentClient.connect(port, token);
  atTaskEnd(async () => {
    client.close();
    const ids = new Set(
      client.frames.filter(f => f.ctl?.paired).map(f => f.ctl.paired.agent_id)
    );
    if (!ids.size) {
      return;
    }
    if (!SvalAgents.store) {
      await agentAccessForTask();
    }
    const workspaces = SvalAgents.store
      .agents()
      .filter(a => ids.has(a.agentId))
      .flatMap(a => a.workspaces.map(w => w.workspaceId));
    for (const id of ids) {
      await SvalAgents.unpair(id);
    }
    for (const ws of workspaces) {
      await removeWorkspace(ws);
    }
  });
  client.sendFrame({
    hello: AGENT_HELLO,
    pair: true,
    proof: client.proof,
    ...(launch && { launch }),
  });
  await client.waitFor(f => f.ctl?.ready === "unpaired");
  return sessionOver(client);
}

/**
 * What a task says over a connection that is past its handshake.
 *
 * @param {object} client `SvalTestAgentClient.connect`'s.
 * @returns {object} What `connectAgent` describes.
 */
function sessionOver(client) {
  let nextId = 1;
  let clientInfo = null;
  const send = (method, params) => {
    const id = nextId++;
    client.sendFrame({
      mcp: { jsonrpc: "2.0", id, method, params },
      ...(clientInfo && { client: clientInfo }),
    });
    return id;
  };
  const reply = async id =>
    (await client.waitFor(f => f.mcp?.id === id && !f.mcp.method, 60_000)).mcp;
  const request = (method, params) => reply(send(method, params));
  return {
    client,
    identify(info) {
      clientInfo = info;
    },
    send,
    reply,
    request,
    call: async (name, args = {}) =>
      (await request("tools/call", { name, arguments: args })).result,
    notify: (method, params) =>
      client.sendFrame({ mcp: { jsonrpc: "2.0", method, params } }),
    pairing: (args = { task: AGENT_LABEL }, tool = "request_shared_pairing") =>
      send("tools/call", { name: tool, arguments: args }),
    async paired() {
      const { ctl } = await client.waitFor(f => f.ctl?.paired, 60_000);
      const agentId = ctl.paired.agent_id;
      return {
        agentId,
        secret: ctl.paired.secret,
        record: SvalAgents.store.agents().find(a => a.agentId === agentId),
      };
    },
  };
}

/**
 * The agent and secret Sval handed `client` when the user paired it, which
 * its sval-mcp keeps for its next connection.
 *
 * @param {object} client `SvalTestAgentClient.connect`'s.
 * @returns {{agentId: string, secret: string}}
 */
function credentialsOf(client) {
  const { agent_id: agentId, secret } = client.frames.find(f => f.ctl?.paired)
    .ctl.paired;
  return { agentId, secret };
}

/**
 * Opens a connection as a paired agent's sval-mcp does on a later launch:
 * its handshake carries the agent's id and secret, so no alert asks. It
 * closes when the task ends. The workspaces its session makes are the
 * agent's, and go with the agent when the connection that paired it ends
 * (`connectAgent`).
 *
 * @param {{agentId: string, secret: string}} credentials
 * @param {object} [options]
 * @param {string} [options.workspace] The workspace its sval-mcp held on
 *   its last connection.
 * @param {object} [options.caller] Who sval-mcp says reached it over the
 *   tailnet.
 * @param {object|null} [options.launch] What sval-mcp says of its launch.
 * @returns {Promise<object>} What `connectAgent` returns, with `answer`,
 *   the frame Sval answered the handshake with.
 */
async function reconnectAgent(
  { agentId, secret },
  { workspace, caller, launch = freshLaunch() } = {}
) {
  const { port, token } = await agentAccessForTask();
  const client = await SvalTestAgentClient.connect(port, token);
  atTaskEnd(() => client.close());
  client.sendFrame({
    hello: AGENT_HELLO,
    agent_id: agentId,
    secret,
    proof: client.proof,
    ...(launch && { launch }),
    ...(workspace && { workspace }),
    ...(caller && { caller }),
  });
  const answer = await client.waitFor(f => f.ctl?.ready || f.ctl?.refused);
  return { ...sessionOver(client), answer };
}

/**
 * Pairs `agent`: says who its client is, asks with `args`, and presses Pair
 * on the alert.
 *
 * @param {object} agent What `connectAgent` returned.
 * @param {object} [options]
 * @param {object} [options.args] request_shared_pairing's arguments.
 * @param {object} [options.clientInfo] Who the agent's client says it is.
 * @returns {Promise<{result: object, agentId: string, secret: string,
 *   record: object}>}
 */
async function pairAgent(
  agent,
  { args = { task: AGENT_LABEL }, clientInfo = { name: AGENT_LABEL } } = {}
) {
  agent.identify(clientInfo);
  const id = agent.pairing(args);
  await pair(await pairingAlert());
  const { result } = await agent.reply(id);
  return { result, ...(await agent.paired()) };
}

/**
 * The pairing request's line, once it has drawn (`agentPairingLine`).
 *
 * @returns {Promise<Element>}
 */
async function pairingAlert() {
  return agentPairingLine();
}

/** @returns {boolean} Whether any agent's request waits for an answer. */
function alertOpenAnywhere() {
  const { pendingRequests } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs"
  );
  return !!pendingRequests().length;
}

/**
 * @returns {Promise<string[]>} The ids of the agents' workspaces the
 *   document holds now.
 */
async function agentsWorkspaces() {
  const { nodes } = await SvalPanel.engine.tree();
  return Object.entries(nodes)
    .filter(([, node]) => node.kind === "workspace" && node.agent)
    .map(([id]) => id);
}
