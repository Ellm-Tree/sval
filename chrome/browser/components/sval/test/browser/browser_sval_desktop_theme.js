/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * The desktop's theme (`SvalDesktopTheme`): on Omarchy, a Workspace's window
 * runs from the theme's background to the Workspace's own colour, a window
 * with no colour is the background alone with the theme's accent, and Settings' switch puts the
 * Workspace's own colour back, in an open window as well as a new one.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  DESKTOP_THEME_PREF:
    "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
  DESKTOP_THEME_TOPIC:
    "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
  SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  SvalDesktopTheme:
    "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
});

/** Tokyo Night's background, as Omarchy writes it. */
const NIGHT = "#1a1b26";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
  const path = tempPath("sval-desktop-theme", ".toml");
  await IOUtils.writeUTF8(
    path,
    `mode = "dark"\naccent = "#7aa2f7"\nbackground = "${NIGHT}"\nforeground = "#a9b1d6"\n`
  );
  await SvalDesktopTheme.setFileForTests(path);
  registerCleanupFunction(() =>
    within(SvalDesktopTheme.setFileForTests(null), 5000, "the theme cleared")
  );
});

/**
 * @param {string|null} color
 * @returns {Promise<object>} The panel on a fresh Workspace of `color`.
 */
function workspaceOf(color) {
  return withFreshPanel({
    before: ({ engine, ids }) =>
      engine.mutate({
        kind: "setAppearance",
        id: ids.workspace,
        color,
        emoji: null,
        transparency: 0,
        now: Date.now(),
      }),
  });
}

/** @returns {string[]} The window's colours from its start to its end. */
function stops() {
  return SvalPanel.windowLook.stops.map(rgb => SvalColor.css(rgb));
}

/** @returns {"dark"|"light"} The appearance the window is drawn in. */
function scheme() {
  return window.matchMedia("(prefers-color-scheme: dark)").matches
    ? "dark"
    : "light";
}

/** @returns {string} The theme's background as the window paints it. */
function night() {
  return SvalColor.css(SvalDesktopTheme.colors.background);
}

/**
 * A Workspace's window starts from the theme's background and runs to the
 * Workspace's own colour, and one with no colour is the background alone.
 */
add_task(async function a_window_runs_from_the_theme_to_its_colour() {
  await workspaceOf("blue");
  const root = document.documentElement;
  Assert.ok(root.hasAttribute("data-sval-fade"), "the window is a gradient");
  Assert.equal(stops()[0], night(), "from the theme's background");
  const [, end] = SvalColor.windowTints(
    { rgb: SvalDesktopTheme.colors.background, to: "blue" },
    scheme(),
    false
  );
  Assert.equal(
    stops().at(-1),
    SvalColor.css(end),
    "to the Workspace's colour, on the background's ink side"
  );

  await workspaceOf(null);
  Assert.ok(!root.hasAttribute("data-sval-fade"), "one colour");
  Assert.deepEqual(stops(), [night()], "the theme's background alone");
  const paints = name => {
    const { r, g, b } = InspectorUtils.colorToRGBA(
      getComputedStyle(root).getPropertyValue(name).trim()
    );
    return SvalColor.css([r / 255, g / 255, b / 255]);
  };
  Assert.equal(
    paints("--sval-accent"),
    SvalColor.css(SvalDesktopTheme.colors.accent),
    "with the theme's accent"
  );
});

/**
 * Settings' switch, turned off in an open window, puts the Workspace's own
 * colour back, and turned on again brings the theme back.
 */
add_task(async function the_switch_puts_the_workspace_colour_back() {
  await workspaceOf("blue");
  const root = document.documentElement;
  Assert.ok(root.hasAttribute("data-sval-fade"), "from the theme at first");

  let told = TestUtils.topicObserved(DESKTOP_THEME_TOPIC);
  await SpecialPowers.pushPrefEnv({ set: [[DESKTOP_THEME_PREF, false]] });
  await within(told, 5000, "the switch turned off");
  await TestUtils.waitForCondition(
    () => !root.hasAttribute("data-sval-fade"),
    "the window drops the theme"
  );
  Assert.deepEqual(
    stops(),
    [SvalColor.css(SvalColor.windowTint("blue", scheme(), false))],
    "the Workspace's own colour"
  );

  told = TestUtils.topicObserved(DESKTOP_THEME_TOPIC);
  await SpecialPowers.popPrefEnv();
  await within(told, 5000, "the switch turned on");
  await TestUtils.waitForCondition(
    () => root.hasAttribute("data-sval-fade"),
    "the window takes the theme again"
  );
  Assert.equal(stops()[0], night(), "from the theme's background");
});

/**
 * Opens the Edit dialog for Workspace `id`, as Edit… does.
 *
 * @param {string} id
 * @returns {Promise<{doc: Document, closed: Promise}>}
 */
