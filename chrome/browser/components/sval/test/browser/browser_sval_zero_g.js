/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * Zero-G: the hidden panel's corner holding the window's buttons alone, and
 * the room a page slides into when scrolled up past its top
 * (`SvalZeroGRoom`).
 */

const { IN_PANEL_PREF, ZERO_G_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
);
const { PANEL_TOGGLE_KEY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
);
const { ROOM_ATTR } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalZeroGRoom.sys.mjs"
);

add_setup(() => failOnConsoleErrors());

/** Presses the panel's toggle key as it is set, as the user would. */
function pressPanelKey() {
  const el = document.getElementById(PANEL_TOGGLE_KEY);
  const modifiers = (el.getAttribute("modifiers") ?? "").split(/[\s,]+/);
  const isMac = AppConstants.platform === "macosx";
  EventUtils.synthesizeKey(el.getAttribute("key"), {
    ctrlKey:
      modifiers.includes("control") || (modifiers.includes("accel") && !isMac),
    metaKey:
      modifiers.includes("meta") || (modifiers.includes("accel") && isMac),
    altKey: modifiers.includes("alt"),
    shiftKey: modifiers.includes("shift"),
  });
}

const TALL_PAGE =
  "https://example.com/document-builder.sjs?html=" +
  encodeURIComponent(
    "<!DOCTYPE html><title>tall</title>" +
      '<body style="margin:0;background:rgb(10,120,200)">' +
      '<div style="height:4000px">top</div></body>'
  );

