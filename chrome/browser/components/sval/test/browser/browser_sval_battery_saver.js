/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Battery Saver (`SvalBatterySaver`): when its mode and the power source turn
 * it on, what it changes while on, Turn Off for Now and Turn On for Now, the
 * header's button and the Tools menu's item.
 *
 * A stand-in takes the battery's place, so the computer's own power source
 * never reaches a task. The manifest sets the mode to "never" for every
 * other file; each task here sets the mode it is about.
 */

const {
  SvalBatterySaver,
  BUTTON_ID,
  PANEL_ID,
  SAVER_PREFS,
  MODE_PREF,
  BATTERY_SAVER_UNLOAD_MS,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalBatterySaver.sys.mjs"
);
const { BATTERY_SAVER_MENU_ITEM_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenuBar.sys.mjs"
);
const { hiddenWorkspaceUnloadMs, HIDDEN_WORKSPACE_UNLOAD_MS } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTabs.sys.mjs"
  );

const defaults = Services.prefs.getDefaultBranch("");
/** Each pref's default while Battery Saver is off, read before any task. */
const ORIGINALS = Object.fromEntries(
  Object.keys(SAVER_PREFS).map(name => [name, defaults.getIntPref(name)])
);

/**
 * A battery that reports `charging` and fires `chargingchange` as a
 * `BatteryManager` does, put in the battery's place until the task ends.
 *
 * @param {boolean} charging
 * @returns {object} `{ plug(charging) }`, which changes the power source.
 */
function standInBattery(charging) {
  const stand = new EventTarget();
  stand.charging = charging;
  const restore = SvalBatterySaver.useBatteryForTests(stand);
  atTaskEnd(restore);
  return {
    plug(value) {
      stand.charging = value;
      stand.dispatchEvent(new Event("chargingchange"));
    },
  };
}

/** @param {string} mode */
async function useMode(mode) {
  await SpecialPowers.pushPrefEnv({ set: [[MODE_PREF, mode]] });
}

/**
 * Asserts each pref holds Battery Saver's value on the default branch while
 * `on`, and its own default otherwise, with no user value written.
 *
 * @param {boolean} on
 */
function assertPrefs(on) {
  for (const [name, value] of Object.entries(SAVER_PREFS)) {
    Assert.equal(
      defaults.getIntPref(name),
      on ? value : ORIGINALS[name],
      `${name}'s default while Battery Saver is ${on ? "on" : "off"}`
    );
    Assert.ok(
      !Services.prefs.prefHasUserValue(name),
      `${name} has no user value`
    );
  }
}

add_task(async function the_mode_and_the_power_source_turn_it_on() {
  const battery = standInBattery(true);
  const cases = [
    ["always", true, true],
    ["always", false, true],
    ["unplugged", true, false],
    ["unplugged", false, true],
    ["never", true, false],
    ["never", false, false],
  ];
  for (const [mode, charging, on] of cases) {
    await useMode(mode);
    battery.plug(charging);
    Assert.equal(
      SvalBatterySaver.active,
      on,
      `mode ${mode}, ${charging ? "plugged in" : "on battery"}`
    );
    assertPrefs(on);
    Assert.equal(
      hiddenWorkspaceUnloadMs(),
      on ? BATTERY_SAVER_UNLOAD_MS : HIDDEN_WORKSPACE_UNLOAD_MS,
      "a hidden Workspace's sleep delay"
    );
    await SpecialPowers.popPrefEnv();
  }
});

add_task(async function a_value_the_user_set_wins() {
  standInBattery(true);
  const name = "gfx.display.max-frame-rate";
  await SpecialPowers.pushPrefEnv({ set: [[name, 30]] });
  await useMode("always");
  Assert.ok(SvalBatterySaver.active, "Battery Saver is on");
  Assert.equal(Services.prefs.getIntPref(name), 30, "the user's value holds");
  Assert.equal(defaults.getIntPref(name), SAVER_PREFS[name], "under it");
  await SpecialPowers.popPrefEnv();
  Assert.equal(defaults.getIntPref(name), ORIGINALS[name], "default put back");
  await SpecialPowers.popPrefEnv();
});

