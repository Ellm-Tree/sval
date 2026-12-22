/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The login item that keeps a helper program running for the user while
 * Sval is closed and starts it again at each login: a launchd agent on
 * macOS, an entry in the user's Run key on Windows and a systemd user
 * service on Linux. Each entry is named for an id, one per profile, so one
 * profile's entry never replaces or removes another's. `install` writes an
 * entry whole over any earlier one of its id.
 *
 * The entry restarts the helper only after a failure. A helper that ends
 * with success has nothing to serve, and starts again at the next login.
 *
 * Commands run through `Subprocess` with their arguments as a list, so no
 * path ever passes through a shell.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { writeUTF8Atomic } from "moz-src:///browser/components/sval/SvalJSONFile.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  ctypes: "resource://gre/modules/ctypes.sys.mjs",
  Subprocess: "resource://gre/modules/Subprocess.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  WindowsRegistry: "resource://gre/modules/WindowsRegistry.sys.mjs",
});

const LABEL = "app.sval.tailnet";
const UNIT = "sval-tailnet";
const RUN_KEY = "Software\\Microsoft\\Windows\\CurrentVersion\\Run";
const RUN_VALUE = "SvalTailnet";

/** An entry's id, which names a file, a service and a registry value. */
const ID_PATTERN = /^[0-9a-f]{1,64}$/;

/**
 * @param {string} id
 * @returns {string} `id`, once it is one an entry may be named for.
 */
function checked(id) {
  if (typeof id !== "string" || !ID_PATTERN.test(id)) {
    throw new Error("a login item's id is lowercase hex");
  }
  return id;
}

const label = id => `${LABEL}.${checked(id)}`;
const unit = id => `${UNIT}-${checked(id)}.service`;
const runValue = id => `${RUN_VALUE}-${checked(id)}`;

const LAUNCHCTL = "/bin/launchctl";

// How often, and how many times, an install asks launchd whether the old
// job has gone: up to 5 s in all.
const GONE_POLL_MS = 100;
const GONE_POLLS = 50;

let runKey = RUN_KEY;

/**
 * Runs `launchctl` or `systemctl` to its end, its output read and dropped
 * so a full pipe never stalls it.
 *
 * @param {string} name The program's name.
 * @param {string[]} args
 * @returns {Promise<number>} The exit code.
 */
async function runProgram(name, args) {
  const proc = await lazy.Subprocess.call({
    command:
      name == "launchctl" ? LAUNCHCTL : await lazy.Subprocess.pathSearch(name),
    arguments: args,
    stderr: "stdout",
  });
  proc.stdin.close().catch(() => {});
  while (await proc.stdout.readString()) {
    // Drained.
  }
  const { exitCode } = await proc.wait();
  return exitCode;
}

let run = runProgram;

/**
 * Runs a command and throws when it fails, naming its verb, the first
 * argument that is no option.
 *
 * @param {string} name
 * @param {string[]} args
 */
async function runOrThrow(name, args) {
  const code = await run(name, args);
  if (code !== 0) {
    const verb = args.find(arg => !arg.startsWith("-"));
    throw new Error(`${name} ${verb} failed with exit code ${code}`);
  }
}

/** @returns {number} The uid this process runs as, for `gui/<uid>`. */
function macUid() {
  const ctypes = lazy.ctypes;
  const lib = ctypes.open("/usr/lib/libSystem.B.dylib");
  try {
    const getuid = lib.declare("getuid", ctypes.default_abi, ctypes.uint32_t);
    return getuid();
  } finally {
    lib.close();
  }
}

function xmlEscape(text) {
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&apos;");
}

/**
 * One word of a systemd command line: double-quoted with C-style escapes
 * (systemd.syntax(7), "Quoting"), `%` doubled so no specifier expands
 * (systemd.unit(5)) and `$` doubled so no variable does (systemd.service(5),
 * "Command lines").
 *
 * @param {string} word
 * @returns {string}
 */
