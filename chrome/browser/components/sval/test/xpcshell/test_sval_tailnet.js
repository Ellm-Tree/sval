/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Turning Tailscale access on and off: the pairing, the secret `sval-mcp`
 * reads, the helper's config and auth key, and the login item are all there
 * or none is. The login item and the helper are stand-ins that record what
 * they were asked, so no test installs a login item or starts a helper. The
 * helper's lock is the real one.
 */

const {
  createTailnet,
  DEFAULT_ALLOWED,
  DEFAULT_RULES,
  hostnameFor,
  policyFromRules,
  profileDigest,
  rulesFromPolicy,
  secretFileName,
  spellingOf,
  STOP_WAIT_MS,
  tryHelperLock,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTailnet.sys.mjs"
);
const { SvalAgentStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentStore.sys.mjs"
);
const { POLICY_VERSION } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs"
);
const { FileUtils } = ChromeUtils.importESModule(
  "resource://gre/modules/FileUtils.sys.mjs"
);
const { AppConstants } = ChromeUtils.importESModule(
  "resource://gre/modules/AppConstants.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

do_get_profile();

/**
 * The secret file `sval-mcp` reads for the profile `/p`, which its own test
 * computes too (`scripts/check-agent-wire.py`).
 */
const TAILNET_SECRET_FILE = "secret-b5456e1df00def5ca5e204b6289ed917.json";

const PROGRAM =
  AppConstants.platform == "win"
    ? "C:\\Sval\\sval-tailnet.exe"
    : "/opt/sval/sval-tailnet";

const UPLOADS_FOLDER =
  AppConstants.platform == "win" ? "C:\\Users\\me\\Outbox" : "/home/me/outbox";

/**
 * Every switch on, agents only reading by default, two sites of their own,
 * one on the local network, and one site agents can't open.
 */
const OPEN_RULES = Object.freeze({
  isolated: false,
  access: "read-only",
  downloads: true,
  devtools: true,
  uploadsFolder: UPLOADS_FOLDER,
  sites: {
    "example.com": {
      access: "full",
      downloads: false,
      devtools: true,
      uploadsFolder: null,
    },
    "192.168.1.7": {
      access: "read-only",
      downloads: true,
      devtools: false,
      uploadsFolder: UPLOADS_FOLDER,
    },
  },
  blocked: ["ads.example"],
});

/** The pid the stand-in helper records. */
const HELPER_PID = 4242;

/** A pid another program has, and its image. */
const OTHER_PID = 4343;
const OTHER_IMAGE =
  AppConstants.platform == "win" ? "C:\\Tools\\editor.exe" : "/opt/editor";

/**
 * A profile with its own agents' store, a login item that records what it
 * was asked and can be made to refuse, and, where Sval starts and stops the
 * helper itself, a stand-in helper that holds its lock and records its pid
 * as the real one does.
 *
 * @param {object} [options]
 * @param {boolean} [options.starts] Whether Sval starts the helper itself,
 *   as on Windows.
 * @param {number} [options.stopWaitMs] How long Sval waits for the helper
 *   to stop. One task waits the real `STOP_WAIT_MS`; the others wait less.
 */
async function setUp({ starts = false, stopWaitMs = 300 } = {}) {
  const profile = await makeTempDir("sval-tailnet-profile");
  const writes = { count: 0 };
  const store = await SvalAgentStore.open(
    PathUtils.join(profile, "sval-agents", "agents.json"),
    { onChange: () => writes.count++ }
  );
  const tailnetDir = PathUtils.join(profile, "sval-agents", "tailnet");
  const pidPath = PathUtils.join(tailnetDir, "helper.pid");
  const loginItem = {
    installed: [],
    removed: 0,
    removedIds: [],
    refuse: false,
    failsRemoval: false,
    // The entry the platform holds, as `install` last wrote it.
    entry: null,
    async install(entry) {
      if (this.refuse) {
        throw new Error("the user turned the login item off");
      }
      this.installed.push(entry);
      this.entry = entry;
    },
    async remove(id) {
      this.removed++;
      this.removedIds.push(id);
      if (this.failsRemoval) {
        throw new Error("the login item could not be removed");
      }
      this.entry = null;
    },
    async current(entry) {
      return JSON.stringify(this.entry) == JSON.stringify(entry);
    },
  };
  // The helper's image is spelled in another case, as Windows may report
  // it. `stopsAfter` is how many more times its lock reads as held before
  // it leaves on its own. With `leavesWithoutConfig` it leaves once its
  // config is gone, as the real one does after logging the node out.
  const helper = {
    starts: [],
    terminated: [],
    running: false,
    stopsAfter: Infinity,
    leavesWithoutConfig: false,
    // Each logout-only run, and whether the next one fails.
    logoutRuns: [],
    logoutFails: false,
    logoutLeavesPid: false,
    images: { [HELPER_PID]: PROGRAM.toUpperCase(), [OTHER_PID]: OTHER_IMAGE },
  };
  const tailnet = createTailnet({
    profile,
    withStore: use => use(store),
    unpair: agentId => store.unpair(agentId),
    loginItem,
    program: PROGRAM,
    hostName: "Build-Box_2",
    stopWaitMs,
    async runToEnd(program, runArgs) {
      helper.logoutRuns.push({
        program,
        args: runArgs,
        signedIn: await tailnet.hasSignedIn(),
      });
      // A run ended at its bound leaves the pid it recorded.
      if (helper.logoutLeavesPid) {
        await IOUtils.writeUTF8(pidPath, "4242");
      }
      if (helper.logoutFails) {
        throw new Error("the control server did not answer");
      }
    },
    helperProcess: starts
      ? {
          async start(program, args) {
            helper.starts.push({ program, args });
            helper.running = true;
            await IOUtils.writeUTF8(pidPath, String(HELPER_PID));
          },
          open(pid) {
            if (!(pid in helper.images)) {
              throw new Error("OpenProcess failed with 87");
            }
            return {
              image: helper.images[pid],
              terminate() {
                helper.terminated.push(pid);
                helper.running &&= pid != HELPER_PID;
              },
              close() {},
            };
          },
        }
      : null,
    tryLock: path => {
      if (helper.running && helper.stopsAfter-- <= 0) {
        helper.running = false;
      }
      if (
        helper.running &&
        helper.leavesWithoutConfig &&
        !new FileUtils.File(PathUtils.join(tailnetDir, "config.json")).exists()
      ) {
        helper.running = false;
      }
      return helper.running ? null : tryHelperLock(path);
    },
  });
  return {
    profile,
    store,
    writes,
    loginItem,
    helper,
    tailnet,
    pidPath,
    secretPath: PathUtils.join(
      profile,
      "sval-agents",
      await secretFileName(profile)
    ),
    configPath: PathUtils.join(tailnetDir, "config.json"),
    authKeyPath: PathUtils.join(tailnetDir, "authkey"),
    statusPath: PathUtils.join(tailnetDir, "status.json"),
    toolsPath: PathUtils.join(tailnetDir, "tools.json"),
  };
}

add_task(async function the_secret_file_is_named_as_sval_mcp_names_it() {
  Assert.equal(await secretFileName("/p"), TAILNET_SECRET_FILE);
});

add_task(async function the_node_is_named_for_the_host() {
  Assert.equal(hostnameFor("Johns-MacBook_Pro.2"), "johns-macbookpro2-sval");
  Assert.equal(hostnameFor("ÅÄÖ"), "sval");
  const long = hostnameFor("a".repeat(80));
  Assert.equal(long.length, 63, "one DNS label at most");
  Assert.ok(long.endsWith("-sval"), "the suffix stays");
});

/**
 * The node's state holds a login profile only once a sign-in has given the
 * node an id and a user. Before that it holds the machine key alone.
 */
add_task(async function a_node_that_never_signed_in_reads_as_such() {
  const f = await setUp();
  const state = PathUtils.join(
    f.profile,
    "sval-agents",
    "tailnet",
    "state",
    "tailscaled.state"
  );
  Assert.ok(!(await f.tailnet.hasSignedIn()), "no state, no sign-in");
  await IOUtils.makeDirectory(PathUtils.parent(state));
  await IOUtils.writeJSON(state, { _machinekey: "bWFjaGluZQ==" });
  Assert.ok(!(await f.tailnet.hasSignedIn()), "a machine key alone");
  await IOUtils.writeJSON(state, {
    _machinekey: "bWFjaGluZQ==",
    _profiles: "e30=",
    "_current-profile": "cHJvZmlsZS0x",
  });
  Assert.ok(await f.tailnet.hasSignedIn(), "a saved login profile");
});

add_task(async function turning_on_writes_the_secret_the_shim_reads() {
  const f = await setUp();
  const keyFile = PathUtils.join(f.profile, "chosen-key");
  await IOUtils.writeUTF8(keyFile, "tskey-auth-test\n");

  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  await f.tailnet.signInWithKey(keyFile);

  const pairing = f.store.unattendedAgent();
  Assert.ok(pairing, "Tailscale access is paired");
  Assert.ok(await f.tailnet.isOn(), "it reads as on");
  const saved = await IOUtils.readJSON(f.secretPath);
  Assert.deepEqual(Object.keys(saved).sort(), ["agent_id", "secret"]);
  Assert.equal(saved.agent_id, pairing.agentId);
  Assert.ok(
    await f.store.verify(saved.agent_id, saved.secret),
    "the secret sval-mcp reads verifies"
  );
  Assert.deepEqual(await IOUtils.readJSON(f.configPath), {
    hostname: "build-box2-sval",
    allowed: [{ kind: "owner" }],
    profile: f.profile,
  });
  Assert.equal(
    await IOUtils.readUTF8(f.authKeyPath),
    "tskey-auth-test\n",
    "the auth key is copied"
  );
  Assert.ok(await IOUtils.exists(keyFile), "the chosen key file stays");
  if (AppConstants.platform != "win") {
    for (const path of [f.secretPath, f.configPath, f.authKeyPath]) {
      Assert.equal(
        (await IOUtils.stat(path)).permissions & 0o777,
        0o600,
        `${PathUtils.filename(path)} is the owner's alone`
      );
    }
  }
  const entry = {
    id: await profileDigest(f.profile),
    program: PROGRAM,
    args: ["--profile", f.profile],
  };
  Assert.deepEqual(
    f.loginItem.installed,
    [entry, entry],
    "the login item is installed again, so the helper starts on the key"
  );
  Assert.stringMatches(
    f.loginItem.installed[0].id,
    /^[0-9a-f]{32}$/,
    "the login item is named for the profile"
  );
  Assert.equal(
    await secretFileName(f.profile),
    `secret-${f.loginItem.installed[0].id}.json`,
    "by the digest that names its secret"
  );
  Assert.equal(f.store.agents()[0].isolated, true, "workspaces are isolated");
});

add_task(async function the_default_rules_let_agents_act_on_every_site() {
  Assert.deepEqual(policyFromRules(DEFAULT_RULES), {
    version: POLICY_VERSION,
    default: "allow",
    sites: {},
    changes: {},
    downloads: {},
    uploads: {},
    devtools: {},
    markup: {},
    apps: {},
    pageTools: "off",
    fileDefaults: {
      changes: "allow",
      downloads: "deny",
      uploads: "deny",
      devtools: "deny",
      markup: "deny",
    },
  });
  Assert.deepEqual(DEFAULT_ALLOWED, [{ kind: "owner" }]);
  Assert.equal(DEFAULT_RULES.isolated, true);
});

add_task(async function each_site_of_its_own_decides_over_every_site() {
  const folders = [{ path: UPLOADS_FOLDER, subfolders: false }];
  Assert.deepEqual(policyFromRules(OPEN_RULES), {
    version: POLICY_VERSION,
    default: "allow",
    sites: {
      "example.com": "allow",
      "192.168.1.7": "allow",
      "ads.example": "deny",
    },
    changes: { "example.com": "allow", "192.168.1.7": "deny" },
    downloads: { "example.com": "deny", "192.168.1.7": "allow" },
    uploads: { "example.com": "deny", "192.168.1.7": { folders } },
    devtools: { "example.com": "allow", "192.168.1.7": "deny" },
    markup: {},
    apps: {},
    pageTools: "off",
    fileDefaults: {
      changes: "deny",
      downloads: "allow",
      uploads: { folders },
      devtools: "allow",
      markup: "deny",
    },
  });
});

/** The rules read back from the policy they made are the same rules. */
add_task(async function the_rules_read_back_from_their_policy() {
  for (const rules of [DEFAULT_RULES, OPEN_RULES]) {
    Assert.deepEqual(
      rulesFromPolicy(policyFromRules(rules), rules.isolated),
      rules,
      JSON.stringify(rules)
    );
  }
});

add_task(async function malformed_rules_are_refused() {
  for (const rules of [
    null,
    { ...DEFAULT_RULES, access: "ask-before-writes" },
    { ...DEFAULT_RULES, downloads: "allow" },
    { ...DEFAULT_RULES, isolated: undefined },
    { ...DEFAULT_RULES, uploadsFolder: "outbox" },
    { ...DEFAULT_RULES, sites: [] },
    { ...DEFAULT_RULES, blocked: ["https://example.com/"] },
    { ...DEFAULT_RULES, blocked: [7] },
    {
      ...DEFAULT_RULES,
      sites: { "https://example.com/": OPEN_RULES.sites["example.com"] },
    },
    {
      ...DEFAULT_RULES,
      sites: {
        "example.com": { ...OPEN_RULES.sites["example.com"], access: "ask" },
      },
    },
    {
      ...DEFAULT_RULES,
      sites: {
        "example.com": {
          ...OPEN_RULES.sites["example.com"],
          access: "blocked",
        },
      },
    },
    {
      ...DEFAULT_RULES,
      sites: {
        "example.com": { ...OPEN_RULES.sites["example.com"], devtools: "yes" },
      },
    },
    {
      ...DEFAULT_RULES,
      sites: { "example.com": OPEN_RULES.sites["example.com"] },
      blocked: ["example.com"],
    },
  ]) {
    Assert.throws(
      () => policyFromRules(rules),
      /malformed|not a site|both lists/,
      `${JSON.stringify(rules)} is refused`
    );
  }
});

add_task(async function the_helper_lock_is_found_held() {
  const dir = await makeTempDir("sval-tailnet-lock");
  const path = PathUtils.join(dir, "helper.lock");
  const absent = tryHelperLock(path);
  Assert.ok(absent, "a lock file that is not there is held by nobody");
  absent();
  await IOUtils.writeUTF8(path, "");
  const release = tryHelperLock(path);
  Assert.ok(release, "a free lock is taken");
  Assert.equal(tryHelperLock(path), null, "a held lock is not taken again");
  release();
  const again = tryHelperLock(path);
  Assert.ok(again, "a released lock is free");
  again();
});

add_task(async function turn_off_removes_secret_and_pairing() {
  const f = await setUp();
  const keyFile = PathUtils.join(f.profile, "chosen-key");
  await IOUtils.writeUTF8(keyFile, "tskey-auth-test");
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  await f.tailnet.signInWithKey(keyFile);
  await IOUtils.writeJSON(f.statusPath, { state: "running" });
  const nodeState = PathUtils.join(
    PathUtils.parent(f.statusPath),
    "state",
    "tailscaled.state"
  );
  await IOUtils.makeDirectory(PathUtils.parent(nodeState));
  await IOUtils.writeJSON(nodeState, { "_current-profile": "cHJvZmlsZS0x" });
  await IOUtils.writeJSON(f.toolsPath, { tools: [] });
  Assert.ok(await f.tailnet.hasSignedIn(), "signed in");
  f.helper.logoutLeavesPid = true;

  await f.tailnet.turnOff();

  Assert.ok(
    !(await IOUtils.exists(f.pidPath)),
    "a logout run ended at its bound leaves no pid"
  );
  Assert.deepEqual(
    f.helper.logoutRuns.map(run => run.signedIn),
    [true],
    "with no helper to do it, the node is logged out before its state goes"
  );
  Assert.ok(!(await f.tailnet.hasSignedIn()), "the sign-in is erased");
  Assert.ok(
    !(await IOUtils.exists(PathUtils.parent(nodeState))),
    "with the node's state"
  );
  Assert.equal(f.store.unattendedAgent(), null, "the pairing is gone");
  Assert.ok(!(await f.tailnet.isOn()), "it reads as off");
  Assert.equal(f.loginItem.removed, 1, "the login item is removed");
  Assert.deepEqual(
    f.loginItem.removedIds,
    [await profileDigest(f.profile)],
    "only this profile's login item"
  );
  for (const path of [
    f.secretPath,
    f.configPath,
    f.authKeyPath,
    f.statusPath,
    f.toolsPath,
  ]) {
    Assert.ok(
      !(await IOUtils.exists(path)),
      `${PathUtils.filename(path)} is gone`
    );
  }
  Assert.deepEqual(await f.tailnet.status(), { state: "off", peers: [] });
});

/**
 * With agent access off, nothing can reach Sval through the helper, so the
 * helper stops and its login item goes, and the node is off the tailnet.
 * The pairing, its rules and the sign-in stay, and agent access coming on
 * again brings the helper back with no new sign-in.
 */
add_task(async function agent_access_off_pauses_tailscale_access() {
  const f = await setUp();
  await f.tailnet.turnOn({ rules: OPEN_RULES, allowed: DEFAULT_ALLOWED });
  const settings = await f.tailnet.settings();
  const secret = await IOUtils.readJSON(f.secretPath);
  const nodeState = PathUtils.join(
    PathUtils.parent(f.statusPath),
    "state",
    "tailscaled.state"
  );
  await IOUtils.makeDirectory(PathUtils.parent(nodeState));
  await IOUtils.writeJSON(nodeState, { "_current-profile": "cHJvZmlsZS0x" });
  await IOUtils.writeJSON(f.statusPath, { state: "running" });
  const entry = {
    id: await profileDigest(f.profile),
    program: PROGRAM,
    args: ["--profile", f.profile],
  };

  await f.tailnet.follow(false);

  Assert.equal(f.loginItem.entry, null, "the login item is gone");
  Assert.deepEqual(
    await f.tailnet.status(),
    { state: "off", peers: [] },
    "the helper's old status goes with it"
  );
  Assert.ok(await f.tailnet.isOn(), "Tailscale access stays on");
  Assert.deepEqual(await f.tailnet.settings(), settings, "with its rules");
  Assert.deepEqual(
    await IOUtils.readJSON(f.secretPath),
    secret,
    "and the secret sessions connect with"
  );
  Assert.ok(await f.tailnet.hasSignedIn(), "the sign-in stays");
  Assert.deepEqual(f.helper.logoutRuns, [], "the node is not logged out");

  await f.tailnet.follow(true);

  Assert.deepEqual(f.loginItem.entry, entry, "the login item is back");
  Assert.ok(await f.tailnet.hasSignedIn(), "on the same sign-in");
});

/**
 * Each launch finds the login item as another copy of Sval may have left
 * it, and writes it again for its own helper only when it differs.
 */
add_task(async function the_login_item_follows_the_running_sval() {
  const f = await setUp();
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  const entry = f.loginItem.entry;
  f.loginItem.installed = [];

  await f.tailnet.follow(true);
  Assert.deepEqual(f.loginItem.installed, [], "a current entry is kept");

  f.loginItem.entry = { ...entry, program: "/old/copy/sval-tailnet" };
  await f.tailnet.follow(true);
  Assert.deepEqual(
    f.loginItem.installed,
    [entry],
    "an entry naming another copy's helper is written for this one"
  );
});

add_task(async function following_with_tailscale_access_off_does_nothing() {
  const f = await setUp({ starts: true });
  await f.tailnet.follow(true);
  await f.tailnet.follow(false);
  Assert.deepEqual(f.loginItem.installed, [], "nothing is installed");
  Assert.equal(f.loginItem.removed, 0, "nothing is removed");
  Assert.deepEqual(f.helper.starts, [], "no helper starts");
});

/**
 * Where Sval starts the helper itself, agent access going off ends it, and
 * coming on starts it again.
 */
add_task(async function where_sval_starts_the_helper_pausing_ends_it() {
  const f = await setUp({ starts: true });
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  Assert.equal(f.helper.starts.length, 1);

  await f.tailnet.follow(false);
  Assert.deepEqual(f.helper.terminated, [HELPER_PID], "it is ended by pid");
  Assert.ok(!(await IOUtils.exists(f.pidPath)), "its pid file goes");

  await f.tailnet.follow(true);
  Assert.equal(f.helper.starts.length, 2, "it starts again");
  await f.tailnet.follow(true);
  Assert.equal(f.helper.starts.length, 2, "a running helper is left alone");
});

add_task(async function a_refused_login_item_leaves_tailscale_access_off() {
  const f = await setUp();
  f.loginItem.refuse = true;

  await Assert.rejects(
    f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED }),
    /turned the login item off/
  );

  Assert.equal(f.store.unattendedAgent(), null, "nothing is paired");
  for (const path of [f.secretPath, f.configPath]) {
    Assert.ok(
      !(await IOUtils.exists(path)),
      `${PathUtils.filename(path)} is gone`
    );
  }
});

