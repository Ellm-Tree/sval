/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Omarchy switches its theme by writing the new palette, then theme.name,
 * under ~/.local/state/omarchy/current. Sval's windows take the new colours
 * once theme.name is written, with nothing else changed on the desktop.
 */

const { SvalDesktopTheme } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs"
);

const rgb = hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);

add_task(async function a_theme_switch_reaches_the_windows() {
  // A run that skips the manifest's environment, as one by path on macOS
  // does, has the real home folder, whose desktop theme every later run
  // would then read. Such a run writes nothing.
  const home = Services.dirsvc.get("Home", Ci.nsIFile).path;
  if (home !== "/tmp/.sval_omarchy_home") {
    Assert.ok(false, `HOME is the manifest's folder, and is ${home}`);
    return;
  }
  const current = PathUtils.join(home, ".local", "state", "omarchy", "current");
  await IOUtils.writeUTF8(
    PathUtils.join(current, "theme", "colors.toml"),
    'mode = "dark"\nbackground = "#1a1b26"\nforeground = "#a9b1d6"\n'
  );
  await IOUtils.writeUTF8(
    PathUtils.join(current, "theme.name"),
    "tokyo-night\n"
  );
  await TestUtils.waitForCondition(
    () => SvalDesktopTheme.colors?.background.join() === rgb("#1a1b26").join(),
    "the windows take the theme Omarchy switched to"
  );
});
