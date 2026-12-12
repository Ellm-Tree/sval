/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A `sval-select` whose choices carry icons (`elements/sval-select.mjs`)
 * shows the chosen choice's icon and opens a Sval dropdown that lists each
 * choice with its icon (`SvalMenu.choose` with `list`). It keys as a
 * select: a press, Alt with an arrow and F4 open the list, typed letters
 * move through it, Home and End reach its ends, Enter picks and Escape
 * leaves the choice as it was. Assistive technology reads a combobox whose
 * list holds options. The list stays inside a small window, and what does
 * not fit scrolls.
 */

const HTML_NS = "http://www.w3.org/1999/xhtml";

const ICONS = [
  "chrome://global/skin/icons/defaultFavicon.svg",
  "chrome://global/skin/icons/search-glass.svg",
  "chrome://global/skin/icons/settings.svg",
  "chrome://global/skin/icons/info.svg",
];

/**
 * A select of four choices, each with an icon, in a box over `win`'s
 * content, removed when the task ends.
 *
 * @param {Window} [win]
 * @param {Array} [options]
 * @param {string} [boxStyle] Where the box sits.
 * @returns {Promise<Element>}
 */
async function iconSelect(
  win = window,
  options = [
    ["one", "One", false, ICONS[0]],
    ["two", "Two", false, ICONS[1]],
    ["three", "Three", false, ICONS[2]],
    ["four", "Four", false, ICONS[3]],
  ],
  boxStyle = "inset-block-start: 120px; inset-inline-start: 120px"
) {
  const doc = win.document;
  const box = doc.createElementNS(HTML_NS, "div");
  box.style.cssText = `position: fixed; ${boxStyle}; z-index: 2147483647; padding: 8px; width: 240px`;
  const el = doc.createElementNS(HTML_NS, "sval-select");
  el.setAttribute("aria-label", "Engine");
  el.options = options;
  box.append(el);
  doc.documentElement.append(box);
  atTaskEnd(() => box.remove());
  await fieldDrawn(el);
  return el;
}

/**
 * Waits for `el`'s list to show after `open` runs, and resolves with it.
 *
 * @param {Element} el
 * @param {Function} open
 * @returns {Promise<Element>}
 */
async function listShown(el, open) {
  const shown = BrowserTestUtils.waitForEvent(el, "sval-select-shown");
  open();
  await within(shown, 10_000, "the select's list showing");
  return el.listPopup;
}

/**
 * Runs `act` and waits for `popup` to hide.
 *
 * @param {Element} popup
 * @param {Function} act
 */
async function listHidden(popup, act) {
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  act();
  await within(hidden, 10_000, "the select's list hiding");
}

/**
 * @param {Element} popup
 * @returns {?string} the label of the item the keyboard is on.
 */
const activeLabel = popup =>
  popup
    .querySelector(":scope > menuitem[_moz-menuactive]")
    ?.getAttribute("label") ?? null;

/**
 * Presses `key` in `popup` and waits for the keyboard to reach the item
 * labelled `label`, which Gecko marks once it has handled the key.
 *
 * @param {Element} popup
 * @param {string} key
 * @param {string} label
 * @param {string} what
 */
async function keyTo(popup, key, label, what) {
  if (key.startsWith("KEY_")) {
    EventUtils.synthesizeKey(key);
  } else {
    EventUtils.sendString(key);
  }
  await TestUtils.waitForCondition(() => activeLabel(popup) === label, what);
}

add_task(async function it_shows_each_choices_icon() {
  const el = await iconSelect();
  const button = fieldInner(el);
  Assert.equal(button.localName, "button", "a button stands for the select");
  Assert.equal(el.value, "one", "the first choice is chosen");
  Assert.equal(
    button.querySelector("img").getAttribute("src"),
    ICONS[0],
    "showing the chosen choice's icon"
  );
  const combo = await accessibleOf(button);
  // Gecko reads ARIA's combobox as an editable one (`ARIAMap.cpp`), as it
  // reads Firefox's `moz-select` with icons.
  Assert.equal(
    combo.role,
    Ci.nsIAccessibleRole.ROLE_EDITCOMBOBOX,
    "a combobox"
  );
  Assert.equal(combo.name, "Engine", "named by its label");

  const popup = await listShown(el, () =>
    EventUtils.synthesizeMouseAtCenter(button, {})
  );
  Assert.equal(popup.parentElement.localName, "menulist", "a dropdown's list");
  Assert.equal(button.getAttribute("aria-expanded"), "true", "it says so");
  const items = [...popup.querySelectorAll(":scope > menuitem")];
  Assert.deepEqual(
    items.map(item => item.getAttribute("image")),
    ICONS,
    "each choice shows its icon in the list"
  );
  Assert.deepEqual(
    items.map(item => item.getAttribute("selected") === "true"),
    [true, false, false, false],
    "the chosen one is marked"
  );
  Assert.equal(activeLabel(popup), "One", "the keyboard starts on it");
  const option = await accessibleOf(items[1]);
  Assert.equal(
    option.role,
    Ci.nsIAccessibleRole.ROLE_COMBOBOX_OPTION,
    "each is an option of the combobox's list"
  );
  Assert.equal(
    option.parent.role,
    Ci.nsIAccessibleRole.ROLE_COMBOBOX_LIST,
    "in its list"
  );

  const seen = [];
  for (const type of ["input", "change"]) {
    el.addEventListener(type, () => seen.push(type));
  }
  await listHidden(popup, () =>
    EventUtils.synthesizeMouseAtCenter(items[2], {})
  );
  Assert.equal(el.value, "three", "a click picks a choice");
  Assert.deepEqual(seen, ["input", "change"], "firing input, then change");
  Assert.equal(
    button.querySelector("img").getAttribute("src"),
    ICONS[2],
    "and the button shows its icon"
  );
  Assert.equal(button.getAttribute("aria-expanded"), "false");
});