add_task(async function where_sval_starts_the_helper_it_stops_it_by_pid() {
  const f = await setUp({ starts: true });
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  Assert.deepEqual(f.helper.starts, [
    { program: PROGRAM, args: ["--profile", f.profile] },
  ]);
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  Assert.deepEqual(
    f.helper.terminated,
    [HELPER_PID],
    "turning on again ends the helper running, by pid"
  );
  Assert.equal(f.helper.starts.length, 2, "and starts a fresh one");
  await IOUtils.writeJSON(f.statusPath, { state: "running" });

  await f.tailnet.turnOff();

  Assert.deepEqual(
    f.helper.terminated,
    [HELPER_PID, HELPER_PID],
    "it is ended by pid"
  );
  for (const path of [f.statusPath, f.pidPath, f.configPath]) {
    Assert.ok(
      !(await IOUtils.exists(path)),
      `${PathUtils.filename(path)} is gone`
    );
  }
});

/**
 * Turning off gives the helper the time to log the node out and leave on
 * its own once its config is gone, before it is ended.
 */
add_task(async function a_helper_that_leaves_on_its_own_is_not_ended() {
  const f = await setUp({ starts: true });
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  f.helper.leavesWithoutConfig = true;

  await f.tailnet.turnOff();

  Assert.deepEqual(f.helper.terminated, [], "it left before it was ended");
  Assert.ok(!f.helper.running);
});

