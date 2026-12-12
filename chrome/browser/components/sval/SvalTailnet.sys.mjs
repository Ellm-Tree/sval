/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Turns Tailscale access on and off (tailnet agents spec §3, §5, §6).
 *
 * Sval and the helper, `sval-tailnet`, share only files in
 * `<profile>/sval-agents/tailnet/`, a directory only the owner can open:
 * Sval writes `config.json` and an optional `authkey`, the helper writes
 * `status.json` and, while it holds `helper.lock`, its pid in `helper.pid`,
 * and the helper's `sval-mcp` sessions keep the last tool list Sval gave in
 * `tools.json`, so an agent that connects while Sval is closed gets its
 * tools without starting Sval.
 * The pairing the helper's `sval-mcp` sessions connect
 * through is an unattended agent in the agents' store, and its secret is the
 * file `sval-mcp`'s `FileStore` reads for the account `tailnet_account`
 * names.
 *
 * Tailscale access is either fully on or fully off. `turnOn` pairs first, so
 * a session that reads the secret file always finds its pairing, and a step
 * that fails undoes the steps before it. While agent access is off,
 * Tailscale access is paused: the helper and its login item are gone, and
 * the pairing, its rules and the node's sign-in stay (`follow`).
 *
 * Log lines carry error names alone: never a login, device, tag, auth URL,
 * key or secret (CONTRIBUTING.md rule 10).
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { AGENT_DIR } from "moz-src:///browser/components/sval/SvalAgentConst.sys.mjs";
import {
  hostOf,
  POLICY_VERSION,
} from "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs";
import { makePrivateDirectory } from "moz-src:///browser/components/sval/SvalAgentStore.sys.mjs";
import { sha256Hex } from "moz-src:///browser/components/sval/SvalBytes.sys.mjs";
import { readJSONOrNull } from "moz-src:///browser/components/sval/SvalJSONFile.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";
import {
  writePrivateFile,
  writePrivateJSON,
} from "moz-src:///browser/components/sval/SvalPrivateFile.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
  SvalLoginItem: "moz-src:///browser/components/sval/SvalLoginItem.sys.mjs",
  Subprocess: "resource://gre/modules/Subprocess.sys.mjs",
  ctypes: "resource://gre/modules/ctypes.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
});

/** The helper's directory under `AGENT_DIR`, and the files it holds. */
const TAILNET_DIR = "tailnet";
const CONFIG_FILE = "config.json";
const AUTH_KEY_FILE = "authkey";
const STATUS_FILE = "status.json";
const LOCK_FILE = "helper.lock";
const PID_FILE = "helper.pid";
const TOOLS_FILE = "tools.json";

/**
 * The node's state, under the helper's state directory: `tsnet.Server`
 * keeps its `ipn.StateStore` in `tailscaled.state` under its `Dir`, and the
 * profile manager writes `_current-profile` there only once a login has
 * given the node an id and a user (`profileManager.setProfilePrefs`).
 */
const STATE_DIR = "state";
const NODE_STATE_FILE = "tailscaled.state";
const SIGNED_IN_KEY = "_current-profile";

/**
 * How long turning off waits for the helper to let its lock go, and how
 * often it looks.
 */
export const STOP_WAIT_MS = 5000;
const STOP_POLL_MS = 100;

/**
 * How long a read waits for the helper to finish replacing the file, and
 * how often it tries.
 */
const REPLACE_WAIT_MS = 2000;
const REPLACE_POLL_MS = 10;

/**
 * Reads a file the helper replaces through a rename. On Windows a read that
 * lands on the rename is refused with `ERROR_SHARING_VIOLATION`, which
 * `IOUtils` rejects as a NotAllowedError, and the next read finds the new
 * file.
 *
 * @template T
 * @param {function(): Promise<T>} read
 * @returns {Promise<T>}
 */
async function readReplaced(read) {
  const until = Date.now() + REPLACE_WAIT_MS;
  for (;;) {
    try {
      return await read();
    } catch (err) {
      if (
        AppConstants.platform != "win" ||
        err?.name !== "NotAllowedError" ||
        Date.now() >= until
      ) {
        throw err;
      }
    }
    await new Promise(resolve => lazy.setTimeout(resolve, REPLACE_POLL_MS));
  }
}

/**
 * How long turning on waits for a logout-only run of the helper
 * (`sval-tailnet --logout`), which gives the control server three seconds,
 * before it ends the run and goes on.
 */
const LOGOUT_RUN_MS = 10_000;

/** What Settings calls the pairing every tailnet session connects through. */
const PAIRING_LABEL = "Agent access through Tailscale";

/**
 * The rules turning on starts with (spec §5): agents act on every site, in
 * an Isolated Workspace, with downloads, uploads and developer tools off,
 * and no site of their own or site they can't open.
 */
export const DEFAULT_RULES = Object.freeze({
  isolated: true,
  access: "full",
  downloads: false,
  devtools: false,
  uploadsFolder: null,
  sites: Object.freeze({}),
  blocked: Object.freeze([]),
});

/** Who a first turn-on lets connect: the owner's untagged devices (§4). */
export const DEFAULT_ALLOWED = Object.freeze([
  Object.freeze({ kind: "owner" }),
]);

/**
 * What agents can do on every site, and on a site of its own (spec §5):
 * open its pages and make changes, or open them alone. Each is an answer
 * that never asks.
 */
const ACCESS = ["full", "read-only"];

/** The Make changes answer each of `ACCESS` records. */
const CHANGES_OF_ACCESS = { full: "allow", "read-only": "deny" };

/**
 * `sval-mcp`'s `tailnet_account`: a JSON array of three, so no AI app's
 * two-element account can spell it. `JSON.stringify` writes it as
 * `serde_json`'s compact form does.
 *
 * @param {string} profile The profile directory as `sval-mcp` spells it.
 * @returns {string}
 */
function tailnetAccount(profile) {
  return JSON.stringify([profile, "tailnet", true]);
}

/**
 * The first 32 hex digits of the SHA-256 of `profile`'s Tailscale access
 * account, as `sval-mcp`'s `digest_of` gives them. It names the secret's
 * file and the profile's login item.
 *
 * @param {string} profile
 * @returns {Promise<string>}
 */
