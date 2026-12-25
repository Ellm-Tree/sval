/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The chrome-side face of Sval's sync engine: it owns one worker's lifetime and
 * exposes promises. The engine and all filesystem access live in that worker.
 *
 * One instance is one device: the key and device id supplied at construction
 * are stamped into everything it writes, and the worker behind it holds exactly
 * one document.
 */

import { SvalWorkerClient } from "moz-src:///browser/components/sval/SvalWorkerClient.sys.mjs";
import { noteTree } from "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs";
import { writeJSONAtomic } from "moz-src:///browser/components/sval/SvalJSONFile.sys.mjs";
import { setTimeout, clearTimeout } from "resource://gre/modules/Timer.sys.mjs";
import {
  SvalLog,
  svalLogLevel,
  describeError,
} from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  SvalSharedFolder,
  SHARED_STEP_TIMEOUT_MS,
  folderProblem,
} from "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs";
import { syncableAddress } from "moz-src:///browser/components/sval/SvalSyncableAddress.sys.mjs";
import { toHex } from "moz-src:///browser/components/sval/SvalBytes.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";

const WORKER_URL = "chrome://browser/content/sval/SvalSync.worker.mjs";

/** The operations that write an address into a node's content group. */
const ADDRESS_WRITES = new Set(["addTab", "setContent", "addFavorite"]);

/**
 * `op` with every address it writes marked `local` where `syncableAddress`
 * refuses it, a batch's operations included. The engine
 * stores the mark and never reads an address, so this is the one place a
 * write learns whether it may leave the device.
 *
 * A write that copies an address out of a node already in a document names
 * that node's mark as its own `local`, which is kept: an address another
 * device wrote carries none, and marking it here would let it open with this
 * device's trust. The engine keeps a node's mark itself on a write that
 * sends back the address the node holds.
 *
 * @param {object} op As {@link SvalEngine#mutate} takes it.
 * @returns {object}
 */
function markLocal(op) {
  if (op.kind === "batch") {
    return { ...op, ops: op.ops.map(markLocal) };
  }
  if (
    ADDRESS_WRITES.has(op.kind) &&
    typeof op.url === "string" &&
    typeof op.local !== "boolean"
  ) {
    return { ...op, local: !syncableAddress(op.url) };
  }
  return op;
}

/**
 * The documents whose changes {@link SvalLog.tree} keeps besides the
 * Workspaces: the favorites hold the pins.
 */
const TREE_LOGGED_DOCUMENTS = new Set(["favorites"]);

/** A node id as the engine writes one. */
const NODE_ID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** The fields of an operation that name nodes, as the engine's ops call them. */
const NODE_FIELDS = [
  "id",
  "ids",
  "parent",
  "newParent",
  "before",
  "after",
  "workspace",
  "scope",
];

/**
 * An operation as {@link SvalLog.tree} keeps it: its kind and the node ids
 * it names, and nothing else it carries, which holds names and addresses.
 *
 * @param {object} op As {@link SvalEngine#mutate} takes it.
 * @returns {string}
 */
export function opForLog(op) {
  if (op.kind === "batch") {
    return op.ops.map(opForLog).join("; ");
  }
  const fields = NODE_FIELDS.flatMap(field => {
    const ids = [op[field]]
      .flat()
      .filter(id => typeof id === "string" && NODE_ID.test(id));
    return ids.length ? [`${field}=${ids.join(",")}`] : [];
  });
  return [String(op.kind), ...fields].join(" ");
}

/**
 * The code that asked for a write, as the first frames of `stack` outside
 * this module: `function@File.sys.mjs#line`, by file name alone. A colon
 * after a file name would read as an address to the log file's scrubbing.
 *
 * @param {string} stack An `Error`'s stack.
 * @returns {string}
 */
export function callerForLog(stack) {
  return String(stack)
    .split("\n")
    .map(frame => /^(?:async\*)?([^@]*)@.*\/([^/]+):(\d+):\d+$/.exec(frame))
    .filter(frame => frame && frame[2] !== "SvalEngine.sys.mjs")
    .slice(0, 3)
    .map(([, fn, file, line]) => `${fn || "?"}@${file}#${line}`)
    .join(" < ");
}

/**
 * The node ids of `ids` as {@link SvalLog.tree} keeps them, anything else
 * left out.
 *
 * @param {Array} ids
 * @returns {string}
 */
function idsForLog(ids) {
  return (
    (ids ?? [])
      .filter(id => typeof id === "string" && NODE_ID.test(id))
      .join(",") || "none"
  );
}

/** The most nodes one pass's line in {@link SvalLog.tree} names. */
const PASS_LOG_NODES = 200;

/**
 * Logs what a merge brought into document `doc`: each node it added or
 * changed, with the fact groups written and the device and time each
 * group's stamp names, and each node it removed.
 *
 * @param {string} doc The document's name.
 * @param {string} where `"profile"` or `"folder"`: whose files it merged.
 * @param {object} report The engine's report.
 */
export function logMerge(doc, where, report) {
  const changed = report?.changedIds ?? [];
  const removed = report?.removedIds ?? [];
  const repaired = report?.repairedIds ?? [];
  if (!changed.length && !removed.length && !repaired.length) {
    return;
  }
  const nodes = changed.slice(0, PASS_LOG_NODES).map((id, at) => {
    const groups = (report.written?.[at] ?? []).map(
      ({ group, by, at: stamp }) =>
        `${group}=${by ? by.slice(0, 8) : "?"}@${stamp}`
    );
    return `${id}[${groups.join(" ")}]`;
  });
  const more = changed.length - nodes.length;
  SvalLog.tree(
    [
      `merge ${doc} ${where}:`,
      `changed ${changed.length}`,
      ...nodes,
      ...(more > 0 ? [`and ${more} more`] : []),
      `removed ${removed.length}`,
      ...removed.slice(0, PASS_LOG_NODES),
      ...(repaired.length ? [`repaired ${repaired.join(",")}`] : []),
    ].join(" ")
  );
}

/** Host contract §4: `Key` is 32 raw bytes. */ /** Host contract §4: `Key` is 32 raw bytes. */
const KEY_BYTES = 32;

/**
 * Sval's top directory in a shared folder, and its mark: choosing a folder
 * makes it, and nothing is written into a folder that does not hold it. A
 * mount point that is not mounted is an empty local directory, and a write
 * into it would hide a file under the mount when it returns.
 */
export const TOP_DIR = "sval";

/**
 * The file in an engine's {@link TOP_DIR} that keeps the time this device's first time
 * reading arrived and the documents whose stamps from before it are pulled
 * back. It stays, so a restart between the reading and a
 * document's next pass, in this run or a later one, still pulls that
 * document's stamps back before it publishes.
 */
export const CLOCK_READING_FILE = "clock-reading.json";

/** Where every sync key's documents live in a folder (spec §6.2). */
const WORKSPACES_DIR = `${TOP_DIR}/ws`;

/** Where each device keeps its sealed copy of the sync key. */
const KEYS_DIR = `${TOP_DIR}/keys`;

/**
 * The most a sealed key copy is read to. One is `SvalSecretStore.wrap`'s
 * base64 of an IV, 32 key bytes and a tag, about 80 bytes; anything far
 * larger in `KEYS_DIR` is not one, and is left unread.
 */
const KEY_COPY_MAX_BYTES = 4096;

/**
 * How often a background pass exchanges files with the shared folder. Local
 * saves are not held to it: every pass writes the profile at once (local-copy
 * spec §4.2).
 *
 * A clock, because nothing reachable from chrome notifies on a file
 * appearing: `IOUtils.webidl` exposes no watch call and `dom/chrome-webidl`
 * has no `FileSystemObserver`. A watcher would be late anyway, since a peer's
 * file appears locally when the provider's client fetches it (spec §6.4).
 */
export const SHARED_INTERVAL_MS = 30000;

/**
 * How soon after a shared step that did not reach the folder the next one is
 * due, once. One failed reach is often a blip, and a quick
 * second try tells a blip from an outage in seconds. A second failure in a
 * row is an outage, and the steps go back to {@link SHARED_INTERVAL_MS}.
 */
export const SHARED_RETRY_MS = 5000;

/**
 * How long this device's own file in the shared folder stays unreadable
 * before it is set aside and written afresh: long enough for
 * a cloud client to finish downloading it.
 */
export const OWN_FILE_SET_ASIDE_MS = 10 * 60 * 1000;

/** The helper's reasons for an own entry that it will not move. */
const NOT_SET_ASIDE = new Set(["Symlink", "IsDirectory"]);

/**
 * The one engine this profile's windows share. See {@link SvalEngine.forProfile}.
 *
 * Nothing tears it down. A window closing must not take the profile's document
 * with it, and on macOS the application outlives its windows, so the engine
 * lives for the life of the process.
 */
let sharedEngine = null;

/**
 * An engine whose worker started before this profile's identity was read,
 * which the first {@link SvalEngine.forProfile} takes as the shared engine.
 * See {@link SvalEngine.prestart}.
 */
let prestarted = null;

/** What the constructor takes for an engine with no identity yet. */
const UNIDENTIFIED = Symbol("unidentified");

/**
 * How long the shutdown blocker waits for the last pass before letting the
 * application quit without it.
 *
 * A pass is a directory listing, one read per device and one atomic write, so
 * it normally takes milliseconds. AsyncShutdown crashes the process when a
 * phase is still blocked after `toolkit.asyncshutdown.crash_timeout` (60 s in
 * `modules/libpref/init/all.js`) and warns after 10 s (`DELAY_WARNING_MS` in
 * `AsyncShutdown.sys.mjs`); five seconds stays inside both, and other
 * blockers share the same phase. A pass cut off here loses only that pass: the
 * worker writes through `tmpPath`, so the file on disk is never half-written.
 */
const FINAL_PASS_TIMEOUT_MS = 5000;

/**
 * How long after a change the pass that publishes it runs. Each change that
 * follows starts the wait again, so a page load, a bookmark edit and the
 * history index they touch publish one file.
 */
const PASS_DELAY_MS = 750;

/**
 * The longest a change waits for its pass while later changes keep starting
 * {@link PASS_DELAY_MS} again, as a session restoring many tabs does.
 */
const PASS_DELAY_MAX_MS = 5000;

/**
 * Off, no pass Sval runs on its own is run, a requested one included: the
 * document moves only when someone acts (`app-sval-prefs.js`).
 */
const BACKGROUND_PASSES_PREF = "browser.sval.sync.background.enabled";

/**
 * Whether a window's startup has got past first run, so the sync key is the
 * one this profile keeps. One answer for the process, because the document
 * modules that wait on it are one for the process and outlive the window
 * that started them.
 */
let pastFirstRun = false;

/**
 * Where the profile's shutdown blocker is registered, while it is.
 *
 * `IOUtils.profileBeforeChange` is the barrier `SvalSessionStore` and `JSONFile`
 * use for their last writes: IOUtils' own profile-before-change blocker waits
 * for every client on it, and IOUtils keeps accepting I/O, the worker's
 * included, until profile-before-change-telemetry has finished
 * (`xpcom/ioutils/IOUtils.cpp`, `IOUtilsShutdownBlocker`). Workers are not
 * cancelled until xpcom-shutdown (`dom/workers/RuntimeService.cpp`), so the
 * worker is still there to run the pass.
 */
let shutdownClient = null;

/** The client a test moved the blocker onto, or null for the real one. */
let shutdownClientOverride = null;

/** The blocker's deadline, which a test can shorten. */
let shutdownTimeoutMs = FINAL_PASS_TIMEOUT_MS;

/**
 * The profile's shutdown blocker: one last pass for whatever the shared engine
 * holds that no pass has published.
 *
 * Bounded by {@link shutdownTimeoutMs}, and it never rejects, because
 * AsyncShutdown reports a rejected blocker as an error.
 *
 * @returns {Promise<void>}
 */
async function publishBeforeShutdown() {
  // A barrier drops a blocker once it has run, so there is nothing to remove.
  shutdownClient = null;
  const engine = sharedEngine;
  if (!engine) {
    return;
  }
  let timer = null;
  const deadline = new Promise(resolve => {
    timer = setTimeout(() => resolve(false), shutdownTimeoutMs);
  });
  try {
    const finished = await Promise.race([
      engine.publishBeforeShutdown().then(() => true),
      deadline,
    ]);
    if (!finished) {
      SvalLog.warn(
        `the last sync pass did not finish within ${shutdownTimeoutMs}ms, ` +
          "so the application quit without it"
      );
    }
  } catch (err) {
    SvalLog.warn(`the last sync pass failed: ${describeError(err)}`);
  } finally {
    clearTimeout(timer);
  }
}

/** What the blocker reports if AsyncShutdown ever has to describe it. */
function shutdownState() {
  return {
    hasEngine: !!sharedEngine,
  };
}

/** Registers the profile's shutdown blocker, once. */
function holdShutdown() {
  if (shutdownClient) {
    return;
  }
  try {
    const client = shutdownClientOverride ?? IOUtils.profileBeforeChange;
    client.addBlocker(
      "sval: publishing changes no sync pass has written yet",
      publishBeforeShutdown,
      { fetchState: shutdownState }
    );
    shutdownClient = client;
  } catch (err) {
    // The phase has already finished, which only happens when a window opens
    // during shutdown. There is nothing left to hold.
    SvalLog.warn(`could not hold shutdown: ${describeError(err)}`);
  }
}

/** Removes the profile's shutdown blocker, if it is registered. */
function releaseShutdown() {
  if (!shutdownClient) {
    return;
  }
  shutdownClient.removeBlocker(publishBeforeShutdown);
  shutdownClient = null;
}

/**
 * `value` as a 32-byte key, copied, or a throw saying what was not done.
 *
 * Copied, so nothing outside can change a key a pass in flight is encrypting
 * under.
 *
 * @param {Uint8Array} value
 * @param {string} consequence What did not happen, for the message.
 * @returns {Uint8Array}
 */
function checkedKey(value, consequence) {
  if (
    !ArrayBuffer.isView(value) ||
    value.length !== KEY_BYTES ||
    value.byteLength !== KEY_BYTES
  ) {
    throw new Error(
      `sval: a key is ${KEY_BYTES} bytes, so ${consequence}: ` +
        `${ArrayBuffer.isView(value) ? `${value.byteLength} bytes` : typeof value}`
    );
  }
  return Uint8Array.from(value);
}

/**
 * Set while a request to delete the backups of the Workspaces is unmet
 * (`SvalBackups.forget`), so it outlasts the session that could not meet it.
 */
export const BACKUPS_OWED_PREF = "browser.sval.backups.owed";

/**
 * Whether Forget, Clear Recent History or a page deleted from history has
 * deleted this device's copies from before the move to Loro in the profile
 * and still owes the shared folder's: the next shared step that reaches the
 * folder deletes them, once (`#removeFolderCopiesFromBeforeUpdate`).
 */
export const FOLDER_COPIES_OWED_PREF =
  "browser.sval.sync.beforeUpdateCopiesOwed";

/**
 * Set as Sval quits for a restart that Restore Sync Data From Before the
 * Update asked for and that was granted
 * ({@link SvalEngine#armRestoreFromBeforeUpdate}). The next start runs the
 * restore once, before the profile's first pass, and clears it.
 */
export const RESTORE_REQUESTED_PREF = "browser.sval.sync.restoreRequested";

/**
 * Set when the last Restore Sync Data From Before the Update failed, for
 * the start that ran it to say (`SvalCritical.reportRestoreFromBeforeUpdate`).
 */
export const RESTORE_FAILED_PREF = "browser.sval.sync.restoreFailed";

/**
 * The worker's calls that read or write the own files, which wait for a
 * restore run at start ({@link SvalEngine#restoreAtStart}).
 */
const RESTORE_GATED = new Set([
  "sync",
  "mergeSnapshot",
  "backUpBeforeDelete",
  "restoreBackup",
  "removeBackups",
  "removeBackupsNaming",
  "archiveIdle",
  "archiveNow",
  "importArchived",
  "forgetArchived",
  "archivePeek",
  "markRestored",
]);

/**
 * One instance drives one worker, which holds one document for one device.
 */
export class SvalEngine extends SvalWorkerClient {
  #root;

  /** Encrypts this device's own copy in the profile. */
  #localKey;

  /** Encrypts the shared folder and names its directory, or null for none. */
  #syncKey = null;

  /**
   * Whether this is a candidate ({@link SvalEngine#candidate}), which publishes
   * into the shared folder and never reads or writes the profile.
   */
  #isCandidate = false;

  #deviceId;

  /** The folder devices exchange files through, or null. */
  #sharedRoot = null;

  #sharedStepTimeoutMs = SHARED_STEP_TIMEOUT_MS;
  #sharedIntervalMs = SHARED_INTERVAL_MS;
  #sharedRetryMs = SHARED_RETRY_MS;

  /**
   * How many shared steps in a row have not reached the folder: 0 once one
   * does, and while the folder answers with a fault of its own (too large,
   * or this device's own file unreadable).
   */
  #sharedFailures = 0;

  /**
   * Whether the last shared step never had its turn at the helper ("busy")
   * and so asked the folder nothing (see `#unreachable`).
   */
  #sharedNoTurn = false;

  /**
   * The helper's own reason for the last step that did not reach the folder,
   * such as `"missing"` for a path that is not there; null when it reached.
   * {@link folderProblem} groups the reasons by what a user can do, and a
   * missing path and a folder without Sval's files share its group but have
   * different remedies.
   */
  #sharedCause = null;

  /** The `now` of the last shared step's start, or null when one is due. */
  #sharedLastRun = null;

  /**
   * The shared step in flight, or null: `{ promise, generation, workspace,
   * names, saw }`. `generation` names the folder choice the step was started
   * for. `names` is every document the step exchanges, `workspace` first.
   * `saw` is the change count when the step first asked the worker to merge,
   * and so the newest change it can publish, or null before then.
   */
  #sharedStep = null;

  /**
   * Counts the folder choices, marks and re-keyings made. A step that finds
   * this moved was started for another folder, an unmarked folder or another
   * key, and touches none of the state a choice resets.
   */
  #sharedGeneration = 0;