/**
 * A turn-off whose helper would not stop leaves the node's sign-in, and a
 * turn-on afterwards ends that helper and deletes the sign-in, so the node
 * signs in afresh.
 */
add_task(async function turning_on_after_a_failed_turn_off_starts_fresh() {
  const f = await setUp();
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  const nodeState = PathUtils.join(
    PathUtils.parent(f.statusPath),
    "state",
    "tailscaled.state"
  );
  await IOUtils.makeDirectory(PathUtils.parent(nodeState));
  await IOUtils.writeJSON(nodeState, { "_current-profile": "cHJvZmlsZS0x" });
  f.helper.running = true;

  await IOUtils.writeJSON(f.statusPath, {
    state: "running",
    login: "me@example.com",
  });
  await Assert.rejects(f.tailnet.turnOff(), /did not stop in time/);
  Assert.ok(await f.tailnet.hasSignedIn(), "the failed turn-off left it");

  Assert.deepEqual(f.helper.logoutRuns, [], "no logout run yet");

  // The helper stops once its login item is removed again.
  f.helper.stopsAfter = 1;
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });

  Assert.deepEqual(
    f.helper.logoutRuns,
    [
      {
        program: PROGRAM,
        args: [
          "--profile",
          f.profile,
          "--logout",
          "--hostname",
          "build-box2-sval",
        ],
        signedIn: true,
      },
    ],
    "the node left signed in is logged out first, under its own name"
  );
  Assert.ok(!(await f.tailnet.hasSignedIn()), "turning on deleted it");
  Assert.deepEqual(
    await f.tailnet.status(),
    { state: "off", peers: [] },
    "and the old helper's report"
  );
  Assert.ok(await f.tailnet.isOn());
});

