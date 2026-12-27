/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * How a popover that grows from its button comes and goes (messages spec
 * §9.4, `SvalStem`'s `growOut` and `shrink`). It opens out of the button, its
 * neck first, from its first opening on, and goes back into the button
 * whatever closes it. A press on what it has not yet uncovered lands all the
 * same.
 * Where motion is reduced, and anywhere but macOS, it neither grows nor
 * shrinks, and a permission prompt never does.
 */

const { SvalMenu } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenu.sys.mjs"
);
const { SvalPopover } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPopover.sys.mjs"
);

/** Where `sval-stem.css` draws no stem inside the popup. */
const NO_STEM = window.matchMedia(
  "(forced-colors) or ((-moz-platform: linux) and (not (-moz-gtk-csd-transparency-available)))"
).matches;

/** Where a popover opens and closes in place (`SvalStem`'s `MOVES`). */
const STAYS_PUT = NO_STEM || AppConstants.platform !== "macosx";

/** Where Gecko hides every popup at once (`IntID::PanelAnimations`). */
const CLOSES_AT_ONCE = !window.matchMedia("(-moz-panel-animations)").matches;

add_setup(failOnConsoleErrors);

/** @returns {Element} A header button for a popover to grow from. */
function anchor() {
  return document.getElementById("unified-extensions-button");
}

/** @returns {object} A popover with 200px of content, made afresh. */
function popover() {
  const handle = SvalPopover.create(document, {
    label: "Test",
    stem: { hang: true },
  });
  const body = document.createElementNS("http://www.w3.org/1999/xhtml", "div");
  body.style.cssText = "width: 300px; height: 200px;";
  handle.popup.append(body);
  atTaskEnd(() => {
    handle.popup.hidePopup();
    handle.popup.remove();
  });
  return handle;
}

/**
 * Records the body's size each time the popover draws it, until `done`.
 *
 * @param {Element} popup
 * @param {Function} done
 * @param {string} what
 * @returns {Promise<{width: number, height: number}[]>}
 */
async function sizesUntil(popup, done, what) {
  const sizes = [];
  const size = name =>
    parseFloat(popup.style.getPropertyValue(`--sval-stem-body-${name}`)) || 0;
  const finished = Promise.withResolvers();
  const observer = new MutationObserver(() => {
    if (popup.hasAttribute("sval-stem-growing")) {
      sizes.push({ width: size("width"), height: size("height") });
    }
    if (done()) {
      finished.resolve();
    }
  });
  observer.observe(popup, { attributes: true });
  try {
    if (!done()) {
      await within(finished.promise, 10_000, what);
    }
  } finally {
    observer.disconnect();
  }
  return sizes;
}

/**
 * @param {number[]} values
 * @returns {boolean} whether none is less than the one before it.
 */
function neverShrinks(values) {
  return values.every((value, i) => !i || value >= values[i - 1] - 0.01);
}

/**
 * Opens `handle` and waits for it to have grown.
 *
 * @param {object} handle
 * @returns {Promise<{width: number, height: number}[]>} Its sizes on the way.
 */
async function open(handle) {
  const { popup } = handle;
  handle.openFrom(anchor());
  const sizes = await sizesUntil(
    popup,
    () => popup.state === "open" && (NO_STEM || stemAtRest(popup)),
    "the popover opening"
  );
  return sizes;
}

