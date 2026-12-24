/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The profile file `SvalSessionStore` keeps a device's windows and page
 * state in, and the backup a crash recovers from.
 *
 * A write goes to a temporary file that replaces the file whole once it is
 * written (`IOUtils.writeJSON`'s `tmpPath`), and the file it replaces becomes
 * the backup (`backupFile`). So the file is always a complete write, and the
 * backup is the complete write before it. A read takes the file, and the
 * backup when the file is missing or does not parse, as a crash in the middle
 * of a disk's own write could leave it. Firefox's session writer keeps its
 * recovery file the same way (`SessionWriter`).
 *
 * A profile a Sval build with Firefox's session store last ran holds that
 * store's files, newer than any of these. A read carries that session over
 * ({@link fromFirefoxSession}). The old files stay, unread while these are
 * newer, so a return to such a build within {@link FIREFOX_KEEP_MS} finds its
 * windows. They are a copy of the session that keeps closed tabs, so a purge
 * removes them with the file and its backup, and a write removes them once
 * they are that old.
 */

import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  CURRENT_WORKSPACE_KEY:
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
});

const FILE_NAME = "sval-session.jsonlz4";
const BACKUP_NAME = "sval-session-backup.jsonlz4";

/** The file's format. A file of another version is read as no file. */
const VERSION = 1;

/**
 * Firefox's session files, in the order its launch reads them
 * (`SessionFile`'s `loadOrder`): the file a clean quit wrote, the recovery
 * file a running session writes and its backup, then the clean file of the
 * quit before.
 */
const FIREFOX_FILE = "sessionstore.jsonlz4";
const FIREFOX_BACKUPS = "sessionstore-backups";
const FIREFOX_ORDER = [
  [FIREFOX_FILE],
  [FIREFOX_BACKUPS, "recovery.jsonlz4"],
  [FIREFOX_BACKUPS, "recovery.baklz4"],
  [FIREFOX_BACKUPS, "previous.jsonlz4"],
];

/** How long Firefox's session files stay after a session is carried over. */
const FIREFOX_KEEP_MS = 14 * 24 * 60 * 60 * 1000;

/** The custom tab value that names a tab's node (`SvalTabs`). */
const NODE_ID_KEY = "sval-node-id";

/** A window's place, as Firefox's session store and `windowState` keep it. */
const PLACE = [
  "width",
  "height",
  "screenX",
  "screenY",
  "sizemode",
  "sizemodeBeforeMinimized",
];

/** One I/O at a time, so a write never overtakes the read or another write. */
const queue = new SvalSerialQueue("session file");

function paths(dir) {
  return {
    file: PathUtils.join(dir, FILE_NAME),
    backup: PathUtils.join(dir, BACKUP_NAME),
  };
}

/**
 * @param {string} path
 * @returns {Promise<number>} when `path` was last written, or 0 when it is
 *   missing.
 */
async function writtenAt(path) {
  try {
    return (await IOUtils.stat(path)).lastModified ?? 0;
  } catch {
    return 0;
  }
}

/**
 * @param {string} dir
 * @returns {Promise<number>} when Firefox's session store last wrote one of
 *   its files in `dir`, or 0 when there are none.
 */
async function firefoxWrittenAt(dir) {
  const times = await Promise.all(
    FIREFOX_ORDER.map(parts => writtenAt(PathUtils.join(dir, ...parts)))
  );
  return Math.max(0, ...times);
}

async function removeFirefoxSession(dir) {
  await IOUtils.remove(PathUtils.join(dir, FIREFOX_FILE), {
    ignoreAbsent: true,
  });
  await IOUtils.remove(PathUtils.join(dir, FIREFOX_BACKUPS), {
    ignoreAbsent: true,
    recursive: true,
  });
}

async function readOne(path) {
  try {
    const state = await IOUtils.readJSON(path, { decompress: true });
    return state?.version === VERSION ? state : null;
  } catch {
    return null;
  }
}

/**
 * A window of Firefox's session file as `SvalSessionStore` records one: its
 * custom values, which name the Workspace it showed, its place, its closed
 * tabs and the sidebar it showed.
 *
 * @param {object} win
 * @returns {object}
 */
function windowRecord(win) {
  const record = {
    values: { ...win.extData },
    closedTabs: (win._closedTabs ?? []).map(
      ({ closedId: _, ...entry }) => entry
    ),
  };
  for (const name of PLACE) {
    if (name in win) {
      record[name] = win[name];
    }
  }
  if (win.sidebar?.command) {
    record.sidebar = { command: win.sidebar.command };
  }
  return record;
}

