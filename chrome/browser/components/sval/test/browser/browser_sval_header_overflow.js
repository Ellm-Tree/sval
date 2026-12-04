/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The toolbar's row at every window width from the window's minimum up: no
 * two controls overlap, each is in the row or in », the address bar keeps
 * its minimum width, and the controls leave the row in their order
 * (`SvalToolbar`, `ROW_LEAVE`). A control that left works from ».
 */

/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  CustomizableUI:
    "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs",
  ROW_LEAVE: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
  SET_CONTROLS: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
});

const PINS_PREF = "browser.sval.siteControls.toolbarButtons";

/** The controls that never leave the row. */
const KEPT = ["sval-panel-button", "back-button", "urlbar-container"];

/**
 * Resizes `win` to `width`, or to its minimum where `width` is below it, and
 * waits for the toolbar to fit there.
 *
 * @param {Window} win
 * @param {number} width
 */
async function sizeTo(win, width) {
  const target = Math.max(width, minOuterWidth(win));
  if (win.outerWidth !== target) {
    const resized = BrowserTestUtils.waitForEvent(win, "resize");
    win.resizeTo(target, win.outerHeight);
    await within(resized, 10_000, `the window resizing to ${target}`);
    await windowStill(win);
  }
  await settled(win);
}

/**
 * Waits for the toolbar to fit `win`'s width.
 *
 * @param {Window} win
 */
async function settled(win) {
  await toolbarFitted(win);
}

/**
 * @param {Window} win
 * @returns {number} The window's minimum outer width.
 */
function minOuterWidth(win) {
  const frame = win.outerWidth - win.innerWidth;
  const min = parseFloat(
    win.getComputedStyle(win.document.documentElement).minWidth
  );
  return Math.ceil(min) + frame;
}

/**
 * The row's controls that take room, in order.
 *
 * @param {Window} win
 * @returns {Element[]}
 */
function rowControls(win) {
  return [
    ...headerRow(win).querySelectorAll(
      ".sval-set-target > :not(#nav-bar), #nav-bar-customization-target > *"
    ),
  ].filter(el => el.getBoundingClientRect().width > 0);
}

/**
 * @param {Window} win
 * @param {Element} node
 * @returns {boolean} Whether `node` has left the row for ».
 */
function overflowed(win, node) {
  return hasLeft(win, node.id) && node.getAttribute("sval-left") === "overflow";
}

/**
 * Asserts the row's state at the window's present width.
 *
 * @param {Window} win
 * @param {number} addressMin The width the address bar keeps at least.
 */
function checkRow(win, addressMin) {
  const doc = win.document;
  const at = `at ${win.outerWidth}px`;
  const bounds = headerRow(win).getBoundingClientRect();
  const controls = rowControls(win)
    .map(el => ({
      id: el.id || el.className,
      rect: el.getBoundingClientRect(),
    }))
    .sort((a, b) => a.rect.left - b.rect.left);
  const layout = controls
    .map(c => `${c.id} ${Math.round(c.rect.left)}-${Math.round(c.rect.right)}`)
    .join(", ");
  for (const { id, rect } of controls) {
    Assert.ok(
      rect.left >= bounds.left - 0.5 && rect.right <= bounds.right + 0.5,
      `${at}, ${id} is inside the row (${layout})`
    );
  }
  // A fractional scale factor draws a row that runs past its room by
  // under 1px without overflowing it.
  for (let i = 1; i < controls.length; i++) {
    Assert.less(
      controls[i - 1].rect.right,
      controls[i].rect.left + 1,
      `${at}, ${controls[i - 1].id} ends before ${controls[i].id} starts (${layout})`
    );
  }
  const urlbar = doc.getElementById("urlbar-container");
  Assert.greaterOrEqual(
    urlbar.getBoundingClientRect().width,
    addressMin - 0.5,
    `${at}, the address bar keeps its minimum (${layout})`
  );
  const kept = [...KEPT];
  if (doc.documentElement.hasAttribute("privatebrowsingmode")) {
    kept.push("sval-private-badge");
  }
  for (const id of kept) {
    const node = doc.getElementById(id);
    Assert.ok(
      inHeader(win, node) && !hasLeft(win, id),
      `${at}, ${id} stays in the row`
    );
    Assert.greater(
      node.getBoundingClientRect().width,
      0,
      `${at}, ${id} takes room in the row`
    );
  }
  const anyOut = ROW_LEAVE.some(id => {
    const node = doc.getElementById(id);
    return node && !node.hidden && overflowed(win, node);
  });
  if (anyOut) {
    Assert.greater(
      overflowButton(win).getBoundingClientRect().width,
      0,
      `${at}, » shows while a control is in it`
    );
  }
  let firstInRow = null;
  for (const id of ROW_LEAVE) {
    const node = doc.getElementById(id);
    if (node.hidden) {
      continue;
    }
    if (!overflowed(win, node)) {
      firstInRow ??= id;
    } else if (firstInRow) {
      Assert.ok(
        false,
        `${at}, ${id} overflowed while ${firstInRow} is in the row`
      );
    }
  }
  const ids = [
    ...Object.values(SET_CONTROLS).flat(),
    ...CustomizableUI.getWidgetIdsInArea(CustomizableUI.AREA_NAVBAR),
  ];
  for (const id of ids) {
    const node = doc.getElementById(id);
    if (!node || node.hidden || win.getComputedStyle(node).display === "none") {
      continue;
    }
    const inRow = inHeader(win, node) && !hasLeft(win, id);
    const out =
      overflowed(win, node) ||
      (CustomizableUI.isWebExtensionWidget(id) &&
        node.getAttribute("overflowedItem") === "true");
    Assert.ok(inRow || out, `${at}, ${id} is in the row or the overflow panel`);
    if (inRow) {
      Assert.greater(
        node.getBoundingClientRect().width,
        0,
        `${at}, ${id} takes room in the row`
      );
    }
  }
}

