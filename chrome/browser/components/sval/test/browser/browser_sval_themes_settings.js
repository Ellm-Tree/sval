/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings › Extensions › Themes: each theme add-on the user installed, with
 * its switch and Remove. One theme is on at a time, and with every theme off
 * the window wears its Workspace's look. about:addons' Themes list, a
 * theme's details and Appearance's Manage themes all lead to the section.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  DEFAULT_THEME_ID:
    "moz-src:///browser/components/sval/SvalExtensionTheme.sys.mjs",
  ExtensionTestCommon: "resource://testing-common/ExtensionTestCommon.sys.mjs",
});

// Firefox keeps an internal address for each extension it has loaded
// (`UUIDMap` in Extension.sys.mjs), which theme was last on, and the
// add-ons page's last view.
keepPrefs(
  "extensions.webextensions.uuids",
  "extensions.activeThemeID",
  "extensions.ui.lastCategory"
);

const DUSK = { id: "dusk@sval.invalid", name: "Dusk", frame: "#101830" };
const DAWN = { id: "dawn@sval.invalid", name: "Dawn", frame: "#f8e8d0" };

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

/**
 * Installs a theme add-on from a file and turns it off, so the task starts
 * with no theme on. What the task leaves is removed at its end.
 *
 * @param {{id: string, name: string, frame: string}} theme
 * @returns {Promise<object>} The add-on.
 */
async function installTheme({ id, name, frame }) {
  const xpi = ExtensionTestCommon.generateXPI({
    manifest: {
      browser_specific_settings: { gecko: { id } },
      name,
      description: `${name} colors`,
      theme: { colors: { frame, tab_background_text: "#808080" } },
    },
  });
  atTaskEnd(async () => {
    await (await AddonManager.getAddonByID(id))?.uninstall();
    Services.obs.notifyObservers(xpi, "flush-cache-entry");
    xpi.remove(false);
  });
  const addon = await within(
    AddonManager.installTemporaryAddon(xpi),
    10_000,
    `${name} installing`
  );
  await addon.disable();
  return addon;
}

/**
 * @param {object} ui
 * @param {string} id
 * @returns {?Element} The theme's row in Settings' Themes.
 */
function themeRow(ui, id) {
  return ui
    .byId("sval-themes-list")
    .querySelector(`[data-theme-id="${CSS.escape(id)}"]`);
}

/**
 * Waits until Settings' Themes is on the screen with focus on its heading,
 * at the category's `#extensions-themes` address.
 *
 * @param {object} view A `SvalSettingsTestUtils` page.
 * @param {string} what
 */
async function themesShown(view, what) {
  await TestUtils.waitForCondition(
    () =>
      view.shownPane === "extensions" &&
      view.window.location.hash === "#extensions-themes" &&
      view.byId("sval-themes")?.checkVisibility() &&
      view.document.activeElement === view.byId("sval-themes-heading"),
    `${what}: Settings shows the themes`
  );
  const card = view.byId("sval-themes").getBoundingClientRect();
  const scroller = view.scroller.getBoundingClientRect();
  Assert.ok(
    card.top >= scroller.top && card.top < scroller.bottom,
    `${what}: scrolled to the themes`
  );
}

/**
 * Brings `el` into Settings' view, as a person scrolls to it, and clicks it.
 *
 * @param {Element} el
 * @param {string} what
 */
async function press(el, what) {
  el.scrollIntoView({ block: "center" });
  await clickOn(el, what);
}

/**
 * Waits until the window wears the theme with `id`, or none.
 *
 * @param {?string} id
 */
async function windowWears(id) {
  await TestUtils.waitForCondition(
    () => (SvalPanel.extensionTheme()?.id ?? null) === id,
    id ? `the window wears ${id}` : "the window wears no theme"
  );
}

