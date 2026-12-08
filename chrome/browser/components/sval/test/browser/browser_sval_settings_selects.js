/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' selects that are one pref each show the pref when the pane
 * opens, and a pick in each writes it: the rows of pins, how long an
 * agent's alert waits, how long an unused agent Workspace is kept, and where
 * fingerprinting protection runs. None of their choices carries an icon,
 * and each still opens a list of its own in the page, as every select in
 * Settings does.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

/**
 * Each select, its pane, a value to pick, and what the pick writes.
 */
const SELECTS = [
  {
    id: "sval-pins-lines",
    pane: "appearance",
    pick: "2",
    pref: "browser.sval.pins.lines",
    read: () => String(Services.prefs.getIntPref("browser.sval.pins.lines")),
  },
  {
    id: "sval-agents-wait",
    pane: "agents",
    pick: "1800",
    pref: "browser.sval.agents.approvalWaitSeconds",
    read: () =>
      String(
        Services.prefs.getIntPref("browser.sval.agents.approvalWaitSeconds")
      ),
  },
  {
    id: "sval-agents-retention",
    pane: "agents",
    pick: "90",
    pref: "browser.sval.agents.workspaceRetentionDays",
    // Sval ships no value: 30 days until the user picks.
    read: () =>
      String(
        Services.prefs.getIntPref(
          "browser.sval.agents.workspaceRetentionDays",
          30
        )
      ),
  },
  {
    id: "sval-fp-windows",
    pane: "privacy",
    pick: "off",
    prefs: [
      "privacy.fingerprintingProtection",
      "privacy.fingerprintingProtection.pbmode",
    ],
    read: () => {
      if (Services.prefs.getBoolPref("privacy.fingerprintingProtection")) {
        return "all";
      }
      return Services.prefs.getBoolPref(
        "privacy.fingerprintingProtection.pbmode"
      )
        ? "private"
        : "off";
    },
  },
];

add_task(async function each_select_shows_and_writes_its_pref() {
  const prefs = [
    ...SELECTS.flatMap(({ pref, prefs: many }) => many ?? [pref]),
    // Firefox records that its tracking settings were touched, as a pick in
    // the fingerprinting select does.
    "privacy.trackingprotection.allow_list.hasUserInteractedWithETPSettings",
  ];
  // Every pref goes back to its value when the task ends.
  const type = name => Services.prefs.getPrefType(name);
  await SpecialPowers.pushPrefEnv({
    set: prefs
      .filter(name => type(name) !== Services.prefs.PREF_INVALID)
      .map(name => [
        name,
        type(name) === Services.prefs.PREF_BOOL
          ? Services.prefs.getBoolPref(name)
          : Services.prefs.getIntPref(name),
      ]),
    clear: prefs
      .filter(name => type(name) === Services.prefs.PREF_INVALID)
      .map(name => [name]),
  });
  const ui = await openSettings();
  for (const { id, pane, pick, read } of SELECTS) {
    await ui.view.show(pane);
    const select = ui.byId(id);
    Assert.equal(select.localName, "sval-select", `${id} is a sval-select`);
    ui.page.SvalSettingsUI._openAdvanced(select);
    await fieldDrawn(select);
    Assert.equal(select.value, read(), `${id} shows its setting`);
    Assert.ok(!select.hasIcons, `${id}'s choices carry no icons`);
    Assert.ok(select.ownList, "and it draws its own list");
    const button = fieldInner(select);
    Assert.equal(button.localName, "button", "from a button of its own");
    const labelOf = value =>
      select.choices.find(([choice]) => choice === value)[1];
    Assert.equal(
      button.querySelector(".label").textContent,
      labelOf(read()),
      "which shows the choice"
    );
    Assert.notEqual(pick, read(), `${id} starts somewhere else than ${pick}`);
    // Opens the list with a click and picks from it, as a person does.
    await pickOption(select, pick);
    Assert.equal(read(), pick, `a pick in ${id}'s list writes its setting`);
    Assert.equal(select.dataset.value, pick, "and the select shows it");
    Assert.equal(
      fieldInner(select).querySelector(".label").textContent,
      labelOf(pick),
      "by its label"
    );
    Assert.equal(select.listPopup, null, "with its list closed");
  }
});
