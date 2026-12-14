/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The only code in Sval that performs file I/O.
 *
 * `sval-core` cannot: WASM has no filesystem, and Firefox's only privileged
 * storage API (`IOUtils`, `dom/chrome-webidl/IOUtils.webidl`) is
 * Promise-based throughout, which JS cannot block on. So the boundary is
 * inverted as `docs/host-contract.md` §1 requires: this worker lists and
 * reads, hands the engine a snapshot of plain bytes, and writes back the
 * single file the engine names.
 *
 * It also supplies every value the engine refuses to invent, such as node ids
 * and timestamps, because `wasm32-unknown-unknown` has neither a clock nor an
 * entropy source of its own (host contract §3).
 */

import initWasm, {
  SvalDocument,
  init as installPanicHook,
  syncPrefix,
  devicePath,
  isDeviceFile,
  sealedWith,
  generatePairingCode,
  sealPairing,
  openPairing,
  pairingExpiresAt,
  markupPageId,
  favoriteId,
  settingId,
  visitId,
  isTopDirName,
  topDirName,
} from "chrome://browser/content/sval/sval_core.mjs";
// Read through the namespace, because a named import the module lacks fails
// the whole worker at link time. An engine that predates `engineVersion`, as a
// bisect builds, then loads and reports "unknown".
import * as engineModule from "chrome://browser/content/sval/sval_core.mjs";
import { applyOp } from "chrome://browser/content/sval/SvalDocumentOps.mjs";
import {
  SvalError,
  causeNamed,
  describe,
  loadEngine,
  serve,
} from "chrome://browser/content/sval/SvalWorkerHost.mjs";

// What a workspace nobody has touched is, as the panel and the tab observer
// judge it. Loaded into this worker's own global, the only one it has.
const { childrenByParent, isUntouchedWorkspace, workspaceIds } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTree.sys.mjs",
    { global: "current" }
  );

/**
 * A console at `level`, with the main thread's `SvalLog.errorName`: an
 * error's name, or "Error" for a rejection that has none.
 *
 * @param {string} level A `ConsoleLogLevel` name.
 * @returns {ConsoleInstance}
 */
function logAt(level) {
  const log = console.createInstance({ prefix: "sval", maxLogLevel: level });
  log.errorName = err => {
    const kind = err?.name;
    return typeof kind === "string" && kind ? kind : "Error";
  };
  return log;
}

/**
 * This worker's own console, with Sval's prefix and a level handed in rather
 * than read.
 *
 * `maxLogLevelPref` does not work in a worker: given one off the main thread,
 * `ConsoleInstance` sets the level from `maxLogLevel` alone and logs
 * "Console.maxLogLevelPref is not supported within workers!" as an error
 * (`dom/console/ConsoleInstance.cpp`). `SvalEngine` reads
 * `browser.sval.loglevel` on the main thread and sends it in through
 * {@link SvalSyncWorker#setLogLevel} before the first call it makes.
 *
 * Reassigned, because a `ConsoleInstance`'s level is fixed at construction.
 */
let SvalLog = logAt("Warn");

/**
 * `syncPrefix` and every path in a `SyncOutcome` are engine-relative and
 * always `/`-separated: they name positions in `sval-core`'s own
 * `sval/ws/<hashed>/<device>.json` layout. The
 * engine matches its own device's file against these strings byte for byte,
 * so they must be passed back to it unchanged; only this function knows about
 * the storage root.
 *
 * @param {string} root Absolute path of the user's storage folder.
 * @param {string} relative An engine-relative, `/`-separated path.
 * @returns {string} The absolute path `relative` names under `root`.
 */
function toAbsolute(root, relative) {
  return PathUtils.join(root, ...relative.split("/"));
}

/**
 * This device's own file in a document's directory, by the engine's answer:
 * `devicePath` is engine-relative and `/`-separated like `syncPrefix`
 * ({@link toAbsolute}), so its last segment is the file's name, and the
 * extension every file shares is that name's.
 *
 * @param {Uint8Array} keyBytes
 * @param {string} workspace
 * @param {Uint8Array} deviceId
 * @returns {{mine: string, suffix: string}}
 */
function ownFile(keyBytes, workspace, deviceId) {
  const relative = devicePath(keyBytes, workspace, deviceId);
  const mine = relative.slice(relative.lastIndexOf("/") + 1);
  return { mine, suffix: mine.slice(mine.lastIndexOf(".")) };
}

/**
 * The engine code the loaded engine was built from (host contract §11).
 *
 * @returns {string} The git tree id of `engine/`, that id with `-dirty` for a
 *   build with uncommitted changes, or "unknown".
 */
function engineVersion() {
  return typeof engineModule.engineVersion === "function"
    ? engineModule.engineVersion()
    : "unknown";
}

/**
 * The bytes of the copies the shared-folder helper left on this machine.
 * They are local files written a moment ago, so one that does not read is a
 * failure, never a file to leave out: an own file left out reads to the
 * engine as a first run.
 *
 * @param {string[]} files Absolute paths.
 * @returns {Promise<Uint8Array[]>}
 */
async function readCopies(files) {
  const bytes = [];
  for (const file of files) {
    try {
      bytes.push(await IOUtils.read(file));
    } catch (err) {
      throw new SvalError(
        `sval: a copy of the shared folder did not read: ${describe(err)}`,
        causeNamed(err)
      );
    }
  }
  return bytes;
}

/**
 * A snapshot merged into a fresh document, as JSON. Writes nothing.
 *
 * A fresh document has no watermarks, so every node in every file survives
 * the merge, and the answer is the union of what is there, whatever this
 * device would have kept.
 *
 * @param {object} options
 * @param {string[]} options.paths Engine-relative paths.
 * @param {Uint8Array[]} options.files The bytes behind each path.
 * @param {string} options.workspace The document name.
 * @param {Uint8Array} options.keyBytes The 32-byte document key.
 * @param {Uint8Array} options.deviceId This device's 16 bytes.
 * @param {number} options.now Milliseconds since the epoch.
 * @param {boolean} [options.shared] Whether the files are the shared
 *   folder's, as the engine's `sync` takes it.
 * @returns {string}
 */
function mergeScratch({
  paths,
  files,
  workspace,
  keyBytes,
  deviceId,
  now,
  shared = false,
}) {
  const scratch = new SvalDocument();
  try {
    const outcome = scratch.sync(
      keyBytes,
      deviceId,
      workspace,
      paths,
      files,
      now,
      undefined,
      shared
    );
    // Freed unread: `sync` is the only way to fold a snapshot into a
    // document, and writing what it decided is what this must not do.
    outcome.free();
    return scratch.toJson();
  } catch (err) {
    throw new SvalError(
      `sval: cannot read what is published: ${describe(err)}`,
      err
    );
  } finally {
    scratch.free();
  }
}

/**
 * What a second copy of this device's own file is named: the file's name and
 * this. It ends past the suffix every device file shares, so no pass lists it.
 */
const SECOND_COPY = ".bak";

/**
 * What a backup of this device's own file of the tree is named: the file's
 * name, this, and the time it was taken, in milliseconds. It ends past the
 * suffix every device file shares, so no pass lists it.
 */
const BACKUP = ".backup-";

/** How long after a backup the next save takes another. */
const BACKUP_EVERY_MS = 24 * 60 * 60 * 1000;

/** How many backups a profile keeps: the newest ones. */
const BACKUPS_KEPT = 7;

/**
 * How old a backup gets before it is deleted. A backup holds tabs the user
 * has since closed, and this bounds how long.
 */
const BACKUP_KEPT_MS = 7 * BACKUP_EVERY_MS;

/**
 * What a damaged own file is renamed with, before the time it was set aside.
 */
const SET_ASIDE = ".damaged-";

/**
 * What the backup of the own file as a session first read it is named: the
 * file's name, this, and the time. A profile keeps the one of its last
 * start.
 */
const SESSION_BACKUP = ".session-";

/**
 * What a backup taken before a large delete is named: the file's name, this,
 * and the time. A profile keeps the newest `DELETE_BACKUPS_KEPT`, apart from
 * the daily ones, so a day of deletes never pushes out a week of days.
 */
const DELETE_BACKUP = ".delete-";

/** How many backups taken before a delete a profile keeps. */
const DELETE_BACKUPS_KEPT = 3;

/**
 * The backups of the own file at `path`, newest first, or with `mark` its
 * session's backup or the damaged files set aside from it.
 *
 * @param {string} path The own file's absolute path.
 * @param {string} [mark] `BACKUP`, `SESSION_BACKUP`, `DELETE_BACKUP` or
 *   `SET_ASIDE`.
 * @returns {Promise<Array<{at: number, path: string}>>}
 */
async function backupsOf(path, mark = BACKUP) {
  const prefix = `${PathUtils.filename(path)}${mark}`;
  const children = await IOUtils.getChildren(PathUtils.parent(path), {
    ignoreAbsent: true,
  });
  return children
    .map(child => {
      const filename = PathUtils.filename(child);
      const at = filename.startsWith(prefix)
        ? filename.slice(prefix.length)
        : "";
      return /^[0-9]+$/.test(at) ? { at: Number(at), path: child } : null;
    })
    .filter(Boolean)
    .sort((a, b) => b.at - a.at);
}

/**
 * The damaged files set aside from this device's file of every document in
 * the profile. Each document's directory is beside the tree's, and this
 * device's file has one name in all of them.
 *
 * @param {string} path The tree's own file's absolute path.
 * @returns {Promise<Array<{at: number, path: string}>>}
 */
async function setAsides(path) {
  const dirs = await IOUtils.getChildren(
    PathUtils.parent(PathUtils.parent(path)),
    { ignoreAbsent: true }
  );
  const found = [];
  for (const dir of dirs) {
    // The operating system may keep a file of its own among them.
    if ((await IOUtils.stat(dir)).type === "directory") {
      found.push(
        ...(await backupsOf(
          PathUtils.join(dir, PathUtils.filename(path)),
          SET_ASIDE
        ))
      );
    }
  }
  return found;
}