/**
 * Walks `win` from its minimum width up to 1300px, checking the row at each
 * step, then back down, since controls come back in the order they left.
 *
 * @param {Window} win
 * @param {number} addressMin
 * @returns {Promise<number>} How many controls the panel held at the minimum.
 */
async function walkWidths(win, addressMin) {
  const start = win.outerWidth;
  const min = minOuterWidth(win);
  const widths = [];
  for (let width = min; width < 1300; width += 24) {
    widths.push(width);
  }
  widths.push(1300);
  let atMin = 0;
  for (const width of [...widths, ...widths.slice(0, -1).reverse()]) {
    await sizeTo(win, width);
    checkRow(win, addressMin);
    if (width === min) {
      atMin = ROW_LEAVE.filter(id =>
        overflowed(win, win.document.getElementById(id))
      ).length;
    }
  }
  await sizeTo(win, start);
  return atMin;
}

/**
 * The address bar's minimum width, which `sval-header.css` sets.
 *
 * @param {Window} win
 * @returns {number}
 */
function tokenMin(win) {
  return parseFloat(
    win
      .getComputedStyle(win.document.documentElement)
      .getPropertyValue("--urlbar-container-min-width")
  );
}

/**
 * Opens a foreground tab on `url` in the main window.
 *
 * @param {string} url
 */
function openTab(url) {
  return within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "a tab opening"
  );
}

add_setup(async function () {
  // A control's own menu opens from » once » is open, and » closes as it
  // does: nothing in between may log an error.
  failOnConsoleErrors();
  await SpecialPowers.pushPrefEnv({
    set: [
      [PINS_PREF, JSON.stringify(["javascript", "snip"])],
      ["browser.download.autohideButton", false],
    ],
    // Firefox records the first press of the downloads button.
    clear: [["browser.engagement.downloads-button.has-used"]],
  });
});

add_task(async function the_row_fits_at_every_width() {
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  const atMin = await walkWidths(window, tokenMin(window));
  Assert.greater(atMin, 0, "the narrowest window overflows controls");
  await sizeTo(window, 1300);
  Assert.ok(
    ROW_LEAVE.every(id => !overflowed(window, document.getElementById(id))),
    "every control is back in the row at 1300px"
  );
});

add_task(async function a_jump_in_width_fits_the_row() {
  // A window resized in one step, as a drag's release or a zoom does, fits
  // as one walked there does, and stays fitted through the fits after.
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  for (const [from, to] of [
    [1400, 500],
    [760, 500],
    [500, 1400],
    [1000, 600],
    [600, 1000],
  ]) {
    await sizeTo(window, from);
    await sizeTo(window, to);
    for (let i = 0; i < 3; i++) {
      await settled(window);
      checkRow(window, tokenMin(window));
    }
  }
});

