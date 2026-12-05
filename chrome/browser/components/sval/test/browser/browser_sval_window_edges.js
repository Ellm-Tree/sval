/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * The window's margin: the chrome's colour between the window's edge and the
 * page's frame, twice the gap between the page and the panel beside it. On
 * macOS a press anywhere in it resizes the window from that edge, or both
 * ways near a corner (`SvalWindowEdges`), and it never covers the panel's
 * own edge or the window's buttons.
 */

const { EDGES_ID, directionOf } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWindowEdges.sys.mjs"
);
const { EDGE_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs"
);

const MARGIN = 12;
const GAP = 6;
const isMac = AppConstants.platform === "macosx";

const container = () => document.getElementById("sval-panel-container");

/**
 * @param {Window} win
 * @returns {DOMRect} the selected page's frame.
 */
function pageRect(win = window) {
  return win.gBrowser.selectedBrowser
    .closest(".browserSidebarContainer")
    .getBoundingClientRect();
}

/**
 * Waits for the panel and the page to stop sliding. A slide that settles
 * cancels the page's move, whose promise rejects then.
 *
 * @param {boolean} hidden Whether the panel is sliding out.
 */
async function atRest(hidden) {
  // A slide may wait a moment for the page's color before it starts
  // (`SvalSlide`), so the panel first takes the state it is sent to.
  await TestUtils.waitForCondition(
    () => container().hasAttribute("sval-collapsed") === hidden,
    `the panel ${hidden ? "hiding" : "showing"}`
  );
  // The page moves as what the tab box holds (`SvalSlide`, `push`).
  await within(
    Promise.allSettled(
      [
        ...container().getAnimations(),
        ...document
          .getElementById("tabbrowser-tabbox")
          .getAnimations({ subtree: true }),
      ].map(a => a.finished)
    ),
    10_000,
    "the panel and the page coming to rest"
  );
  await TestUtils.waitForCondition(
    () => !container().hasAttribute("sval-sliding"),
    "the slide ending"
  );
}

/**
 * Asserts the page's frame stands `MARGIN` from the window's edges at `sides`.
 *
 * @param {Window} win
 * @param {string[]} sides
 */
function assertMargins(win, sides) {
  const page = pageRect(win);
  const away = {
    left: page.left,
    right: win.innerWidth - page.right,
    bottom: win.innerHeight - page.bottom,
  };
  for (const side of sides) {
    Assert.lessOrEqual(
      Math.abs(away[side] - MARGIN),
      1,
      `the page stands the margin from the window's ${side} edge (${away[side]})`
    );
  }
}

/**
 * @param {DOMRect} a
 * @param {DOMRect} b
 * @returns {boolean} whether the two rects share any area.
 */
function overlap(a, b) {
  return (
    a.left < b.right && b.left < a.right && a.top < b.bottom && b.top < a.bottom
  );
}

/**
 * @param {Window} win
 * @returns {Element[]} the window's edges.
 */
function edgeParts(win = window) {
  return [...win.document.getElementById(EDGES_ID).children];
}

/**
 * @param {number} x
 * @param {number} y
 * @returns {string|undefined} the `data-edge` of the edge a press at `x`,
 *   `y` lands on.
 */
function edgeAt(x, y) {
  const hit = document.elementFromPoint(x, y);
  return hit?.classList.contains("sval-window-edge")
    ? hit.dataset.edge
    : undefined;
}

/**
 * Puts the window on the screen, and back where and as large as it was when
 * the task ends.
 */
async function keepWindowRect() {
  await moveWindowOnScreen();
  const was = {
    x: window.screenX,
    y: window.screenY,
    width: window.outerWidth,
    height: window.outerHeight,
    maximized: window.windowState === window.STATE_MAXIMIZED,
  };
  atTaskEnd(async () => {
    if (was.maximized) {
      window.maximize();
    } else {
      window.resizeTo(was.width, was.height);
      window.moveTo(was.x, was.y);
    }
    await TestUtils.waitForCondition(
      () =>
        window.outerWidth === was.width && window.outerHeight === was.height,
      "the window going back"
    );
  });
}

/** @returns {object} the window's edges on the screen. */
function windowRect() {
  return {
    left: window.screenX,
    top: window.screenY,
    right: window.screenX + window.outerWidth,
    bottom: window.screenY + window.outerHeight,
  };
}

