/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * A Workspace switch moves as a page turns: the tab list of the Workspace
 * left slides out as the next one's slides in from the side it lies on in
 * the switcher's order, and the window's colour blends from one to the
 * other over the same time. Nothing of the switch stays drawn once it ends,
 * and under reduced motion nothing moves at all.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);

const { SWITCHER_PREF } = SvalPanelModel;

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

/** @returns {number} how far the tab list stands off its place, in px. */
function listOffset() {
  return new DOMMatrix(getComputedStyle(SvalPanel._els.page).transform).m41;
}

/**
 * Starts a switch to `id` and waits for the frame that first draws it.
 *
 * @param {string} id A Workspace id.
 * @returns {Promise<{done: Promise, slide: object}>} the switch's promise,
 *   and what the panel drew at that frame: the copy of the list left, the
 *   window's colour left, and where the tab list starts its slide from.
 */
async function switchUnderway(id) {
  const done = SvalWindowWorkspace.of(window).switchTo(id);
  await TestUtils.waitForCondition(
    () => SvalPanel._els.page.getAnimations().length,
    "the tab list starting to slide"
  );
  return {
    done,
    slide: {
      copy: document.querySelector(".sval-page-leaving"),
      from: slideStart().side,
      rows: drawnIds(),
    },
  };
}

/**
 * Gives the task's two Workspaces colours of their own, as made: orange
 * and blue, see-through.
 *
 * @param {object} engine
 * @param {string[]} workspaces
 */
async function colourWorkspaces(engine, [first, second]) {
  for (const [id, color] of [
    [first, "orange"],
    [second, "blue"],
  ]) {
    await engine.mutate({
      kind: "setAppearance",
      id,
      color,
      emoji: null,
      transparency: null,
    });
  }
  await SvalPanel.refresh();
}

/**
 * The colour the window shows where nothing but its own colour is drawn,
 * over white: between the toolbar's last button and the window's edge.
 *
 * @returns {Promise<number[]>} red, green and blue.
 */
async function panelColour() {
  const bar = document.getElementById("nav-bar").getBoundingClientRect();
  const bitmap = await window.browsingContext.currentWindowGlobal.drawSnapshot(
    new DOMRect(Math.round(bar.right - 2), Math.round(bar.top + 2), 1, 1),
    1,
    "white"
  );
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = 1;
  const context = canvas.getContext("2d");
  context.drawImage(bitmap, 0, 0);
  return [...context.getImageData(0, 0, 1, 1).data.slice(0, 3)];
}

/**
 * @param {number[]} a
 * @param {number[]} b
 * @returns {number} how far apart two colours are.
 */
function apart(a, b) {
  return Math.hypot(...a.map((v, i) => v - b[i]));
}

/**
 * Where the tab list stands on the first frame of its slide, against the
 * panel, read with the slide held there for the read.
 *
 * @returns {{side: number, rect: DOMRect}} `side` 1 for a list that comes
 *   in from the end, -1 from the start, and its box on that frame.
 */
function slideStart() {
  const tree = SvalPanel._els.tree;
  const [slide] = SvalPanel._els.page.getAnimations();
  const at = slide.currentTime;
  slide.pause();
  slide.currentTime = 0;
  const rect = tree.getBoundingClientRect();
  const panel = SvalPanel.container.getBoundingClientRect();
  slide.currentTime = at;
  slide.play();
  return {
    side: rect.left + rect.width / 2 > panel.left + panel.width / 2 ? 1 : -1,
    rect,
  };
}

/** @returns {boolean} whether anything of a switch is still drawn. */
function switchLeftovers() {
  return (
    !!document.querySelector(".sval-page-leaving") ||
    document.documentElement.hasAttribute("data-sval-blend") ||
    !!SvalPanel._els.page.getAnimations().length ||
    document.documentElement.hasAttribute("data-sval-switching")
  );
}

