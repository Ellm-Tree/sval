/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Settings fits a narrow window: in every category, with every Advanced
 * open, nothing runs past its card, the page never scrolls sideways, and a
 * row whose controls don't fit beside its words puts them under the words,
 * which keep their width (WCAG 2.2 1.4.10). At the narrowest the nav's
 * icons go in a row over the categories (`settings-page.css`).
 */

/* import-globals-from head.js */

/** A Gecko rect may round to the device pixel on either side. */
const SLACK = 1;

/** Below this width a row's words count as squeezed. */
const MIN_WORDS = 40;

/**
 * A browser window this wide, closed when the task ends.
 *
 * @param {number} width
 * @returns {Promise<Window>}
 */
async function narrowWindow(width) {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  const resized = BrowserTestUtils.waitForEvent(win, "resize");
  win.resizeTo(width, 800);
  await within(resized, 10_000, "the window narrowing");
  await windowStill(win);
  return win;
}

/**
 * What in the category showing runs past its card, and the rows whose
 * words are squeezed or lie under their controls.
 *
 * @param {object} view
 * @returns {string[]}
 */
function misfits(view) {
  const doc = view.document;
  const found = [];
  const pane = doc.querySelector(".sval-settings-pane:not([hidden])");
  const cards = pane.querySelectorAll(
    ":is(.sval-card, sval-settings-section, [data-sval-pane])"
  );
  for (const card of cards) {
    if (!card.checkVisibility()) {
      continue;
    }
    const edge = card.getBoundingClientRect().right;
    for (const el of card.querySelectorAll("*")) {
      // The Workspace switcher's previews draw a strip cut off at its edge.
      if (!el.checkVisibility() || el.closest("[class*='sval-pv']")) {
        continue;
      }
      const box = el.getBoundingClientRect();
      if (box.width && box.right > edge + SLACK) {
        // An element with no id is named by what a person would know it
        // by: its section, and the key or the setting it belongs to.
        const where = [
          view.sectionOf(el),
          el.closest("sval-setting")?.dataset.settingId,
          el.dataset.svalKey ?? el.dataset.action,
        ].filter(Boolean);
        found.push(
          `${el.localName}#${el.id}${el.id ? "" : ` (${where.join(", ")})`} past its card`
        );
      }
    }
  }
  for (const row of pane.querySelectorAll("sval-row")) {
    const words = row.querySelector(":scope > .sval-setting-text");
    const end = row.querySelector(':scope > [slot="end"]');
    if (!row.checkVisibility() || !words || !end) {
      continue;
    }
    const a = words.getBoundingClientRect();
    const b = end.getBoundingClientRect();
    const besideEnd = a.bottom > b.top + SLACK && b.bottom > a.top + SLACK;
    if (a.width < MIN_WORDS || (besideEnd && a.right > b.left + SLACK)) {
      found.push(`${row.id}'s words`);
    }
  }
  return found;
}

/**
 * What in category `pane` reaches past the page's right edge, which is what
 * scrolls the page sideways: the outermost elements that do, each named by
 * its section.
 *
 * @param {object} view
 * @param {string} pane
 * @param {Element} main The element that scrolls the categories.
 * @returns {string[]}
 */
function pastThePage(view, pane, main) {
  const edge = main.getBoundingClientRect().left + main.clientWidth;
  // The Workspace switcher's previews draw a strip cut off at its edge.
  const past = el =>
    el.checkVisibility() &&
    !el.closest("[class*='sval-pv']") &&
    el.getBoundingClientRect().width > 0 &&
    el.getBoundingClientRect().right > edge + SLACK;
  const holderOf = el => el.parentElement ?? el.getRootNode().host;
  const sectionOf = el => {
    for (let at = el; at; at = holderOf(at)) {
      const id = view.sectionOf(at);
      if (id) {
        return id;
      }
    }
    return pane;
  };
  // Shadow trees included: a control's own parts can be what reaches out.
  return allElementsUnder(view.paneElement(pane))
    .filter(el => past(el) && !(holderOf(el) && past(holderOf(el))))
    .map(
      el =>
        `${el.localName}#${el.id}.${[...el.classList].join(".")} in ${sectionOf(el)}`
    );
}

/**
 * Checks every category of Settings in a window `width` wide.
 *
 * @param {number} width
 */
async function fitsAt(width) {
  const win = await narrowWindow(width);
  const view = await SvalSettingsTestUtils.open({ win });
  atTaskEnd(() => view.close());
  const main = view.document.getElementById("sval-settings-main");
  for (const pane of Object.keys(SvalSettingsTestUtils.PANES)) {
    await view.show(pane);
    const shown = view.paneElement(pane);
    for (const advanced of shown.querySelectorAll("sval-advanced")) {
      if (!advanced.checkVisibility() || advanced.open) {
        continue;
      }
      view.summaryOf(advanced).click();
      await within(
        TestUtils.waitForCondition(() => advanced.open, "Advanced opening"),
        5_000,
        `an Advanced in ${pane}`
      );
    }
    await within(view.window.document.fonts.ready, 5_000, "the page's fonts");
    Assert.deepEqual(misfits(view), [], `${pane} fits ${width}px`);
    Assert.deepEqual(
      pastThePage(view, pane, main),
      [],
      `nothing in ${pane} reaches past the page at ${width}px`
    );
    Assert.lessOrEqual(
      main.scrollWidth,
      main.clientWidth + SLACK,
      `${pane} never scrolls sideways at ${width}px`
    );
  }
}

add_task(async function settings_fits_a_window_700_wide() {
  await fitsAt(700);
});

add_task(async function icon_only_nav_fits_its_icons() {
  const win = await narrowWindow(700);
  const view = await SvalSettingsTestUtils.open({ win });
  atTaskEnd(() => view.close());
  const doc = view.document;
  const link = doc.getElementById("sval-nav-general");
  Assert.ok(
    doc.getElementById("sval-card-button").checkVisibility(),
    "the nav shows only its icons"
  );
  const icon = parseFloat(view.window.getComputedStyle(link, "::before").width);
  const pad = parseFloat(view.window.getComputedStyle(link).paddingInlineStart);
  Assert.lessOrEqual(
    link.getBoundingClientRect().width,
    icon + 2 * pad + SLACK,
    "a category's link is its icon and padding"
  );
});

add_task(async function settings_fits_a_window_500_wide() {
  await fitsAt(500);
});
