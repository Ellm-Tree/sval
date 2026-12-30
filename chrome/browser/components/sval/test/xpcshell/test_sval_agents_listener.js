/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The loopback listener agents connect to. Each task starts the listener
 * afresh on a profile with no agent directory (`freshListener`), on an
 * engine and local settings of its own and Sval's pairing alert, which has
 * no window to ask in here. A task that needs a pairing makes the Tailscale
 * access one, which no alert asks about. An agent that pairs through the
 * alert is tested in a window, by the browser tests.
 */

const { MAX_UNPROVEN_CONNECTIONS, SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { DEFAULT_POLICY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentStore.sys.mjs"
);
const { AGENT_DIR } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentConst.sys.mjs"
);
const { encodeFrame, freshNonce } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentWire.sys.mjs"
);
const { SvalTestAgentClient } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestAgentClient.sys.mjs"
);
const { AsyncShutdown } = ChromeUtils.importESModule(
  "resource://gre/modules/AsyncShutdown.sys.mjs"
);
const { TestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/TestUtils.sys.mjs"
);
const { waitForCondition, within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { AppConstants } = ChromeUtils.importESModule(
  "resource://gre/modules/AppConstants.sys.mjs"
);

const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { SvalLocalSettings } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs"
);
const { askToPair } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

do_get_profile();

const { connectRaw, mac } = SvalTestAgentClient;

/**
 * A loopback client that opens as `sval-mcp` does: it sends a fresh challenge
 * and checks Sval's answer against the port file's token before it sends
 * anything else.
 *
 * @param {number} port
 * @returns {Promise<object>} `SvalTestAgentClient.connect`'s client, with the
 *   port file's `token`.
 */
async function connect(port) {
  const { token } = await IOUtils.readJSON(portFile());
  const c = await SvalTestAgentClient.connect(port, token);
  Assert.deepEqual(Object.keys(c.ctl).sort(), ["challenge", "sval"]);
  Assert.equal(c.ctl.sval, await mac(token, `sval:${c.nonce}`));
  Assert.ok(/^[0-9a-f]{64}$/.test(c.challenge), "sval's challenge");
  c.token = token;
  return c;
}

/** Sval's private directory in the profile, which holds both its files. */
const agentDir = () => PathUtils.join(PathUtils.profileDir, AGENT_DIR);
const portFile = () => PathUtils.join(agentDir(), "port.json");

// Agent control reads the takes and Stops from the profile's local settings,
// which Sval hands it before agent access starts (`SvalSession`), and until
// then every agent counts as stopped (`SvalAgentControl.isWorkspaceStopped`).
const control = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
);

/** The engine the listener runs on, a task's own. */
let engine = null;

registerCleanupFunction(async () => {
  control.useSettings(null);
  Services.prefs.clearUserPref(SvalAgents.PREF);
  await SvalAgents.stop();
  await engine?.terminate();
});

/**
 * An engine on a folder of its own holding one workspace of the user's,
 * and that folder's local settings.
 *
 * @returns {Promise<{engine: SvalEngine, settings: SvalLocalSettings}>}
 */
