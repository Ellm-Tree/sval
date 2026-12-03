/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the Archive's browser tests share: this window's Archive over a
 * task's engine, a pass with the sweep it starts, and the History sidebar's
 * Archived tabs view.
 *
 * Time is the one thing a task cannot wait out, so an archive a task
 * sweeps with reads a clock {@link WEEK_AHEAD_MS} ahead: every tab is then
 * a week idle, unless something keeps it.
 */

const { SvalArchive } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
);
const { ARCHIVED_TREE_ID, ARCHIVE_MENU_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);

const WEEK_AHEAD_MS = 8 * 24 * 60 * 60 * 1000;

/** The tree's document, which a pass syncs. */
const TREE_DOCUMENT = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
).SYNC_DOCUMENT;

/**
 * This window's archive over `fixture`'s engine, as the panel starts it.
 *
 * @param {object} fixture `withSwitcherTabs`'s.
 * @param {object} [options] As `SvalArchive` takes them.
 * @returns {Promise<SvalArchive>}
 */
async function archiveFor(fixture, options = {}) {
  await SvalArchive.stopShared();
  return SvalArchive.startFor(fixture.engine, {
    canBegin: () => true,
    settings: fixture.settings,
    requestPass: () => {},
    ...options,
  });
}

/**
 * A pass, and the sweep it starts.
 *
 * @param {SvalEngine} engine
 * @param {SvalArchive} archive
 */
async function passAndSweep(engine, archive) {
  await engine.sync(TREE_DOCUMENT, Date.now());
  await within(archive.whenIdle(), 10_000, "archive going idle");
}

/**
 * Opens the History sidebar from the History menu's Archive, and waits for
 * the archived view to list `count` rows.
 *
 * @param {number} count
 * @returns {Promise<object>} `{ doc, tree }`.
 */
async function showArchivedTabs(count) {
  document.getElementById(ARCHIVE_MENU_ID).doCommand();
  let tree;
  await TestUtils.waitForCondition(() => {
    tree =
      SidebarController.browser.contentDocument?.getElementById(
        ARCHIVED_TREE_ID
      );
    return (
      tree &&
      !tree.hidden &&
      tree.view?.rowCount === count &&
      !document.getElementById("sidebar-box").hasAttribute("sval-overlay")
    );
  }, `the archived view lists ${count}, slid in`);
  return { doc: SidebarController.browser.contentDocument, tree };
}

/**
 * Forgets, when the file ends, the entries the file's tasks put in the
 * profile's Archive, so the next file lists only its own, and stops the
 * Archive. The Archive is the profile's own, started over the profile's
 * engine.
 */
async function forgetsItsEntries() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  const archive = await within(
    SvalArchive.startFor(SvalPanel.engine),
    10_000,
    "the profile's Archive"
  );
  const before = new Set((await archive.entries()).map(entry => entry.id));
  registerCleanupFunction(async () => {
    const last = await within(
      SvalArchive.startFor(SvalPanel.engine),
      10_000,
      "the profile's Archive"
    );
    await within(
      last.forget(entry => !before.has(entry.id)),
      10_000,
      "the file's entries forgotten"
    );
    await SvalArchive.stopShared();
  });
}