add_task(async function themes_switch_one_at_a_time_and_remove() {
  await panelWithFolder(null);
  const look = document.documentElement.style.cssText;
  await installTheme(DUSK);
  await installTheme(DAWN);
  const ui = await openSettings();
  await ui.view.show("extensions", "themes");
  await TestUtils.waitForCondition(
    () => themeRow(ui, DUSK.id) && themeRow(ui, DAWN.id),
    "Themes lists both themes"
  );
  Assert.ok(ui.byId("sval-themes-empty").hidden, "with no empty state");
  Assert.ok(
    !themeRow(ui, DEFAULT_THEME_ID),
    "the built-in default theme is not listed"
  );
  Assert.deepEqual(
    [...ui.byId("sval-themes-list").children].map(row => row.dataset.themeId),
    [DAWN.id, DUSK.id],
    "by name"
  );
  const toggle = id => themeRow(ui, id).querySelector("sval-switch");
  const states = async () =>
    Promise.all(
      [DUSK, DAWN].map(async ({ id }) => [
        !(await AddonManager.getAddonByID(id)).userDisabled,
        toggle(id).checked,
      ])
    );
  const until = (dusk, dawn, what) =>
    TestUtils.waitForCondition(
      async () =>
        JSON.stringify(await states()) ===
        JSON.stringify([
          [dusk, dusk],
          [dawn, dawn],
        ]),
      what
    );
  await until(false, false, "both start off");

  await press(toggle(DUSK.id), "Dusk's switch");
  await until(true, false, "the switch turns Dusk on");
  await windowWears(DUSK.id);
  Assert.ok(
    SvalPanel.windowColor?.rgb,
    "the window takes the theme's frame colour"
  );

  await press(toggle(DAWN.id), "Dawn's switch");
  await until(false, true, "turning Dawn on turns Dusk off");
  await windowWears(DAWN.id);

  await press(toggle(DAWN.id), "Dawn's switch");
  await until(false, false, "and turning Dawn off leaves every theme off");
  await windowWears(null);
  Assert.ok(
    (await AddonManager.getAddonByID(DEFAULT_THEME_ID)).isActive,
    "the default theme is on in their place"
  );
  Assert.equal(
    document.documentElement.style.cssText,
    look,
    "the window wears its Workspace's look again"
  );

  atTwiceTheText(ui);
  assertPaneFits(ui, "Extensions with its themes");

  const remove = () =>
    themeRow(ui, DUSK.id).querySelector('[data-sval-key^="theme-remove:"]');
  await press(remove(), "Dusk's Remove");
  await ui.view.answer("cancel", "remove-theme");
  Assert.ok(await AddonManager.getAddonByID(DUSK.id), "Cancel keeps Dusk");

  await press(remove(), "Dusk's Remove");
  await ui.view.answer("ok", "remove-theme");
  await TestUtils.waitForCondition(
    async () =>
      !(await AddonManager.getAddonByID(DUSK.id)) && !themeRow(ui, DUSK.id),
    "Remove removes Dusk from the add-ons and the list"
  );
  Assert.stringContains(
    ui.byId("sval-themes-message").textContent,
    DUSK.name,
    "the themes say which theme went"
  );
  Assert.ok(themeRow(ui, DAWN.id), "and Dawn stays");
});

add_task(async function no_themes_shows_the_empty_state() {
  const ui = await openSettings();
  await ui.view.show("extensions", "themes");
  await TestUtils.waitForCondition(
    () => !ui.byId("sval-themes-empty").hidden,
    "Themes says it has none"
  );
  Assert.equal(
    ui.byId("sval-themes-list").children.length,
    0,
    "and lists nothing"
  );
  await themesShown(ui.view, "the themes' address");
});

add_task(async function the_add_ons_manager_opens_the_themes() {
  const dusk = await installTheme(DUSK);
  for (const view of [
    "addons://list/theme",
    `addons://detail/${encodeURIComponent(dusk.id)}`,
  ]) {
    await SvalSettingsTestUtils.closeAll();
    await BrowserTestUtils.withNewTab("about:blank", async blank => {
      const page = await within(
        BrowserAddonUI.openAddonsMgr(view),
        20_000,
        `the add-ons manager opening ${view}`
      );
      // Settings loads in the empty tab, or a tab of its own.
      const browser = page.docShell.chromeEventHandler;
      const tab = gBrowser.getTabForBrowser(browser);
      if (browser !== blank) {
        expectOpened(tab);
      }
      const settings = await SvalSettingsTestUtils.ready(tab);
      await themesShown(settings, view);
      Assert.ok(themeRow(settings, dusk.id), `${view}: Dusk is listed`);
      if (browser !== blank) {
        BrowserTestUtils.removeTab(tab);
      }
    });
  }
});

add_task(async function the_add_ons_pages_themes_lead_to_settings() {
  await BrowserTestUtils.withNewTab("about:addons", async browser => {
    await TestUtils.waitForCondition(
      () => browser.contentWindow?.gViewController?.currentViewId,
      "the add-ons page shows a view"
    );
    browser.contentWindow.gViewController.loadView("addons://list/theme");
    const settings = await SvalSettingsTestUtils.ready(
      gBrowser.getTabForBrowser(browser)
    );
    await themesShown(settings, "the add-ons page's Themes");
  });
});

add_task(async function appearance_manage_themes_opens_the_themes() {
  const ui = await openSettings();
  await ui.view.show("appearance");
  const manage = () => ui.byId("sval-manage-themes");
  await TestUtils.waitForCondition(
    () => manage()?.checkVisibility(),
    "Appearance shows Manage themes"
  );
  Assert.equal(
    ui.view.sectionOf(manage()),
    "svalAppearance",
    "in the Theme section"
  );
  Assert.ok(
    manage().compareDocumentPosition(
      ui.byId("preferences-web-appearance-choice-auto")
    ) & Node.DOCUMENT_POSITION_PRECEDING,
    "after the light or dark choice"
  );

  await press(
    manage().querySelector(":scope > .sval-setting-box-end"),
    "Manage themes"
  );
  await themesShown(ui.view, "Manage themes");
  Assert.ok(
    ui.tab.linkedBrowser.canGoBack,
    "Back leads from the themes to Appearance"
  );
});
