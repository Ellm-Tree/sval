/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";
import { SvalProcessInstance } from "moz-src:///browser/components/sval/SvalEngine.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  INSTALLED_BRANCH:
    "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
  entryOf: "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
  isSyncable: "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
  extensionStorageSync: "resource://gre/modules/ExtensionStorageSync.sys.mjs",
  storageSyncService:
    "resource://gre/modules/ExtensionStorageComponents.sys.mjs",
});

/** The engine document extensions' `storage.sync` data syncs under. */
export const EXTENSION_STORAGE_DOCUMENT = "extension-storage";

/**
 * What `ExtensionStorageSync` tells observers after `storage.sync` changes
 * on this device (`extension-storage-sync-changed.patch`).
 */
export const STORAGE_CHANGED_TOPIC = "ext.storage.sync-changed";

/**
 * How a node's setting key names what it holds: `[extId]` for the
 * extension's record id, `[extId, key]` for one key of its data. A JSON
 * array keeps every extension id and storage key apart, whatever characters
 * they hold.
 *
 * @param {string} setting A node's key.
 * @returns {?{extId: string, key: ?string}} null for a key this build does
 *   not write.
 */
function parseKey(setting) {
  let parts;
  try {
    parts = JSON.parse(setting);
  } catch {
    return null;
  }
  if (
    !Array.isArray(parts) ||
    !parts.every(part => typeof part === "string") ||
    (parts.length !== 1 && parts.length !== 2)
  ) {
    return null;
  }
  return { extId: parts[0], key: parts[1] ?? null };
}

/**
 * The document's extensions: each one's record id and its data, from the
 * nodes that hold them. A removed key is a node with no value.
 *
 * @param {object} nodes The document's settings, `{ key: value | null }`.
 * @returns {Map<string, {guid: ?string, data: object, settings: object}>}
 *   By extension id. `settings` maps each storage key to its node's key.
 */
function extensionsOf(nodes) {
  const extensions = new Map();
  const of = extId => {
    if (!extensions.has(extId)) {
      extensions.set(extId, { guid: null, data: {}, settings: {} });
    }
    return extensions.get(extId);
  };
  for (const [setting, value] of Object.entries(nodes)) {
    const parsed = parseKey(setting);
    if (!parsed) {
      continue;
    }
    const extension = of(parsed.extId);
    if (parsed.key === null) {
      if (typeof value?.guid === "string") {
        extension.guid = value.guid;
      }
      continue;
    }
    extension.settings[parsed.key] = setting;
    if (value && typeof value === "object" && "v" in value) {
      extension.data[parsed.key] = value.v;
    }
  }
  return extensions;
}

/**
 * @param {string[]} outgoing The bridge's BSOs, as JSON.
 * @param {Map} extensions The document's extensions, as
 *   {@link extensionsOf} reads them.
 * @returns {Set<string>} the extensions whose record `outgoing` deletes. A
 *   deletion carries only the record's id (`OutgoingBso::new_tombstone`).
 */
function clearedHere(outgoing, extensions) {
  const deleted = new Set(
    outgoing
      .map(json => JSON.parse(json))
      .filter(bso => JSON.parse(bso.payload).deleted)
      .map(bso => bso.id)
  );
  return new Set(
    [...extensions]
      .filter(([, extension]) => deleted.has(extension.guid))
      .map(([extId]) => extId)
  );
}

/**
 * Of `extIds`, the extensions the user still has whose copy this device
 * lacks: an entry stands for each (extension sync spec §3) and no add-on
 * here answers it. Their data is the other devices' to keep.
 *
 * @param {string[]} extIds
 * @returns {Promise<Set<string>>}
 */
async function keptElsewhere(extIds) {
  const kept = new Set();
  for (const extId of extIds) {
    if (
      lazy.entryOf(Services.prefs, lazy.INSTALLED_BRANCH + extId) &&
      !(await lazy.AddonManager.getAddonByID(extId))
    ) {
      kept.add(extId);
    }
  }
  return kept;
}

/**
 * Of `extIds`, the extensions installed here that don't sync
 * (`SvalExtensionSync`'s `isSyncable`): a sideloaded or policy-installed
 * extension, or one from a file. Any device holding the sync key writes the
 * document, so such an extension's `storage.sync` neither takes another
 * device's records nor goes out. An extension not installed here is held
 * for when it is added.
 *
 * @param {string[]} extIds
 * @returns {Promise<Set<string>>}
 */