add_task(async function the_window_narrows_past_the_row() {
  // The window's minimum holds only what never leaves the row: every control
  // that can leave does not fit beside them at that width.
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await sizeTo(window, 1300);
  const room = ROW_LEAVE.map(id => document.getElementById(id))
    .filter(node => !node.hidden)
    .reduce((sum, node) => sum + node.getBoundingClientRect().width, 0);
  await sizeTo(window, 0);
  Assert.less(
    window.outerWidth,
    minOuterWidth(window) + room,
    "the window's minimum leaves no room for every control that can leave"
  );
});

add_task(async function the_order_holds_in_a_split() {
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  const tabs = [];
  for (let i = 0; i < 2; i++) {
    tabs.push(await openTab(`https://example.com/split-${i}`));
  }
  // Firefox records the first split it shows, as its own tests clear.
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  gBrowser.addTabSplitView(tabs);
  const split = document.getElementById("split-view-button");
  await TestUtils.waitForCondition(
    () => !split.hidden,
    "the split button shows"
  );
  await walkWidths(window, tokenMin(window));

  await sizeTo(window, 0);
  const rowOrder = Object.values(SET_CONTROLS).flat();
  const listed = rowOrder.filter(id =>
    overflowed(window, document.getElementById(id))
  );
  const list = document.getElementById("sval-overflow-list");
  Assert.deepEqual(
    [...list.children].map(node => node.id).filter(id => listed.includes(id)),
    listed,
    "» lists its controls in the row's order"
  );

  const menu = document.getElementById("split-view-menu");
  await openOverflow(window);
  const shown = BrowserTestUtils.waitForEvent(menu, "popupshown");
  EventUtils.synthesizeMouseAtCenter(split, {});
  await within(shown, 5_000, "the split view menu's popupshown");
  Assert.greater(
    menu.getBoundingClientRect().width,
    0,
    "the split view menu opens from the overflow panel"
  );
  const hidden = BrowserTestUtils.waitForEvent(menu, "popuphidden");
  menu.hidePopup();
  await within(hidden, 5_000, "the split view menu's popuphidden");
});

add_task(async function a_private_window_fits_at_every_width() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    10_000,
    "a private window opening"
  );
  await walkWidths(win, tokenMin(win));
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the private window closing"
  );
});

add_task(async function every_pinned_site_control_fits_at_every_width() {
  await SpecialPowers.pushPrefEnv({
    set: [
      [
        PINS_PREF,
        JSON.stringify([
          "javascript",
          "remove",
          "snip",
          "colorshift",
          "clean-address",
        ]),
      ],
    ],
  });
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await walkWidths(window, tokenMin(window));
});

add_task(async function a_control_that_appears_overflows() {
  // The reader button shows only on a page Reader View can read, after the
  // row has settled at its width.
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  await sizeTo(window, 1300);
  const reader = document.getElementById("reader-mode-button");
  const favorite = document.getElementById("sval-favorite-button");
  // The narrowest width that keeps the favorite button in the row: what
  // leaves before it has left, and the hidden reader button, which leaves
  // just before it, takes no room.
  let fits = 1300;
  while (fits > minOuterWidth(window)) {
    await sizeTo(window, fits - 4);
    if (overflowed(window, favorite)) {
      break;
    }
    fits -= 4;
  }
  // From above, the row fits the same way as from below.
  await sizeTo(window, 1300);
  await sizeTo(window, fits);
  Assert.ok(!overflowed(window, reader), "the reader button is in the row");
  Assert.ok(!overflowed(window, favorite), "the favorite button is in the row");
  reader.hidden = false;
  atTaskEnd(() => {
    reader.hidden = true;
  });
  await TestUtils.waitForCondition(
    () => overflowed(window, reader),
    "the reader button overflows once it shows"
  );
  await settled(window);
  checkRow(window, tokenMin(window));
});

add_task(async function a_control_that_shows_late_leaves_in_its_order() {
  // Firefox shows the downloads button at a window's delayed startup, which
  // a narrow window reaches after its row has fitted: the button joins the
  // controls after it in », and comes back after them.
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  const downloads = document.getElementById("downloads-button");
  await sizeTo(window, 1300);
  downloads.hidden = true;
  atTaskEnd(() => {
    downloads.hidden = false;
  });
  await sizeTo(window, 0);
  Assert.ok(
    ROW_LEAVE.slice(ROW_LEAVE.indexOf("downloads-button") + 1).some(id =>
      overflowed(window, document.getElementById(id))
    ),
    "controls after the hidden downloads button have left"
  );
  downloads.hidden = false;
  await settled(window);
  checkRow(window, tokenMin(window));
  await walkWidths(window, tokenMin(window));
});

