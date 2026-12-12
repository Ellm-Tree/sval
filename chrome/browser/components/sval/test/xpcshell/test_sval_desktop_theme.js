/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

const { tempPath } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { TestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/TestUtils.sys.mjs"
);
const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const {
  DESKTOP_THEME_PREF,
  DESKTOP_THEME_TOPIC,
  SvalDesktopTheme,
  parseColors,
  windowColor,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs"
);

/** Tokyo Night's palette as Omarchy writes it, cut to what Sval reads. */
const TOKYO_NIGHT = `mode = "dark"

accent = "#7aa2f7"
selection = "#292e42"

background = "#1a1b26"
foreground = "#a9b1d6"
`;

const rgb = hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);

/**
 * Omarchy's palette is read for its mode and the colours Sval draws with,
 * and a palette with no background gives no theme.
 */
add_task(function a_palette_gives_its_mode_and_colours() {
  Assert.deepEqual(parseColors(TOKYO_NIGHT), {
    mode: "dark",
    background: rgb("#1a1b26"),
    foreground: rgb("#a9b1d6"),
    accent: rgb("#7aa2f7"),
  });
  Assert.deepEqual(
    parseColors('background = "#FFFCF0" # Flexoki\naccent = "blue"'),
    { mode: null, background: rgb("#fffcf0"), foreground: null, accent: null },
    "a value that is no hex colour is left out"
  );
  Assert.equal(parseColors('foreground = "#ffffff"'), null, "no background");
});

/**
 * A Workspace's window runs from the theme's background to its own colour,
 * at the angle kept for it on this device. A window with no colour is the
 * background alone. A colour with an end of its own, and one the user keeps
 * alone, stay as they are, and with no theme every colour does.
 */
add_task(function a_window_starts_from_the_theme() {
  const theme = parseColors(TOKYO_NIGHT);
  const night = theme.background;
  const custom = { h: 150, c: 0.1, l: 0.3, mode: "dark" };
  const ended = { ...custom, to: { h: 200, c: 0.1, l: 0.3 } };
  Assert.deepEqual(windowColor("blue", null, theme), {
    rgb: night,
    to: "blue",
  });
  Assert.deepEqual(windowColor(custom, { a: 90 }, theme), {
    rgb: night,
    to: custom,
    a: 90,
  });
  Assert.deepEqual(windowColor(null, null, theme), { rgb: night });
  Assert.equal(
    windowColor(null, { own: true }, theme),
    null,
    "set apart from the theme with no colour, Sval's own window"
  );
  Assert.equal(windowColor(ended, null, theme), ended, "its own gradient");
  Assert.equal(windowColor("blue", { own: true }, theme), "blue", "kept alone");
  Assert.equal(windowColor("blue", null, null), "blue", "no theme");
});

/**
 * The palette is read from Omarchy's file, and each change to what Sval
 * draws from it, the switch in Settings included, is told to the windows.
 */
add_task(async function a_change_is_told_to_the_windows() {
  const path = tempPath("sval-desktop-theme", ".toml");
  const told = () =>
    within(
      TestUtils.topicObserved(DESKTOP_THEME_TOPIC),
      5000,
      "the windows told"
    );
  SvalDesktopTheme.start();
  await SvalDesktopTheme.readForTests;
  Assert.equal(SvalDesktopTheme.colors, null, "no file, no theme");
  Assert.ok(!SvalDesktopTheme.available, "and no switch to show");

  await IOUtils.writeUTF8(path, TOKYO_NIGHT);
  let change = told();
  await SvalDesktopTheme.setFileForTests(path);
  await change;
  Assert.deepEqual(SvalDesktopTheme.colors.background, rgb("#1a1b26"));

  change = told();
  Services.prefs.setBoolPref(DESKTOP_THEME_PREF, false);
  await change;
  Assert.equal(SvalDesktopTheme.colors, null, "the switch turned off");
  Assert.ok(SvalDesktopTheme.available, "still shown, to turn back on");
  Services.prefs.clearUserPref(DESKTOP_THEME_PREF);
  await SvalDesktopTheme.readForTests;

  await IOUtils.writeUTF8(path, TOKYO_NIGHT.replace("#1a1b26", "#24283b"));
  change = told();
  Services.obs.notifyObservers(null, "sval-desktop-colors-changed");
  await change;
  Assert.deepEqual(
    SvalDesktopTheme.colors.background,
    rgb("#24283b"),
    "read again when Omarchy switches its theme"
  );
  await SvalDesktopTheme.setFileForTests(null);
});