add_task(async function the_margin_is_twice_the_panels_gap() {
  assertMargins(window, ["right", "bottom"]);
  const gap = pageRect().left - container().getBoundingClientRect().right;
  Assert.lessOrEqual(
    Math.abs(gap - GAP),
    1,
    `the page stands the gap from the panel beside it (${gap})`
  );
  const host = document.getElementById("sval-toolbar-host");
  Assert.equal(
    parseFloat(getComputedStyle(host).paddingInlineStart),
    MARGIN + 2,
    "the row's sets stand 2px inside the page's frame"
  );
});

add_task(async function a_hidden_panel_leaves_the_margin() {
  await keepWindowRect();
  const before = pageRect();
  SvalPanel.toggleVisible();
  Assert.lessOrEqual(
    Math.abs(pageRect().left - before.left),
    1,
    "the page holds its place as the panel lifts to slide out"
  );
  atTaskEnd(async () => {
    if (container().hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
    }
    await atRest(false);
    await TestUtils.waitForCondition(
      () => !container().hasAttribute("sval-overlay"),
      "the panel back in the layout"
    );
  });
  await atRest(true);
  assertMargins(window, ["left", "right", "bottom"]);
  if (isMac) {
    const strip = document.getElementById(EDGE_ID).getBoundingClientRect();
    Assert.equal(strip.width, MARGIN, "the panel's strip covers the margin");
    const hit = document.elementFromPoint(
      strip.left + 1,
      strip.top + strip.height / 2
    );
    Assert.equal(hit?.id, EDGE_ID, "and stands over the margin's edge");

    const was = windowRect();
    await dragBy(
      strip.left + strip.width / 2,
      strip.top + strip.height / 2,
      30,
      0,
      () => windowRect().left === was.left + 30
    );
    Assert.deepEqual(
      windowRect(),
      { ...was, left: was.left + 30 },
      "a drag of the strip resizes the window from its left edge"
    );
    Assert.ok(
      !container().hasAttribute("sval-reveal"),
      "and leaves the panel out"
    );
  }
  SvalPanel.toggleVisible();
  await atRest(false);
  await TestUtils.waitForCondition(
    () => !container().hasAttribute("sval-overlay"),
    "the panel back in the layout"
  );
  Assert.lessOrEqual(
    Math.abs(pageRect().left - before.left),
    1,
    "and the page is back where it stood"
  );
});

add_task(async function the_margin_resizes_from_each_edge_and_corner() {
  if (!isMac) {
    Assert.ok(
      !document.getElementById(EDGES_ID),
      "the system's own borders resize the window"
    );
    return;
  }
  const { innerWidth: w, innerHeight: h } = window;
  const mid = { x: w / 2, y: h / 2 };
  const presses = [
    [0, mid.y, "left"],
    [MARGIN - 1, mid.y, "left"],
    [w - 1, mid.y, "right"],
    [w - MARGIN, mid.y, "right"],
    [mid.x, h - 1, "bottom"],
    [mid.x, h - MARGIN, "bottom"],
    [0, 0, "top-left"],
    [MARGIN - 1, MARGIN - 1, "top-left"],
    [w - 1, 0, "top-right"],
    [0, h - 1, "bottom-left"],
    [2 * MARGIN - 1, h - 1, "bottom-left"],
    [0, h - 2 * MARGIN, "bottom-left"],
    [w - 1, h - 1, "bottom-right"],
    [w - 2 * MARGIN, h - 1, "bottom-right"],
    [w - 1, h - 2 * MARGIN, "bottom-right"],
  ];
  for (const [x, y, edge] of presses) {
    Assert.equal(edgeAt(x, y), edge, `a press at ${x},${y} takes ${edge}`);
  }
  for (const [x, y] of [
    [MARGIN, mid.y],
    [w - MARGIN - 1, mid.y],
    [mid.x, h - MARGIN - 1],
  ]) {
    Assert.equal(
      edgeAt(x, y),
      undefined,
      `a press at ${x},${y} is the window's`
    );
  }
  Assert.deepEqual(
    directionOf("top-left"),
    { x: -1, y: -1 },
    "the top left corner moves both edges it meets"
  );
  Assert.deepEqual(
    directionOf("bottom"),
    { x: 0, y: 1 },
    "the foot moves down"
  );

  const handle = container().querySelector(":scope > .sval-panel-resizer");
  const buttons = [
    ...document.querySelectorAll(".titlebar-buttonbox-container"),
  ].filter(el => el.checkVisibility());
  Assert.greater(buttons.length, 0, "the window's buttons show");
  const rowControls = [
    ...document.querySelectorAll("#sval-toolbar-host toolbarbutton"),
  ].filter(el => el.checkVisibility());
  Assert.greater(rowControls.length, 0, "the row's controls show");
  const panelControls = [
    ...container().querySelectorAll("button, toolbarbutton, .sval-row"),
  ].filter(el => el.checkVisibility());
  Assert.greater(panelControls.length, 0, "the panel's controls show");
  for (const part of edgeParts()) {
    const rect = part.getBoundingClientRect();
    Assert.ok(
      !overlap(rect, handle.getBoundingClientRect()),
      `${part.dataset.edge} leaves the panel's edge alone`
    );
    for (const box of buttons) {
      Assert.ok(
        !overlap(rect, box.getBoundingClientRect()),
        `${part.dataset.edge} leaves the window's buttons alone`
      );
    }
    Assert.ok(
      !overlap(rect, pageRect()),
      `${part.dataset.edge} stays off the page`
    );
    for (const control of [...rowControls, ...panelControls]) {
      Assert.ok(
        !overlap(rect, control.getBoundingClientRect()),
        `${part.dataset.edge} leaves ${control.className || control.localName} alone`
      );
    }
  }
});

