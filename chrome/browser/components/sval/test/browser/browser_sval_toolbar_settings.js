/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * The two choices Firefox offered from its toolbar's menu, which Sval's
 * toolbar does not have: whether the Downloads list opens as a download
 * starts (Settings › Downloads) and whether the toolbar hides in full screen
 * (Settings › Appearance). Each switch shows its pref, writes it and
 * follows a change made elsewhere, and full screen follows its switch,
 * already set as the window enters it and flipped while it is in it.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { AUTOHIDE_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFullScreen.sys.mjs"
);

const SWITCHES = [
  {
    pane: "downloads",
    setting: "alwaysOpenPanel",
    pref: "browser.download.alwaysOpenPanel",
  },
  {
    pane: "appearance",
    setting: "svalFullscreenAutohide",
    pref: AUTOHIDE_PREF,
  },
];

add_task(async function each_switch_shows_and_writes_its_pref() {
  for (const { pane, setting, pref } of SWITCHES) {
    await SpecialPowers.pushPrefEnv({ clear: [[pref]] });
    atTaskEnd(() => SpecialPowers.popPrefEnv());
    const ui = await openPane(
      pane,
      opened => opened.view.setting(setting)?.checkVisibility(),
      `${setting} showing`
    );
    const control = ui.view.setting(setting);
    const start = Services.prefs.getBoolPref(pref);
    Assert.equal(control.checked, start, `${setting} shows its pref`);
    control.scrollIntoView({ block: "center" });
    control.click();
    await TestUtils.waitForCondition(
      () => Services.prefs.getBoolPref(pref) === !start,
      `a click on ${setting} writes its pref`
    );
    Services.prefs.setBoolPref(pref, start);
    await TestUtils.waitForCondition(
      () => control.checked === start,
      `${setting} follows a change made elsewhere`
    );
  }
});

/**
 * @param {boolean} on Whether the window ends in full screen.
 */
async function setFullScreen(on) {
  const toggled = BrowserTestUtils.waitForEvent(window, "fullscreen");
  window.fullScreen = on;
  await within(
    toggled,
    10_000,
    `the window ${on ? "enters" : "leaves"} full screen`
  );
  await TestUtils.waitForCondition(
    () => document.documentElement.hasAttribute("inFullscreen") === on,
    `the window laid out ${on ? "in" : "out of"} full screen`
  );
}

add_task(async function full_screen_follows_the_switch() {
  const tab = await openPage("https://example.com/");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  // Firefox keeps the toolbar while a field in it has the keyboard.
  tab.linkedBrowser.focus();
  await SpecialPowers.pushPrefEnv({ set: [[AUTOHIDE_PREF, false]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await setFullScreen(true);
  atTaskEnd(async () => {
    if (window.fullScreen) {
      await setFullScreen(false);
    }
  });
  Assert.ok(
    !FullScreen.navToolboxHidden,
    "off as the window enters full screen, the toolbar stays"
  );

  Services.prefs.setBoolPref(AUTOHIDE_PREF, true);
  await TestUtils.waitForCondition(
    () => FullScreen.navToolboxHidden,
    "turned on in full screen, the toolbar slides away"
  );
  Services.prefs.setBoolPref(AUTOHIDE_PREF, false);
  await TestUtils.waitForCondition(
    () => !FullScreen.navToolboxHidden,
    "turned off again, it comes back"
  );
});
