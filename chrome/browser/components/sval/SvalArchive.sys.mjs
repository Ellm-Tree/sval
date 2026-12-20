/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Archiving idle tabs (idle-tab archive spec): a tab nobody
 * has used for a while leaves the tree and goes to the Archive, a synced
 * document of its own that keeps each entry for the retention period. The
 * History sidebar lists it (`SvalHistorySidebar`), and a click there brings
 * the tab back.
 *
 * The engine decides what is idle and what an entry holds. This module runs
 * the sweep on the profile's tree, after a pass that reached the shared
 * folder or, with none, after any pass, at most every 30 minutes (spec
 * §7.1); it hands the engine the tabs only a live window can say are in use
 * (spec §4.3), and whether tabs in groups and splits go too (archive
 * controls spec §3). A private window's tree is never swept: it is not this
 * engine's.
 *
 * The user archives tabs by hand from a tab's menu and the Launcher, and
 * marks tabs Never Archive, which the sweep passes over (archive controls
 * spec §5, §6). An idle Peek's page goes to the Archive too (`SvalPeek`,
 * archive controls spec §7), as an entry with no tab in the tree, and
 * restoring one opens a new Peek.
 *
 * **Addresses and titles are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import {
  SvalEngine,
  SvalProcessInstance,
} from "moz-src:///browser/components/sval/SvalEngine.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PAGE_ANSWER_MS: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  refusedAddress:
    "moz-src:///browser/components/sval/SvalSyncableAddress.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  SvalLocalSettings:
    "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalRestore: "moz-src:///browser/components/sval/SvalRestore.sys.mjs",
  SvalSettingsRegistry:
    "moz-src:///browser/components/sval/SvalSettingsRegistry.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});

/** The Archive's document (host contract §10, "The Archive"). */
export const ARCHIVE_DOCUMENT = "archive";

/** Notified, with no subject, when the Archive's entries may have changed. */
export const ARCHIVE_CHANGED_TOPIC = "sval-archive-changed";

/** The global choice, synced (spec §5). */
export const AUTO_ARCHIVE_PREF = "browser.sval.tabs.autoArchive";

/** How many days an entry is kept, synced (spec §5). */
export const RETENTION_PREF = "browser.sval.tabs.archiveRetentionDays";

/**
 * Whether the sweep takes tabs in groups and splits, synced (archive
 * controls spec §2, §3).
 */
export const GROUPS_AND_SPLITS_PREF =
  "browser.sval.tabs.archiveGroupsAndSplits";

export const NEVER = "never";

/** What turning archiving on chooses (spec §5). */
export const DEFAULT_CHOICE = "7d";

/** The times a tab may go unused before it is archived, shortest first. */
export const ARCHIVE_TIMES = Object.freeze([
  Object.freeze({ value: "12h", label: "12 Hours" }),
  Object.freeze({ value: "24h", label: "24 Hours" }),
  Object.freeze({ value: "7d", label: "7 Days" }),
  Object.freeze({ value: "30d", label: "30 Days" }),
]);

export const RETENTION_DAYS = Object.freeze([7, 30, 90]);

/** The retention a profile that has chosen none, or chosen out of range, keeps. */
const DEFAULT_RETENTION_DAYS = 30;

const CHOICES = new Set([...ARCHIVE_TIMES.map(t => t.value), NEVER]);

/** What `SvalSettingsSync` lets a synced value of each pref be. */
export const SYNC_RULES = Object.freeze({
  [AUTO_ARCHIVE_PREF]: Object.freeze({ accepts: value => CHOICES.has(value) }),
  [RETENTION_PREF]: Object.freeze({
    accepts: value => RETENTION_DAYS.includes(value),
  }),
  [GROUPS_AND_SPLITS_PREF]: Object.freeze({
    accepts: value => typeof value === "boolean",
  }),
});

/**
 * @param {string} choice One of the choices, or anything else.
 * @returns {string} how a menu names it.
 */
export function choiceLabel(choice) {
  return (
    ARCHIVE_TIMES.find(time => time.value === choice)?.label ??
    (choice === NEVER ? "Never" : choice)
  );
}

/** How often the sweep runs at most (spec §7.1). */
const SWEEP_EVERY_MS = 30 * 60 * 1000;

const DAY_MS = 24 * 60 * 60 * 1000;

