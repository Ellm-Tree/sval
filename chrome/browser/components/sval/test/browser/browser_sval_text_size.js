/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings › Appearance › Text size: Sval's windows and its own pages show
 * their text at the chosen size, websites keep theirs, and no line of text in
 * the Workspace panel is cut off at the largest size.
 */

for (const file of ["sval_panel_helpers.js", "sval_preferences_helpers.js"]) {
  Services.scriptloader.loadSubScript(getRootDirectory(gTestPath) + file, this);
}

const { TEXT_SIZE_PREF, TEXT_SIZES } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTextSize.sys.mjs"
);
const { SWITCHER_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const LARGEST = TEXT_SIZES.at(-1);
const SITE = "https://example.com/document-builder.sjs?html=<h1>Site</h1>";

/**
 * @param {Element} el An element holding one line of text.
 * @returns {number} the height the text is drawn at.
 */
function textHeight(el) {
  const range = el.ownerDocument.createRange();
  range.selectNodeContents(el);
  return range.getBoundingClientRect().height;
}

/** @param {Window} win @returns {Element} New tab's label. */
function newTabLabel(win) {
  return win.document.querySelector(".sval-newtab > .sval-label");
}

/**
 * @param {Element} browser A tab's `<browser>`.
 * @returns {Promise<number>} the height of the page's first heading's text.
 */
function headingHeight(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const range = content.document.createRange();
    range.selectNodeContents(content.document.querySelector("h1"));
    return range.getBoundingClientRect().height;
  });
}

add_task(async function choosing_a_size_resizes_sval_and_leaves_websites() {
  await SpecialPowers.pushPrefEnv({ clear: [[TEXT_SIZE_PREF]] });
  const site = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, SITE),
    10_000,
    "the website opening"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(site));
  const siteBefore = await headingHeight(site.linkedBrowser);
  const ui = await openPane(
    "appearance",
    opened => opened.view.section("svalTextSize")?.checkVisibility(),
    "Appearance showing the text size"
  );
  const choice = ui.view.section("svalTextSize").querySelector("sval-choice");
  await choiceDrawn(choice);
  const label = ui.view.settingLabel("svalTextSize");
  const panelBefore = textHeight(newTabLabel(window));
  const pageBefore = textHeight(label);

  choice.scrollIntoView({ block: "center" });
  await pickChoice(choice, String(LARGEST));
  Assert.equal(
    Services.prefs.getIntPref(TEXT_SIZE_PREF),
    LARGEST,
    "a click writes the size"
  );
  await TestUtils.waitForCondition(
    () =>
      textHeight(newTabLabel(window)) > panelBefore &&
      textHeight(label) > pageBefore,
    "the panel's text and the settings' text growing"
  );
  await within(
    BrowserTestUtils.switchTab(gBrowser, site),
    10_000,
    "the switch to the website"
  );
  sameLength(
    await headingHeight(site.linkedBrowser),
    siteBefore,
    "the website's text"
  );
});

add_task(async function a_window_opens_at_the_chosen_size() {
  await SpecialPowers.pushPrefEnv({ set: [[TEXT_SIZE_PREF, TEXT_SIZES[0]]] });
  const usual = textHeight(newTabLabel(window));
  await SpecialPowers.pushPrefEnv({ set: [[TEXT_SIZE_PREF, LARGEST]] });
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "the window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await within(win.SvalPanel.drawn, 10_000, "the window's panel");
  Assert.greater(
    textHeight(newTabLabel(win)),
    usual,
    "the window's panel shows larger text"
  );
});

add_task(async function a_website_opened_from_settings_keeps_its_size() {
  await SpecialPowers.pushPrefEnv({ set: [[TEXT_SIZE_PREF, LARGEST]] });
  const { tab } = await openSettings("appearance");
  const browser = tab.linkedBrowser;
  await TestUtils.waitForCondition(
    () => browser.textZoom === LARGEST / 100,
    "Settings at the chosen size"
  );
  const loaded = BrowserTestUtils.browserLoaded(browser, {
    wantLoad: url => url.startsWith("https://example.com/"),
  });
  BrowserTestUtils.startLoadingURIString(browser, SITE);
  await within(loaded, 10_000, "the website loading");
  await TestUtils.waitForCondition(
    () => browser.textZoom === 1,
    "the website in the same tab at its own size"
  );
});

add_task(async function the_panel_cuts_off_no_line_at_the_largest_size() {
  await SpecialPowers.pushPrefEnv({
    set: [
      [TEXT_SIZE_PREF, LARGEST],
      [SWITCHER_PREF, "strip"],
    ],
  });
  const { ids, engine } = await withFreshPanel();
  const split = crypto.randomUUID();
  await engine.mutate({
    kind: "batch",
    now: Date.now(),
    ops: [
      {
        kind: "addSplit",
        parent: ids.groupA,
        id: split,
        before: null,
        after: ids.tab1,
      },
      ...[ids.tab2, ids.tab3].map((id, i, all) => ({
        kind: "moveNode",
        id,
        newParent: split,
        before: all[i - 1] ?? null,
        after: null,
      })),
      { kind: "rename", id: split, name: "Spec review" },
    ],
  });
  await SvalPanel.refresh();
  const { strip, tree } = SvalPanel._els;
  await TestUtils.waitForCondition(
    () => strip.checkVisibility() && tree.querySelector(".sval-split-name"),
    "the strip and the named split"
  );
  for (const [root, selector] of [
    [strip, ".sval-strip-heading"],
    [strip, "[data-current] > .sval-strip-name"],
    [tree, ".sval-split-name"],
    [tree, ".sval-split-title"],
  ]) {
    const line = root.querySelector(selector);
    Assert.ok(line.checkVisibility(), `${selector} shows`);
    const text = line.ownerDocument.createRange();
    text.selectNodeContents(line);
    const words = text.getBoundingClientRect();
    const box = line.parentElement.getBoundingClientRect();
    Assert.ok(
      words.top >= box.top - 2 && words.bottom <= box.bottom + 2,
      `${selector}'s text lies inside the box around it`
    );
    Assert.lessOrEqual(
      line.scrollHeight,
      line.clientHeight + 2,
      `${selector} holds its whole line`
    );
  }
});
