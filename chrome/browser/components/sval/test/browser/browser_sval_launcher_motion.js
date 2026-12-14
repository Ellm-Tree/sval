/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_launcher_home_helpers.js */

/**
 * How the Launcher's cards come and go (launcher spec §6). The float springs
 * up and shrinks away whole, its list still in it, and one reopened partway
 * through its close comes back from where it is. The address bar's list and
 * Home's grow out of their field and back in, with their rows. Where motion
 * is reduced, each only fades. Each list opens at its first row, inside the
 * window or the page, and shades its foot over the rows past it.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_launcher_home_helpers.js",
  this
);

const FLOATING = "sval-launcher-floating";

add_setup(failOnConsoleErrors);

add_setup(function () {
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
  });
});

/**
 * The animations that bring the cards in and out: the float's on the field,
 * the docked list's on its card.
 *
 * @returns {Animation[]}
 */
function motion() {
  return [gURLBar, gURLBar.view.panel.card].flatMap(el => el.getAnimations());
}

/** Runs those out, and lets what waits for them finish. */
async function settle() {
  const running = motion();
  running.forEach(animation => animation.finish());
  await Promise.allSettled(running.map(animation => animation.finished));
  await TestUtils.waitForTick();
}

/** Holds those halfway. */
function holdHalfway() {
  for (const animation of motion()) {
    animation.pause();
    animation.currentTime = animation.effect.getComputedTiming().endTime / 2;
  }
}

/** Floats the Launcher on typed text, its opening done. */
async function floatWithRows() {
  document.getElementById("Browser:OpenLocation").doCommand();
  await TestUtils.waitForCondition(
    () => gURLBar.hasAttribute(FLOATING) && gURLBar.focused,
    "the Launcher floats"
  );
  await within(
    SvalLauncherTestUtils.search(window, "moon"),
    10_000,
    "the Launcher's list"
  );
  await settle();
}

add_task(async function the_float_leaves_whole_and_comes_back() {
  await BrowserTestUtils.withNewTab(PAGE, async () => {
    await floatWithRows();
    const { height } = gURLBar.getBoundingClientRect();

    await keyOn(gURLBar.inputField, "KEY_Escape", "the Launcher's field");
    Assert.ok(!SvalLauncherTestUtils.isOpen(window), "the list is closed");
    Assert.equal(
      document.activeElement,
      gBrowser.selectedBrowser,
      "the page has focus before the card is gone"
    );
    Assert.equal(gURLBar.offsetHeight, Math.round(height), "the card is whole");
    holdHalfway();
    const faded = Number(getComputedStyle(gURLBar).opacity);
    Assert.less(faded, 1, "the card fades");
    Assert.greater(faded, 0, "and is not gone yet");

    document.getElementById("Browser:OpenLocation").doCommand();
    Assert.less(
      Number(getComputedStyle(gURLBar).opacity),
      1,
      "reopened, it comes back from where it was"
    );
    await TestUtils.waitForCondition(
      () => Number(getComputedStyle(gURLBar).opacity) === 1,
      "the card is back"
    );
    Assert.ok(gURLBar.hasAttribute(FLOATING), "and floats");
    Assert.ok(gURLBar.focused, "with the field focused");

    await keyOn(gURLBar.inputField, "KEY_Escape", "the Launcher's field");
    await TestUtils.waitForCondition(
      () => !gURLBar.hasAttribute(FLOATING),
      "the field returns to the toolbar"
    );
    Assert.ok(
      !gURLBar.view.panel.checkVisibility(),
      "with no list left under the pill"
    );
  });
});

add_task(async function the_docked_list_grows_out_of_the_pill() {
  await BrowserTestUtils.withNewTab(PAGE, async () => {
    gURLBar.focus();
    await within(
      SvalLauncherTestUtils.search(window, "moon"),
      10_000,
      "the Launcher's list"
    );
    const { panel } = gURLBar.view;
    const card = SvalLauncherTestUtils.card(window);
    await settle();
    const open = panel.getBoundingClientRect();

    gURLBar.view.close();
    const leaving = card.getAnimations();
    Assert.ok(
      leaving.some(
        animation => animation.transitionProperty === "grid-template-rows"
      ),
      "the closing card shrinks"
    );
    holdHalfway();
    Assert.ok(panel.checkVisibility(), "the list still shows");
    const box = panel.getBoundingClientRect();
    for (const side of ["left", "top", "width"]) {
      sameLength(box[side], open[side], `its ${side} is as it was open`);
    }
    const { height } = card.getBoundingClientRect();
    Assert.less(height, open.height, "the card is shorter");
    Assert.greater(height, 0, "and not gone yet");
    Assert.equal(
      getComputedStyle(panel).pointerEvents,
      "none",
      "a click reaches the page through it"
    );
    await settle();
    Assert.ok(!panel.checkVisibility(), "then the list is gone");
  });
});

