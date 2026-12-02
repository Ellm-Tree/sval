/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' switches that are one boolean pref each
 * (`SvalSettings._bindPrefSwitches`): each shows its pref, a press writes
 * it, a change made elsewhere shows, an inverted one is on while its pref is
 * off, and a locked pref's switch is disabled.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

/** Each switch, its pref, and whether it is on while the pref is off. */
const SWITCHES = [
  ["sval-home-favorites", "browser.sval.home.favorites"],
  ["sval-panel-reveal", "browser.sval.panel.revealAtEdge"],
  ["sval-release-candidates", "browser.sval.update.releaseCandidates"],
  ["sval-bookmarklets", "browser.sval.favorites.bookmarklets"],
  ["sval-page-rules", "browser.sval.adblock.pageRules"],
  ["sval-breach-warnings", "browser.sval.breachWarnings"],
  [
    "sval-private-notifications",
    "dom.webnotifications.privateBrowsing.enabled",
  ],
  ["sval-private-delete-downloads", "browser.download.deletePrivate"],
  ["sval-peek", "browser.sval.peek.enabled"],
  ["sval-peek-warn-reload", "browser.sval.peek.warnOnReload"],
  ["sval-quick-peek", "browser.sval.quickPeek.enabled"],
  ["sval-pins-quick-peek", "browser.sval.pins.quickPeekLinks"],
  ["sval-switch-to-new-tabs", "browser.tabs.loadInBackground", true],
  ["sval-ctrl-tab-recent", "browser.ctrlTab.sortByRecentlyUsed"],
  ["sval-hover-preview", "browser.tabs.hoverPreview.enabled"],
  ["sval-swipe-workspaces", "browser.sval.panel.swipeWorkspaces"],
  ["sval-webdriver-cookies", "browser.sval.webdriver.useWorkspaceCookies"],
];

/**
 * Shows the pane that holds `toggle`, with any Advanced around it open.
 *
 * @param {object} ui
 * @param {Element} toggle
 * @returns {Promise<boolean>} Whether the switch shows on this platform.
 */
async function reveal(ui, toggle) {
  const category = toggle.closest("[data-category]").dataset.category;
  const name = category.replace(/^pane/, "");
  await showPane(ui.page, name[0].toLowerCase() + name.slice(1));
  ui.settings._openAdvanced(toggle);
  await fieldDrawn(toggle);
  toggle.scrollIntoView({ block: "center" });
  return toggle.checkVisibility();
}

/** @param {string} pref */
const on = pref => Services.prefs.getBoolPref(pref);

add_task(async function a_press_writes_the_pref_and_a_change_shows() {
  // A private window's Downloads panel asks about deleting its files until
  // this records an answer from either place.
  await SpecialPowers.pushPrefEnv({
    set: [["browser.download.deletePrivate.chosen", false]],
  });
  const ui = await openSettings();
  for (const [id, pref, inverted = false] of SWITCHES) {
    const toggle = ui.byId(id);
    Assert.equal(toggle.localName, "sval-switch", `${id} is a switch`);
    if (!(await reveal(ui, toggle))) {
      info(`${id} is not offered on this platform`);
      continue;
    }
    await SpecialPowers.pushPrefEnv({ set: [[pref, on(pref)]] });
    Assert.equal(toggle.checked, on(pref) !== inverted, `${id} shows ${pref}`);

    const before = on(pref);
    EventUtils.synthesizeMouseAtCenter(fieldInner(toggle), {}, ui.page);
    Assert.equal(on(pref), !before, `pressing ${id} writes ${pref}`);
    Assert.equal(toggle.checked, on(pref) !== inverted, "and it shows");
    if (id === "sval-private-delete-downloads") {
      Assert.ok(
        on("browser.download.deletePrivate.chosen"),
        "the press is an answer the Downloads panel no longer asks for"
      );
    }

    Services.prefs.setBoolPref(pref, before);
    await TestUtils.waitForCondition(
      () => toggle.checked === (before !== inverted),
      `${id} follows ${pref} changed elsewhere`
    );
    await fieldDrawn(toggle);
    Assert.equal(
      fieldInner(toggle).checked,
      toggle.checked,
      "and draws the change"
    );
    await SpecialPowers.popPrefEnv();
  }
});

add_task(async function a_locked_pref_disables_its_switch() {
  const [id, pref] = SWITCHES.find(([each]) => each === "sval-breach-warnings");
  const value = on(pref);
  Services.prefs.lockPref(pref);
  registerCleanupFunction(() => Services.prefs.unlockPref(pref));
  const ui = await openSettings();
  const toggle = ui.byId(id);
  await reveal(ui, toggle);
  Assert.ok(
    fieldInner(toggle).disabled,
    "the locked pref's switch is disabled"
  );
  AccessibilityUtils.setEnv({ mustBeEnabled: false, focusableRule: false });
  EventUtils.synthesizeMouseAtCenter(fieldInner(toggle), {}, ui.page);
  AccessibilityUtils.resetEnv();
  Assert.equal(on(pref), value, "and a press writes nothing");
  Services.prefs.unlockPref(pref);
});
