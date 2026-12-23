/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * What the about:preferences test files share: opening settings the way the
 * panel does, finding a category's pane, and choosing the window's shared
 * folder through its panel. Each file loads this with `loadSubScript` into
 * its own scope.
 */

/* exported panelWithFolder, openSettings, openPane, assertShownLabel, atTwiceTheText, assertPaneFits, assertRowFits */

/**
 * Makes `path` the window's shared folder, chosen as Settings' Change… does
 * on a device that holds a sync key, and stops sharing when the task ends.
 * Null stops sharing now.
 *
 * A device without a key adopts one first, as pairing does, and the panel
 * reads it from the store as Allow Access does. A device that makes its key
 * in the choice offers its backup in a dialog
 * (`SvalPanel._offerBackupLater`), which would hold the window's focus past
 * the task.
 *
 * @param {string|null} path
 * @returns {Promise<object>} `chooseSharedFolder`'s answer.
 */
async function panelWithFolder(path) {
  if (path !== null) {
    const { SvalIdentity } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalIdentity.sys.mjs"
    );
    const { present } = SvalIdentity.SYNC_KEY_STATES;
    if ((await SvalIdentity.syncKey()).state !== present) {
      await SvalIdentity.adoptSyncKey(
        crypto.getRandomValues(new Uint8Array(32))
      );
    }
    if (SvalPanel.syncState.keyState !== present) {
      await within(SvalPanel.run("retrySyncKey"), 30_000, "the key read");
    }
    atTaskEnd(() =>
      within(SvalPanel.chooseSharedFolder(null), 10_000, "sharing stopping")
    );
  }
  return within(
    SvalPanel.chooseSharedFolder(path, { mint: true }),
    30_000,
    "the shared folder chosen"
  );
}

/**
 * Opens settings afresh, the way the panel does, and waits for Sval's panes.
 *
 * @param {string} [section]
 * @returns {Promise<object>} `{ tab, page, view, byId }`, `view`
 *   being `SvalSettingsTestUtils`' page and `page` its window.
 */
async function openSettings(section) {
  await SvalSettingsTestUtils.closeAll();
  const view = await SvalSettingsTestUtils.open({ section });
  const page = view.window;
  return {
    tab: view.tab,
    page,
    view,
    byId: id => view.byId(id),
  };
}

/**
 * Opens settings afresh on `pane` and waits until `ready` holds.
 *
 * @param {string} pane A name from `SvalSettingsTestUtils.PANES`.
 * @param {Function} ready Given {@link openSettings}' answer; true once the
 *   part under test is drawn.
 * @param {string} what What `ready` waits for.
 * @returns {Promise<object>} as {@link openSettings}.
 */
async function openPane(pane, ready, what) {
  const ui = await openSettings();
  await ui.view.show(pane);
  await TestUtils.waitForCondition(() => ready(ui), what);
  return ui;
}

/**
 * Asserts that `input` has a shown label with words in it, and that the
 * accessibility tree names the field with that label.
 *
 * @param {HTMLInputElement} input
 */
async function assertShownLabel(input) {
  const [label] = input.labels;
  Assert.ok(label?.checkVisibility(), "the field's label is shown");
  const text = label.textContent.replace(/\s+/g, " ").trim();
  Assert.ok(text, "with words in it");
  const acc = await accessibleOf(input);
  Assert.equal(acc.name, text, "the label names the field");
}

/**
 * Shows the settings page at twice the text size until the task ends, as a
 * user who zooms text alone sees it (WCAG 2.2 success criteria 1.4.4 and
 * 1.4.10).
 *
 * @param {object} ui From `openSettings`.
 */
function atTwiceTheText(ui) {
  const browsingContext = ui.tab.linkedBrowser.browsingContext;
  browsingContext.textZoom = 2;
  atTaskEnd(() => (browsingContext.textZoom = 1));
}

/**
 * Asserts that the category showing fits the window's width, so reading it
 * needs no scrolling sideways.
 *
 * @param {object} ui From `openSettings`.
 * @param {string} what The category.
 */
function assertPaneFits(ui, what) {
  const main = ui.view.scroller;
  Assert.lessOrEqual(
    main.scrollWidth,
    main.clientWidth,
    `${what} fits the window's width`
  );
}

/**
 * Asserts that an add row's label, field, choices and buttons each show
 * their text whole, inside the row.
 *
 * @param {Element} row The `.sval-agent-adding` row.
 * @param {string} what The row, for the messages.
 */
function assertRowFits(row, what) {
  const edge = row.getBoundingClientRect();
  for (const control of row.querySelectorAll("label, input, select, button")) {
    // A control the row hides, such as the scope of a site, takes no room.
    if (!control.checkVisibility()) {
      continue;
    }
    const name = `${what}: ${control.localName} "${control.textContent || control.placeholder}"`;
    Assert.lessOrEqual(
      control.scrollHeight,
      control.clientHeight,
      `${name} shows its text whole`
    );
    const box = control.getBoundingClientRect();
    Assert.ok(
      box.left >= edge.left && box.right <= edge.right,
      `${name} is inside the row`
    );
  }
}

// Joining a sync, or choosing a sync folder, answers direct sync's question.
keepPrefs("browser.sval.direct.enabled", "browser.sval.direct.asked");