/**
 * A node left signed in with no helper running is logged out by a run of
 * the helper on its own, and a logout that fails doesn't keep access off.
 */
add_task(async function a_left_signed_in_node_is_logged_out_before_turn_on() {
  const f = await setUp();
  const nodeState = PathUtils.join(
    PathUtils.parent(f.statusPath),
    "state",
    "tailscaled.state"
  );
  await IOUtils.makeDirectory(PathUtils.parent(nodeState));
  await IOUtils.writeJSON(nodeState, { "_current-profile": "cHJvZmlsZS0x" });
  f.helper.logoutFails = true;

  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });

  Assert.equal(f.helper.logoutRuns.length, 1, "a logout was tried");
  Assert.ok(await f.tailnet.isOn(), "and turning on went on when it failed");
  Assert.ok(!(await f.tailnet.hasSignedIn()), "with the old sign-in gone");
});

/** With no sign-in left, turning on runs no logout. */
add_task(async function a_node_never_signed_in_needs_no_logout() {
  const f = await setUp();
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  Assert.deepEqual(f.helper.logoutRuns, []);
});

/** A helper that won't stop keeps turning on from reusing its sign-in. */
add_task(async function a_helper_that_wont_stop_keeps_access_off() {
  const f = await setUp({ stopWaitMs: STOP_WAIT_MS });
  f.helper.running = true;
  await Assert.rejects(
    f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED }),
    /did not stop in time/
  );
  Assert.ok(!(await f.tailnet.isOn()), "access stays off");
  Assert.equal(f.store.unattendedAgent(), null, "nothing is paired");
});