async function ownEngine() {
  const root = await makeTempDir("sval-agents-listener");
  const made = new SvalEngine({
    root,
    keyBytes: crypto.getRandomValues(new Uint8Array(32)),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  await made.mutate({
    kind: "addWorkspace",
    name: "Work",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  SvalLocalSettings.forgetCachedValues();
  const settings = await SvalLocalSettings.open(
    PathUtils.join(root, "sval-local-settings.json")
  );
  return { engine: made, settings };
}

/**
 * Stops the listener if it runs, removes the agent directory, and starts the
 * listener as Sval's startup does, with agent access as `on` says. The
 * listener holds a barrier of the task's own, standing in for
 * profile-before-change.
 *
 * @param {object} [options]
 * @param {boolean} [options.on] Agent access on, the default.
 * @param {() => Promise<void>} [options.prepare] Runs once the directory is
 *   gone, before the start, to leave what an earlier run would.
 * @param {number} [options.hello] The handshake version Sval speaks.
 * @returns {Promise<{barrier: object}>} The barrier the listener holds.
 */
async function freshListener({ on = true, prepare, hello } = {}) {
  await SvalAgents.stop();
  await engine?.terminate();
  engine = null;
  let settings;
  ({ engine, settings } = await ownEngine());
  control.useSettings(settings);
  await IOUtils.remove(agentDir(), { recursive: true, ignoreAbsent: true });
  await prepare?.();
  Services.prefs.setBoolPref(SvalAgents.PREF, on);
  const barrier = new AsyncShutdown.Barrier("test_sval_agents_listener");
  await SvalAgents.start({
    profileDir: PathUtils.profileDir,
    engine,
    askToPair,
    shutdownClient: barrier.client,
    hello,
  });
  if (on) {
    await waitForCondition(() => SvalAgents.port !== null, "listening");
    await waitForCondition(() => IOUtils.exists(portFile()), "port file");
  }
  return { barrier };
}

add_task(async function nothing_listens_while_the_pref_is_off() {
  // What a crash leaves behind. With access off, no discovery file may exist
  // (spec §7.2), so starting removes it.
  await freshListener({
    on: false,
    async prepare() {
      await IOUtils.makeDirectory(agentDir(), { permissions: 0o700 });
      await IOUtils.writeJSON(portFile(), { port: 1, token: freshNonce() });
    },
  });
  Assert.equal(SvalAgents.port, null);
  Assert.ok(!(await IOUtils.exists(portFile())));
});

add_task(async function turning_the_pref_on_listens_and_writes_the_port_file() {
  await freshListener({ on: false });
  Services.prefs.setBoolPref(SvalAgents.PREF, true);
  await waitForCondition(() => SvalAgents.port !== null, "listening");
  await waitForCondition(() => IOUtils.exists(portFile()), "port file");
  Assert.equal((await IOUtils.readJSON(portFile())).port, SvalAgents.port);
});

/**
 * No other socket can bind the listener's address and port, so a connection
 * meant for Sval reaches Sval (agent-control spec §3.6). Windows lets a
 * second socket that asks for SO_REUSEADDR bind them unless the listener
 * holds them for exclusive use.
 */
add_task(async function no_other_socket_can_bind_the_listeners_port() {
  await freshListener();
  const other = Cc["@mozilla.org/network/server-socket;1"].createInstance(
    Ci.nsIServerSocket
  );
  Assert.throws(
    () => other.init(SvalAgents.port, true, -1),
    /NS_ERROR/,
    "a second listener on the port is refused"
  );
  other.close();
});

/**
 * Gecko's WebMCP switch follows agent access and sites' tools together
 * (site-tools spec §3.1), so either one off keeps WebMCP off.
 */
add_task(async function webmcp_is_on_only_with_both_switches() {
  await freshListener();
  const modelContext = () =>
    Services.prefs.getBoolPref("dom.modelcontext.enabled", false);
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref(SvalAgents.PAGE_TOOLS_PREF)
  );
  Assert.ok(!modelContext(), "sites' tools are off by default");
  Services.prefs.setBoolPref(SvalAgents.PAGE_TOOLS_PREF, true);
  Assert.ok(modelContext(), "both on");
  Services.prefs.setBoolPref(SvalAgents.PREF, false);
  Assert.ok(!modelContext(), "agent access off");
  Services.prefs.setBoolPref(SvalAgents.PREF, true);
  Assert.ok(modelContext(), "agent access back on");
  Services.prefs.setBoolPref(SvalAgents.PAGE_TOOLS_PREF, false);
  Assert.ok(!modelContext(), "sites' tools off");
  await waitForCondition(() => SvalAgents.port !== null, "listening");
});

/**
 * The directory holds the token and the agents' secret hashes. A file in it
 * cannot be opened by another OS user at any moment, whatever the file's own
 * mode, even where the profile directory is world-readable. Windows has no
 * mode to check; its DACL is checked below.
 */
add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function the_agent_directory_is_private() {
    // From no directory at all.
    await freshListener();
    const { type, permissions } = await IOUtils.stat(agentDir());
    Assert.equal(type, "directory");
    Assert.equal(
      permissions & 0o077,
      0,
      `mode ${permissions.toString(8)} gives nothing to group or others`
    );
  }
);

add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function an_existing_loose_directory_is_tightened() {
    await freshListener();
    Services.prefs.setBoolPref(SvalAgents.PREF, false);
    await waitForCondition(() => SvalAgents.port === null, "closed");
    await IOUtils.setPermissions(agentDir(), 0o755);
    Assert.equal((await IOUtils.stat(agentDir())).permissions & 0o077, 0o055);

    Services.prefs.setBoolPref(SvalAgents.PREF, true);
    await waitForCondition(() => IOUtils.exists(portFile()), "port file");
    const { permissions } = await IOUtils.stat(agentDir());
    Assert.equal(permissions & 0o777, 0o700, `mode ${permissions.toString(8)}`);
  }
);

/**
 * The DACL of `path` in SDDL, read with `GetNamedSecurityInfoW`.
 *
 * @param {string} path
 * @returns {string} For example `D:PAI(A;OICI;FA;;;S-1-5-21-…)(A;OICI;FA;;;SY)`.
 */
function windowsDacl(path) {
  const { ctypes } = ChromeUtils.importESModule(
    "resource://gre/modules/ctypes.sys.mjs"
  );
  const SE_FILE_OBJECT = 1;
  const DACL_SECURITY_INFORMATION = 4;
  const SDDL_REVISION_1 = 1;
  const advapi32 = ctypes.open("advapi32.dll");
  const kernel32 = ctypes.open("kernel32.dll");
  try {
    const getNamedSecurityInfo = advapi32.declare(
      "GetNamedSecurityInfoW",
      ctypes.winapi_abi,
      ctypes.uint32_t,
      ctypes.char16_t.ptr,
      ctypes.int,
      ctypes.uint32_t,
      ctypes.voidptr_t.ptr,
      ctypes.voidptr_t.ptr,
      ctypes.voidptr_t.ptr,
      ctypes.voidptr_t.ptr,
      ctypes.voidptr_t.ptr
    );
    const toSddl = advapi32.declare(
      "ConvertSecurityDescriptorToStringSecurityDescriptorW",
      ctypes.winapi_abi,
      ctypes.int,
      ctypes.voidptr_t,
      ctypes.uint32_t,
      ctypes.uint32_t,
      ctypes.char16_t.ptr.ptr,
      ctypes.uint32_t.ptr
    );
    const localFree = kernel32.declare(
      "LocalFree",
      ctypes.winapi_abi,
      ctypes.voidptr_t,
      ctypes.voidptr_t
    );
    const descriptor = ctypes.voidptr_t();
    const error = getNamedSecurityInfo(
      path,
      SE_FILE_OBJECT,
      DACL_SECURITY_INFORMATION,
      null,
      null,
      null,
      null,
      descriptor.address()
    );
    Assert.equal(error, 0, `GetNamedSecurityInfoW(${path})`);
    try {
      const sddl = ctypes.char16_t.ptr();
      Assert.ok(
        toSddl(
          descriptor,
          SDDL_REVISION_1,
          DACL_SECURITY_INFORMATION,
          sddl.address(),
          null
        ),
        "the DACL converts to SDDL"
      );
      try {
        return sddl.readString();
      } finally {
        localFree(sddl);
      }
    } finally {
      localFree(descriptor);
    }
  } finally {
    advapi32.close();
    kernel32.close();
  }
}

/** This process's user SID, from `whoami`, which shares no code with Sval. */
async function currentUserSid() {
  const { Subprocess } = ChromeUtils.importESModule(
    "resource://gre/modules/Subprocess.sys.mjs"
  );
  const proc = await Subprocess.call({
    command: PathUtils.join(
      Services.env.get("SystemRoot"),
      "System32",
      "whoami.exe"
    ),
    arguments: ["/user", "/fo", "csv", "/nh"],
  });
  let out = "";
  for (let chunk; (chunk = await proc.stdout.readString()); ) {
    out += chunk;
  }
  await proc.wait();
  return out.match(/"(S-1-[0-9-]+)"/)[1];
}

/**
 * Windows has no mode bits, so the directory gets a protected DACL: only
 * this user and SYSTEM, inherited by every file in it. A profile outside
 * `%APPDATA%`, such as `C:\shared\profile`, otherwise lets every local user
 * read the token through the ACL it inherits.
 */
add_task(
  { skip_if: () => AppConstants.platform != "win" },
  async function the_agent_directory_is_private_on_windows() {
    // A directory made with the ACL the profile's location gives it.
    await freshListener({ prepare: () => IOUtils.makeDirectory(agentDir()) });

    const user = await currentUserSid();
    for (const path of [agentDir(), portFile()]) {
      const dacl = windowsDacl(path);
      info(`${path}: ${dacl}`);
      const [, flags, aces] = dacl.match(/^D:([A-Z]*)((?:\([^)]*\))*)$/);
      const grants = [...aces.matchAll(/\(([^)]*)\)/g)].map(([, ace]) =>
        ace.split(";")
      );
      Assert.ok(
        grants.every(([type]) => type == "A"),
        "every ACE allows"
      );
      Assert.deepEqual(
        grants.map(ace => ace[5]).sort(),
        [user, "SY"].sort(),
        "only this user and SYSTEM"
      );
      if (path == agentDir()) {
        Assert.ok(flags.includes("P"), "the DACL inherits nothing");
        Assert.ok(
          grants.every(([, aceFlags]) => aceFlags.includes("OICI")),
          "files and directories inside inherit it"
        );
      }
    }
  }
);