export async function profileDigest(profile) {
  return (await sha256Hex(tailnetAccount(profile))).slice(0, 32);
}

/**
 * The name of the file `sval-mcp`'s `FileStore` keeps the Tailscale access
 * secret in for `profile`: `secret-` and `profileDigest`.
 *
 * @param {string} profile
 * @returns {Promise<string>}
 */
export async function secretFileName(profile) {
  return `secret-${await profileDigest(profile)}.json`;
}

/** The suffix that marks Sval's node among the computer's own. */
const HOST_SUFFIX = "-sval";

/**
 * The longest name a node gets: one DNS label. Tailscale cuts a longer one
 * to fit, which would cut the suffix first.
 */
const MAX_HOSTNAME = 63;

/**
 * The node's name on the tailnet: the host's name lowercased, with every
 * character outside `[a-z0-9-]` dropped and shortened to fit, and `-sval`,
 * so the owner finds it beside the computer's own name in Tailscale's lists.
 *
 * @param {string} hostName
 * @returns {string}
 */
export function hostnameFor(hostName) {
  const device = String(hostName)
    .toLowerCase()
    .replace(/[^a-z0-9-]/g, "")
    .slice(0, MAX_HOSTNAME - HOST_SUFFIX.length);
  return device ? `${device}${HOST_SUFFIX}` : "sval";
}

/**
 * @param {unknown} site
 * @returns {boolean} Whether `site` names a rule as the policy's lookups
 *   reach it: the host `hostOf` gives for an address on it.
 */
function isListable(site) {
  if (typeof site !== "string" || !site) {
    return false;
  }
  try {
    return (
      hostOf(`http://${site.includes(":") ? `[${site}]` : site}/`) === site
    );
  } catch {
    return false;
  }
}

/**
 * @param {string} typed What the owner typed for a site: a name, an
 *   address or a whole URL.
 * @returns {string|null} The name a rule for it is saved under, as the
 *   policy's lookups reach it (`hostOf`), or null for text that names no
 *   site an agent can open.
 */
export function siteOfTyped(typed) {
  const text = String(typed).trim();
  if (!text) {
    return null;
  }
  const bare = /^[a-z][a-z0-9+.-]*:\/\//i.test(text) ? text : `http://${text}`;
  try {
    const host = hostOf(bare);
    return host && isListable(host) ? host : null;
  } catch {
    return null;
  }
}

/**
 * @param {unknown} path
 * @returns {boolean} Whether `path` is an upload folder the rules can hold:
 *   null for none, or an absolute path.
 */
const isFolder = path =>
  path === null || (typeof path === "string" && PathUtils.isAbsolute(path));

/**
 * @param {object} rules
 * @throws When `rules` is not the shape `policyFromRules` takes, names a
 *   site no rule can be saved under (`isListable`), or names one site in
 *   both lists.
 */
function checkRules(rules) {
  const site = entry =>
    entry &&
    typeof entry === "object" &&
    ACCESS.includes(entry.access) &&
    typeof entry.downloads === "boolean" &&
    typeof entry.devtools === "boolean" &&
    isFolder(entry.uploadsFolder);
  const well =
    rules &&
    typeof rules === "object" &&
    typeof rules.isolated === "boolean" &&
    ACCESS.includes(rules.access) &&
    typeof rules.downloads === "boolean" &&
    typeof rules.devtools === "boolean" &&
    isFolder(rules.uploadsFolder) &&
    rules.sites &&
    typeof rules.sites === "object" &&
    !Array.isArray(rules.sites) &&
    Object.values(rules.sites).every(site) &&
    Array.isArray(rules.blocked);
  if (!well) {
    throw new Error("the Tailscale access rules are malformed");
  }
  const named = Object.keys(rules.sites);
  if (![...named, ...rules.blocked].every(isListable)) {
    throw new Error("a listed site is not a site");
  }
  if (rules.blocked.some(name => Object.hasOwn(rules.sites, name))) {
    throw new Error("a site is in both lists");
  }
}

/**
 * @param {string|null} path
 * @returns {object} An `uploads` entry allowing the files directly in
 *   `path`.
 */
const folderEntry = path => ({ folders: [{ path, subfolders: false }] });

/**
 * The agent policy that holds the owner's rules (spec §5), in
 * `DEFAULT_POLICY`'s shape. The every-site choices are the policy's default,
 * which opens every site, and its `fileDefaults`. A site of its own holds
 * Open pages: Allow and an answer for each of Make changes, downloads,
 * uploads and developer tools, and a site agents can't open holds Open
 * pages: Deny alone.
 * What the policy grants nowhere asks, and an unattended agent's question is
 * a refusal, so apps are refused everywhere, and a device on the local
 * network (`localPlaceOf`) is reached only as a site of its own.
 *
 * @param {object} rules
 * @param {boolean} rules.isolated Kept on the pairing, outside the policy.
 * @param {"full"|"read-only"} rules.access
 * @param {boolean} rules.downloads
 * @param {boolean} rules.devtools
 * @param {string|null} rules.uploadsFolder The one folder uploads may come
 *   from on every site, an absolute path, or null for none.
 * @param {{[site: string]: {access: string, downloads: boolean,
 *   devtools: boolean, uploadsFolder: string|null}}} rules.sites Sites with
 *   rules of their own, keyed as `isListable` takes them, each `access` one
 *   of `ACCESS`.
 * @param {string[]} rules.blocked Sites agents can't open.
 * @returns {object}
 * @throws For malformed rules (`checkRules`).
 */
export function policyFromRules(rules) {
  checkRules(rules);
  const own = Object.entries(rules.sites);
  const each = value =>
    Object.fromEntries(own.map(([name, s]) => [name, value(s)]));
  const answer = on => (on ? "allow" : "deny");
  // Each switch the owner turned off is recorded as a refusal, so the
  // policy states every answer the owner gave.
  // Markup Notes are the owner's own, which no rule hands to an agent.
  const defaults = {
    changes: CHANGES_OF_ACCESS[rules.access],
    downloads: answer(rules.downloads),
    uploads: rules.uploadsFolder ? folderEntry(rules.uploadsFolder) : "deny",
    devtools: answer(rules.devtools),
    markup: "deny",
  };
  return {
    version: POLICY_VERSION,
    default: "allow",
    sites: {
      ...each(() => "allow"),
      ...Object.fromEntries(rules.blocked.map(name => [name, "deny"])),
    },
    changes: each(s => CHANGES_OF_ACCESS[s.access]),
    downloads: each(s => answer(s.downloads)),
    uploads: each(s =>
      s.uploadsFolder ? folderEntry(s.uploadsFolder) : "deny"
    ),
    devtools: each(s => answer(s.devtools)),
    markup: {},
    apps: {},
    pageTools: "off",
    fileDefaults: defaults,
  };
}

