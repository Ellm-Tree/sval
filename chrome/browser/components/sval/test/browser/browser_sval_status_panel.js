/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The status panel's tab (`sval-header.css`, status panel): in a see-through
 * window the tab paints no colour of its own, and the page, its backdrop and
 * the frame's edge are cut away in the tab's shape, on whichever corner the
 * tab stands. Screenshots' buttons, which hang from the page's top corner as
 * a tab of the same kind, are cut the same way. Over a split pane's footer the
 * tab wears the footer's fill, and nothing is cut for it.
 */

const panel = document.getElementById("statuspanel");
const label = document.getElementById("statuspanel-label");

function seeThrough() {
  const root = document.documentElement;
  root.setAttribute("data-sval-tint", "");
  root.setAttribute("data-sval-see-through", "");
  registerCleanupFunction(() => {
    root.removeAttribute("data-sval-tint");
    root.removeAttribute("data-sval-see-through");
  });
}

async function showLink() {
  XULBrowserWindow.setOverLink("https://example.com/a/long/address");
  await TestUtils.waitForCondition(
    () => !panel.hidden && !panel.hasAttribute("inactive"),
    "the status panel shows the link"
  );
}

async function hideLink() {
  XULBrowserWindow.setOverLink("", { hideStatusPanelImmediately: true });
  await TestUtils.waitForCondition(
    () => panel.hidden,
    "the status panel hides"
  );
}

/** Whether each element the tab cuts through has the cuts' outline. */
function cuts() {
  const pane = gBrowser.selectedBrowser.closest(".browserSidebarContainer");
  return [
    getComputedStyle(gBrowser.selectedBrowser),
    getComputedStyle(pane, "::after"),
    getComputedStyle(pane.querySelector(".browserContainer"), "::before"),
  ].map(({ clipPath }) => clipPath !== "none");
}

/**
 * Whether the page is cut away at a point in from its box's corner.
 *
 * @param {number} x From the far side where negative.
 * @param {number} y From the foot where negative.
 * @returns {boolean}
 */
function cutAt(x, y) {
  const page = gBrowser.selectedBrowser;
  const { width, height } = page.getBoundingClientRect();
  const probe = document.createElementNS("http://www.w3.org/1999/xhtml", "div");
  probe.style.cssText = `position: fixed; inset: 0 auto auto 0; width: ${width}px; height: ${height}px; z-index: 2147483647;`;
  probe.style.clipPath = getComputedStyle(page).clipPath;
  document.documentElement.append(probe);
  const hit = document.elementFromPoint(
    x < 0 ? width + x : x,
    y < 0 ? height + y : y
  );
  probe.remove();
  return hit !== probe;
}

/**
 * Whether the label's corner is cut from the page's foot.
 *
 * @param {boolean} far
 * @returns {boolean}
 */
const labelCut = far => cutAt(far ? -20 : 20, -10);

/** Whether the page is cut under Screenshots' buttons. */
const buttonsCut = () => cutAt(-20, 10);

add_setup(solidWindows);

// A status that clears leaves the panel `[inactive]` and never hidden: only
// a link's fade hides it, when the fade ends or is cancelled
// (`StatusPanel._onTransitionEnd`). It runs first, before a link's fade
// cancelled by the panel hiding can hide the panel mid-task.
add_task(async function a_tab_out_of_sight_leaves_the_page_whole() {
  seeThrough();
  XULBrowserWindow.setDefaultStatus("Done");
  registerCleanupFunction(() => XULBrowserWindow.setDefaultStatus(""));
  await waitForCondition(
    () => !panel.hidden && !panel.hasAttribute("inactive"),
    "the status panel shows the status"
  );
  Assert.deepEqual(cuts(), [true, true, true], "the tab is cut from the page");

  XULBrowserWindow.setDefaultStatus("");
  Assert.ok(panel.hasAttribute("inactive"), "the tab goes out of sight");
  await waitForCondition(
    () => !labelCut(false),
    "the cut falls below the page with the tab"
  );
  Assert.ok(!panel.hidden, "the panel stands out of sight without hiding");

  // The next task's window is a plain one.
  document.documentElement.removeAttribute("data-sval-see-through");
  document.documentElement.removeAttribute("data-sval-tint");
});