/**
 * The token is what both proofs rest on. The file is 0600 inside the private
 * directory, too.
 */
add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function the_port_file_is_readable_only_by_its_owner() {
    await freshListener();
    const { permissions } = await IOUtils.stat(portFile());
    Assert.equal(
      permissions & 0o077,
      0,
      `mode ${permissions.toString(8)} gives nothing to group or others`
    );
    Assert.ok(
      !(await IOUtils.exists(`${portFile()}.tmp`)),
      "the temporary file is gone"
    );
  }
);

add_task(async function sval_proves_itself_by_answering_a_fresh_challenge() {
  await freshListener();
  const { token } = await IOUtils.readJSON(portFile());
  Assert.ok(/^[0-9a-f]{64}$/.test(token), "the token is 64 hex characters");

  // The vectors sval-mcp's Rust tests check, computed independently with
  // Python's hmac module, so this file's `mac` means what sval-mcp's does.
  const vectorToken = "0123456789abcdef".repeat(4);
  const vectorNonce = "fedcba9876543210".repeat(4);
  Assert.equal(
    await mac(vectorToken, `sval:${vectorNonce}`),
    "06bf7a6e23313d6e35442d7ca05118e5206f1511f65e0da0d14c719ea0b109d4"
  );
  Assert.equal(
    await mac(vectorToken, `agent:${vectorNonce}`),
    "8250d82b0207bd5bf671b20aad92933ab149f5a1fdfa075771a9ba12fea34904"
  );

  const proofs = [];
  const challenges = [];
  for (const nonce of [freshNonce(), freshNonce()]) {
    const c = connectRaw(SvalAgents.port);
    c.send(encodeFrame({ challenge: nonce }));
    const reply = await c.next();
    Assert.deepEqual(Object.keys(reply), ["ctl"]);
    Assert.deepEqual(Object.keys(reply.ctl).sort(), ["challenge", "sval"]);
    Assert.equal(reply.ctl.sval, await mac(token, `sval:${nonce}`));
    Assert.notEqual(reply.ctl.sval, token, "the token never crosses the wire");
    Assert.ok(/^[0-9a-f]{64}$/.test(reply.ctl.challenge));
    proofs.push(reply.ctl.sval);
    challenges.push(reply.ctl.challenge);
    c.close();
  }
  Assert.notEqual(proofs[0], proofs[1], "a new nonce gets a new proof");
  Assert.notEqual(
    challenges[0],
    challenges[1],
    "every connection gets a fresh challenge"
  );
});