/**
 * The rules a policy `policyFromRules` made holds.
 *
 * @param {object} policy As `policyFromRules` returns it.
 * @param {boolean} isolated
 * @returns {object} Rules as `policyFromRules` takes them.
 */
export function rulesFromPolicy(policy, isolated) {
  const folderOf = entry => entry?.folders?.[0]?.path ?? null;
  const defaults = policy.fileDefaults ?? {};
  const sites = {};
  const blocked = [];
  const accessOf = changes => (changes === "deny" ? "read-only" : "full");
  for (const [name, open] of Object.entries(policy.sites ?? {})) {
    if (open === "deny") {
      blocked.push(name);
      continue;
    }
    sites[name] = {
      access: accessOf(policy.changes?.[name]),
      downloads: policy.downloads?.[name] === "allow",
      devtools: policy.devtools?.[name] === "allow",
      uploadsFolder: folderOf(policy.uploads?.[name]),
    };
  }
  return {
    isolated,
    access: accessOf(defaults.changes),
    downloads: defaults.downloads === "allow",
    devtools: defaults.devtools === "allow",
    uploadsFolder: folderOf(defaults.uploads),
    sites,
    blocked,
  };
}

/**
 * @param {unknown} value
 * @returns {string} `value` when it is a non-empty string.
 * @throws Otherwise.
 */
function required(value) {
  if (typeof value !== "string" || !value) {
    throw new Error("an allowed-list entry is missing its value");
  }
  return value;
}

/**
 * The allowed list as `config.json` holds it, each entry with only the
 * fields its kind names. The helper refuses a whole config holding an entry
 * it cannot read, and exits when it starts on one, so a list it would
 * refuse is never written. A device matches on its `id`, the node's
 * StableID; its `name` is for display.
 *
 * @param {object[]} allowed
 * @returns {object[]}
 * @throws For an entry the helper would refuse.
 */
function configEntries(allowed) {
  return allowed.map(entry => {
    switch (entry?.kind) {
      case "owner":
        return { kind: "owner" };
      case "device":
        return {
          kind: "device",
          name: typeof entry.name === "string" ? entry.name : "",
          id: required(entry.id),
        };
      case "tag":
        return { kind: "tag", tag: required(entry.tag) };
      case "user":
        return { kind: "user", login: required(entry.login) };
    }
    throw new Error("an allowed-list entry has an unknown kind");
  });
}

/**
 * Starts the helper for this session, where the login item starts it only
 * at the next login. Its output is read and dropped, so a full pipe never
 * stalls it.
 *
 * @param {string} program
 * @param {string[]} args
 */
async function startProcess(program, args) {
  const proc = await lazy.Subprocess.call({
    command: program,
    arguments: args,
    stderr: "stdout",
  });
  proc.stdin.close().catch(() => {});
  (async () => {
    while (await proc.stdout.readString()) {
      // Dropped.
    }
  })().catch(() => {});
}

/**
 * Opens the process `pid` names, through one handle that both names its
 * image and ends it, so the process ended is the one whose image was read.
 * Sval holds no handle to a helper the Run key started at login, so the pid
 * the helper recorded is how it is found.
 *
 * @param {number} pid
 * @returns {{image: string, terminate: () => void, close: () => void}}
 *   `image` is the process's executable, from `QueryFullProcessImageNameW`.
 */
function openProcess(pid) {
  const ctypes = lazy.ctypes;
  const kernel32 = ctypes.open("kernel32.dll");
  let handle = null;
  try {
    const open = kernel32.declare(
      "OpenProcess",
      ctypes.winapi_abi,
      ctypes.voidptr_t,
      ctypes.uint32_t,
      ctypes.int32_t,
      ctypes.uint32_t
    );
    const queryImage = kernel32.declare(
      "QueryFullProcessImageNameW",
      ctypes.winapi_abi,
      ctypes.int32_t,
      ctypes.voidptr_t,
      ctypes.uint32_t,
      ctypes.char16_t.ptr,
      ctypes.uint32_t.ptr
    );
    const terminate = kernel32.declare(
      "TerminateProcess",
      ctypes.winapi_abi,
      ctypes.int32_t,
      ctypes.voidptr_t,
      ctypes.uint32_t
    );
    const closeHandle = kernel32.declare(
      "CloseHandle",
      ctypes.winapi_abi,
      ctypes.int32_t,
      ctypes.voidptr_t
    );
    const PROCESS_TERMINATE = 0x0001;
    const PROCESS_QUERY_LIMITED_INFORMATION = 0x1000;
    handle = open(
      PROCESS_TERMINATE | PROCESS_QUERY_LIMITED_INFORMATION,
      0,
      pid
    );
    if (handle.isNull()) {
      throw new Error(`OpenProcess failed with ${ctypes.winLastError}`);
    }
    const buffer = ctypes.char16_t.array(32768)();
    const size = ctypes.uint32_t(buffer.length);
    if (!queryImage(handle, 0, buffer, size.address())) {
      throw new Error(
        `QueryFullProcessImageNameW failed with ${ctypes.winLastError}`
      );
    }
    const opened = handle;
    handle = null;
    return {
      image: buffer.readString().slice(0, size.value),
      terminate() {
        if (!terminate(opened, 1)) {
          throw new Error(
            `TerminateProcess failed with ${ctypes.winLastError}`
          );
        }
      },
      close() {
        try {
          closeHandle(opened);
        } finally {
          kernel32.close();
        }
      },
    };
  } catch (err) {
    if (handle && !handle.isNull()) {
      kernel32.declare(
        "CloseHandle",
        ctypes.winapi_abi,
        ctypes.int32_t,
        ctypes.voidptr_t
      )(handle);
    }
    kernel32.close();
    throw err;
  }
}

