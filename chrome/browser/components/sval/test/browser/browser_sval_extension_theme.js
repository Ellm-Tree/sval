/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */
/* globals browser */

/**
 * An extension's colours (`SvalExtensionTheme`, `SvalExtensionGroupColors`):
 * a theme set through `theme.update`, or a theme add-on's, colours Sval's
 * own roles over the Workspace's look, each text colour only where it
 * reads. A partial theme leaves the Workspace's look on the rest, and the
 * Workspace's look comes back when the theme goes. Private and agents'
 * windows ignore it. The Edit dialog says when an extension's colours show
 * in place of a Workspace's or a group's, and a group's colour from
 * `tabGroups.update` is drawn over the group's own and goes with its
 * extension.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  ExtensionTestCommon: "resource://testing-common/ExtensionTestCommon.sys.mjs",
  GROUP_COLORS_PREF:
    "moz-src:///browser/components/sval/SvalExtensionGroupColors.sys.mjs",
  SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
});

// Firefox keeps an internal address for each extension it has loaded
// (`UUIDMap` in Extension.sys.mjs), and which theme was last on.
keepPrefs("extensions.webextensions.uuids", "extensions.activeThemeID");

const OVERRIDE = "layout.css.prefers-color-scheme.content-override";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

/**
 * @param {string} css
 * @returns {number[]} `css` as gamma sRGB.
 */
function rgbOf(css) {
  const { r, g, b } = InspectorUtils.colorToRGBA(css);
  return [r / 255, g / 255, b / 255];
}

/**
 * The WCAG 2 ratio of `ink` on `surface`, both as a document paints them.
 *
 * @param {string} ink
 * @param {string} surface
 * @returns {number}
 */
function ratio(ink, surface) {
  return SvalColor.contrast(rgbOf(ink), rgbOf(surface)).w;
}

/**
 * @param {string} name A custom property.
 * @param {Element} [el]
 * @returns {string} Its value on `el`, the root when absent.
 */
function property(name, el = document.documentElement) {
  return getComputedStyle(el).getPropertyValue(name).trim();
}

/**
 * @param {string} a
 * @param {string} b
 * @returns {boolean} Whether two CSS colours paint the same.
 */
function sameColor(a, b) {
  return SvalColor.css(rgbOf(a)) === SvalColor.css(rgbOf(b));
}

/** @returns {Promise<object>} The panel on a green Workspace, opaque. */
function greenWorkspace() {
  return withFreshPanel({
    before: ({ engine, ids }) =>
      engine.mutate({
        kind: "setAppearance",
        id: ids.workspace,
        color: "green",
        emoji: null,
        transparency: 0,
        now: Date.now(),
      }),
  });
}

/**
 * Loads an extension that sets the theme of every window as Adaptive Tab
 * Bar Color and Firefox Color do, through `theme.update`, and is removed
 * when the task ends.
 *
 * @returns {Promise<{update: Function, reset: Function, unload: Function}>}
 */
async function themer() {
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      browser_specific_settings: { gecko: { id: "tinter@sval.invalid" } },
      name: "Tab Tinter",
      permissions: ["theme"],
    },
    background() {
      browser.test.onMessage.addListener(async (message, details) => {
        if (message === "update") {
          await browser.theme.update(details);
        } else {
          await browser.theme.reset();
        }
        browser.test.sendMessage("done");
      });
    },
  });
  await extension.startup();
  let loaded = true;
  const unload = async () => {
    if (loaded) {
      loaded = false;
      await extension.unload();
    }
  };
  atTaskEnd(unload);
  const ask = async (message, details) => {
    extension.sendMessage(message, details);
    await within(extension.awaitMessage("done"), 10_000, `the ${message}`);
  };
  return {
    update: details => ask("update", details),
    reset: () => ask("reset"),
    unload,
  };
}

/**
 * Waits until the window wears an extension's colours, or none.
 *
 * @param {boolean} on
 * @param {Window} [win]
 */
async function extensionColours(on, win = window) {
  await TestUtils.waitForCondition(
    () => !!win.SvalPanel.extensionTheme() === on,
    on ? "the window takes the extension's colours" : "and drops them"
  );
}

/**
 * A site colour Adaptive Tab Bar Color would set: the frame, the toolbar
 * and the popups in it, black or white text and a white or black field,
 * with sidebar keys Sval ignores.
 *
 * @param {string} site
 * @param {boolean} light
 * @returns {object} `theme.update`'s details.
 */
