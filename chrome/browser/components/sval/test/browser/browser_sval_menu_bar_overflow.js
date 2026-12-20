/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The menu bar's » (`SvalMenuBarOverflow`): the menus a narrow window has no
 * room for are in it, in their order, open from it and from their keys, and
 * go back to the bar as the window widens.
 */

/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

const { MENU_BAR_OVERFLOW_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBarOverflow.sys.mjs"
);

const WIDE = 1100;

const idsIn = parent =>
  [...parent.children]
    .filter(el => el.localName === "menu" && el.id !== MENU_BAR_OVERFLOW_ID)
    .map(el => el.id);

/**
 * @param {Window} win
 * @param {number} width
 * @param {boolean} folds Whether » should show once the bar has fitted.
 */
async function sizeTo(win, width, folds) {
  win.resizeTo(Math.max(width, minOuterWidth(win)), win.outerHeight);
  const more = win.document.getElementById(MENU_BAR_OVERFLOW_ID);
  await TestUtils.waitForCondition(
    () => more.hidden !== folds,
    `» ${folds ? "showing" : "gone"}`
  );
}

/**
 * Waits for a menu of the bar to open, however `act` opens it.
 *
 * @param {Element} menu
 * @param {Function} act
 */
async function opening(menu, act) {
  const shown = BrowserTestUtils.waitForEvent(menu.menupopup, "popupshown");
  await act();
  await within(shown, 10_000, `${menu.id} opening`);
}

/** @param {Element} menu */
async function closeFrom(menu) {
  const hidden = BrowserTestUtils.waitForEvent(menu.menupopup, "popuphidden");
  menu.menupopup.hidePopup();
  await within(hidden, 10_000, `${menu.id} closing`);
}

/**
 * @param {Element} el A control, or a menu, whose box holds the room its
 *   negative margin keeps for a shadow (`popup.css`).
 * @param {string} what
 */
function insideItsWindow(el, what) {
  const win = el.documentGlobal;
  const { left, right } = el.getBoundingClientRect();
  const style = win.getComputedStyle(el);
  const room = side => Math.max(0, -parseFloat(style[`margin${side}`]) || 0);
  Assert.greaterOrEqual(
    left + room("Left"),
    0,
    `${what} starts inside the window`
  );
  Assert.lessOrEqual(
    right - room("Right"),
    win.innerWidth,
    `${what} ends inside the window`
  );
}

add_task(async function menus_that_do_not_fit_are_in_the_overflow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    30_000,
    "a window opening"
  );
  const doc = win.document;
  const bar = doc.getElementById("main-menubar");
  const more = doc.getElementById(MENU_BAR_OVERFLOW_ID);

  await sizeTo(win, WIDE, false);
  const all = idsIn(bar);
  Assert.equal(idsIn(more.menupopup).length, 0, "a wide window's bar has all");

  await sizeTo(win, 0, true);
  const folded = idsIn(more.menupopup);
  Assert.equal(folded.at(-1), all.at(-1), "the last menu is the first to go");
  Assert.deepEqual(
    [...idsIn(bar), ...folded],
    all,
    "every menu is in the bar or », in the bar's order"
  );
  insideItsWindow(more, "»");

  const help = doc.getElementById("helpMenu");
  await opening(more, () => clickOn(more, "»"));
  insideItsWindow(more.menupopup, "»'s menu");
  await opening(help, () => help.openMenu(true));
  Assert.ok(help.menupopup.childElementCount, "Help opens from », filled");
  insideItsWindow(help.menupopup, "Help");
  await closeFrom(more);

  await opening(help, () =>
    keyOn(win, help.getAttribute("accesskey").toLowerCase(), "Help's key", {
      altKey: true,
    })
  );
  Assert.equal(more.menupopup.state, "open", "Help's key opens it in »");
  await closeFrom(more);

  await sizeTo(win, WIDE, false);
  Assert.deepEqual(idsIn(bar), all, "a wide window's bar has them back");
  await within(BrowserTestUtils.closeWindow(win), 30_000, "it closing");
});

add_task(async function full_screen_folds_nothing() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    30_000,
    "a window opening"
  );
  const more = win.document.getElementById(MENU_BAR_OVERFLOW_ID);
  await sizeTo(win, WIDE, false);
  const moved = [];
  const watcher = new win.MutationObserver(records => moved.push(...records));
  watcher.observe(more.menupopup, { childList: true });
  for (const on of [true, false]) {
    const changed = BrowserTestUtils.waitForEvent(win, "sizemodechange");
    win.fullScreen = on;
    await within(changed, 10_000, `full screen ${on ? "starting" : "ending"}`);
    await windowStill(win);
  }
  watcher.disconnect();
  Assert.equal(moved.length, 0, "no menu went into » and back");
  Assert.ok(more.hidden, "and » never showed");
  await within(BrowserTestUtils.closeWindow(win), 30_000, "it closing");
});