add_task(
  async function a_handshake_without_a_valid_client_proof_is_closed_silently() {
    await freshListener();
    const handshakes = [
      ["no proof", () => ({ hello: 3, pair: true })],
      [
        "a wrong proof",
        () => ({ hello: 3, pair: true, proof: "0".repeat(64) }),
      ],
      [
        "sval's own proof for the challenge, reflected",
        async c => ({
          hello: 3,
          pair: true,
          proof: await mac(c.token, `sval:${c.challenge}`),
        }),
      ],
      [
        "an unprefixed proof",
        async c => ({
          hello: 3,
          pair: true,
          proof: await mac(c.token, c.challenge),
        }),
      ],
      [
        "the right proof in uppercase",
        c => ({ hello: 3, pair: true, proof: c.proof.toUpperCase() }),
      ],
      [
        "a proof for another connection's challenge",
        async c => ({
          hello: 3,
          pair: true,
          proof: await mac(c.token, `agent:${freshNonce()}`),
        }),
      ],
      [
        "a proof that is not a string",
        () => ({ hello: 3, pair: true, proof: 7 }),
      ],
    ];
    for (const [what, make] of handshakes) {
      const c = await connect(SvalAgents.port);
      // A pairing request rides along with the handshake, so a peer that got
      // past it would reach the dialog.
      c.send(
        new Uint8Array([
          ...encodeFrame(await make(c)),
          ...encodeFrame({
            mcp: {
              jsonrpc: "2.0",
              id: 2,
              method: "tools/call",
              params: {
                name: "request_shared_pairing",
                arguments: { task: "Test task" },
              },
            },
          }),
        ])
      );
      await c.closed;
      Assert.equal(c.unread(), 0, `nothing is sent for ${what}`);
    }
  }
);

add_task(
  async function a_connection_that_does_not_open_with_a_challenge_gets_nothing() {
    await freshListener();
    const upper = "A".repeat(64);
    const openings = [
      { hello: 3, pair: true },
      { mcp: { jsonrpc: "2.0", id: 1, method: "tools/list" } },
      { challenge: "short" },
      { challenge: upper },
      { challenge: 7 },
      { challenge: "a".repeat(63) },
      { challenge: "a".repeat(65) },
      {},
    ];
    for (const opening of openings) {
      const c = connectRaw(SvalAgents.port);
      c.send(encodeFrame(opening));
      await c.closed;
      Assert.equal(
        c.unread(),
        0,
        `nothing is sent for ${JSON.stringify(opening)}`
      );
    }
  }
);

add_task(async function an_http_request_is_closed_unanswered() {
  await freshListener();
  const c = connectRaw(SvalAgents.port);
  c.send(new TextEncoder().encode("GET / HTTP/1.1\r\nHost: localhost\r\n\r\n"));
  await c.closed;
});

/**
 * Before the handshake succeeds a connection may send at most 4 KiB, which
 * covers the challenge and the handshake, so a peer that cannot prove itself
 * cannot make Sval buffer more.
 */
add_task(
  async function a_large_frame_before_the_challenge_is_closed_silently() {
    await freshListener();
    const c = connectRaw(SvalAgents.port);
    c.send(encodeFrame({ challenge: freshNonce(), pad: "x".repeat(5000) }));
    await c.closed;
    Assert.equal(c.unread(), 0, "nothing is sent");
  }
);

add_task(async function a_large_handshake_is_closed_silently() {
  await freshListener();
  const c = await connect(SvalAgents.port);
  c.send(
    encodeFrame({ hello: 3, pair: true, proof: c.proof, pad: "x".repeat(5000) })
  );
  await c.closed;
  Assert.equal(c.unread(), 0, "nothing is sent");
});

add_task(async function a_large_frame_after_the_handshake_is_fine() {
  await freshListener();
  const c = await connect(SvalAgents.port);
  c.send(encodeFrame({ hello: 3, pair: true, proof: c.proof }));
  Assert.deepEqual(await c.next(), { ctl: { ready: "unpaired" } });
  c.send(
    encodeFrame({
      mcp: {
        jsonrpc: "2.0",
        id: 1,
        method: "tools/list",
        params: { pad: "x".repeat(5000) },
      },
    })
  );
  const listed = (await c.next()).mcp;
  Assert.equal(listed.id, 1);
  Assert.ok(Array.isArray(listed.result.tools), "the request is answered");
  c.close();
});

/**
 * Peers that open connections and never finish a handshake hold at most
 * `MAX_UNPROVEN_CONNECTIONS` of the process's sockets, so another local user
 * cannot use the listener to leave the user's page loads waiting for one.
 * One more closes the oldest of them, so silent connections cannot keep an
 * agent out. Agents past their handshake do not count.
 */
