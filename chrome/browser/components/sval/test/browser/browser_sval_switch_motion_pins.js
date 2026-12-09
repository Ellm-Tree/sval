/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * A swipe brings the next Workspace's page in with its pins, as tall as
 * that Workspace's pins row stands once the window shows it, so a
 * Workspace with more pins than the last moves nothing up or down as the
 * switch lands (`SvalPanelSlide`).
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

add_setup(pinsSetup);

/**
 * Sends a trackpad swipe's sideways travel over the middle of the panel,
 * marked as a real trackpad's are (`WheelEvent.isGestureStart`,
 * `isMomentum`).
 *
 * @param {number[]} deltas Each event's `deltaX`, in CSS pixels.
 * @param {object} [options]
 * @param {boolean} [options.start] Whether the first event starts a gesture.
 * @param {boolean} [options.momentum] Whether the events are momentum.
 */
function fingers(deltas, { start = true, momentum = false } = {}) {
  const utils = window.windowUtils;
  const rect = SvalPanel.container.getBoundingClientRect();
  deltas.forEach((deltaX, i) => {
    let flags = 0;
    if (start && i === 0) {
      flags |= utils.WHEEL_EVENT_STARTS_GESTURE;
    }
    if (momentum) {
      flags |= utils.WHEEL_EVENT_CAUSED_BY_MOMENTUM;
    }
    utils.sendWheelEvent(
      rect.left + rect.width / 2,
      rect.top + rect.height / 2,
      deltaX,
      0,
      0,
      WheelEvent.DOM_DELTA_PIXEL,
      0,
      0,
      0,
      flags
    );
  });
}

add_task(async function the_next_pages_pins_stand_as_they_will() {
  forgetFavorites();
  const { store, home, work } = pinsFixture;
  // One line of pins in Home and more than one in Work, at any width.
  const homePin = await pinFavorite(PAGE, "Home pin");
  await store.setPinScope(homePin, [home]);
  for (let i = 0; i < 9; i++) {
    const guid = await pinFavorite(`${PAGE2}?pin=${i}`, `Work pin ${i}`);
    await store.setPinScope(guid, [work]);
  }
  const pins = SvalPanel._els.pins;
  await TestUtils.waitForCondition(
    () => pins.querySelectorAll(".sval-pins-line").length === 1,
    "Home's pins on one line"
  );
  Assert.equal(SvalWindowWorkspace.of(window).id, home, "the window on Home");

  const tenth = Math.ceil(SvalPanel._els.root.offsetWidth / 10);
  fingers([tenth, tenth]);
  const preview = document.querySelector(".sval-page-leaving");
  Assert.ok(preview, "Work's page comes in beside Home's");
  const previewPins = preview.querySelector(".sval-pins");
  Assert.ok(previewPins?.checkVisibility(), "with Work's pins");
  const lines = previewPins.querySelectorAll(".sval-pins-line").length;
  Assert.greater(lines, 1, "on more lines than Home's");
  const previewList = preview.querySelector(".sval-tree");
  // Read in one turn, before the switch draws anything.
  const comingPins = previewPins.offsetHeight;
  const comingListTop = previewList.offsetTop + preview.offsetTop;

  fingers([tenth], { start: false, momentum: true });
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the switch to Work"
  );
  Assert.equal(SvalWindowWorkspace.of(window).id, work, "the swipe switched");
  Assert.equal(
    pins.querySelectorAll(".sval-pins-line").length,
    lines,
    "Work's pins stand on as many lines as its page showed"
  );
  sameLength(pins.offsetHeight, comingPins, "as tall as the page that came in");
  sameLength(
    SvalPanel._els.tree.offsetTop,
    comingListTop,
    "so its tabs start where the page that came in had them"
  );
  Assert.ok(
    !document.querySelector(".sval-page-leaving"),
    "with nothing of the slide left"
  );
  await showWorkspace(home);
});
