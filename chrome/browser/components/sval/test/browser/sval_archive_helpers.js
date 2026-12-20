/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the Archive's browser tests share: this window's Archive over a
 * task's engine, a pass with the sweep it starts, and the History panel's
 * Archived Tabs.
 *
 * Time is the one thing a task cannot wait out, so an archive a task
 * sweeps with reads a clock {@link WEEK_AHEAD_MS} ahead: every tab is then
 * a week idle, unless something keeps it.
 */

const { SvalArchive } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
);
const { ARCHIVE_MENU_ITEM_ID: ARCHIVE_MENU_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBar.sys.mjs"
);

const WEEK_AHEAD_MS = 8 * 24 * 60 * 60 * 1000;

// The sweeps and the engine's record of what it saw wait for this
// session's reading of the clock, which the harness never takes, since it
// reaches no Remote Settings server. This stands in for one, at the
// difference of none every profile starts with.
Services.obs.notifyObservers(
  null,
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalClock.sys.mjs"
  ).POLL_END_TOPIC
);

/** The tree's document, which a pass syncs. */
const TREE_DOCUMENT = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
).SYNC_DOCUMENT;

/**
 * Puts back the profile's own Archive, as `SvalSession` starts it at
 * startup, in place of one a task started over another engine or with other
 * options. A later file's tab menus archive through it.
 */
async function restoreProfileArchive() {
  await SvalArchive.stopShared();
  await within(
    SvalArchive.startFor(SvalPanel.engine),
    10_000,
    "the profile's Archive"
  );
}

/**
 * This window's archive over `fixture`'s engine, as the panel starts it,
 * until the next call or the file's end, which puts the profile's own back.
 * A file's setup that calls it keeps it for every task: `atTaskEnd` would
 * hand the restore to the first task's teardown, since `add_setup` has none
 * of its own.
 *
 * @param {object} fixture `withSwitcherTabs`'s.
 * @param {object} [options] As `SvalArchive` takes them.
 * @returns {Promise<SvalArchive>}
 */
async function archiveFor(fixture, options = {}) {
  await SvalArchive.stopShared();
  registerCleanupFunction(restoreProfileArchive);
  if (options.now) {
    // The device sees each use when it is made: a sweep at the present
    // time records the tabs looked at since the last, so a sweep a week
    // ahead finds them a week old.
    const present = await SvalArchive.startFor(fixture.engine, {
      canBegin: () => true,
      settings: fixture.settings,
      requestPass: () => {},
    });
    await passAndSweep(fixture.engine, present);
    await SvalArchive.stopShared();
  }
  return SvalArchive.startFor(fixture.engine, {
    canBegin: () => true,
    settings: fixture.settings,
    requestPass: () => {},
    // A clock a task moves ahead is the timer time the sweep judges by.
    ...(options.now && { timerNow: options.now }),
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
 * Opens the History panel on Archived Tabs from the History menu's
 * Archive, and waits for it to draw entry `id`'s row, opening the day it is
 * under.
 *
 * @param {string} id An entry's id.
 * @param {object} [options]
 * @param {boolean} [options.all] Whether to list every Workspace's, for an
 *   entry of a Workspace the window does not show.
 * @returns {Promise<{panel: Element, row: Element}>}
 */
async function showArchivedTabs(id, { all = false } = {}) {
  document.getElementById(ARCHIVE_MENU_ID).doCommand();
  let panel;
  await TestUtils.waitForCondition(() => {
    panel =
      window.SvalSidebar.browser.contentDocument?.querySelector(
        "sval-history-panel"
      );
    return (
      panel?.hasUpdated &&
      panel.list === "archived" &&
      !document.getElementById("sval-sidebar").hasAttribute("sval-overlay")
    );
  }, "Archived Tabs shows, slid in");
  if (all) {
    await choiceDrawn(panel.querySelector("#sval-history-scope"));
    await clickOn(
      panel.querySelector(
        '#sval-history-scope > sval-choice-option[value="all"]'
      ),
      "All Workspaces"
    );
    await TestUtils.waitForCondition(
      () => panel.scope === "all",
      "All Workspaces"
    );
  }
  const row = await TestUtils.waitForCondition(() => {
    for (const el of panel.querySelectorAll(".sval-history-row")) {
      if (el.dataset.key.endsWith(`a:${id}`)) {
        return el;
      }
      if (
        el.dataset.kind === "day" &&
        el.getAttribute("aria-expanded") === "false"
      ) {
        el.click();
      }
    }
    return null;
  }, "the entry's row is drawn");
  return { panel, row };
}

/**
 * Forgets, when the file ends, the entries the file's tasks put in the
 * profile's Archive, so the next file lists only its own, and leaves the
 * profile's own Archive running, as startup does.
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
    await restoreProfileArchive();
  });
}