add_task(async function overflowed_controls_work_from_the_panel() {
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  await sizeTo(window, 0);
  const button = overflowButton(window);

  for (const id of ["downloads-button", "sval-favorite-button"]) {
    Assert.ok(
      overflowed(window, document.getElementById(id)),
      `${id} is in the overflow panel at the minimum`
    );
  }

  const downloads = document.getElementById("downloadsPanel");
  await openOverflow(window);
  const downloadsShown = BrowserTestUtils.waitForEvent(downloads, "popupshown");
  document.getElementById("downloads-button").click();
  await within(downloadsShown, 5_000, "the downloads panel's popupshown");
  Assert.ok(
    button.contains(downloads.anchorNode),
    "the downloads panel opens from »"
  );
  const downloadsHidden = BrowserTestUtils.waitForEvent(
    downloads,
    "popuphidden"
  );
  downloads.hidePopup();
  await within(downloadsHidden, 5_000, "the downloads panel's popuphidden");

  const favorite = document.getElementById("sval-favorite-button");
  const starred = favorite.hasAttribute("starred");
  await openOverflow(window);
  favorite.click();
  await TestUtils.waitForCondition(
    () => favorite.hasAttribute("starred") !== starred,
    "the favorite button's state changes from the panel"
  );
  await openOverflow(window);
  favorite.click();
  await TestUtils.waitForCondition(
    () => favorite.hasAttribute("starred") === starred,
    "the favorite button's state changes back from the panel"
  );
});

add_task(async function the_site_menu_opens_from_the_overflow_button() {
  // A private window's minimum leaves the least room beside the private
  // badge, so its site controls overflow on every platform.
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    10_000,
    "a private window opening"
  );
  await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, "https://example.com/"),
    10_000,
    "a tab opening"
  );
  await sizeTo(win, 0);
  const doc = win.document;
  const button = doc.getElementById("sval-site-menu-button");
  Assert.ok(
    overflowed(win, button),
    "the chevron is in the overflow panel at the minimum"
  );
  const siteMenu = doc.getElementById("sval-site-menu");
  await openOverflow(win);
  const menuShown = BrowserTestUtils.waitForEvent(siteMenu, "popupshown");
  button.click();
  await within(menuShown, 5_000, "the site menu's popupshown");
  Assert.ok(
    overflowButton(win).contains(siteMenu.anchorNode),
    "the site menu opens from »"
  );
  const menuHidden = BrowserTestUtils.waitForEvent(siteMenu, "popuphidden");
  siteMenu.hidePopup();
  await within(menuHidden, 5_000, "the site menu's popuphidden");
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the private window closing"
  );
});

add_task(async function the_overflow_panel_offers_no_customize_mode() {
  const panel = document.getElementById("widget-overflow");
  Assert.ok(
    !panel.querySelector('[command="cmd_CustomizeToolbars"]'),
    "the overflow panel has no item that opens customize mode"
  );
  Assert.ok(
    !document
      .getElementById("customizationPanelItemContextMenu")
      .querySelector('[command="cmd_CustomizeToolbars"]'),
    "an overflowed widget's context menu has no item that opens customize mode"
  );
});

