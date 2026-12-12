/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The login item that keeps Tailscale access running after Sval quits: each
 * platform's entry names the helper and its arguments exactly, with spaces,
 * quotes and the characters each format treats specially kept as they are,
 * and removing it leaves no entry behind. The entry lives in a temporary
 * home, or under a test key of HKCU on Windows, and `launchctl` and
 * `systemctl` are recorded, never run.
 */

const { SvalLoginItem } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLoginItem.sys.mjs"
);
const { AppConstants } = ChromeUtils.importESModule(
  "resource://gre/modules/AppConstants.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

const TEST_KEY = "SvalLoginItemTest";

/** Two profiles' ids, as `profileDigest` gives them. */
const ID = "0123456789abcdef0123456789abcdef";
const OTHER_ID = "fedcba9876543210fedcba9876543210";

/** The `launchctl` and `systemctl` calls the module made. */
let calls = [];

/**
 * A machine where every command succeeds and launchd holds no job by the
 * time an install asks, as once a bootout has finished.
 *
 * @param {string} name
 * @param {string[]} args
 * @returns {number} The exit code.
 */
function healthy(name, args) {
  return name == "launchctl" && args[0] == "print" ? 1 : 0;
}

/** The exit code each command gives, which a task may replace. */
let respond = healthy;

/**
 * Points `key` of the directory service at `path` until the file ends.
 *
 * @param {string} key
 * @param {string} path
 */
function overrideDir(key, path) {
  const dirsvc = Services.dirsvc.QueryInterface(Ci.nsIProperties);
  let original;
  try {
    original = dirsvc.get(key, Ci.nsIFile);
    dirsvc.undefine(key);
  } catch {
    original = undefined;
  }
  const fake = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
  fake.initWithPath(path);
  dirsvc.set(key, fake);
  registerCleanupFunction(() => {
    dirsvc.undefine(key);
    if (original) {
      dirsvc.set(key, original);
    }
  });
}

let home;

add_setup(async function () {
  home = await makeTempDir("sval-login-item-home");
  SvalLoginItem.setRunnerForTests(async (name, args) => {
    calls.push([name, ...args]);
    return respond(name, args);
  });
  registerCleanupFunction(() => SvalLoginItem.setRunnerForTests(null));

  if (AppConstants.platform == "macosx") {
    overrideDir("ULibDir", PathUtils.join(home, "Library"));
  } else if (AppConstants.platform == "linux") {
    overrideDir("Home", home);
    const xdg = Services.env.get("XDG_CONFIG_HOME");
    Services.env.set("XDG_CONFIG_HOME", "");
    registerCleanupFunction(() => Services.env.set("XDG_CONFIG_HOME", xdg));
  } else if (AppConstants.platform == "win") {
    SvalLoginItem.setRunKeyForTests(`Software\\${TEST_KEY}`);
    registerCleanupFunction(() => {
      SvalLoginItem.setRunKeyForTests(null);
      const software = Cc["@mozilla.org/windows-registry-key;1"].createInstance(
        Ci.nsIWindowsRegKey
      );
      software.open(
        Ci.nsIWindowsRegKey.ROOT_KEY_CURRENT_USER,
        "Software",
        Ci.nsIWindowsRegKey.ACCESS_ALL
      );
      try {
        if (software.hasChild(TEST_KEY)) {
          software.removeChild(TEST_KEY);
        }
      } finally {
        software.close();
      }
    });
  }
});

/**
 * A helper in a folder with a space, and a profile with every hazard.
 *
 * @param {string} [name] The helper's file name.
 * @param {string} [id] The profile's id.
 * @returns {object} `id`, `program` and `args`.
 */
function helper(name = "sval-tailnet", id = ID) {
  return {
    id,
    program: PathUtils.join(home, "Sval App", name),
    args: ["--profile", PathUtils.join(home, `a "b" & <c> 50% $HOME`)],
  };
}

function plistPath(id = ID) {
  return PathUtils.join(
    home,
    "Library",
    "LaunchAgents",
    `app.sval.tailnet.${id}.plist`
  );
}

function unitPath(id = ID) {
  return PathUtils.join(
    home,
    ".config",
    "systemd",
    "user",
    `sval-tailnet-${id}.service`
  );
}

function runValue(id = ID) {
  const key = Cc["@mozilla.org/windows-registry-key;1"].createInstance(
    Ci.nsIWindowsRegKey
  );
  try {
    key.open(
      Ci.nsIWindowsRegKey.ROOT_KEY_CURRENT_USER,
      `Software\\${TEST_KEY}`,
      Ci.nsIWindowsRegKey.ACCESS_READ
    );
  } catch {
    return undefined;
  }
  try {
    return key.hasValue(`SvalTailnet-${id}`)
      ? key.readStringValue(`SvalTailnet-${id}`)
      : undefined;
  } finally {
    key.close();
  }
}

/**
 * Asserts the platform's entry for `id` runs exactly `program` with `args`,
 * at each login and again after a failure.
 *
 * @param {object} expected
 * @param {string} expected.id
 * @param {string} expected.program
 * @param {string[]} expected.args
 */
async function assertEntry({ id, program, args }) {
  if (AppConstants.platform == "macosx") {
    const text = await IOUtils.readUTF8(plistPath(id));
    const doc = new DOMParser().parseFromString(text, "text/xml");
    const dict = doc.querySelector("plist > dict");
    const entries = {};
    const children = Array.from(dict.children);
    for (let i = 0; i < children.length; i += 2) {
      entries[children[i].textContent] = children[i + 1];
    }
    Assert.equal(entries.Label.textContent, `app.sval.tailnet.${id}`);
    Assert.deepEqual(
      Array.from(entries.ProgramArguments.children, s => s.textContent),
      [program, ...args],
      "launchd runs the helper with its arguments as they are"
    );
    Assert.equal(entries.RunAtLoad.localName, "true");
    const keepAlive = Array.from(entries.KeepAlive.children);
    Assert.deepEqual(
      keepAlive.map(e => (e.localName == "key" ? e.textContent : e.localName)),
      ["SuccessfulExit", "false"],
      "launchd restarts the helper only after it fails"
    );
    const last = calls.at(-1);
    Assert.equal(last[0], "launchctl");
    Assert.equal(last[1], "bootstrap");
    Assert.stringMatches(last[2], /^gui\/\d+$/);
    Assert.equal(last[3], plistPath(id), "launchd loads the agent at once");
  } else if (AppConstants.platform == "linux") {
    const text = await IOUtils.readUTF8(unitPath(id));
    const exec = text.split("\n").find(l => l.startsWith("ExecStart="));
    const quoted = s =>
      `"${s
        .replace(/\\/g, "\\\\")
        .replace(/"/g, '\\"')
        .replace(/%/g, "%%")
        .replace(/\$/g, "$$$$")}"`;
    Assert.equal(
      exec,
      `ExecStart=${[program, ...args].map(quoted).join(" ")}`,
      "systemd runs the helper with its arguments as they are"
    );
    Assert.ok(
      text.includes("\nRestart=on-failure\n"),
      "systemd restarts the helper only after it fails"
    );
    Assert.ok(text.includes("\nWantedBy=default.target\n"));
    Assert.ok(
      calls.some(
        c =>
          c.join(" ") ==
          `systemctl --user enable --now sval-tailnet-${id}.service`
      ),
      "the service is enabled and started"
    );
  } else if (AppConstants.platform == "win") {
    // Windows paths hold no quote, so each word is wrapped in quotes and a
    // quote inside one is escaped.
    const quoted = s => `"${s.replace(/"/g, '\\"')}"`;
    Assert.equal(
      runValue(id),
      [program, ...args].map(quoted).join(" "),
      "Windows runs the helper with its arguments as they are"
    );
  }
}

async function assertNoEntry(id = ID) {
  if (AppConstants.platform == "macosx") {
    Assert.ok(!(await IOUtils.exists(plistPath(id))), "no agent is left");
  } else if (AppConstants.platform == "linux") {
    Assert.ok(!(await IOUtils.exists(unitPath(id))), "no unit is left");
  } else if (AppConstants.platform == "win") {
    Assert.equal(runValue(id), undefined, "no Run value is left");
  }
}

add_task(async function test_install_writes_platform_entry() {
  respond = healthy;
  calls = [];
  Assert.ok(!SvalLoginItem.installed(ID));
  await SvalLoginItem.install(helper());
  Assert.ok(SvalLoginItem.installed(ID));
  await assertEntry(helper());
  if (AppConstants.platform == "linux") {
    Assert.ok(
      !calls.some(c => c.includes("restart")),
      "the service it just started is left running"
    );
  }

  // Installing again replaces the entry and loads the new one.
  calls = [];
  await SvalLoginItem.install(helper("sval-tailnet-2"));
  Assert.ok(SvalLoginItem.installed(ID));
  await assertEntry(helper("sval-tailnet-2"));
  if (AppConstants.platform == "macosx") {
    Assert.deepEqual(
      calls.map(c => c[1]),
      ["bootout", "print", "bootstrap"],
      "the earlier agent is booted out before the new one loads"
    );
  } else if (AppConstants.platform == "linux") {
    Assert.ok(
      calls.some(
        c =>
          c.join(" ") == `systemctl --user restart sval-tailnet-${ID}.service`
      ),
      "a running service is restarted on the new unit"
    );
  }
  await SvalLoginItem.remove(ID);
});

add_task(async function test_remove_leaves_nothing() {
  respond = healthy;
  await SvalLoginItem.install(helper());
  calls = [];
  await SvalLoginItem.remove(ID);
  Assert.ok(!SvalLoginItem.installed(ID));
  await assertNoEntry();
  if (AppConstants.platform == "macosx") {
    Assert.equal(calls[0][1], "bootout", "the running helper is stopped");
    Assert.stringMatches(
      calls[0][2],
      new RegExp(`^gui/\\d+/app\\.sval\\.tailnet\\.${ID}$`)
    );
  } else if (AppConstants.platform == "linux") {
    Assert.equal(
      calls[0].join(" "),
      `systemctl --user disable --now sval-tailnet-${ID}.service`,
      "the running helper is stopped"
    );
  }

  // Removing with nothing installed does nothing.
  calls = [];
  await SvalLoginItem.remove(ID);
  Assert.deepEqual(calls, [], "nothing runs");
  await assertNoEntry();
});

add_task(
  { skip_if: () => AppConstants.platform != "macosx" },
  async function test_install_waits_for_old_job_to_go() {
    let prints = 0;
    respond = (name, args) => {
      if (args[0] == "print") {
        prints++;
        return prints <= 2 ? 0 : 1;
      }
      return 0;
    };
    calls = [];
    await SvalLoginItem.install(helper());
    Assert.deepEqual(
      calls.map(c => c[1]),
      ["bootout", "print", "print", "print", "bootstrap"],
      "the new agent loads only once launchd no longer holds the old one"
    );
    Assert.ok(SvalLoginItem.installed(ID));
    respond = healthy;
    await SvalLoginItem.remove(ID);
  }
);

add_task(
  { skip_if: () => AppConstants.platform != "macosx" },
  async function test_install_gives_up_on_old_job_that_stays() {
    respond = () => 0;
    calls = [];
    await Assert.rejects(
      SvalLoginItem.install(helper()),
      /launchctl bootout left the job loaded/,
      "the error names the step that did not finish"
    );
    Assert.ok(
      !calls.some(c => c[1] == "bootstrap"),
      "nothing loads over the old job"
    );
    Assert.ok(!SvalLoginItem.installed(ID), "no entry claims to run");
    await assertNoEntry();
  }
);

add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function test_failed_load_leaves_nothing() {
    const verb = AppConstants.platform == "macosx" ? "bootstrap" : "enable";
    respond = (name, args) => (args.includes(verb) ? 5 : healthy(name, args));
    await Assert.rejects(
      SvalLoginItem.install(helper()),
      new RegExp(`${verb} failed with exit code 5`),
      "the error names the step that failed"
    );
    Assert.ok(!SvalLoginItem.installed(ID), "no entry claims to run");
    await assertNoEntry();
  }
);