function siteTheme(site, light) {
  const ink = light ? "#000000" : "#ffffff";
  return {
    colors: {
      frame: site,
      toolbar: site,
      tab_background_text: ink,
      toolbar_text: ink,
      toolbar_field: light ? "#ffffff" : "#000000",
      toolbar_field_text: ink,
      popup: site,
      popup_text: ink,
      sidebar: "#ff00ff",
      sidebar_text: ink,
      ntp_background: "#ff00ff",
    },
    properties: { color_scheme: "system" },
  };
}

/**
 * Checks each surface the theme maps to takes the theme's colour and that
 * its text reads on it.
 *
 * @param {object} colors The theme's colours.
 */
function checkThemedWindow(colors) {
  const root = document.documentElement;
  Assert.ok(
    sameColor(property("--sval-tint"), colors.frame),
    "the window is the theme's frame, exactly"
  );
  const header = document.getElementById("sval-toolbar-host");
  Assert.greaterOrEqual(
    ratio(getComputedStyle(header).color, colors.frame),
    4.5,
    "the header's text reads on it"
  );
  const pill = document.getElementById("sval-header-pill");
  Assert.ok(
    sameColor(getComputedStyle(pill).backgroundColor, colors.toolbar_field),
    "the address bar is the theme's field"
  );
  Assert.greaterOrEqual(
    ratio(property("--toolbar-field-text-color"), colors.toolbar_field),
    4.5,
    "and its text reads on it"
  );
  Assert.ok(
    sameColor(property("--panel-background-color"), colors.popup),
    "popups are the theme's popup colour"
  );
  Assert.greaterOrEqual(
    ratio(property("--panel-text-color"), colors.popup),
    4.5,
    "and their text reads on it"
  );
  Assert.ok(
    !sameColor(property("--sidebar-background-color"), colors.sidebar),
    "the sidebar colour is left out"
  );
  Assert.ok(root.hasAttribute("data-sval-tint"), "the window is drawn tinted");
}

add_task(async function a_light_site_colour_colours_the_window() {
  await greenWorkspace();
  const theme = await themer();
  const details = siteTheme("#f4e9d8", true);
  await theme.update(details);
  await extensionColours(true);
  Assert.deepEqual(
    SvalPanel.windowColor,
    { rgb: rgbOf("#f4e9d8") },
    "the window's colour is the frame's"
  );
  checkThemedWindow(details.colors);
});

add_task(async function a_dark_site_colour_colours_the_window() {
  await greenWorkspace();
  const theme = await themer();
  const details = siteTheme("#1b1f3a", false);
  await theme.update(details);
  await extensionColours(true);
  checkThemedWindow(details.colors);
});

add_task(async function text_that_would_not_read_is_solved() {
  await greenWorkspace();
  const theme = await themer();
  const frame = "#1b1f3a";
  const unreadable = "#202444";
  await theme.update({
    colors: { frame, tab_background_text: unreadable, icons: unreadable },
  });
  await extensionColours(true);
  const ink = property("--sval-tint-strong");
  Assert.ok(!sameColor(ink, unreadable), "the extension's ink is left out");
  Assert.greaterOrEqual(ratio(ink, frame), 4.5, "for one that reads");
  Assert.equal(
    property("--sval-control-fill"),
    "",
    "and the icons wear the text's ink"
  );
});

add_task(async function a_readable_icon_colour_is_used() {
  await greenWorkspace();
  const theme = await themer();
  await theme.update({
    colors: {
      frame: "#ffffff",
      tab_background_text: "#000000",
      icons: "#b00020",
    },
  });
  await extensionColours(true);
  Assert.ok(
    sameColor(property("--sval-control-fill"), "#b00020"),
    "the icons wear the extension's colour"
  );
});

add_task(async function a_partial_theme_keeps_the_workspace_look() {
  await greenWorkspace();
  const own = property("--sval-tint");
  const before = document.documentElement.style.cssText;
  const dark = SvalPanel.windowLook.side === "light";
  const popup = dark ? "#2a1030" : "#ffe0f0";
  const theme = await themer();
  await theme.update({
    colors: { popup, popup_text: dark ? "#ffe0f0" : "#2a1030" },
  });
  await extensionColours(true);
  Assert.equal(SvalPanel.windowColor, "green", "the window is still green");
  Assert.ok(sameColor(property("--sval-tint"), own), "in its own colour");
  Assert.ok(
    sameColor(property("--panel-background-color"), popup),
    "and only the popups take the extension's colour"
  );
  Assert.greaterOrEqual(
    ratio(property("--panel-text-color"), popup),
    4.5,
    "with text that reads"
  );

  await theme.reset();
  await extensionColours(false);
  Assert.equal(
    document.documentElement.style.cssText,
    before,
    "a reset gives the window back its Workspace's look"
  );
});