add_task(async function an_override_lasts_until_the_power_source_changes() {
  const battery = standInBattery(false);
  await useMode("unplugged");
  Assert.ok(SvalBatterySaver.active, "on battery, Battery Saver is on");

  SvalBatterySaver.toggleForNow();
  Assert.ok(!SvalBatterySaver.active, "Turn Off for Now turns it off");
  assertPrefs(false);
  battery.plug(false);
  Assert.ok(!SvalBatterySaver.active, "a report of no change keeps it off");

  battery.plug(true);
  Assert.ok(!SvalBatterySaver.active, "plugged in, the mode keeps it off");
  SvalBatterySaver.toggleForNow();
  Assert.ok(SvalBatterySaver.active, "Turn On for Now turns it on");
  assertPrefs(true);

  battery.plug(false);
  Assert.ok(SvalBatterySaver.active, "unplugged, the mode keeps it on");
  battery.plug(true);
  Assert.ok(!SvalBatterySaver.active, "plugged in again, the mode rules");
  assertPrefs(false);
});

add_task(async function a_choice_in_settings_ends_an_override() {
  standInBattery(false);
  await useMode("unplugged");
  SvalBatterySaver.toggleForNow();
  Assert.ok(!SvalBatterySaver.active, "Turn Off for Now turns it off");

  await useMode("always");
  Assert.ok(SvalBatterySaver.active, "choosing Always turns it on");
  assertPrefs(true);
});

add_task(async function the_button_shows_while_on_and_turns_it_off() {
  const battery = standInBattery(true);
  await useMode("unplugged");
  const button = document.getElementById(BUTTON_ID);
  Assert.ok(button.hidden, "plugged in, no button");

  battery.plug(false);
  Assert.ok(!button.hidden, "on battery, the button shows");
  const follows = (a, b) =>
    !!(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING);
  Assert.ok(
    follows(document.getElementById("split-view-button"), button) &&
      follows(button, document.getElementById("unified-extensions-button")),
    "after the split button, before the extensions"
  );

  const panel = () => document.getElementById(PANEL_ID);
  const shown = BrowserTestUtils.waitForEvent(
    document.getElementById("mainPopupSet"),
    "popupshown",
    false,
    event => event.target.id === PANEL_ID
  );
  button.click();
  await within(shown, 10_000, "the Battery Saver popover opening");
  const off = panel().querySelector('[data-action="off"]');
  const hidden = BrowserTestUtils.waitForPopupEvent(panel(), "hidden");
  off.click();
  await within(hidden, 10_000, "the popover closing");
  Assert.ok(!SvalBatterySaver.active, "Turn Off for Now turned it off");
  Assert.ok(button.hidden, "and the button went");
});