add_task(async function a_plain_kind_paints_the_tab_over_the_page() {
  await showLink();
  try {
    Assert.notEqual(
      getComputedStyle(label).backgroundColor,
      "rgba(0, 0, 0, 0)",
      "the tab wears the window's colour"
    );
    Assert.deepEqual(
      cuts(),
      [false, false, false],
      "nothing is cut from the page"
    );
  } finally {
    await hideLink();
  }
});

add_task(async function a_see_through_kindshows_itself_through_the_tab() {
  seeThrough();
  await showLink();
  try {
    Assert.equal(
      getComputedStyle(label).backgroundColor,
      "rgba(0, 0, 0, 0)",
      "the tab paints no colour of its own"
    );
    Assert.deepEqual(
      cuts(),
      [true, true, true],
      "the page, the frame's edge and the backdrop are cut in the tab's shape, beside the Markup tab's and Screenshots' (`sval-header.css`)"
    );
    await TestUtils.waitForCondition(
      () =>
        gBrowser.tabpanels.style.getPropertyValue("--sval-status-w") ===
        `${label.getBoundingClientRect().width}px`,
      "the cut is the label's width"
    );
    Assert.ok(!buttonsCut(), "nothing is cut for no buttons");
    await waitForCondition(
      () => labelCut(false) && !labelCut(true),
      "the label's cut stands in the page's near corner"
    );

    panel.setAttribute("mirror", "true");
    Assert.ok(
      labelCut(true) && !labelCut(false),
      "a mirrored tab's cut stands in the far corner"
    );
  } finally {
    await hideLink();
  }
  Assert.deepEqual(
    cuts(),
    [false, false, false],
    "a hidden tab leaves the page whole"
  );
});

/**
 * A solid window whose colour runs to a second one shows its gradient through
 * the tab, which no one colour of the tab's own could match.
 */
add_task(async function a_gradient_window_shows_itself_through_the_tab() {
  const shown = SvalPanel._tintArgs;
  atTaskEnd(() => SvalPanel._applyWindowTint(...shown));
  SvalPanel._applyWindowTint(
    { h: 275, c: 0.1, l: 0.25, to: { h: 275, c: 0.1, l: 0.55 } },
    0
  );
  Assert.ok(
    !document.documentElement.hasAttribute("data-sval-see-through"),
    "the window is solid"
  );
  await showLink();
  try {
    Assert.equal(
      getComputedStyle(label).backgroundColor,
      "rgba(0, 0, 0, 0)",
      "the tab paints no colour of its own"
    );
    await waitForCondition(() => labelCut(false), "the page is cut under it");
  } finally {
    await hideLink();
  }
});

/** All the way through its slide, a tab stands where its cut does. */
add_task(async function a_tab_and_its_cut_move_together() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  seeThrough();
  const page = gBrowser.selectedBrowser;
  const moving = () =>
    document
      .getAnimations()
      .filter(a => a.transitionProperty === "--sval-status-hole-drop");
  await showLink();
  try {
    // Held still, so each point of the slide is read however slow the run is.
    const slides = moving();
    Assert.greater(slides.length, 0, "the tab slides in");
    slides.forEach(slide => slide.pause());
    for (const share of [0, 0.25, 0.5, 0.75, 0.99]) {
      for (const slide of slides) {
        slide.currentTime = slide.effect.getComputedTiming().duration * share;
      }
      const tab = new DOMMatrix(getComputedStyle(label).transform).f;
      const cut = parseFloat(
        getComputedStyle(page).getPropertyValue("--sval-hole-d")
      );
      Assert.greater(tab, 0, `the tab is on its way at ${share}`);
      Assert.less(
        Math.abs(tab - cut),
        0.01,
        `the cut stands where the tab does at ${share}`
      );
    }
    slides.forEach(slide => slide.finish());
  } finally {
    await hideLink();
  }
  await SpecialPowers.popPrefEnv();
});