add_task(async function homes_list_grows_out_of_its_field() {
  const { tab } = await homeTab();
  await typeInHomeField(tab.linkedBrowser, "moon");
  await TestUtils.waitForCondition(
    async () => !(await homeList(tab.linkedBrowser)).hidden,
    "Home's field lists what it finds"
  );
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const doc = content.document;
    const card = doc.querySelector(".suggestions-card");
    const list = doc.querySelector(".suggestions");
    const all = () =>
      doc.querySelector(".search").getAnimations({ subtree: true });
    all().forEach(animation => animation.finish());
    const open = card.getBoundingClientRect();

    doc.querySelector(".search input").blur();
    Assert.ok(list.hidden, "the list is closed");
    for (const animation of all()) {
      animation.pause();
      animation.currentTime = animation.effect.getComputedTiming().endTime / 2;
    }
    const leaving = card.getBoundingClientRect();
    Assert.ok(card.checkVisibility(), "its card still shows");
    Assert.greater(list.children.length, 0, "with its rows in it");
    Assert.less(leaving.height, open.height, "on its way in");
    all().forEach(animation => animation.finish());
    await ContentTaskUtils.waitForCondition(
      () => !card.checkVisibility(),
      "then the card is gone"
    );
    Assert.equal(list.children.length, 0, "and its rows with it");
  });
});

add_task(async function reduced_motion_only_fades() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 1]] });
  await BrowserTestUtils.withNewTab(PAGE, async () => {
    gURLBar.focus();
    await within(
      SvalLauncherTestUtils.search(window, "moon"),
      10_000,
      "the Launcher's list"
    );
    await settle();
    const card = SvalLauncherTestUtils.card(window);
    gURLBar.view.close();
    Assert.deepEqual(
      card.getAnimations().map(animation => animation.transitionProperty),
      ["opacity"],
      "the docked card only fades"
    );
    await settle();

    await floatWithRows();
    await keyOn(gURLBar.inputField, "KEY_Escape", "the Launcher's field");
    holdHalfway();
    const style = getComputedStyle(gURLBar);
    Assert.equal(style.transform, "none", "the float does not move");
    Assert.less(Number(style.opacity), 1, "and fades");
    await settle();
    await TestUtils.waitForCondition(
      () => !gURLBar.hasAttribute(FLOATING),
      "the field returns to the toolbar"
    );
  });
  await SpecialPowers.popPrefEnv();
});

/** Pages whose rows overflow a short window's list. */
async function visitPages() {
  const titles = ["one", "two", "three", "four", "five", "six", "seven"];
  await PlacesTestUtils.addVisits(
    titles.map(title => ({
      uri: `https://example.com/moon-${title}`,
      title: `moon ${title}`,
    }))
  );
}

add_task(async function a_long_list_opens_at_its_top_inside_the_window() {
  await PlacesUtils.history.clear();
  await visitPages();
  await moveWindowOnScreen(window);
  const { outerWidth, outerHeight } = window;
  await resizeWindow(window, 900, 400);
  atTaskEnd(async () => {
    await resizeWindow(window, outerWidth, outerHeight);
    await PlacesUtils.history.clear();
  });
  await BrowserTestUtils.withNewTab(PAGE, async () => {
    const list = gURLBar.view.panel.querySelector("sval-launcher-list");
    const { foot, top } = gURLBar.view.panel;
    for (const when of ["first", "again"]) {
      await floatWithRows();
      Assert.greater(list.scrollHeight, list.clientHeight, "the list scrolls");
      Assert.equal(list.scrollTop, 0, `opened ${when}, it is at its top`);
      Assert.less(
        gURLBar.getBoundingClientRect().bottom,
        window.innerHeight,
        "the card ends inside the window"
      );
      await TestUtils.waitForCondition(
        () =>
          foot.hasAttribute("sval-over-rows") &&
          !top.hasAttribute("sval-over-rows"),
        "the foot alone is shaded"
      );
      list.scrollTop = list.scrollHeight;
      await TestUtils.waitForCondition(
        () =>
          !foot.hasAttribute("sval-over-rows") &&
          top.hasAttribute("sval-over-rows"),
        "scrolled to its end, the top alone is"
      );
      await keyOn(gURLBar.inputField, "KEY_Escape", "the Launcher's field");
      await settle();
      await TestUtils.waitForCondition(
        () => !gURLBar.hasAttribute(FLOATING),
        "the field returns to the toolbar"
      );
    }
  });

  // The window's own chrome takes a different height on each platform, and a
  // page much shorter than this has no room for two rows under its field.
  const { tab } = await homeTab();
  const chromeHeight = window.outerHeight - tab.linkedBrowser.clientHeight;
  await resizeWindow(window, 900, chromeHeight + 540);
  for (const [when, text] of [
    ["first", "moon"],
    ["again", "moo"],
  ]) {
    await typeInHomeField(tab.linkedBrowser, text);
    await TestUtils.waitForCondition(
      async () => (await homeList(tab.linkedBrowser)).items.length > 4,
      "Home's field lists the pages"
    );
    await SpecialPowers.spawn(tab.linkedBrowser, [when], async time => {
      const doc = content.document;
      const card = doc.querySelector(".suggestions-card");
      const list = doc.querySelector(".suggestions");
      const foot = doc.querySelector(".sval-launcher-foot");
      card.getAnimations().forEach(animation => animation.finish());
      Assert.equal(list.scrollTop, 0, `Home's, opened ${time}, is at its top`);
      Assert.greater(list.scrollHeight, list.clientHeight, "it scrolls");
      Assert.less(
        card.getBoundingClientRect().bottom,
        content.innerHeight,
        "its card ends inside the page"
      );
      Assert.ok(foot.hasAttribute("sval-over-rows"), "its foot is shaded");
      list.scrollTop = list.scrollHeight;
      await ContentTaskUtils.waitForCondition(
        () => !foot.hasAttribute("sval-over-rows"),
        "and is not over the last row"
      );
      doc.querySelector(".search input").blur();
    });
  }
});
