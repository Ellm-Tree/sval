/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' choices of one among a few are `sval-choice` groups: each is
 * drawn in its look, named by its label, shows its pref, writes the pref
 * on a click and on each arrow key, as the radios it replaces did, and
 * follows a change made elsewhere. The page has no native radio of its own
 * left in these cards.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const {
  SWITCHER_PREF,
  STRIP_NAMES_PREF,
  STRIP_NAMES_AT_PREF,
  STRIP_WHEEL_PREF: WHEEL_PREF,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const { DISPLAY_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs"
);
const { IN_PANEL_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
);

/**
 * Each pref-backed choice: its name, its look, its setting, whose label
 * names it, its pref and the values it offers in order.
 */
const CHOICES = [
  {
    name: "sval-urlbar-display",
    look: "segments",
    setting: "svalUrlbarDisplay",
    pref: DISPLAY_PREF,
    values: ["domain", "path", "full"],
  },
  {
    name: "sval-toolbar",
    look: "cards",
    setting: "svalToolbarPlace",
    pref: IN_PANEL_PREF,
    values: ["above", "panel", "zero-g"],
    toPref: value => value === "panel",
  },
  {
    name: "sval-switcher",
    look: "cards",
    setting: "svalSwitcher",
    pref: SWITCHER_PREF,
    values: ["menu", "strip"],
  },
  {
    name: "sval-strip-names",
    look: "cards",
    setting: "svalStripNames",
    pref: STRIP_NAMES_PREF,
    values: ["all", "current", "none"],
  },
  {
    name: "sval-strip-at",
    look: "cards",
    setting: "svalStripAt",
    pref: STRIP_NAMES_AT_PREF,
    values: ["below", "beside"],
  },
  {
    name: "sval-strip-wheel",
    look: "cards",
    setting: "svalStripWheel",
    pref: WHEEL_PREF,
    values: ["slide", "switch"],
  },
];

/**
 * The pref's value as the choice writes it.
 *
 * @param {object} choice From `CHOICES`.
 * @returns {string|boolean}
 */
function prefOf(choice) {
  return choice.toPref
    ? Services.prefs.getBoolPref(choice.pref, false)
    : Services.prefs.getStringPref(choice.pref, "");
}

/**
 * Settings, at Appearance, with the strip's choices shown.
 *
 * @returns {Promise<object>}
 */
async function appearance() {
  await panelWithFolder(null);
  await SpecialPowers.pushPrefEnv({
    set: [[SWITCHER_PREF, "strip"]],
    clear: [
      [DISPLAY_PREF],
      [IN_PANEL_PREF],
      [STRIP_NAMES_PREF],
      [STRIP_NAMES_AT_PREF],
      [WHEEL_PREF],
      // Moving the toolbar into the panel moves the Home button out of it.
      ["browser.engagement.home-button.has-removed"],
    ],
  });
  const ui = await openPane(
    "appearance",
    opened =>
      opened.page.document
        .querySelector('sval-choice[name="sval-strip-wheel"]')
        ?.checkVisibility(),
    "Appearance showing the strip's choices"
  );
  return ui;
}

add_task(async function each_choice_is_a_named_group_in_its_look() {
  const ui = await appearance();
  const doc = ui.page.document;
  for (const choice of CHOICES) {
    const group = doc.querySelector(`sval-choice[name="${choice.name}"]`);
    Assert.ok(group, `${choice.name} is a sval-choice`);
    await choiceDrawn(group);
    Assert.equal(group.look, choice.look, `in the ${choice.look} look`);
    Assert.deepEqual(
      group.options.map(option => option.value),
      choice.values,
      "offering its values in order"
    );
    const acc = await accessibleOf(fieldInner(group));
    Assert.equal(acc.role, Ci.nsIAccessibleRole.ROLE_RADIO_GROUP);
    Assert.equal(
      acc.name,
      ui.view.settingLabel(choice.setting).textContent.trim(),
      "named by its label"
    );
    // Every pref but the switcher's is at its default, the first value.
    const shown = choice.pref === SWITCHER_PREF ? "strip" : choice.values[0];
    Assert.equal(group.value, shown, "showing its pref");
  }
  for (const section of [
    "svalPanel",
    "svalSwitcherCard",
    "svalAddressBar",
    "svalAddressDisplay",
  ]) {
    Assert.equal(
      ui.view.section(section).querySelectorAll('input[type="radio"]').length,
      0,
      "no native radio is left in the card"
    );
  }
});

add_task(async function a_click_and_the_arrows_write_each_pref() {
  const ui = await appearance();
  const doc = ui.page.document;
  // The strip's choices go last, as the switcher hides them.
  for (const choice of [...CHOICES.slice(1), CHOICES[0]].filter(
    c => c.name !== "sval-switcher"
  )) {
    const group = doc.querySelector(`sval-choice[name="${choice.name}"]`);
    await choiceDrawn(group);
    group.scrollIntoView({ block: "center" });
    const [first, second] = choice.values;
    const expect = value => (choice.toPref ? choice.toPref(value) : value);
    await pickChoice(group, second);
    Assert.equal(prefOf(choice), expect(second), `${choice.name}: a click`);
    group.focus();
    EventUtils.synthesizeKey("KEY_ArrowLeft", {}, ui.page);
    Assert.equal(prefOf(choice), expect(first), "Left writes the one before");
    EventUtils.synthesizeKey("KEY_ArrowRight", {}, ui.page);
    Assert.equal(prefOf(choice), expect(second), "Right the one after");
  }
});

add_task(async function a_change_made_elsewhere_shows() {
  const ui = await appearance();
  const doc = ui.page.document;
  const display = doc.querySelector('sval-choice[name="sval-urlbar-display"]');
  Services.prefs.setStringPref(DISPLAY_PREF, "full");
  await TestUtils.waitForCondition(
    () => display.value === "full",
    "the address bar's choice follows its pref"
  );
  await choiceDrawn(display);
  Assert.ok(choiceRadio(choiceOption(display, "full")).checked);
  const toolbar = doc.querySelector('sval-choice[name="sval-toolbar"]');
  Services.prefs.setBoolPref(IN_PANEL_PREF, true);
  await TestUtils.waitForCondition(
    () => toolbar.value === "panel",
    "the toolbar's choice follows its pref"
  );
});