add_task(async function a_stale_pid_of_another_program_is_left_alone() {
  const f = await setUp({ starts: true });
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  await IOUtils.writeUTF8(f.pidPath, String(OTHER_PID));
  await IOUtils.writeJSON(f.statusPath, { state: "running" });

  await Assert.rejects(f.tailnet.turnOff(), /did not stop in time/);

  Assert.deepEqual(f.helper.terminated, [], "the other program runs on");
  Assert.equal(f.store.unattendedAgent(), null, "the pairing is gone");
  Assert.ok(!(await IOUtils.exists(f.secretPath)), "the secret is gone");
  Assert.ok(!(await IOUtils.exists(f.configPath)), "its config is gone");
  Assert.ok(
    await IOUtils.exists(f.statusPath),
    "the status of a helper still running is left to it"
  );
});

add_task(async function a_missing_pid_file_still_revokes_access() {
  const f = await setUp({ starts: true });
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  await IOUtils.remove(f.pidPath);

  // The pid can't be read, so the helper runs on.
  await Assert.rejects(
    f.tailnet.turnOff(),
    /taking Tailscale access down failed/
  );

  Assert.equal(f.store.unattendedAgent(), null, "the pairing is gone");
  Assert.ok(!(await IOUtils.exists(f.secretPath)), "the secret is gone");
  Assert.ok(!(await IOUtils.exists(f.configPath)), "its config is gone");
});

