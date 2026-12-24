/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' switch for transparency on this device (`SvalTransparency`):
 * turned off, every window is solid, and the Workspace dialog keeps
 * Transparency in its place, turned off, with the reason under it. The
 * Workspace's own transparency, which syncs, stays as it was.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { TRANSPARENCY_PREF, whySolid } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTransparency.sys.mjs"
);

/** Whether this system lets a window show what is behind it. */
const SYSTEM_ALLOWS = whySolid(window) === null;

/**
 * @param {Window} [win]
 * @returns {boolean} Whether `win` shows what is behind it.
 */
function isSeeThrough(win = window) {
  return win.document.documentElement.hasAttribute("data-sval-see-through");
}

/** @returns {Promise<object>} The panel on a blue Workspace at 50%. */
function halfClearWorkspace() {
  return withFreshPanel({
    before: ({ engine, ids }) =>
      engine.mutate({
        kind: "setAppearance",
        id: ids.workspace,
        color: "blue",
        emoji: null,
        transparency: 0.5,
        now: Date.now(),
      }),
  });
}

/** Turns the switch off until the task ends. */
async function turnOff() {
  await SpecialPowers.pushPrefEnv({ set: [[TRANSPARENCY_PREF, false]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await TestUtils.waitForCondition(
    () => !isSeeThrough(),
    "the window is solid"
  );
}

/**
 * Opens the Edit dialog for Workspace `id`, as Edit… does.
 *
 * @param {string} id
 * @returns {Promise<{doc: Document, closed: Promise, row: Element,
 *   note: Element, link: Element}>} The dialog, its Transparency row, and
 *   the reason and link under it.
 */
async function openEdit(id) {
  const closed = SvalPanel.edit({ id });
  const doc = await dialogDocument(".sval-nw-swatch");
  const note = doc.querySelector(".sval-cp-solid");
  const row = note.previousElementSibling;
  return { doc, closed, row, note, link: note.querySelector("sval-link") };
}

/** An open window turns solid with the switch, and see-through again. */
add_task(async function an_open_window_follows_the_switch() {
  await halfClearWorkspace();
  Assert.equal(isSeeThrough(), SYSTEM_ALLOWS, "see-through where it can be");
  await SpecialPowers.pushPrefEnv({ set: [[TRANSPARENCY_PREF, false]] });
  await TestUtils.waitForCondition(
    () => !isSeeThrough(),
    "the window is solid"
  );
  await SpecialPowers.popPrefEnv();
  await TestUtils.waitForCondition(
    () => isSeeThrough() === SYSTEM_ALLOWS,
    "the window shows its Workspace's transparency again"
  );
});

/** A window opened with the switch already off is solid. */
add_task(async function a_new_window_starts_solid() {
  await turnOff();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "the new window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the new window closing")
  );
  await within(
    win.SvalPanel.started,
    10_000,
    "the new window's panel starting"
  );
  Assert.ok(!isSeeThrough(win), "the new window is solid");
});

/**
 * The Edit dialog keeps Transparency in its place, says why it is turned
 * off, and a save keeps the Workspace's transparency for other devices.
 */
add_task(async function the_dialog_says_why_and_keeps_the_transparency() {
  const { engine, ids } = await halfClearWorkspace();
  await turnOff();
  const { doc, closed, row, note, link } = await openEdit(ids.workspace);
  Assert.ok(row.checkVisibility() && row.inert, "Transparency is turned off");
  Assert.equal(
    row.querySelector(".sval-cp-slider").getAttribute("aria-valuetext"),
    "50%",
    "at the Workspace's own value"
  );
  Assert.ok(note.checkVisibility(), "with the reason under it");
  Assert.equal(
    link.checkVisibility(),
    SYSTEM_ALLOWS,
    "and a link to Settings where Settings is what turned it off"
  );
  AccessibilityUtils.setEnv({ nonNegativeTabIndexRule: false });
  doc.querySelector('.sval-nw-swatch[data-token="green"]').click();
  AccessibilityUtils.resetEnv();
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  const { color, transparency } = (await engine.tree()).nodes[ids.workspace]
    .appearance;
  Assert.equal(color, "green", "the colour is saved");
  Assert.equal(transparency, 0.5, "with the transparency it had");
});

/** The link closes the dialog and shows Settings › Appearance. */
add_task(async function the_link_opens_appearance() {
  if (!SYSTEM_ALLOWS) {
    Assert.ok(true, "the system turned transparency off, so there is no link");
    return;
  }
  const { ids } = await halfClearWorkspace();
  await turnOff();
  const { closed, link } = await openEdit(ids.workspace);
  link.click();
  await within(closed, 10_000, "the dialog closing");
  await TestUtils.waitForCondition(
    () =>
      gBrowser.selectedBrowser.currentURI.spec.startsWith("about:") &&
      gBrowser.selectedBrowser.contentDocument
        ?.getElementById("sval-transparency")
        ?.checkVisibility(),
    "Settings shows the switch"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

/**
 * While the system turns transparency off, the dialog names the system's
 * setting, even with Sval's switch off too, and links nowhere.
 */
add_task(async function the_system_setting_is_named_first() {
  const { ids } = await halfClearWorkspace();
  await SpecialPowers.pushPrefEnv({
    set: [["ui.prefersReducedTransparency", 1]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await turnOff();
  const { doc, closed, row, note, link } = await openEdit(ids.workspace);
  Assert.ok(row.inert, "Transparency is turned off");
  Assert.ok(note.checkVisibility(), "the reason shows");
  Assert.ok(!whySolid(window).inSettings, "it is the system's");
  Assert.ok(note.textContent.includes(whySolid(window).text), "and says so");
  Assert.ok(!link.checkVisibility(), "with no link to Sval's Settings");
  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/** Settings › Appearance has the switch, on by default, and it writes. */
add_task(async function settings_has_the_switch() {
  atTaskEnd(() => Services.prefs.clearUserPref(TRANSPARENCY_PREF));
  const ui = await openPane(
    "appearance",
    opened => opened.view.setting("svalTransparency")?.checkVisibility(),
    "the switch showing"
  );
  const control = ui.view.setting("svalTransparency");
  Assert.ok(control.checked, "on by default");
  control.scrollIntoView({ block: "center" });
  control.click();
  await TestUtils.waitForCondition(
    () => !Services.prefs.getBoolPref(TRANSPARENCY_PREF),
    "a click turns transparency off"
  );
  await TestUtils.waitForCondition(
    () => !isSeeThrough(),
    "the window is solid"
  );
});
