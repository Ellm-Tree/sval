/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A button is a circle or a pill, at rest, hovered and focused, and the
 * panel's menus take their menus' corners (design rules): in the window
 * with the toolbar in each place, with the panel shown and hidden, and on
 * every page of Settings. First run's screens are
 * checked by its tour (`browser_sval_first_run_tour.js`).
 */

/* import-globals-from sval_header_helpers.js */
/* import-globals-from sval_preferences_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const ARTICLE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_reader_article.html";

add_task(async function the_windows_buttons_are_circles_and_pills() {
  const tab = await openPage(ARTICLE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  for (const inPanel of [false, true]) {
    await SpecialPowers.pushPrefEnv({
      set: [["browser.sval.toolbar.inPanel", inPanel]],
    });
    await toolbarFitted(window);
    checkButtonShapes(document, `toolbar in panel: ${inPanel}`);
    await SpecialPowers.popPrefEnv();
  }
  // Zero-G: the address and the site controls in their pill over the page.
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.toolbar.zeroG", true]],
  });
  await toolbarFitted(window);
  checkButtonShapes(document, "Zero-G");
  await SpecialPowers.popPrefEnv();
  await toolbarFitted(window);
});

add_task(async function the_hidden_panels_toggle_takes_the_switchers_shape() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.toolbar.inPanel", true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await toolbarFitted(window);
  const box = document.getElementById("sval-panel-container");
  SvalPanel.toggleVisible();
  atTaskEnd(async () => {
    SvalPanel.toggleVisible();
    await TestUtils.waitForCondition(
      // The slide ends with the panel back in the layout (`SvalSlide`).
      () =>
        !box.hasAttribute("sval-collapsed") &&
        !box.hasAttribute("sval-sliding") &&
        !box.hasAttribute("sval-overlay"),
      "the panel shown"
    );
  });
  // The slide starts once the panel has heard its hiding.
  await TestUtils.waitForTick();
  await TestUtils.waitForCondition(
    () =>
      box.hasAttribute("sval-collapsed") &&
      !box.hasAttribute("sval-moving") &&
      document
        .getElementById("sval-panel-corner-button")
        ?.checkVisibility({ visibilityProperty: true }),
    "the hidden panel's toggle"
  );
  const corner = getComputedStyle(
    document.getElementById("sval-panel-corner-button")
  );
  const switcher = getComputedStyle(SvalPanel._els.switcher);
  sameLength(
    parseFloat(corner.borderTopLeftRadius),
    parseFloat(switcher.borderTopLeftRadius),
    "the hidden panel's toggle takes the switcher's corners"
  );
});

add_task(async function settings_buttons_are_circles_and_pills() {
  const { view, tab } = await openSettings();
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  for (const pane of Object.keys(SvalSettingsTestUtils.PANES)) {
    await view.show(pane);
    // A pane's disclosures open, so the buttons inside them are checked too.
    const disclosures = [
      ...view.window.document.querySelectorAll("sval-advanced"),
    ].filter(d => d.checkVisibility());
    disclosures.forEach(d => (d.open = true));
    await Promise.all(disclosures.map(d => d.updateComplete));
    if (pane === "tabs") {
      // Tabs holds switches and selects alone, so the check has nothing to
      // read there, and says so once a button joins them.
      const { faults, checked } = buttonShapeFaults(view.paneElement(pane));
      Assert.deepEqual(faults, [], "Settings, tabs: no rounded rectangle");
      Assert.equal(checked, 0, "Settings, tabs: no button to check");
      continue;
    }
    checkButtonShapes(view.window.document, `Settings, ${pane}`);
  }
});

add_task(async function an_open_menu_keeps_its_own_corners_round_its_button() {
  // Favorites opens its menu over the button, which spans the menu and
  // becomes its foot: the box keeps the menu's corners at its foot as at its
  // head, whatever the button's own shape.
  const button = SvalPanel._els.favorites;
  const popup = SvalPanel._els.favoritesMenu;
  const closed = parseFloat(getComputedStyle(button).borderTopLeftRadius);
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  SvalPanel.openFavorites();
  await within(shown, 10_000, "the Favorites menu opening");
  atTaskEnd(async () => {
    const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
    popup.hidePopup();
    await within(hidden, 10_000, "the Favorites menu closing");
  });
  await TestUtils.waitForCondition(
    () => popup.getAttribute("sval-stem") === "placed",
    "the menu joined to its button"
  );
  const largest = name =>
    Math.max(
      ...popup.style
        .getPropertyValue(name)
        .split(/\s+/)
        .map(value => parseFloat(value) || 0)
    );
  Assert.equal(
    largest("--sval-stem-tab-radius"),
    largest("--sval-stem-body-radius"),
    "the menu's foot rounds as its head does"
  );
  const style = getComputedStyle(button);
  Assert.equal(
    Math.max(
      parseFloat(style.borderBottomLeftRadius),
      parseFloat(style.borderBottomRightRadius)
    ),
    largest("--sval-stem-body-radius"),
    "and the button, its foot, takes those corners"
  );
  // The button is a menu: closed, it has the corners it has open.
  sameLength(
    closed,
    largest("--sval-stem-body-radius"),
    "the closed button rounds as its open menu does"
  );
});