add_task(async function a_login_item_that_will_not_go_still_revokes_access() {
  const f = await setUp();
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  f.loginItem.failsRemoval = true;

  await Assert.rejects(f.tailnet.turnOff(), /could not be removed/);

  Assert.equal(f.store.unattendedAgent(), null, "the pairing is gone");
  for (const path of [f.secretPath, f.configPath]) {
    Assert.ok(
      !(await IOUtils.exists(path)),
      `${PathUtils.filename(path)} is gone`
    );
  }
});

add_task(async function a_failed_turn_on_is_undone_past_a_failing_step() {
  const f = await setUp();
  f.loginItem.refuse = true;
  f.loginItem.failsRemoval = true;

  await Assert.rejects(
    f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED }),
    /turned the login item off/,
    "the step that failed is what turning on reports"
  );

  Assert.equal(f.store.unattendedAgent(), null, "nothing is paired");
  for (const path of [f.secretPath, f.configPath]) {
    Assert.ok(
      !(await IOUtils.exists(path)),
      `${PathUtils.filename(path)} is gone`
    );
  }
});

add_task(async function the_profile_is_spelled_as_sval_mcp_spells_it() {
  const dir = await makeTempDir("sval-tailnet-spelling");
  Assert.equal(
    spellingOf(PathUtils.join(dir, "not", "made")),
    PathUtils.join(spellingOf(dir), "not", "made"),
    "a path not made yet keeps its tail"
  );
  if (AppConstants.platform == "win") {
    Assert.equal(
      spellingOf(dir.toUpperCase()),
      spellingOf(dir),
      "the case on disk wins"
    );
  }
});