/**
 * Firefox's session, as this file holds a session. Each tab's page state,
 * its history and the text typed in it, goes under its node, as
 * `SvalSessionStore` keeps a page. A pin's tab is the pin's own and keeps
 * none. A closed window comes back only if it showed a Workspace, as
 * `SvalSessionStore` keeps one.
 *
 * @param {object} session Firefox's session file, parsed.
 * @returns {object}
 */
export function fromFirefoxSession(session) {
  const pages = {};
  const keep = tabs => {
    const kept = [];
    for (const tab of tabs ?? []) {
      const id = tab?.extData?.[NODE_ID_KEY];
      if (id && !tab.pinned) {
        pages[id] = tab;
        kept.push(tab);
      }
    }
    return kept;
  };
  const windows = [];
  for (const win of session.windows ?? []) {
    if (win && !win.isPrivate && !win.isPopup) {
      keep(win.tabs);
      windows.push(windowRecord(win));
    }
  }
  const closedWindows = [];
  for (const win of session._closedWindows ?? []) {
    const shown = win?.tabs?.[(win.selected ?? 1) - 1];
    const tabs = keep(win?.tabs);
    const record = windowRecord(win ?? {});
    if (
      record.values[lazy.CURRENT_WORKSPACE_KEY] &&
      (tabs.length || record.closedTabs.length)
    ) {
      closedWindows.push({
        ...record,
        closedAt: win.closedAt ?? 0,
        title: win.title ?? "",
        tabs,
        selected: tabs.indexOf(shown) + 1 || 1,
      });
    }
  }
  return {
    windows,
    closedWindows,
    pages,
    cookies: session.cookies ?? [],
    devtools: {},
  };
}

/**
 * The first of Firefox's session files in `dir` that parses, carried over.
 *
 * @param {string} dir
 * @returns {Promise<?object>}
 */
async function readFirefoxSession(dir) {
  for (const parts of FIREFOX_ORDER) {
    try {
      const session = await IOUtils.readJSON(PathUtils.join(dir, ...parts), {
        decompress: true,
      });
      if (Array.isArray(session?.windows)) {
        return fromFirefoxSession(session);
      }
    } catch {}
  }
  return null;
}

export const SvalSessionFile = {
  VERSION,

  /**
   * The saved state, from the file or else its backup, or Firefox's session
   * carried over when its store wrote last.
   *
   * @param {string} [dir] The profile directory.
   * @returns {Promise<?{state: object, from: string}>} null when no file
   *   holds a state; `from` is "file", "backup", or "firefox" for a session
   *   carried over from Firefox's session store.
   */
  read(dir = PathUtils.profileDir) {
    return queue.run(async () => {
      const { file, backup } = paths(dir);
      let found = null;
      const state = await readOne(file);
      if (state) {
        found = { state, from: "file", at: await writtenAt(file) };
      } else {
        const older = await readOne(backup);
        if (older) {
          found = { state: older, from: "backup", at: await writtenAt(backup) };
        }
      }
      if ((await firefoxWrittenAt(dir)) > (found?.at ?? 0)) {
        const carried = await readFirefoxSession(dir);
        if (carried) {
          return { state: carried, from: "firefox" };
        }
      }
      return found && { state: found.state, from: found.from };
    });
  },

  /**
   * Writes `state` as the file, keeping the file it replaces as the backup.
   *
   * @param {object} state Without `version`, which this adds.
   * @param {object} [options]
   * @param {boolean} [options.dropBackup] Remove the file, its backup and
   *   Firefox's session files first, so no copy of what a purge took is
   *   left.
   * @param {string} [options.dir] The profile directory.
   * @returns {Promise<void>}
   */
  write(state, { dropBackup = false, dir = PathUtils.profileDir } = {}) {
    return queue.run(async () => {
      const { file, backup } = paths(dir);
      if (dropBackup) {
        await IOUtils.remove(file, { ignoreAbsent: true });
        await IOUtils.remove(backup, { ignoreAbsent: true });
        await removeFirefoxSession(dir);
      }
      await IOUtils.writeJSON(
        file,
        { ...state, version: VERSION },
        { tmpPath: `${file}.tmp`, backupFile: backup, compress: true }
      );
      const firefox = await firefoxWrittenAt(dir);
      if (firefox && Date.now() - firefox > FIREFOX_KEEP_MS) {
        await removeFirefoxSession(dir);
      }
    });
  },
};
