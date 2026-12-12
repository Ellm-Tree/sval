/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Restore from Backup… (local-copy spec §4.8): asks which of the profile's
 * backups of the Workspaces to go back to, and has the engine put the tree
 * back as that backup holds it. File's menu item opens it, and so does the
 * critical dialog for a copy that does not open (`SvalCritical`).
 *
 * The backups are the engine's: a save takes one of the file it replaces
 * when the newest is more than a day old, and deleting a group or a
 * Workspace with something in it takes one first (`SvalSync.worker.mjs`).
 *
 * **Addresses and titles are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { openSvalDialog } from "moz-src:///browser/components/sval/SvalDialog.sys.mjs";
import { SYNC_DOCUMENT } from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  SvalCritical: "moz-src:///browser/components/sval/SvalCritical.sys.mjs",
  SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
  BACKUPS_OWED_PREF: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
});

/** Whether {@link SvalBackups.watchHistory} has run. */
let watchingHistory = false;

/**
 * @returns {boolean} whether a request to delete every backup has yet to be
 *   met: no engine was running to meet it, or the engine failed. It is kept
 *   as a pref, so it outlasts the session, and met before anything else asks
 *   about the backups: here, and before the profile's engine first passes.
 */
function owed() {
  return Services.prefs.getBoolPref(lazy.BACKUPS_OWED_PREF, false);
}

/** The dialog's cases, as its `data-state`. */
export const STATES = Object.freeze({
  choose: "choose",
  none: "none",
  failed: "failed",
});

/**
 * @param {number} n
 * @param {string} one The noun for one.
 * @returns {string} `n` of them, as a person counts.
 */
function counted(n, one) {
  return `${n} ${n === 1 ? one : `${one}s`}`;
}

/** A day, in milliseconds. */
const DAY_MS = 24 * 60 * 60 * 1000;

/**
 * @param {number} at When, in milliseconds since the epoch.
 * @param {number} now
 * @returns {string} the day and time of `at` as someone would say it at
 *   `now`: "Today at 2:31 PM", "Yesterday at …", the weekday within the
 *   week, and the date before that.
 */
function saidWhen(at, now) {
  const then = new Date(at);
  const midnight = date =>
    new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
  const days = Math.round((midnight(new Date(now)) - midnight(then)) / DAY_MS);
  const time = new Intl.DateTimeFormat(undefined, {
    timeStyle: "short",
  }).format(then);
  let day;
  if (days === 0) {
    day = "Today";
  } else if (days === 1) {
    day = "Yesterday";
  } else if (days > 1 && days < 7) {
    day = new Intl.DateTimeFormat(undefined, { weekday: "long" }).format(then);
  } else {
    day = new Intl.DateTimeFormat(undefined, {
      month: "long",
      day: "numeric",
      ...(then.getFullYear() === new Date(now).getFullYear()
        ? {}
        : { year: "numeric" }),
    }).format(then);
  }
  return `${day} at ${time}`;
}

/**
 * How the dialog names a backup: when it was taken, and under that what it
 * holds. The one taken as Sval opened says so, and so does one taken before
 * a delete.
 *
 * @param {{at: number, session?: boolean, beforeDelete?: boolean,
 *   workspaces: number, tabs: number}} backup
 * @param {number} [now]
 * @returns {{label: string, description: string}}
 */
export function backupLabel(
  { at, session, beforeDelete, workspaces, tabs },
  now = Date.now()
) {
  const when = saidWhen(at, now);
  let label = when;
  if (session) {
    label = `${when}, when Sval opened`;
  } else if (beforeDelete) {
    label = `${when}, before you deleted a group or Workspace`;
  }
  return {
    label,
    description: `${counted(workspaces, "Workspace")}, ${counted(tabs, "tab")}`,
  };
}