/** Turns Zero-G on until the task ends, and waits for the panel to hide. */
async function enterZeroG() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await SpecialPowers.pushPrefEnv({
    set: [[ZERO_G_PREF, true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  // The hidden panel stays lifted out of the layout (`slide`, `SvalSlide`).
  const container = document.getElementById("sval-panel-container");
  await TestUtils.waitForCondition(
    () =>
      container.hasAttribute("sval-collapsed") &&
      !container
        .getAnimations()
        .some(animation => animation.transitionProperty === "transform"),
    "the panel hiding as Zero-G starts"
  );
}

/**
 * Whether the window's buttons stand outside Zero-G's corner, which then has
 * nothing to show (`sval-toolbar.css`, hidden panel): in the system's own
 * title bar, or in the menu bar Sval keeps shown where the menu bar is drawn
 * in the window (`SvalHeader.showMenuBar`).
 *
 * @returns {boolean}
 */
function buttonsOutsideCorner() {
  return (
    !document.documentElement.hasAttribute("customtitlebar") ||
    !Services.appinfo.nativeMenubar
  );
}

/**
 * The window's buttons in the hidden panel's corner, in the window.
 *
 * @returns {DOMRect}
 */
function cornerButtons() {
  return document
    .getElementById("sval-panel-corner")
    .querySelector(".sval-corner-pill .titlebar-buttonbox")
    .getBoundingClientRect();
}

// Zero-G's corner keeps the window's buttons where they stood on macOS
// alone (`sval-toolbar.css`, Zero-G's corner).
add_task(
  { skip_if: () => AppConstants.platform != "macosx" },
  async function corner_keeps_the_window_buttons_in_place() {
    await within(SvalPanel.started, 10_000, "the panel's startup");
    await SpecialPowers.pushPrefEnv({
      set: [[IN_PANEL_PREF, true]],
    });
    atTaskEnd(() => SpecialPowers.popPrefEnv());
    const container = document.getElementById("sval-panel-container");
    const corner = document.getElementById("sval-panel-corner");
    if (!container.hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
      atTaskEnd(() => SvalPanel.toggleVisible());
    }
    await TestUtils.waitForCondition(
      () => corner.checkVisibility(),
      "the corner showing with the panel hidden"
    );
    const outside = cornerButtons();
    await SpecialPowers.pushPrefEnv({ set: [[ZERO_G_PREF, true]] });
    atTaskEnd(() => SpecialPowers.popPrefEnv());
    await TestUtils.waitForCondition(
      () => document.documentElement.hasAttribute("sval-zero-g"),
      "Zero-G starting"
    );
    await TestUtils.waitForCondition(
      () => corner.checkVisibility(),
      "the corner showing in Zero-G"
    );
    const inside = cornerButtons();
    info(
      `buttons outside Zero-G at ${outside.left},${outside.top}, ` +
        `in Zero-G at ${inside.left},${inside.top}`
    );
    sameLength(
      inside.left,
      outside.left,
      "the buttons stand as far in from the window's side in Zero-G"
    );
    sameLength(
      inside.top,
      outside.top,
      "the buttons stand as far down from the window's top in Zero-G"
    );
  }
);

add_task(async function corner_pads_the_window_buttons_evenly() {
  await enterZeroG();
  const corner = document.getElementById("sval-panel-corner");
  if (buttonsOutsideCorner()) {
    Assert.ok(!corner.checkVisibility(), "Zero-G shows no empty corner");
    return;
  }
  await TestUtils.waitForCondition(
    () => corner.checkVisibility(),
    "the corner showing with the panel hidden"
  );
  const pill = corner.querySelector(".sval-corner-pill");
  const buttons = pill.querySelector(".titlebar-buttonbox");
  const outer = pill.getBoundingClientRect();
  const inner = buttons.getBoundingClientRect();
  const pad = {
    start: inner.left - outer.left,
    end: outer.right - inner.right,
    top: inner.top - outer.top,
    bottom: outer.bottom - inner.bottom,
  };
  sameLength(
    pad.start,
    pad.end,
    "the pill pads the buttons as much at its end as at its start"
  );
  sameLength(
    pad.start,
    pad.top,
    "the pill pads the buttons as much at its sides as at its top"
  );
});

add_task(async function page_slides_into_room_when_scrolled_up_at_top() {
  await enterZeroG();
  const tab = await openPage(TALL_PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const browser = tab.linkedBrowser;
  const before = browser.getBoundingClientRect().top;
  await EventUtils.synthesizeWheel(
    browser,
    100,
    100,
    { deltaY: -120, deltaMode: WheelEvent.DOM_DELTA_PIXEL },
    window
  );
  const container = browser.closest(".browserContainer");
  await TestUtils.waitForCondition(
    () => container.hasAttribute(ROOM_ATTR),
    "the page taking the room above it"
  );
  await TestUtils.waitForCondition(
    () => !container.hasAttribute("sval-zero-g-sliding"),
    "the page's slide ending"
  );
  const after = browser.getBoundingClientRect().top;
  sameLength(
    after - before,
    56,
    "the page stands the pill's height and its gaps lower"
  );
});

/**
 * The box's `-moz-window-dragging`, which computed style leaves out: the
 * value its last matching rule declares, as `getMatchingCSSRules` lists them
 * in cascade order.
 *
 * @param {Element} el
 * @param {string} [pseudo] A pseudo-element of `el`, such as `::before`.
 * @returns {string}
 */
function dragging(el, pseudo = "") {
  let value = "default";
  for (const rule of InspectorUtils.getMatchingCSSRules(el, pseudo)) {
    const declared = /-moz-window-dragging:\s*([\w-]+)/.exec(
      rule.style?.cssText ?? ""
    );
    value = declared?.[1] ?? value;
  }
  return value;
}

add_task(async function margin_and_band_above_the_page_move_the_window() {
  await enterZeroG();
  const panels = document.getElementById("tabbrowser-tabpanels");
  is(dragging(panels, "::before"), "drag", "the margin above the page drags");
  const strip = getComputedStyle(panels, "::before");
  const page = gBrowser.selectedBrowser
    .closest(".browserSidebarContainer")
    .getBoundingClientRect();
  sameLength(
    parseFloat(strip.height),
    page.top - panels.getBoundingClientRect().top,
    "the strip spans the margin down to the page"
  );

  const tab = await openPage(TALL_PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const browser = tab.linkedBrowser;
  await EventUtils.synthesizeWheel(
    browser,
    100,
    100,
    { deltaY: -120, deltaMode: WheelEvent.DOM_DELTA_PIXEL },
    window
  );
  const container = browser.closest(".browserContainer");
  await TestUtils.waitForCondition(
    () => container.hasAttribute(ROOM_ATTR),
    "the page taking the room above it"
  );
  is(
    dragging(browser.closest(".browserStack")),
    "drag",
    "the band above the page drags"
  );
  is(dragging(browser), "no-drag", "the page itself takes its presses");
  is(
    dragging(document.getElementById("sval-zero-g-pill")),
    "no-drag",
    "the pill takes its presses"
  );
});

/**
 * Zero-G keeps the panel hidden: the panel's toggle, which the toolbar's
 * Workspaces button and Send Feedback press, slides it in for a moment, as
 * the panel's key does, and leaves it hidden underneath.
 */
add_task(async function panel_toggle_shows_the_panel_for_a_moment() {
  await enterZeroG();
  const container = document.getElementById("sval-panel-container");
  SvalPanel.toggleVisible();
  await TestUtils.waitForCondition(
    () => container.getAttribute("sval-reveal") === "shown",
    "the panel sliding in for a moment"
  );
  Assert.ok(
    container.hasAttribute("sval-collapsed"),
    "the panel stays hidden underneath"
  );
  await keyOn(window, "KEY_Escape", "Escape over the momentary panel");
  await TestUtils.waitForCondition(
    () => container.getAttribute("sval-reveal") !== "shown",
    "Escape sliding the panel out"
  );
});

add_task(async function escape_slides_the_momentary_panel_out() {
  await enterZeroG();
  const container = document.getElementById("sval-panel-container");
  const shown = () => container.getAttribute("sval-reveal") === "shown";
  // From the keyboard, which puts the focus on the row as the keyboard's
  // (`:focus-visible`), as a person's key does.
  pressPanelKey();
  await TestUtils.waitForCondition(shown, "the panel sliding in from its key");
  const row = document.activeElement;
  Assert.ok(
    row.matches(".sval-row") && container.contains(row),
    "the panel's key focuses a row in the panel"
  );
  // The row's focus shows the tab's preview beside the panel, which is no
  // popup the person opened.
  const preview = document.getElementById("tab-preview-panel");
  if (preview) {
    await TestUtils.waitForCondition(
      () => preview.state === "open",
      "the focused row's preview showing"
    );
  }
  EventUtils.synthesizeKey("KEY_Escape");
  await TestUtils.waitForCondition(
    () => !shown(),
    "Escape sliding the panel out"
  );
  Assert.ok(
    !container.contains(document.activeElement),
    "the focus leaves the panel as it slides out"
  );
});

add_task(async function band_wears_the_colour_at_the_page_top() {
  await enterZeroG();
  // The root's background is the canvas's; the body paints over it.
  const tab = await openPage(
    "https://example.com/document-builder.sjs?html=" +
      encodeURIComponent(
        "<!DOCTYPE html><title>colours</title>" +
          '<html style="background:rgb(200,200,200)">' +
          '<body style="margin:0;background:rgb(250,250,247)">' +
          '<div style="height:4000px">top</div></body></html>'
      )
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const browser = tab.linkedBrowser;
  const canvas = await SpecialPowers.spawn(
    browser,
    [],
    () => content.windowUtils.canvasBackgroundColor
  );
  await EventUtils.synthesizeWheel(
    browser,
    100,
    100,
    { deltaY: -120, deltaMode: WheelEvent.DOM_DELTA_PIXEL },
    window
  );
  const container = browser.closest(".browserContainer");
  await TestUtils.waitForCondition(
    () => container.hasAttribute(ROOM_ATTR),
    "the page taking the room above it"
  );
  const band = getComputedStyle(
    container.querySelector(".browserStack")
  ).borderTopColor;
  info(`canvas colour ${canvas}, band ${band}`);
  Assert.equal(
    band,
    "rgb(250, 250, 247)",
    "the band wears the colour the page shows at its top"
  );
});

add_task(async function launcher_opens_from_the_key_and_the_pill() {
  await enterZeroG();
  const { FLOATING } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalLauncher.sys.mjs"
  );
  const open = async how => {
    const floated = TestUtils.waitForCondition(
      () => gURLBar.hasAttribute(FLOATING) && gURLBar.focused,
      `the Launcher floating from ${how}`
    );
    if (how === "the key") {
      EventUtils.synthesizeKey("l", { accelKey: true });
    } else {
      // The press floats the field to the window's middle before the
      // release, so the click lands on what the field stood over.
      AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
      await clickOn(gURLBar.inputField, "the input field");
      AccessibilityUtils.resetEnv();
    }
    await floated;
    EventUtils.synthesizeKey("KEY_Escape");
    await TestUtils.waitForCondition(
      () => !gURLBar.hasAttribute(FLOATING),
      "the Launcher closing"
    );
    gBrowser.selectedBrowser.focus();
  };
  await open("the key");
  await open("a click on the pill");
});

add_task(async function zero_g_key_enters_and_leaves() {
  atTaskEnd(() => Services.prefs.clearUserPref(ZERO_G_PREF));
  const inZeroG = () => document.documentElement.hasAttribute("sval-zero-g");
  Assert.ok(!inZeroG(), "the window starts outside Zero-G");
  const press = () =>
    keyOn(window, "g", "the window", { ctrlKey: true, shiftKey: true });
  await press();
  await TestUtils.waitForCondition(inZeroG, "Control+Shift+G entering Zero-G");
  await press();
  await TestUtils.waitForCondition(
    () => !inZeroG(),
    "Control+Shift+G leaving Zero-G"
  );
});
