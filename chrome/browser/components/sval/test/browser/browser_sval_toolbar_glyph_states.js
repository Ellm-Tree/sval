/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Every glyph on the toolbar shows in every state its button takes: at
 * rest, under the pointer and pressed by it, and for a toggle that is on,
 * in each of those on its pressed look's chip (header signals spec §1).
 * In the row and in the Workspace panel, in a solid and a see-through
 * window, light and dark. `browser_sval_toolbar_icons.js` checks that
 * each glyph draws whole; this file checks it can be seen.
 */

/* import-globals-from head.js */
/* import-globals-from sval_header_toggle_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_toggle_helpers.js",
  this
);

const ARTICLE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_reader_article.html";
const PINS_PREF = "browser.sval.toolbar.pins";
const IN_PANEL_PREF = "browser.sval.toolbar.inPanel";

/** The toggles that take the pressed look, by how each is turned on. */
const TOGGLES = [
  "sval-panel-button",
  "sval-history-button",
  "sval-remove-button",
  "sval-snip-button",
  "sval-markup-button",
  "sval-colorshift-button",
  "reader-mode-button",
];

/** The pointer's states, as pseudo-class locks. */
const POINTER = [[], [":hover"], [":hover", ":active"]];

const LOOKS = [false, true].flatMap(see =>
  [false, true].map(dark => ({ see, dark }))
);

keepPrefs(PINS_PREF, IN_PANEL_PREF);

/**
 * Puts `button` on or off as its own code does: the reader button by
 * Reader View's attribute, the others by `aria-pressed`.
 *
 * @param {Element} button
 * @param {?boolean} on Null puts back what `button` had.
 * @param {?string} [had]
 */
function press(button, on, had = null) {
  const name =
    button.id === "reader-mode-button" ? "readeractive" : "aria-pressed";
  if (on === null) {
    if (had === null) {
      button.removeAttribute(name);
    } else {
      button.setAttribute(name, had);
    }
  } else if (name === "readeractive") {
    button.toggleAttribute(name, on);
  } else {
    button.setAttribute(name, String(on));
  }
}

/**
 * @param {Element} icon
 */
function settled(icon) {
  return within(
    TestUtils.waitForCondition(
      () => !icon.getAnimations().length,
      "the icon's colours settle"
    ),
    10_000,
    "the icon's colours settling"
  );
}

/**
 * Locks `states` on `button` until the returned function lifts them.
 *
 * @param {Element} button
 * @param {string[]} states
 * @returns {() => void}
 */
function lock(button, states) {
  for (const state of states) {
    InspectorUtils.addPseudoClassLock(button, state);
  }
  return () => {
    for (const state of states) {
      InspectorUtils.removePseudoClassLock(button, state);
    }
  };
}

/**
 * Checks each shown button's glyph in each pointer state, and each toggle's
 * on its chip.
 *
 * @param {string} where
 * @returns {Promise<number>} How many glyphs were checked.
 */
async function checkStates(where) {
  let checked = 0;
  const buttons = [
    ...document.querySelectorAll(
      ":is(#sval-toolbar, #sval-toolbar-records) toolbarbutton"
    ),
  ].filter(
    b =>
      b.checkVisibility({ visibilityProperty: true }) &&
      b.querySelector(":scope > .toolbarbutton-icon")
  );
  for (const button of buttons) {
    const icon = button.querySelector(":scope > .toolbarbutton-icon");
    const name = `${where}, ${button.id || button.className}`;
    const toggle = TOGGLES.includes(button.id);
    let had = button.getAttribute("aria-pressed");
    if (button.id === "reader-mode-button") {
      had = button.hasAttribute("readeractive") ? "" : null;
    }
    try {
      if (toggle) {
        press(button, false);
      }
      await settled(icon);
      const image = getComputedStyle(icon).listStyleImage;
      const ink = getComputedStyle(icon).fill;
      Assert.notEqual(image, "none", `${name}: it has a glyph`);
      for (const states of POINTER) {
        const unlock = lock(button, states);
        try {
          await settled(icon);
          const style = getComputedStyle(icon);
          const what = `${name}, ${states.join("") || "at rest"}`;
          Assert.equal(style.listStyleImage, image, `${what}: its glyph`);
          Assert.equal(style.fill, ink, `${what}: its ink`);
          Assert.equal(style.opacity, "1", `${what}: it is opaque`);
        } finally {
          unlock();
        }
      }
      if (toggle) {
        press(button, true);
        for (const states of POINTER) {
          const unlock = lock(button, states);
          try {
            await settled(icon);
            const chip = paintedColour(icon);
            const ratio = contrastRatio(getComputedStyle(icon).fill, chip);
            Assert.greaterOrEqual(
              ratio,
              3,
              `${name}, on, ${states.join("") || "at rest"}: the glyph is ${ratio.toFixed(2)}:1 against its chip`
            );
          } finally {
            unlock();
          }
        }
      }
      checked++;
    } finally {
      if (toggle) {
        press(button, null, had);
      }
    }
  }
  return checked;
}

add_task(async function every_glyph_shows_in_every_state() {
  Services.prefs.setStringPref(
    PINS_PREF,
    JSON.stringify(["javascript", "remove", "snip", "markup", "colorshift"])
  );
  const tab = await openPage(ARTICLE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await TestUtils.waitForCondition(
    () => document.getElementById("reader-mode-button").checkVisibility(),
    "the reader button on an article"
  );
  for (const inPanel of [false, true]) {
    Services.prefs.setBoolPref(IN_PANEL_PREF, inPanel);
    const placement = inPanel ? "the panel" : "the row";
    await TestUtils.waitForCondition(
      () =>
        !!document
          .getElementById("sval-toolbar")
          ?.closest("#sval-panel-container") === inPanel,
      `the toolbar in ${placement}`
    );
    for (const { see, dark } of LOOKS) {
      await windowSeeThrough(see);
      await inTheme(window, dark);
      const where = `${placement}, ${see ? "see-through" : "solid"} ${dark ? "dark" : "light"}`;
      const checked = await checkStates(where);
      Assert.greaterOrEqual(checked, TOGGLES.length, `${where}: checked`);
    }
  }
});