add_task(async function it_grows_out_of_its_button_from_the_first_opening() {
  if (STAYS_PUT) {
    Assert.ok(true, "nothing moves here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  const { popup } = handle;
  for (const when of ["first", "second"]) {
    const sizes = await open(handle);
    Assert.equal(
      getComputedStyle(popup.firstElementChild).getPropertyValue(
        "--sval-stem-body-width"
      ),
      "",
      "what changes on every frame restyles nothing the popover holds"
    );
    const content = popup.shadowRoot
      .querySelector('[part~="content"]')
      .getBoundingClientRect();
    const face = document
      .querySelector("[sval-stem-anchor]")
      .getBoundingClientRect();
    Assert.greater(sizes.length, 2, `the ${when} opening takes some frames`);
    Assert.lessOrEqual(
      sizes[0].width,
      face.width + 1,
      "it starts no wider than its button"
    );
    Assert.less(sizes[0].height, content.height / 2, "and short");
    Assert.ok(neverShrinks(sizes.map(s => s.width)), "it only widens");
    Assert.ok(neverShrinks(sizes.map(s => s.height)), "and only lengthens");
    Assert.ok(
      sizes.some(s => s.width < content.width * 0.9),
      "it is seen on the way"
    );
    sameLength(
      parseFloat(popup.style.getPropertyValue("--sval-stem-body-width")),
      content.width,
      "it ends as wide as its content"
    );
    sameLength(
      parseFloat(popup.style.getPropertyValue("--sval-stem-body-height")),
      content.height,
      "and as tall"
    );
    Assert.equal(
      getComputedStyle(popup.shadowRoot.querySelector('[part~="content"]'))
        .clipPath,
      "none",
      "with nothing of its content cut off"
    );
    handle.close();
    await TestUtils.waitForCondition(
      () => popup.state === "closed",
      "the popover closing"
    );
    Assert.ok(
      !anchor().hasAttribute("sval-stem"),
      "and its button is its own again"
    );
  }
});

add_task(async function dismissed_it_goes_back_into_its_button() {
  if (STAYS_PUT) {
    Assert.ok(true, "nothing moves here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  const { popup } = handle;
  await open(handle);
  await keyOn(popup, "KEY_Escape", "the popover");
  if (CLOSES_AT_ONCE) {
    Assert.equal(popup.state, "closed", "Gecko hides it at once here");
  } else {
    Assert.equal(popup.state, "hiding", "it stays to be seen going");
    const sizes = await sizesUntil(
      popup,
      () => popup.state === "closed",
      "the popover closing"
    );
    Assert.greater(sizes.length, 1, "it takes some frames");
    Assert.ok(
      neverShrinks(sizes.map(s => -s.width)) &&
        neverShrinks(sizes.map(s => -s.height)),
      "it only shrinks"
    );
  }
  for (const name of [
    "sval-stem",
    "sval-stem-growing",
    "sval-stem-shrinking",
    "sval-stem-moves",
    "animate",
  ]) {
    Assert.ok(!popup.hasAttribute(name), `closed, it carries no ${name}`);
  }
  Assert.ok(
    !document.querySelector("[sval-stem-anchor], [sval-stem-copied]"),
    "and its button is its own again"
  );
  const again = await open(handle);
  Assert.greater(again.length, 2, "it grows again the next time");
});

add_task(async function anything_that_closes_it_sends_it_back() {
  if (STAYS_PUT || CLOSES_AT_ONCE) {
    Assert.ok(true, "nothing is seen closing here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  let ran = null;
  const menu = SvalMenu.create(document, {
    stem: { hang: true },
    items: [{ id: "one", label: "One" }],
    onCommand: () => {
      ran = menu.popup.state;
    },
  });
  atTaskEnd(() => menu.popup.remove());
  const closes = async (popup, close, what) => {
    // macOS blinks a chosen item before its menu starts to close.
    const hiding = BrowserTestUtils.waitForEvent(popup, "popuphiding");
    await close();
    await within(hiding, 10_000, `${what}: it starts to close`);
    Assert.equal(popup.state, "hiding", `${what}: it stays to be seen going`);
    const sizes = await sizesUntil(
      popup,
      () => popup.state === "closed",
      `${what}: closing`
    );
    Assert.greater(sizes.length, 1, `${what}: it takes some frames`);
  };

  const handle = popover();
  await open(handle);
  await closes(handle.popup, () => handle.close(), "closed by code");
  await open(handle);
  await closes(
    handle.popup,
    () => clickOn(anchor(), "its button"),
    "a press on its button"
  );
  await open(menu);
  await closes(
    menu.popup,
    () => menu.popup.activateItem(menu.item("one")),
    "an item chosen"
  );
  Assert.equal(ran, "hiding", "what was chosen runs without waiting for it");
});

add_task(async function opened_again_as_it_closes_it_comes_back() {
  if (STAYS_PUT || CLOSES_AT_ONCE) {
    Assert.ok(true, "nothing is seen closing here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  await open(handle);
  handle.close();
  Assert.equal(handle.popup.state, "hiding", "it is closing");
  await open(handle);
  Assert.equal(handle.popup.state, "open", "and it opens again");

  handle.close();
  handle.openFrom(anchor());
  handle.close();
  await TestUtils.waitForCondition(
    () => handle.popup.state === "closed",
    "closed last, it stays closed"
  );
});

add_task(async function keys_typed_as_it_closes_go_where_the_focus_is() {
  if (STAYS_PUT || CLOSES_AT_ONCE) {
    Assert.ok(true, "nothing is seen closing here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const field = document.createElementNS(
    "http://www.w3.org/1999/xhtml",
    "input"
  );
  document.documentElement.append(field);
  const menu = SvalMenu.create(document, {
    stem: { hang: true },
    items: [{ id: "one", label: "One" }],
    onCommand: () => field.focus(),
  });
  atTaskEnd(() => {
    field.remove();
    menu.popup.remove();
  });
  await open(menu);
  menu.popup.activateItem(menu.item("one"));
  await keyOn(field, "a", "the field the item chosen focuses");
  Assert.equal(menu.popup.state, "hiding", "the menu is still closing");
  Assert.equal(field.value, "a", "and the key goes to the field");
});

add_task(async function removed_as_it_closes_it_lets_its_button_go() {
  if (STAYS_PUT || CLOSES_AT_ONCE) {
    Assert.ok(true, "nothing is seen closing here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  await open(handle);
  handle.close();
  Assert.equal(handle.popup.state, "hiding", "it is closing");
  handle.popup.remove();
  await TestUtils.waitForCondition(
    () =>
      !anchor().hasAttribute("sval-stem") &&
      !document.querySelector("[sval-stem-anchor], [sval-stem-copied]"),
    "its button is its own again"
  );
});

add_task(async function dismissed_partway_it_turns_back_from_there() {
  if (STAYS_PUT || CLOSES_AT_ONCE) {
    Assert.ok(true, "nothing is seen closing here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  const { popup } = handle;
  handle.openFrom(anchor());
  const width = () =>
    parseFloat(popup.style.getPropertyValue("--sval-stem-body-width")) || 0;
  const grown = await sizesUntil(
    popup,
    () => popup.state === "open" && width() > 100,
    "the popover partway open"
  );
  Assert.ok(popup.hasAttribute("sval-stem-growing"), "it is still growing");
  const reached = width();
  Assert.greater(grown.length, 0, "it was seen growing");
  await keyOn(popup, "KEY_Escape", "the popover");
  const sizes = await sizesUntil(
    popup,
    () => popup.state === "closed",
    "the popover closing"
  );
  Assert.ok(
    sizes.every(s => s.width <= reached + 0.01),
    "it goes back from as far as it had come"
  );
});

add_task(async function a_press_before_it_has_grown_lands() {
  if (STAYS_PUT) {
    Assert.ok(true, "nothing moves here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  const { popup } = handle;
  const button = document.createElementNS(
    "http://www.w3.org/1999/xhtml",
    "button"
  );
  button.textContent = "Press";
  button.style.marginTop = "150px";
  popup.firstElementChild.append(button);
  const heard = [];
  for (const type of ["mousedown", "click", "contextmenu"]) {
    button.addEventListener(type, event => {
      event.preventDefault();
      heard.push([type, event.button, event.shiftKey, event.detail]);
    });
  }
  for (const [what, press, expected] of [
    [
      "a click",
      { shiftKey: true },
      [
        ["mousedown", 0, true, 1],
        ["click", 0, true, 1],
      ],
    ],
    [
      "a right-click",
      { type: "contextmenu", button: 2 },
      [["contextmenu", 2, false, 1]],
    ],
  ]) {
    handle.openFrom(anchor());
    await sizesUntil(
      popup,
      () =>
        popup.state === "open" &&
        popup.hasAttribute("sval-stem-growing") &&
        !popup.hasAttribute("sval-stem-pending"),
      "the popover starting to grow"
    );
    heard.length = 0;
    EventUtils.synthesizeMouseAtCenter(button, press);
    Assert.deepEqual(heard, expected, `${what} reaches the button, once`);
    Assert.ok(stemAtRest(popup), "and the popover is whole");
    handle.close();
  }
});

add_task(async function reduced_motion_does_neither() {
  if (NO_STEM) {
    Assert.ok(true, "no stem is drawn here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 1]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  const sizes = await open(handle);
  Assert.equal(sizes.length, 0, "it opens at its full size");
  await keyOn(handle.popup, "KEY_Escape", "the popover");
  Assert.equal(handle.popup.state, "closed", "and closes at once");
});

add_task(async function off_macos_it_does_neither() {
  if (NO_STEM || AppConstants.platform === "macosx") {
    Assert.ok(true, "popovers move here, or have no stem");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const handle = popover();
  const sizes = await open(handle);
  Assert.equal(sizes.length, 0, "it opens at its full size");
  await keyOn(handle.popup, "KEY_Escape", "the popover");
  Assert.equal(handle.popup.state, "closed", "and closes at once");
});

add_task(async function a_permission_prompt_shows_its_buttons_at_once() {
  if (NO_STEM) {
    Assert.ok(true, "no stem is drawn here");
    return;
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const popup = PopupNotifications.panel;
  let grew = false;
  const observer = new MutationObserver(() => {
    grew ||= popup.hasAttribute("sval-stem-growing");
  });
  observer.observe(popup, { attributes: true });
  atTaskEnd(() => observer.disconnect());
  await BrowserTestUtils.withNewTab("https://example.com/", async browser => {
    const notification = PopupNotifications.show(
      browser,
      "sval-test-prompt",
      "A prompt",
      gUnifiedExtensions.getPopupAnchorID(browser, window),
      { label: "OK", accessKey: "O", callback() {} }
    );
    await within(
      TestUtils.waitForCondition(
        () => popup.state === "open" && stemAtRest(popup)
      ),
      5_000,
      "the prompt joined to its button"
    );
    const hidden = BrowserTestUtils.waitForEvent(popup, "popuphidden");
    notification.remove();
    await within(hidden, 5_000, "the prompt hiding");
  });
  Assert.ok(!grew, "the prompt never grew");
});