add_task(async function connections_without_a_handshake_are_capped() {
  await freshListener();
  const ready = async c => {
    c.send(encodeFrame({ hello: 3, pair: true, proof: c.proof }));
    Assert.deepEqual(await c.next(), { ctl: { ready: "unpaired" } });
  };
  const opened = [];
  for (let i = 0; i < MAX_UNPROVEN_CONNECTIONS; i++) {
    const c = await connect(SvalAgents.port);
    await ready(c);
    opened.push(c);
  }
  const unproven = [];
  for (let i = 0; i < MAX_UNPROVEN_CONNECTIONS; i++) {
    unproven.push(await connect(SvalAgents.port));
  }
  opened.push(...unproven);
  const agent = await connect(SvalAgents.port);
  await unproven[0].closed;
  await ready(agent);
  agent.close();
  for (const c of opened) {
    c.close();
  }
});

/**
 * When Sval starts, the sval-mcp of every open agent session connects at
 * once, and each one gets in.
 */
add_task(async function many_agents_connecting_at_once_all_get_in() {
  await freshListener();
  const agents = await Promise.all(
    Array.from({ length: 40 }, () => connect(SvalAgents.port))
  );
  for (const c of agents) {
    c.send(encodeFrame({ hello: 3, pair: true, proof: c.proof }));
  }
  for (const c of agents) {
    Assert.deepEqual(await c.next(), { ctl: { ready: "unpaired" } });
    c.close();
  }
});

add_task(async function a_wrong_secret_is_refused_and_closed() {
  await freshListener();
  const c = await connect(SvalAgents.port);
  c.send(
    encodeFrame({
      hello: 3,
      agent_id: "nope",
      secret: "0".repeat(64),
      proof: c.proof,
    })
  );
  Assert.deepEqual(await c.next(), { ctl: { refused: "unknown_agent" } });
  await c.closed;
});

add_task(async function a_first_frame_that_is_not_a_handshake_is_closed() {
  await freshListener();
  const c = await connect(SvalAgents.port);
  c.send(
    encodeFrame({
      mcp: { jsonrpc: "2.0", id: 1, method: "tools/list" },
      proof: c.proof,
    })
  );
  await c.closed;
});

add_task(async function two_agents_can_be_connected_at_once() {
  await freshListener();
  const a = await connect(SvalAgents.port);
  const b = await connect(SvalAgents.port);
  a.send(encodeFrame({ hello: 3, pair: true, proof: a.proof }));
  b.send(encodeFrame({ hello: 3, pair: true, proof: b.proof }));
  Assert.deepEqual(await a.next(), { ctl: { ready: "unpaired" } });
  Assert.deepEqual(await b.next(), { ctl: { ready: "unpaired" } });
  a.close();
  b.close();
});

/**
 * Sends a tool call and reads frames up to its reply.
 *
 * @param {object} c
 * @param {number} id
 * @param {string} name
 * @param {object} [args]
 * @returns {Promise<{reply: object, before: object[]}>} The reply, and the
 *   frames that came before it.
 */
async function callTool(c, id, name, args = {}) {
  c.send(
    encodeFrame({
      mcp: {
        jsonrpc: "2.0",
        id,
        method: "tools/call",
        params: { name, arguments: args },
      },
    })
  );
  const before = [];
  let frame;
  while ((frame = await c.next()).mcp?.id !== id) {
    before.push(frame);
  }
  return { reply: frame.mcp, before };
}

const errorOf = reply => JSON.parse(reply.result.content[0].text).error;

const workspaceIdOf = reply =>
  JSON.parse(reply.result.content[0].text).workspace_id;

/**
 * The workspace the listener's one agent made last, as its store lists
 * them, read from the listener's engine.
 *
 * @returns {Promise<{id: string, node: object}>}
 */
async function lastMade() {
  const id = SvalAgents.store.agents()[0].workspaces.at(-1).workspaceId;
  return { id, node: (await engine.tree()).nodes[id] };
}

/** Who `sval-mcp --tailnet` says reached it, as its handshake names them. */
const CALLER = {
  login: "someone@example.com",
  node: "nDevbox",
  device: "devbox",
  tags: ["tag:agents"],
  client: "Cursor",
};

/**
 * Makes the Tailscale access pairing in the listener's store.
 *
 * @returns {Promise<{agent_id: string, secret: string}>} Its credentials.
 */
async function pairTailnet() {
  const { agentId, secret } = await SvalAgents.store.pairUnattended({
    label: "Agent access through Tailscale",
    isolated: false,
    policy: DEFAULT_POLICY,
  });
  return { agent_id: agentId, secret };
}

/**
 * Sends a handshake and answers Sval's reply to it.
 *
 * @param {object} fields What the handshake carries past its proof.
 * @returns {Promise<{c: object, answer: object}>}
 */
async function handshake(fields) {
  const c = await connect(SvalAgents.port);
  c.send(encodeFrame({ hello: 3, ...fields, proof: c.proof }));
  return { c, answer: await c.next() };
}

/**
 * Each tailnet session's workspace is labelled for the app and device it
 * came from, and keeps who it came from.
 */
add_task(async function test_caller_labels_workspace() {
  await freshListener();
  const credentials = await pairTailnet();
  const { c, answer } = await handshake({ ...credentials, caller: CALLER });
  Assert.deepEqual(answer, { ctl: { ready: "paired" } });
  const { reply } = await callTool(c, 1, "set_task", { task: "Remote job" });
  Assert.ok(!reply.result.isError, "set_task makes a workspace");
  const made = await lastMade();
  Assert.equal(made.node.kind, "workspace");
  // The label is made of what the caller says of itself, which is data.
  Assert.deepEqual(
    { ...made.node.agent, device: undefined },
    { label: "Cursor on devbox", device: undefined }
  );
  Assert.deepEqual(
    SvalAgents.store.workspaceOf(credentials.agent_id, made.id).caller,
    CALLER
  );
  c.close();
});

