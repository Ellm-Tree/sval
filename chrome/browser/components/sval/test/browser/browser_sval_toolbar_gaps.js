/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A toolbar row spaces its items by one gap, `--sval-set-gap`: no two
 * neighbours stand nearer or overlap, above the page, in the Workspace
 * panel, in the hidden panel's corner and in a Peek's header.
 */

/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  CustomizableUI:
    "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs",
});

const PEEK_PAGE = "https://example.com/browser/?toolbar-gaps";

/**
 * @param {Window} win
 * @returns {number} The row's gap.
 */
function gapOf(win) {
  return parseFloat(
    win
      .getComputedStyle(win.document.documentElement)
      .getPropertyValue("--sval-set-gap")
  );
}

/**
 * The box `el` paints, its outlines and its descendants' included, such as
 * a focus ring drawn outside a pill.
 *
 * @param {Window} win
 * @param {Element} el
 * @returns {{left: number, right: number, top: number, bottom: number, width: number}}
 */
function paintedBox(win, el) {
  const own = el.getBoundingClientRect();
  const box = {
    left: own.left,
    right: own.right,
    top: own.top,
    bottom: own.bottom,
  };
  for (const part of [el, ...el.querySelectorAll("*")]) {
    const style = win.getComputedStyle(part);
    if (style.outlineStyle === "none" || !parseFloat(style.outlineWidth)) {
      continue;
    }
    const r = part.getBoundingClientRect();
    if (!r.width) {
      continue;
    }
    const reach =
      parseFloat(style.outlineWidth) + parseFloat(style.outlineOffset);
    box.left = Math.min(box.left, r.left - reach);
    box.right = Math.max(box.right, r.right + reach);
    box.top = Math.min(box.top, r.top - reach);
    box.bottom = Math.max(box.bottom, r.bottom + reach);
  }
  box.width = box.right - box.left;
  return box;
}

/**
 * Checks no two neighbours on a line of `row` stand nearer than the gap,
 * each measured to the edge of what it paints.
 * Two parts the row joins into one pill, » with the pill before it and
 * Page with the site controls, meet by design.
 *
 * @param {Window} win
 * @param {Element} row
 * @param {string} where
 */
function checkGaps(win, row, where) {
  const gap = gapOf(win);
  Assert.greater(gap, 0, `${where}: the row has a gap`);
  const items = [...row.children]
    .filter(
      el =>
        !el.classList.contains("sval-set-break") &&
        el.checkVisibility({ visibilityProperty: true }) &&
        el.getBoundingClientRect().width > 0
    )
    .map(el => ({ el, box: paintedBox(win, el) }));
  const onOneLine = (a, b) =>
    Math.min(a.box.bottom, b.box.bottom) > Math.max(a.box.top, b.box.top);
  const joined = el =>
    el.matches('.sval-set[data-set="overflow"]') ||
    (row.hasAttribute("sval-joined") &&
      el.matches('.sval-set[data-set="page"]'));
  let pairs = 0;
  for (const item of items) {
    const next = items
      .filter(
        other =>
          other !== item &&
          onOneLine(item, other) &&
          other.box.left >= item.box.left + item.box.width / 2
      )
      .sort((a, b) => a.box.left - b.box.left)[0];
    if (!next || joined(next.el)) {
      continue;
    }
    pairs++;
    const room = next.box.left - item.box.right;
    const name = el => el.id || el.dataset.set || el.className;
    Assert.greaterOrEqual(
      room,
      gap - 0.5,
      `${where}: ${name(item.el)} and ${name(next.el)} stand ${room.toFixed(1)}px apart`
    );
  }
  return pairs;
}

/**
 * Loads an extension whose button is pinned, unloaded when the task ends.
 *
 * @param {string} name
 */
async function pinnedExtension(name) {
  const id = `${name}-gaps@sval.invalid`;
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name,
      browser_specific_settings: { gecko: { id } },
      browser_action: { default_area: "navbar", default_title: name },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  const widgetId = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID(id)
  ).widget.id;
  atTaskEnd(async () => {
    CustomizableUI.removeWidgetFromArea(widgetId);
    await extension.unload();
  });
}

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.download.autohideButton", false]],
  });
});