add_task(async function a_split_pane_s_tab_is_part_of_its_footer() {
  // Firefox notes the first split in a pref.
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  const other = await openPage(PAGE);
  const tab = await openPage(PAGE);
  gBrowser.addTabSplitView([tab, other]);
  // The split shows once the Workspace holds it.
  const footer = await TestUtils.waitForCondition(
    () =>
      gBrowser.getPanel(tab.linkedBrowser).querySelector("split-view-footer"),
    "the split showing"
  );
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(footer),
    "the pane shows its footer"
  );
  const look = element => {
    const { backgroundColor, backgroundImage, color } =
      getComputedStyle(element);
    return { backgroundColor, backgroundImage, color };
  };
  const { documentElement: root } = document;
  for (const seen of [false, true]) {
    root.toggleAttribute("data-sval-tint", seen);
    root.toggleAttribute("data-sval-see-through", seen);
    const kind = seen ? "a see-through window" : "a plain window";
    await showLink();
    try {
      Assert.ok(
        footer.parentNode.contains(panel),
        "the tab stands in the viewed pane"
      );
      Assert.deepEqual(
        look(label),
        look(footer),
        `in ${kind} the tab wears the footer's fill and ink`
      );
      Assert.equal(
        getComputedStyle(panel, "::before").content,
        "none",
        "with no curve above it"
      );
      Assert.deepEqual(
        cuts(),
        [false, false, false],
        "and nothing is cut from the page"
      );
      sameLength(
        panel.getBoundingClientRect().bottom,
        footer.getBoundingClientRect().top,
        "it stands on the footer"
      );
    } finally {
      await hideLink();
    }
  }

  tab.splitview.unsplitTabs();
  await TestUtils.waitForCondition(
    () => !tab.splitview && BrowserTestUtils.isHidden(footer),
    "the tab is separated"
  );
  // Separating writes the Workspace, and the window's redraw gives it its
  // own look again, which is solid in this file.
  await within(SvalPanel.observer.settled(), 10_000, "the separation written");
  await SvalPanel.refresh();
  root.setAttribute("data-sval-tint", "");
  root.setAttribute("data-sval-see-through", "");
  await showLink();
  try {
    Assert.deepEqual(
      cuts(),
      [true, true, true],
      "separated, the page is cut in the tab's shape again"
    );
    await waitForCondition(() => labelCut(false), "in the page's near corner");
    sameLength(
      panel.getBoundingClientRect().bottom,
      tab.linkedBrowser.getBoundingClientRect().bottom,
      "where the tab stands"
    );
  } finally {
    await hideLink();
  }
  root.removeAttribute("data-sval-tint");
  root.removeAttribute("data-sval-see-through");
  BrowserTestUtils.removeTab(other);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function screenshots_buttons_show_a_see_through_window() {
  const tab = await openPage(PAGE);
  const browser = tab.linkedBrowser;
  seeThrough();
  ScreenshotsUtils.start(browser, "Shortcut");
  const buttons = await waitForCondition(
    () => ScreenshotsUtils.panelForBrowser(browser),
    "the buttons' panel"
  );
  await waitForCondition(() => !buttons.hidden, "the buttons showing");
  try {
    Assert.equal(
      getComputedStyle(buttons).backgroundColor,
      "rgba(0, 0, 0, 0)",
      "the buttons' tab paints no colour of its own"
    );
    Assert.deepEqual(
      cuts(),
      [true, true, true],
      "the page, the frame's edge and the backdrop are cut in the tab's shape"
    );
    await waitForCondition(() => {
      const box = buttons.getBoundingClientRect();
      const style = gBrowser.tabpanels.style;
      return (
        style.getPropertyValue("--sval-shot-w") === `${box.width}px` &&
        style.getPropertyValue("--sval-shot-h") === `${box.height}px`
      );
    }, "the cut is the buttons' box");
    // The box grows as its buttons load.
    await waitForCondition(() => buttonsCut(), "the buttons' box is cut");
  } finally {
    ScreenshotsUtils.cancel(browser, "Escape");
    await waitForCondition(() => buttons.hidden, "the buttons hiding");
  }
  // The status panel may show the page's status in the same pane, and cut
  // its own tab.
  Assert.ok(
    !buttonsCut(),
    "hidden buttons leave the page whole where they stood"
  );
});