add_task(async function removing_the_extension_restores_the_workspace() {
  await greenWorkspace();
  const before = document.documentElement.style.cssText;
  const theme = await themer();
  await theme.update(siteTheme("#f4e9d8", true));
  await extensionColours(true);
  await theme.unload();
  await extensionColours(false);
  Assert.equal(SvalPanel.windowColor, "green", "the window is green again");
  Assert.equal(
    document.documentElement.style.cssText,
    before,
    "with every colour of its Workspace's look"
  );
});

add_task(async function settings_theme_still_sets_light_or_dark() {
  await greenWorkspace();
  const theme = await themer();
  await theme.update({
    colors: { frame: "#f4e9d8", tab_background_text: "#000" },
    properties: { color_scheme: "dark", content_color_scheme: "dark" },
  });
  await extensionColours(true);
  for (const [value, scheme] of [
    [1, "light"],
    [0, "dark"],
  ]) {
    await SpecialPowers.pushPrefEnv({ set: [[OVERRIDE, value]] });
    await TestUtils.waitForCondition(
      () => window.matchMedia(`(prefers-color-scheme: ${scheme})`).matches,
      `Settings › Theme's ${scheme} reaches the window`
    );
    Assert.equal(
      Services.prefs.getIntPref("browser.theme.content-theme"),
      2,
      "and the theme tells websites nothing"
    );
    await SpecialPowers.popPrefEnv();
  }
});

add_task(async function a_private_window_ignores_the_colours() {
  await greenWorkspace();
  const theme = await themer();
  await theme.update(siteTheme("#f4e9d8", true));
  await extensionColours(true);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "the private window's opening"
  );
  await within(win.SvalPanel.started, 10_000, "its panel starting");
  Assert.equal(win.SvalPanel.extensionTheme(), null, "it takes no colours");
  Assert.ok(
    sameColor(
      win
        .getComputedStyle(win.document.documentElement)
        .getPropertyValue("--toolbar-background-color")
        .trim(),
      "#1a0e45"
    ),
    "and keeps Sval's private violet"
  );
  Assert.equal(
    win.document.documentElement.style.getPropertyValue("--sval-popup-bg"),
    "",
    "with Sval's own popups"
  );
  await within(
    BrowserTestUtils.closeWindow(win),
    20_000,
    "the private window's closing"
  );
});

add_task(async function an_agent_window_ignores_the_colours() {
  const theme = await themer();
  await theme.update(siteTheme("#f4e9d8", true));
  const { win } = await agentSetup();
  Assert.equal(win.SvalPanel.extensionTheme(), null, "it takes no colours");
  Assert.equal(win.SvalPanel.windowLook, null, "and keeps the agent's frame");
  Assert.equal(
    win.document.documentElement.style.getPropertyValue("--sval-popup-bg"),
    "",
    "with Sval's own popups"
  );
});

/**
 * Opens the Edit dialog for node `id`, as Edit… does.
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
 * Cancels the Edit dialog `doc` and waits for it to close.
 *
 * @param {{doc: Document, closed: Promise}} edit
 */
async function cancelEdit({ doc, closed }) {
  await clickOn(doc.querySelector(".sval-nw-cancel"), "Cancel");
  await within(closed, 10_000, "the dialog closing");
}

add_task(async function the_workspace_editor_says_an_extension_colours_it() {
  const { ids } = await greenWorkspace();
  const theme = await themer();
  await theme.update(siteTheme("#f4e9d8", true));
  await extensionColours(true);

  const edit = await openEdit(ids.workspace);
  const note = edit.doc.querySelector(".sval-nw-override");
  Assert.ok(note, "the dialog says the colour is overridden");
  Assert.equal(note.dataset.extension, "Tab Tinter", "by the extension");
  Assert.ok(
    note.nextElementSibling.classList.contains("sval-nw-color"),
    "above the colours"
  );
  AccessibilityUtils.setEnv({ nonNegativeTabIndexRule: false });
  edit.doc.querySelector('.sval-nw-swatch[data-token="blue"]').click();
  AccessibilityUtils.resetEnv();
  Assert.deepEqual(
    SvalPanel.windowColor,
    { rgb: rgbOf("#f4e9d8") },
    "the window keeps the extension's colour while the choice is tried"
  );
  await cancelEdit(edit);

  await theme.reset();
  await extensionColours(false);
  const plain = await openEdit(ids.workspace);
  Assert.equal(
    plain.doc.querySelector(".sval-nw-override"),
    null,
    "without the extension's colours the dialog says nothing"
  );
  await cancelEdit(plain);
});