export const SvalBackups = {
  /**
   * Deletes every backup: each holds the tabs of its day, and so may hold
   * what the user has asked Sval to forget. Forget and Clear Recent History
   * call this for what they clear, whether or not history holds any of it.
   *
   * @returns {Promise<boolean>} whether the backups are gone. When they are
   *   not, the request stays owed, and the next call here, the next page
   *   deleted from history and the dialog that offers the backups each try
   *   it again first.
   */
  async forget() {
    Services.prefs.setBoolPref(lazy.BACKUPS_OWED_PREF, true);
    const engine = lazy.SvalEngine.sharedInstance;
    if (!engine) {
      SvalLog.warn("backups: no engine is running to delete them");
      return false;
    }
    try {
      await engine.removeBackups(SYNC_DOCUMENT);
      Services.prefs.clearUserPref(lazy.BACKUPS_OWED_PREF);
      return true;
    } catch (err) {
      SvalLog.warn(`backups: they were not deleted: ${SvalLog.errorName(err)}`);
      return false;
    }
  },

  /**
   * Deletes the backups that hold a page deleted from history, however it
   * was deleted: Delete Page, Forget About This Site, a clear on shutdown, a
   * policy, or another device's clear arriving. A clear of all history
   * deletes every backup. A page that expires says nothing of what the user
   * wants gone. Once for the process.
   */
  watchHistory() {
    if (watchingHistory) {
      return;
    }
    watchingHistory = true;
    lazy.PlacesUtils.observers.addListener(
      ["page-removed", "history-cleared"],
      events => {
        if (owed() || events.some(e => e.type === "history-cleared")) {
          this.forget();
          return;
        }
        const urls = events
          .filter(
            e =>
              e.isRemovedFromStore &&
              e.reason === PlacesVisitRemoved.REASON_DELETED
          )
          .map(e => e.url);
        if (urls.length) {
          // What cannot be done for these pages is owed in full.
          const engine = lazy.SvalEngine.sharedInstance;
          if (!engine) {
            Services.prefs.setBoolPref(lazy.BACKUPS_OWED_PREF, true);
            return;
          }
          engine.removeBackupsNaming(SYNC_DOCUMENT, urls).catch(err => {
            Services.prefs.setBoolPref(lazy.BACKUPS_OWED_PREF, true);
            SvalLog.warn(
              `backups: a deleted page's were not deleted: ${SvalLog.errorName(err)}`
            );
          });
        }
      }
    );
  },

  /**
   * Asks which backup to restore, and restores it.
   *
   * @param {Window} win The browser window to ask in.
   * @param {object} [options]
   * @param {boolean} [options.thenRestart] For a profile whose own copy does
   *   not open: save the restored Workspaces and restart, so every window
   *   starts from them as at any launch.
   * @returns {Promise<boolean>} whether a backup was restored.
   */
  async open(win, { thenRestart = false } = {}) {
    const engine = lazy.SvalEngine.sharedInstance;
    if (!engine) {
      return false;
    }
    let backups;
    try {
      // A backup Sval owes the user the deleting of is never offered.
      if (owed() && !(await this.forget())) {
        throw new Error("the backups owed a deleting are still there");
      }
      backups = await engine.backups(SYNC_DOCUMENT);
    } catch (err) {
      SvalLog.warn(`backups: could not list them: ${SvalLog.errorName(err)}`);
      backups = [];
    }
    if (!backups.length) {
      await openSvalDialog(win, {
        icon: "sval",
        state: STATES.none,
        title: "Sval has no backups to restore",
        body: "Sval backs up your Workspaces once a day.",
        primary: "OK",
        secondary: null,
      });
      return false;
    }
    const answer = await openSvalDialog(win, {
      icon: "sval",
      state: STATES.choose,
      focus: "cancel",
      title: "Restore your Workspaces?",
      // A copy that does not open holds nothing to back up or to close.
      body: thenRestart
        ? "Sval restarts with the Workspaces from the backup you choose."
        : "Replaces your Workspaces with the selected backup on all devices. Sval will create a backup of your current Workspaces first so you can undo this.",
      choices: {
        label: "Backup from",
        options: backups.map(backup => ({
          id: String(backup.at),
          ...backupLabel(backup),
        })),
        value: String(backups[0].at),
      },
      primary: "Restore",
    });
    if (!answer.ok) {
      return false;
    }
    try {
      await engine.restoreBackup(SYNC_DOCUMENT, Number(answer.choice));
    } catch (err) {
      SvalLog.error(`backups: the restore failed: ${SvalLog.errorName(err)}`);
      await openSvalDialog(win, {
        icon: "critical",
        tone: "critical",
        state: STATES.failed,
        title: "Sval couldn't restore the backup",
        body: thenRestart ? "" : "Your Workspaces haven't changed.",
        primary: "OK",
        secondary: null,
      });
      return false;
    }
    if (thenRestart) {
      // Saved before the restart, which then starts every window from it. A
      // save that fails leaves the critical state, which says so.
      await engine.sync(SYNC_DOCUMENT, SvalClock.now(), { shared: "skip" });
      lazy.SvalCritical.restart();
    } else {
      // The pass saves the restored tree, and every window draws it.
      await win.SvalPanel?.syncNow();
    }
    return true;
  },
};