/** Every kind of allowed-list entry, as `config.json` holds them. */
const EVERY_KIND = Object.freeze([
  { kind: "owner" },
  { kind: "device", name: "devbox", id: "nStable1CNTRL" },
  { kind: "tag", tag: "tag:agents" },
  { kind: "user", login: "someone@example.com" },
]);

add_task(async function set_settings_writes_the_store_once_then_config() {
  const f = await setUp();
  await Assert.rejects(
    f.tailnet.setSettings({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED }),
    /off/,
    "nothing is written while Tailscale access is off"
  );
  Assert.ok(!(await IOUtils.exists(f.configPath)));
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  const before = await IOUtils.readJSON(f.secretPath);
  const writesBefore = f.writes.count;

  await f.tailnet.setSettings({ rules: OPEN_RULES, allowed: EVERY_KIND });

  Assert.equal(f.writes.count - writesBefore, 1, "one store write");
  const pairing = f.store.unattendedAgent();
  Assert.equal(pairing.agentId, before.agent_id, "the pairing stays");
  Assert.ok(await f.store.verify(before.agent_id, before.secret));
  Assert.deepEqual(f.store.unattendedSettings(), {
    agentId: pairing.agentId,
    isolated: false,
    policy: policyFromRules(OPEN_RULES),
    allowed: EVERY_KIND,
  });
  const written = await IOUtils.readJSON(f.configPath);
  Assert.deepEqual(written, {
    hostname: "build-box2-sval",
    allowed: EVERY_KIND,
    profile: f.profile,
  });

  for (const bad of [
    { kind: "device", name: "devbox" },
    { kind: "tag", tag: "" },
    { kind: "group", group: "admins" },
  ]) {
    await Assert.rejects(
      f.tailnet.setSettings({
        rules: DEFAULT_RULES,
        allowed: [{ kind: "owner" }, bad],
      }),
      /allowed-list entry/,
      `a ${bad.kind} entry the helper would refuse is not written`
    );
  }
  Assert.equal(f.writes.count - writesBefore, 1, "no store write for those");
  Assert.deepEqual(
    await IOUtils.readJSON(f.configPath),
    written,
    "the config the helper reads is the last good one"
  );
});

add_task(
  async function a_config_that_cannot_be_written_leaves_the_store_saved() {
    const f = await setUp();
    await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
    // A file in place of the helper's directory, so no config can be
    // written in it, while the store's own directory stays as it was.
    const tailnetDir = PathUtils.parent(f.configPath);
    await IOUtils.remove(tailnetDir, { recursive: true });
    await IOUtils.writeUTF8(tailnetDir, "");

    await Assert.rejects(
      f.tailnet.setSettings({ rules: OPEN_RULES, allowed: EVERY_KIND }),
      error => error.name == "ConfigNotWrittenError",
      "the error says the helper's config was not written"
    );
    Assert.deepEqual(
      await f.tailnet.settings(),
      { rules: OPEN_RULES, allowed: EVERY_KIND },
      "the store holds the new rules and list"
    );
  }
);