/**
 * Whether only `tab`'s live page says it is in use (spec §4.3): it is
 * playing audio or kept loaded, in picture-in-picture or a call, or holds
 * form data, asked as `SvalTabs`' discard asks it, after a flush. A page
 * whose process did not answer the flush in time may hold work, so it is in
 * use too, and so is a page that says it may not unload
 * (`SvalFirefox.pageAllowsUnload`): archiving it would close its tab behind
 * a leave prompt nobody asked for. A Peek's page is asked the same (archive
 * controls spec §7).
 *
 * @param {Window} win The window `tab` is in.
 * @param {object} tab A Firefox tab.
 * @returns {Promise<boolean>}
 */
export async function pageInUse(win, tab) {
  if (tab.soundPlaying || tab.undiscardable) {
    return true;
  }
  // A lazy tab holds no page, and no form data.
  if (lazy.SvalFirefox.isLazy(tab)) {
    return false;
  }
  return (
    lazy.SvalFirefox.isInPictureInPictureOrCall(tab) ||
    (tab.linkedBrowser?.isRemoteBrowser &&
      !(await lazy.SvalFirefox.flushState(win, tab))) ||
    lazy.SvalFirefox.hasFormData(tab) ||
    !(await lazy.SvalFirefox.pageAllowsUnload(tab, lazy.PAGE_ANSWER_MS))
  );
}

/**
 * The tabs only a live window can say are in use (spec §4.3): the tab each
 * normal window shows, which keeps its whole split with it, and each tab
 * {@link pageInUse} answers true for.
 *
 * @returns {Promise<string[]>} their node ids.
 */
export async function liveExemptions() {
  const exempt = new Set();
  for (const win of Services.wm.getEnumerator("navigator:browser")) {
    if (win.closed || lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
      continue;
    }
    for (const tab of lazy.SvalTabs.hasTabStrip(win)
      ? lazy.SvalTabs.allTabs(win)
      : []) {
      const id = lazy.SvalTabs.nodeIdOf(tab);
      if (!id || exempt.has(id)) {
        continue;
      }
      if (tab.selected || (await pageInUse(win, tab))) {
        exempt.add(id);
      }
    }
  }
  return [...exempt];
}

/** The process's one instance, over the profile's engine. */
const shared = new SvalProcessInstance(
  (engine, options) =>
    new SvalArchive({
      engine,
      canBegin: () => SvalEngine.pastFirstRun,
      ...options,
    })
);

/**
 * The sweep and the Archive for one engine: what the panel, the History
 * sidebar and Settings reach through {@link SvalArchive.instance}.
 */
export class SvalArchive {
  #engine;
  #canBegin;
  #settings;
  #exempt;
  #prefs;
  #now;
  #timerNow;
  #requestPass;

  #started = false;
  #begun = false;
  #stopListening = [];

  /** Every sweep and restore, in order. */
  #queue = new SvalSerialQueue("archive");

  /** When the last sweep began, or null before the first. */
  #lastSweep = null;

  /**
   * Whether a pass this session has merged the settings document, and
   * whether it was registered when the last pass ended. Entries expire only
   * once the first is true, so a device starting with a stale retention
   * period drops nothing a longer period keeps (spec §7.1).
   */
  #settingsMerged = false;
  #settingsHeld = false;

  /** Whether the Archive's document is registered, so it can be listed. */
  #opened = false;

  /** Settles once the Archive's document is registered. */
  #whenOpened = Promise.withResolvers();

  /**
   * @param {object} options
   * @param {object} options.engine The profile's engine.
   * @param {() => boolean} [options.canBegin] Whether this device's sync key
   *   is settled.
   * @param {object} [options.settings] The profile's `SvalLocalSettings`
   *   store, where `lastActive` is; opened when absent.
   * @param {() => Promise<string[]>} [options.exempt] The tabs live checks
   *   keep; {@link liveExemptions} by default.
   * @param {object} [options.prefs] Where the two settings are read.
   * @param {() => number} [options.now] Milliseconds since the epoch.
   * @param {() => (number|null)} [options.timerNow] The time timers run
   *   on, or null until there is one (`SvalClock.timerNow`). It
   *   alone, with this device's record of when it saw each tab and entry,
   *   decides what is idle and what expires; `now` only stamps what is
   *   written. Until there is one nothing is archived or expired.
   * @param {Function} [options.requestPass] Asks for a pass soon.
   */
  constructor({
    engine,
    canBegin = () => true,
    settings = null,
    exempt = liveExemptions,
    prefs = Services.prefs,
    now = () => SvalClock.now(),
    timerNow = () => SvalClock.timerNow(),
    requestPass = () => engine.requestPass(),
  }) {
    this.#engine = engine;
    this.#canBegin = canBegin;
    this.#settings = settings;
    this.#exempt = exempt;
    this.#prefs = prefs;
    this.#now = now;
    this.#timerNow = timerNow;
    this.#requestPass = requestPass;
  }

