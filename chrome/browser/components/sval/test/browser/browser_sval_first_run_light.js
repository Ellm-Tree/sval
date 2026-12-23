/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * First run on a computer whose appearance is Light (first-run spec §3):
 * the sheet is the night sheet all the same. It answers the dark scheme,
 * every screen's words are light on what they are drawn on, its buttons'
 * among them, and the introduction's scenes show their window as a dark
 * window wears its colour.
 */

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_first_run_helpers.js */
/* import-globals-from sval_first_run_dialog_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_dialog_helpers.js",
  this
);

const { SvalColor } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);

/**
 * @param {string|object} colour As `contrastRatio` takes.
 * @returns {number} How light `colour` is, from 1 for black to 21 for
 *   white.
 */
function lightness(colour) {
  return contrastRatio(colour, "#000000");
}

/**
 * @param {Element} el
 * @returns {?Element} What `el` is drawn in: its parent, or the host of
 *   the shadow tree it is in.
 */
function holderOf(el) {
  return el.parentElement ?? el.getRootNode().host ?? null;
}

/**
 * @param {Element} el
 * @returns {{r: number, g: number, b: number}} The colour behind `el`'s
 *   words: every background colour from the first opaque one inwards, its
 *   own included, each drawn over the one before.
 */
function behindWordsOf(el) {
  const win = el.documentGlobal;
  const layers = [];
  for (let node = el; node; node = holderOf(node)) {
    const fill = rgbaOf(win.getComputedStyle(node).backgroundColor);
    if (fill.a > 0) {
      layers.unshift(fill);
    }
    if (fill.a === 1) {
      break;
    }
  }
  return layers
    .slice(1)
    .reduce((under, top) => paintedOver(top, under), layers[0]);
}

/**
 * @param {Element} el
 * @returns {Element[]} The elements whose style draws the words `el`
 *   holds: `el` for text of its own or what a field holds, and for text an
 *   element's shadow tree shows, the slot it shows it in.
 */
function wordHoldersOf(el) {
  const holders = new Set();
  if (["input", "textarea"].includes(el.localName) && el.value.trim()) {
    holders.add(el);
  }
  for (const node of el.childNodes) {
    if (node.nodeType === Node.TEXT_NODE && node.textContent.trim()) {
      holders.add(el.shadowRoot ? node.assignedSlot : el);
    }
  }
  holders.delete(null);
  return [...holders];
}

/**
 * Checks that the words on the screen first run shows are light on what
 * they are drawn on, in its elements' shadow trees too.
 *
 * @param {Document} doc The dialog's document.
 * @param {string} what The screen's name.
 */
function checkWords(doc, what) {
  const win = doc.defaultView;
  const dark = [];
  let read = 0;
  const walk = el => {
    if (!el.getClientRects().length) {
      return;
    }
    for (const holder of wordHoldersOf(el)) {
      const behind = behindWordsOf(holder);
      const words = paintedOver(
        rgbaOf(win.getComputedStyle(holder).color),
        behind
      );
      read++;
      if (lightness(words) <= lightness(behind)) {
        dark.push([el.localName, ...el.classList].join("."));
      }
    }
    for (const child of [...(el.shadowRoot?.children ?? []), ...el.children]) {
      walk(child);
    }
  };
  walk(shownSection(doc));
  Assert.greater(read, 0, `${what} shows words`);
  Assert.deepEqual(dark, [], `${what}: every word is light on its ground`);
}

/**
 * Checks one scene of the introduction: it takes the dark scheme, and a
 * window it tints wears a colour as a dark window does.
 *
 * @param {Element} frame The scene's frame.
 */
async function checkScene(frame) {
  const scene = frame.closest(".sval-fr-hero").dataset.scene;
  await TestUtils.waitForCondition(
    () => frame.contentDocument?.body?.childElementCount,
    `the ${scene} scene is drawn`
  );
  const win = frame.contentWindow;
  const root = frame.contentDocument.documentElement;
  Assert.ok(
    win.matchMedia("(prefers-color-scheme: dark)").matches,
    `the ${scene} scene takes the dark scheme`
  );
  if (!root.hasAttribute("data-sval-tint")) {
    return;
  }
  const more = win.matchMedia("(prefers-contrast: more)").matches;
  const tint = root.style.getPropertyValue("--sval-tint");
  Assert.ok(
    SvalColor.PRESETS.some(
      color =>
        SvalColor.windowProperties(
          SvalColor.windowLook({ color }, { scheme: "dark", more })
        )["--sval-tint"] === tint
    ),
    `the ${scene} scene's window wears its colour as a dark window does`
  );
}

add_task(async function first_run_is_dark_on_a_light_system() {
  keepFirstRunPrefs();
  const doc = await firstRunShown();
  const win = doc.defaultView;
  Assert.ok(
    matchMedia("(prefers-color-scheme: light)").matches,
    "the system's appearance is Light"
  );
  Assert.ok(
    win.matchMedia("(prefers-color-scheme: dark)").matches,
    "the sheet answers the dark scheme"
  );
  Assert.equal(
    win.getComputedStyle(doc.documentElement).colorScheme,
    "dark",
    "and draws in it"
  );

  const intro = shownSection(doc);
  const frames = [...intro.querySelectorAll(".sval-fr-hero-scene")];
  for (const [i, dot] of [
    ...intro.querySelectorAll(".sval-fr-dot"),
  ].entries()) {
    await clickOn(dot, `the introduction's dot ${i + 1}`);
    checkWords(doc, `the introduction's screen ${i + 1}`);
    if (i > 0) {
      await checkScene(frames[i - 1]);
    }
  }

  await toQuestion(doc);
  checkWords(doc, STEPS.question);
  const path = pathOf(
    { ...SvalFirstRunModel.defaults(), importPlan: [] },
    await realFacts()
  );
  await walkToEnd(doc, path.slice(path.indexOf(STEPS.question) + 1), step =>
    checkWords(doc, step)
  );
  await continueTo(doc, STEPS.welcome);
  checkWords(doc, STEPS.welcome);
  await startBrowsing(doc);
});
