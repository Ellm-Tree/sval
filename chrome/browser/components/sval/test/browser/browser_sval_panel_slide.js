/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * The Workspace panel and the History sidebar sliding beside the page
 * (`SvalSlide`): the page laid out at its new width once a slide, still
 * beside a box on its right, its viewport filled in its own color, and its
 * scrollbar out of sight while it moves.
 */

const SLIDE_PAGE = ROOT + "sval_slide_page.html";

const panel = () => document.getElementById("sval-panel-container");
const sidebar = () => document.getElementById("sidebar-box");
const area = () => document.getElementById("tabbrowser-tabbox");
const frame = () =>
  gBrowser.selectedBrowser.closest(".browserSidebarContainer");

/** Waits for every box and the page to stop moving. */
async function atRest() {
  await TestUtils.waitForCondition(
    () =>
      !panel().hasAttribute("sval-sliding") &&
      !sidebar().hasAttribute("sval-sliding"),
    "the slide ending"
  );
  await within(
    Promise.all(
      [
        ...panel().getAnimations(),
        ...sidebar().getAnimations(),
        ...area().getAnimations(),
        ...document.getElementById("tabbrowser-tabpanels").getAnimations(),
      ].map(a => a.finished)
    ),
    10_000,
    "the boxes and the page coming to rest"
  );
  await TestUtils.waitForCondition(
    () => !area().hasAttribute("sval-viewport"),
    "the page painted at its new width"
  );
}

/** Starts counting the resizes the selected page hears. */
async function countResizes() {
  await SpecialPowers.spawn(gBrowser.selectedBrowser, [], () => {
    const page = content.wrappedJSObject;
    if (page.resizes === undefined) {
      content.addEventListener("resize", () => {
        page.resizes++;
      });
    }
    page.resizes = 0;
  });
}

/**
 * @returns {Promise<{resizes: number, width: number}>} what the selected
 *   page has heard, and its width now.
 */
function heard() {
  return SpecialPowers.spawn(gBrowser.selectedBrowser, [], () => ({
    resizes: content.wrappedJSObject.resizes,
    width: content.innerWidth,
  }));
}

/** Toggles the panel and waits for the page to hear its new width. */
async function togglePanel() {
  SvalPanel.toggleVisible();
  await atRest();
  await TestUtils.waitForCondition(
    async () => (await heard()).resizes > 0,
    "the page hearing its new width"
  );
}

/**
 * Puts the panel on `side` until the task ends.
 *
 * @param {"left"|"right"} side
 */
async function placePanel(side) {
  const settings = SvalPanel.settings;
  const original = settings.placement;
  settings.placement = side;
  SvalPanel._applyPlacement();
  await TestUtils.waitForTick();
  atTaskEnd(async () => {
    settings.placement = original;
    SvalPanel._applyPlacement();
    await TestUtils.waitForTick();
  });
}

/**
 * Starts `act` and waits for the slide it starts to be under way, with the
 * page and its area moving.
 *
 * @param {Element} box
 * @param {Function} act
 */
async function midSlide(box, act) {
  act();
  await TestUtils.waitForCondition(
    () =>
      box.hasAttribute("sval-sliding") &&
      box.getAnimations().some(a => a.transitionProperty === "transform"),
    "the slide under way"
  );
}

add_task(async function a_slide_lays_the_page_out_once() {
  await openPage(SLIDE_PAGE);
  await countResizes();
  await togglePanel();
  Assert.equal((await heard()).resizes, 1, "hiding resizes the page once");
  await countResizes();
  await togglePanel();
  Assert.equal((await heard()).resizes, 1, "and showing once");
});

add_task(async function the_page_stands_still_beside_a_box_on_its_right() {
  await openPage(SLIDE_PAGE);
  await placePanel("right");
  const left = frame().getBoundingClientRect().left;
  await midSlide(panel(), () => SvalPanel.toggleVisible());
  Assert.ok(area().hasAttribute("sval-edge"), "the area's edge moves");
  sameLength(
    frame().getBoundingClientRect().left,
    left,
    "while the page stands where it was"
  );
  await atRest();
  sameLength(
    frame().getBoundingClientRect().left,
    left,
    "and where it comes to rest"
  );
  await midSlide(panel(), () => SvalPanel.toggleVisible());
  sameLength(
    frame().getBoundingClientRect().left,
    left,
    "as the panel comes back"
  );
  await atRest();
});

add_task(async function history_on_the_right_leaves_the_page_still() {
  await openPage(SLIDE_PAGE);
  const left = frame().getBoundingClientRect().left;
  await midSlide(sidebar(), () => SidebarController.show("viewHistorySidebar"));
  sameLength(
    frame().getBoundingClientRect().left,
    left,
    "the page stands still as History slides in"
  );
  await atRest();
  await midSlide(sidebar(), () => SidebarController.hide());
  sameLength(
    frame().getBoundingClientRect().left,
    left,
    "and as it slides out"
  );
  await TestUtils.waitForCondition(
    () => !SidebarController.isOpen,
    "History closing"
  );
  await atRest();
});

add_task(async function the_viewport_takes_the_color_at_the_page_edge() {
  await openPage(SLIDE_PAGE);
  await midSlide(panel(), () => SvalPanel.toggleVisible());
  Assert.equal(
    area().style.getPropertyValue("--sval-viewport-bg"),
    "rgb(10, 200, 30)",
    "the column at the page's edge, over the root's own color"
  );
  await atRest();
  SvalPanel.toggleVisible();
  await atRest();
});

add_task(async function the_viewport_takes_the_home_pages_field() {
  await openPage("about:home");
  const field = await SpecialPowers.spawn(
    gBrowser.selectedBrowser,
    [],
    () =>
      content.getComputedStyle(content.document.documentElement).backgroundColor
  );
  await midSlide(sidebar(), () => SidebarController.show("viewHistorySidebar"));
  // The field's color computes to `color(srgb ...)`, and the viewport takes
  // it as `rgb()`, rounded to whole channels.
  const shown = InspectorUtils.colorToRGBA(
    area().style.getPropertyValue("--sval-viewport-bg")
  );
  const wanted = InspectorUtils.colorToRGBA(field);
  Assert.deepEqual(
    [shown.r, shown.g, shown.b],
    [wanted.r, wanted.g, wanted.b].map(Math.round),
    "the home page's field, where History slides in beside it"
  );
  Assert.ok(
    area().hasAttribute("sval-field"),
    "the room beside the page paints the home page's field"
  );
  Assert.ok(
    area().hasAttribute("sval-field"),
    "the room beside the page paints the home page's field"
  );
  await atRest();
  SidebarController.hide();
  await TestUtils.waitForCondition(
    () => !SidebarController.isOpen,
    "History closing"
  );
  await atRest();
});

add_task(async function the_scrollbar_is_out_of_sight_while_the_page_moves() {
  await openPage(SLIDE_PAGE);
  await midSlide(panel(), () => SvalPanel.toggleVisible());
  Assert.notEqual(
    getComputedStyle(frame()).clipPath,
    "none",
    "the page's scrollbar is cut off as it moves"
  );
  await atRest();
  Assert.equal(
    getComputedStyle(frame()).clipPath,
    "none",
    "and back once the page is at rest"
  );
  SvalPanel.toggleVisible();
  await atRest();
});
