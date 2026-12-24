/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The find bar opens across the top of the page in the chrome's colour, and
 * the page's rounded corners under it show that colour too.
 */
add_task(async function the_pages_corners_under_the_find_bar_are_the_bars() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "https://example.com/browser/?find-bar"
    ),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  const shown = BrowserTestUtils.waitForEvent(findbar, "findbaropen");
  findbar.open();
  await within(shown, 10_000, "the find bar opening");
  atTaskEnd(() => findbar.close(true));

  const container = tab.linkedBrowser.closest(".browserContainer");
  const stack = tab.linkedBrowser.closest(".browserStack");
  Assert.notEqual(
    getComputedStyle(stack).borderStartStartRadius,
    "0px",
    "the page's top corners are rounded"
  );
  Assert.equal(
    getComputedStyle(container).backgroundColor,
    getComputedStyle(findbar).backgroundColor,
    "and what shows behind them is the bar's colour"
  );
});

/**
 * In a pane too narrow for one row, the options go under the field, and the
 * page and its edge start under them. Closed, the bar takes no room.
 */
add_task(async function a_narrow_bar_puts_its_options_on_a_second_row() {
  // The bar slides, and its places are read once it stands still.
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 1]] });
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "https://example.com/browser/?find-bar-narrow"
    ),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  const shown = BrowserTestUtils.waitForEvent(findbar, "findbaropen");
  findbar.open();
  await within(shown, 10_000, "the find bar opening");
  const pane = document.getElementById(tab.linkedPanel);
  const container = tab.linkedBrowser.closest(".browserContainer");
  atTaskEnd(() => {
    container.style.maxWidth = "";
    findbar.close(true);
  });

  const box = element => element.getBoundingClientRect();
  const edgeTop = () => parseFloat(getComputedStyle(pane, "::after").top);
  const options = ["highlight", "find-case-sensitive"].map(id =>
    findbar.getElement(id)
  );
  const field = findbar.getElement("findbar-field");
  const close = findbar.getElement("find-closebutton");

  container.style.maxWidth = "480px";
  for (const option of options) {
    Assert.ok(BrowserTestUtils.isVisible(option), `${option.label} shows`);
    Assert.greaterOrEqual(
      box(option).top,
      box(field).bottom,
      `${option.label} is under the field`
    );
    Assert.lessOrEqual(
      box(option).right,
      box(findbar).right,
      `${option.label} is inside the bar`
    );
  }
  Assert.less(
    box(close).top,
    box(field).bottom,
    "the close button stays beside the field"
  );
  Assert.greater(box(close).left, box(field).right, "at the row's end");
  Assert.equal(
    box(tab.linkedBrowser).top,
    box(findbar).bottom,
    "the page starts under both rows"
  );
  Assert.equal(
    edgeTop(),
    box(findbar).bottom - box(pane).top,
    "and so does its edge"
  );

  findbar.close(true);
  Assert.equal(box(findbar).height, 0, "a closed bar takes no room");
  Assert.equal(edgeTop(), 0, "and the page's edge is at its top again");
});

/** The field says that nothing matches, and drops the count. */
add_task(async function the_field_says_when_nothing_matches() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "data:text/html,<p>apple apple"
    ),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  await within(findbar.onFindCommand(), 10_000, "the find bar opening");
  atTaskEnd(() => findbar.close(true));
  const field = findbar.getElement("findbar-field");
  const count = findbar.getElement("found-matches");
  const status = findbar.getElement("find-status");

  EventUtils.sendString("apple");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(count),
    "the field counts the matches"
  );
  Assert.ok(field.contains(count), "inside its pill");
  Assert.ok(BrowserTestUtils.isHidden(status), "and says nothing else");

  EventUtils.sendString("zz");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(status),
    "the field says nothing matches"
  );
  Assert.ok(field.contains(status), "inside its pill");
  Assert.ok(BrowserTestUtils.isHidden(count), "in place of the count");
});

/** The clear button empties the field, ready to type, and then goes. */
add_task(async function the_clear_button_empties_the_field() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "data:text/html,<p>apple apple"
    ),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  await within(findbar.onFindCommand(), 10_000, "the find bar opening");
  atTaskEnd(() => findbar.close(true));
  const text = findbar._findField;
  const clear = findbar.getElement("find-clear");
  const count = findbar.getElement("found-matches");
  text.setUserInput("");
  Assert.ok(BrowserTestUtils.isHidden(clear), "an empty field has none");

  EventUtils.sendString("apple");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(count),
    "the field counts the matches"
  );
  Assert.ok(BrowserTestUtils.isVisible(clear), "a field with text has one");
  await clickOn(clear, "the clear button");
  await TestUtils.waitForCondition(() => !text.value, "the text is cleared");
  Assert.equal(document.activeElement, text, "the field has the focus");
  Assert.ok(BrowserTestUtils.isHidden(clear), "the button is gone");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isHidden(count),
    "and so is the count"
  );
});