/**
 * The final path of the existing file or directory `path` names, as
 * `GetFinalPathNameByHandleW` gives it for a handle opened with
 * `FILE_FLAG_BACKUP_SEMANTICS`, which is what Rust's `fs::canonicalize`
 * reads on Windows: junctions, links, short names and case resolved. The
 * verbatim prefix is taken off as `WinUtils::ResolveJunctionPointsAndSymLinks`
 * takes it off.
 *
 * @param {string} path
 * @returns {string}
 */
function windowsFinalPath(path) {
  const ctypes = lazy.ctypes;
  const kernel32 = ctypes.open("kernel32.dll");
  try {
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
    const finalPath = kernel32.declare(
      "GetFinalPathNameByHandleW",
      ctypes.winapi_abi,
      ctypes.uint32_t,
      ctypes.voidptr_t,
      ctypes.char16_t.ptr,
      ctypes.uint32_t,
      ctypes.uint32_t
    );
    const closeHandle = kernel32.declare(
      "CloseHandle",
      ctypes.winapi_abi,
      ctypes.int32_t,
      ctypes.voidptr_t
    );
    const FILE_SHARE_ALL = 0x7;
    const OPEN_EXISTING = 3;
    const FILE_FLAG_BACKUP_SEMANTICS = 0x02000000;
    const invalid = String(ctypes.cast(ctypes.int64_t(-1), ctypes.voidptr_t));
    const handle = createFile(
      path,
      0,
      FILE_SHARE_ALL,
      null,
      OPEN_EXISTING,
      FILE_FLAG_BACKUP_SEMANTICS,
      null
    );
    if (String(handle) == invalid) {
      throw new Error(`CreateFileW failed with ${ctypes.winLastError}`);
    }
    try {
      const buffer = ctypes.char16_t.array(32768)();
      // VOLUME_NAME_DOS with FILE_NAME_NORMALIZED is flags 0.
      const length = finalPath(handle, buffer, buffer.length, 0);
      if (length == 0 || length >= buffer.length) {
        throw new Error(
          `GetFinalPathNameByHandleW failed with ${ctypes.winLastError}`
        );
      }
      const full = buffer.readString().slice(0, length);
      if (full.startsWith("\\\\?\\UNC\\")) {
        return `\\\\${full.slice(8)}`;
      }
      return full.startsWith("\\\\?\\") ? full.slice(4) : full;
    } finally {
      closeHandle(handle);
    }
  } finally {
    kernel32.close();
  }
}

/**
 * How `sval-mcp`'s `profile_spelling` spells `path`: its longest existing
 * ancestor resolved, as Rust's `fs::canonicalize` resolves it, with the rest
 * appended. On macOS and Linux `nsIFile.normalize` is `realpath`, which is
 * what `canonicalize` calls there.
 *
 * @param {string} path An absolute path.
 * @returns {string}
 */
export function spellingOf(path) {
  const missing = [];
  let existing = path;
  for (;;) {
    const file = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
    file.initWithPath(existing);
    if (file.exists()) {
      let resolved;
      if (AppConstants.platform == "win") {
        resolved = windowsFinalPath(existing);
      } else {
        file.normalize();
        resolved = file.path;
      }
      return missing.length ? PathUtils.join(resolved, ...missing) : resolved;
    }
    const parent = PathUtils.parent(existing);
    if (!parent) {
      return path;
    }
    missing.unshift(PathUtils.filename(existing));
    existing = parent;
  }
}

/**
 * Takes the lock the helper holds on `helper.lock` while it runs, as the
 * helper takes it: `flock` with `LOCK_EX | LOCK_NB` on Unix, and
 * `LockFileEx` on the first byte, exclusive and failing at once, on
 * Windows. Both locks belong to the open file, so a second open in this
 * process meets the helper's lock as another process would.
 *
 * @param {string} path
 * @returns {(() => void)|null} Lets the lock go; null when another holds
 *   it. A file that is not there is a lock nobody holds.
 */
export function tryHelperLock(path) {
  return AppConstants.platform == "win"
    ? tryWindowsLock(path)
    : tryUnixLock(path);
}

function tryUnixLock(path) {
  const ctypes = lazy.ctypes;
  const libc = ctypes.open(
    AppConstants.platform == "macosx"
      ? "/usr/lib/libSystem.B.dylib"
      : "libc.so.6"
  );
  let keepOpen = false;
  try {
    const open = libc.declare(
      "open",
      ctypes.default_abi,
      ctypes.int,
      ctypes.char.ptr,
      ctypes.int
    );
    const flock = libc.declare(
      "flock",
      ctypes.default_abi,
      ctypes.int,
      ctypes.int,
      ctypes.int
    );
    const close = libc.declare(
      "close",
      ctypes.default_abi,
      ctypes.int,
      ctypes.int
    );
    const O_RDWR = 2;
    const LOCK_EX = 2;
    const LOCK_NB = 4;
    const ENOENT = 2;
    const EWOULDBLOCK = AppConstants.platform == "macosx" ? 35 : 11;
    const fd = open(path, O_RDWR);
    if (fd < 0) {
      if (ctypes.errno == ENOENT) {
        return () => {};
      }
      throw new Error(`open failed with ${ctypes.errno}`);
    }
    if (flock(fd, LOCK_EX | LOCK_NB) != 0) {
      const errno = ctypes.errno;
      close(fd);
      if (errno == EWOULDBLOCK) {
        return null;
      }
      throw new Error(`flock failed with ${errno}`);
    }
    // Closing the descriptor lets the lock go.
    keepOpen = true;
    return () => {
      try {
        close(fd);
      } finally {
        libc.close();
      }
    };
  } finally {
    if (!keepOpen) {
      libc.close();
    }
  }
}