async function notSyncing(extIds) {
  const refused = new Set();
  for (const extId of extIds) {
    const addon = await lazy.AddonManager.getAddonByID(extId);
    if (addon && !lazy.isSyncable(addon)) {
      refused.add(extId);
    }
  }
  return refused;
}

/**
 * The process's one instance: the store and its bridged engine are the
 * profile's one `storage-sync-v2.sqlite`, and two exchanges at once would
 * stage each other's records.
 */
const shared = new SvalProcessInstance((engine, options) =>
  SvalExtensionStorageSync.made(engine, options)
);

/**
 * Carries extensions' `storage.sync` data between devices (extension sync
 * spec §5). Gecko's Rust store keeps the data and merges it: its bridged
 * engine is what Firefox Sync drives (`BridgedEngine` in
 * `bridged_engine.sys.mjs`, `ExtensionStorageEngineBridge`), and Sval drives
 * it the same way, with the `extension-storage` document standing in for
 * the server. Each key of an extension's data is a node of its own, so two
 * devices that change different keys of one extension both keep their
 * change, as two settings do (settings-sync spec §2). One more node per
 * extension holds the id of its record, which the bridge keeps in its
 * mirror and needs back with every record it is handed.
 *
 * An exchange builds a record for each extension a pass brought a change
 * to, from all of that extension's nodes, and hands those records to the
 * bridge. It takes back what the bridge wants uploaded, writes the keys
 * whose values differ from the document's into it as one batch, and marks
 * the records uploaded once the write has landed. A record the write did
 * not take stays dirty in the store and goes out with the next exchange.
 *
 * **Nothing here logs an extension's id or its data.**
 */
export class SvalExtensionStorageSync {
  #engine;
  #store;
  #notify;
  #requestPass;
  #now;
  #keptElsewhere;
  #notSyncing;
  #queue = new SvalSerialQueue("extension storage");
  #started = false;
  #bridge = null;

  /** setting key -> its node id, as the engine derives it. */
  #ids = new Map();

  /**
   * Node ids a pass brought in that no exchange has handed the bridge yet,
   * because the exchange failed. Offered again by the next.
   */
  #retry = new Set();

  /**
   * Whether an exchange this session has handed the bridge every record the
   * document holds. Until one has, the store may lack what the document
   * holds: a pass that landed before the last quit and was never exchanged,
   * or a store Gecko made again after finding its file damaged
   * (`open_database.rs`). An upload from such a store would write the keys
   * it lacks as removed.
   */
  #caughtUp = false;

  /**
   * @param {object} options
   * @param {object} options.engine The profile's engine.
   * @param {Function} [options.store] Resolves to the Rust store
   *   (`WebExtStorageStore`). Defaults to the profile's.
   * @param {Function} [options.notify] `(extId, changes)`, telling the
   *   extension's `storage.onChanged` listeners. Defaults to
   *   `extensionStorageSync.notifyListeners`, as Firefox Sync's
   *   `_notifyPendingChanges` does.
   * @param {Function} [options.keptElsewhere] `(extIds)`, resolving to the
   *   ones the user still has on other devices and not on this one.
   * @param {Function} [options.notSyncing] `(extIds)`, resolving to the
   *   ones installed here that don't sync.
   * @param {Function} [options.requestPass] Asks for a pass soon.
   * @param {() => number} [options.now]
   */
  constructor({
    engine,
    store = () => lazy.storageSyncService.getStorageAreaInstance(),
    notify = (extId, changes) =>
      lazy.extensionStorageSync.notifyListeners(extId, changes),
    keptElsewhere: kept = keptElsewhere,
    notSyncing: refusing = notSyncing,
    requestPass = () => engine.requestPass(),
    now = () => SvalClock.now(),
  }) {
    this.#keptElsewhere = kept;
    this.#notSyncing = refusing;
    this.#engine = engine;
    this.#store = store;
    this.#notify = notify;
    this.#requestPass = requestPass;
    this.#now = now;
  }