/**
 * That the search went round the page's end is shown whole or left out, and
 * the text keeps its room beside it.
 */
add_task(async function the_notice_is_never_cut_off() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 1]] });
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "data:text/html,<p>apple"),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  await within(findbar.onFindCommand(), 10_000, "the find bar opening");
  const container = tab.linkedBrowser.closest(".browserContainer");
  atTaskEnd(() => {
    container.style.maxWidth = "";
    findbar.close(true);
  });
  const status = findbar.getElement("find-status");
  const field = findbar.getElement("findbar-field");
  const clear = findbar.getElement("find-clear");
  EventUtils.sendString("apple");
  await TestUtils.waitForCondition(
    () => !findbar.getElement("found-matches").hidden,
    "the field counts the match"
  );
  findbar.onFindAgainCommand(false);
  await TestUtils.waitForCondition(
    () => status.textContent,
    "the search going round the page's end"
  );

  Assert.ok(BrowserTestUtils.isVisible(status), "the field says so");
  const box = element => element.getBoundingClientRect();
  for (const width of [900, 535, 499, 420, 399, 330, 300, 200, 140]) {
    container.style.maxWidth = `${width}px`;
    const shown = BrowserTestUtils.isVisible(status);
    if (shown) {
      Assert.lessOrEqual(
        status.scrollWidth,
        status.clientWidth,
        `at ${width}px, it shows whole`
      );
      Assert.lessOrEqual(
        box(status).right,
        box(field).right,
        `at ${width}px, it is inside the field`
      );
    }
    Assert.greater(
      box(findbar._findField).width,
      box(clear).width,
      `at ${width}px, the text has room`
    );
  }
});

/**
 * The page slides at its full height and is resized once each way, and the
 * bar keeps its colour behind it until it is covered.
 */
add_task(async function the_page_is_resized_once_as_the_bar_slides() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "https://example.com/browser/?find-bar-slide"
    ),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  atTaskEnd(() => findbar.close(true));
  const page = tab.linkedBrowser;
  const container = page.closest(".browserContainer");
  const full = page.clientHeight;
  const heights = [];
  const observer = new ResizeObserver(() => heights.push(page.clientHeight));
  observer.observe(page);
  atTaskEnd(() => observer.disconnect());
  await TestUtils.waitForCondition(() => heights.length, "the first height");
  const slid = () =>
    TestUtils.waitForCondition(
      () => !findbar.hasAttribute("sval-sliding"),
      "the slide ending"
    );

  findbar.open();
  Assert.ok(findbar.hasAttribute("sval-sliding"), "opening slides");
  Assert.equal(page.clientHeight, full, "the page keeps its height");
  await slid();
  await TestUtils.waitForCondition(
    () => heights.at(-1) < full,
    "the page makes room for the bar"
  );
  Assert.equal(heights.length, 2, "in one step");

  findbar.close();
  Assert.ok(findbar.hasAttribute("sval-sliding"), "closing slides");
  Assert.ok(BrowserTestUtils.isVisible(findbar), "over a bar still there");
  Assert.equal(
    getComputedStyle(container).backgroundColor,
    getComputedStyle(findbar).backgroundColor,
    "in the bar's own colour"
  );
  await slid();
  Assert.ok(BrowserTestUtils.isHidden(findbar), "the bar is gone");
  await TestUtils.waitForCondition(
    () => heights.at(-1) == full,
    "the page takes its height back"
  );
  Assert.equal(heights.length, 3, "in one step");
});

/** A bar closed as it opens turns back from where it stands. */
add_task(async function a_slide_reverses_from_where_it_stands() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "https://example.com/browser/?find-bar-reverse"
    ),
    10_000,
    "a tab opening"
  );
  const findbar = await gBrowser.getFindBar(tab);
  atTaskEnd(() => findbar.close(true));
  findbar.open();
  for (const animation of findbar.getAnimations()) {
    animation.pause();
    animation.currentTime = animation.effect.getTiming().duration / 3;
  }
  const stood = getComputedStyle(findbar).opacity;
  Assert.greater(Number(stood), 0, "the bar is part of the way open");
  findbar.close();
  const [back] = findbar.getAnimations();
  Assert.equal(
    back.effect.getKeyframes()[0].opacity,
    stood,
    "closing starts there"
  );
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isHidden(findbar),
    "and ends closed"
  );
});