add_task(async function the_overflow_button_draws_its_chevrons() {
  const { iconURL } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
  );
  const button = overflowButton(window);
  const url = getComputedStyle(button)
    .listStyleImage.replace(/^url\("/, "")
    .replace(/"\)$/, "");
  const shapeOf = async href => {
    const text = await (await fetch(href)).text();
    const svg = new DOMParser().parseFromString(text, "image/svg+xml");
    return [...svg.querySelectorAll("path, polyline, circle, rect, line")].map(
      el => el.outerHTML.replace(/\s+/g, " ")
    );
  };
  Assert.deepEqual(
    await shapeOf(url),
    await shapeOf(iconURL("overflow")),
    "the » button draws the inventory's overflow chevrons"
  );
  Assert.notDeepEqual(
    await shapeOf(url),
    await shapeOf(iconURL("performance")),
    "and no gauge"
  );
});

add_task(async function the_overflow_button_closes_the_last_pill() {
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  await sizeTo(window, 0);
  const button = overflowButton(window);
  const extensions = document.getElementById("unified-extensions-button");
  Assert.ok(button.checkVisibility(), "the » button shows");
  const iconOf = el =>
    el.querySelector(":scope > .toolbarbutton-icon").getBoundingClientRect();
  const box = button.getBoundingClientRect();
  const theirs = extensions.getBoundingClientRect();
  Assert.equal(iconOf(button).width, iconOf(extensions).width, "icon width");
  Assert.equal(iconOf(button).height, iconOf(extensions).height, "icon height");
  Assert.equal(box.height, theirs.height, "button height");
  Assert.equal(box.top, theirs.top, "on the same line");
  const style = getComputedStyle(button);
  const pill = getComputedStyle(extensions);
  for (const name of ["background-color", "border-top-color", "box-shadow"]) {
    Assert.equal(
      style.getPropertyValue(name),
      pill.getPropertyValue(name),
      `the » button is filled as the pills are: ${name}`
    );
  }
  // It closes the pill before it, with no gap between them.
  const pillOf = el => el.closest(".sval-set-target");
  const own = pillOf(button);
  const ownBox = own.getBoundingClientRect();
  const before = [...document.querySelectorAll(".sval-set-target")]
    .filter(
      el =>
        el !== own &&
        headerRow(window).contains(el) &&
        el.checkVisibility() &&
        el.getBoundingClientRect().right <= ownBox.left + 0.5
    )
    .at(-1);
  const name = before.closest(".sval-set").dataset.set;
  Assert.equal(
    Math.round(ownBox.left),
    Math.round(before.getBoundingClientRect().right),
    `the » button follows the ${name} pill with no gap`
  );
  Assert.equal(
    getComputedStyle(before).borderEndEndRadius,
    "0px",
    `the ${name} pill leaves its end to the » button`
  );
  Assert.equal(
    getComputedStyle(own).borderEndEndRadius,
    "999px",
    "which rounds it"
  );
});

add_task(async function the_overflow_panel_is_as_wide_as_its_rows() {
  const width = window.outerWidth;
  atTaskEnd(() => sizeTo(window, width));
  await openTab("https://example.com/");
  await sizeTo(window, 0);
  await openOverflow(window);
  const rows = [
    ...document.querySelectorAll(
      "#sval-overflow-list > :is(toolbarbutton, toolbaritem)"
    ),
  ].filter(row => row.checkVisibility());
  Assert.greater(rows.length, 0, "the panel holds rows");
  const view = document.getElementById("widget-overflow-mainView");
  // Each row as wide as its own icon and label make it.
  const natural = Math.max(
    ...rows.map(row => {
      const style = getComputedStyle(row);
      row.style.width = "max-content";
      const own = row.getBoundingClientRect().width;
      row.style.removeProperty("width");
      return own + parseFloat(style.marginLeft) + parseFloat(style.marginRight);
    })
  );
  const wide = view.getBoundingClientRect().width;
  Assert.lessOrEqual(
    wide,
    Math.ceil(natural) + 1,
    "the panel is no wider than its widest row needs"
  );
  Assert.less(
    wide,
    29 * parseFloat(getComputedStyle(view).fontSize),
    "and narrower than Firefox's main menu"
  );
  for (const row of rows) {
    const style = getComputedStyle(row);
    Assert.equal(style.borderTopStyle, "none", `${row.id} has no frame`);
    Assert.equal(style.boxShadow, "none", `${row.id} has no shadow`);
    const label = row.querySelector(":scope > .toolbarbutton-text");
    if (label) {
      Assert.lessOrEqual(
        label.scrollWidth,
        label.clientWidth,
        `${row.id}'s label is whole`
      );
    }
  }
});

add_task(async function every_control_that_can_leave_has_words_in_overflow() {
  // » lists a control as a row of its icon and its label, so each control
  // that can go there carries a label.
  for (const id of ROW_LEAVE) {
    const node = document.getElementById(id);
    if (!node) {
      continue;
    }
    await translated(node, ...node.querySelectorAll("[data-l10n-id]"));
    // A toolbar item of buttons shows them as its rows.
    const buttons = [...node.querySelectorAll("toolbarbutton")];
    const named = buttons.length ? buttons : [node];
    for (const el of named) {
      const words = el.getAttribute("label") || el.getAttribute("sval-name");
      Assert.ok(words?.trim(), `${el.id} has words for its row in »`);
    }
  }
});