add_task(async function the_tab_list_turns_the_way_the_switcher_runs() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  const [first, , third] = ids.workspaces;
  const left = drawnIds();

  const forward = await switchUnderway(third);
  Assert.deepEqual(
    forward.slide.rows,
    [ids.tabs[2]],
    "the list that slides in is the Workspace switched to"
  );
  Assert.equal(
    forward.slide.from,
    1,
    "and it comes in from the end, where that Workspace lies"
  );
  const tree = SvalPanel._els.tree;
  Assert.ok(
    !tree.getAnimations().length && getComputedStyle(tree).transform === "none",
    "the tab list, which scrolls, moves only with its page, never itself"
  );
  const copy = forward.slide.copy;
  Assert.ok(copy, "the list left slides out beside it");
  Assert.deepEqual(
    [...copy.querySelectorAll(".sval-row:not(.sval-row-leaving)")].map(
      row => row.dataset.nodeId
    ),
    left,
    "showing the Workspace left"
  );
  Assert.ok(
    copy.inert && copy.getAttribute("aria-hidden") === "true",
    "where neither the pointer nor a screen reader can reach it"
  );
  Assert.ok(
    !copy.hasAttribute("id") && !copy.querySelector("[id]"),
    "and it repeats no element's id"
  );
  Assert.ok(
    await within(forward.done, 10_000, "the switch to the third"),
    "the switch goes ahead"
  );
  Assert.ok(!switchLeftovers(), "and nothing of the slide stays drawn");

  const back = await switchUnderway(first);
  Assert.equal(
    back.slide.from,
    -1,
    "going back, the list comes in from the start"
  );
  await within(back.done, 10_000, "the switch back to the first");
  Assert.ok(!switchLeftovers(), "and again nothing stays drawn");
});

add_task(async function a_swipe_turns_the_way_the_fingers_went() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  const [first, , third] = ids.workspaces;

  // From the first, a swipe back wraps round to the last Workspace, which
  // lies at the switcher's end.
  const done = SvalWindowWorkspace.of(window).switchTo(third, { step: -1 });
  await TestUtils.waitForCondition(
    () => SvalPanel._els.page.getAnimations().length,
    "the tab list starting to slide"
  );
  Assert.equal(
    slideStart().side,
    -1,
    "the list comes in from the side the swipe went"
  );
  await within(done, 10_000, "the swipe's switch");
  Assert.ok(first, "the first Workspace is still there");
});

add_task(async function the_windows_colour_passes_on_as_the_list_slides() {
  const { ids, engine } = await withSwitcherPanel();
  await colourWorkspaces(engine, ids.workspaces);
  const root = document.documentElement;

  const { done } = await switchUnderway(ids.workspaces[1]);
  Assert.ok(
    root.hasAttribute("data-sval-blend"),
    "the window paints a mix of the two colours"
  );
  const [blend] = root.getAnimations();
  const [move] = SvalPanel._els.page.getAnimations();
  Assert.deepEqual(
    blend.effect.getKeyframes().map(frame => frame["--sval-switch-mix"]),
    ["0%", "100%"],
    "from the colour left to the colour gone to"
  );
  Assert.deepEqual(
    [blend.effect.getTiming().duration, blend.effect.getTiming().easing],
    [move.effect.getTiming().duration, move.effect.getTiming().easing],
    "on the slide's own time and curve"
  );
  await within(done, 10_000, "the switch to the second");
  Assert.ok(!switchLeftovers(), "and paints its own once the switch ends");
});

add_task(async function nothing_moves_under_reduced_motion() {
  const { ids } = await withSwitcherPanel();
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 1]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const copies = [];
  const watch = new MutationObserver(records =>
    copies.push(
      ...records.flatMap(record =>
        [...record.addedNodes].filter(node =>
          node.classList?.contains("sval-page-leaving")
        )
      )
    )
  );
  watch.observe(SvalPanel._els.tree.parentNode, { childList: true });
  atTaskEnd(() => watch.disconnect());

  Assert.ok(
    await within(
      SvalWindowWorkspace.of(window).switchTo(ids.workspaces[1]),
      10_000,
      "the switch to the second"
    ),
    "the switch goes ahead"
  );
  Assert.deepEqual(drawnIds(), [ids.tabs[1]], "showing the second's tabs");
  Assert.equal(copies.length, 0, "with no list sliding out");
});