/**
 * How many workspaces and tabs `doc` holds.
 *
 * @param {SvalDocument} doc
 * @returns {{workspaces: number, tabs: number}}
 */
function holdingsOf(doc) {
  const kinds = Object.values(JSON.parse(doc.toJson()).nodes).map(
    node => node.kind
  );
  return {
    workspaces: kinds.filter(kind => kind === "workspace").length,
    tabs: kinds.filter(kind => kind === "tab").length,
  };
}

/**
 * @param {string} url An address.
 * @returns {string} the address without its fragment: a tab partway down a
 *   page is on the page history names without one.
 */
function pageOf(url) {
  const hash = url.indexOf("#");
  return hash < 0 ? url : url.slice(0, hash);
}

/**
 * Every string `value` holds, at any depth, each as {@link pageOf} gives
 * it: a document's addresses are among them, wherever a build keeps them.
 *
 * @param {*} value Parsed JSON.
 * @param {Set<string>} [into]
 * @returns {Set<string>}
 */
function stringsIn(value, into = new Set()) {
  if (typeof value === "string") {
    into.add(pageOf(value));
  } else if (value && typeof value === "object") {
    for (const inner of Object.values(value)) {
      stringsIn(inner, into);
    }
  }
  return into;
}

/**
 * Whether `report` says this device's own file is there and holds nothing
 * the engine can read. A file a newer build wrote is intact and that build's
 * to read, so it is left out.
 *
 * @param {object} report A pass's report.
 * @returns {boolean}
 */
function ownFileDamaged(report) {
  return !!report.refusedWrite && !report.schemaTooNew?.some(file => file.own);
}

/**
 * Whether `bytes` open as this device's own file of `workspace`. Asked of a
 * fresh document, so the answer changes nothing the worker holds.
 *
 * @param {object} options
 * @param {Uint8Array} options.bytes What the file would hold.
 * @param {string} options.relative The own file's engine-relative path.
 * @param {string} options.workspace The document name.
 * @param {Uint8Array} options.keyBytes The 32-byte document key.
 * @param {Uint8Array} options.deviceId This device's 16 bytes.
 * @param {number} options.now Milliseconds since the epoch.
 * @returns {boolean}
 */
function opensAsOwnFile({
  bytes,
  relative,
  workspace,
  keyBytes,
  deviceId,
  now,
}) {
  const scratch = new SvalDocument();
  try {
    const outcome = scratch.sync(
      keyBytes,
      deviceId,
      workspace,
      [relative],
      [bytes],
      now
    );
    try {
      const report = JSON.parse(outcome.reportJson);
      return !report.refusedWrite && report.merged > 0;
    } finally {
      outcome.free();
    }
  } catch {
    return false;
  } finally {
    scratch.free();
  }
}

/**
 * Writes the second copy of this device's own file. It is the same bytes the
 * own file takes in the same pass, so it holds nothing the own file has
 * dropped. A copy that cannot be written costs the pass nothing.
 *
 * @param {string} path The copy's absolute path.
 * @param {Uint8Array} bytes What the own file holds.
 * @returns {Promise<boolean>} whether the copy holds `bytes`.
 */
async function writeSecondCopy(path, bytes) {
  try {
    await IOUtils.write(path, bytes, { tmpPath: `${path}.tmp` });
    return true;
  } catch (err) {
    SvalLog.warn(
      `could not write the second copy of this device's file: ${SvalLog.errorName(err)}`
    );
    return false;
  }
}

/**
 * Removes a second copy that is behind the own file it copies: it may hold
 * what the user has since deleted.
 *
 * @param {string} path The copy's absolute path.
 */
async function removeSecondCopy(path) {
  try {
    await IOUtils.remove(path, { ignoreAbsent: true });
  } catch (err) {
    SvalLog.warn(
      `could not remove the second copy of this device's file: ${SvalLog.errorName(err)}`
    );
  }
}

/**
 * @param {Uint8Array} a
 * @param {Uint8Array} b
 * @returns {boolean} whether the two hold the same bytes.
 */
function sameBytes(a, b) {
  return a.length === b.length && a.every((byte, at) => byte === b[at]);
}

/**
 * Holds the wasm module, the one document it owns, and the only filesystem
 * access in Sval.
 */
class SvalSyncWorker {
  /** The one document this worker holds. Rebuilt from disk by the first sync. */
  #doc = null;

  /**
   * The workspaces of the tree that were untouched (`isUntouchedWorkspace`)
   * when last looked at. See `#touchTouchedWorkspaces`.
   */
  #untouched = new Set();

  /**
   * Documents other than the tree, by name (settings-sync spec §4.1). Each is
   * synced under its own name, so it lands in its own directory, and none is
   * touched by the tree-only calls: `loadTree` and `tree`.
   */
  #extra = new Map();

  /**
   * The bytes of each shared-folder file the last merge of each document
   * read, by document name and then path, with their SHA-256. The browser
   * names a file this worker holds, and the helper then sends no copy of it.
   */
  #sharedCopies = new Map();

  /**
   * The absolute path of each own file in the profile that a pass of this
   * session has read or written. A file on this list that stops opening is
   * behind the document in memory, which writes it again. One that is not is
   * all this device has of the document.
   */
  #opened = new Set();

  /**
   * When the newest backup of each own file was taken, by the file's absolute
   * path, so a save lists the directory once a session.
   */
  #backedUpAt = new Map();

  /**
   * The own files whose backups were deleted and which could not be saved
   * again then ({@link #saveAfterForgetting}): the file on disk may hold
   * what the user asked Sval to forget, so nothing copies it, and the save
   * that replaces it takes no backup of it.
   */
  #forgotten = new Set();

  /**
   * Extra documents registered and then removed. A pass for one is refused:
   * left to `#docFor`, its name would be taken for the tree's.
   */
  #retired = new Set();