add_task(async function status_reads_what_the_helper_reports() {
  const f = await setUp();
  Assert.deepEqual(await f.tailnet.status(), { state: "off", peers: [] });
  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  await IOUtils.writeJSON(f.statusPath, {
    state: "needs_login",
    authURL: "https://login.tailscale.com/a/abc",
  });
  Assert.deepEqual(await f.tailnet.status(), {
    state: "needs_login",
    authURL: "https://login.tailscale.com/a/abc",
    peers: [],
  });
});

add_task(async function settings_reads_back_the_rules_and_list_turned_on() {
  const f = await setUp();
  Assert.equal(await f.tailnet.settings(), null, "nothing while it is off");
  const allowed = [{ kind: "owner" }, { kind: "tag", tag: "tag:agents" }];
  for (const rules of [DEFAULT_RULES, OPEN_RULES]) {
    await f.tailnet.turnOn({ rules, allowed });
    Assert.deepEqual(await f.tailnet.settings(), { rules, allowed });
  }
});

add_task(async function an_auth_key_restarts_the_helper_on_it() {
  const f = await setUp({ starts: true });
  const keyFile = PathUtils.join(f.profile, "chosen-key");
  await IOUtils.writeUTF8(keyFile, "tskey-auth-test");
  await Assert.rejects(
    f.tailnet.signInWithKey(keyFile),
    /off/,
    "no key is written while Tailscale access is off"
  );
  Assert.ok(!(await IOUtils.exists(f.authKeyPath)));

  await f.tailnet.turnOn({ rules: DEFAULT_RULES, allowed: DEFAULT_ALLOWED });
  await f.tailnet.signInWithKey(keyFile);

  Assert.equal(await IOUtils.readUTF8(f.authKeyPath), "tskey-auth-test");
  if (AppConstants.platform != "win") {
    Assert.equal(
      (await IOUtils.stat(f.authKeyPath)).permissions & 0o777,
      0o600,
      "the key is the owner's alone"
    );
  }
  Assert.deepEqual(f.helper.terminated, [HELPER_PID], "the helper is ended");
  Assert.equal(f.helper.starts.length, 2, "and started again on the key");
  Assert.ok(await f.tailnet.isOn(), "the pairing stays");
});

/**
 * Opens `path` as the helper's rename holds it: shared with nobody.
 *
 * @param {string} path
 * @returns {function(): void} Lets the file go.
 */
function holdUnshared(path) {
  const { ctypes } = ChromeUtils.importESModule(
    "resource://gre/modules/ctypes.sys.mjs"
  );
  const GENERIC_READ = 0x80000000;
  const OPEN_EXISTING = 3;
  const kernel32 = ctypes.open("kernel32.dll");
  const createFile = kernel32.declare(
    "CreateFileW",
    ctypes.winapi_abi,
    ctypes.voidptr_t,
    ctypes.char16_t.ptr,
    ctypes.uint32_t,
    ctypes.uint32_t,
    ctypes.voidptr_t,
    ctypes.uint32_t,
    ctypes.uint32_t,
    ctypes.voidptr_t
  );
  const closeHandle = kernel32.declare(
    "CloseHandle",
    ctypes.winapi_abi,
    ctypes.int32_t,
    ctypes.voidptr_t
  );
  const handle = createFile(
    path,
    GENERIC_READ,
    0,
    null,
    OPEN_EXISTING,
    0,
    null
  );
  Assert.notEqual(
    ctypes.cast(handle, ctypes.intptr_t).value.toString(),
    "-1",
    "the file is held"
  );
  return () => {
    closeHandle(handle);
    kernel32.close();
  };
}

add_task(
  { skip_if: () => AppConstants.platform != "win" },
  async function a_status_read_waits_for_the_helper_to_replace_the_file() {
    const f = await setUp();
    await IOUtils.writeJSON(f.statusPath, { state: "running" });

    const letGo = holdUnshared(f.statusPath);
    const status = f.tailnet.status();
    await Assert.rejects(
      IOUtils.readJSON(f.statusPath),
      err => err.name === "NotAllowedError",
      "a read is refused while the file is held"
    );
    letGo();

    Assert.deepEqual(
      await status,
      { state: "running", peers: [] },
      "and the status comes once the file is let go"
    );
  }
);