function tryWindowsLock(path) {
  const ctypes = lazy.ctypes;
  const OVERLAPPED = new ctypes.StructType("OVERLAPPED", [
    { Internal: ctypes.uintptr_t },
    { InternalHigh: ctypes.uintptr_t },
    { Offset: ctypes.uint32_t },
    { OffsetHigh: ctypes.uint32_t },
    { hEvent: ctypes.voidptr_t },
  ]);
  const kernel32 = ctypes.open("kernel32.dll");
  const declare = () => ({
    createFile: kernel32.declare(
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
    ),
    lockFileEx: kernel32.declare(
      "LockFileEx",
      ctypes.winapi_abi,
      ctypes.int32_t,
      ctypes.voidptr_t,
      ctypes.uint32_t,
      ctypes.uint32_t,
      ctypes.uint32_t,
      ctypes.uint32_t,
      OVERLAPPED.ptr
    ),
    closeHandle: kernel32.declare(
      "CloseHandle",
      ctypes.winapi_abi,
      ctypes.int32_t,
      ctypes.voidptr_t
    ),
  });
  let keepOpen = false;
  try {
    const { createFile, lockFileEx, closeHandle } = declare();
    const GENERIC_READ_WRITE = 0xc0000000;
    const FILE_SHARE_ALL = 0x7;
    const OPEN_EXISTING = 3;
    const NOT_FOUND = new Set([2, 3]);
    const LOCKFILE_EXCLUSIVE_FAIL_IMMEDIATELY = 0x3;
    const ERROR_LOCK_VIOLATION = 33;
    const invalid = String(ctypes.cast(ctypes.int64_t(-1), ctypes.voidptr_t));
    const handle = createFile(
      path,
      GENERIC_READ_WRITE,
      FILE_SHARE_ALL,
      null,
      OPEN_EXISTING,
      0,
      null
    );
    if (String(handle) == invalid) {
      if (NOT_FOUND.has(ctypes.winLastError)) {
        return () => {};
      }
      throw new Error(`CreateFileW failed with ${ctypes.winLastError}`);
    }
    const overlapped = new OVERLAPPED();
    if (
      !lockFileEx(
        handle,
        LOCKFILE_EXCLUSIVE_FAIL_IMMEDIATELY,
        0,
        1,
        0,
        overlapped.address()
      )
    ) {
      const error = ctypes.winLastError;
      closeHandle(handle);
      if (error == ERROR_LOCK_VIOLATION) {
        return null;
      }
      throw new Error(`LockFileEx failed with ${error}`);
    }
    // Closing the handle lets the lock go.
    keepOpen = true;
    return () => {
      try {
        closeHandle(handle);
      } finally {
        kernel32.close();
      }
    };
  } finally {
    if (!keepOpen) {
      kernel32.close();
    }
  }
}

/**
 * Runs the helper once with `args` and settles when it ends, or ends it
 * after `LOGOUT_RUN_MS`.
 *
 * @param {string} program
 * @param {string[]} args
 */
async function runHelperToEnd(program, args) {
  const proc = await lazy.Subprocess.call({
    command: program,
    arguments: args,
    stderr: "stdout",
  });
  proc.stdin.close().catch(() => {});
  (async () => {
    while (await proc.stdout.readString()) {
      // Dropped.
    }
  })().catch(() => {});
  let timer;
  const late = new Promise(resolve => {
    timer = lazy.setTimeout(() => resolve("late"), LOGOUT_RUN_MS);
  });
  try {
    const ended = await Promise.race([proc.wait(), late]);
    if (ended === "late") {
      SvalLog.warn("a logout run of the Tailscale helper ran long");
      await proc.kill();
    } else if (ended.exitCode !== 0) {
      SvalLog.warn(
        `a logout run of the Tailscale helper failed with exit code ${ended.exitCode}`
      );
    }
  } finally {
    lazy.clearTimeout(timer);
  }
}

/**
 * @returns {string} `sval-tailnet`'s path, beside Sval's own executable,
 *   where packaging puts it.
 */
function helperPath() {
  const file = Services.dirsvc.get("XREExeF", Ci.nsIFile).parent;
  file.append(
    AppConstants.platform == "win" ? "sval-tailnet.exe" : "sval-tailnet"
  );
  return file.path;
}

/**
 * @returns {string} The profile directory as `sval-mcp` spells it
 *   (`spellingOf`), so both name one account.
 */
function profileSpelling() {
  return spellingOf(Services.dirsvc.get("ProfD", Ci.nsIFile).path);
}

/**
 * Unpairs through agent access, which also ends the pairing's live
 * sessions, or through the agents file while access is off.
 *
 * @param {string} agentId
 * @param {object} options As `SvalAgents.unpair` takes them.
 * @returns {Promise<boolean>}
 */
async function unpairAgent(agentId, options) {
  if (await lazy.SvalAgents.unpair(agentId, options)) {
    return true;
  }
  return (
    (await lazy.SvalAgents.withStore(store => store.unpair(agentId))) ?? false
  );
}

/**
 * The rules and allowed list are saved, and the helper's config, which
 * names who the helper lets connect, still holds the list before them.
 */
export class ConfigNotWrittenError extends Error {
  /** @param {Error} cause */
  constructor(cause) {
    super("the helper's config was not written", { cause });
    this.name = "ConfigNotWrittenError";
  }
}

/**
 * Makes Tailscale access for one profile.
 *
 * @param {object} parts
 * @param {string} parts.profile The profile directory, as `sval-mcp` spells
 *   it.
 * @param {(use: Function) => Promise<any>} parts.withStore Runs `use` with
 *   the agents' store, as `SvalAgents.withStore` does.
 * @param {(agentId: string, options: object) => Promise<boolean>}
 *   parts.unpair As `SvalAgents.unpair`.
 * @param {{install: Function, remove: Function, current: Function}}
 *   parts.loginItem As `SvalLoginItem`.
 * @param {string} parts.program The helper's path.
 * @param {string} parts.hostName This computer's name.
 * @param {{start: Function, open: Function}|null} parts.helperProcess
 *   Where the login item neither starts nor stops the helper, as on
 *   Windows: `start(program, args)` starts it for this session and
 *   `open(pid)` gives the process as `openProcess` does. Null where the
 *   login item does both.
 * @param {(path: string) => ((() => void)|null)} [parts.tryLock] As
 *   `tryHelperLock`.
 * @param {number} [parts.stopWaitMs] How long to wait for the helper to
 *   let its lock go, `STOP_WAIT_MS` unless a test waits less.
 * @param {(program: string, args: string[]) => Promise<void>}
 *   [parts.runToEnd] Runs the helper once and settles when it ends or
 *   `LOGOUT_RUN_MS` has passed, as `runHelperToEnd` does.
 * @returns {object}
 */