add_task(async function the_strips_fill_rests_under_the_workspace_shown() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  await SpecialPowers.pushPrefEnv({ set: [[SWITCHER_PREF, "strip"]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const strip = SvalPanel._els.strip;
  await TestUtils.waitForCondition(
    () => strip.checkVisibility(),
    "the strip showing"
  );
  const marker = strip.querySelector(".sval-strip-current");

  for (const id of [ids.workspaces[2], ids.workspaces[1]]) {
    await within(
      SvalWindowWorkspace.of(window).switchTo(id),
      10_000,
      "the switch"
    );
    await TestUtils.waitForCondition(
      () => !strip.getAnimations({ subtree: true }).length,
      "the strip coming to rest"
    );
    const item = strip.querySelector(
      `.sval-strip-item[data-workspace-id="${CSS.escape(id)}"]`
    );
    const fill = marker.getBoundingClientRect();
    const box = item.getBoundingClientRect();
    Assert.ok(marker.checkVisibility(), "the fill shows");
    sameLength(fill.left, box.left, "the fill starts where the item does");
    sameLength(fill.width, box.width, "and is as wide");
    sameLength(fill.height, box.height, "and as tall");
  }
});

add_task(async function the_tab_list_follows_the_fingers_and_springs_back() {
  const { ids } = await withSwitcherPanel();
  const [first] = ids.workspaces;
  const tree = SvalPanel._els.tree;

  fingers([10, 10]);
  sameLength(
    listOffset(),
    -20,
    "the list moves as far as the fingers, toward the start for the next"
  );
  const preview = document.querySelector(".sval-page-leaving");
  Assert.ok(preview, "the next Workspace's list comes in beside it");
  Assert.deepEqual(
    [...preview.querySelectorAll(".sval-row")].map(row => row.dataset.nodeId),
    [ids.tabs[1]],
    "showing that Workspace's tabs"
  );
  Assert.ok(
    preview.inert && preview.getAttribute("aria-hidden") === "true",
    "where neither the pointer nor a screen reader can reach them"
  );
  Assert.ok(!preview.querySelector("[id]"), "repeating no element's id");
  const panelRight = () => SvalPanel._els.root.getBoundingClientRect().right;
  sameLength(
    preview.getBoundingClientRect().left,
    panelRight() + listOffset(),
    "right behind the page the fingers move"
  );
  Assert.equal(
    getComputedStyle(tree).transform,
    "none",
    "the tab list moving only with its page"
  );
  fingers([5, 5], { start: false });
  sameLength(listOffset(), -30, "and goes on with them");
  sameLength(
    preview.getBoundingClientRect().left,
    panelRight() + listOffset(),
    "as the next one does"
  );
  fingers([-10], { start: false });
  sameLength(listOffset(), -20, "and back with them");

  // Fingers that lift short of a switch, at rest.
  await TestUtils.waitForCondition(
    () =>
      !SvalPanel._els.page.style.transform &&
      !SvalPanel._els.page.getAnimations().length,
    "the list going back once the fingers let go"
  );
  Assert.equal(listOffset(), 0, "the list rests in its place");
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    first,
    "with the window where it was"
  );
  await TestUtils.waitForCondition(
    () => !switchLeftovers(),
    "the next Workspace's list going back out"
  );
});

add_task(async function the_next_workspaces_colour_comes_in_with_the_fingers() {
  const { ids, engine } = await withSwitcherPanel();
  await colourWorkspaces(engine, ids.workspaces);
  const root = document.documentElement;
  const before = await panelColour();
  const width = SvalPanel._els.root.offsetWidth;
  const tenth = Math.round(width / 10);
  fingers(Array(9).fill(tenth));
  const mix = `${((9 * tenth) / width) * 100}%`;
  Assert.equal(
    root.style.getPropertyValue("--sval-switch-mix"),
    mix,
    "the window mixes in as much of the next colour as the fingers have " +
      "moved the page across the panel"
  );
  const dragged = await panelColour();

  fingers([tenth], { start: false, momentum: true });
  await TestUtils.waitForCondition(
    () => SvalPanel._els.page.getAnimations().length,
    "the flick switching"
  );
  const [blend] = root.getAnimations();
  Assert.equal(
    blend.effect.getKeyframes()[0]["--sval-switch-mix"],
    mix,
    "and the switch goes on from there"
  );
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the switch"
  );
  const after = await panelColour();
  Assert.less(
    apart(dragged, after),
    apart(dragged, before) / 3,
    "nine tenths of the way, the window shows the next colour far more " +
      "than the last"
  );
  Assert.ok(!switchLeftovers(), "with nothing left over the window");
});