async function openEdit(id) {
  const closed = SvalPanel.edit({ id });
  const doc = await dialogDocument(".sval-nw-swatch");
  return { doc, closed };
}

/**
 * Edit Workspace's switch keeps a Workspace's window in its own colour on
 * this device, shown on the window while the dialog is open, and turned on
 * again starts it from the theme. The Workspace's synced colour stays.
 */
add_task(async function the_edit_dialog_keeps_a_workspace_colour_alone() {
  const { engine, ids } = await workspaceOf("blue");
  const root = document.documentElement;
  let { doc, closed } = await openEdit(ids.workspace);
  let toggle = doc.querySelector(".sval-cp-desktop");
  Assert.ok(toggle?.checked, "the window starts from the theme");

  toggle.click();
  Assert.ok(!toggle.checked, "the switch turned off");
  await TestUtils.waitForCondition(
    () => !root.hasAttribute("data-sval-fade"),
    "the window shows the colour alone while the dialog is open"
  );
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.deepEqual(
    SvalPanel.settings.desktopStart(ids.workspace),
    { own: true },
    "kept on this device"
  );
  Assert.ok(!root.hasAttribute("data-sval-fade"), "the colour alone");
  Assert.equal(
    (await engine.tree()).nodes[ids.workspace].appearance.color,
    "blue",
    "the synced colour stays"
  );

  ({ doc, closed } = await openEdit(ids.workspace));
  toggle = doc.querySelector(".sval-cp-desktop");
  Assert.ok(!toggle.checked, "the dialog shows the colour alone");
  toggle.click();
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.equal(
    SvalPanel.settings.desktopStart(ids.workspace),
    null,
    "from the theme, the default"
  );
  await TestUtils.waitForCondition(
    () => root.hasAttribute("data-sval-fade"),
    "the window starts from the theme again"
  );
});

/** With Settings' switch off, the Edit dialog offers no start. */
add_task(async function no_start_is_offered_with_the_theme_off() {
  const { ids } = await workspaceOf("blue");
  const told = TestUtils.topicObserved(DESKTOP_THEME_TOPIC);
  await SpecialPowers.pushPrefEnv({ set: [[DESKTOP_THEME_PREF, false]] });
  await within(told, 5000, "the switch turned off");
  const { doc, closed } = await openEdit(ids.workspace);
  Assert.equal(doc.querySelector(".sval-cp-desktop"), null, "no switch");
  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
  await SpecialPowers.popPrefEnv();
  await SvalDesktopTheme.readForTests;
});

/**
 * A Workspace with a gradient of its own keeps it, and the dialog shows its
 * window apart from the theme; turned on, the window starts from the theme
 * and runs to the gradient's first colour. Sval Default set apart from the
 * theme is Sval's own window.
 */
add_task(
  async function a_workspace_gradient_is_kept_until_started_from_the_theme() {
    const own = {
      h: 150,
      c: 0.1,
      l: 0.3,
      mode: "dark",
      to: { h: 200, c: 0.1, l: 0.3 },
    };
    const { ids } = await workspaceOf(own);
    Assert.ok(
      !stops().includes(night()),
      "the Workspace's own gradient, apart from the theme"
    );
    const { doc, closed } = await openEdit(ids.workspace);
    const toggle = doc.querySelector(".sval-cp-desktop");
    Assert.ok(!toggle.checked, "the dialog shows it apart from the theme");
    toggle.click();
    Assert.ok(toggle.checked, "the switch turned on");
    await TestUtils.waitForCondition(
      () => stops()[0] === night(),
      "the window starts from the theme while the dialog is open"
    );
    doc.querySelector(".sval-nw-create").click();
    await within(closed, 10_000, "the dialog closing");
    Assert.equal(stops()[0], night(), "and once saved");

    const none = await workspaceOf(null);
    SvalPanel.settings.setDesktopStart(none.ids.workspace, { own: true });
    await SvalPanel.render();
    Assert.equal(
      SvalPanel.windowLook,
      null,
      "Sval Default apart from the theme is Sval's own window"
    );
  }
);

/**
 * Settings › Appearance shows the switch where the desktop has a theme, and
 * the switch writes its pref.
 */
add_task(async function settings_shows_the_switch() {
  await SpecialPowers.pushPrefEnv({ clear: [[DESKTOP_THEME_PREF]] });
  atTaskEnd(async () => {
    await SpecialPowers.popPrefEnv();
    await SvalDesktopTheme.readForTests;
  });
  const ui = await openPane(
    "appearance",
    opened => opened.view.setting("svalDesktopTheme")?.checkVisibility(),
    "the switch showing"
  );
  const control = ui.view.setting("svalDesktopTheme");
  Assert.ok(control.checked, "on by default");
  control.scrollIntoView({ block: "center" });
  control.click();
  await TestUtils.waitForCondition(
    () => !Services.prefs.getBoolPref(DESKTOP_THEME_PREF),
    "a click turns the theme's colours off"
  );
});