add_task(async function the_row_above_the_page_spaces_its_items() {
  await pinnedExtension("one");
  await pinnedExtension("two");
  const tab = await openPage("https://example.com/");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await toolbarFitted(window);
  Assert.ok(
    document.getElementById("downloads-button").checkVisibility(),
    "the downloads button shows"
  );
  const row = document.getElementById("sval-toolbar");
  Assert.greaterOrEqual(
    checkGaps(window, row, "above the page"),
    3,
    "neighbours checked"
  );
  // As narrow as the row's pills close up to their gaps.
  const width = window.outerWidth;
  atTaskEnd(async () => {
    window.resizeTo(width, window.outerHeight);
    await windowStill(window);
    await toolbarFitted(window);
  });
  window.resizeTo(900, window.outerHeight);
  await windowStill(window);
  await toolbarFitted(window);
  checkGaps(window, row, "above the page, 900px wide");
  gURLBar.focus();
  atTaskEnd(() => gBrowser.selectedBrowser.focus());
  await TestUtils.waitForCondition(
    () => gURLBar.hasAttribute("focused"),
    "the address focused"
  );
  checkGaps(window, row, "above the page, the address focused");
});

add_task(async function the_panels_rows_and_corner_space_their_items() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.toolbar.inPanel", true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await toolbarFitted(window);
  const row = document.getElementById("sval-toolbar");
  Assert.greater(
    checkGaps(window, row, "in the panel"),
    0,
    "neighbours checked"
  );

  const box = document.getElementById("sval-panel-container");
  SvalPanel.toggleVisible();
  atTaskEnd(async () => {
    SvalPanel.toggleVisible();
    await TestUtils.waitForCondition(
      () =>
        !box.hasAttribute("sval-collapsed") && !box.hasAttribute("sval-moving"),
      "the panel shown"
    );
  });
  await TestUtils.waitForTick();
  await TestUtils.waitForCondition(
    () =>
      box.hasAttribute("sval-collapsed") &&
      !box.hasAttribute("sval-moving") &&
      document.getElementById("sval-panel-corner").checkVisibility(),
    "the hidden panel's corner"
  );
  checkGaps(window, document.getElementById("sval-panel-corner"), "the corner");
});

add_task(async function zero_gs_corner_spaces_its_items() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.toolbar.zeroG", true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await toolbarFitted(window);
  const box = document.getElementById("sval-panel-container");
  // Where the system draws the window's buttons, Zero-G's corner has
  // nothing to show (`sval-toolbar.css`, hidden panel).
  const corner = document.getElementById("sval-panel-corner");
  const shows = document.documentElement.hasAttribute("customtitlebar");
  await TestUtils.waitForCondition(
    () =>
      box.hasAttribute("sval-collapsed") &&
      !box.hasAttribute("sval-moving") &&
      corner.checkVisibility() === shows,
    "the panel hidden for Zero-G"
  );
  if (!shows) {
    return;
  }
  checkGaps(window, corner, "the corner in Zero-G");
});

add_task(async function a_peeks_header_spaces_its_items() {
  const opened = BrowserTestUtils.waitForNewWindow({ url: PEEK_PAGE });
  runCommandLine(["-url", PEEK_PAGE]);
  const win = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing")
  );
  await TestUtils.waitForCondition(
    () => !win.document.getElementById("sval-peek-open").hidden,
    "its open button names a workspace"
  );
  await SvalToolbar.fitted(win);
  // A Peek opens with its address focused.
  win.gURLBar.focus();
  await TestUtils.waitForCondition(
    () => win.gURLBar.hasAttribute("focused"),
    "the Peek's address focused"
  );
  const row = win.document.getElementById("sval-toolbar");
  Assert.ok(
    row.contains(win.document.getElementById("sval-peek-tag")),
    "the tag stands in the row"
  );
  Assert.greater(checkGaps(win, row, "a Peek"), 1, "neighbours checked");
});