add_task(async function fully_across_the_window_wears_the_next_colour() {
  const { ids, engine } = await withSwitcherPanel();
  const [first, second] = ids.workspaces;
  // A colour that runs to a second, turned, against one of its own: each
  // wears it as its own paint does, whatever the other's.
  for (const [id, color] of [
    [first, "orange"],
    [
      second,
      {
        h: 250,
        c: 0.12,
        l: 0.45,
        mode: "dark",
        to: { h: 150, c: 0.12, l: 0.55 },
        a: 90,
      },
    ],
  ]) {
    await engine.mutate({
      kind: "setAppearance",
      id,
      color,
      emoji: null,
      transparency: null,
    });
  }
  await SvalPanel.refresh();
  const root = document.documentElement;
  const width = SvalPanel._els.root.offsetWidth;
  const sixth = Math.ceil(width / 6);
  fingers(Array(6).fill(sixth));
  Assert.equal(
    root.style.getPropertyValue("--sval-switch-mix"),
    "100%",
    "the fingers have taken the page all the way across"
  );
  const across = await panelColour();
  const wornAcross = [
    "--sval-tint-field",
    "--sval-tint-strong",
    "--sval-tint-cluster",
  ].map(name => root.style.getPropertyValue(name));
  const inkAcross = root.getAttribute("data-sval-ink");
  fingers([sixth], { start: false, momentum: true });
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the switch"
  );
  Assert.ok(
    root.hasAttribute("data-sval-fade"),
    "the Workspace gone to runs to a second colour"
  );
  const after = await panelColour();
  Assert.deepEqual(
    wornAcross,
    ["--sval-tint-field", "--sval-tint-strong", "--sval-tint-cluster"].map(
      name => root.style.getPropertyValue(name)
    ),
    "its fields, text and buttons already wear the next Workspace's colours"
  );
  Assert.equal(
    inkAcross,
    root.getAttribute("data-sval-ink"),
    "on the side of the next Workspace's text"
  );
  Assert.less(
    apart(across, after),
    4,
    "the window wears the next Workspace's colour all the way across, as it " +
      "does once it shows it"
  );
});

add_task(async function a_flick_switches_on_from_where_the_fingers_left() {
  const { ids } = await withSwitcherPanel();
  const [, second] = ids.workspaces;
  const tree = SvalPanel._els.tree;

  fingers([15, 15]);
  const left = listOffset();
  Assert.less(
    -left,
    SvalPanel._els.root.offsetWidth / 3,
    "the fingers drag the list less than a third of the panel"
  );
  const preview = document.querySelector(".sval-page-leaving");
  fingers([20], { start: false, momentum: true });
  const [out] = SvalPanel._els.page.getAnimations();
  Assert.ok(out, "the page slides on the moment the fingers lift");
  // Where each stands as the slide starts, read with both held there.
  const held = [out, ...preview.getAnimations()];
  const times = held.map(animation => animation.currentTime);
  for (const animation of held) {
    animation.pause();
    animation.currentTime = 0;
  }
  const page = tree.getBoundingClientRect();
  const coming = preview.getBoundingClientRect();
  held.forEach((animation, i) => {
    animation.currentTime = times[i];
    animation.play();
  });
  sameLength(
    page.left -
      SvalPanel._els.root.getBoundingClientRect().left -
      tree.offsetLeft,
    left,
    "from where the fingers left it"
  );
  sameLength(
    coming.left,
    SvalPanel._els.root.getBoundingClientRect().right + left,
    "with the page switched to right behind it"
  );
  fingers([10, 10, 10], { start: false, momentum: true });
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the swipe's switch"
  );
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    second,
    "the swipe switched once, its momentum moving nothing more"
  );
  Assert.equal(listOffset(), 0, "and the list rests in its place");
  Assert.ok(!switchLeftovers(), "with nothing of the slide left");
});

add_task(async function a_long_drag_switches_as_the_fingers_rest() {
  const { ids } = await withSwitcherPanel();
  const [, second] = ids.workspaces;

  const step = Math.ceil(SvalPanel._els.root.offsetWidth / 3 / 4) + 1;
  fingers([step, step, step, step]);
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    ids.workspaces[0],
    "nothing switches while the fingers are down"
  );
  await TestUtils.waitForCondition(
    () => SvalPanel._els.page.getAnimations().length,
    "the switch starting once they let go"
  );
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the swipe's switch"
  );
  Assert.equal(SvalWindowWorkspace.of(window).id, second, "the drag switched");
});

/**
 * On Linux a swipe has no momentum, and the window says when the fingers
 * lift: the page slides on at once, with no rest to wait for.
 */