export function createTailnet({
  profile,
  withStore,
  unpair,
  loginItem,
  program,
  hostName,
  helperProcess,
  tryLock = tryHelperLock,
  stopWaitMs = STOP_WAIT_MS,
  runToEnd = runHelperToEnd,
}) {
  const agentDir = PathUtils.join(profile, AGENT_DIR);
  const dir = PathUtils.join(agentDir, TAILNET_DIR);
  const configPath = PathUtils.join(dir, CONFIG_FILE);
  const authKeyPath = PathUtils.join(dir, AUTH_KEY_FILE);
  const statusPath = PathUtils.join(dir, STATUS_FILE);
  const lockPath = PathUtils.join(dir, LOCK_FILE);
  const pidPath = PathUtils.join(dir, PID_FILE);
  const toolsPath = PathUtils.join(dir, TOOLS_FILE);
  const nodeStateDir = PathUtils.join(dir, STATE_DIR);
  const nodeStatePath = PathUtils.join(nodeStateDir, NODE_STATE_FILE);
  const args = ["--profile", profile];

  /**
   * The helper holds its lock while it runs, and the OS lets the lock go
   * however the helper ends.
   *
   * @returns {boolean} Whether no helper runs for this profile.
   */
  function helperGone() {
    const release = tryLock(lockPath);
    if (!release) {
      return false;
    }
    release();
    return true;
  }

  /**
   * @returns {Promise<boolean>} Whether the helper let its lock go within
   *   `STOP_WAIT_MS`.
   */
  async function helperStopped() {
    for (let waited = 0; ; waited += STOP_POLL_MS) {
      if (helperGone()) {
        return true;
      }
      if (waited >= stopWaitMs) {
        return false;
      }
      await new Promise(resolve => lazy.setTimeout(resolve, STOP_POLL_MS));
    }
  }

  /**
   * Ends the running helper by the pid it recorded. The pid is read only
   * while the lock is held: the helper writes the file once it holds the
   * lock and removes it before letting the lock go.
   */
  async function terminateHelper() {
    if (helperGone()) {
      return;
    }
    const pid = Number(
      (await readReplaced(() => IOUtils.readUTF8(pidPath))).trim()
    );
    if (!Number.isSafeInteger(pid) || pid <= 0) {
      throw new Error("helper.pid names no process");
    }
    // A pid file a helper ended by TerminateProcess left can name another
    // process by the time a new helper takes the lock, so only the helper's
    // own image is ended. Otherwise the wait goes on until the new helper
    // records its pid.
    const process = helperProcess.open(pid);
    try {
      if (
        spellingOf(process.image).toLowerCase() ===
        spellingOf(program).toLowerCase()
      ) {
        process.terminate();
      }
    } finally {
      process.close();
    }
  }

  /**
   * Stops a helper running for this profile, through its login item where
   * that runs it, and by its pid otherwise.
   *
   * @throws When the helper does not stop within `STOP_WAIT_MS`.
   */
  async function stopHelper() {
    // A helper whose config is gone logs the node out and leaves on its own.
    if (helperGone() || (await helperStopped())) {
      return;
    }
    await loginItem.remove(await profileDigest(profile));
    if (helperProcess) {
      await terminateHelper();
    }
    if (!(await helperStopped())) {
      throw new Error("the Tailscale helper did not stop in time");
    }
  }

  /**
   * @returns {Promise<boolean>} Whether the node's state holds a sign-in.
   */
  async function nodeSignedIn() {
    const state = await readJSONOrNull(nodeStatePath);
    return !!state && Object.hasOwn(state, SIGNED_IN_KEY);
  }

  /**
   * Logs out a node a failed turn-off left signed in, with no helper
   * running, through a logout-only run of the helper on its state, so the
   * old node's key is expired before its state is deleted. A logout that
   * fails or runs long is logged, and turning on goes on.
   */
  async function logOutLeftover() {
    try {
      if (await nodeSignedIn()) {
        // The node's own name, so the expired device keeps it in the
        // admin console.
        await runToEnd(program, [
          ...args,
          "--logout",
          "--hostname",
          hostnameFor(hostName),
        ]);
        // A run ended at its bound leaves the pid it recorded.
        if (helperGone()) {
          await IOUtils.remove(pidPath, { ignoreAbsent: true });
        }
      }
    } catch (err) {
      SvalLog.warn(
        `logging out a node left signed in failed: ${SvalLog.errorName(err)}`
      );
    }
  }

  const secretPath = async () =>
    PathUtils.join(agentDir, await secretFileName(profile));

  /**
   * @param {(store: object) => any} use
   * @returns {Promise<any>}
   */
  async function inStore(use) {
    let used = false;
    const result = await withStore(store => {
      used = true;
      return use(store);
    });
    if (!used) {
      throw new Error("agent access has not started");
    }
    return result;
  }

  /** @param {object[]} allowed */
  function writeConfig(allowed) {
    return writePrivateJSON(configPath, {
      hostname: hostnameFor(hostName),
      allowed: configEntries(allowed),
      profile,
    });
  }

  /**
   * Takes Tailscale access down: revokes it first, unpairing and deleting
   * the secret so no session can use it, then deletes the helper's config
   * and auth key, removes the login item, stops the helper and, when asked,
   * deletes the node's sign-in. Every step runs whatever an earlier one
   * threw, and the errors are thrown together at the end.
   *
   * @param {string|null} agentId
   * @param {object} options As `SvalAgents.unpair` takes them.
   * @param {boolean} [eraseSignIn] Whether the node's state goes too.
   */
  async function takeDown(agentId, options, eraseSignIn = false) {
    const errors = [];
    const step = async run => {
      try {
        await run();
      } catch (err) {
        errors.push(err);
      }
    };
    if (agentId) {
      await step(() => unpair(agentId, options));
    }
    await step(async () =>
      IOUtils.remove(await secretPath(), { ignoreAbsent: true })
    );
    await step(() => IOUtils.remove(configPath, { ignoreAbsent: true }));
    await step(() => IOUtils.remove(authKeyPath, { ignoreAbsent: true }));
    await step(() => IOUtils.remove(toolsPath, { ignoreAbsent: true }));
    // A helper that finds its config gone logs the node out and leaves on
    // its own, within `STOP_WAIT_MS`. Stopping it before then would leave
    // the node's key valid.
    await helperStopped();
    // Where the login item runs the helper, removing it stops the helper.
    await step(async () => loginItem.remove(await profileDigest(profile)));
    if (helperProcess) {
      await step(terminateHelper);
    }
    await step(async () => {
      // The helper writes its status until it stops. A helper ended by
      // TerminateProcess leaves its pid file behind.
      if (!(await helperStopped())) {
        throw new Error("the Tailscale helper did not stop in time");
      }
      await IOUtils.remove(statusPath, { ignoreAbsent: true });
      await IOUtils.remove(pidPath, { ignoreAbsent: true });
      // Once the helper no longer holds it, and logged out where a helper
      // didn't do it as it left.
      if (eraseSignIn) {
        await logOutLeftover();
        await IOUtils.remove(nodeStateDir, {
          recursive: true,
          ignoreAbsent: true,
        });
      }
    });
    if (errors.length == 1) {
      throw errors[0];
    }
    if (errors.length) {
      throw new AggregateError(errors, "taking Tailscale access down failed");
    }
  }

  return {
    /**
     * Pairs Tailscale access, gives `sval-mcp` its secret, writes the
     * helper's config, and starts the helper at each login and now. A step
     * that fails leaves Tailscale access off and rethrows.
     *
     * @param {object} options
     * @param {object} options.rules As `policyFromRules` takes them.
     * @param {object[]} options.allowed The allowed list (spec §4).
     */
    async turnOn({ rules, allowed }) {
      // Rules or a list that cannot be written fail before anything is.
      const policy = policyFromRules(rules);
      configEntries(allowed);
      await makePrivateDirectory(agentDir);
      await makePrivateDirectory(dir);
      // A turn-off that failed partway can leave its helper running and
      // the node's sign-in on disk. Both go before anything is written, so
      // turning on always starts from a new sign-in.
      await IOUtils.remove(configPath, { ignoreAbsent: true });
      await stopHelper();
      await logOutLeftover();
      await IOUtils.remove(nodeStateDir, {
        recursive: true,
        ignoreAbsent: true,
      });
      // An old helper's report names the old sign-in.
      await IOUtils.remove(statusPath, { ignoreAbsent: true });
      await IOUtils.remove(pidPath, { ignoreAbsent: true });
      const { agentId, secret } = await inStore(store =>
        store.pairUnattended({
          label: PAIRING_LABEL,
          isolated: rules.isolated,
          policy,
          allowed: configEntries(allowed),
        })
      );
      try {
        await writePrivateJSON(await secretPath(), {
          agent_id: agentId,
          secret,
        });
        await writeConfig(allowed);
        await loginItem.install({
          id: await profileDigest(profile),
          program,
          args,
        });
        // A helper already running reads the new config and secret
        // itself, and a second one would leave at once.
        if (helperProcess && helperGone()) {
          await helperProcess.start(program, args);
        }
      } catch (err) {
        SvalLog.warn(
          `turning Tailscale access on failed: ${SvalLog.errorName(err)}`
        );
        await takeDown(agentId, {}).catch(undone =>
          SvalLog.warn(
            `undoing Tailscale access failed: ${SvalLog.errorName(undone)}`
          )
        );
        throw err;
      }
    },

    /**
     * Signs the node in with the auth key in `authKeyFile`, which enrolls a
     * host with no screen: copies the key, leaving the chosen file as it is, and starts
     * the helper again, since the helper reads the key only as it starts.
     * Installing the login item again restarts the helper where the login
     * item runs it.
     *
     * @param {string} authKeyFile
     * @throws While Tailscale access is off, or when the helper does not
     *   stop in time.
     */
    async signInWithKey(authKeyFile) {
      if (!(await inStore(store => store.unattendedAgent()))) {
        throw new Error("Tailscale access is off");
      }
      await writePrivateFile(authKeyPath, await IOUtils.read(authKeyFile));
      if (!helperProcess) {
        await loginItem.install({
          id: await profileDigest(profile),
          program,
          args,
        });
        return;
      }
      await terminateHelper();
      if (!(await helperStopped())) {
        throw new Error("the Tailscale helper did not stop in time");
      }
      await helperProcess.start(program, args);
    },

    /**
     * Brings the helper in line with agent access while Tailscale access is
     * on (spec §6). With agent access off nothing can reach Sval's listener,
     * so the login item goes and the helper stops, and the node leaves the
     * tailnet until agent access is on again; the pairing, its rules and the
     * node's sign-in stay. With it on, the login item is written again when
     * it is missing or names another copy's helper, such as the one a Sval
     * since moved or reinstalled wrote, and the helper starts.
     *
     * @param {boolean} accessOn Whether agent access is on.
     */
    async follow(accessOn) {
      if (!(await inStore(store => store.unattendedAgent()))) {
        return;
      }
      const entry = { id: await profileDigest(profile), program, args };
      if (!accessOn) {
        await loginItem.remove(entry.id);
        if (helperProcess) {
          await terminateHelper();
        }
        // An old status would say the node is still on the tailnet.
        if (await helperStopped()) {
          await IOUtils.remove(statusPath, { ignoreAbsent: true });
          await IOUtils.remove(pidPath, { ignoreAbsent: true });
        }
        return;
      }
      if (!(await loginItem.current(entry))) {
        await loginItem.install(entry);
      }
      if (helperProcess && helperGone()) {
        await helperProcess.start(program, args);
      }
    },

    /**
     * Stops the helper, so the node leaves the tailnet, and erases every
     * Tailscale setting: unpairing removes the pairing with its rules,
     * allowed list and the apps that connected, and ends its sessions, and
     * the helper's files and the node's sign-in are deleted. Turning on
     * again starts from the defaults and a new sign-in.
     *
     * @param {object} [options]
     * @param {boolean} [options.deleteWorkspaces] As `SvalAgents.unpair`.
     */
    async turnOff({ deleteWorkspaces = false } = {}) {
      const agentId = await inStore(
        store => store.unattendedAgent()?.agentId ?? null
      );
      await takeDown(agentId, { deleteWorkspaces }, true);
    },

    /**
     * The rules and allowed list Tailscale access holds, or null while it
     * is off.
     *
     * @returns {Promise<{rules: object, allowed: object[]}|null>}
     */
    async settings() {
      const held = await inStore(store => store.unattendedSettings());
      return held
        ? {
            rules: rulesFromPolicy(held.policy, held.isolated),
            allowed: held.allowed,
          }
        : null;
    },

    /** @returns {Promise<boolean>} Whether Tailscale access is paired. */
    async isOn() {
      return (await inStore(store => store.unattendedAgent())) !== null;
    },

    /**
     * What the helper last reported, `off` when it has reported nothing.
     *
     * @returns {Promise<{state: string, authURL?: string, dnsName?: string,
     *   peers: object[]}>}
     */
    async status() {
      const status = await readReplaced(() => readJSONOrNull(statusPath));
      if (!status) {
        return { state: "off", peers: [] };
      }
      return { ...status, peers: status.peers ?? [] };
    },

    /**
     * Whether the node has signed in to Tailscale since access was last
     * turned off: its state holds a login profile, which turning off
     * erases.
     *
     * @returns {Promise<boolean>}
     */
    hasSignedIn() {
      return nodeSignedIn();
    },

    /**
     * Replaces the rules and the allowed list in one write to the store,
     * which every session reads on each decision, then writes `config.json`
     * from them for the helper, which reads it again when it changes.
     *
     * @param {object} settings
     * @param {object} settings.rules As `turnOn` takes them.
     * @param {object[]} settings.allowed As `turnOn` takes it.
     * @throws {ConfigNotWrittenError} When the store holds the change and
     *   the helper's config does not.
     */
    async setSettings({ rules, allowed }) {
      const policy = policyFromRules(rules);
      const entries = configEntries(allowed);
      const changed = await inStore(store => {
        const pairing = store.unattendedAgent();
        return pairing
          ? store.setUnattendedSettings(pairing.agentId, {
              isolated: rules.isolated,
              policy,
              allowed: entries,
            })
          : false;
      });
      if (!changed) {
        throw new Error("Tailscale access is off");
      }
      try {
        await writeConfig(entries);
      } catch (err) {
        throw new ConfigNotWrittenError(err);
      }
    },
  };
}