/** A `caller` comes only with the Tailscale access pairing's secret. */
add_task(async function test_caller_without_secret_refused() {
  await freshListener();
  await pairTailnet();
  const { c, answer } = await handshake({ pair: true, caller: CALLER });
  Assert.deepEqual(answer, { ctl: { refused: "unknown_agent" } });
  await c.closed;
});

/**
 * The Tailscale access secret is good only for a tailnet session, so it is
 * refused without a caller, or with one Sval can't name in full.
 */
add_task(async function test_unattended_secret_without_caller_refused() {
  await freshListener();
  const credentials = await pairTailnet();
  for (const caller of [
    undefined,
    { ...CALLER, device: undefined },
    { ...CALLER, tags: ["agents"] },
    { ...CALLER, node: undefined },
    { ...CALLER, node: "" },
    { ...CALLER, client: "" },
    { ...CALLER, login: "x".repeat(257) },
  ]) {
    const { c, answer } = await handshake({ ...credentials, caller });
    Assert.deepEqual(
      answer,
      { ctl: { refused: "unknown_agent" } },
      JSON.stringify(caller)
    );
    await c.closed;
  }
});

/**
 * A tailnet session whose pairing was replaced is never offered a pairing
 * of its own: no alert asks the user about it.
 */
add_task(async function test_tailnet_session_never_pairs() {
  await freshListener();
  const credentials = await pairTailnet();
  const { c } = await handshake({ ...credentials, caller: CALLER });
  await pairTailnet();
  const { reply: listed } = await callTool(c, 1, "list_tabs");
  Assert.equal(errorOf(listed), "not_paired");
  c.send(encodeFrame({ mcp: { jsonrpc: "2.0", id: 2, method: "tools/list" } }));
  let frame;
  while ((frame = await c.next()).mcp?.id !== 2) {
    // The tools changed notification comes first.
  }
  Assert.deepEqual(frame.mcp.result.tools, [], "no pairing tool is offered");
  const { reply } = await callTool(c, 3, "request_shared_pairing", {
    task: "Remote job",
  });
  Assert.equal(errorOf(reply), "not_paired", "and nothing asks the user");
  c.close();
});

/**
 * Makes a workspace as a tailnet session of `caller`, and closes the session.
 *
 * @param {{agent_id: string, secret: string}} credentials
 * @param {object} caller
 * @returns {Promise<string>} The workspace's id.
 */
async function tailnetWorkspace(credentials, caller) {
  const { c } = await handshake({ ...credentials, caller });
  const { reply } = await callTool(c, 1, "set_task", { task: "Remote job" });
  Assert.ok(!reply.result.isError, "set_task makes a workspace");
  c.close();
  await c.closed;
  return (await lastMade()).id;
}

/**
 * Every tailnet session connects as one pairing, so a workspace is kept to
 * the device that made it, by its node id.
 */
add_task(
  async function test_tailnet_caller_cannot_take_another_callers_workspace() {
    await freshListener();
    const credentials = await pairTailnet();
    const id = await tailnetWorkspace(credentials, CALLER);
    for (const other of [
      { ...CALLER, node: "nLaptop", device: "laptop" },
      { ...CALLER, node: "nOther", login: "other@example.com" },
      // A new device given a removed one's name.
      { ...CALLER, node: "nNewDevbox" },
    ]) {
      const { c } = await handshake({ ...credentials, caller: other });
      const { reply } = await callTool(c, 1, "use_workspace", {
        workspace: id,
      });
      Assert.equal(errorOf(reply), "not_found", JSON.stringify(other));
      c.close();
      const { c: resumed } = await handshake({
        ...credentials,
        caller: other,
        workspace: id,
      });
      const { reply: listed } = await callTool(resumed, 1, "list_tabs");
      Assert.equal(errorOf(listed), "no_workspace", "nor by resuming it");
      resumed.close();
    }
  }
);

/**
 * A tailnet session takes back its device's workspace, whichever of the
 * device's apps made it, and the label is capped as a local agent's is.
 */
add_task(async function test_tailnet_caller_takes_own_workspace_back() {
  await freshListener();
  const credentials = await pairTailnet();
  const id = await tailnetWorkspace(credentials, CALLER);
  const sameDevice = { ...CALLER, client: "Claude Code" };
  const { c } = await handshake({ ...credentials, caller: sameDevice });
  const { reply } = await callTool(c, 1, "use_workspace", { workspace: id });
  Assert.ok(!reply.result.isError, "taken by id");
  c.close();
  await c.closed;
  const { c: resumed } = await handshake({
    ...credentials,
    caller: CALLER,
    workspace: id,
  });
  const { reply: listed } = await callTool(resumed, 1, "list_tabs");
  Assert.equal(workspaceIdOf(listed), id, "and by resuming it");
  resumed.close();

  const long = await tailnetWorkspace(credentials, {
    ...CALLER,
    client: "x".repeat(256),
  });
  Assert.equal((await engine.tree()).nodes[long].agent.label.length, 64);
});