  /**
   * Starts once this device's sync key is settled: at once if it is,
   * otherwise after the first pass that finds it so. Idempotent.
   */
  async start() {
    if (this.#started) {
      return;
    }
    this.#started = true;
    if (this.#canBegin()) {
      await this.#begin();
      return;
    }
    const stop = this.#engine.addPassListener(() => {
      if (this.#started && !this.#begun && this.#canBegin()) {
        this.#begin().catch(err =>
          SvalLog.warn(`the archive did not start: ${SvalLog.errorName(err)}`)
        );
      }
    });
    this.#stopListening.push(stop);
  }

  async #begin() {
    if (this.#begun) {
      return;
    }
    this.#begun = true;
    try {
      this.#settings ??= await lazy.SvalLocalSettings.openProfile();
      if (!this.#started) {
        return;
      }
      await this.#engine.openDocument(
        ARCHIVE_DOCUMENT,
        report => this.#afterPass(report),
        { timed: true }
      );
    } catch (err) {
      // Tried again by the next pass that finds it may begin.
      this.#begun = false;
      throw err;
    }
    this.#opened = true;
    this.#whenOpened.resolve();
    this.#stopListening.push(
      this.#engine.addPassListener(report => this.#onPass(report)),
      // A background shared step ends after its pass, so it is heard here.
      this.#engine.addSharedListener(report => {
        if (report.shared === "reached") {
          // With a shared folder, the settings that count are the ones a
          // step merged from it.
          if (
            report.exchanged &&
            lazy.SvalSettingsRegistry.SETTINGS_DOCUMENT in report.exchanged
          ) {
            this.#settingsMerged = true;
          }
          this.#sweepIfDue();
        }
      })
    );
    this.#notify();
  }

  stop() {
    this.#started = false;
    for (const stop of this.#stopListening.splice(0)) {
      stop();
    }
  }

  /** @returns {Promise<void>} once every sweep and restore asked for is done. */
  whenIdle() {
    return this.#queue.idle();
  }

  /** Whether the Archive is loaded, so there is a list to show. */
  get ready() {
    return this.#opened && this.#started;
  }

  /**
   * Every entry, newest first (host contract §10), each with `refused` for
   * an address another device wrote that no device opens,
   * which is listed and never restored.
   *
   * @returns {Promise<object[]>}
   */
  async entries() {
    const rows = await this.#engine.archived(ARCHIVE_DOCUMENT, this.#now());
    return rows.map(row => ({ ...row, refused: lazy.refusedAddress(row) }));
  }

  /**
   * Restores entry `entry` as a new tab, or with the rest of its split as a
   * new split, in its workspace or, with that gone, in `current`, and marks
   * it restored (spec §2). A Peek's entry opens a new Peek on its page
   * instead, in the cookie jar of the workspace it was in while that
   * workspace is still there, else in the shared jar, and is marked
   * restored once the Peek is open (archive controls spec §4).
   *
   * @param {string} entry The entry's id.
   * @param {string} current The workspace the window asking shows.
   * @returns {Promise<object>} `{ tabs, split, workspace }`, or `{ peek }`,
   *   the Peek's window, for a Peek's entry.
   */
  restore(entry, current) {
    return this.#queue.run(async () => {
      const row = await this.#restorable(entry);
      if (row.peek) {
        return this.#restorePeek(row);
      }
      const ids = Array.from({ length: row.restoreIds }, () =>
        crypto.randomUUID()
      );
      const restored = await this.#engine.restore(
        ARCHIVE_DOCUMENT,
        { entry, current, ids },
        this.#now()
      );
      this.#notify();
      this.#requestPass();
      return restored;
    });
  }

  /**
   * Restores entry `entry` into a new Peek on its page, whatever it was
   * archived from, and marks it restored. Only that page opens, whether or
   * not the tab was in a split. It loads in the cookie jar it was in while
   * that jar's Workspace is still there, else in the shared jar.
   *
   * @param {string} entry The entry's id.
   * @param {object} [options]
   * @param {object} [options.place] Where the Peek opens
   *   (`SvalPeek.dropPlace`).
   * @returns {Promise<{peek: Window}>}
   */
  restoreToPeek(entry, { place = null } = {}) {
    return this.#queue.run(async () =>
      this.#restorePeek(await this.#restorable(entry), place)
    );
  }

  /**
   * Opens entry `entry`'s page through `open`, and marks it restored. The
   * address is another device's as often as this one's, so it loads as a
   * tree tab's would (`SvalRestore.principalOf`) in jar `userContextId`,
   * never with the browser's own principal, and an entry no web page could
   * open is refused.
   *
   * @param {string} entry The entry's id.
   * @param {number} userContextId The jar the page loads in.
   * @param {(url: string, principal: nsIPrincipal) => *} open Opens the
   *   page, and throws when it does not.
   * @returns {Promise<void>}
   */
  openWith(entry, userContextId, open) {
    return this.#queue.run(async () => {
      const row = await this.#restorable(entry);
      const principal = lazy.SvalRestore.principalOf(row, userContextId);
      if (!principal) {
        throw Object.assign(
          new Error("sval: no web page could open that entry's address"),
          { code: "refused_entry" }
        );
      }
      await open(row.url, principal);
      await this.#engine.markRestored(ARCHIVE_DOCUMENT, row.id, this.#now());
      this.#notify();
      this.#requestPass();
    });
  }

  /**
   * Restores entry `entry` into Workspace `workspace` as a new tab, in that
   * Workspace's jar ({@link openWith}). The page opens as a Peek's
   * "Open In…" hands a page to a Workspace (`SvalPeek.openInFirstWorkspace`):
   * in the window showing it, or the frontmost one switched to it, at the
   * end of its list.
   *
   * @param {string} entry The entry's id.
   * @param {string} workspace
   * @returns {Promise<void>}
   */
  async restoreInto(entry, workspace) {
    const { nodes = {} } = await this.#engine.tree();
    return this.openWith(
      entry,
      lazy.SvalWorkspaceJar.userContextIdFor(nodes, workspace),
      async (url, principal) => {
        if (
          !(await lazy.SvalPeek.openInFirstWorkspace(
            Services.io.newURI(url),
            [workspace],
            { triggeringPrincipal: principal }
          ))
        ) {
          throw Object.assign(
            new Error("sval: that Workspace takes no page at that address"),
            { code: "refused_entry" }
          );
        }
      }
    );
  }

  /**
   * Entry `entry`, which a restore may open.
   *
   * @param {string} entry The entry's id.
   * @returns {Promise<object>} as {@link entries} lists it.
   */
  async #restorable(entry) {
    const row = (await this.entries()).find(each => each.id === entry);
    if (!row) {
      throw Object.assign(new Error("sval: no such Archive entry"), {
        code: "no_such_entry",
      });
    }
    if (row.refused) {
      throw Object.assign(
        new Error("sval: another device wrote that entry's address"),
        { code: "refused_entry" }
      );
    }
    return row;
  }

  /**
   * Opens entry `row`'s page in a new Peek, and marks it restored: a Peek's
   * entry in the jar its Peek used, a tab's in its Workspace's.
   *
   * @param {object} row An entry, as {@link entries} lists it.
   * @param {?object} [place] Where the Peek opens.
   * @returns {Promise<{peek: Window}>}
   */
  async #restorePeek(row, place = null) {
    const { nodes = {} } = await this.#engine.tree();
    const userContextId = lazy.SvalWorkspaceJar.userContextIdFor(
      nodes,
      row.peek ? row.peek.jar : row.workspace
    );
    // The entry may be another device's, so its address loads as a tree
    // tab's would, never with the browser's own principal.
    const triggeringPrincipal = lazy.SvalRestore.principalOf(
      row,
      userContextId
    );
    if (!triggeringPrincipal) {
      throw Object.assign(
        new Error("sval: no web page could open that entry's address"),
        { code: "refused_entry" }
      );
    }
    const peek = lazy.SvalPeek.open(Services.io.newURI(row.url), {
      triggeringPrincipal,
      userContextId,
      fromExternal: false,
      place,
    });
    await this.#engine.markRestored(ARCHIVE_DOCUMENT, row.id, this.#now());
    this.#notify();
    this.#requestPass();
    return { peek };
  }

  /**
   * One sweep (spec §4.2), queued behind any other.
   *
   * @returns {Promise<object>} `{ tabs, entries }`.
   */
  sweep() {
    return this.#queue.run(() => this.#sweepOnce());
  }

  async #sweepOnce() {
    // The last-active times are read once the exemptions are in, so a tab
    // the user selects while the open tabs are being checked counts as used.
    const exempt = await this.#exempt();
    const at = this.#timerNow();
    if (at === null) {
      return { tabs: [], entries: [] };
    }
    const swept = await this.#engine.archiveIdle(
      ARCHIVE_DOCUMENT,
      {
        default: this.#prefs.getStringPref(AUTO_ARCHIVE_PREF, NEVER),
        lastActive: this.#settings.lastActiveTimes(),
        exempt,
        groupsAndSplits: this.#prefs.getBoolPref(GROUPS_AND_SPLITS_PREF, false),
        at,
      },
      this.#now()
    );
    if (swept.tabs.length) {
      SvalLog.info(`archived ${swept.tabs.length} idle tabs`);
    }
    this.#afterArchiving(swept);
    const retention = this.#retention();
    if (retention !== undefined) {
      const expired = await this.#engine.expireArchive(
        ARCHIVE_DOCUMENT,
        retention,
        at
      );
      if (expired.length) {
        SvalLog.info(`expired ${expired.length} archive entries`);
        this.#notify();
        this.#requestPass();
      }
    }
    return swept;
  }

  /**
   * Archives the tabs of `ids` now, as one write, whatever their
   * workspace's choice, whether they are in use and whether they carry
   * Never Archive: a tab's menu's Archive Tab and the Launcher's Archive
   * command (archive controls spec §6). A pane takes its split with it, as
   * a sweep keeps a split whole. Queued behind any sweep or restore.
   *
   * @param {string[]} ids Tabs' node ids, at any depth, in no agent's
   *   workspace. The engine refuses the whole list when any is anything
   *   else.
   * @returns {Promise<object>} `{ tabs, entries }`.
   */
  archiveNow(ids) {
    return this.#queue.run(async () => {
      const swept = await this.#engine.archiveNow(
        ARCHIVE_DOCUMENT,
        ids,
        this.#now()
      );
      this.#afterArchiving(swept);
      return swept;
    });
  }

  /**
   * Sets Never Archive on every tab of `ids`, or clears it on all of them,
   * as one write (archive controls spec §5). The sweep passes over a tab
   * that carries it.
   *
   * @param {string[]} ids Tabs' node ids. The engine refuses the whole list
   *   when any is not a tab.
   * @param {boolean} on Whether to set the mark.
   * @returns {Promise<void>}
   */
  async setNeverArchive(ids, on) {
    await this.#engine.setNeverArchive(ids, on, this.#now());
    this.#requestPass();
  }

  /**
   * Adds an entry for a Peek's page (archive controls spec §4, §7), queued
   * behind any sweep or restore. The Peek has no tab in the tree, so the
   * entry is under a fresh tab id.
   *
   * @param {object} peek
   * @param {string} peek.title The page's title.
   * @param {string} peek.url The page's address.
   * @param {?string} [peek.icon] The page's icon.
   * @param {?string} [peek.jar] The workspace whose cookie jar the Peek
   *   used, or null for the shared jar.
   * @returns {Promise<string>} the entry's id.
   */
  archivePeek({ title, url, icon = null, jar = null }) {
    return this.#queue.run(async () => {
      const id = await this.#engine.archivePeek(
        ARCHIVE_DOCUMENT,
        { tab: crypto.randomUUID(), title, url, icon, jar },
        this.#now()
      );
      this.#notify();
      this.#requestPass();
      return id;
    });
  }

  /**
   * Adds an entry for each tab another browser archived (spec §7.6), once
   * the Archive's document is registered, which is past first run, where an
   * import can run. Queued behind any sweep or restore.
   *
   * @param {object[]} entries `{ title, url, workspace, workspaceName,
   *   closedAt }`, as `SvalImportModel.planArchived` makes them.
   * @returns {Promise<string[]>} the entries' ids.
   */
  async importEntries(entries) {
    if (!entries.length) {
      return [];
    }
    await this.#whenOpened.promise;
    return this.#queue.run(async () => {
      const ids = await this.#engine.importArchived(
        ARCHIVE_DOCUMENT,
        entries.map(entry => ({ ...entry, tab: crypto.randomUUID() })),
        this.#now()
      );
      this.#notify();
      this.#requestPass();
      return ids;
    });
  }

  /**
   * Removes the entries `forgets` answers true for, on every device (decision
   * 2376). Queued behind any sweep or restore, so it reads the entries they
   * left.
   *
   * @param {(entry: object) => boolean} forgets Whether to remove an entry.
   * @returns {Promise<string[]>} the ids of the entries removed.
   */
  forget(forgets) {
    return this.#queue.run(async () => {
      const ids = (await this.entries()).filter(forgets).map(row => row.id);
      if (!ids.length) {
        return [];
      }
      const removed = await this.#engine.forgetArchived(
        ARCHIVE_DOCUMENT,
        ids,
        this.#now()
      );
      this.#notify();
      this.#requestPass();
      return removed;
    });
  }

  /**
   * What follows tabs leaving the tree for the Archive.
   *
   * @param {object} swept `{ tabs, entries }`.
   */
  #afterArchiving(swept) {
    if (!swept.tabs.length) {
      return;
    }
    for (const id of swept.tabs) {
      this.#settings.forgetNode(id);
    }
    this.#settings.saveSoon();
    this.#notify();
    // Its pass writes the tree's removals, and every window takes out its
    // tab for a node that is gone (`SvalTabObserver.closeOrphanTabs`).
    this.#requestPass();
  }

  /**
   * A pass ended: with no shared folder, the sweep may run after it.
   *
   * @param {object} report The pass's report.
   */
  #onPass(report) {
    if (report?.shared !== "none") {
      return;
    }
    // With no shared folder, the profile's own settings are all there are,
    // read by any pass that began with the document registered.
    if (this.#settingsHeld) {
      this.#settingsMerged = true;
    }
    this.#settingsHeld = this.#engine.hasDocument(
      lazy.SvalSettingsRegistry.SETTINGS_DOCUMENT
    );
    this.#sweepIfDue();
  }

  /**
   * Sweeps if none has begun in the last 30 minutes, or the clock went back.
   * No sweep runs before {@link SvalClock.timerNow} has a time: the first
   * pass after that starts the first.
   */
  #sweepIfDue() {
    const now = this.#timerNow();
    if (!this.#started || now === null) {
      return;
    }
    if (
      this.#lastSweep !== null &&
      now >= this.#lastSweep &&
      now - this.#lastSweep < SWEEP_EVERY_MS
    ) {
      return;
    }
    this.#lastSweep = now;
    this.sweep().catch(err =>
      SvalLog.warn(`the sweep failed: ${SvalLog.errorName(err)}`)
    );
  }

  /**
   * @returns {number|undefined} how long an entry is kept, or undefined
   *   until a pass this session has merged the settings document.
   */
  #retention() {
    if (!this.#settingsMerged) {
      return undefined;
    }
    // A value only about:config can give, such as 0, would expire the
    // whole Archive; synced values are checked by `SYNC_RULES`.
    const days = this.#prefs.getIntPref(RETENTION_PREF, DEFAULT_RETENTION_DAYS);
    return (
      (RETENTION_DAYS.includes(days) ? days : DEFAULT_RETENTION_DAYS) * DAY_MS
    );
  }

  #afterPass(report) {
    if (report?.changedIds?.length || report?.removedIds?.length) {
      this.#notify();
    }
  }

  #notify() {
    Services.obs.notifyObservers(null, ARCHIVE_CHANGED_TOPIC);
  }

  /**
   * Starts the archive for `engine`, once for the process
   * (`SvalProcessInstance`), as `SvalHistorySync.startFor` does.
   *
   * @param {object} engine The profile's engine.
   * @param {object} [options] As the constructor takes, beside `engine`.
   * @returns {Promise<SvalArchive>}
   */
  static startFor(engine, options = {}) {
    return shared.startFor(engine, options);
  }

  /** @returns {SvalArchive|null} the process's instance, once made. */
  static get instance() {
    return shared.instance;
  }

  /** Stops the process's instance and forgets it, for tests and shutdown. */
  static stopShared() {
    return shared.stop();
  }
}