  /**
   * Opens the document with this device's own file in it, so the first
   * pass's report names only what other devices brought, then runs one
   * exchange for what changed here while nothing was syncing. Idempotent.
   */
  async start() {
    if (this.#started) {
      return;
    }
    this.#started = true;
    await this.#engine.openDocument(EXTENSION_STORAGE_DOCUMENT, report =>
      this.#afterPass(report)
    );
    if (!this.#started) {
      return;
    }
    Services.obs.addObserver(this, STORAGE_CHANGED_TOPIC);
    this.#queue.post(() => this.#exchange([]));
  }

  stop() {
    if (!this.#started) {
      return;
    }
    this.#started = false;
    Services.obs.removeObserver(this, STORAGE_CHANGED_TOPIC);
  }

  /** @returns {Promise<void>} once every queued exchange is done. */
  whenIdle() {
    return this.#queue.idle();
  }

  /** A `storage.sync` change on this device. */
  observe() {
    if (this.#started) {
      this.#queue.post(() => this.#exchange([]));
    }
  }

  #afterPass(report) {
    const changed = report?.changedIds ?? [];
    if (this.#started && (changed.length || this.#retry.size)) {
      this.#queue.post(() => this.#exchange(changed));
    }
  }

  async #idOf(key) {
    if (!this.#ids.has(key)) {
      this.#ids.set(key, await this.#engine.settingId(key));
    }
    return this.#ids.get(key);
  }

  /**
   * One exchange, in the order `BridgedEngine` runs a sync: start, store
   * what came in, apply, upload, mark uploaded, tell the extensions what
   * changed, finish.
   *
   * Only records a pass brought in are stored: the bridge takes a record it
   * is handed as news from another device, and a record it has already seen
   * handed again would undo a `clear()` made here since (`plan_incoming`:
   * "Incoming data, removed locally. Server wins."). A session's first
   * exchange stores every record ({@link #caughtUp}) but those of an
   * extension cleared here, which the bridge names before anything is
   * stored. Handed again, a record the store has seen merges against the
   * store's own copy of it and changes nothing.
   *
   * @param {string[]} changed Node ids the pass brought in.
   */
  async #exchange(changed) {
    if (!this.#started) {
      return;
    }
    const wanted = new Set([...changed, ...this.#retry]);
    try {
      const store = await this.#store();
      this.#bridge ??= await store.bridgedEngine();
      const bridge = this.#bridge;
      const nodes = await this.#engine.settings(EXTENSION_STORAGE_DOCUMENT);
      const extensions = extensionsOf(nodes);
      // An extension removed from this device alone keeps its data on the
      // others: its record is handed back every exchange, so the bridge
      // takes the document's copy over this device's cleared one, and none
      // of it is uploaded.
      const kept = await this.#keptElsewhere([...extensions.keys()]);
      const touched = new Set(kept);
      for (const setting of Object.keys(nodes)) {
        const parsed = parseKey(setting);
        if (parsed && wanted.has(await this.#idOf(setting))) {
          touched.add(parsed.extId);
        }
      }
      await bridge.syncStarted();
      try {
        if (!this.#caughtUp) {
          // With nothing stored yet, the bridge answers what this device
          // has to upload, a deletion for each extension cleared here.
          const cleared = clearedHere(await bridge.apply(), extensions);
          for (const extId of extensions.keys()) {
            if (!cleared.has(extId)) {
              touched.add(extId);
            }
          }
          // The answer is staged in the bridge's temporary tables
          // (`stage_outgoing`), and a second `apply` staging it again is
          // refused. Starting again empties them.
          await bridge.syncStarted();
        }
        const refused = await this.#notSyncing([...touched]);
        const incoming = [];
        for (const extId of touched) {
          if (refused.has(extId)) {
            continue;
          }
          const { guid, data } = extensions.get(extId);
          if (guid) {
            const record = { id: guid, extId, data: JSON.stringify(data) };
            incoming.push(
              JSON.stringify({ id: guid, payload: JSON.stringify(record) })
            );
          }
        }
        if (incoming.length) {
          await bridge.storeIncoming(incoming);
        }
        this.#retry.clear();
        await this.#upload(bridge, await bridge.apply(), extensions, kept);
        this.#caughtUp = true;
        await this.#tellExtensions(store);
      } finally {
        await bridge.syncFinished();
      }
    } catch (err) {
      for (const id of wanted) {
        this.#retry.add(id);
      }
      SvalLog.warn(`extension storage did not sync: ${SvalLog.errorName(err)}`);
    }
  }

  /**
   * Writes what the bridge wants uploaded into the document as one batch,
   * then marks it uploaded. Only a key whose value differs from the
   * document's is written, and a key the record lacks is written as
   * removed. A deletion carries only the record's id
   * (`OutgoingBso::new_tombstone`), and removes every key of the extension
   * whose record that is; one for a record no device was given has nothing
   * to write, and is marked uploaded as it is. An extension's record id is
   * written once, by the first device to upload it.
   *
   * @param {object} bridge
   * @param {string[]} outgoing The bridge's BSOs, as JSON.
   * @param {Map} extensions The document's extensions, as `extensionsOf`
   *   reads them.
   * @param {Set<string>} kept Extensions whose records stay out: the ones
   *   the user has on other devices and not on this one. Each stays dirty
   *   in the store until the document's copy replaces it. An extension
   *   installed here that doesn't sync stays out too.
   */
  async #upload(bridge, outgoing, extensions, kept) {
    if (!outgoing.length) {
      return;
    }
    const bsos = outgoing.map(json => {
      const bso = JSON.parse(json);
      const record = JSON.parse(bso.payload);
      const extId = record.deleted
        ? [...extensions].find(([, e]) => e.guid === bso.id)?.[0]
        : record.extId;
      return { bso, record, extId };
    });
    const refused = await this.#notSyncing(
      bsos.map(({ extId }) => extId).filter(Boolean)
    );
    const ops = [];
    const ids = [];
    const set = (setting, value) =>
      ops.push({
        kind: "setSetting",
        key: setting,
        valueJson: value === null ? null : JSON.stringify(value),
      });
    for (const { bso, record, extId } of bsos) {
      let data = {};
      if (kept.has(extId) || refused.has(extId)) {
        continue;
      }
      ids.push(bso.id);
      if (record.deleted) {
        if (!extId) {
          continue;
        }
      } else {
        data = JSON.parse(record.data);
      }
      const held = extensions.get(extId) ?? { guid: null, data: {} };
      if (!held.guid) {
        set(JSON.stringify([extId]), { guid: bso.id });
      }
      for (const [key, value] of Object.entries(data)) {
        if (
          !(key in held.data) ||
          JSON.stringify(held.data[key]) !== JSON.stringify(value)
        ) {
          set(JSON.stringify([extId, key]), { v: value });
        }
      }
      for (const key of Object.keys(held.data)) {
        if (!(key in data)) {
          set(JSON.stringify([extId, key]), null);
        }
      }
    }
    const now = this.#now();
    if (ops.length) {
      await this.#engine.mutate({
        kind: "batch",
        document: EXTENSION_STORAGE_DOCUMENT,
        ops,
        now,
      });
      this.#requestPass();
    }
    await bridge.setUploaded(now, ids);
  }

  /**
   * Fires `storage.onChanged` for what the exchange applied, as
   * `ExtensionStorageEngineBridge._notifyPendingChanges` does. A listener
   * that throws costs only its own extension.
   *
   * @param {object} store
   */
  async #tellExtensions(store) {
    for (const change of await store.getSyncedChanges()) {
      try {
        this.#notify(change.extId, JSON.parse(change.changes));
      } catch (err) {
        SvalLog.warn(
          `an extension was not told of synced storage: ${SvalLog.errorName(err)}`
        );
      }
    }
  }

  /**
   * Starts extension storage sync for `engine`, once for the process.
   *
   * @param {object} engine The profile's engine.
   * @param {object} [options] As the constructor takes.
   * @returns {Promise<SvalExtensionStorageSync>}
   */
  static startFor(engine, options = {}) {
    return shared.startFor(engine, options);
  }

  /**
   * @param {object} engine
   * @param {object} options
   * @returns {SvalExtensionStorageSync}
   */
  static made(engine, options) {
    return new SvalExtensionStorageSync({ engine, ...options });
  }

  /** Stops the process's instance, for tests and shutdown. */
  static stopShared() {
    return shared.stop();
  }
}