  /**
   * The extra document `documentName` names, which must be registered.
   * `mutate` and `settings` use this, so a setting sent before `addDocument`,
   * or to a misspelt name, is refused instead of landing in the tree.
   *
   * @param {string} documentName A document name.
   * @returns {SvalDocument}
   */
  #registered(documentName) {
    const doc = this.#extra.get(documentName);
    if (!doc) {
      throw new SvalError(
        `sval: document "${documentName}" is not registered`,
        {
          code: "not_registered",
        }
      );
    }
    return doc;
  }

  /**
   * The document `documentName` names: a registered extra document, or the
   * tree. `sync` and `mergeSnapshot` use this because they cannot tell an
   * unregistered extra document from a tree name.
   *
   * @param {string|undefined} documentName A document name, or undefined for
   *   the tree.
   * @returns {SvalDocument}
   */
  #docFor(documentName) {
    if (this.#retired.has(documentName)) {
      throw new SvalError(`sval: a removed document cannot be synced`);
    }
    return (
      (documentName !== undefined && this.#extra.get(documentName)) || this.#doc
    );
  }

  /** Resolves once the wasm module is instantiated; awaited by every call. */
  #ready = null;

  /**
   * The tail of the sync queue: every pass waits for the one before it.
   *
   * A pass is a read-modify-write spread across many `await` points: list,
   * read every file, merge into `#doc`, write one file back. Two interleaved
   * passes would merge into the same document from two snapshots and both
   * write it, so the later write could publish a state no single snapshot
   * held. They would also share the one temp path `IOUtils.write` renames
   * from.
   */
  #queue = Promise.resolve();

  constructor() {
    this.#connectToPromiseWorker();
  }

  async #ensureReady() {
    if (!this.#ready) {
      this.#ready = (async () => {
        await loadEngine(initWasm);
        // Makes a panic in sval-core print its file, line and message instead
        // of surfacing only as `RuntimeError: unreachable executed`. It does
        // not make one recoverable: a trap leaves this module instance and
        // the document it holds unusable (host contract §8).
        installPanicHook();
        this.#doc = new SvalDocument();
        // Once per load: which engine code every later line came from. A
        // tree id names code and nothing browsed (CONTRIBUTING.md rule 10).
        SvalLog.info(`engine ${engineVersion()}`);
      })().catch(err => {
        // Cleared so a later call retries instead of replaying one stored
        // rejection for the lifetime of the worker.
        this.#ready = null;
        throw new SvalError(
          `sval: the engine failed to load: ${describe(err)}`,
          err
        );
      });
    }
    await this.#ready;
    return this.#doc;
  }

  /**
   * Registers an extra document. Idempotent: a second call keeps the document
   * already held, because `SvalPanel._start` runs again after a key adoption.
   *
   * @param {string} documentName The document name.
   */
  async addDocument(documentName) {
    return this.#enqueue(() => {
      this.#retired.delete(documentName);
      if (!this.#extra.has(documentName)) {
        this.#extra.set(documentName, new SvalDocument());
      }
    });
  }

  /**
   * Forgets an extra document: what this worker holds of it is let go, and
   * its files stay where they are. A week of history nobody is writing to is
   * held only while a pass merges it (history-sync spec §4.1).
   *
   * @param {string} documentName The document name.
   */
  async removeDocument(documentName) {
    return this.#enqueue(() => {
      this.#sharedCopies.delete(documentName);
      if (this.#extra.delete(documentName)) {
        this.#retired.add(documentName);
      }
    });
  }

  /**
   * Every setting in document `documentName`, as `{ key: value | null }`.
   *
   * @param {string} documentName The document name.
   * @returns {Promise<object>}
   */
  async settings(documentName) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.settings());
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * One sync pass, queued behind any pass already in flight.
   *
   * @param {object} options
   * @param {string} options.root Absolute path of the user's storage folder.
   * @param {string} options.workspace The workspace id to sync.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} [options.now] Milliseconds since the epoch.
   * @param {boolean} [options.ownOnly] Merge only this device's own file,
   *   as a document being loaded does.
   * @param {number} [options.archiveRetention] For the Archive alone: drop
   *   the entries closed at least this many milliseconds before `now`
   *   (host contract §10, "The Archive").
   * @param {number} [options.clampFrom] When this device's first time
   *   reading arrived, on this document's first pass since: the engine pulls
   *   back the stamps taken before it.
   * @returns {Promise<object>} the engine's report, plus `wrote` and
   *   `unreadable`.
   */
  async sync(options) {
    return this.#enqueue(() => this.#syncOnce(options));
  }

  /**
   * Where a document's files live, so the browser can hand the helper a
   * directory without handing it the key (local-copy spec §3).
   *
   * @param {object} options
   * @param {string} options.workspace The document name.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @returns {Promise<object>} `{ prefix, mine, suffix, top }`: the
   *   engine-relative directory, this device's file name, the extension every
   *   file shares, and the top-level directory a published folder holds.
   */
  async layout({ workspace, keyBytes, deviceId }) {
    await this.#ensureReady();
    try {
      const prefix = syncPrefix(keyBytes, workspace);
      return {
        prefix,
        ...ownFile(keyBytes, workspace, deviceId),
        top: prefix.split("/")[0],
      };
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * Whether a directory of the shared folder's `sval/ws/` is another sync
   * key's, from copies of its files the helper left on this machine. One file
   * that opens with `keyBytes` makes it this key's, since its name is this
   * key's hash of a document name. A file that says nothing about the key
   * counts for neither.
   *
   * @param {object} options
   * @param {Uint8Array} options.keyBytes This device's sync key.
   * @param {string} options.dir The directory, engine-relative.
   * @param {object[]} options.entries `{ name, file }` each, as `readDirs`
   *   answers.
   * @returns {Promise<boolean>} whether a file there will not open with the
   *   key and none will.
   */
  async isOtherKeysDir({ keyBytes, dir, entries }) {
    await this.#ensureReady();
    let other = false;
    for (const entry of entries) {
      const [bytes] = await readCopies([entry.file]);
      const sealed = sealedWith(keyBytes, dir, `${dir}/${entry.name}`, bytes);
      if (sealed === true) {
        return false;
      }
      other ||= sealed === false;
    }
    return other;
  }

  /**
   * Merges a snapshot of the shared folder that the browser read through the
   * helper, and says what this device's file there should become, without
   * writing it.
   *
   * @param {object} options
   * @param {string[]} options.paths Engine-relative paths.
   * @param {Array<string|null>} options.files Where the helper left a copy
   *   of each path's bytes, on this machine, or null for bytes this worker
   *   holds from the document's last merge.
   * @param {string[]} options.sha256s Each path's bytes' SHA-256, in hex.
   * @param {object[]} options.unreadable Files the helper could not read, as
   *   `{ path, own, reason }`.
   * @param {string} options.workspace The document name.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} [options.now] Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<object>} the engine's report, plus `unreadable` and
   *   `write`: `{ path, bytes }` for the browser to publish, or null.
   */
  async mergeSnapshot({
    paths,
    files,
    sha256s,
    unreadable,
    workspace,
    keyBytes,
    deviceId,
    now,
    archiveRetention,
  }) {
    return this.#enqueue(async () => {
      const held = this.#sharedCopies.get(workspace);
      const copied = await readCopies(files.filter(file => file !== null));
      const read = files.map((file, index) => {
        if (file !== null) {
          return copied.shift();
        }
        // The helper sent no copy because the browser said this worker holds
        // these bytes, by their SHA-256, from the last merge of the document.
        const kept = held?.get(paths[index]);
        if (kept?.sha256 !== sha256s[index]) {
          throw new SvalError(
            "sval: a file the helper did not copy is not held"
          );
        }
        return kept.bytes;
      });
      let write = null;
      const report = await this.#merge({
        snapshot: { paths, files: read, unreadable },
        workspace,
        keyBytes,
        deviceId,
        now,
        archiveRetention,
        shared: true,
        write: async (path, bytes) => {
          write = { path, bytes };
        },
      });
      delete report.wrote;
      this.#sharedCopies.set(
        workspace,
        new Map(
          paths.map((path, index) => [
            path,
            { sha256: sha256s[index], bytes: read[index] },
          ])
        )
      );
      return { ...report, write };
    });
  }

  /**
   * `publishedTree` for a snapshot the browser read through the helper.
   * Writes nothing, and touches only a scratch document.
   *
   * @param {object} options
   * @param {string[]} options.paths Engine-relative paths.
   * @param {string[]} options.files Where the helper left a copy of each
   *   path's bytes, on this machine.
   * @param {string} options.workspace The document name.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} [options.now] Milliseconds since the epoch.
   * @returns {Promise<string>} the merged document, as JSON.
   */
  async treeOfSnapshot({
    paths,
    files,
    workspace,
    keyBytes,
    deviceId,
    now = Date.now(),
  }) {
    await this.#ensureReady();
    return mergeScratch({
      paths,
      files: await readCopies(files),
      workspace,
      keyBytes,
      deviceId,
      now,
      shared: true,
    });
  }

  /**
   * Runs `work` after everything already queued, whatever that settled as.
   *
   * Everything that touches `#doc` goes through here: a
   * document replaced between a pass's merge and its write would be published
   * from a state no snapshot ever held, which is the same hazard two
   * interleaved passes present. Reads and mutations are queued too, so the
   * document each call sees is the one every call posted before it left: a
   * mutation that overtook a queued `loadTree` would land in the document it
   * replaces.
   *
   * So a call joins the queue the moment its message arrives, and waits for
   * the engine inside it: `PromiseWorker` dispatches each message as it
   * comes, and a call that awaited the load first would join behind calls
   * posted after it.
   *
   * @param {Function} work The call to serialise.
   * @returns {Promise<*>} whatever `work` resolves to.
   */
  #enqueue(work) {
    const run = async () => {
      await this.#ensureReady();
      return work();
    };
    // The same continuation on both settlements: a failed item must neither
    // reject the next one nor break the queue.
    const item = this.#queue.then(run, run);
    this.#queue = item.catch(() => {});
    return item;
  }

  /** Loads the engine ahead of the first call that needs it. */
  async warm() {
    await this.#ensureReady();
  }

  /**
   * Rebuilds {@link SvalLog} at `level`, which the parent read from the pref.
   *
   * Invalid values are ignored: `maxLogLevel` is a WebIDL enum, so a pref
   * holding something that is not a level name would reject whichever call
   * carried it, and a bad log level must not fail a sync pass.
   *
   * @param {string} level A `ConsoleLogLevel` name.
   */
  setLogLevel(level) {
    try {
      SvalLog = logAt(level);
    } catch (err) {
      SvalLog.warn(`ignoring an unusable log level: ${SvalLog.errorName(err)}`);
    }
  }

  /**
   * Removes each workspace among `ids` that is still untouched, and what is
   * in it, in one queued step, so nothing posted after it can land in
   * between. See `SvalEngine.leaveUntouched`.
   *
   * A workspace `landing` names keeps its tabs: they move to the end of the
   * workspace it names, the one the window showing it lands on. That
   * workspace is in the folder the join read, so `snapshot` is merged first,
   * with nothing written: the next pass under the joined key publishes.
   *
   * @param {object} options
   * @param {string[]} options.ids What a join's candidate left out.
   * @param {object} [options.landing] Workspace id to the workspace id its
   *   tabs move to.
   * @param {object} [options.snapshot] `{ paths, files, unreadable }`, the
   *   joined folder as the helper read it, with `workspace`, `keyBytes`,
   *   `deviceId` and `now` as {@link mergeSnapshot} takes them.
   * @returns {Promise<object|null>} the merge's report, or null without one.
   */
  async leaveUntouched({ ids, landing = {}, snapshot = null }) {
    return this.#enqueue(async () => {
      let report = null;
      if (snapshot) {
        const { paths, files, unreadable, ...identity } = snapshot;
        report = await this.#merge({
          ...identity,
          snapshot: { paths, files: await readCopies(files), unreadable },
          shared: true,
          write: async () => {},
        });
      }
      const nodes = JSON.parse(this.#doc.toJson()).nodes ?? {};
      const byParent = childrenByParent(nodes);
      for (const id of ids) {
        if (!isUntouchedWorkspace(nodes, id, byParent)) {
          continue;
        }
        const to = snapshot ? landing[id] : null;
        const children = byParent.get(id) ?? [];
        if (to && nodes[to]) {
          let last = (byParent.get(to) ?? []).at(-1) ?? null;
          for (const child of children) {
            applyOp(
              this.#doc,
              {
                kind: "moveNode",
                id: child,
                newParent: to,
                before: last ?? undefined,
                deviceId: snapshot.deviceId,
              },
              { id: child, now: snapshot.now }
            );
            last = child;
          }
        } else {
          for (const child of children) {
            this.#doc.remove(child);
          }
        }
        this.#doc.remove(id);
      }
      return report;
    });
  }

  /**
   * Replaces this worker's document with the one `json` describes.
   *
   * `json` is what `tree` produced: the engine's own serialisation, parsed by
   * the engine's own deserialiser, so the round trip carries `written_at`,
   * `written_by`, `seen` and every unrecognised-field bucket with it.
   *
   * @param {string} json A full document, as `tree` returns it.
   */
  async loadTree(json) {
    return this.#enqueue(() => {
      try {
        this.#doc = SvalDocument.loadJson(json);
      } catch (err) {
        throw new SvalError(
          `sval: could not load the document: ${describe(err)}`,
          err
        );
      }
    });
  }

  /**
   * Everything under `keyBytes`'s prefix that the engine can be handed: the
   * engine-relative paths and the bytes behind them.
   *
   * @param {object} options
   * @param {string} options.root Absolute path of the user's storage folder.
   * @param {string} options.workspace The workspace id.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {boolean} [options.ownOnly] Collect only this device's own file.
   * @returns {Promise<object>} `{ paths, files, unreadable, hasMine }`.
   */
  async #collect({ root, workspace, keyBytes, deviceId, ownOnly = false }) {
    let prefix;
    try {
      prefix = syncPrefix(keyBytes, workspace);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
    const dir = toAbsolute(root, prefix);
    let mine;
    let suffix;
    try {
      ({ mine, suffix } = ownFile(keyBytes, workspace, deviceId));
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }

    // `ignoreAbsent`: the directory not existing yet is the ordinary
    // first-run case, and a separate `exists` check leaves a window in which
    // it can appear or vanish between the two calls.
    let children;
    try {
      children = await IOUtils.getChildren(dir, { ignoreAbsent: true });
    } catch (err) {
      throw new SvalError(
        `sval: cannot list ${dir}: ${describe(err)}`,
        causeNamed(err)
      );
    }

    // Only files sharing the engine's own extension are candidates. A leftover
    // `.tmp` from a write interrupted by a crash is not a peer's state, and
    // handed to the engine it would be a decryption error on every later sync.
    const paths = [];
    const files = [];
    const unreadable = [];
    let hasMine = false;
    for (const child of children) {
      const filename = PathUtils.filename(child);
      if (!filename.endsWith(suffix)) {
        continue;
      }
      if (filename === mine) {
        hasMine = true;
      } else if (ownOnly) {
        continue;
      }
      let bytes;
      try {
        bytes = await IOUtils.read(child);
      } catch (err) {
        if (filename === mine) {
          // A file absent from the snapshot reads as `NotFound` to the engine
          // (`PreloadedStore::read` is a map lookup), and `NotFound` on this
          // device's own file is the one case `sync` treats as "first run,
          // nothing of mine to merge": it then merges the peers and overwrites
          // this path. So an own file that exists but cannot be read must
          // never be turned into an absence. The pass stops here, before the
          // engine is called, and the file on disk is left untouched.
          //
          // That is ordinary in the cloud folders this is designed for: an
          // iCloud placeholder not yet materialised, a Dropbox lock, a volume
          // not yet mounted. Everything this device wrote that no peer has
          // merged exists only in that file.
          throw new SvalError(
            `sval: cannot read this device's own file ${filename}, so nothing ` +
              `was published or overwritten: ${describe(err)}`,
            { ...causeNamed(err), reason: "own_file_unreadable" }
          );
        }
        // One unreadable peer must not stop the others converging, so it is
        // dropped from the snapshot and reported. Both its path and its bytes
        // are dropped: a path paired with empty bytes would reach the engine
        // as a corrupt peer.
        unreadable.push({
          path: `${prefix}/${filename}`,
          own: false,
          reason: describe(err),
        });
        continue;
      }
      files.push(bytes);
      paths.push(`${prefix}/${filename}`);
    }

    return { paths, files, unreadable, hasMine };
  }

  /**
   * What is on disk under `keyBytes`'s prefix, decrypted and merged into a
   * scratch document, as JSON. Writes nothing.
   *
   * The question adoption has to answer after it publishes is "is this
   * device's tree under the new key", and the sync report cannot answer it: a
   * pass that writes nothing is the correct outcome both when the publish
   * failed and when an earlier attempt already published the same document.
   * Reading the directory back separates them.
   *
   * @param {object} options
   * @param {string} options.root Absolute path of the user's storage folder.
   * @param {string} options.workspace The workspace id.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} [options.now] Milliseconds since the epoch.
   * @returns {Promise<string>} the merged document, as JSON.
   */
  async publishedTree({
    root,
    workspace,
    keyBytes,
    deviceId,
    now = Date.now(),
  }) {
    return this.#enqueue(async () => {
      const { paths, files } = await this.#collect({
        root,
        workspace,
        keyBytes,
        deviceId,
      });
      return mergeScratch({ paths, files, workspace, keyBytes, deviceId, now });
    });
  }

  /**
   * Every week the history index `workspace` lists on disk, as
   * {@link shards} answers for a registered one, read as
   * {@link publishedTree} reads. Writes nothing.
   *
   * @param {object} options
   * @param {string} options.root Absolute path of the folder to read.
   * @param {string} options.workspace The history index's name.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} [options.now] Milliseconds since the epoch.
   * @returns {Promise<object[]>}
   */
  async publishedShards({
    root,
    workspace,
    keyBytes,
    deviceId,
    now = Date.now(),
  }) {
    return this.#enqueue(async () => {
      const { paths, files } = await this.#collect({
        root,
        workspace,
        keyBytes,
        deviceId,
      });
      const json = mergeScratch({
        paths,
        files,
        workspace,
        keyBytes,
        deviceId,
        now,
      });
      let doc = null;
      try {
        doc = SvalDocument.loadJson(json);
        return JSON.parse(doc.shards());
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      } finally {
        doc?.free();
      }
    });
  }

  async #syncOnce({
    root,
    workspace,
    keyBytes,
    deviceId,
    now = Date.now(),
    ownOnly = false,
    archiveRetention,
    clampFrom,
    doc,
  }) {
    const from = { root, workspace, keyBytes, deviceId, ownOnly };
    const own = this.#ownFile({ root, workspace, keyBytes, deviceId, now });
    // Read before the pass: a write in it clears the mark, and the bytes the
    // pass read are still the file from before.
    const fromBefore = this.#forgotten.has(own.path);
    const pass = snapshot =>
      this.#merge({
        snapshot,
        workspace,
        keyBytes,
        deviceId,
        now,
        archiveRetention,
        clampFrom,
        doc,
        write: async (relative, bytes) => {
          const target = toAbsolute(root, relative);
          const copy = `${target}${SECOND_COPY}`;
          await IOUtils.makeDirectory(PathUtils.parent(target));
          if ((doc ?? this.#docFor(workspace)) === this.#doc) {
            await this.#backUpIfDue(own, { workspace, keyBytes, deviceId });
          }
          // The copy first: a write that fails here leaves the own file and
          // its copy holding the same earlier document.
          const copied = await writeSecondCopy(copy, bytes);
          // `tmpPath` makes this a write-then-rename, so a reader never sees a
          // half-written file (spec §6.3). `flush` has the bytes on disk
          // before the rename: without it a power cut can leave the new name
          // on a file of zeros.
          await IOUtils.write(target, bytes, {
            tmpPath: `${target}.tmp`,
            flush: true,
          });
          if (!copied) {
            await removeSecondCopy(copy);
          }
          // The file from before a request to forget is replaced.
          this.#forgotten.delete(target);
        },
      });

    let snapshot = await this.#collect(from);
    if (!snapshot.hasMine && (await this.#putSecondCopyBack(own))) {
      snapshot = await this.#collect(from);
    }
    let report = await pass(snapshot);
    if (ownFileDamaged(report)) {
      await this.#replaceDamaged(own);
      snapshot = await this.#collect(from);
      report = await pass(snapshot);
    }
    if (!report.refusedWrite) {
      // A file marked as from before a request to forget is never copied.
      if (
        !this.#opened.has(own.path) &&
        !fromBefore &&
        (doc ?? this.#docFor(workspace)) === this.#doc
      ) {
        await this.#backUpSession(
          own,
          snapshot.files[snapshot.paths.indexOf(own.relative)],
          { workspace, keyBytes, deviceId }
        );
      }
      await this.#noteOpened(own, snapshot, report);
    }
    return { ...report, hadLocalCopy: snapshot.hasMine };
  }

  /**
   * This device's own file of a document in the profile, for the steps that
   * keep its second copy.
   *
   * @param {object} options
   * @param {string} options.root The profile.
   * @param {string} options.workspace The document name.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now The pass's time, in milliseconds.
   * @returns {object} `{ path, relative, now, opens }`: the absolute path,
   *   the engine-relative one, the pass's time, and a function saying whether
   *   bytes open as it.
   */
  #ownFile({ root, workspace, keyBytes, deviceId, now }) {
    let relative;
    try {
      relative = devicePath(keyBytes, workspace, deviceId);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
    return {
      path: toAbsolute(root, relative),
      relative,
      now,
      opens: bytes =>
        opensAsOwnFile({ bytes, relative, workspace, keyBytes, deviceId, now }),
    };
  }

  /**
   * The bytes of `own`'s second copy when they open, or null.
   *
   * @param {object} own From {@link #ownFile}.
   * @returns {Promise<Uint8Array|null>}
   */
  async #secondCopyOf(own) {
    let bytes;
    try {
      bytes = await IOUtils.read(`${own.path}${SECOND_COPY}`);
    } catch {
      return null;
    }
    return own.opens(bytes) ? bytes : null;
  }

  /**
   * Puts `own`'s second copy in the place of an own file that is not there,
   * before a pass of this session has read or written it. A crash between a
   * pass's two writes leaves that state, and the engine would read it as a
   * device beginning with nothing.
   *
   * @param {object} own From {@link #ownFile}.
   * @returns {Promise<boolean>} whether the own file is there again.
   */
  async #putSecondCopyBack(own) {
    if (this.#opened.has(own.path)) {
      return false;
    }
    const bytes = await this.#secondCopyOf(own);
    if (!bytes) {
      return false;
    }
    await this.#writeOwnFile(own, bytes);
    SvalLog.warn(
      "this device's file was missing, and its second copy took its place"
    );
    return true;
  }

  /**
   * Makes way for a pass to read or write `own`, which is there and does not
   * open. The damaged file is renamed with `.damaged-<now>` appended, the
   * time being the pass's, so nothing is destroyed.
   *
   * A file this session has read or written is behind the document in
   * memory, and the next pass writes it. Otherwise the second copy takes its
   * place. With no copy that opens the pass stops and nothing is moved: the
   * files may be all there is of the user's work, and a pass that went on
   * would begin a document with nothing in it.
   *
   * @param {object} own From {@link #ownFile}.
   */
  async #replaceDamaged(own) {
    const held = this.#opened.has(own.path);
    const bytes = held ? null : await this.#secondCopyOf(own);
    if (!held && !bytes) {
      throw new SvalError(
        "sval: this device's own file does not open, nor does its second " +
          "copy, so nothing was published or overwritten",
        { reason: "own_file_damaged" }
      );
    }
    try {
      await IOUtils.move(own.path, `${own.path}${SET_ASIDE}${own.now}`, {
        noOverwrite: true,
      });
    } catch (err) {
      throw new SvalError(
        `sval: cannot set this device's damaged file aside: ${describe(err)}`,
        causeNamed(err)
      );
    }
    if (bytes) {
      await this.#writeOwnFile(own, bytes);
    }
    SvalLog.warn(
      held
        ? "this device's file was damaged, and is written again"
        : "this device's file was damaged, and its second copy took its place"
    );
  }

  /**
   * Writes `bytes`, a second copy that opens, as `own`.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {Uint8Array} bytes
   */
  async #writeOwnFile(own, bytes) {
    try {
      await IOUtils.write(own.path, bytes, {
        tmpPath: `${own.path}.tmp`,
        flush: true,
      });
    } catch (err) {
      throw new SvalError(
        `sval: cannot put the second copy of this device's file in its place: ${describe(err)}`,
        causeNamed(err)
      );
    }
  }

  /**
   * Copies `own` as it stands to a backup, before a save replaces it, when
   * the newest backup is older than `BACKUP_EVERY_MS`, and deletes the
   * backups past their keeping ({@link #pruneBackups}). The file is one a
   * pass of this session read or wrote, so a backup always opens. A backup
   * that cannot be taken costs the save nothing.
   *
   * A file that holds no workspace is never backed up: restoring it would
   * leave nothing to show, and it would hold the day's backup against the
   * first file worth one.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {object} from `{ workspace, keyBytes, deviceId }`, as
   *   {@link #ownFile} takes them.
   * @param {object} [options]
   * @param {boolean} [options.always] Take one whatever the newest's age.
   * @param {number} [options.keep] A backup's time, never pruned.
   * @param {boolean} [options.must] Throw when the backup cannot be written,
   *   for a caller that goes no further without it.
   */
  async #backUpIfDue(
    own,
    from,
    { always = false, keep = null, must = false } = {}
  ) {
    try {
      // Marked until a save has replaced it: the write this runs before
      // may fail.
      if (this.#forgotten.has(own.path)) {
        return;
      }
      if (!this.#backedUpAt.has(own.path)) {
        const [newest] = await backupsOf(own.path);
        this.#backedUpAt.set(own.path, newest?.at ?? null);
      }
      const last = this.#backedUpAt.get(own.path);
      if (!always && last !== null && own.now - last < BACKUP_EVERY_MS) {
        return;
      }
      if (!(await IOUtils.exists(own.path))) {
        return;
      }
      const bytes = await IOUtils.read(own.path);
      const held = this.#openAs(own, bytes, from);
      if (!held) {
        return;
      }
      try {
        if (!holdingsOf(held).workspaces) {
          return;
        }
      } finally {
        held.free();
      }
      // A clock set back since the last backup must not write over it.
      const at = last === null ? own.now : Math.max(own.now, last + 1);
      // Written in place, as the session's backup is and for its reason.
      await IOUtils.write(`${own.path}${BACKUP}${at}`, bytes);
      this.#backedUpAt.set(own.path, at);
      await this.#pruneBackups(own, keep);
    } catch (err) {
      SvalLog.warn(
        `could not back up this device's file: ${SvalLog.errorName(err)}`
      );
      if (must) {
        throw err;
      }
    }
  }

  /**
   * Deletes the backups of `own` past the newest `BACKUPS_KEPT`, those taken
   * before a delete past the newest `DELETE_BACKUPS_KEPT`, and each one older
   * than `BACKUP_KEPT_MS`, with the damaged files set aside that long ago
   * from this device's file of any document ({@link setAsides}): each holds
   * tabs closed or pages visited since.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {number|null} [keep] A backup's time, never deleted: the one
   *   being restored.
   * @returns {Promise<Array<{at: number, path: string, session?: boolean,
   *   beforeDelete?: boolean}>>} the backups left, the session's and those
   *   taken before a delete among them, newest first.
   */
  async #pruneBackups(own, keep = null) {
    const left = [];
    for (const backup of await backupsOf(own.path)) {
      const stale =
        left.length >= BACKUPS_KEPT || own.now - backup.at > BACKUP_KEPT_MS;
      if (stale && backup.at !== keep) {
        await IOUtils.remove(backup.path, { ignoreAbsent: true });
      } else {
        left.push(backup);
      }
    }
    const beforeDelete = [];
    for (const backup of await backupsOf(own.path, DELETE_BACKUP)) {
      const stale =
        beforeDelete.length >= DELETE_BACKUPS_KEPT ||
        own.now - backup.at > BACKUP_KEPT_MS;
      if (stale && backup.at !== keep) {
        await IOUtils.remove(backup.path, { ignoreAbsent: true });
      } else {
        beforeDelete.push({ ...backup, beforeDelete: true });
      }
    }
    left.push(...beforeDelete);
    for (const file of await backupsOf(own.path, SESSION_BACKUP)) {
      if (own.now - file.at > BACKUP_KEPT_MS && file.at !== keep) {
        await IOUtils.remove(file.path, { ignoreAbsent: true });
      } else {
        left.push({ ...file, session: true });
      }
    }
    for (const aside of await setAsides(own.path)) {
      if (own.now - aside.at > BACKUP_KEPT_MS) {
        await IOUtils.remove(aside.path, { ignoreAbsent: true });
      }
    }
    return left.sort((a, b) => b.at - a.at);
  }

  /**
   * Keeps `bytes`, the own file as the session's first pass read it, as the
   * session's backup, in place of the last session's: what the Workspaces
   * were when Sval opened. Bytes that hold no workspace are not kept. A
   * backup that cannot be taken costs the pass nothing.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {Uint8Array|undefined} bytes What the pass read, when the file
   *   was there.
   * @param {object} from `{ workspace, keyBytes, deviceId }`, as
   *   {@link #ownFile} takes them.
   */
  async #backUpSession(own, bytes, from) {
    if (!bytes) {
      return;
    }
    try {
      const held = this.#openAs(own, bytes, from);
      if (!held) {
        return;
      }
      try {
        if (!holdingsOf(held).workspaces) {
          return;
        }
      } finally {
        held.free();
      }
      for (const last of await backupsOf(own.path, SESSION_BACKUP)) {
        await IOUtils.remove(last.path, { ignoreAbsent: true });
      }
      // Written in place: a temp file left by a crash would carry a name no
      // listing knows, and so outlast every request to forget. A backup cut
      // short does not open, and goes as any other that does not.
      await IOUtils.write(`${own.path}${SESSION_BACKUP}${own.now}`, bytes);
    } catch (err) {
      SvalLog.warn(
        `could not back up this device's file as the session began: ${SvalLog.errorName(err)}`
      );
    }
  }

  /**
   * The backups of the tree this profile holds that open, newest first, each
   * with what it holds.
   *
   * @param {object} options
   * @param {string} options.root The profile.
   * @param {string} options.workspace The tree's document name.
   * @param {Uint8Array} options.keyBytes The 32-byte local key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @returns {Promise<Array<{at: number, session: boolean,
   *   beforeDelete: boolean, workspaces: number, tabs: number}>>} `session`
   *   marks the backup of the Workspaces as this session, or the last, first
   *   read them, and `beforeDelete` one taken before a large delete.
   */
  async backups(options) {
    return this.#enqueue(async () => {
      const own = this.#ownFile(options);
      const found = [];
      for (const backup of await this.#pruneBackups(own)) {
        const earlier = await this.#openBackup(own, backup.path, options);
        if (!earlier) {
          continue;
        }
        try {
          const holdings = holdingsOf(earlier);
          if (holdings.workspaces) {
            found.push({
              at: backup.at,
              session: !!backup.session,
              beforeDelete: !!backup.beforeDelete,
              ...holdings,
            });
          }
        } finally {
          earlier.free();
        }
      }
      return found;
    });
  }

  /**
   * The document the backup of `own` at `path` holds, or null when it does
   * not read or open. The caller frees it.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {string} path The backup's absolute path.
   * @param {object} options
   * @param {string} options.workspace The tree's document name.
   * @param {Uint8Array} options.keyBytes The 32-byte local key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @returns {Promise<SvalDocument|null>}
   */
  async #openBackup(own, path, options) {
    let bytes;
    try {
      bytes = await IOUtils.read(path);
    } catch {
      return null;
    }
    return this.#openAs(own, bytes, options);
  }

  /**
   * The document `bytes` hold when they open as `own`, or null. The caller
   * frees it.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {Uint8Array} bytes
   * @param {object} options
   * @param {string} options.workspace The tree's document name.
   * @param {Uint8Array} options.keyBytes The 32-byte local key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @returns {SvalDocument|null}
   */
  #openAs(own, bytes, { workspace, keyBytes, deviceId }) {
    const earlier = new SvalDocument();
    try {
      const outcome = earlier.sync(
        keyBytes,
        deviceId,
        workspace,
        [own.relative],
        [bytes],
        own.now
      );
      try {
        const report = JSON.parse(outcome.reportJson);
        if (!report.refusedWrite && report.merged > 0) {
          return earlier;
        }
      } finally {
        outcome.free();
      }
    } catch {
      // Falls through: the backup does not open.
    }
    earlier.free();
    return null;
  }

  /**
   * Backs up the tree as this worker holds it, before a large delete is
   * made: the own file is saved first, so the backup holds every change
   * made before the delete, then copied. The delete posted after this call
   * reaches the file only with a later pass. A backup that cannot be taken
   * costs the delete nothing.
   *
   * @param {object} options `{ root, workspace, keyBytes, deviceId, now }`,
   *   as {@link #ownFile} takes them.
   */
  async backUpBeforeDelete(options) {
    return this.#enqueue(async () => {
      const own = this.#ownFile(options);
      if (this.#forgotten.has(own.path)) {
        return;
      }
      try {
        await this.#syncOnce({
          root: options.root,
          workspace: options.workspace,
          keyBytes: options.keyBytes,
          deviceId: options.deviceId,
          now: options.now,
          ownOnly: true,
        });
        if (!(await IOUtils.exists(own.path))) {
          return;
        }
        const bytes = await IOUtils.read(own.path);
        const held = this.#openAs(own, bytes, options);
        if (!held) {
          return;
        }
        try {
          if (!holdingsOf(held).workspaces) {
            return;
          }
        } finally {
          held.free();
        }
        const [newest] = await backupsOf(own.path, DELETE_BACKUP);
        // A clock set back since the last one must not write over it.
        const at = newest ? Math.max(own.now, newest.at + 1) : own.now;
        // Written in place, as the session's backup is and for its reason.
        await IOUtils.write(`${own.path}${DELETE_BACKUP}${at}`, bytes);
        await this.#pruneBackups(own);
      } catch (err) {
        SvalLog.warn(
          `could not back up this device's file before a delete: ${SvalLog.errorName(err)}`
        );
      }
    });
  }

  /**
   * Puts the tree back as the backup taken at `at` holds it
   * (`SvalDocument.revertTo`), in the document this worker holds. The next
   * pass saves it and publishes it.
   *
   * The own file as it stands is backed up first, so restoring that backup
   * undoes this. An own file that does not open, with no second copy that
   * does, is renamed with `.damaged-<now>` appended, and its second copy
   * goes: the next pass writes both from the restored document.
   *
   * @param {object} options
   * @param {string} options.root The profile.
   * @param {string} options.workspace The tree's document name.
   * @param {Uint8Array} options.keyBytes The 32-byte local key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} options.at The backup's time, as `backups` gives it.
   */
  async restoreBackup(options) {
    return this.#enqueue(async () => {
      const own = this.#ownFile(options);
      const chosen = (await this.#pruneBackups(own, options.at)).find(
        backup => backup.at === options.at
      );
      const earlier =
        chosen && (await this.#openBackup(own, chosen.path, options));
      if (!earlier || !holdingsOf(earlier).workspaces) {
        earlier?.free();
        throw new SvalError("sval: the backup does not open", {
          reason: "backup_unreadable",
        });
      }
      try {
        if (this.#opened.has(own.path)) {
          // The restore is undone from this backup, so without it there
          // is no restore.
          await this.#backUpIfDue(own, options, {
            always: true,
            keep: options.at,
            must: true,
          });
        } else if (await IOUtils.exists(own.path)) {
          const bytes = await IOUtils.read(own.path);
          if (!own.opens(bytes)) {
            await IOUtils.move(own.path, `${own.path}${SET_ASIDE}${own.now}`, {
              noOverwrite: true,
            });
            await removeSecondCopy(`${own.path}${SECOND_COPY}`);
          }
        }
        this.#doc.revertTo(earlier, options.deviceId, options.now);
      } catch (err) {
        throw new SvalError(
          `sval: could not restore the backup: ${describe(err)}`,
          causeNamed(err)
        );
      } finally {
        earlier.free();
      }
    });
  }

  /**
   * Deletes every backup of the tree, and every damaged file set aside from
   * this device's file of any document ({@link setAsides}): each may hold
   * what the user has since asked Sval to forget. The tree is then saved ({@link #saveAfterForgetting}).
   *
   * @param {object} options `{ root, workspace, keyBytes, deviceId, now }`,
   *   as {@link #ownFile} takes them.
   */
  async removeBackups(options) {
    return this.#enqueue(async () => {
      const own = this.#ownFile(options);
      for (const mark of [BACKUP, SESSION_BACKUP, DELETE_BACKUP]) {
        for (const file of await backupsOf(own.path, mark)) {
          await IOUtils.remove(file.path, { ignoreAbsent: true });
        }
      }
      for (const aside of await setAsides(own.path)) {
        await IOUtils.remove(aside.path, { ignoreAbsent: true });
      }
      this.#backedUpAt.set(own.path, null);
      await this.#saveAfterForgetting(own, options);
    });
  }

  /**
   * Deletes each backup of the tree that holds one of `urls`, as a tab's
   * address or a page in its trail: the user deleted those pages from
   * history. A backup that does not open goes too, since nothing says what
   * it holds, and so does every damaged file set aside from this device's
   * file of any document ({@link setAsides}).
   * The tree is then saved ({@link #saveAfterForgetting}).
   *
   * @param {object} options `{ root, workspace, keyBytes, deviceId, now }`,
   *   as {@link #ownFile} takes them, and `urls`, the pages' addresses.
   */
  async removeBackupsNaming(options) {
    return this.#enqueue(async () => {
      const own = this.#ownFile(options);
      for (const backup of await this.#pruneBackups(own)) {
        const earlier = await this.#openBackup(own, backup.path, options);
        let names = true;
        if (earlier) {
          try {
            const held = stringsIn(JSON.parse(earlier.toJson()));
            names = options.urls.some(url => held.has(pageOf(url)));
          } finally {
            earlier.free();
          }
        }
        if (names) {
          await IOUtils.remove(backup.path, { ignoreAbsent: true });
          this.#backedUpAt.delete(own.path);
        }
      }
      for (const aside of await setAsides(own.path)) {
        await IOUtils.remove(aside.path, { ignoreAbsent: true });
      }
      await this.#saveAfterForgetting(own, options);
    });
  }

  /**
   * Saves the tree as this worker holds it, after backups were deleted for
   * what they held. The own file on disk may hold the same, as a tab closed
   * since its last save, and a file from before must not outlast the
   * request: a crash would leave it for the next session to back up. The
   * save takes no backup of the file it replaces. If it fails, the file
   * stays marked ({@link #forgotten}) and the call rejects, so the request
   * is not taken as met.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {object} options
   * @param {string} options.root The profile.
   * @param {string} options.workspace The tree's document name.
   * @param {Uint8Array} options.keyBytes The 32-byte local key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   */
  async #saveAfterForgetting(
    own,
    { root, workspace, keyBytes, deviceId, now }
  ) {
    this.#forgotten.add(own.path);
    try {
      await this.#syncOnce({
        root,
        workspace,
        keyBytes,
        deviceId,
        now,
        ownOnly: true,
      });
      this.#forgotten.delete(own.path);
    } catch (err) {
      throw new SvalError(
        `sval: could not save after deleting the backups: ${describe(err)}`,
        causeNamed(err)
      );
    }
  }

  /**
   * Notes that a pass read or wrote `own`, and on the first such pass of the
   * session makes sure its second copy holds the same bytes. A pass that
   * wrote has written both.
   *
   * @param {object} own From {@link #ownFile}.
   * @param {object} snapshot What the pass read.
   * @param {object} report The pass's report.
   */
  async #noteOpened(own, snapshot, report) {
    if (this.#opened.has(own.path)) {
      return;
    }
    this.#opened.add(own.path);
    const bytes = snapshot.files[snapshot.paths.indexOf(own.relative)];
    if (report.wrote || !bytes) {
      return;
    }
    const copy = `${own.path}${SECOND_COPY}`;
    let held = null;
    try {
      held = await IOUtils.read(copy);
    } catch {
      // No copy yet, or one that does not read: written below.
    }
    if (!held || !sameBytes(held, bytes)) {
      if (!(await writeSecondCopy(copy, bytes))) {
        await removeSecondCopy(copy);
      }
    }
  }

  /**
   * Merges `snapshot` into the document and hands `write` the one file the
   * engine names, if it names one.
   *
   * @param {object} options
   * @param {object} options.snapshot `{ paths, files, unreadable }`.
   * @param {string} options.workspace The document name.
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} [options.now] Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @param {number} [options.clampFrom] As {@link sync} takes it.
   * @param {SvalDocument} [options.doc] The document to merge into, when it
   *   is not the one `workspace` names: a copy not yet put in its place.
   * @param {boolean} [options.shared] Whether `snapshot` is the shared
   *   folder's, which holds none of this device's local nodes (decision
   *   1372); this device's profile copy otherwise.
   * @param {Function} options.write `(relativePath, bytes) => Promise`.
   * @returns {Promise<object>} the engine's report, plus `wrote` and
   *   `unreadable`.
   */
  async #merge({
    snapshot,
    workspace,
    keyBytes,
    deviceId,
    now = Date.now(),
    archiveRetention,
    clampFrom,
    doc = this.#docFor(workspace),
    shared = false,
    write,
  }) {
    const { paths, files } = snapshot;
    const tree = doc === this.#doc;
    if (tree) {
      this.#touchTouchedWorkspaces(deviceId, now);
    }

    let outcome;
    try {
      outcome = doc.sync(
        keyBytes,
        deviceId,
        workspace,
        paths,
        files,
        now,
        archiveRetention,
        shared,
        clampFrom
      );
    } catch (err) {
      throw new SvalError(`sval: sync failed: ${describe(err)}`, err);
    }
    if (tree) {
      this.#noteUntouchedWorkspaces();
    }
    // A file the engine would not open is no peer, so one that would not
    // read is no problem either: a .DS_Store, say.
    const unreadable = snapshot.unreadable.filter(file =>
      isDeviceFile(keyBytes, workspace, file.path)
    );

    let wrote = null;
    try {
      const writePath = outcome.writePath;
      if (writePath !== undefined) {
        await write(writePath, outcome.writeBytes);
        wrote = writePath;
      }
      // The filesystem's half of a pass, which `SvalEngine`'s report cannot
      // see: how many peer files were there to merge and how many would not
      // read. `shouldLog` first, so a pass nobody follows builds no string.
      if (SvalLog.shouldLog("Debug")) {
        SvalLog.debug(
          `pass: ${files.length} files read, ${unreadable.length} ` +
            `unreadable, ${wrote ? "one published" : "none published"}`
        );
      }
      return { ...JSON.parse(outcome.reportJson), wrote, unreadable };
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, causeNamed(err));
    } finally {
      outcome.free();
    }
  }

  /**
   * Touches each workspace of the tree that was untouched when last looked at
   * and is touched at this merge, so that the work which touched it is an
   * edit to the workspace. Run inside every merge, before it,
   * so no merge takes in a peer's file, and no file is published, without it.
   *
   * Another device can show the same workspace while it is untouched, and
   * close its window on it before this device's work there reaches it. That
   * close deletes the workspace. Tabs and groups filed under
   * it are not edits to the workspace, so without the touch the delete would
   * win, and repair would move them to another workspace (spec §5.2). A touch
   * the deleting device never saw wins over its delete. A
   * device that has seen the touch has seen the work with it, and judges the
   * workspace touched.
   *
   * The touch holds no value, so it costs no edit made elsewhere. A
   * workspace a peer's change touched is touched here too, which is
   * harmless.
   *
   * @param {Uint8Array} deviceId This device's 16 bytes.
   * @param {number} now Milliseconds since the epoch.
   */
  #touchTouchedWorkspaces(deviceId, now) {
    const nodes = JSON.parse(this.#doc.toJson()).nodes ?? {};
    const byParent = childrenByParent(nodes);
    const was = this.#untouched;
    this.#untouched = new Set();
    for (const id of workspaceIds(nodes)) {
      if (isUntouchedWorkspace(nodes, id, byParent)) {
        this.#untouched.add(id);
      } else if (was.has(id)) {
        applyOp(this.#doc, { kind: "touch", id, deviceId }, { id, now });
      }
    }
  }

  /**
   * Adds the tree's untouched workspaces to `#untouched`, such as one a merge
   * just brought in. None is taken out here, so a touch this device makes
   * before the next merge is still found.
   */
  #noteUntouchedWorkspaces() {
    const nodes = JSON.parse(this.#doc.toJson()).nodes ?? {};
    const byParent = childrenByParent(nodes);
    for (const id of workspaceIds(nodes)) {
      if (isUntouchedWorkspace(nodes, id, byParent)) {
        this.#untouched.add(id);
      }
    }
  }

  /**
   * The current document as JSON: `schema`, `written_at`, `written_by`,
   * `seen` and `nodes`. The engine keeps its type graph to itself and hands a
   * host JSON to parse (host contract §10).
   */
  async tree() {
    return this.#enqueue(() => {
      try {
        return this.#doc.toJson();
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Plaintext export, independent of the encrypted sync path (spec §6.8).
   *
   * @param {string} [documentName] A registered extra document; the tree
   *   when absent.
   */
  async exportJson(documentName) {
    return this.#enqueue(() => {
      const doc =
        documentName === undefined ? this.#doc : this.#registered(documentName);
      try {
        return doc.exportJson();
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Every favorite, folder and separator in document `documentName`, as the
   * engine's `favorites()` lists them (host contract §10).
   *
   * @param {string} documentName The document name.
   * @returns {Promise<object[]>}
   */
  async favorites(documentName) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.favorites());
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Every note on page `page` in document `documentName`, replies
   * included, as the engine's `markup()` lists them (markup spec §1).
   *
   * @param {string} documentName The document name.
   * @param {string} page The page's address.
   * @returns {Promise<object[]>}
   */
  async markup(documentName, page) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.markup(page));
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Every page with notes in document `documentName`, as the engine's
   * `markupPages()` lists them (markup spec §1.1).
   *
   * @param {string} documentName The document name.
   * @returns {Promise<Array<{page: string, notes: number}>>}
   */
  async markupPages(documentName) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.markupPages());
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Every visit in document `documentName`, oldest first, as the engine's
   * `visits()` lists them (host contract §10).
   *
   * @param {string} documentName The document name.
   * @returns {Promise<object[]>}
   */
  async visits(documentName) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.visits());
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Every week the history index in `documentName` lists, newest first, as
   * `{ name, changedAt }` (host contract §10).
   *
   * @param {string} documentName The document name.
   * @returns {Promise<object[]>}
   */
  async shards(documentName) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.shards());
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Every entry in the Archive document `documentName`, newest first, as the
   * engine's `archived` lists them (host contract §10, "The Archive").
   *
   * @param {string} documentName The Archive's document name.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<object[]>}
   */
  async archived(documentName, now) {
    return this.#enqueue(() => {
      const doc = this.#registered(documentName);
      try {
        return JSON.parse(doc.archived(now));
      } catch (err) {
        throw new SvalError(`sval: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Records that tab `id` was selected (idle-tab archive spec §4.1).
   *
   * @param {string} id A tab's node id.
   * @param {Uint8Array} deviceId This device's 16 bytes.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<boolean>} whether the tree changed: the tab's touch
   *   was an hour old or more.
   */
  async markUsed(id, deviceId, now) {
    return this.#enqueue(() => {
      try {
        const op = JSON.stringify({ kind: "markUsed", id });
        return JSON.parse(this.#doc.apply(op, deviceId, now)).changed;
      } catch (err) {
        throw new SvalError(`sval: markUsed failed: ${describe(err)}`, err);
      }
    });
  }

  /**
   * Sets Never Archive on every tab of `ids`, or clears it (archive controls
   * spec §5), as one write.
   *
   * @param {string[]} ids Tabs' node ids.
   * @param {boolean} on Whether to set the mark.
   * @param {Uint8Array} deviceId This device's 16 bytes.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<void>}
   */
  async setNeverArchive(ids, on, deviceId, now) {
    return this.#enqueue(() => {
      try {
        const op = JSON.stringify({ kind: "setNeverArchive", ids, on });
        this.#doc.apply(op, deviceId, now);
      } catch (err) {
        throw new SvalError(
          `sval: setNeverArchive failed: ${describe(err)}`,
          err
        );
      }
    });
  }

  /**
   * The sweep (idle-tab archive spec §4.2), as one queued step that swaps
   * the tree and the Archive only once the Archive is written (spec §6.3).
   * It runs on copies of both; the Archive's copy is written to this
   * device's own file in the profile; and only then are the copies put in
   * place of the documents this worker holds. A refused sweep or a failed
   * write leaves both as they were. The tree's removals are written by its
   * next pass, so the profile never lacks a tab whose entry it lacks too.
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {object} options.sweep `{ default, lastActive, exempt,
   *   groupsAndSplits }`.
   * @param {string} options.root Absolute path of the profile's storage.
   * @param {Uint8Array} options.keyBytes The profile's 32-byte key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<object>} `{ tabs, entries }`, as the engine answers.
   */
  async archiveIdle({ archive, sweep, ...written }) {
    return this.#archiveWith(archive, written, (tree, entries) =>
      tree.archiveIdle(
        entries,
        JSON.stringify(sweep),
        written.deviceId,
        written.now
      )
    );
  }

  /**
   * Archives the tabs of `ids` now, each with its split when it is a pane
   * (archive controls spec §6), as one write, as {@link archiveIdle}
   * archives: on copies, swapped in once the Archive is written.
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {string[]} options.ids Tabs' node ids.
   * @param {string} options.root Absolute path of the profile's storage.
   * @param {Uint8Array} options.keyBytes The profile's 32-byte key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<object>} `{ tabs, entries }`, as the engine answers.
   */
  async archiveNow({ archive, ids, ...written }) {
    return this.#archiveWith(archive, written, (tree, entries) =>
      tree.archiveNow(entries, ids, written.deviceId, written.now)
    );
  }

  /**
   * Adds an entry to the Archive `archive` for each tab another browser
   * archived (idle-tab archive spec §7.6). It runs on a copy, which is
   * written to this device's file before it takes the Archive's place, as
   * {@link archiveIdle} writes the Archive before anything changes.
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {object[]} options.entries `{ tab, title, url, workspace,
   *   workspaceName, closedAt }`, as the engine's `importArchived` takes them.
   * @param {string} options.root Absolute path of the profile's storage.
   * @param {Uint8Array} options.keyBytes The profile's 32-byte key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<string[]>} the entries' ids.
   */
  async importArchived({ archive, entries, ...written }) {
    return this.#onArchiveCopy(
      archive,
      written,
      "importing archived tabs",
      copy => {
        const ids = JSON.parse(
          copy.importArchived(
            JSON.stringify(entries),
            written.deviceId,
            written.now
          )
        );
        return { result: ids, changed: !!ids.length };
      }
    );
  }

  /**
   * Removes entries from the Archive `archive`, for a site the user forgot.
   * It runs on a copy, which is written to this device's
   * file before it takes the Archive's place, as {@link importArchived}
   * writes its copy. An id the Archive does not hold is passed over.
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {string[]} options.ids The entries' ids.
   * @param {string} options.root Absolute path of the profile's storage.
   * @param {Uint8Array} options.keyBytes The profile's 32-byte key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<string[]>} the ids of the entries removed.
   */
  async forgetArchived({ archive, ids, ...written }) {
    return this.#onArchiveCopy(
      archive,
      written,
      "forgetting archived tabs",
      copy => {
        const entries = new Set(
          JSON.parse(copy.archived(written.now)).map(entry => entry.id)
        );
        const removed = ids.filter(id => entries.has(id));
        for (const id of removed) {
          copy.remove(id);
        }
        return { result: removed, changed: !!removed.length };
      }
    );
  }

  /**
   * Adds an entry to the Archive `archive` for a Peek's page (archive
   * controls spec §4), written as {@link importArchived} writes its copy.
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {object} options.peek `{ tab, title, url, icon, jar, local }`, as
   *   the engine's `archivePeek` takes it.
   * @param {string} options.root Absolute path of the profile's storage.
   * @param {Uint8Array} options.keyBytes The profile's 32-byte key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<string>} the entry's id.
   */
  async archivePeek({ archive, peek, ...written }) {
    return this.#onArchiveCopy(archive, written, "archiving a Peek", copy => ({
      result: copy.archivePeek(
        JSON.stringify(peek),
        written.deviceId,
        written.now
      ),
      changed: true,
    }));
  }

  /**
   * Marks entry `entry` of the Archive `archive` restored, for a Peek's
   * entry the host opened itself, written as {@link importArchived} writes
   * its copy.
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {string} options.entry The entry's id.
   * @param {string} options.root Absolute path of the profile's storage.
   * @param {Uint8Array} options.keyBytes The profile's 32-byte key.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} [options.archiveRetention] As {@link sync} takes it.
   * @returns {Promise<void>}
   */
  async markRestored({ archive, entry, ...written }) {
    await this.#onArchiveCopy(
      archive,
      written,
      "marking an entry restored",
      copy => {
        copy.markRestored(entry, written.deviceId, written.now);
        return { result: undefined, changed: true };
      }
    );
  }

  /**
   * Runs `step` on a copy of the Archive `archive`, and when it changed the
   * copy, writes the copy to this device's file before it takes the
   * Archive's place, so the profile never holds less than the Archive
   * answered.
   *
   * @param {string} archive The Archive's document name.
   * @param {object} written `{ root, keyBytes, deviceId, now,
   *   archiveRetention }`, as {@link archiveIdle} takes them.
   * @param {string} what What the step does, for its error.
   * @param {(copy: object) => { result: *, changed: boolean }} step
   * @returns {Promise<*>} the step's `result`.
   */
  async #onArchiveCopy(archive, written, what, step) {
    const { root, keyBytes, deviceId, now, archiveRetention } = written;
    return this.#enqueue(async () => {
      const held = this.#registered(archive);
      let copy = null;
      try {
        copy = SvalDocument.loadJson(held.toJson());
        const { result, changed } = step(copy);
        if (changed) {
          await this.#syncOnce({
            root,
            workspace: archive,
            keyBytes,
            deviceId,
            now,
            archiveRetention,
            doc: copy,
          });
          this.#extra.set(archive, copy);
          held.free();
          copy = null;
        }
        return result;
      } catch (err) {
        throw new SvalError(`sval: ${what} failed: ${describe(err)}`, err);
      } finally {
        copy?.free();
      }
    });
  }

  /**
   * Runs `step` on copies of the tree and the Archive `archive`, writes the
   * Archive's copy to this device's file when the step archived anything,
   * and only then puts both copies in place.
   *
   * @param {string} archive The Archive's document name.
   * @param {object} written `{ root, keyBytes, deviceId, now,
   *   archiveRetention }`, as {@link archiveIdle} takes them.
   * @param {(tree: object, entries: object) => string} step Answers the
   *   engine's `{ tabs, entries }` as JSON.
   * @returns {Promise<object>} `{ tabs, entries }`.
   */
  async #archiveWith(archive, written, step) {
    const { root, keyBytes, deviceId, now, archiveRetention } = written;
    return this.#enqueue(async () => {
      const held = this.#registered(archive);
      let tree = null;
      let entries = null;
      try {
        tree = SvalDocument.loadJson(this.#doc.toJson());
        entries = SvalDocument.loadJson(held.toJson());
        const swept = JSON.parse(step(tree, entries));
        if (swept.tabs.length) {
          await this.#syncOnce({
            root,
            workspace: archive,
            keyBytes,
            deviceId,
            now,
            archiveRetention,
            doc: entries,
          });
          this.#doc.free();
          this.#doc = tree;
          this.#extra.set(archive, entries);
          held.free();
          tree = entries = null;
        }
        return swept;
      } catch (err) {
        throw new SvalError(`sval: archiving failed: ${describe(err)}`, err);
      } finally {
        tree?.free();
        entries?.free();
      }
    });
  }

  /**
   * Restores Archive entry `entry` into the tree (idle-tab archive spec
   * §2): both documents change, or neither. Their passes write them, in
   * either order (spec §6.3).
   *
   * @param {object} options
   * @param {string} options.archive The Archive's document name.
   * @param {string} options.entry The entry's id.
   * @param {string} options.current The workspace it goes to when its own
   *   is gone.
   * @param {string[]} options.ids The new nodes' ids, as many as the entry's
   *   `restoreIds`.
   * @param {Uint8Array} options.deviceId This device's 16 bytes.
   * @param {number} options.now Milliseconds since the epoch.
   * @returns {Promise<object>} `{ tabs, split, workspace }`.
   */
  async restore({ archive, entry, current, ids, deviceId, now }) {
    return this.#enqueue(() => {
      const held = this.#registered(archive);
      try {
        return JSON.parse(
          this.#doc.restore(held, entry, current, ids, deviceId, now)
        );
      } catch (err) {
        throw new SvalError(`sval: the restore failed: ${describe(err)}`, err);
      }
    });
  }

  /**
   * The node id of the page node for `page` in the `markup` document
   * (host contract §10).
   *
   * @param {string} page The page's address.
   * @returns {Promise<string>}
   */
  async markupPageId(page) {
    await this.#ensureReady();
    try {
      return markupPageId(page);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * The node id of the visit device `deviceId` made to `url` at `visitedAt`
   * (host contract §10).
   *
   * @param {Uint8Array} deviceId The device's 16 bytes.
   * @param {string} url
   * @param {number} visitedAt Milliseconds since the epoch.
   * @returns {Promise<string>}
   */
  async visitId(deviceId, url, visitedAt) {
    await this.#ensureReady();
    try {
      return visitId(deviceId, url, visitedAt);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * The node id of the favorite whose Places guid is `guid` (host contract
   * §10). The engine derives it, so every platform agrees.
   *
   * @param {string} guid A Places guid.
   * @returns {Promise<string>}
   */
  async favoriteId(guid) {
    await this.#ensureReady();
    try {
      return favoriteId(guid);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * Whether a folder named `name`, picked as the shared folder, is Sval's own
   * directory in it (spec §6.4). The engine decides, so every device reads a
   * pick the same way.
   *
   * @param {string} folderName The picked folder's own name.
   * @returns {Promise<boolean>}
   */
  async isTopDirName(folderName) {
    await this.#ensureReady();
    return isTopDirName(folderName);
  }

  /**
   * The directory in the shared folder that holds Sval's files.
   *
   * @returns {Promise<string>}
   */
  async topDirName() {
    await this.#ensureReady();
    return topDirName();
  }

  /**
   * The node id of setting `key` (host contract §10), so a host can match a
   * node a pass reports to the setting it holds.
   *
   * @param {string} key A setting's key.
   * @returns {Promise<string>}
   */
  async settingId(key) {
    await this.#ensureReady();
    return settingId(key);
  }

  /**
   * Applies one local change. Ids and timestamps are minted here because the
   * engine mints neither (host contract §3); the new node's id is returned so
   * the caller can address it without reading the tree back.
   *
   * @param {object} op
   * @param {string} op.kind The operation, as `applyOp` names it.
   * @param {string} [op.document] An extra document's name; the tree when
   *   absent.
   * @param {Uint8Array} op.deviceId This device's 16 bytes, stamped into
   *   whichever fact group the change touches.
   * @returns {Promise<string|null>} the affected node's id.
   */
  async mutate(op) {
    return this.#enqueue(() => this.#mutateOnce(op));
  }

  #mutateOnce(op) {
    const doc =
      op.document === undefined ? this.#doc : this.#registered(op.document);
    try {
      return applyOp(doc, op, {
        id: op.id ?? crypto.randomUUID(),
        now: op.now ?? Date.now(),
      });
    } catch (err) {
      throw new SvalError(`sval: ${op.kind} failed: ${describe(err)}`, err);
    }
  }

  /**
   * The engine code the module was built from, once it is loaded.
   *
   * @returns {Promise<string>} As {@link engineVersion} answers.
   */
  async engineVersion() {
    await this.#ensureReady();
    return engineVersion();
  }

  /**
   * A fresh pairing code (spec §6.7).
   *
   * @returns {Promise<string>} A 14-character grouped code.
   */
  async generatePairingCode() {
    await this.#ensureReady();
    try {
      return generatePairingCode();
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * Seals a document key under a pairing code, for `SvalPairing.offer` to
   * write into the shared folder.
   *
   * @param {object} options
   * @param {Uint8Array} options.keyBytes The 32-byte document key.
   * @param {string} options.code The code the seal opens under.
   * @param {number} options.now Milliseconds since the epoch.
   * @param {number} options.ttlMs How long the seal stays open.
   * @returns {Promise<Uint8Array>} The sealed file's bytes.
   */
  async sealPairing({ keyBytes, code, now, ttlMs }) {
    await this.#ensureReady();
    try {
      return sealPairing(keyBytes, code, now, ttlMs);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * Recovers the key a pairing file sealed, or rejects with code
   * `bad_pairing_code` for a wrong code and `malformed_pairing_file` for bytes
   * that are not a pairing file (`sval_core.mjs`'s `openPairing`).
   * `SvalPairing.claim` relies on both to tell "try the next candidate file"
   * from nothing left to try.
   *
   * @param {object} options
   * @param {Uint8Array} options.bytes The sealed file's bytes.
   * @param {string} options.code The code to try.
   * @returns {Promise<Uint8Array>} The 32-byte document key.
   */
  async openPairing({ bytes, code }) {
    await this.#ensureReady();
    try {
      return openPairing(bytes, code);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  /**
   * A pairing file's expiry, without needing the code.
   *
   * @param {object} options
   * @param {Uint8Array} options.bytes The sealed file's bytes.
   * @returns {Promise<number>} Milliseconds since the epoch.
   */
  async pairingExpiresAt({ bytes }) {
    await this.#ensureReady();
    try {
      return pairingExpiresAt(bytes);
    } catch (err) {
      throw new SvalError(`sval: ${describe(err)}`, err);
    }
  }

  #connectToPromiseWorker() {
    serve(method =>
      typeof this[method] === "function"
        ? (...args) => this[method](...args)
        : undefined
    );
  }
}

new SvalSyncWorker();