/**
 * A tagged device runs as its tags and has no login. It connects, and its
 * workspaces are kept to it as an untagged device's are.
 */
add_task(async function test_tagged_caller_connects() {
  await freshListener();
  const credentials = await pairTailnet();
  const tagged = {
    login: "",
    node: "nRunner",
    device: "ci-runner",
    tags: ["tag:agents"],
    client: "Cursor",
  };
  const { c, answer } = await handshake({ ...credentials, caller: tagged });
  Assert.deepEqual(answer, { ctl: { ready: "paired" } });
  c.close();
  await c.closed;
  const id = await tailnetWorkspace(credentials, tagged);
  Assert.deepEqual(
    SvalAgents.store.workspaceOf(credentials.agent_id, id).caller,
    tagged,
    "the workspace keeps the tagged caller"
  );
  // Another tagged node with the same device name, as when a runner is
  // replaced: it reaches neither the workspace nor its resume.
  const sameName = { ...tagged, node: "nRunner2" };
  const { c: other } = await handshake({ ...credentials, caller: sameName });
  const { reply: refused } = await callTool(other, 1, "use_workspace", {
    workspace: id,
  });
  Assert.equal(errorOf(refused), "not_found", "a tagged node of the same name");
  other.close();
  const { c: resumedOther } = await handshake({
    ...credentials,
    caller: sameName,
    workspace: id,
  });
  const { reply: none } = await callTool(resumedOther, 1, "list_tabs");
  Assert.equal(errorOf(none), "no_workspace", "nor by resuming it");
  resumedOther.close();
  await resumedOther.closed;
  // Its own workspaces stay its own too.
  const otherId = await tailnetWorkspace(credentials, sameName);
  const { c: first } = await handshake({ ...credentials, caller: tagged });
  const { reply: notTheirs } = await callTool(first, 1, "use_workspace", {
    workspace: otherId,
  });
  Assert.equal(errorOf(notTheirs), "not_found", "and the other way round");
  first.close();
  await first.closed;
  // The same node, renamed and in another app, takes its workspace back.
  const { c: same } = await handshake({
    ...credentials,
    caller: { ...tagged, device: "renamed-runner", client: "Claude Code" },
  });
  const { reply } = await callTool(same, 1, "use_workspace", {
    workspace: id,
  });
  Assert.ok(!reply.result.isError, "the same tagged node takes it back");
  same.close();
});

/**
 * Once the host's rules sign agents out of every site, a workspace made
 * with the user's sign-ins is refused to a tailnet session and kept for the
 * user, and the session makes an isolated one.
 */
add_task(async function test_isolated_rule_refuses_signed_in_workspaces() {
  await freshListener();
  const credentials = await pairTailnet();
  const signedIn = await tailnetWorkspace(credentials, CALLER);
  Assert.ok(
    await SvalAgents.store.setUnattendedSettings(credentials.agent_id, {
      isolated: true,
      policy: DEFAULT_POLICY,
      allowed: [],
    }),
    "the rule changes"
  );

  const { c } = await handshake({ ...credentials, caller: CALLER });
  const { reply } = await callTool(c, 1, "use_workspace", {
    workspace: signedIn,
  });
  const body = JSON.parse(reply.result.content[0].text);
  Assert.equal(body.error, "policy_denied");
  Assert.equal(body.reason, "host_rules", "the host's rules decided");
  c.close();
  await c.closed;

  const { c: resumed } = await handshake({
    ...credentials,
    caller: CALLER,
    workspace: signedIn,
  });
  const { reply: listed } = await callTool(resumed, 1, "list_tabs");
  Assert.equal(errorOf(listed), "no_workspace", "nor by resuming it");
  const { reply: made } = await callTool(resumed, 2, "set_task", {
    task: "Remote job",
  });
  Assert.ok(!made.result.isError, "set_task makes a workspace");
  const { nodes } = await engine.tree();
  Assert.strictEqual(
    nodes[(await lastMade()).id].lifecycle.isolated,
    true,
    "made isolated"
  );
  resumed.close();
  Assert.ok(signedIn in nodes, "the old workspace is kept");
  Assert.ok(
    SvalAgents.store.workspaceOf(credentials.agent_id, signedIn),
    "and still listed for the user"
  );
});

/**
 * Turns agent access off and on again with the directory as `prepare` leaves
 * it, and answers the problem the listener reported.
 *
 * @param {() => Promise<void>} prepare
 * @returns {Promise<string|null>}
 */
async function problemAfterRestart(prepare) {
  Services.prefs.setBoolPref(SvalAgents.PREF, false);
  await waitForCondition(() => SvalAgents.port === null, "closed");
  await prepare();
  const told = TestUtils.topicObserved(SvalAgents.STATE_TOPIC);
  Services.prefs.setBoolPref(SvalAgents.PREF, true);
  await within(told, 10_000, "the agents listener's state notification");
  return SvalAgents.problem;
}

/**
 * A listener that cannot start says why, for the Agents settings section.
 * Fixing the cause and switching access on again clears it.
 */