function systemdQuote(word) {
  const escaped = word
    .replace(/\\/g, "\\\\")
    .replace(/"/g, '\\"')
    .replace(/\n/g, "\\n")
    .replace(/%/g, "%%")
    .replace(/\$/g, "$$$$");
  return `"${escaped}"`;
}

/**
 * One argument of a Windows command line, quoted as `CommandLineToArgvW`
 * reads it: backslashes double only before a quote, which is escaped. This
 * is `quoteString` in Subprocess's Windows worker, applied to every word so
 * a path with a space stays one argument.
 *
 * @param {string} word
 * @returns {string}
 */
function windowsQuote(word) {
  const escaped = word.replace(/(\\*)("|$)/g, (all, slashes, end) => {
    return `${slashes}${slashes}${end ? `\\${end}` : ""}`;
  });
  return `"${escaped}"`;
}

const mac = {
  path(id) {
    const dir = Services.dirsvc.get("ULibDir", Ci.nsIFile);
    dir.append("LaunchAgents");
    dir.append(`${label(id)}.plist`);
    return dir.path;
  },

  // KeepAlive's SuccessfulExit false restarts the job after an exit with a
  // status other than zero, and leaves it stopped after a zero
  // (launchd.plist(5)).
  plist(id, argv) {
    const strings = argv
      .map(arg => `    <string>${xmlEscape(arg)}</string>`)
      .join("\n");
    return `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${label(id)}</string>
  <key>ProgramArguments</key>
  <array>
${strings}
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <dict>
    <key>SuccessfulExit</key>
    <false/>
  </dict>
</dict>
</plist>
`;
  },

  installed(id) {
    return localFile(this.path(id)).exists();
  },

  async current(id, argv) {
    return (await readOrNull(this.path(id))) === this.plist(id, argv);
  },

  async install(id, argv) {
    const path = this.path(id);
    await IOUtils.makeDirectory(PathUtils.parent(path), {
      createAncestors: true,
    });
    await writeUTF8Atomic(path, this.plist(id, argv));
    // launchd reads a plist only when it loads it, so the old job is booted
    // out to load the new one. Its bootout fails when none is loaded, which
    // leaves nothing to undo. The new job loads only once `print` fails for
    // the old one, so the two never hold the label at once. launchctl(1)
    // exits nonzero when its subcommand fails.
    const domain = `gui/${macUid()}`;
    const service = `${domain}/${label(id)}`;
    try {
      await run("launchctl", ["bootout", service]);
      await this.gone(service);
      await runOrThrow("launchctl", ["bootstrap", domain, path]);
    } catch (e) {
      await this.remove(id);
      throw e;
    }
  },

  /**
   * Waits until launchd holds no job at `service`.
   *
   * @param {string} service A service target, `gui/<uid>/<label>`.
   */
  async gone(service) {
    for (let poll = 0; poll < GONE_POLLS; poll++) {
      if ((await run("launchctl", ["print", service])) !== 0) {
        return;
      }
      await new Promise(resolve => lazy.setTimeout(resolve, GONE_POLL_MS));
    }
    throw new Error(
      `launchctl bootout left the job loaded after ${(GONE_POLLS * GONE_POLL_MS) / 1000} s`
    );
  },

  async remove(id) {
    await run("launchctl", ["bootout", `gui/${macUid()}/${label(id)}`]);
    await IOUtils.remove(this.path(id), { ignoreAbsent: true });
  },
};

const linux = {
  path(id) {
    // systemd's user unit directory is `$XDG_CONFIG_HOME/systemd/user`,
    // with `~/.config` when the variable is unset or empty.
    const config = Services.env.get("XDG_CONFIG_HOME");
    const base = config
      ? config
      : PathUtils.join(Services.dirsvc.get("Home", Ci.nsIFile).path, ".config");
    return PathUtils.join(base, "systemd", "user", unit(id));
  },

  // Restart=on-failure restarts the service after an exit status other
  // than zero or a crash, and leaves it stopped after a clean exit
  // (systemd.service(5)).
  unit(argv) {
    return `[Unit]
Description=Sval agent access through Tailscale

[Service]
ExecStart=${argv.map(systemdQuote).join(" ")}
Restart=on-failure

[Install]
WantedBy=default.target
`;
  },

  installed(id) {
    return localFile(this.path(id)).exists();
  },

  async current(id, argv) {
    return (await readOrNull(this.path(id))) === this.unit(argv);
  },

  async systemctl(args, check = true) {
    if (check) {
      await runOrThrow("systemctl", ["--user", ...args]);
    } else {
      await run("systemctl", ["--user", ...args]);
    }
  },

  async install(id, argv) {
    const path = this.path(id);
    const replacing = this.installed(id);
    await IOUtils.makeDirectory(PathUtils.parent(path), {
      createAncestors: true,
    });
    await writeUTF8Atomic(path, this.unit(argv));
    // `enable --now` starts a stopped service and leaves a running one
    // alone, so one an earlier entry started is restarted on the new unit.
    try {
      await this.systemctl(["daemon-reload"]);
      await this.systemctl(["enable", "--now", unit(id)]);
      if (replacing) {
        await this.systemctl(["restart", unit(id)]);
      }
    } catch (e) {
      await this.remove(id);
      throw e;
    }
  },

  async remove(id) {
    await this.systemctl(["disable", "--now", unit(id)], false);
    await IOUtils.remove(this.path(id), { ignoreAbsent: true });
    await this.systemctl(["daemon-reload"], false);
  },
};

// The Run key starts its programs once at each login and never restarts
// one, so a helper that exits stays stopped until the next login.
const win = {
  installed(id) {
    return (
      lazy.WindowsRegistry.readRegKey(
        Ci.nsIWindowsRegKey.ROOT_KEY_CURRENT_USER,
        runKey,
        runValue(id)
      ) !== undefined
    );
  },

  async current(id, argv) {
    return (
      lazy.WindowsRegistry.readRegKey(
        Ci.nsIWindowsRegKey.ROOT_KEY_CURRENT_USER,
        runKey,
        runValue(id)
      ) === this.command(argv)
    );
  },

  command(argv) {
    return argv.map(windowsQuote).join(" ");
  },

  async install(id, argv) {
    const key = Cc["@mozilla.org/windows-registry-key;1"].createInstance(
      Ci.nsIWindowsRegKey
    );
    key.create(
      Ci.nsIWindowsRegKey.ROOT_KEY_CURRENT_USER,
      runKey,
      Ci.nsIWindowsRegKey.ACCESS_WRITE
    );
    try {
      key.writeStringValue(runValue(id), this.command(argv));
    } finally {
      key.close();
    }
  },

  async remove(id) {
    lazy.WindowsRegistry.removeRegKey(
      Ci.nsIWindowsRegKey.ROOT_KEY_CURRENT_USER,
      runKey,
      runValue(id)
    );
  },
};

/**
 * @param {string} path
 * @returns {Promise<string|null>} The file's text, or null when it is not
 *   there.
 */
async function readOrNull(path) {
  try {
    return await IOUtils.readUTF8(path);
  } catch (err) {
    if (err.name == "NotFoundError") {
      return null;
    }
    throw err;
  }
}

function localFile(path) {
  const file = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
  file.initWithPath(path);
  return file;
}

function platform() {
  switch (AppConstants.platform) {
    case "macosx":
      return mac;
    case "win":
      return win;
    case "linux":
      return linux;
  }
  throw new Error(`No login item on ${AppConstants.platform}`);
}

export const SvalLoginItem = {
  /**
   * Registers `program` to run with `args` at each login and starts it.
   * Replaces the entry an earlier call made for `id`. On Windows the Run
   * key starts it only at the next login, so the caller starts it for this
   * session.
   *
   * @param {object} options
   * @param {string} options.id The entry's id, lowercase hex.
   * @param {string} options.program An absolute path.
   * @param {string[]} options.args
   */
  async install({ id, program, args }) {
    await platform().install(checked(id), [program, ...args]);
  },

  /**
   * Stops the program where the platform runs it, and deletes the entry
   * for `id`. Does nothing when no entry is there.
   *
   * @param {string} id
   */
  async remove(id) {
    const target = platform();
    if (!target.installed(checked(id))) {
      return;
    }
    await target.remove(id);
  },

  /**
   * @param {string} id
   * @returns {boolean} Whether the entry for `id` is there.
   */
  installed(id) {
    return platform().installed(checked(id));
  },

  /**
   * Whether the entry for `id` is there and holds what `install` would
   * write for `program` and `args`. An entry another copy of Sval wrote
   * names that copy's helper, and is not current for this one.
   *
   * @param {object} options
   * @param {string} options.id The entry's id, lowercase hex.
   * @param {string} options.program An absolute path.
   * @param {string[]} options.args
   * @returns {Promise<boolean>}
   */
  async current({ id, program, args }) {
    return platform().current(checked(id), [program, ...args]);
  },

  /**
   * Replaces the runner for `launchctl` and `systemctl`, or restores the
   * real one with null.
   *
   * @param {Function|null} runner `(command, args) => Promise<exitCode>`.
   */
  setRunnerForTests(runner) {
    run = runner ?? runProgram;
  },

  /**
   * Puts the Windows entry under a key of HKCU other than the Run key, or
   * back in it with null.
   *
   * @param {string|null} path
   */
  setRunKeyForTests(path) {
    runKey = path ?? RUN_KEY;
  },
};