add_task(async function the_keyboard_picks_from_its_list() {
  const el = await iconSelect();
  const seen = [];
  el.addEventListener("change", () => seen.push(el.value));
  el.focus();
  const button = fieldInner(el);
  Assert.equal(el.shadowRoot.activeElement, button, "it takes the focus");

  // Moving through the open list picks nothing on any platform, though
  // Gecko fires a command for each move on Windows.
  const unpicked = (value, fired, what) => {
    Assert.equal(el.value, value, `${what}: the choice stays`);
    Assert.deepEqual(seen, fired, `${what}: nothing fires`);
  };
  let popup = await listShown(el, () =>
    EventUtils.synthesizeKey("KEY_ArrowDown", { altKey: true })
  );
  await keyTo(popup, "KEY_End", "Four", "End reaches the last");
  unpicked("one", [], "after End");
  await keyTo(popup, "KEY_Home", "One", "Home the first");
  unpicked("one", [], "after Home");
  await keyTo(popup, "th", "Three", "typing moves to a label");
  unpicked("one", [], "after typing");
  Assert.equal(popup.state, "open", "and picks nothing yet");
  await listHidden(popup, () => EventUtils.synthesizeKey("KEY_Enter"));
  Assert.equal(el.value, "three", "Enter picks it");
  Assert.deepEqual(seen, ["three"]);
  Assert.equal(
    el.shadowRoot.activeElement,
    button,
    "and the focus stays on the select"
  );

  popup = await listShown(el, () => EventUtils.synthesizeKey("KEY_F4"));
  await TestUtils.waitForCondition(
    () => activeLabel(popup) === "Three",
    "the list opens on the chosen one"
  );
  await keyTo(popup, "KEY_ArrowDown", "Four", "an arrow moves in the list");
  unpicked("three", ["three"], "after an arrow");
  await listHidden(popup, () => EventUtils.synthesizeKey("KEY_Escape"));
  Assert.equal(el.value, "three", "Escape leaves the choice");
  Assert.deepEqual(seen, ["three"], "and fires nothing");

  if (AppConstants.platform === "macosx") {
    popup = await listShown(el, () => EventUtils.synthesizeKey("KEY_ArrowUp"));
    Assert.ok(popup, "on macOS an arrow opens the list, as a select's");
    await listHidden(popup, () => EventUtils.synthesizeKey("KEY_Escape"));
  } else {
    EventUtils.synthesizeKey("KEY_ArrowDown");
    Assert.equal(el.value, "four", "an arrow steps the choice, as a select's");
    EventUtils.synthesizeKey("KEY_Home");
    Assert.equal(el.value, "one", "and Home goes to the first");
  }
});

add_task(async function its_list_stays_inside_a_small_window() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  // The panel starts after the window opens (`SvalWindow.delayedStartup`),
  // and its start restores the window's workspace and lands on a tab of it.
  await within(win.SvalPanel.started, 40_000, "its panel's startup");
  await resizeWindow(win, 700, 360);
  const many = Array.from({ length: 40 }, (_, i) => [
    `${i}`,
    `Engine ${i}`,
    false,
    ICONS[i % ICONS.length],
  ]);
  const el = await iconSelect(
    win,
    many,
    "inset-block-end: 24px; inset-inline-end: 24px"
  );
  const popup = await listShown(el, () =>
    EventUtils.synthesizeMouseAtCenter(fieldInner(el), {}, win)
  );
  // The popup's window keeps room for the drawn shadow past the list's
  // edge, as its negative margin.
  const rect = popup.getOuterScreenRect();
  const room = -parseFloat(win.getComputedStyle(popup).marginLeft) || 0;
  const list = {
    left: rect.left + room,
    top: rect.top + room,
    right: rect.right - room,
    bottom: rect.bottom - room,
  };
  const frame = {
    left: win.mozInnerScreenX,
    top: win.mozInnerScreenY,
    right: win.mozInnerScreenX + win.innerWidth,
    bottom: win.mozInnerScreenY + win.innerHeight,
  };
  Assert.ok(
    list.left >= frame.left - 1 &&
      list.top >= frame.top - 1 &&
      list.right <= frame.right + 1 &&
      list.bottom <= frame.bottom + 1,
    `the list ${JSON.stringify(list)} is inside its window ${JSON.stringify(frame)}`
  );
  const last = popup.querySelector(":scope > menuitem:last-of-type");
  Assert.greater(
    last.getBoundingClientRect().bottom,
    popup.getBoundingClientRect().bottom,
    "what does not fit is scrolled to"
  );
  await listHidden(popup, () => popup.hidePopup());
});