  /** What the last finished shared step found, or "unknown". */
  #sharedState = "unknown";

  /**
   * Why the last shared step did not reach the folder, as
   * {@link folderProblem} names it; null when it did, or none ran.
   */
  #sharedReason = null;

  /** See {@link addSavedListener} and {@link addSharingListener}. */
  #savedListeners = new Set();
  #sharingListeners = new Set();

  /**
   * The last shared step's per-file problems, by document name, folded into
   * every report for that document until the next step replaces them, so a
   * local pass does not clear a peer's problem from the panel.
   */
  #sharedProblems = new Map();

  /**
   * The corrected time this device's first time reading arrived at, when it
   * arrived in this run, and the documents whose profile pass has pulled
   * back the stamps taken before it. A document publishes
   * nothing before that pass.
   */
  #clampFrom = null;
  #clamped = new Set();
  #stopFirstReading = null;
  /** {@link CLOCK_READING_FILE} read into the two above, once. */
  #clampLoaded = null;
  /** The last write of {@link CLOCK_READING_FILE}, which the next follows. */
  #clampWritten = Promise.resolve();

  /**
   * The monotonic time of the first shared step that found each document's
   * own file in the folder unreadable, by document name, until a step reads
   * it or it is set aside. Monotonic, so a wall clock moved never cuts the
   * wait short. In memory only: a restart gives the file its full
   * `OWN_FILE_SET_ASIDE_MS` again.
   */
  #ownUnreadSince = new Map();

  /**
   * Visits the last shared step merged into each extra document, by name,
   * handed to that document's listener with the profile pass that follows
   * (history-sync spec §4.1). The step merges peers' files; the profile pass
   * after it finds the visits already there and reports none.
   */
  #sharedArrivals = new Map();

  /**
   * The SHA-256 of each shared-folder file the worker holds from its last
   * merge of each document, by document name and then file name. A step
   * names them to the helper, which copies only the files that differ.
   */
  #sharedHeld = new Map();

  #sharedListeners = new Set();

  /**
   * Extra documents (settings-sync spec §4.1), by name, each with the
   * listener that hears its profile passes. Every `sync` runs them all, after
   * the document it was asked for.
   */
  #extraDocuments = new Map();

  /**
   * The last open, local write or removal asked for each extra document, by
   * name, settled whatever its outcome. Each changes what the worker holds and
   * then what `#extraDocuments` lists, across awaits, so the next for the same
   * name starts once it has settled: two that overlapped would leave a
   * document listed that the worker has let go, or one the worker holds that
   * nothing lists.
   */
  #documentTurns = new Map();

  /**
   * The extra documents whose changes this device records for a timer
   * that archives or deletes data, besides the tree: the Archive (spec
   * §5.3, host contract §10).
   */
  #timed = new Set();