/**
 * Presses at `x`, `y` in the window, drags by `dx`, `dy` and lets go, through
 * the platform.
 *
 * @param {number} x
 * @param {number} y
 * @param {number} dx
 * @param {number} dy
 * @param {Function} moved Whether the window has followed the drag, which
 *   the press takes from the page's own mouse events.
 */
async function dragBy(x, y, dx, dy, moved) {
  const from = {
    screenX: Math.round(window.mozInnerScreenX + x),
    screenY: Math.round(window.mozInnerScreenY + y),
  };
  const to = { screenX: from.screenX + dx, screenY: from.screenY + dy };
  const send = (type, at, heard) =>
    nativeMouse({
      type,
      target: document.documentElement,
      ...at,
      eventTargetToListen: window,
      eventTypeToWait: heard,
    });
  // The margin's parts are targets for the pointer alone, hidden from
  // accessibility (`SvalWindowEdges`), and the release that ends a drag makes
  // a click, which the accessibility checks take for a click on a control
  // with no accessible. The release waits for that click, so it lands while
  // the rule is off.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  try {
    await send("mousedown", from, "pointerdown");
    await send("mousemove", to, "pointermove");
    await TestUtils.waitForCondition(moved, "the window following the drag");
    await send("mouseup", to, "click");
  } finally {
    AccessibilityUtils.resetEnv();
  }
}

add_task(async function a_drag_in_the_margin_resizes_the_window() {
  if (!isMac) {
    return;
  }
  await keepWindowRect();
  const steps = [
    { edge: "right", x: w => w - GAP, y: (w, h) => h / 2, dx: -40, dy: 0 },
    { edge: "left", x: () => GAP, y: (w, h) => h / 2, dx: 40, dy: 0 },
    { edge: "bottom", x: w => w / 2, y: (w, h) => h - GAP, dx: 0, dy: -30 },
    {
      edge: "bottom-right",
      x: w => w - GAP,
      y: (w, h) => h - GAP,
      dx: -20,
      dy: -20,
    },
  ];
  for (const { edge, x, y, dx, dy } of steps) {
    const before = windowRect();
    const px = x(window.innerWidth, window.innerHeight);
    const py = y(window.innerWidth, window.innerHeight);
    Assert.equal(edgeAt(px, py), edge, `the press lands on ${edge}`);
    const { x: mx, y: my } = directionOf(edge);
    const want = {
      left: before.left + (mx < 0 ? dx : 0),
      top: before.top + (my < 0 ? dy : 0),
      right: before.right + (mx > 0 ? dx : 0),
      bottom: before.bottom + (my > 0 ? dy : 0),
    };
    await dragBy(px, py, dx, dy, () =>
      Object.entries(want).every(([k, v]) => windowRect()[k] === v)
    );
    Assert.deepEqual(
      windowRect(),
      want,
      `a drag of ${edge} moves that edge alone`
    );
  }
});

add_task(async function a_peeks_page_keeps_the_margin_on_every_side() {
  const opened = BrowserTestUtils.waitForNewWindow({
    url: BROWSER_NEW_TAB_URL,
  });
  const { SvalPeek } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
  );
  SvalPeek.openEmpty(window);
  const win = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing")
  );
  assertMargins(win, ["left", "right", "bottom"]);
  Assert.equal(
    !!win.document.getElementById(EDGES_ID),
    isMac,
    "the Peek's margin resizes it as the window's does"
  );
});