add_task(async function an_extension_colours_a_group_on_this_device() {
  const { engine, ids } = await greenWorkspace();
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      browser_specific_settings: { gecko: { id: "grouper@sval.invalid" } },
      name: "Group Painter",
      permissions: ["tabGroups"],
    },
    background() {
      browser.test.onMessage.addListener(async title => {
        const [group] = await browser.tabGroups.query({ title });
        const updated = await browser.tabGroups.update(group.id, {
          color: "red",
        });
        browser.test.sendMessage("updated", updated.color);
      });
    },
  });
  await extension.startup();
  let loaded = true;
  atTaskEnd(async () => {
    if (loaded) {
      await extension.unload();
    }
  });
  extension.sendMessage("Reading");
  Assert.equal(
    await within(extension.awaitMessage("updated"), 10_000, "the update"),
    "red",
    "the extension sees its colour"
  );
  const rowColor = () =>
    SvalPanel._rowElementFor(ids.groupA)?.getAttribute("data-sval-color") ??
    null;
  await TestUtils.waitForCondition(
    () => rowColor() === "red",
    "the group is drawn red"
  );
  Assert.equal(
    (await engine.tree()).nodes[ids.groupA].appearance?.color ?? null,
    null,
    "and the group's own colour is untouched"
  );

  const edit = await openEdit(ids.groupA);
  const note = edit.doc.querySelector(".sval-nw-override");
  Assert.ok(note, "the group's dialog says the colour is overridden");
  Assert.equal(note.dataset.extension, "Group Painter", "by the extension");
  await cancelEdit(edit);

  loaded = false;
  await extension.unload();
  await TestUtils.waitForCondition(
    () => rowColor() === null,
    "removing the extension puts the group's own colour back"
  );
  Assert.ok(
    !Services.prefs.prefHasUserValue(GROUP_COLORS_PREF),
    "and forgets the colour it set"
  );
});

add_task(async function a_theme_add_on_installs_and_colours_the_window() {
  await greenWorkspace();
  const id = "dusk@sval.invalid";
  const xpi = ExtensionTestCommon.generateXPI({
    manifest: {
      browser_specific_settings: { gecko: { id } },
      name: "Dusk",
      theme: {
        colors: { frame: "#e8eef8", tab_background_text: "#000000" },
        images: { theme_frame: "dusk.png" },
      },
      dark_theme: {
        colors: { frame: "#101830", tab_background_text: "#ffffff" },
      },
    },
    files: { "dusk.png": "" },
  });
  registerCleanupFunction(() => xpi.remove(false));
  const install = await AddonManager.getInstallForFile(xpi);
  const ended = new Promise(resolve =>
    install.addListener({ onInstallEnded: (_install, addon) => resolve(addon) })
  );
  install.install().catch(() => {});
  const addon = await within(ended, 10_000, "the theme installing");
  atTaskEnd(() => addon.uninstall());
  Assert.equal(addon.type, "theme", "a theme add-on, installed");
  // As about:addons' Enable turns it on.
  await addon.enable();
  Assert.ok(addon.isActive, "and on");

  for (const [value, frame] of [
    [1, "#e8eef8"],
    [0, "#101830"],
  ]) {
    await SpecialPowers.pushPrefEnv({ set: [[OVERRIDE, value]] });
    await TestUtils.waitForCondition(
      () => sameColor(property("--sval-tint"), frame),
      `Settings › Theme picks the theme's ${value ? "light" : "dark"} colours`
    );
    await SpecialPowers.popPrefEnv();
  }
  Assert.ok(
    !document.documentElement.hasAttribute("lwtheme-image"),
    "the theme's picture is left out"
  );

  await addon.uninstall();
  await TestUtils.waitForCondition(
    () => SvalPanel.windowColor === "green",
    "removing it gives the window its Workspace's colour back"
  );
});