add_task(async function a_lift_lets_go_at_once() {
  const { ids } = await withSwitcherPanel();
  const [first, second] = ids.workspaces;
  const page = SvalPanel._els.page;
  const lift = () => Services.obs.notifyObservers(null, "sval-touchpad-lift");

  lift();
  Assert.equal(listOffset(), 0, "fingers that swiped nothing move nothing");

  fingers([15, 15]);
  Assert.less(
    -listOffset(),
    SvalPanel._els.root.offsetWidth / 3,
    "the fingers drag the list less than a third of the panel"
  );
  lift();
  Assert.ok(page.getAnimations().length, "a flicked page slides on at once");
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the flick's switch"
  );
  Assert.equal(SvalWindowWorkspace.of(window).id, second, "it switched");

  fingers([-15, -15]);
  // Fingers that rest before they lift flick nothing.
  const rested = window.performance.now() + 60;
  await TestUtils.waitForCondition(
    () => window.performance.now() > rested,
    "the fingers resting"
  );
  lift();
  await TestUtils.waitForCondition(
    () => listOffset() === 0,
    "a short drag goes back to its place"
  );
  Assert.equal(SvalWindowWorkspace.of(window).id, second, "and stays");
  Assert.notEqual(first, second);
  Assert.ok(!switchLeftovers(), "with nothing of the slide left");
});

add_task(async function a_swipe_while_the_page_settles_moves_nothing() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  const [, second] = ids.workspaces;

  fingers([15, 15]);
  fingers([20], { start: false, momentum: true });
  await TestUtils.waitForCondition(
    () => SvalPanel._els.page.getAnimations().length,
    "the flick's switch sliding"
  );
  fingers([15, 15, 15]);
  Assert.equal(
    document.querySelectorAll(".sval-page-leaving").length,
    1,
    "a swipe while it slides draws no page of its own over it"
  );
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the switch"
  );
  fingers([5], { start: false, momentum: true });
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    second,
    "and moves the window no further"
  );
  Assert.ok(!switchLeftovers(), "with nothing of either left");
});

add_task(
  async function a_page_dragged_back_across_halfway_wears_its_own_look() {
    const { ids, engine } = await withSwitcherPanel();
    await colourWorkspaces(engine, ids.workspaces);
    const root = document.documentElement;
    const own = () => [
      root.getAttribute("data-sval-ink"),
      root.style.getPropertyValue("--sval-tint"),
    ];
    const before = own();
    const width = SvalPanel._els.root.offsetWidth;
    const sixth = Math.ceil(width / 6);

    fingers([sixth, sixth, sixth, sixth]);
    Assert.notDeepEqual(
      own(),
      before,
      "past halfway the window wears the next Workspace's colours"
    );
    // Back across halfway, short of a third of the panel, and the fingers
    // rest there.
    fingers([-sixth, -sixth, -sixth], { start: false });
    Assert.deepEqual(
      own(),
      before,
      "back across halfway the window wears its own colours again"
    );
    await TestUtils.waitForCondition(
      () => !switchLeftovers() && !document.querySelector(".sval-page-leaving"),
      "the page back in its place once the fingers let go"
    );
    Assert.equal(
      SvalWindowWorkspace.of(window).id,
      ids.workspaces[0],
      "with the window where it was"
    );
    Assert.deepEqual(own(), before, "in its own colours");
  }
);

/**
 * A Workspace has one window, so a swipe passes over a Workspace another
 * window shows: the page the fingers drag in is the next one's, and the
 * switch lands there, leaving the other window where it is.
 */
add_task(async function a_swipe_passes_over_another_windows_workspace() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  const [, second, third] = ids.workspaces;
  const other = await tearOff(second);
  window.focus();
  await untilFocused(window, "this window taking focus back");

  const step = Math.ceil(SvalPanel._els.root.offsetWidth / 3 / 4) + 1;
  fingers([step, step]);
  const coming = Array.from(
    document.querySelectorAll(".sval-page-leaving .sval-row"),
    row => row.dataset.nodeId
  );
  Assert.ok(
    coming.includes(ids.tabs[2]) && !coming.includes(ids.tabs[1]),
    "the fingers drag in the third's page"
  );
  fingers([step, step], { start: false });
  await TestUtils.waitForCondition(
    () => SvalPanel._els.page.getAnimations().length,
    "the switch starting once they let go"
  );
  await within(
    SvalWindowWorkspace.of(window).switchesSettled(),
    10_000,
    "the swipe's switch"
  );
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    third,
    "the swipe lands on the third"
  );
  Assert.equal(
    SvalWindowWorkspace.of(other).id,
    second,
    "and the other window keeps the second"
  );
  await TestUtils.waitForCondition(
    () => !switchLeftovers(),
    "nothing of the swipe left"
  );
  Assert.equal(listOffset(), 0, "with the page in its place");
});