add_task(async function an_unreadable_agents_file_is_reported() {
  await freshListener();
  await pairTailnet();
  const agentsFile = PathUtils.join(agentDir(), "agents.json");
  const kept = await IOUtils.read(agentsFile);
  Assert.equal(SvalAgents.problem, null, "no problem while listening");
  const problem = await problemAfterRestart(() =>
    IOUtils.writeUTF8(agentsFile, "{ not json")
  );
  Assert.equal(problem, "agents-file");
  Assert.equal(SvalAgents.port, null, "nothing listens");

  Assert.equal(
    await problemAfterRestart(() =>
      IOUtils.writeJSON(agentsFile, { version: 99, agents: {} })
    ),
    "agents-file",
    "a file from a newer build is reported too"
  );

  Assert.equal(
    await problemAfterRestart(() => IOUtils.write(agentsFile, kept)),
    null
  );
  Assert.notEqual(SvalAgents.port, null, "listening again");
});

add_task(async function a_directory_that_cannot_be_made_private_is_reported() {
  await freshListener();
  await pairTailnet();
  const saved = await IOUtils.read(PathUtils.join(agentDir(), "agents.json"));
  const problem = await problemAfterRestart(async () => {
    await IOUtils.remove(agentDir(), { recursive: true });
    // A file where the directory should be: nothing can make it private.
    await IOUtils.writeUTF8(agentDir(), "");
  });
  Assert.equal(problem, "agent-directory");
  Assert.equal(SvalAgents.port, null, "nothing listens");

  Assert.equal(
    await problemAfterRestart(async () => {
      await IOUtils.remove(agentDir());
      await IOUtils.makeDirectory(agentDir(), { permissions: 0o700 });
      await IOUtils.write(PathUtils.join(agentDir(), "agents.json"), saved);
    }),
    null
  );
});

/**
 * A port file that cannot be written leaves nothing listening, and switching
 * access on again once it can be written listens. A read-only directory is
 * how the write is made to fail, and Windows ignores a directory's mode.
 */
add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function a_port_file_that_cannot_be_written_leaves_nothing_listening() {
    await freshListener();
    const problem = await problemAfterRestart(() =>
      IOUtils.setPermissions(agentDir(), 0o500)
    );
    await IOUtils.setPermissions(agentDir(), 0o700);
    Assert.equal(problem, "failed");
    Assert.equal(SvalAgents.port, null, "nothing listens");
    Assert.ok(!(await IOUtils.exists(portFile())), "no port file");

    Services.prefs.setBoolPref(SvalAgents.PREF, false);
    Services.prefs.setBoolPref(SvalAgents.PREF, true);
    await waitForCondition(() => SvalAgents.port !== null, "listening again");
    await waitForCondition(() => IOUtils.exists(portFile()), "port file");
    Assert.equal(SvalAgents.problem, null);
    Assert.equal(
      (await IOUtils.readJSON(portFile())).port,
      SvalAgents.port,
      "the port file names the listener"
    );
  }
);

add_task(
  async function turning_the_pref_off_closes_connections_and_removes_the_port_file() {
    await freshListener();
    const c = await connect(SvalAgents.port);
    c.send(encodeFrame({ hello: 3, pair: true, proof: c.proof }));
    await c.next();
    Services.prefs.setBoolPref(SvalAgents.PREF, false);
    await c.closed;
    await waitForCondition(() => SvalAgents.port === null, "stopped");
    Assert.ok(!(await IOUtils.exists(portFile())));
  }
);

add_task(async function a_clean_quit_removes_the_port_file() {
  const { barrier } = await freshListener();
  await barrier.wait();
  Assert.equal(SvalAgents.port, null);
  Assert.ok(!(await IOUtils.exists(portFile())));
});

add_task(async function a_quit_waits_for_the_port_file_to_go() {
  // quit-application runs `stop` long before profile-before-change, and does
  // not wait for it. The blocker must still be there when the barrier runs.
  const { barrier } = await freshListener();

  const stopping = SvalAgents.stop();
  await barrier.wait();
  // A synchronous check: an IOUtils call here would queue behind the removal
  // and see it finished even when nothing waited for it.
  const file = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
  file.initWithPath(portFile());
  Assert.ok(
    !file.exists(),
    "the port file is gone once profile-before-change has finished"
  );
  await stopping;
});

add_task(
  async function a_shim_older_than_the_handshake_before_svals_is_told_so() {
    // Sval speaks hello 3 here, so it accepts 2 and 3, refuses 1 as outdated,
    // and treats 4, which no Sval speaks yet, as no handshake at all.
    await freshListener({ hello: 3 });

    const old = await connect(SvalAgents.port);
    old.send(encodeFrame({ hello: 1, pair: true, proof: old.proof }));
    Assert.deepEqual(await old.next(), { ctl: { refused: "outdated" } });
    await old.closed;

    const newer = await connect(SvalAgents.port);
    newer.send(encodeFrame({ hello: 4, pair: true, proof: newer.proof }));
    await newer.closed;
    Assert.equal(
      newer.unread(),
      0,
      "nothing is sent to a hello sval does not know"
    );

    for (const hello of [2, 3]) {
      const c = await connect(SvalAgents.port);
      c.send(encodeFrame({ hello, pair: true, proof: c.proof }));
      Assert.deepEqual(
        await c.next(),
        { ctl: { ready: "unpaired" } },
        `hello ${hello}`
      );
      c.close();
    }
    await SvalAgents.stop();
  }
);