add_task(async function the_button_opens_its_popover_from_more_tools() {
  const battery = standInBattery(true);
  await useMode("unplugged");
  battery.plug(false);
  const { IN_PANEL_PREF, SvalToolbar } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
  );
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await SpecialPowers.pushPrefEnv({ set: [[IN_PANEL_PREF, true]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await TestUtils.waitForCondition(
    () =>
      document
        .getElementById("sval-panel-container")
        .contains(document.getElementById(BUTTON_ID)),
    "the button in the panel"
  );
  // The column keeps no button that may leave, so Battery Saver's is in
  // the More tools menu.
  SvalPanel._setPanelWidth(48);
  atTaskEnd(() => SvalPanel._setPanelWidth(null));
  const button = document.getElementById(BUTTON_ID);
  await TestUtils.waitForCondition(
    () => SvalToolbar.hasLeft(window, BUTTON_ID),
    "the button in More tools"
  );

  const more = document.getElementById("sval-overflow-button");
  // The column draws » in a task of its own (`SvalToolbar`'s `fit`).
  await TestUtils.waitForCondition(
    () =>
      document.getElementById("sval-toolbar").hasAttribute("sval-column") &&
      more.checkVisibility(),
    "» showing in the column"
  );
  const list = document.getElementById("widget-overflow");
  const listShown = BrowserTestUtils.waitForPopupEvent(list, "shown");
  await clickOn(more, "the more");
  await within(listShown, 10_000, "More tools opening");
  const shown = BrowserTestUtils.waitForEvent(
    document.getElementById("mainPopupSet"),
    "popupshown",
    false,
    event => event.target.id === PANEL_ID
  );
  await clickOn(button, "the button");
  await within(shown, 10_000, "the Battery Saver popover opening");
  const panel = document.getElementById(PANEL_ID);
  // More tools closes as its item is chosen, so the popover grows from ».
  Assert.equal(panel.anchorNode, more, "it opens from »");
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(hidden, 10_000, "the popover closing");
});

add_task(async function the_popover_links_to_the_setting() {
  const battery = standInBattery(false);
  await useMode("unplugged");
  battery.plug(false);
  const shown = BrowserTestUtils.waitForEvent(
    document.getElementById("mainPopupSet"),
    "popupshown",
    false,
    event => event.target.id === PANEL_ID
  );
  document.getElementById(BUTTON_ID).click();
  await within(shown, 10_000, "the Battery Saver popover opening");
  document
    .getElementById(PANEL_ID)
    .querySelector('[data-action="settings"]')
    .click();
  const tab = expectOpened(
    await TestUtils.waitForCondition(
      () =>
        [...gBrowser.tabs].find(t =>
          SvalSettingsTestUtils.isSettingsURL(t.linkedBrowser.currentURI?.spec)
        ),
      "Settings opens"
    )
  );
  const view = await SvalSettingsTestUtils.ready(tab);
  await TestUtils.waitForCondition(() => {
    const section = view.section("svalBatterySaver");
    return section?.checkVisibility() && view.paneOf(section) === "general";
  }, "General shows Battery Saver");
  const choice = view.setting("svalBatterySaverMode");
  await TestUtils.waitForCondition(
    () => choice?.value === "unplugged",
    "the choice reads the mode"
  );
  await TestUtils.waitForCondition(
    () => choice.matches(":focus-within"),
    "the caret is on the choice"
  );
  await choiceDrawn(choice);
  Assert.equal(
    choice.getRootNode().activeElement,
    choiceOption(choice, "unplugged"),
    "on the chosen option"
  );
  const acc = await accessibleOf(fieldInner(choice));
  Assert.equal(acc.name, "Turn on Battery Saver", "the group is named");
  EventUtils.synthesizeKey("KEY_ArrowDown", {}, view.window);
  Assert.equal(
    Services.prefs.getStringPref(MODE_PREF),
    "always",
    "an arrow key moves the mode"
  );
});

/**
 * Runs a menu item's command as choosing it does, without opening the menu
 * bar, which macOS draws natively.
 *
 * @param {Element} item
 */
function choose(item) {
  item.doCommand();
}

add_task(async function the_tools_menu_item_follows_and_flips_it() {
  const battery = standInBattery(true);
  await useMode("unplugged");
  const popup = document.getElementById("menu_ToolsPopup");
  // The item takes Battery Saver's state as the menu opens, which macOS
  // reads as it draws the menu natively.
  const opened = () => popup.dispatchEvent(new Event("popupshowing"));
  const item = document.getElementById(BATTERY_SAVER_MENU_ITEM_ID);
  Assert.equal(item.parentNode, popup, "the item is in the Tools menu");
  Assert.equal(item.getAttribute("type"), "checkbox", "as a checkbox");
  opened();
  Assert.equal(item.getAttribute("checked"), "false", "unchecked while off");

  choose(item);
  Assert.ok(SvalBatterySaver.active, "choosing it turns it on for now");
  opened();
  Assert.equal(item.getAttribute("checked"), "true", "checked while on");
  Assert.ok(!document.getElementById(BUTTON_ID).hidden, "the button shows");

  choose(item);
  Assert.ok(!SvalBatterySaver.active, "choosing it again turns it off");
  opened();
  Assert.equal(item.getAttribute("checked"), "false", "unchecked again");

  battery.plug(false);
  opened();
  Assert.equal(item.getAttribute("checked"), "true", "on battery, checked");
});
