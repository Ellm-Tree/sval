/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * An extension with a light and a dark icon (`theme_icons`) shows the one
 * that stands out on the Workspace's colour, in the toolbar and in the
 * extensions menu, whichever way Settings › Appearance › Theme is set.
 */

const ID = "theme-icons@sval.invalid";
const OVERRIDE = "layout.css.prefers-color-scheme.content-override";
const ICON = `<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"/>`;

const widgetId = () =>
  gUnifiedExtensions.browserActionFor(WebExtensionPolicy.getByID(ID)).widget.id;

/** @returns {Promise<string>} the icon the extensions menu shows. */
async function iconInMenu() {
  const panel = document.getElementById("unified-extensions-panel");
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  gUnifiedExtensions.openPanel();
  await within(shown, 10_000, "the extensions menu opening");
  const { src } = panel.querySelector(
    `.unified-extensions-list > [data-widget-id="${widgetId()}"] .unified-extensions-item-icon`
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  PanelMultiView.hidePopup(panel);
  await within(hidden, 10_000, "the extensions menu closing");
  return src;
}

/** @returns {string} the icon the toolbar button shows. */
function iconInToolbar() {
  const button = document
    .getElementById(widgetId())
    .querySelector(".unified-extensions-item-action-button");
  return getComputedStyle(button).listStyleImage;
}

add_task(async function icons_follow_the_workspace_colour() {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      name: "Theme icons test extension",
      browser_specific_settings: { gecko: { id: ID } },
      browser_action: {
        default_area: "navbar",
        theme_icons: [{ light: "pale.svg", dark: "inky.svg", size: 16 }],
      },
    },
    files: { "pale.svg": ICON, "inky.svg": ICON },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  atTaskEnd(() => SvalPanel.previewColor(null));

  for (const [theme, override] of [
    ["dark", 0],
    ["light", 1],
  ]) {
    await SpecialPowers.pushPrefEnv({ set: [[OVERRIDE, override]] });
    await waitForCondition(
      () => window.matchMedia(`(prefers-color-scheme: ${theme})`).matches,
      `the ${theme} theme`
    );
    for (const [color, icon] of [
      ["yellow", "inky.svg"],
      ["black", "pale.svg"],
      ["yellow", "inky.svg"],
    ]) {
      SvalPanel.previewColor({ color, transparency: 0 });
      const what = `on a ${color} Workspace in the ${theme} theme`;
      Assert.stringContains(iconInToolbar(), icon, `the toolbar ${what}`);
      Assert.stringContains(await iconInMenu(), icon, `the menu ${what}`);
    }
    await SpecialPowers.popPrefEnv();
  }
});