/**
 * The sign-in window: a page's popup, as a site's `window.open` with the
 * `popup` feature makes one (`CHROME_MINIMAL_POPUP`,
 * `nsWindowWatcher::CalculateChromeFlagsForContent`), with a location bar
 * and no toolbar, so `SvalPagePopup` shows the page's address.
 */
const SIGN_IN_FEATURES =
  "titlebar,close,resizable,minimizable,location,status,scrollbars,centerscreen,width=520,height=720";

/**
 * The sign-in windows Settings opened, which agent access reads as the
 * user's (`isSignInWindow`). Only `openSignInWindow` adds to it, from
 * chrome code, so no page or extension can make a window count as one.
 *
 * @type {WeakSet<Window>}
 */
const signInWindows = new WeakSet();

/**
 * Opens Tailscale's sign-in link in a page's popup window over `opener`,
 * marked as the user's before it starts loading. No page opened it, so it
 * starts on no Workspace and files no tab (`SvalPanel._startLoose`):
 * nothing of the sign-in is kept in a Workspace, or synced.
 *
 * @param {string} url An https sign-in link the helper reported.
 * @param {Window} opener The Settings window.
 * @returns {Window}
 */
export function openSignInWindow(url, opener) {
  const args = Cc["@mozilla.org/supports-string;1"].createInstance(
    Ci.nsISupportsString
  );
  args.data = url;
  const win = lazy.BrowserWindowTracker.openWindow({
    openerWindow: opener,
    all: false,
    features: SIGN_IN_FEATURES,
    args,
  });
  signInWindows.add(win);
  return win;
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win` is a sign-in window `openSignInWindow`
 *   opened.
 */
export function isSignInWindow(win) {
  return signInWindows.has(win);
}

let instance = null;

/** @returns {object} This profile's Tailscale access, made on first use. */
function tailnet() {
  instance ??= createTailnet({
    profile: profileSpelling(),
    withStore: use => lazy.SvalAgents.withStore(use),
    unpair: unpairAgent,
    loginItem: lazy.SvalLoginItem,
    program: helperPath(),
    hostName: Services.dns.myHostName,
    helperProcess:
      AppConstants.platform == "win"
        ? { start: startProcess, open: openProcess }
        : null,
  });
  return instance;
}

/** Each run of `follow`, one at a time, so each acts on the last switch. */
const following = new SvalSerialQueue("following agent access");

/** Whether `SvalTailnet.start` has run. */
let started = false;

/**
 * Brings Tailscale access in line with agent access as it stands
 * (`createTailnet`'s `follow`). A failure is logged, and the next change of
 * agent access, or the next launch, tries again.
 */
function followAccess() {
  following.post(() =>
    tailnet().follow?.(Services.prefs.getBoolPref(lazy.SvalAgents.PREF, false))
  );
}

const accessObserver = {
  QueryInterface: ChromeUtils.generateQI(["nsIObserver"]),
  observe: () => followAccess(),
};

/** Tailscale access for this profile, as `createTailnet` describes it. */
export const SvalTailnet = {
  /**
   * Follows agent access from now on, starting with the state it is in, so
   * a launch writes again a login item another copy of Sval left. Called
   * once agent access has started (`SvalAgents.start`); later calls do
   * nothing.
   */
  start() {
    if (started) {
      return;
    }
    started = true;
    Services.prefs.addObserver(lazy.SvalAgents.PREF, accessObserver);
    followAccess();
  },

  turnOn: options => tailnet().turnOn(options),
  turnOff: options => tailnet().turnOff(options),
  isOn: () => tailnet().isOn(),
  status: () => tailnet().status(),
  hasSignedIn: () => tailnet().hasSignedIn(),
  setSettings: settings => tailnet().setSettings(settings),
  signInWithKey: authKeyFile => tailnet().signInWithKey(authKeyFile),
  settings: () => tailnet().settings(),

  /**
   * Puts `stand` in place of this profile's Tailscale access, so a test of
   * Settings starts no helper and installs no login item.
   *
   * @param {object|null} stand An object with `createTailnet`'s methods, or
   *   null for the real one.
   */
  setForTests(stand) {
    instance = stand;
  },
};