add_task(async function test_each_profile_has_its_own_entry() {
  respond = healthy;
  await SvalLoginItem.install(helper());
  await assertEntry(helper());
  calls = [];
  await SvalLoginItem.install(helper("sval-tailnet", OTHER_ID));
  await assertEntry(helper("sval-tailnet", OTHER_ID));
  Assert.ok(SvalLoginItem.installed(ID), "installing another leaves this one");
  Assert.ok(
    calls.every(c => !c.some(arg => arg.includes(ID))),
    "nothing touched this profile's entry"
  );

  calls = [];
  await SvalLoginItem.remove(OTHER_ID);
  Assert.ok(!SvalLoginItem.installed(OTHER_ID), "the other profile's is gone");
  await assertNoEntry(OTHER_ID);
  Assert.ok(SvalLoginItem.installed(ID), "this profile's stays");
  Assert.ok(
    calls.every(c => !c.some(arg => arg.includes(ID))),
    "nothing touched this profile's entry"
  );
  await SvalLoginItem.remove(ID);
});

/**
 * An entry is current only while it runs this copy's helper with these
 * arguments, so a Sval that moved finds the entry an earlier copy wrote.
 */
add_task(async function test_an_entry_is_current_for_its_own_helper() {
  respond = healthy;
  Assert.ok(!(await SvalLoginItem.current(helper())), "no entry yet");
  await SvalLoginItem.install(helper());
  Assert.ok(await SvalLoginItem.current(helper()), "the entry just written");
  Assert.ok(
    !(await SvalLoginItem.current(helper("sval-tailnet-moved"))),
    "another copy's helper"
  );
  Assert.ok(
    !(await SvalLoginItem.current({ ...helper(), args: ["--profile", home] })),
    "other arguments"
  );
  Assert.ok(
    !(await SvalLoginItem.current(helper("sval-tailnet", OTHER_ID))),
    "another profile's entry"
  );
  await SvalLoginItem.remove(ID);
  Assert.ok(!(await SvalLoginItem.current(helper())), "a removed entry");
});

add_task(async function test_an_id_is_hex() {
  for (const id of [undefined, "", "../x", "ABC", "a b"]) {
    await Assert.rejects(
      SvalLoginItem.install({ ...helper(), id }),
      /lowercase hex/,
      JSON.stringify(id)
    );
  }
});