  /**
   * {@link SvalClock.timerNow} for a pass of `workspace`, when it is the
   * tree or a timed document: the pass brings this device's record of the
   * document up to it. Undefined otherwise, and while that has no time, so
   * nothing is recorded before it has.
   *
   * @param {string} workspace The document name.
   * @returns {number|undefined}
   */
  #timerNowFor(workspace) {
    // A name the worker holds no document for is the tree's.
    if (this.hasDocument(workspace) && !this.#timed.has(workspace)) {
      return undefined;
    }
    return SvalClock.timerNow() ?? undefined;
  }

  /**
   * What every pass hands the engine for trimming a document's files:
   * {@link SvalClock.timerNow}, undefined until it has a time, and whether
   * this device exchanges files through a shared folder.
   *
   * @returns {object} `{ timerNow, sharedFolder }`.
   */
  #trimInputs() {
    return {
      timerNow: SvalClock.timerNow() ?? undefined,
      sharedFolder: !!this.#sharedRoot && this.#sharedRoot !== this.#root,
    };
  }

  /**
   * The least time between two of this device's writes of an extra document
   * to the shared folder, by name (history-sync spec §4.1). Providers upload
   * a whole file on every write, and every peer downloads it, so a large
   * document written for each small change costs that much every step.
   * Steps still merge it every time.
   */
  #publishEvery = new Map();

  /** When a shared step last wrote each document of `#publishEvery`. */
  #publishedAt = new Map();

  /**
   * Documents of `#publishEvery` that a step writes regardless, each with
   * the change count when that was asked: a step whose merge held that
   * change satisfies it.
   */
  #publishNow = new Map();

  /** What `addPassListener` was given. */
  #passListeners = new Set();

  /** What `addPeerRemovalListener` was given. */
  #peerRemovalListeners = new Set();

  /** What `addDocumentListener` was given, by document name. */
  #documentListeners = new Map();

  /** What `addFailureListener` was given. */
  #failureListeners = new Set();

  /** The documents `sync` has been asked for. */
  #synced = new Set();

  /** The documents a pass has read off disk into the worker. */
  #read = new Set();

  /** The level last sent to the worker, so it is sent only when it moves. */
  #logLevel = null;

  /**
   * Counts local changes made to any document, and the count the last
   * completed pass had seen. They differ while something is in memory only.
   * A pass runs every document, so one pair covers them all.
   */
  #changes = 0;
  #publishedChanges = 0;

  /**
   * The document other than an extra one that the last pass synced: the tree,
   * which is what a final pass syncs.
   */
  #lastDocument = null;

  /** Set by `terminate`; a terminated engine runs no further final pass. */
  #terminated = false;

  /**
   * A restore of the sync data from before the update run at start
   * ({@link restoreAtStart}). While it runs, every worker call that reads or
   * writes the own files waits for it ({@link RESTORE_GATED}), so no
   * document is loaded, and none written, until the profile is what the
   * restore leaves.
   */
  #restoredAtStart = null;

  /** {@link restoredAtStart}'s restore while it runs, then null. */
  #restoreGate = null;

  /** Work a closing window handed over for the shutdown blocker to await. */
  #pendingFlushes = new Set();

  /**
   * The one timer that runs the passes nobody waits for, or null: set for
   * the earlier of the pass a change asked for and the next shared step.
   */
  #clockTimer = null;

  /**
   * When the pass a change asked for runs, on the monotonic clock, or null
   * while none waits, and the latest a later change may move it to.
   */
  #changeDue = null;
  #changeDueBy = null;

  /** Whether the pass a change asked for runs with nothing unpublished. */
  #passAlways = false;

  /**
   * The earliest the clock runs for the shared folder alone, on the
   * monotonic clock: {@link SHARED_RETRY_MS} after a run for the folder
   * that completed no pass, or any run whose pass failed. A pass that fails,
   * or one the pref holds back, leaves the step as due as it was, and would
   * otherwise run again at once, for ever.
   */
  #idleNotBefore = 0;

  /** What `addFlusher` was given. */
  #flushers = new Set();

  /** How many runs of the clock are in flight ({@link #runClock}). */
  #clockRuns = 0;

  /** {@link PASS_DELAY_MS} and {@link PASS_DELAY_MAX_MS}; a test shortens them. */
  #passDelayMs = PASS_DELAY_MS;
  #passDelayMaxMs = PASS_DELAY_MAX_MS;

  /** The monotonic clock, in milliseconds from any origin. */
  #monotonic = () => ChromeUtils.now();

  /**
   * `settings()` answers by document name, while no change or pass has been
   * posted since: every listener of one pass reads the document once.
   */
  #settingsRead = new Map();

  /**
   * The engine every window of this profile uses.
   *
   * One profile is one device, and one device is one document. A second
   * instance for the same device loses data. Two instances write the same
   * file, and `merge` does not let an own file delete anything (`own_file` in
   * `engine/src/merge.rs` skips the absence rule, because a file this
   * device wrote can only be stale relative to this device). A tab closed in
   * one window stays in the other window's document, which republishes it, and
   * the close is undone on every device. Tearing a workspace off into its own
   * window (spec §10.7) makes two windows ordinary.
   *
   * The shared folder is a per-profile setting (local-copy spec §4.1), so a
   * window asking for a different one means the profile's choice changed,
   * which is `setSharedRoot`. The local root is the profile and does not
   * change.
   *
   * The keys and `deviceId` on a second call are ignored. Every window reads
   * them from `SvalIdentity`, and joining another device's sync key goes
   * through `useSyncKey` on this instance (`SvalKeyJoin`). Re-keying here
   * would be a second, silent path to the operation §6.6 makes deliberate.
   *
   * @param {object} identity
   * @param {string} identity.root As the constructor takes.
   * @param {string|null} [identity.sharedRoot] As the constructor takes.
   * @param {Uint8Array} identity.localKey As the constructor takes.
   * @param {Uint8Array|null} [identity.syncKey] As the constructor takes.
   * @param {Uint8Array} [identity.keyBytes] As the constructor takes.
   * @param {Uint8Array} identity.deviceId As the constructor takes.
   * @returns {SvalEngine} the shared engine.
   */
  static forProfile({
    root,
    sharedRoot = null,
    keyBytes = null,
    localKey = keyBytes,
    syncKey = keyBytes,
    deviceId,
  }) {
    if (!sharedEngine) {
      const identity = { root, sharedRoot, localKey, syncKey, deviceId };
      if (prestarted) {
        prestarted.#identify(identity);
        sharedEngine = prestarted;
        prestarted = null;
      } else {
        sharedEngine = new SvalEngine(identity);
      }
      // Before anything asks for a pass: each pass waits for it.
      if (SvalEngine.takeRestoreRequest()) {
        sharedEngine.restoreAtStart();
      }
    } else if (sharedEngine.sharedRoot !== sharedRoot) {
      sharedEngine.setSharedRoot(sharedRoot);
    }
    // Here, beside the one engine per profile, so a profile holds shutdown
    // once however many windows it opens.
    holdShutdown();
    return sharedEngine;
  }

  /**
   * Starts the worker and loads the engine into it, for the first
   * {@link SvalEngine.forProfile} to take.
   *
   * A window reads the profile's keys before it can make the engine, and the
   * worker takes no identity of its own: every call carries the keys and
   * device id it needs. Started as the first window's panel starts, the
   * worker's start and the engine's load run alongside the key reads instead
   * of after them.
   */
  static prestart() {
    if (sharedEngine || prestarted) {
      return;
    }
    prestarted = new SvalEngine(UNIDENTIFIED);
    // A failed load is retried by the first call that needs the engine, and
    // reported there.
    prestarted.post("warm").catch(err => {
      SvalLog.debug(`the engine did not load early: ${SvalLog.errorName(err)}`);
    });
  }

  /**
   * The engine {@link SvalEngine.forProfile} answers with, or null before the
   * first window starts one.
   *
   * @returns {SvalEngine|null}
   */
  static get sharedInstance() {
    return sharedEngine;
  }

  /**
   * Whether a window's startup has got past first run, so a document module
   * may begin (see {@link pastFirstRun}).
   *
   * @returns {boolean}
   */
  static get pastFirstRun() {
    return pastFirstRun;
  }

  static set pastFirstRun(value) {
    const was = pastFirstRun;
    pastFirstRun = value === true;
    // The document modules waiting on it begin at the next pass, which an
    // idle device would otherwise never run.
    if (pastFirstRun && !was) {
      sharedEngine?.#passSoon({ always: true });
    }
  }

  /**
   * Makes `engine` the one {@link SvalEngine.forProfile} answers with.
   *
   * For a test that drives more than one window over a document of its own.
   * Without it the second window would be handed the engine the harness's
   * startup built, pointed at the profile folder, and the two windows would
   * show different trees.
   *
   * @param {SvalEngine|null} engine The engine to share, or null to forget.
   */
  static setSharedInstance(engine) {
    const was = sharedEngine;
    sharedEngine = engine;
    // The clock is the profile's engine's alone.
    was?.#setClock();
    engine?.#setClock();
    if (engine) {
      holdShutdown();
    } else {
      releaseShutdown();
    }
  }

  /**
   * Moves the profile's shutdown blocker onto `client`.
   *
   * For a test, which passes an `AsyncShutdown.Barrier`'s client and triggers
   * the blocker with `wait()`, the way `JSONFile`'s tests use `finalizeAt`.
   *
   * @param {object|null} client An `nsIAsyncShutdownClient`, or null for
   *   `IOUtils.profileBeforeChange`.
   * @param {object} [options]
   * @param {number} [options.timeoutMs] The blocker's deadline.
   */
  static setShutdownClient(client, { timeoutMs = FINAL_PASS_TIMEOUT_MS } = {}) {
    releaseShutdown();
    shutdownClientOverride = client;
    shutdownTimeoutMs = timeoutMs;
    if (sharedEngine) {
      holdShutdown();
    }
  }

  /**
   * @param {object|symbol} identity This device and its folders, as
   *   `#identify` takes, or `UNIDENTIFIED` for `prestart`.
   */
  constructor(identity) {
    super(WORKER_URL);
    this.#stopFirstReading = SvalClock.onFirstReading(at => {
      // A candidate publishes the profile engine's document, which that
      // engine pulls back.
      if (this.#isCandidate) {
        return;
      }
      this.#clampFrom = at;
      this.#clamped.clear();
      // An engine started before the profile's keys are read has no folder
      // to write to yet, and `#identify` writes the reading once it has one.
      if (this.#root !== undefined) {
        this.#saveReading();
      }
    });

    if (identity !== UNIDENTIFIED) {
      this.#identify(identity);
    }
  }

  /**
   * Sets which device and folders this engine works for.
   *
   * @param {object} identity
   * @param {string} identity.root This device's own location: the profile in
   *   production (local-copy spec §4.1), a folder of a test's own otherwise.
   * @param {string|null} [identity.sharedRoot] The folder devices exchange
   *   files through, or null for none.
   * @param {number} [identity.sharedStepTimeoutMs] How long a shared step may
   *   take. A test shortens it.
   * @param {number} [identity.sharedIntervalMs] How often a background pass
   *   runs a shared step.
   * @param {number} [identity.sharedRetryMs] How soon a background pass runs
   *   a shared step again after one that did not reach the folder.
   * @param {number} [identity.passDelayMs] {@link PASS_DELAY_MS}.
   * @param {number} [identity.passDelayMaxMs] {@link PASS_DELAY_MAX_MS}.
   * @param {Function} [identity.monotonic] The monotonic clock, in
   *   milliseconds from any origin. A test moves it by hand.
   * @param {Uint8Array} identity.localKey The 32 bytes this device's own copy
   *   is encrypted under.
   * @param {Uint8Array|null} [identity.syncKey] The 32 bytes the shared folder
   *   is encrypted under, or null on a device with none, which shares nowhere.
   * @param {Uint8Array} [identity.keyBytes] One key for both, in place of
   *   `localKey` and `syncKey`: a test of the engine alone has no reason to
   *   tell them apart.
   * @param {Uint8Array} identity.deviceId This device's 16 bytes.
   */
  #identify({
    root,
    sharedRoot = null,
    sharedStepTimeoutMs = SHARED_STEP_TIMEOUT_MS,
    sharedIntervalMs = SHARED_INTERVAL_MS,
    sharedRetryMs = SHARED_RETRY_MS,
    passDelayMs = PASS_DELAY_MS,
    passDelayMaxMs = PASS_DELAY_MAX_MS,
    monotonic = () => ChromeUtils.now(),
    keyBytes = null,
    localKey = keyBytes,
    syncKey = keyBytes,
    deviceId,
  }) {
    this.#root = root;
    this.#monotonic = monotonic;
    this.#passDelayMs = passDelayMs;
    this.#passDelayMaxMs = passDelayMaxMs;
    this.#sharedRoot = sharedRoot;
    this.#sharedStepTimeoutMs = sharedStepTimeoutMs;
    this.#sharedIntervalMs = sharedIntervalMs;
    this.#sharedRetryMs = sharedRetryMs;
    this.#localKey = checkedKey(localKey, "this engine was not made");
    this.#syncKey =
      syncKey === null ? null : checkedKey(syncKey, "this engine was not made");
    this.#deviceId = deviceId;
    if (this.#clampFrom !== null && !this.#isCandidate) {
      this.#saveReading();
    }
  }

  /**
   * Reads {@link CLOCK_READING_FILE} once. A first reading heard in this run
   * stands over the file's.
   *
   * @returns {Promise<void>}
   */
  #clampState() {
    this.#clampLoaded ??= this.#isCandidate
      ? Promise.resolve()
      : IOUtils.readJSON(
          PathUtils.join(this.#root, TOP_DIR, CLOCK_READING_FILE)
        ).then(
          ({ from, clamped }) => {
            if (this.#clampFrom === null && Number.isFinite(from)) {
              this.#clampFrom = from;
              this.#clamped = new Set(Array.isArray(clamped) ? clamped : []);
            }
          },
          err => {
            if (err?.name !== "NotFoundError") {
              SvalLog.warn(
                `the time reading's file did not read: ${describeError(err)}`
              );
            }
          }
        );
    return this.#clampLoaded;
  }

  /** Writes a first reading's file, which nothing awaits, so a failure warns. */
  #saveReading() {
    this.#saveClampState().catch(err =>
      SvalLog.warn(
        `the time reading's file did not write: ${describeError(err)}`
      )
    );
  }

  /**
   * Writes {@link CLOCK_READING_FILE} after any write before it.
   *
   * @returns {Promise<void>}
   */
  #saveClampState() {
    const state = { from: this.#clampFrom, clamped: [...this.#clamped] };
    const path = PathUtils.join(this.#root, TOP_DIR, CLOCK_READING_FILE);
    this.#clampWritten = this.#clampWritten
      .catch(() => {})
      .then(async () => {
        await IOUtils.makeDirectory(PathUtils.parent(path));
        await writeJSONAtomic(path, state);
      });
    return this.#clampWritten;
  }

  /**
   * Waits until `document` may be published as far as the clock goes: once
   * a reading exists, the profile pass that pulls back the stamps taken
   * before it has run. A pairing publishes this engine's
   * document through a candidate, so it calls this first.
   *
   * @param {string} document The document name.
   * @returns {Promise<void>}
   */
  async settleClock(document) {
    await this.#clampState();
    if (this.#clampFrom !== null && !this.#clamped.has(document)) {
      await this.sync(document, SvalClock.now(), { shared: "skip" });
    }
  }

  /**
   * Every call into the worker, with Sval's log level carried in front of it
   * whenever the pref has moved.
   *
   * `maxLogLevelPref` is inert off the main thread (see `SvalLog.sys.mjs` and
   * the worker's own `SvalLog`), so the level is pushed. Pushing it here keeps
   * the worker lazy, since `BasePromiseWorker` starts one only when something
   * posts.
   *
   * @param {...*} args As `BasePromiseWorker.post`.
   * @returns {Promise<*>} what the worker answered.
   */
  post(...args) {
    const level = svalLogLevel();
    if (level !== this.#logLevel) {
      this.#logLevel = level;
      // Unawaited, and its failure is its own: the queue is ordered, so the
      // level is in place before `args` runs either way.
      super.post("setLogLevel", [level]).catch(err => {
        SvalLog.debug(
          `the worker would not take a log level: ${describeError(err)}`
        );
      });
    }
    if (this.#restoreGate && RESTORE_GATED.has(args[0])) {
      return this.#restoreGate.then(() => super.post(...args));
    }
    return super.post(...args);
  }

  /** This device's own location, which every pass writes first. */
  get root() {
    return this.#root;
  }

  /** Whether {@link SvalEngine#terminate} has stopped this engine. */
  get terminated() {
    return this.#terminated;
  }

  /** The folder devices exchange files through, or null. */
  get sharedRoot() {
    return this.#sharedRoot;
  }

  /**
   * How long a shared step may take, from the next request on. A test waits
   * out a short limit on a hang and gives the steps it needs to succeed the
   * full one, because a real helper on a loaded machine can take longer than
   * the short limit just to start.
   *
   * @param {number} ms The limit.
   */
  set sharedStepTimeoutMs(ms) {
    this.#sharedStepTimeoutMs = ms;
  }

  /**
   * Makes `path` the folder this device exchanges files through, or stops
   * sharing when it is null. The next shared step is due at once.
   *
   * Nothing moves and nothing is removed. The document stays in memory and in
   * the profile, and the next step that reaches `path` publishes there
   * (local-copy spec §4.5), once it holds {@link TOP_DIR}
   * ({@link SvalEngine#markSharedRoot}).
   *
   * @param {string|null} path An absolute path, or null.
   */
  setSharedRoot(path) {
    if (path !== null && (typeof path !== "string" || !path)) {
      throw new Error(
        `sval: a shared folder is an absolute path or null, got ${JSON.stringify(path)}`
      );
    }
    this.#sharedGeneration++;
    this.#sharedRoot = path;
    this.#sharedLastRun = null;
    this.#sharedState = "unknown";
    this.#sharedReason = null;
    this.#sharedFailures = 0;
    this.#sharedNoTurn = false;
    this.#sharedCause = null;
    this.#sharedProblems.clear();
    this.#ownUnreadSince.clear();
    if (path === null) {
      // No helper lives on for a folder the user no longer shares.
      SvalSharedFolder.release();
    }
    this.#setClock();
    this.#call(this.#sharingListeners);
  }

  /**
   * Makes {@link TOP_DIR} in the shared folder: the user has said this is the
   * folder, so what is there is the folder and not an empty mount point. Once
   * it is made, a step that began before is about the folder without it, and
   * the next shared step is due at once.
   *
   * @returns {Promise<object>} `{ reachable: true }`, or the helper's
   *   unreachable answer. Without a shared folder, `{ reachable: false,
   *   reason: "missing" }`.
   */
  async markSharedRoot() {
    if (!this.#sharedRoot) {
      return { reachable: false, reason: "missing" };
    }
    const answer = await SvalSharedFolder.makeDir({
      root: this.#sharedRoot,
      path: TOP_DIR,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
    });
    if (answer.reachable) {
      this.#sharedGeneration++;
      this.#sharedLastRun = null;
    }
    return answer;
  }

  /**
   * Calls `fn(report)` with the report of every shared step that finishes.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addSharedListener(fn) {
    this.#sharedListeners.add(fn);
    return () => this.#sharedListeners.delete(fn);
  }

  /**
   * Calls `fn(report)` when any pass finishes. Every window of a profile
   * shares this engine and its one document, so a pass brings in what every
   * window would have, and each window draws it from here, the window that
   * ran it included.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addPassListener(fn) {
    this.#passListeners.add(fn);
    return () => this.#passListeners.delete(fn);
  }

  /**
   * Calls `fn()` each time this device's copies have been saved in the
   * profile, before a pass goes on to the shared folder, which can take as
   * long as the folder does.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addSavedListener(fn) {
    this.#savedListeners.add(fn);
    return () => this.#savedListeners.delete(fn);
  }

  /**
   * Calls `fn()` when the shared folder or the sync key has changed.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addSharingListener(fn) {
    this.#sharingListeners.add(fn);
    return () => this.#sharingListeners.delete(fn);
  }

  /** @param {Set<Function>} listeners Each called with nothing. */
  #call(listeners) {
    for (const fn of listeners) {
      try {
        fn();
      } catch (err) {
        SvalLog.warn(`an engine listener failed: ${describeError(err)}`);
      }
    }
  }

  /**
   * Calls `fn(ids)` with the nodes a merge has just taken out of any
   * document because another device deleted them, the moment the worker
   * answers. The worker answers in order, so no read that shows the nodes
   * gone reaches this thread first, and a listener acts before anything can
   * draw their absence. A pass's own report comes later, after the
   * profile write and the other documents.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addPeerRemovalListener(fn) {
    this.#peerRemovalListeners.add(fn);
    return () => this.#peerRemovalListeners.delete(fn);
  }

  /**
   * Hands `ids` to each `addPeerRemovalListener` listener, none of which
   * may fail the merge.
   *
   * @param {string[]|undefined} ids
   */
  #heardPeerRemovals(ids) {
    if (!ids?.length) {
      return;
    }
    for (const fn of this.#peerRemovalListeners) {
      try {
        fn(ids);
      } catch (err) {
        SvalLog.warn(`a peer removal listener failed: ${describeError(err)}`);
      }
    }
  }

  /**
   * Calls `fn(report)` after every profile pass that runs extra document
   * `name`, with that document's report, as the listener `addDocument`
   * registered hears it. For a module that reads the document and needs to
   * know when a pass brought in something new (`changedIds`, `removedIds`).
   *
   * @param {string} name The document name.
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addDocumentListener(name, fn) {
    let listeners = this.#documentListeners.get(name);
    if (!listeners) {
      listeners = new Set();
      this.#documentListeners.set(name, listeners);
    }
    listeners.add(fn);
    return () => listeners.delete(fn);
  }

  /**
   * Calls `fn(err, now)` when a pass that ran fails to read or write
   * this device's copy in the profile, with the error the pass rejects with,
   * and the `now` the caller of `sync` passed: every window hears of a pass
   * that failed, whoever ran it. A pass whose
   * shared step throws rejects too, unheard: it fails after this call's own
   * profile pass saved the copy, and only a failing profile copy loses work
   * (messages spec §4). A lasting disk fault fails that first profile pass
   * on the next call, which is heard.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addFailureListener(fn) {
    this.#failureListeners.add(fn);
    return () => this.#failureListeners.delete(fn);
  }

  /**
   * An engine for this device that publishes under `keyBytes` and never
   * touches the profile: the candidate a join merges the other document into
   * and publishes through (`SvalKeyJoin`). It starts empty, with a worker of
   * its own, so nothing it merges can reach this engine's document; it is
   * dropped with `terminate` once the join is decided.
   *
   * It writes this device's own file under `keyBytes`'s directory, which this
   * engine does not write until it is moved onto that key, so the two never
   * write one file. The device id is this device's (spec §6.7): every
   * watermark the other document's devices keep for it is keyed on it.
   *
   * @param {Uint8Array} keyBytes The key to publish under.
   * @returns {SvalEngine}
   */
  candidate(keyBytes) {
    const engine = new SvalEngine({
      root: this.#root,
      sharedRoot: this.#sharedRoot,
      sharedStepTimeoutMs: this.#sharedStepTimeoutMs,
      sharedIntervalMs: this.#sharedIntervalMs,
      sharedRetryMs: this.#sharedRetryMs,
      localKey: this.#localKey,
      syncKey: keyBytes,
      deviceId: this.#deviceId,
    });
    engine.#isCandidate = true;
    return engine;
  }

  /**
   * The sync key the shared folder is read and written under, or null. A
   * copy: what a failed pairing puts the engine back on is the key it was
   * using, which the store may not be able to answer with.
   *
   * @returns {Uint8Array|null}
   */
  get syncKey() {
    return this.#syncKey === null ? null : Uint8Array.from(this.#syncKey);
  }

  /**
   * The directories in `root`'s `sval/ws/` that are not this device's: another
   * sync key's workspaces (key-storage spec, "Becoming a syncing device"). A
   * device with no sync key owns none, so every directory there is another's,
   * and nothing in them is read.
   *
   * A device with a key owns the directories of the documents it has loaded
   * under that key, of the documents `names` lists, and every directory that
   * holds its own file. The third covers the documents it published and has
   * not loaded since: a history week it let go of, or the Favorites and
   * history documents of a launch that has not started syncing them yet. A
   * document a peer published and this device never wrote is found by its
   * name, which only the caller knows, or else by reading its files: a
   * directory counts as another key's only when a file there will not open
   * with this key and none will.
   *
   * @param {string} [root] The folder to look in; the shared folder if
   *   omitted.
   * @param {Iterable<string>} [names] More documents of this key, as
   *   {@link workspaceDirsOf} takes them.
   * @returns {Promise<string[]|null>} the names, or null when the folder did
   *   not answer.
   */
  async otherWorkspaces(root = this.#sharedRoot, names = []) {
    if (!root) {
      return [];
    }
    let ours = new Set();
    let mine = null;
    if (this.#syncKey) {
      ours = new Set(await this.workspaceDirsOf(this.#syncKey, names));
      // This device's file is named for the device alone, whatever the
      // document, so any name answers what it is called.
      ({ mine } = await this.post("layout", [
        {
          workspace: WORKSPACES_DIR,
          keyBytes: this.#syncKey,
          deviceId: this.#deviceId,
        },
      ]));
    }
    const listed = await SvalSharedFolder.listNames({
      root,
      path: WORKSPACES_DIR,
      holding: mine,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
    });
    if (!listed?.reachable) {
      return null;
    }
    for (const name of listed.holding ?? []) {
      ours.add(name);
    }
    const unknown = listed.names.filter(name => !ours.has(name));
    if (!this.#syncKey || !unknown.length) {
      return unknown;
    }
    // A peer on this key publishes documents this build never opens, such
    // as a newer build's, so a name it cannot account for is read before it
    // counts as another key's.
    const others = [];
    const read = await SvalSharedFolder.readDirs({
      root,
      requireTop: null,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
      dirs: unknown.map(name => ({
        path: `${WORKSPACES_DIR}/${name}`,
        // Every file: a device's `.json` or `.loro` file answers which key
        // the directory is under (`sealedWith`).
        suffix: "",
        mine: null,
      })),
      consume: async ({ dirs, first }) => {
        for (const [offset, { entries = [] }] of dirs.entries()) {
          const name = unknown[first + offset];
          if (
            await this.post("isOtherKeysDir", [
              {
                keyBytes: this.#syncKey,
                dir: `${WORKSPACES_DIR}/${name}`,
                entries,
              },
            ])
          ) {
            others.push(name);
          }
        }
        return { reachable: true };
      },
    });
    return read.reachable ? others : null;
  }

  /**
   * Writes this device's sealed copy of the sync key into `root`'s
   * `sval/keys/`, where Sval installed again for the same user finds it
   * (key-storage spec, "Installing again"). Only this user's system secret
   * opens it. The folder is the caller's: sealing the key takes long enough
   * for the user to choose another folder meanwhile.
   *
   * @param {string} sealed What `SvalSecretStore.wrap` gave.
   * @param {string} root The shared folder the copy is for.
   * @returns {Promise<boolean>} whether it was written.
   */
  async publishKeyCopy(sealed, root) {
    const answer = await SvalSharedFolder.writeFile({
      root,
      path: `${KEYS_DIR}/${toHex(this.#deviceId)}.key`,
      bytes: new TextEncoder().encode(sealed),
      requireTop: TOP_DIR,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
    });
    return answer?.reachable === true;
  }

  /**
   * Every sealed copy of a sync key in `root`'s `sval/keys/`: this user's own
   * among them, if Sval ran here before, and other devices' that this machine
   * cannot open.
   *
   * @param {string} root The folder.
   * @returns {Promise<string[]|null>} the sealed copies, or null when the
   *   folder did not answer.
   */
  async keyCopies(root) {
    const read = await SvalSharedFolder.readDir({
      root,
      path: KEYS_DIR,
      suffix: ".key",
      mine: `${toHex(this.#deviceId)}.key`,
      maxBytes: KEY_COPY_MAX_BYTES,
      requireTop: null,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
    });
    if (!read?.reachable) {
      return null;
    }
    return read.entries.map(entry =>
      new TextDecoder().decode(
        ChromeUtils.base64URLDecode(entry.data, { padding: "require" })
      )
    );
  }

  /**
   * Whether `keyBytes` names a directory in the shared folder: whether a key
   * typed from a backup belongs to the workspaces there.
   *
   * @param {Uint8Array} keyBytes
   * @param {string} workspace The tree document's name.
   * @param {string} [root] The folder; the shared folder if omitted.
   * @returns {Promise<boolean|null>} the answer, or null when the folder did
   *   not answer.
   */
  async opensWorkspacesHere(keyBytes, workspace, root = this.#sharedRoot) {
    if (!root) {
      return false;
    }
    const { prefix } = await this.post("layout", [
      { workspace, keyBytes, deviceId: this.#deviceId },
    ]);
    const answer = await SvalSharedFolder.exists({
      root,
      path: prefix,
      requireTop: TOP_DIR,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
    });
    return answer?.reachable ? answer.exists : null;
  }

  /**
   * The directories `keyBytes` names in the shared folder's `sval/ws/`, one
   * per document: what an old sync key could still read once this device has
   * started over with a new one (key-storage spec, "Starting over with a new
   * sync key"). Names only, which are not secret.
   *
   * A directory is named by the key and the document's name together, so
   * only a document named here is found: every one this engine has loaded,
   * and `names`, the documents the caller knows of that may not be loaded.
   * A name the key never published answers a directory that is not there,
   * which {@link removeWorkspaceDirs} counts as removed.
   *
   * @param {Uint8Array} keyBytes The key replaced.
   * @param {Iterable<string>} [names] More document names.
   * @returns {Promise<string[]>}
   */
  async workspaceDirsOf(keyBytes, names = []) {
    const all = new Set([
      ...this.#synced,
      ...this.#extraDocuments.keys(),
      ...names,
    ]);
    const dirs = new Set();
    for (const workspace of all) {
      const { prefix } = await this.post("layout", [
        { workspace, keyBytes, deviceId: this.#deviceId },
      ]);
      dirs.add(prefix.split("/").pop());
    }
    return [...dirs];
  }

  /**
   * Removes `dirs`, directories in the shared folder's `sval/ws/`.
   *
   * @param {string[]} dirs
   * @returns {Promise<string[]>} the ones still there.
   */
  async removeWorkspaceDirs(dirs) {
    if (!this.#sharedRoot) {
      return dirs;
    }
    const left = [];
    for (const dir of dirs) {
      const answer = await SvalSharedFolder.removeDir({
        root: this.#sharedRoot,
        path: `${WORKSPACES_DIR}/${dir}`,
        deadline: Date.now() + this.#sharedStepTimeoutMs,
      }).catch(() => null);
      if (answer?.reachable !== true || answer.removed !== true) {
        left.push(dir);
      }
    }
    return left;
  }

  /**
   * Starts sharing under `keyBytes` with the document as it is: a key this
   * device was already using, read again after the store would not answer,
   * one just made for a folder this device is setting up, or one a join has
   * published under and stored (`SvalKeyJoin`). The next pass merges what the
   * key's directory holds into this document. A shared step in flight under
   * the old key stops at its next await and writes nothing.
   *
   * @param {Uint8Array} keyBytes
   */
  useSyncKey(keyBytes) {
    this.#syncKey = checkedKey(keyBytes, "this engine did not take it");
    this.#sharedGeneration++;
    this.#sharedLastRun = null;
    this.#ownUnreadSince.clear();
    this.#setClock();
    this.#call(this.#sharingListeners);
  }

  /**
   * Removes each workspace among `ids` that is still untouched
   * (`isUntouchedWorkspace`), with what is in it, in one step: a join leaves a
   * device's untouched first workspace behind, and one the user has
   * touched since is theirs to keep.
   *
   * A workspace a window shows hands its tabs to the workspace `landing`
   * names, where the window goes once it is gone
   * (`SvalWindowWorkspace.resolve`), so the Settings tab a join started from
   * stays open. That workspace is in the folder `keyBytes` names, which is
   * read and merged in the same step, before the key changes, so no pass
   * publishes the workspace left behind. A folder that does not read leaves
   * the workspace behind with its tabs.
   *
   * @param {string[]} ids What a join's candidate left out
   *   (`withoutUntouchedWorkspaces`).
   * @param {object} [options]
   * @param {object} [options.landing] Workspace id to the workspace id its
   *   tabs move to.
   * @param {Uint8Array} [options.keyBytes] The joined key.
   * @param {string} [options.workspace] The tree's document name.
   */
  async leaveUntouched(
    ids,
    { landing = {}, keyBytes = null, workspace = null } = {}
  ) {
    this.#changed();
    SvalLog.tree(
      `leave untouched workspaces: ${idsForLog(ids)} from ${callerForLog(new Error().stack)}`
    );
    if (
      !keyBytes ||
      !workspace ||
      !Object.keys(landing).length ||
      !this.#sharedRoot
    ) {
      return this.post("leaveUntouched", [{ ids }]);
    }
    const now = SvalClock.now();
    const identity = {
      workspace,
      keyBytes,
      deviceId: this.#deviceId,
    };
    const layout = await this.post("layout", [identity]);
    const read = await SvalSharedFolder.readDirs({
      root: this.#sharedRoot,
      dirs: [
        {
          path: layout.prefix,
          suffix: layout.suffix,
          mine: layout.mine,
          moved: layout.moved,
        },
      ],
      requireTop: layout.top,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
      consume: async ({ dirs: [listed] }) => ({
        reachable: true,
        report: await this.post("leaveUntouched", [
          {
            ids,
            landing,
            snapshot: {
              ...identity,
              now,
              paths: listed.entries.map(
                entry => `${layout.prefix}/${entry.name}`
              ),
              files: listed.entries.map(entry => entry.file),
              unreadable: listed.unreadable.map(file => ({
                path: `${layout.prefix}/${file.name}`,
                own: layout.own.includes(file.name),
                reason: file.reason,
              })),
            },
          },
        ]),
      }),
    }).catch(err => ({ reachable: false, reason: describeError(err) }));
    if (!read.reachable) {
      SvalLog.warn(
        `could not move the tabs of the workspaces left behind, so they close: ${read.reason}`
      );
      return this.post("leaveUntouched", [{ ids }]);
    }
    this.#heardPeerRemovals(read.report?.removedIds);
    SvalClock.atLeast(read.report?.ownWatermark ?? 0);
    return undefined;
  }

  /**
   * Replaces the document this worker holds with the one `json` describes.
   *
   * `json` must be a `treeJson` result: the engine's own serialisation, which
   * its deserialiser reads back whole.
   *
   * @param {string} json A full document, as `treeJson` returns it.
   */
  async loadTree(json) {
    this.#changed();
    SvalLog.tree(`load a whole tree from ${callerForLog(new Error().stack)}`);
    return this.post("loadTree", [json]);
  }

  /**
   * Runs one sync pass for `workspace`, and for every extra document after
   * it, in the profile pass and in the shared step alike. Each extra
   * document's report goes to the listener `addDocument` registered.
   *
   * `errors` and `schemaTooNew` are kept apart all the way from the engine to
   * here because they need different words in front of a user. A file in
   * `schemaTooNew` was written by a device on a newer build and is intact, so
   * the user is told to update this device. A file in `errors` failed to
   * decrypt or parse, which is a corrupt file. Collapsing them would tell a
   * user their data was damaged when it was not.
   *
   * @param {string} workspace The workspace id.
   * @param {number} [now] Milliseconds since the epoch; the engine reads no
   *   clock of its own (host contract §3).
   * @param {object} [options]
   * @param {string} [options.shared] `"wait"` includes a shared step that
   *   publishes this call's changes, whatever the interval: the one running,
   *   when it can, or a new one; `"background"` starts one if the interval
   *   has passed and none is running, without waiting for it; `"skip"` writes
   *   the profile only. `"fresh"` is `"wait"` for someone who asked what the
   *   folder says now: a step already running may have looked at the folder
   *   before the question, so it is waited out and a new one runs.
   * @returns {Promise<object>} `{ merged, errors, schemaTooNew, refusedWrite,
   *   repairedIds, unreadable, wrote, hadLocalCopy, shared, sharedRan,
   *   sharedWrote }`. `errors`, `schemaTooNew` and `unreadable` hold
   *   `{ path, own, reason }` entries (`docs/host-contract.md`
   *   §7). `wrote` is the engine-relative path this pass wrote to the
   *   profile, or null when nothing changed. `hadLocalCopy` is
   *   whether the profile held this device's own file when the pass began.
   *   `shared` is `"none"` (no shared folder, or it is the profile),
   *   `"reached"`, `"unreachable"`, `"too-large"` (the folder holds more
   *   than one step reads), or `"unknown"` (no shared step has
   *   finished since the folder was set). `sharedReason` is
   *   {@link folderProblem}'s name for why the last step did not reach the
   *   folder, `sharedCause` the helper's own reason, and `sharedFailures` how
   *   many steps in a row have not reached it. `sharedRan` is whether this
   *   report carries a shared step's outcome. `sharedWrote` is the engine-relative
   *   path written to the shared folder, or null. `unreadable` names files
   *   that could not be read at all, which never abort a pass; it,
   *   `errors` and `schemaTooNew` include the last shared step's per-file
   *   problems until the next shared step replaces them, as `harmedByClock`
   *   does: the hex ids of the devices whose clocks set ahead replaced this
   *   device's values or brought back what it closed.
   */
  async sync(workspace, now = SvalClock.now(), { shared = "wait" } = {}) {
    // Checked here because at the wasm boundary an absent document becomes a
    // `TypeError` from the generated glue that names neither the argument nor
    // the caller.
    if (typeof workspace !== "string" || !workspace) {
      throw new Error("sval: sync needs the name of the document to sync");
    }
    // Awaited only when there is something owed: a pass counts the changes
    // made before it began, and an await here would let later ones in.
    const owed = this.#meetOwedForgetting(workspace);
    if (owed) {
      await owed;
    }
    this.#synced.add(workspace);
    return this.#pass(workspace, now, shared);
  }

  /**
   * The body of {@link sync}.
   *
   * @param {string} workspace
   * @param {number} now
   * @param {string} shared
   * @returns {Promise<object>} the report.
   */
  async #pass(workspace, now, shared) {
    const changes = this.#changes;
    let local;
    try {
      local = await this.#localPasses(workspace, now);
    } catch (err) {
      for (const fn of this.#failureListeners) {
        try {
          fn(err, now);
        } catch (listenerErr) {
          SvalLog.warn(
            `a pass failure listener failed: ${describeError(listenerErr)}`
          );
        }
      }
      throw err;
    }
    this.#read.add(workspace);
    let report = local;
    if (!this.#sharesNowhere()) {
      if (shared === "wait" || shared === "fresh") {
        const step = await this.#stepPublishing(changes, workspace, now, {
          fresh: shared === "fresh",
        });
        // The step ends with a second profile pass that usually finds nothing
        // new to write, so what this call's own profile pass wrote and found
        // is carried over it.
        report = {
          ...step,
          wrote: local.wrote ?? step.wrote,
          hadLocalCopy: local.hadLocalCopy,
          merged: (local.merged ?? 0) + (step.merged ?? 0),
          repairedIds: [
            ...new Set([
              ...(local.repairedIds ?? []),
              ...(step.repairedIds ?? []),
            ]),
          ],
        };
      } else if (
        shared === "background" &&
        !this.#sharedStep &&
        this.#sharedStepDue(now)
      ) {
        this.#startSharedStep(workspace, now);
      }
    }
    this.#debugPass(report);
    for (const fn of this.#passListeners) {
      try {
        fn(report);
      } catch (err) {
        SvalLog.warn(`a pass listener failed: ${describeError(err)}`);
      }
    }
    return report;
  }

  /**
   * The report of a shared step for `workspace` and the folder chosen that
   * publishes every change up to the `changes`th. A step already running is
   * joined when it qualifies: it exchanges every document registered so far,
   * and it has not yet asked the worker to merge, or asked once those changes
   * had been made. One that does not qualify is waited out and a fresh one
   * follows.
   *
   * @param {number} changes The change count when the caller began.
   * @param {string} workspace The document name.
   * @param {number} now Milliseconds since the epoch.
   * @param {object} [options]
   * @param {boolean} [options.fresh] Join no step already running.
   * @returns {Promise<object>} the step's report.
   */
  async #stepPublishing(changes, workspace, now, { fresh = false } = {}) {
    for (;;) {
      const running = this.#sharedStep;
      if (!running) {
        return this.#startSharedStep(workspace, now);
      }
      if (
        !fresh &&
        running.generation === this.#sharedGeneration &&
        running.workspace === workspace &&
        [...this.#extraDocuments.keys()].every(name =>
          running.names.includes(name)
        ) &&
        (running.saw === null || running.saw >= changes)
      ) {
        return running.promise;
      }
      await running.promise.catch(() => {});
    }
  }

  /**
   * Whether a background shared step is due at `now`: {@link SHARED_RETRY_MS}
   * after the first step in a row that did not reach the folder, and the
   * interval after any other. A `now` earlier than the last step's is a clock
   * set back, and counts as due: otherwise shared steps would stop until the
   * clock caught up again.
   *
   * @param {number} now Milliseconds since the epoch.
   * @returns {boolean}
   */
  #sharedStepDue(now) {
    return this.#sharedStepDueIn(now) === 0;
  }

  /**
   * How long from `now` until a background shared step is due
   * ({@link #sharedStepDue}).
   *
   * @param {number} now Milliseconds since the epoch.
   * @returns {number} milliseconds, 0 once it is due.
   */
  #sharedStepDueIn(now) {
    if (this.#sharedLastRun === null) {
      return 0;
    }
    const elapsed = now - this.#sharedLastRun;
    const wait =
      this.#sharedFailures === 1 || this.#sharedNoTurn
        ? this.#sharedRetryMs
        : this.#sharedIntervalMs;
    return elapsed < 0 ? 0 : Math.max(0, wait - elapsed);
  }

  /**
   * True when there is no shared folder, it is the profile itself, or this
   * device holds no sync key to read it with.
   */
  #sharesNowhere() {
    return (
      !this.#sharedRoot || this.#sharedRoot === this.#root || !this.#syncKey
    );
  }

  /**
   * One pass over the profile for `workspace`, with the shared folder's last
   * known state and that document's last shared problems.
   *
   * @param {string} workspace The document name.
   * @param {number} now Milliseconds since the epoch.
   * @param {object} [options]
   * @param {boolean} [options.ownOnly] Read only this device's own file.
   * @returns {Promise<object>}
   */
  async #localPass(workspace, now, { ownOnly = false } = {}) {
    if (this.#isCandidate) {
      // A candidate's document is not this device's (`candidate`), so the
      // profile is neither read nor written and the report is empty.
      return this.#withShared(
        {
          merged: 0,
          peersMerged: 0,
          wrote: null,
          hadLocalCopy: true,
          repairedIds: [],
        },
        workspace
      );
    }
    this.#settingsRead.delete(workspace);
    await this.#clampState();
    const clampFrom =
      this.#clampFrom !== null && !this.#clamped.has(workspace)
        ? this.#clampFrom
        : undefined;
    const local = await this.post("sync", [
      {
        root: this.#root,
        workspace,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        ownOnly,
        timerNow: this.#timerNowFor(workspace),
        clampFrom,
        trim: this.#trimInputs(),
      },
    ]);
    if (
      !this.#extraDocuments.has(workspace) ||
      TREE_LOGGED_DOCUMENTS.has(workspace)
    ) {
      logMerge(workspace, "profile", local);
    }
    this.#heardPeerRemovals(local.removedIds);
    if (clampFrom !== undefined) {
      this.#clamped.add(workspace);
      await this.#saveClampState();
    }
    SvalClock.atLeast(local.ownWatermark ?? 0);
    return this.#withShared(
      {
        ...local,
        peersMerged: Math.max(
          0,
          (local.merged ?? 0) - (local.hadLocalCopy ? 1 : 0)
        ),
      },
      workspace
    );
  }

  /**
   * A profile pass over `workspace` and then every extra document. Resolves
   * to `workspace`'s report; each extra document's report goes to its
   * listener.
   *
   * An extra document's failure is logged and passed over: the documents are
   * independent (settings-sync spec §6), so a broken settings pass must not
   * stop the tree syncing.
   *
   * The change counter is captured before the first pass and marked
   * published only when this call ran the tree and every extra document, so
   * a change any of them missed stays pending. Each listener's report carries
   * it as `saw`: every change up to it is in what that pass wrote.
   *
   * The extra documents' `errors`, `schemaTooNew` and `unreadable` are added
   * to the report this resolves to, shared-step problems included, because
   * that report is the one the panel reads (settings-sync spec §6): a peer's
   * settings file that will not open is a problem the user has to hear about.
   *
   * @param {string} workspace The document the caller asked for.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<object>}
   */
  async #localPasses(workspace, now) {
    const changes = this.#changes;
    const report = await this.#localPass(workspace, now);
    const problems = {
      errors: [...(report.errors ?? [])],
      schemaTooNew: [...(report.schemaTooNew ?? [])],
      unreadable: [...(report.unreadable ?? [])],
      harmedByClock: [...(report.harmedByClock ?? [])],
    };
    let complete = !this.#extraDocuments.has(workspace);
    for (const name of this.#extraDocuments.keys()) {
      if (name === workspace) {
        continue;
      }
      let extra;
      try {
        extra = await this.#localPass(name, now);
      } catch (err) {
        complete = false;
        SvalLog.warn(
          `an extra document's profile pass failed, and the rest went on: ${describeError(err)}`
        );
        continue;
      }
      this.#hear(name, { ...this.#withArrivals(name, extra), saw: changes });
      for (const kind of Object.keys(problems)) {
        problems[kind].push(...(extra[kind] ?? []));
      }
    }
    if (this.#extraDocuments.has(workspace)) {
      this.#hear(workspace, {
        ...this.#withArrivals(workspace, report),
        saw: changes,
      });
    } else {
      this.#lastDocument = workspace;
    }
    if (complete) {
      this.#publishedChanges = Math.max(this.#publishedChanges, changes);
    }
    problems.harmedByClock = [...new Set(problems.harmedByClock)];
    this.#call(this.#savedListeners);
    return { ...report, ...problems };
  }

  /**
   * `report` with what the last shared step merged into `name` added, once:
   * the peers' files and the nodes changed and removed are handed on with
   * the first profile pass after the step. The profile pass came later, so
   * where the two disagree about a node, its answer stands.
   *
   * @param {string} name The document name.
   * @param {object} report The document's profile-pass report.
   * @returns {object}
   */
  #withArrivals(name, report) {
    const arrived = this.#sharedArrivals.get(name);
    if (!arrived) {
      return report;
    }
    this.#sharedArrivals.delete(name);
    const changed = new Set(report.changedIds ?? []);
    const removed = new Set(report.removedIds ?? []);
    return {
      ...report,
      peersMerged: (report.peersMerged ?? 0) + arrived.peersMerged,
      changedIds: [
        ...new Set([
          ...arrived.changedIds.filter(id => !removed.has(id)),
          ...changed,
        ]),
      ],
      removedIds: [
        ...new Set([
          ...arrived.removedIds.filter(id => !changed.has(id)),
          ...removed,
        ]),
      ],
    };
  }

  /**
   * Hands extra document `name`'s `report` to the listener `addDocument`
   * registered and to each `addDocumentListener` gave, none of which may
   * fail the pass. The warning names no document: `SvalLog`'s rule keeps
   * document names out of diagnostics.
   *
   * @param {string} name The document name.
   * @param {object} report The document's profile-pass report.
   */
  #hear(name, report) {
    const onPass = this.#extraDocuments.get(name);
    for (const fn of [
      ...(onPass ? [onPass] : []),
      ...(this.#documentListeners.get(name) ?? []),
    ]) {
      try {
        fn(report);
      } catch (err) {
        SvalLog.warn(
          `a document's pass listener failed: ${describeError(err)}`
        );
      }
    }
  }

  /**
   * The last shared step's problems for `name`, or none.
   *
   * @param {string} name The document name.
   * @returns {object} `{ errors, schemaTooNew, unreadable, harmedByClock }`.
   */
  #problemsFor(name) {
    return (
      this.#sharedProblems.get(name) ?? {
        errors: [],
        schemaTooNew: [],
        unreadable: [],
        harmedByClock: [],
      }
    );
  }

  /**
   * `report` with the shared folder's state and `name`'s last problems added,
   * and no shared step's outcome: a profile pass ran none.
   *
   * @param {object} report A profile pass's report.
   * @param {string} name The document `report` is about.
   * @returns {object}
   */
  #withShared(report, name) {
    const none = this.#sharesNowhere();
    const problems = this.#problemsFor(name);
    return {
      ...report,
      errors: [...(report.errors ?? []), ...problems.errors],
      schemaTooNew: [...(report.schemaTooNew ?? []), ...problems.schemaTooNew],
      unreadable: [...(report.unreadable ?? []), ...problems.unreadable],
      harmedByClock: [
        ...(report.harmedByClock ?? []),
        ...problems.harmedByClock,
      ],
      shared: none ? "none" : this.#sharedState,
      sharedReason: none ? null : this.#sharedReason,
      sharedCause: none ? null : this.#sharedCause,
      sharedFailures: none ? 0 : this.#sharedFailures,
      sharedRan: false,
      sharedWrote: null,
    };
  }

  /**
   * Starts a shared step and tells the listeners when it finishes.
   *
   * @param {string} workspace The document name.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<object>} the step's report.
   */
  #startSharedStep(workspace, now) {
    const generation = this.#sharedGeneration;
    const names = [
      workspace,
      ...[...this.#extraDocuments.keys()].filter(name => name !== workspace),
    ];
    const step = { promise: null, generation, workspace, names, saw: null };
    step.promise = this.#runSharedStep(step, now).finally(() => {
      if (this.#sharedStep === step) {
        this.#sharedStep = null;
      }
      // The next step is due an interval from this one, or sooner after a
      // failure, which only its end says.
      this.#setClock();
    });
    this.#sharedStep = step;
    step.promise.then(
      report => {
        // A step whose folder choice has moved reports nothing: its outcome
        // is not about the folder the listeners are watching.
        if (generation !== this.#sharedGeneration) {
          return;
        }
        for (const fn of this.#sharedListeners) {
          try {
            fn(report);
          } catch (err) {
            SvalLog.warn(
              `a shared-step listener failed: ${describeError(err)}`
            );
          }
        }
      },
      err => {
        SvalLog.warn(`a shared step failed: ${describeError(err)}`);
      }
    );
    return step.promise;
  }

  /**
   * One exchange with the shared folder through the helper (local-copy spec
   * §4.2), for `workspace` and every extra document: one helper reads every
   * document's directory, the worker merges each, one helper publishes this
   * device's files that changed, and the profile is written again so what
   * arrived is on disk here too. The whole step shares one deadline, and the
   * folder is one folder: finding it unreachable makes the step unreachable.
   *
   * @param {object} step The step, as `#sharedStep` holds it. When the
   *   folder choice has moved from `step.generation` by the time an await
   *   returns, the step answers with a plain profile pass and leaves the
   *   shared state alone.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<object>} the report for `step.workspace`, with
   *   `sharedRan` true, `sharedAt` the `now` it ran at, and `exchanged`: for
   *   each document whose files this step merged from the folder and
   *   published there, the change count its merge held every change up to.
   *   `sharedRead` names every document whose files it merged from the
   *   folder, published or not, and `sharedPeers` gives, for each, the names
   *   of the other devices' files it read ({@link fileOf}).
   */
  async #runSharedStep(step, now) {
    const { workspace, names, generation } = step;
    this.#sharedLastRun = now;
    const root = this.#sharedRoot;
    const deadline = Date.now() + this.#sharedStepTimeoutMs;
    const moved = () => generation !== this.#sharedGeneration;
    const layouts = [];
    for (const name of names) {
      layouts.push(
        await this.post("layout", [
          {
            workspace: name,
            keyBytes: this.#syncKey,
            deviceId: this.#deviceId,
          },
        ])
      );
    }
    if (moved()) {
      return this.#localPasses(workspace, now);
    }
    const requireTop = layouts[0].top;

    const outcomes = new Map();
    const read = await SvalSharedFolder.readDirs({
      root,
      requireTop,
      deadline,
      dirs: layouts.map((layout, index) => ({
        path: layout.prefix,
        suffix: layout.suffix,
        mine: layout.mine,
        moved: layout.moved,
        held: this.#sharedHeld.get(names[index]) ?? {},
      })),
      consume: async ({ dirs, first }) => {
        for (const [offset, listed] of dirs.entries()) {
          if (moved()) {
            return { reachable: true };
          }
          const index = first + offset;
          const name = names[index];
          const outcome = await this.#mergeOne(
            name,
            layouts[index],
            listed,
            step,
            now
          ).catch(err => {
            if (name === workspace) {
              throw err;
            }
            // The documents are independent (settings-sync spec §6): this
            // one keeps its last problems, and the step goes on without it.
            SvalLog.warn(
              `an extra document's shared step failed, and the rest went on: ${describeError(err)}`
            );
            return null;
          });
          if (outcome) {
            outcomes.set(name, {
              ...outcome,
              setAside: listed.setAside.map(
                copy => `${layouts[index].prefix}/${copy}`
              ),
            });
          }
        }
        return { reachable: true };
      },
    });
    if (moved()) {
      // The user chose another folder while this one was being read, so what
      // was read is about the old one.
      return this.#localPasses(workspace, now);
    }
    if (!read.reachable) {
      // Only time a step saw a file unreadable counts toward setting it
      // aside. A step that stops short saw no other document's own file: a
      // folder out of reach shows none, and a stop at one document's own
      // file leaves every other document unread, including those its batch
      // listed before it.
      const stoppedAt =
        read.reason === "own-file-unreadable" ? names[read.dir] : undefined;
      for (const name of this.#ownUnreadSince.keys()) {
        if (name !== stoppedAt) {
          this.#ownUnreadSince.delete(name);
        }
      }
      if (stoppedAt) {
        await this.#ownFileUnread(stoppedAt, layouts[read.dir], now, {
          root,
          requireTop,
          deadline,
          file: read.moved ? layouts[read.dir].moved : layouts[read.dir].mine,
        });
        if (moved()) {
          return this.#localPasses(workspace, now);
        }
      }
      return this.#unreachable(workspace, now, read);
    }

    for (const [index, name] of names.entries()) {
      const outcome = outcomes.get(name);
      if (!outcome) {
        continue;
      }
      if (!outcome.ownUnread) {
        this.#ownUnreadSince.delete(name);
        continue;
      }
      await this.#ownFileUnread(name, layouts[index], now, {
        root,
        requireTop,
        deadline,
        file: outcome.ownUnread,
      });
      if (moved()) {
        return this.#localPasses(workspace, now);
      }
    }

    const writes = [...outcomes.values()].filter(({ merged }) => merged.write);
    if (writes.length) {
      const wrote = await SvalSharedFolder.writeFiles({
        root,
        requireTop,
        deadline,
        files: writes.map(({ merged }) => merged.write),
        // A copy `#ownFileUnread` set aside holds what its document held
        // then, which the user may delete from every device afterwards. It
        // was kept for the fresh file this writes, and goes with it.
        remove: writes.flatMap(({ setAside }) => setAside),
      });
      if (moved()) {
        return this.#localPasses(workspace, now);
      }
      if (!wrote.reachable) {
        return this.#unreachable(workspace, now, wrote);
      }
      for (const [name, { merged, saw }] of outcomes) {
        // The stub carries none of the document's changes, so the next
        // step still owes them.
        if (
          !merged.write ||
          merged.write.stub ||
          !this.#publishEvery.has(name)
        ) {
          continue;
        }
        this.#publishedAt.set(name, now);
        if (saw >= (this.#publishNow.get(name) ?? Infinity)) {
          this.#publishNow.delete(name);
        }
      }
    }

    await this.#removeStaleBackups(
      [...outcomes.values()].flatMap(({ merged }) => merged.staleBackups ?? []),
      { root, requireTop, deadline }
    );
    if (Services.prefs.getBoolPref(FOLDER_COPIES_OWED_PREF, false)) {
      await this.#removeFolderCopiesFromBeforeUpdate({
        root,
        requireTop,
        deadline,
      });
    }

    this.#sharedState = "reached";
    this.#sharedReason = null;
    this.#sharedFailures = 0;
    this.#sharedNoTurn = false;
    this.#sharedCause = null;
    for (const [name, { merged }] of outcomes) {
      this.#sharedProblems.set(name, {
        errors: merged.errors ?? [],
        schemaTooNew: merged.schemaTooNew ?? [],
        unreadable: merged.unreadable ?? [],
        harmedByClock: merged.harmedByClock ?? [],
      });
    }
    const own = outcomes.get(workspace);
    const again = await this.#localPasses(workspace, now);
    return {
      ...again,
      merged: (again.merged ?? 0) + (own.merged.merged ?? 0),
      repairedIds: [
        ...(own.merged.repairedIds ?? []),
        ...(again.repairedIds ?? []),
      ],
      sharedRan: true,
      sharedWrote: own.merged.write?.path ?? null,
      sharedAt: now,
      exchanged: Object.fromEntries(
        [...outcomes]
          .filter(([, { saw }]) => saw !== null)
          .map(([name, { saw }]) => [name, saw])
      ),
      sharedRead: [...outcomes.keys()],
      sharedPeers: Object.fromEntries(
        [...outcomes].map(([name, { peers }]) => [name, peers])
      ),
    };
  }

  /**
   * Deletes this device's copies from before the move to Loro that the
   * engine offers (`staleBackups`): no device in the folder is still in the
   * old format, so none can need them, and they hold closed tabs. One that
   * cannot be deleted is offered again by the next step.
   *
   * @param {string[]} paths Engine-relative.
   * @param {object} where The folder, as the step reaches it.
   * @param {string} where.root The folder.
   * @param {string|null} where.requireTop As `SvalSharedFolder.remove` takes it.
   * @param {number} where.deadline When the helper must have answered.
   */
  async #removeStaleBackups(paths, { root, requireTop, deadline }) {
    let kept = 0;
    for (const path of paths) {
      const removed = await SvalSharedFolder.remove({
        root,
        path,
        requireTop,
        deadline,
      }).catch(() => null);
      if (removed?.reachable !== true) {
        kept++;
      }
    }
    if (kept) {
      SvalLog.warn(
        `${kept} copies from before the update were not deleted from the shared folder`
      );
    }
  }

  /**
   * One document's merge in a shared step: what the helper read of its
   * directory, merged by the worker, which says what this device's file
   * there should become.
   *
   * @param {string} name The document name.
   * @param {object} layout The document's `layout`.
   * @param {object} listed `{ entries, unreadable }`, as `readDirs` hands
   *   each directory to `consume`.
   * @param {object} step The step this is part of; `step.saw` is set as the
   *   first merge is asked for.
   * @param {number} now Milliseconds since the epoch.
   * @returns {Promise<object>} `{ merged, peersMerged, saw, ownUnread }`:
   *   the worker's merge report, how many other devices' files it was
   *   handed, the change count it holds every change up to, or null when
   *   this device's own file there did not read and nothing is published,
   *   and whether that file is one to set aside once it has stayed so
   *   (`#ownFileUnread`).
   */
  async #mergeOne(name, layout, listed, step, now) {
    // The worker answers in order, so this merge, and the file it names,
    // holds every change posted before it.
    const saw = this.#changes;
    step.saw ??= saw;
    this.#settingsRead.delete(name);
    // Until the merge answers, no file of the document counts as held: a
    // merge that fails leaves the worker holding what it held before.
    this.#sharedHeld.delete(name);
    await this.#clampState();
    const merged = await this.post("mergeSnapshot", [
      {
        workspace: name,
        keyBytes: this.#syncKey,
        deviceId: this.#deviceId,
        now,
        // On every folder pass: while a move waits, each one writes the
        // folder's `.json` file for the devices still on the old format,
        // and the profile pass leaves a moved document's stamps alone.
        clampFrom: this.#clampFrom ?? undefined,
        trim: this.#trimInputs(),
        profile: { root: this.#root, keyBytes: this.#localKey },
        paths: listed.entries.map(entry => `${layout.prefix}/${entry.name}`),
        files: listed.entries.map(entry => entry.file),
        sha256s: listed.entries.map(entry => entry.sha256),
        unreadable: listed.unreadable.map(file => ({
          path: `${layout.prefix}/${file.name}`,
          own: layout.own.includes(file.name),
          reason: file.reason,
        })),
      },
    ]);
    this.#sharedHeld.set(
      name,
      Object.fromEntries(
        listed.entries.map(entry => [entry.name, entry.sha256])
      )
    );
    if (!this.#extraDocuments.has(name) || TREE_LOGGED_DOCUMENTS.has(name)) {
      logMerge(name, "folder", merged);
    }
    this.#heardPeerRemovals(merged.removedIds);
    SvalClock.atLeast(merged.ownWatermark ?? 0);
    const peers = merged.peerFiles ?? [];
    const peersMerged = peers.length;
    // Kept as soon as the worker has merged, since the document holds the
    // merge from then on: a step that stops before it publishes, out of reach
    // or moved to another folder, still hands these on with the profile pass
    // that follows, and the pass after finds nothing new to report.
    if (
      this.#extraDocuments.has(name) &&
      (peersMerged || merged.changedIds?.length || merged.removedIds?.length)
    ) {
      this.#sharedArrivals.set(name, {
        peersMerged,
        changedIds: merged.changedIds ?? [],
        removedIds: merged.removedIds ?? [],
      });
    }
    // Either of this device's own files, its `.json` or the `.loro` file
    // a move to Loro leaves, holds what only it may hold.
    const ownEntry = listed.unreadable.find(file =>
      layout.own.includes(file.name)
    );
    const refused = merged.errors?.find(file => file.own)?.path ?? "";
    // The name of the own file to set aside, or false.
    const ownUnread = ownEntry
      ? !NOT_SET_ASIDE.has(ownEntry.reason) && ownEntry.name
      : // A file a newer build wrote is intact, and that build's to replace.
        !!merged.refusedWrite &&
        !merged.schemaTooNew?.some(file => file.own) &&
        refused.slice(refused.lastIndexOf("/") + 1);
    if (ownEntry) {
      // This device's own file is there and does not read, so the merge took
      // it for absent and names a first write. Nothing is written over it,
      // as the engine writes nothing over an own file it could not read
      // (`refusedWrite`), and the document is not exchanged: the folder does
      // not hold its changes. A link or a directory there is left for the
      // user to remove: the helper refuses to move either.
      return {
        merged: { ...merged, write: null, refusedWrite: true },
        peersMerged,
        peers,
        saw: null,
        ownUnread,
      };
    }
    if (merged.write && this.#publishHeld(name, now)) {
      // Merged, and left for a later step to publish: the document counts
      // as not exchanged, so what waits on its publishing goes on waiting.
      return {
        merged: { ...merged, write: null },
        peersMerged,
        peers,
        saw: null,
        ownUnread,
      };
    }
    return { merged, peersMerged, peers, saw, ownUnread };
  }

  /**
   * Notes that `name`'s own file in the folder did not read at `now`, and
   * once it has not read for `OWN_FILE_SET_ASIDE_MS`, renames it with
   * `.damaged-<now>` appended so that the next step writes a fresh one from
   * this device's document, and removes the copy with that write
   * (`#runSharedStep`). Each copy keeps its own name, and
   * the helper never moves over an existing one. The name ends past the
   * suffix every device file shares, so no step reads the copy as a peer's.
   * A move that fails is tried again at the next step.
   *
   * @param {string} name The document name.
   * @param {object} layout The document's `layout`.
   * @param {number} now Milliseconds since the epoch.
   * @param {object} folder The step's folder.
   * @param {string} folder.root The shared folder.
   * @param {string} folder.requireTop As `readDirs` took it.
   * @param {number} folder.deadline The step's deadline.
   * @param {string} [folder.file] Which of this device's own files did not
   *   read: its `.json` file unless named.
   */
  async #ownFileUnread(
    name,
    layout,
    now,
    { root, requireTop, deadline, file = layout.mine }
  ) {
    const since = this.#ownUnreadSince.get(name);
    const mono = this.#monotonic();
    if (since === undefined) {
      this.#ownUnreadSince.set(name, mono);
      return;
    }
    if (mono - since < OWN_FILE_SET_ASIDE_MS) {
      return;
    }
    const own = `${layout.prefix}/${file}`;
    const answer = await SvalSharedFolder.moveFile({
      root,
      from: own,
      to: `${own}.damaged-${now}`,
      requireTop,
      deadline,
    });
    if (!answer.reachable) {
      SvalLog.debug(
        `could not set aside this device's file in the sync folder: ${answer.reason}`
      );
      return;
    }
    SvalLog.warn("this device's file in the sync folder was set aside");
    this.#ownUnreadSince.delete(name);
  }

  /**
   * The report of a shared step that did not reach the folder.
   *
   * The reason only, never the folder: a diagnostic says what happened, not
   * where the user keeps things.
   *
   * @param {string} workspace The document name.
   * @param {number} now Milliseconds since the epoch.
   * @param {{reason: string, error?: string}} failed The helper's answer.
   * @returns {Promise<object>}
   */
  async #unreachable(workspace, now, { reason, error }) {
    SvalLog.debug(`shared folder unreachable: ${reason}`);
    // "busy" is a request whose turn at the helper never came, so the step
    // asked the folder nothing: on a loaded machine the requests ahead of it
    // can be slow while the folder is fine. With no outage under way it says
    // nothing and is retried soon. A second in a row, or one during an
    // outage, is the helper ahead stuck in the folder, and counts.
    if (
      reason === "busy" &&
      this.#sharedFailures === 0 &&
      !this.#sharedNoTurn
    ) {
      this.#sharedNoTurn = true;
      return this.#localPasses(workspace, now);
    }
    this.#sharedNoTurn = false;
    this.#sharedState = reason === "too-large" ? "too-large" : "unreachable";
    this.#sharedReason = folderProblem(reason, error);
    this.#sharedCause = reason;
    // A folder too large, or one whose only fault is this device's own file,
    // answered, and a step soon after would find the same.
    this.#sharedFailures =
      this.#sharedReason === "too-large" || this.#sharedReason === "own-file"
        ? 0
        : this.#sharedFailures + 1;
    return {
      ...(await this.#localPasses(workspace, now)),
      sharedRan: true,
    };
  }

  /**
   * The debug line every pass gets.
   *
   * @param {object} report What {@link SvalEngine#sync} is about to resolve to.
   */
  #debugPass(report) {
    // Every pass comes through here, whatever started it, so this is where a
    // pass's decision is said. From outside a pass, "nothing happened" and
    // "nothing needed to happen" look alike: the write is skipped when the
    // merged document's shared state matches what this device already
    // published (`engine/src/sync.rs`), and refused when this device's own
    // file did not read.
    if (SvalLog.shouldLog("Debug")) {
      SvalLog.debug(
        `sync pass: ${this.#passDecision(report)}, ` +
          `${report.merged ?? 0} files merged, ` +
          `${report.errors?.length ?? 0} would not decrypt, ` +
          `${report.unreadable?.length ?? 0} would not read, ` +
          `${report.schemaTooNew?.length ?? 0} from a newer build, ` +
          `${report.repairedIds?.length ?? 0} nodes repaired, ` +
          `shared folder ${report.shared}${report.sharedRan ? "" : " (not run)"}`
      );
    }
  }

  /**
   * What a pass decided, in a few words.
   *
   * @param {object} report What {@link SvalEngine#sync} resolved to.
   * @returns {string} `published`, `refused` or `nothing to write`.
   */
  #passDecision(report) {
    if (report.wrote) {
      return "published";
    }
    // A refused write publishes nothing until the own file reads, which is
    // worth telling apart from an idle pass (see `#debugPass`).
    return report.refusedWrite ? "refused" : "nothing to write";
  }

  /**
   * What is on disk under this engine's key, decrypted and merged, as JSON.
   * Writes nothing.
   *
   * The presence check adoption needs. After publishing under a newly received
   * key, whether a pass wrote bytes does not say whether the tree is there: a
   * retry after an attempt that published and then failed writes nothing and
   * is a success. Only a read can say whether this device's tree is in that
   * directory.
   *
   * With a shared folder, what is published is what the folder holds, read
   * through the helper under the shared step's deadline; an unreachable folder
   * is a rejection the caller can tell from an empty folder, carrying the
   * helper's `reason` ("busy" when a stuck helper held the folder past the
   * deadline).
   *
   * @param {string} workspace The workspace id.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<string>} the merged document, as JSON.
   */
  async publishedTree(workspace, now = SvalClock.now()) {
    if (this.#sharesNowhere()) {
      return this.post("publishedTree", [
        {
          root: this.#root,
          now,
          workspace,
          keyBytes: this.#localKey,
          deviceId: this.#deviceId,
        },
      ]);
    }
    const identity = {
      workspace,
      keyBytes: this.#syncKey,
      deviceId: this.#deviceId,
    };
    const layout = await this.post("layout", [identity]);
    const read = await SvalSharedFolder.readDirs({
      root: this.#sharedRoot,
      dirs: [
        {
          path: layout.prefix,
          suffix: layout.suffix,
          mine: layout.mine,
          moved: layout.moved,
        },
      ],
      requireTop: layout.top,
      deadline: Date.now() + this.#sharedStepTimeoutMs,
      consume: async ({ dirs: [listed] }) => ({
        reachable: true,
        json: await this.post("treeOfSnapshot", [
          {
            ...identity,
            now,
            paths: listed.entries.map(
              entry => `${layout.prefix}/${entry.name}`
            ),
            files: listed.entries.map(entry => entry.file),
          },
        ]),
      }),
    });
    if (!read.reachable) {
      const error = new Error(
        `sval: cannot read what is published: the shared folder is unreachable (${read.reason})`
      );
      error.code = "shared_folder_unreachable";
      error.reason = read.reason;
      throw error;
    }
    return read.json;
  }

  /**
   * Whether a pass has read `workspace` off disk, so {@link tree} holds
   * the profile's copy of it. The worker starts with an empty document, and
   * only a pass reads one.
   *
   * @param {string} workspace The document name.
   * @returns {boolean}
   */
  hasRead(workspace) {
    return this.#read.has(workspace);
  }

  /**
   * The current document as the engine serialised it.
   *
   * A string, because this is also what `loadTree` takes: a document that
   * leaves and re-enters the engine without a JavaScript round trip cannot
   * lose a number's precision or a key this build does not know about on the
   * way.
   */
  async treeJson() {
    return this.post("tree");
  }

  /**
   * The current document as parsed JSON: `schema`, `written_at`, `written_by`,
   * `seen` and `nodes`. A read of a document that has not changed since the
   * last read parses nothing and answers the object that read answered
   * (`SvalTreeSnapshot`), which every reader shares and none edits.
   */
  async tree() {
    return noteTree(this, await this.treeJson());
  }

  /**
   * Plaintext export of a document (spec §6.7): the tree when `name` is
   * absent. A document no pass holds, such as a past week of history, is
   * read from this device's files in the profile, and nothing is written.
   *
   * @param {string} [name] A document name.
   * @returns {Promise<string>}
   */
  async exportJson(name) {
    if (name === undefined || this.#extraDocuments.has(name)) {
      return this.post("exportJson", name === undefined ? [] : [name]);
    }
    return this.post("publishedTree", [
      {
        root: this.#root,
        now: SvalClock.now(),
        workspace: name,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
      },
    ]);
  }

  /**
   * The backups of the Workspaces this profile holds, newest first
   * (local-copy spec §4.8). A save takes one of the file it replaces when the
   * newest is more than a day old, and each session keeps one of the file
   * as it first read it.
   *
   * @param {string} workspace The tree's document name.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<Array<{at: number, session: boolean,
   *   beforeDelete: boolean, workspaces: number, tabs: number}>>} `at` is
   *   when the backup was taken, in milliseconds, `session` marks the one
   *   taken as the session first read the Workspaces, and `beforeDelete` one
   *   taken before a delete ({@link backUpBeforeDelete}).
   */
  async backups(workspace, now = SvalClock.now()) {
    return this.post("backups", [this.#ownTree(workspace, now)]);
  }

  /**
   * Backs up the Workspaces as they stand, before a delete of a group or a
   * Workspace with something in it is made, so Restore Workspaces from
   * Backup… can bring it back once its Undo has gone. The worker takes the
   * backup before any change posted after this call.
   *
   * @param {string} workspace The tree's document name.
   * @param {number} [now] Milliseconds since the epoch.
   */
  async backUpBeforeDelete(workspace, now = SvalClock.now()) {
    return this.post("backUpBeforeDelete", [this.#ownTree(workspace, now)]);
  }

  /**
   * Puts the Workspaces back as the backup taken at `at` holds them. The
   * tree changes in memory, and the caller's next pass saves and publishes
   * it, so every device follows.
   *
   * @param {string} workspace The tree's document name.
   * @param {number} at A backup's time, as {@link backups} gives it.
   * @param {number} [now] Milliseconds since the epoch, for the save and
   *   the restore alike. Without it each reads the clock as it starts.
   */
  async restoreBackup(workspace, at, now) {
    // The restore backs up the file on disk first, and an edit reaches that
    // file only with the pass that follows it. A copy that does not open
    // refuses the save, and has nothing unsaved to keep.
    try {
      await this.sync(workspace, now ?? SvalClock.now(), { shared: "skip" });
    } catch (err) {
      SvalLog.warn(
        `backups: no save before the restore: ${SvalLog.errorName(err)}`
      );
    }
    this.#changed();
    // The restore's stamps must be later than every stamp a file published
    // during the save carries, or a peer holding that file's watermark does
    // not take a restored node it lacks as news (spec §5.4).
    SvalLog.tree(`restore a backup from ${callerForLog(new Error().stack)}`);
    return this.post("restoreBackup", [
      { ...this.#ownTree(workspace, now ?? SvalClock.now()), at },
    ]);
  }

  /**
   * The profile's directories, as {@link restoreAtStart} hands
   * them to the worker.
   *
   * @returns {object}
   */
  #profileForRestore() {
    return {
      root: this.#root,
      workspacesDir: WORKSPACES_DIR,
      deviceId: this.#deviceId,
    };
  }

  /**
   * Whether the profile holds this device's copy, from before the move to
   * Loro, of any document, opened this session or not: what Restore Sync
   * Data From Before the Update goes back to.
   *
   * @returns {Promise<boolean>}
   */
  async hasDataFromBeforeUpdate() {
    return this.post("hasDataFromBeforeUpdate", [this.#profileForRestore()]);
  }

  /**
   * Arms Restore Sync Data From Before the Update for the restart the
   * caller asks for next. Once the restart is granted,
   * `quit-application-granted`, which `nsAppStartup::Quit` notifies after
   * every window's `CanClose` has said yes, a page's request to stay
   * included, the request is kept in {@link RESTORE_REQUESTED_PREF} and
   * written to disk, and the next start runs the restore
   * ({@link restoreAtStart}). A restart refused fires nothing, so nothing is
   * kept. The restore runs at the next start, where the folder's helper,
   * which stops as Sval quits, and the worker are both there, and no
   * shutdown deadline applies.
   *
   * @returns {Function} disarms it, for a restart that was refused.
   */
  armRestoreFromBeforeUpdate() {
    const granted = () => {
      disarm();
      Services.prefs.setBoolPref(RESTORE_REQUESTED_PREF, true);
      Services.prefs.savePrefFile(null);
    };
    const disarm = () =>
      Services.obs.removeObserver(granted, "quit-application-granted");
    Services.obs.addObserver(granted, "quit-application-granted");
    return disarm;
  }

  /**
   * Whether a restart asked for Restore Sync Data From Before the Update,
   * as {@link armRestoreFromBeforeUpdate} keeps it; clears the request, and
   * writes the clearing to disk, so a restore that fails is never tried
   * again at every start.
   *
   * @returns {boolean}
   */
  static takeRestoreRequest() {
    if (!Services.prefs.getBoolPref(RESTORE_REQUESTED_PREF, false)) {
      return false;
    }
    Services.prefs.clearUserPref(RESTORE_REQUESTED_PREF);
    Services.prefs.savePrefFile(null);
    return true;
  }

  /**
   * Restore Sync Data From Before the Update (Loro sync spec, "Keeping the
   * old data safe"), run at start before the profile's first pass: puts
   * each of this device's documents back as its `.json` file was before
   * the update moved it to Loro, in the shared folder and then in the
   * profile, and removes this device's `.loro` file of each. Every worker
   * call that reads or writes the own files waits for it, so no document is
   * loaded before it ends, and the passes after it move each document that
   * went back to Loro again. A failure is kept in
   * {@link RESTORE_FAILED_PREF} for the start to say; the request itself is
   * already gone, so it is never tried again.
   *
   * A stop between the two halves leaves the profile on Loro, and its next
   * pass over the folder writes the device's `.loro` file there again.
   *
   * @returns {Promise<string|null>} why the restore stopped, when it did.
   */
  restoreAtStart() {
    this.#restoredAtStart = this.#restore().then(failed => {
      if (failed === null) {
        Services.prefs.clearUserPref(RESTORE_FAILED_PREF);
      } else {
        SvalLog.error(
          `the sync data from before the update was not restored: ${failed}`
        );
        Services.prefs.setBoolPref(RESTORE_FAILED_PREF, true);
      }
      return failed;
    });
    this.#restoreGate = this.#restoredAtStart.finally(() => {
      this.#restoreGate = null;
    });
    return this.#restoredAtStart;
  }

  /**
   * Settles once a restore run at start ({@link restoreAtStart}) has ended,
   * at once when none runs.
   *
   * @returns {Promise<void>}
   */
  get restoredAtStart() {
    return (this.#restoredAtStart ?? Promise.resolve()).then(() => {});
  }

  /**
   * The two halves of {@link restoreAtStart}.
   *
   * @returns {Promise<string|null>} why the restore stopped, when it did.
   */
  async #restore() {
    try {
      if (this.#sharedRoot) {
        await this.#restoreInFolder();
      }
      SvalLog.tree("restore the data from before the update");
      await this.post("restoreFromBeforeUpdate", [this.#profileForRestore()]);
      return null;
    } catch (err) {
      return describeError(err);
    }
  }

  /**
   * {@link restoreAtStart} in the shared folder: in each document
   * directory of this sync key that holds this device's copy from before
   * the move, the copy written back at this device's `.json` path, over the
   * stub, then this device's `.loro` file removed. Damaged files set aside
   * there stay. Every directory is read and checked before any is
   * written, so a copy that does not read fails the restore with the
   * folder as it was.
   */
  async #restoreInFolder() {
    const root = this.#sharedRoot;
    const deadline = Date.now() + this.#sharedStepTimeoutMs;
    const answered = answer => {
      if (answer?.reachable !== true) {
        throw new Error(
          `sval: the shared folder did not answer the restore: ${answer?.reason ?? "no answer"}`
        );
      }
      return answer;
    };
    // This device's file is named for the device alone, whatever the
    // document, so any name answers what it is called.
    const { mine, top } = await this.post("layout", [
      {
        workspace: WORKSPACES_DIR,
        keyBytes: this.#syncKey,
        deviceId: this.#deviceId,
      },
    ]);
    // A document's copy from before the move sits beside this device's
    // `.json` file, which the stub keeps in place.
    // The top directory is checked in the listing's own request: a folder
    // whose mount is gone lists empty, which would leave this device's Loro
    // files there.
    const { holding } = answered(
      await SvalSharedFolder.listNames({
        root,
        path: WORKSPACES_DIR,
        holding: mine,
        requireTop: top,
        deadline,
      })
    );
    const fileName = path => path.slice(path.lastIndexOf("/") + 1);
    const readFile = async (dir, name) => {
      const read = answered(
        await SvalSharedFolder.readDir({
          root,
          path: dir,
          suffix: name,
          mine: name,
          requireTop: top,
          deadline,
        })
      );
      const entry = read.entries.find(found => found.name === name);
      return entry
        ? new Uint8Array(
            ChromeUtils.base64URLDecode(entry.data, { padding: "require" })
          )
        : null;
    };
    const steps = [];
    for (const name of holding ?? []) {
      const dir = `${WORKSPACES_DIR}/${name}`;
      const { names } = answered(
        await SvalSharedFolder.listNames({ root, path: dir, deadline })
      );
      const plan = await this.post("restorePlan", [
        {
          dir,
          deviceId: this.#deviceId,
          listed: names.map(entry => `${dir}/${entry}`),
        },
      ]);
      if (!plan.restore.length) {
        continue;
      }
      const copies = [];
      for (const [from, to] of plan.restore) {
        const bytes = await readFile(dir, fileName(from));
        if (!bytes) {
          throw new Error("sval: the copy from before the update did not read");
        }
        copies.push({ to, bytes });
      }
      steps.push({ copies, remove: plan.remove });
    }
    for (const { copies, remove } of steps) {
      for (const { to, bytes } of copies) {
        answered(
          await SvalSharedFolder.writeFile({
            root,
            path: to,
            bytes,
            requireTop: top,
            deadline,
          })
        );
      }
      for (const path of remove) {
        answered(
          await SvalSharedFolder.remove({
            root,
            path,
            requireTop: top,
            deadline,
          })
        );
      }
    }
  }

  /**
   * Deletes every backup of the Workspaces: what the user asks Sval to
   * forget must not stay in one.
   *
   * @param {string} workspace The tree's document name.
   */
  async removeBackups(workspace) {
    await this.post("removeBackups", [
      this.#ownTree(workspace, SvalClock.now()),
    ]);
    this.#oweFolderCopies();
  }

  /**
   * Deletes each backup of the Workspaces that holds one of `urls`: pages
   * the user deleted from history.
   *
   * @param {string} workspace The tree's document name.
   * @param {string[]} urls The pages' addresses.
   */
  async removeBackupsNaming(workspace, urls) {
    await this.post("removeBackupsNaming", [
      { ...this.#ownTree(workspace, SvalClock.now()), urls },
    ]);
    this.#oweFolderCopies();
  }

  /**
   * Notes that the shared folder still holds this device's copies from
   * before the move to Loro, which the profile's went without
   * ({@link FOLDER_COPIES_OWED_PREF}). The profile's go first, so a restore
   * never finds the profile's copy of a document whose folder copy is
   * gone. The folder's wait for a shared step that reaches the folder, so
   * no request waits on a folder out of reach, and none is made again.
   *
   * A device that shares with no folder owes nothing: no shared step runs
   * to meet the debt, and the mark would stay set for good.
   */
  #oweFolderCopies() {
    if (this.#sharedRoot && this.#sharedRoot !== this.#root) {
      Services.prefs.setBoolPref(FOLDER_COPIES_OWED_PREF, true);
    }
  }

  /**
   * Deletes this device's copy, from before the move to Loro, of every
   * document in the shared folder, under any sync key, in a shared step
   * that has reached the folder: each holds every tab open at the update,
   * which the user asked Sval to forget. Once every copy is gone, nothing
   * is owed; a copy that did not go is tried again by the next step.
   *
   * @param {object} where The folder, as the step reaches it.
   * @param {string} where.root The folder.
   * @param {string|null} where.requireTop As `SvalSharedFolder.remove` takes it.
   * @param {number} where.deadline When the helper must have answered.
   */
  async #removeFolderCopiesFromBeforeUpdate({ root, requireTop, deadline }) {
    // This device's file is named for the device alone, whatever the
    // document, and its copy from before the move beside it.
    const { mine, top } = await this.post("layout", [
      {
        workspace: WORKSPACES_DIR,
        keyBytes: this.#syncKey,
        deviceId: this.#deviceId,
      },
    ]);
    const copy = `${mine.replace(/\.json$/, "")}.premigration`;
    // The top directory is checked in the listing's own request: a folder
    // whose mount went since lists empty, which would clear the debt with
    // nothing deleted.
    const listed = await SvalSharedFolder.listNames({
      root,
      path: WORKSPACES_DIR,
      holding: copy,
      requireTop: requireTop ?? top,
      deadline,
    }).catch(() => null);
    if (listed?.reachable !== true) {
      return;
    }
    let left = 0;
    for (const name of listed.holding ?? []) {
      const removed = await SvalSharedFolder.remove({
        root,
        path: `${WORKSPACES_DIR}/${name}/${copy}`,
        requireTop,
        deadline,
      }).catch(() => null);
      if (removed?.reachable !== true) {
        left++;
      }
    }
    if (left) {
      SvalLog.warn(
        `${left} copies from before the update were not deleted from the shared folder`
      );
      return;
    }
    Services.prefs.clearUserPref(FOLDER_COPIES_OWED_PREF);
  }

  /** Whether {@link #meetOwedForgetting} has looked. */
  #owedLooked = false;

  /**
   * Deletes the backups when a request to was left unmet
   * (`BACKUPS_OWED_PREF`), before this engine's first pass: no engine was
   * running then, or the profile closed first. The profile's engine alone
   * answers for the profile's pref.
   *
   * @param {string} workspace The tree's document name.
   * @returns {Promise<void>|null} null when nothing is owed.
   */
  #meetOwedForgetting(workspace) {
    if (this.#owedLooked || SvalEngine.sharedInstance !== this) {
      return null;
    }
    this.#owedLooked = true;
    if (!Services.prefs.getBoolPref(BACKUPS_OWED_PREF, false)) {
      return null;
    }
    return this.removeBackups(workspace).then(
      () => Services.prefs.clearUserPref(BACKUPS_OWED_PREF),
      err => {
        this.#owedLooked = false;
        SvalLog.warn(
          `the backups owed a deleting were not deleted: ${describeError(err)}`
        );
      }
    );
  }

  /**
   * What names this device's own file of the tree to the worker.
   *
   * @param {string} workspace The tree's document name.
   * @param {number} now Milliseconds since the epoch.
   * @returns {object}
   */
  #ownTree(workspace, now) {
    return {
      root: this.#root,
      now,
      timerNow: SvalClock.timerNow() ?? undefined,
      workspace,
      keyBytes: this.#localKey,
      deviceId: this.#deviceId,
      // A save these steps run trims the file as any pass does.
      trim: this.#trimInputs(),
    };
  }

  /**
   * Applies one local change and resolves to the affected node's id.
   *
   * @param {object} op `{ kind, ... }`, as `SvalSync.worker.mjs`'s `mutate`
   *   takes it. `document` names an extra document; the tree when absent.
   */
  async mutate(op) {
    this.#changed();
    const logged =
      op.document === undefined || TREE_LOGGED_DOCUMENTS.has(op.document);
    const caller = logged ? callerForLog(new Error().stack) : "";
    const id = await this.post("mutate", [
      {
        ...markLocal(op),
        now: op.now ?? SvalClock.now(),
        deviceId: this.#deviceId,
      },
    ]);
    if (logged) {
      SvalLog.tree(
        `write ${op.document ?? "workspaces"}: ${opForLog(op)}`,
        id && id !== op.id ? `made ${id}` : "",
        `from ${caller}`
      );
    }
    return id;
  }

  /**
   * Registers an extra document with this engine's worker (settings-sync
   * spec §4.1). From then on every `sync` runs it too. Idempotent; a second
   * call replaces the listener.
   *
   * @param {string} name The document name.
   * @param {Function|null} [onPass] Receives the document's report after
   *   every profile pass that ran it.
   */
  addDocument(name, onPass = null) {
    return this.#documentTurn(name, () => this.#addDocument(name, onPass));
  }

  async #addDocument(name, onPass) {
    await this.post("addDocument", [name]);
    // Unpublished until a pass has run it: what the profile holds of it is
    // read by that pass.
    this.#changed();
    this.#extraDocuments.set(name, onPass);
  }

  /**
   * Registers extra document `name` holding this device's own file before
   * any pass runs it, so the first pass merges peers' files into what this
   * device already had. A listener told what a pass brought in is then never
   * told about what was already here.
   *
   * @param {string} name The document name.
   * @param {Function} onPass As {@link addDocument} takes it.
   * @param {object} [options]
   * @param {boolean} [options.timed] Whether this device records when it
   *   sees each node of the document change, for a timer that archives or
   *   deletes data: the Archive.
   * @param {number} [options.publishEveryMs] The least time between two
   *   writes of this device's file to the shared folder. The first step
   *   after the document opens writes it, and so does the next after
   *   {@link publishSoon}.
   * @returns {Promise<object>} the loading pass's report.
   */
  openDocument(name, onPass, { timed = false, publishEveryMs } = {}) {
    return this.#documentTurn(name, () =>
      this.#openDocument(name, onPass, timed, publishEveryMs)
    );
  }

  async #openDocument(name, onPass, timed, publishEveryMs) {
    await this.post("addDocument", [name]);
    if (timed) {
      this.#timed.add(name);
    }
    if (publishEveryMs) {
      this.#publishEvery.set(name, publishEveryMs);
    }
    let loaded;
    try {
      loaded = await this.#localPass(name, SvalClock.now(), { ownOnly: true });
    } catch (err) {
      // A document this engine does not run is one the worker does not hold,
      // or a change to it would be accepted and never written.
      if (!this.#extraDocuments.has(name)) {
        await this.post("removeDocument", [name]);
      }
      throw err;
    }
    this.#extraDocuments.set(name, onPass);
    return loaded;
  }

  /**
   * Applies `ops` to this device's profile copy of document `name` and writes
   * it back, without the document joining any pass: it is loaded, changed,
   * written and let go. A document already registered is changed in place,
   * and its passes write it.
   *
   * @param {string} name The document name.
   * @param {object[]|Function} ops Operations for one batch, or a function
   *   that answers them from the visits the loaded copy holds, as
   *   {@link visits} lists them. No operations write nothing.
   */
  writeLocally(name, ops) {
    return this.#documentTurn(name, () => this.#writeLocally(name, ops));
  }

  async #writeLocally(name, ops) {
    const batch = async () => {
      const made =
        typeof ops === "function"
          ? await ops(await this.post("visits", [name]))
          : ops;
      if (made.length) {
        await this.mutate({ kind: "batch", document: name, ops: made });
      }
    };
    if (this.#extraDocuments.has(name)) {
      await batch();
      return;
    }
    await this.post("addDocument", [name]);
    try {
      const own = { ownOnly: true };
      await this.#localPass(name, SvalClock.now(), own);
      await batch();
      await this.#localPass(name, SvalClock.now(), own);
    } finally {
      if (!this.#extraDocuments.has(name)) {
        await this.post("removeDocument", [name]);
      }
    }
  }

  /**
   * How many local changes this engine has been handed. A pass or merge that
   * reports a count this high or higher holds every one of them.
   *
   * @returns {number}
   */
  get changeCount() {
    return this.#changes;
  }

  /** Whether passes reach a shared folder: one is chosen, and a key opens it. */
  get sharesSomewhere() {
    return !this.#sharesNowhere();
  }

  /**
   * Forgets extra document `name`: passes stop running it and the worker lets
   * go of what it held. Its files stay. It leaves the engine's list first, so
   * no step starts naming it, and the worker lets it go once a step already
   * running it has finished, so no step names a document the worker has let
   * go.
   *
   * @param {string} name A document registered with {@link addDocument}.
   */
  removeDocument(name) {
    return this.#documentTurn(name, () => this.#removeDocument(name));
  }

  async #removeDocument(name) {
    if (!this.#extraDocuments.delete(name)) {
      return;
    }
    this.#timed.delete(name);
    this.#publishEvery.delete(name);
    this.#publishedAt.delete(name);
    this.#publishNow.delete(name);
    this.#settingsRead.delete(name);
    await this.#sharedStep?.promise.catch(() => {});
    // Registered again while the step ran, and so still wanted.
    if (!this.#extraDocuments.has(name)) {
      // The worker lets go of the files it held with the document.
      this.#sharedHeld.delete(name);
      // Nobody sees the document's own file until it is registered again.
      this.#ownUnreadSince.delete(name);
      await this.post("removeDocument", [name]);
    }
  }

  /**
   * Has the next shared step write document `name` to the folder even when
   * its `publishEveryMs` has not passed: for a change other devices should
   * not wait for, such as a delete.
   *
   * @param {string} name The document name.
   */
  publishSoon(name) {
    if (this.#publishEvery.has(name)) {
      this.#publishNow.set(name, this.#changes);
    }
  }

  /**
   * Whether a step at `now` holds back its write of document `name`. A
   * clock set back since the last write lets it through.
   *
   * @param {string} name The document name.
   * @param {number} now Milliseconds since the epoch.
   * @returns {boolean}
   */
  #publishHeld(name, now) {
    const every = this.#publishEvery.get(name);
    const last = this.#publishedAt.get(name);
    return (
      every !== undefined &&
      last !== undefined &&
      !this.#publishNow.has(name) &&
      now >= last &&
      now - last < every
    );
  }

  /**
   * Runs `task` once every open, local write and removal asked before it for
   * document `name` has settled.
   *
   * @param {string} name The document name.
   * @param {Function} task Returns a promise.
   * @returns {Promise} what `task` resolves to.
   */
  #documentTurn(name, task) {
    const run = (this.#documentTurns.get(name) ?? Promise.resolve()).then(task);
    const settled = run.catch(() => {});
    this.#documentTurns.set(name, settled);
    settled.then(() => {
      if (this.#documentTurns.get(name) === settled) {
        this.#documentTurns.delete(name);
      }
    });
    return run;
  }

  /**
   * Whether extra document `name` is registered.
   *
   * @param {string} name
   * @returns {boolean}
   */
  hasDocument(name) {
    return this.#extraDocuments.has(name);
  }

  /** @returns {string[]} Every extra document registered, by name. */
  extraDocumentNames() {
    return [...this.#extraDocuments.keys()];
  }

  /**
   * Every setting in document `name`, as `{ key: value | null }`. Callers
   * between one change or pass and the next share one answer, so it is read,
   * never changed.
   *
   * @param {string} name The document name.
   * @returns {Promise<object>}
   */
  settings(name) {
    let read = this.#settingsRead.get(name);
    if (!read) {
      read = this.post("settings", [name]);
      this.#settingsRead.set(name, read);
      read.catch(() => {
        if (this.#settingsRead.get(name) === read) {
          this.#settingsRead.delete(name);
        }
      });
    }
    return read;
  }

  /**
   * Every favorite, folder and separator in document `name`, as
   * `{ id, kind, guid, parent, order, name, url, pinned, pinScope,
   * contentAt, placementAt, added, local }`, ordered by parent and then by
   * order. `pinned` marks a pin the pass that moves pins into the pins root
   * has yet to move.
   *
   * @param {string} name The document name.
   * @returns {Promise<object[]>}
   */
  async favorites(name) {
    return this.post("favorites", [name]);
  }

  /**
   * Every note on page `page` in document `name`, replies included, as
   * `{ id, replyTo, order, annotation, offset, contentAt, placementAt }`,
   * ordered by `replyTo` and then by order (markup spec §1).
   *
   * @param {string} name The document name.
   * @param {string} page The page's address.
   * @returns {Promise<object[]>}
   */
  async markup(name, page) {
    return this.post("markup", [name, page]);
  }

  /**
   * Every page with notes in document `name`, as `{ page, notes }`, `notes`
   * counting a page's own notes, ordered by address.
   *
   * @param {string} name The document name.
   * @returns {Promise<Array<{page: string, notes: number}>>}
   */
  async markupPages(name) {
    return this.post("markupPages", [name]);
  }

  /**
   * Every visit in document `name`, oldest first, as `{ id, url, title,
   * visitedAt, transition, device }`, `device` being the hex id of the device
   * that made it.
   *
   * @param {string} name The document name.
   * @returns {Promise<object[]>}
   */
  async visits(name) {
    return this.post("visits", [name]);
  }

  /**
   * Every week the history index `name` lists, newest first, as
   * `{ name, changedAt }`. An index no pass holds is read from this device's
   * file in the profile, and nothing is written.
   *
   * @param {string} name The document name.
   * @returns {Promise<object[]>}
   */
  async shards(name) {
    if (this.#extraDocuments.has(name)) {
      return this.post("shards", [name]);
    }
    return this.post("publishedShards", [
      {
        root: this.#root,
        now: SvalClock.now(),
        workspace: name,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
      },
    ]);
  }

  /**
   * Every entry in the Archive document `name`, newest first (host contract
   * §10, "The Archive").
   *
   * @param {string} name The Archive's document name.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<object[]>}
   */
  async archived(name, now = SvalClock.now()) {
    return this.post("archived", [name, now]);
  }

  /**
   * Records that tab `id` was selected, which stamps its touch at most once
   * an hour (idle-tab archive spec §4.1). A change only when it stamped.
   *
   * @param {string} id A tab's node id.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<boolean>} whether it stamped.
   */
  async markUsed(id, now = SvalClock.now()) {
    const stamped = await this.post("markUsed", [id, this.#deviceId, now]);
    if (stamped) {
      this.#changed();
    }
    return stamped;
  }

  /**
   * Sets Never Archive on every tab of `ids`, or clears it (archive
   * controls spec §5), as one write.
   *
   * @param {string[]} ids Tabs' node ids.
   * @param {boolean} on Whether to set the mark.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<void>}
   */
  async setNeverArchive(ids, on, now = SvalClock.now()) {
    await this.post("setNeverArchive", [ids, on, this.#deviceId, now]);
    this.#changed();
  }

  /**
   * Drops every entry of the Archive document `name` this device first saw
   * at least `retention` before `at`, as a local edit
   * the next pass publishes (idle-tab archive spec §3.3).
   *
   * @param {string} name The Archive's document name.
   * @param {number} retention How long an entry is kept, in milliseconds.
   * @param {number} at {@link SvalClock.timerNow}.
   * @returns {Promise<string[]>} the ids removed.
   */
  async expireArchive(name, retention, at) {
    const removed = await this.post("expireArchive", [
      {
        archive: name,
        root: this.#root,
        deviceId: this.#deviceId,
        retention,
        timerNow: at,
      },
    ]);
    if (removed.length) {
      this.#changed();
    }
    return removed;
  }

  /**
   * The sweep over the tree and the Archive document `name` (idle-tab
   * archive spec §4.2), which writes the Archive to the profile before
   * either document changes (spec §6.3).
   *
   * @param {string} name The Archive's document name.
   * @param {object} sweep `{ default, lastActive, exempt, groupsAndSplits,
   *   at }`.
   * @param {number} sweep.at {@link SvalClock.timerNow}, which with this
   *   device's record of the tree alone decides which tabs are idle (spec
   *   §5.3).
   * @param {number} [now] Milliseconds since the epoch, which stamps what
   *   the sweep writes.
   * @returns {Promise<object>} `{ tabs, entries }`: the tabs it removed, and
   *   the entries it added.
   */
  async archiveIdle(name, { at, ...sweep }, now = SvalClock.now()) {
    const swept = await this.post("archiveIdle", [
      {
        archive: name,
        sweep,
        root: this.#root,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        timerNow: at,
      },
    ]);
    if (swept.tabs.length) {
      this.#changed();
      SvalLog.tree(`archive idle: removed ${idsForLog(swept.tabs)}`);
    }
    return swept;
  }

  /**
   * Archives the tabs of `ids` into the Archive document `name` now, each
   * with its split when it is a pane, as one write (archive controls spec
   * §6), writing the Archive first as the sweep does.
   *
   * @param {string} name The Archive's document name.
   * @param {string[]} ids Tabs' node ids.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<object>} `{ tabs, entries }`, as {@link archiveIdle}.
   */
  async archiveNow(name, ids, now = SvalClock.now()) {
    const caller = callerForLog(new Error().stack);
    const swept = await this.post("archiveNow", [
      {
        archive: name,
        ids,
        root: this.#root,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        timerNow: this.#timerNowFor(name),
      },
    ]);
    if (swept.tabs.length) {
      this.#changed();
      SvalLog.tree(
        `archive now: removed ${idsForLog(swept.tabs)} from ${caller}`
      );
    }
    return swept;
  }

  /**
   * Adds an entry to the Archive document `name` for each tab another
   * browser archived (idle-tab archive spec §7.6), writing the Archive
   * before it changes, as {@link archiveIdle} does.
   *
   * @param {string} name The Archive's document name.
   * @param {object[]} entries `{ tab, title, url, workspace, workspaceName,
   *   closedAt }`: `tab` a fresh id for each, `closedAt` milliseconds since
   *   the epoch.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<string[]>} the entries' ids.
   */
  async importArchived(name, entries, now = SvalClock.now()) {
    const ids = await this.post("importArchived", [
      {
        archive: name,
        entries,
        root: this.#root,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        timerNow: this.#timerNowFor(name),
      },
    ]);
    if (ids.length) {
      this.#changed();
    }
    return ids;
  }

  /**
   * Removes entries from the Archive document `name`, for a site the user
   * forgot, writing the Archive before it changes, as
   * {@link archiveIdle} does.
   *
   * @param {string} name The Archive's document name.
   * @param {string[]} ids The entries' ids.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<string[]>} the ids of the entries removed.
   */
  async forgetArchived(name, ids, now = SvalClock.now()) {
    const removed = await this.post("forgetArchived", [
      {
        archive: name,
        ids,
        root: this.#root,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        timerNow: this.#timerNowFor(name),
      },
    ]);
    if (removed.length) {
      this.#changed();
    }
    return removed;
  }

  /**
   * Adds an entry to the Archive document `name` for a Peek's page (archive
   * controls spec §4), writing the Archive before it changes, as
   * {@link importArchived} does. The address is this device's own, so it
   * carries the `local` mark every write of an address does.
   *
   * @param {string} name The Archive's document name.
   * @param {object} peek `{ tab, title, url, icon, jar }`: `tab` a fresh id,
   *   `jar` the workspace whose cookie jar the Peek used, or null for the
   *   shared jar.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<string>} the entry's id.
   */
  async archivePeek(name, peek, now = SvalClock.now()) {
    const id = await this.post("archivePeek", [
      {
        archive: name,
        peek: { ...peek, local: !syncableAddress(peek.url) },
        root: this.#root,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        timerNow: this.#timerNowFor(name),
      },
    ]);
    this.#changed();
    return id;
  }

  /**
   * Marks Archive entry `entry` of document `name` restored, for a Peek's
   * entry the host opened itself, writing the Archive before it changes, as
   * {@link importArchived} does.
   *
   * @param {string} name The Archive's document name.
   * @param {string} entry The entry's id.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<void>}
   */
  async markRestored(name, entry, now = SvalClock.now()) {
    await this.post("markRestored", [
      {
        archive: name,
        entry,
        root: this.#root,
        keyBytes: this.#localKey,
        deviceId: this.#deviceId,
        now,
        timerNow: this.#timerNowFor(name),
      },
    ]);
    this.#changed();
  }

  /**
   * Restores Archive entry `entry` from document `name` into the tree, as a
   * new tab, or with the rest of its split as a new split (idle-tab archive
   * spec §2).
   *
   * @param {string} name The Archive's document name.
   * @param {object} restore
   * @param {string} restore.entry The entry's id.
   * @param {string} restore.current The workspace it goes to when its own
   *   is gone.
   * @param {string[]} restore.ids The new nodes' ids, as many as the
   *   entry's `restoreIds`.
   * @param {number} [now] Milliseconds since the epoch.
   * @returns {Promise<object>} `{ tabs, split, workspace }`.
   */
  async restore(name, { entry, current, ids }, now = SvalClock.now()) {
    this.#changed();
    const caller = callerForLog(new Error().stack);
    const restored = await this.post("restore", [
      { archive: name, entry, current, ids, deviceId: this.#deviceId, now },
    ]);
    SvalLog.tree(
      `restore from archive: entry ${idsForLog([entry])} made ${idsForLog(ids)} workspace ${idsForLog([restored?.workspace])} from ${caller}`
    );
    return restored;
  }

  /**
   * The node id of the visit this device made to `url` at `visitedAt`.
   *
   * @param {string} url
   * @param {number} visitedAt Milliseconds since the epoch.
   * @returns {Promise<string>}
   */
  async visitId(url, visitedAt) {
    return this.post("visitId", [this.#deviceId, url, visitedAt]);
  }

  /**
   * The node id of the page node for `page` in the `markup` document.
   *
   * @param {string} page The page's address.
   * @returns {Promise<string>}
   */
  async markupPageId(page) {
    return this.post("markupPageId", [page]);
  }

  /**
   * What device `deviceHex`'s files for document `name` are called in the
   * shared folder, as a step's `sharedPeers` names the files it read: its
   * `.json` file, and the `.loro` file it keeps once the document has moved
   * to Loro.
   *
   * @param {string} name The document name.
   * @param {string} deviceHex The device's id, as hex.
   * @returns {Promise<string[]>}
   */
  async filesOf(name, deviceHex) {
    const { own } = await this.post("layout", [
      {
        workspace: name,
        keyBytes: this.#syncKey,
        deviceId: Uint8Array.from(deviceHex.match(/../g) ?? [], byte =>
          parseInt(byte, 16)
        ),
      },
    ]);
    return own;
  }

  /** This device's id as the engine spells it: 32 lowercase hex digits. */
  get deviceIdHex() {
    return toHex(this.#deviceId);
  }

  /**
   * The node id of the favorite whose Places guid is `guid`.
   *
   * @param {string} guid A Places guid.
   * @returns {Promise<string>}
   */
  async favoriteId(guid) {
    return this.post("favoriteId", [guid]);
  }

  /**
   * Whether a folder named `name`, picked as the shared folder, is Sval's own
   * directory in it, so that the folder holding it is the one chosen.
   *
   * @param {string} name The picked folder's own name.
   * @returns {Promise<boolean>}
   */
  async isTopDirName(name) {
    return this.post("isTopDirName", [name]);
  }

  /**
   * The engine's name for {@link TOP_DIR}.
   *
   * @returns {Promise<string>}
   */
  async topDirName() {
    return this.post("topDirName", []);
  }

  /**
   * The node id of setting `key`.
   *
   * @param {string} key A setting's key.
   * @returns {Promise<string>}
   */
  async settingId(key) {
    return this.post("settingId", [key]);
  }

  /**
   * Notes a local change: one more unpublished, and settings read anew. On
   * the profile's engine it also asks for the pass that publishes it, so no
   * caller has to. An engine made for a join's candidate, or by a test for
   * itself, runs only the passes it is asked for: a candidate's document is
   * published when the join decides, and never before.
   */
  #changed() {
    this.#changes++;
    this.#settingsRead.clear();
    if (this === sharedEngine) {
      this.#passSoon();
    }
  }

  /**
   * Tells the profile's engine that a window holds a page's address or title
   * for the document and has yet to write it (`SvalTabObserver`), so the
   * clock runs as for a change: its flusher writes it, and the pass after
   * publishes it.
   */
  contentWaiting() {
    if (this === sharedEngine) {
      this.#passSoon();
    }
  }

  /**
   * Has the clock call `fn({ idle })` before each pass it runs, and wait for
   * what `fn` returns: a window writes what its tabs hold for the document
   * (`SvalTabObserver`), so the pass publishes it in the same file. `idle`
   * is true when the clock runs for the shared folder alone, with no change
   * waiting. A flusher that returns nothing is not waited for.
   *
   * **The clock exchanges files with the shared folder only while a flusher
   * is registered**, which is while a window's tabs are attached. So no
   * exchange runs on its own with no window open, during first run, or in a
   * window a pending pairing holds before it has a Workspace: a joining
   * device must publish nothing before its claim lands (first-run spec
   * §3.4). A change still publishes itself then.
   *
   * @param {Function} fn
   * @returns {Function} removes `fn`.
   */
  addFlusher(fn) {
    this.#flushers.add(fn);
    this.#setClock();
    return () => {
      this.#flushers.delete(fn);
      this.#setClock();
    };
  }

  /**
   * Asks for a pass soon to take in changes a direct connection brought
   * ({@link receiveDirect}), which run one with nothing unpublished here.
   */
  requestArrivalPass() {
    this.#passSoon({ always: true });
  }

  /**
   * Whether this device exchanges files through a shared folder under a sync
   * key, which direct sync needs.
   *
   * @returns {boolean}
   */
  get shares() {
    return !this.#sharesNowhere();
  }

  /**
   * The tag a computer announces beside `nonce` on the local network, under
   * this device's sync key.
   *
   * @param {Uint8Array} nonce 16 random bytes.
   * @returns {Promise<Uint8Array>}
   */
  directTag(nonce) {
    return this.post("directTag", [this.#syncKey, nonce]);
  }

  /**
   * Starts this device's end of a direct connection, under its sync key.
   *
   * @param {string} id The host's id for it.
   * @param {string} document The document it syncs.
   * @param {boolean} starts Whether this device opened the socket.
   * @returns {Promise<object>} The worker's step: `{ id, output, changed,
   *   other, isKept }` or `{ id, closed }`.
   */
  openDirect(id, document, starts) {
    return this.post("openDirect", [
      {
        id,
        document,
        starts,
        keyBytes: this.#syncKey,
        deviceId: this.#deviceId,
        now: this.#monotonic(),
      },
    ]);
  }

  /**
   * @param {string} id A direct connection.
   * @param {Uint8Array} bytes What its other end sent.
   * @returns {Promise<object>} The worker's step, as {@link openDirect}'s.
   */
  receiveDirect(id, bytes) {
    return this.post("receiveDirect", [id, bytes, this.#monotonic()]);
  }

  /**
   * Gives every direct connection what its other end lacks.
   *
   * @returns {Promise<object[]>} The worker's step for each.
   */
  advanceDirect() {
    return this.post("advanceDirect", [this.#monotonic()]);
  }

  /**
   * Sends where tabs are being read on direct connections `ids`.
   *
   * @param {string[]} ids
   * @param {object[]} places
   * @returns {Promise<object>} `{ steps, waits }`: the worker's step for
   *   each, and whether a place waits for {@link advanceDirect} a second
   *   later.
   */
  placeDirect(ids, places) {
    return this.post("placeDirect", [ids, places, this.#monotonic()]);
  }

  /** @param {string[]} ids Direct connections whose sockets have closed. */
  closeDirect(ids) {
    return this.post("closeDirect", [ids]);
  }

  /**
   * Runs a pass soon, to publish a change just made: {@link PASS_DELAY_MS}
   * after the last change, and {@link PASS_DELAY_MAX_MS} after the first at
   * most, so a burst of changes is one pass and one file. The pass runs in
   * the background: every pass listener draws it, and a due shared step
   * starts. Nothing runs when nothing is unpublished by then. A pass a
   * person is waiting on goes through {@link sync}.
   *
   * @param {object} [options]
   * @param {boolean} [options.always] Run the pass with nothing unpublished
   *   too, for listeners waiting on one.
   */
  #passSoon({ always = false } = {}) {
    this.#passAlways ||= always;
    const now = this.#monotonic();
    this.#changeDueBy ??= now + this.#passDelayMaxMs;
    this.#changeDue = Math.min(now + this.#passDelayMs, this.#changeDueBy);
    this.#setClock();
  }

  /**
   * How long until the clock runs for the shared folder alone, or null when
   * it does not: see {@link addFlusher}. A step running sets the clock when
   * it ends, and so does a run of the clock, whose pass may be about to
   * start the step. A folder no step has run for is one somebody has just chosen
   * or taken a key for, and their own pass runs its first step, so the clock
   * waits {@link SHARED_RETRY_MS} before it runs one.
   *
   * @returns {number|null} milliseconds.
   */
  #idleWait() {
    if (
      !this.#flushers.size ||
      this.#sharesNowhere() ||
      this.#sharedStep ||
      this.#clockRuns
    ) {
      return null;
    }
    const due =
      this.#sharedLastRun === null
        ? this.#sharedRetryMs
        : this.#sharedStepDueIn(SvalClock.now());
    return Math.max(due, this.#idleNotBefore - this.#monotonic());
  }

  /**
   * Sets the clock's one timer for whichever comes first, the pass a change
   * asked for or the next shared step, or stops it when neither is waited
   * for. Only the profile's engine has a clock ({@link #changed}).
   */
  #setClock() {
    clearTimeout(this.#clockTimer);
    this.#clockTimer = null;
    if (this.#terminated || this !== sharedEngine) {
      return;
    }
    const change =
      this.#changeDue === null
        ? null
        : Math.max(0, this.#changeDue - this.#monotonic());
    const idle = this.#idleWait();
    if (change === null && idle === null) {
      return;
    }
    const forChange = change !== null && (idle === null || change <= idle);
    this.#clockTimer = setTimeout(
      () => {
        this.#clockTimer = null;
        this.#runClock(forChange);
      },
      forChange ? change : idle
    );
  }

  /**
   * The clock's timer fired: every flusher writes what it holds, then one
   * background pass runs if something is unpublished or a shared step is
   * due. `browser.sval.sync.background.enabled` off runs the flushers and
   * no pass.
   *
   * The flushers run here alone, never from a pass somebody awaits: a
   * flusher waits on its window's queue, and a task on that queue may be
   * the one awaiting the pass.
   *
   * A pass that fails is run again {@link PASS_DELAY_MAX_MS} later while a
   * window is attached, with no change to ask for it: the change it left
   * unpublished is saved once the profile can be written, and the window's
   * message about the failure goes.
   *
   * @param {boolean} forChange Whether the timer was set for a change.
   */
  async #runClock(forChange) {
    let always = false;
    if (forChange) {
      this.#changeDue = null;
      this.#changeDueBy = null;
      always = this.#passAlways;
      this.#passAlways = false;
    }
    let passed = false;
    let failed = false;
    this.#clockRuns++;
    try {
      await Promise.all(
        Array.from(this.#flushers, async flush => {
          try {
            await flush({ idle: !forChange });
          } catch (err) {
            SvalLog.warn(`a flusher failed: ${describeError(err)}`);
          }
        })
      );
      const document =
        this.#lastDocument ?? this.#extraDocuments.keys().next().value;
      const now = SvalClock.now();
      if (
        !this.#terminated &&
        this === sharedEngine &&
        document &&
        Services.prefs.getBoolPref(BACKGROUND_PASSES_PREF, true) &&
        (always ||
          this.#changes !== this.#publishedChanges ||
          (this.#flushers.size &&
            !this.#sharesNowhere() &&
            !this.#sharedStep &&
            this.#sharedStepDue(now)))
      ) {
        failed = true;
        await this.sync(document, now, { shared: "background" });
        failed = false;
        passed = true;
      }
    } catch (err) {
      SvalLog.warn(`a pass Sval ran on its own failed: ${describeError(err)}`);
    }
    this.#clockRuns--;
    const mono = this.#monotonic();
    if (!passed && (failed || !forChange)) {
      this.#idleNotBefore = mono + this.#sharedRetryMs;
    }
    if (failed && this.#flushers.size && this.#changeDue === null) {
      this.#changeDue = this.#changeDueBy = mono + this.#passDelayMaxMs;
    }
    this.#setClock();
  }

  /**
   * Runs one pass for `document` if this device holds a change no completed
   * pass has seen, and does nothing otherwise.
   *
   * Every pass runs every extra document as well, so a change to any of them
   * is published by a pass over the tree.
   *
   * @param {string} [document] The document to sync. Defaults to the tree the
   *   last pass synced, or the first extra document when no tree pass has
   *   run.
   * @returns {Promise<object|null>} the pass's report, or null when none ran.
   */
  async publishPending(
    document = this.#lastDocument ?? this.#extraDocuments.keys().next().value
  ) {
    if (
      this.#terminated ||
      !document ||
      this.#changes === this.#publishedChanges
    ) {
      return null;
    }
    // The profile only. Quitting must never start a helper, and the shared
    // folder catches up at the next launch.
    return this.sync(document, SvalClock.now(), { shared: "skip" });
  }

  /**
   * Runs `steps` one after another and hands them to the shutdown blocker,
   * which awaits them before the final pass. A closing window hands its last
   * writes over here, because nothing else is left to await them.
   *
   * The steps are chained here, in this module, because those writes end
   * after the window has gone, and Gecko runs no promise callback of a window
   * whose document has gone (`CallSetup::GetActiveGlobalObjectForCall`): a
   * chain the window built would never settle. A step that fails is logged,
   * and the next one runs.
   *
   * @param {...(Promise|Function)} steps Each a promise, or a function called
   *   once the step before has settled, answering a value or a promise.
   */
  finishBeforeShutdown(...steps) {
    const run = async () => {
      for (const step of steps) {
        try {
          await (typeof step === "function" ? step() : step);
        } catch (err) {
          SvalLog.error(
            `a closing window's last write failed: ${describeError(err)}`
          );
        }
      }
    };
    const tracked = run().finally(() => this.#pendingFlushes.delete(tracked));
    this.#pendingFlushes.add(tracked);
  }

  /**
   * The shutdown blocker's work: wait for what closing windows handed over,
   * then publish whatever is still unpublished. A join in flight is not
   * waited for: this engine's document is this profile's throughout one
   * (`SvalKeyJoin`).
   *
   * @returns {Promise<void>}
   */
  async publishBeforeShutdown() {
    await this.closedWindowsFlushed();
    await this.publishPending();
  }

  /**
   * Settles once every flush a closing window handed over
   * ({@link finishBeforeShutdown}) has.
   *
   * @returns {Promise<void>}
   */
  async closedWindowsFlushed() {
    await Promise.allSettled(this.#pendingFlushes);
  }

  /**
   * Stops the worker, and with it any final pass. A post after this would
   * start a fresh worker holding an empty document, which is not this device's
   * state, so the shutdown blocker must not reach it.
   */
  terminate() {
    this.#terminated = true;
    // A worker started after this holds no file.
    this.#sharedHeld.clear();
    this.#stopFirstReading?.();
    clearTimeout(this.#clockTimer);
    this.#clockTimer = null;
    if (this === sharedEngine) {
      releaseShutdown();
    }
    super.terminate();
  }

  /**
   * The git tree id of `engine/` this engine was built from, which the worker
   * also logs at Info when it loads the engine (`docs/host-contract.md` §11).
   *
   * @returns {Promise<string>} A tree id, that id with `-dirty` for a build of
   *   a working tree with uncommitted changes in `engine/`, or "unknown".
   */
  async engineVersion() {
    return this.post("engineVersion");
  }

  /**
   * A fresh pairing code (spec §6.7). Pairing seals whatever key the caller
   * hands it, so this and the other pairing calls work the same on any
   * `SvalEngine`, whatever its own key and device id.
   *
   * @returns {Promise<string>} A 14-character grouped code.
   */
  async generatePairingCode() {
    return this.post("generatePairingCode");
  }

  /**
   * Seals `keyBytes` under `code` until `now + ttlMs`.
   *
   * @param {Uint8Array} keyBytes The 32-byte document key to hand off.
   * @param {string} code The code the seal opens under.
   * @param {number} now Milliseconds since the epoch.
   * @param {number} ttlMs How long the seal stays open.
   * @returns {Promise<Uint8Array>} The sealed file's bytes.
   */
  async sealPairing(keyBytes, code, now, ttlMs) {
    return this.post("sealPairing", [{ keyBytes, code, now, ttlMs }]);
  }

  /**
   * Recovers the key `bytes` sealed, given `code`. Rejects with code
   * `bad_pairing_code` for a wrong code and `malformed_pairing_file` for bytes
   * that are not a pairing file at all.
   *
   * @param {Uint8Array} bytes The sealed file's bytes.
   * @param {string} code The code to try.
   * @returns {Promise<Uint8Array>} The 32-byte document key.
   */
  async openPairing(bytes, code) {
    return this.post("openPairing", [{ bytes, code }]);
  }

  /**
   * A pairing file's expiry, without needing the code.
   *
   * @param {Uint8Array} bytes The sealed file's bytes.
   * @returns {Promise<number>} Milliseconds since the epoch.
   */
  async pairingExpiresAt(bytes) {
    return this.post("pairingExpiresAt", [{ bytes }]);
  }
}

/**
 * A document module's one instance for the process, over the profile's
 * engine (settings-sync spec §4.2). Every window starts it: the first call
 * for an engine makes and starts the instance, and every other caller,
 * concurrent or later, gets the same one, because the promise is recorded
 * before anything is awaited. A call for another engine stops the last
 * instance first: at once when it is made, so a start still waiting until it
 * can begin holds nothing up, and again once its start has settled.
 */
export class SvalProcessInstance {
  /** Makes the instance: `(engine, options) => instance or a promise of one`. */
  #make;

  /** `{ engine, sync, ready }`, or null. `sync` is null until made. */
  #entry = null;

  /**
   * @param {Function} make `(engine, options)`, answering an instance with
   *   `start()` and `stop()`, or a promise of one.
   */
  constructor(make) {
    this.#make = make;
  }

  /**
   * The instance for `engine`, started.
   *
   * @param {SvalEngine} engine The profile's engine.
   * @param {object} [options] Handed to `make`.
   * @returns {Promise<object>}
   */
  startFor(engine, options = {}) {
    if (this.#entry?.engine === engine) {
      return this.#entry.ready;
    }
    const previous = this.#entry;
    previous?.sync?.stop();
    const entry = { engine, sync: null, ready: null };
    entry.ready = (async () => {
      if (previous) {
        await previous.ready.catch(() => {});
        previous.sync?.stop();
      }
      const sync = await this.#make(engine, options);
      entry.sync = sync;
      try {
        await sync.start();
      } catch (err) {
        sync.stop();
        throw err;
      }
      return sync;
    })();
    this.#entry = entry;
    entry.ready.catch(() => {
      if (this.#entry === entry) {
        this.#entry = null;
      }
    });
    return entry.ready;
  }

  /**
   * @returns {{engine: object, sync: object|null}|null} the instance and the
   *   engine it runs over, or null. `sync` is null until it is made.
   */
  get shared() {
    return this.#entry
      ? { engine: this.#entry.engine, sync: this.#entry.sync }
      : null;
  }

  /** @returns {object|null} the instance, once made. */
  get instance() {
    return this.#entry?.sync ?? null;
  }

  /** Stops the instance and forgets it, for tests and shutdown. */
  async stop() {
    const entry = this.#entry;
    this.#entry = null;
    if (entry) {
      entry.sync?.stop();
      await entry.ready.catch(() => {});
      entry.sync?.stop();
    }
  }
}
