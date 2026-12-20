/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * A tab dragged from the Workspace panel and let go outside every window
 * leaves its Workspace and opens in a Peek at the pointer, with its page as
 * it was, whatever is under the pointer. Move to Peek, in the tab's menu,
 * moves it the same way. A drag let go inside a window
 * moves nothing, and the page goes on moving with the panel at once.
 * `browser_sval_split_row.js` covers a drop on the page.
 */

const { SvalPeek, isPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

const DRAG_PAGE = "https://example.com/browser/?drag-out";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Opens a tab on {@link DRAG_PAGE} in the workspace the window shows.
 *
 * @returns {Promise<{tab: object, id: string}>}
 */
async function openFiledTab() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, DRAG_PAGE),
    10_000,
    "a tab opening"
  );
  await pageReady(tab.linkedBrowser, DRAG_PAGE);
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  const id = SvalPanel.observer.nodeIdFor(tab);
  Assert.ok(id, "the tab is in the Workspace");
  return { tab, id };
}

/**
 * Drags tab `id`'s row and lets go at the screen point `x`, `y` with no
 * drop, as a drag over the desktop ends, through dispatched events that
 * share one `DataTransfer` as a real session's do.
 *
 * @param {string} id
 * @param {number} x
 * @param {number} y
 * @param {object} [options]
 * @param {boolean} [options.taken] Whether what it was dropped on took it.
 * @param {boolean} [options.back] Whether the drag came back over the window,
 *   which is all that says so on Wayland.
 */
function dragOutTo(id, x, y, { taken = false, back = false } = {}) {
  const row = SvalPanel._rowElementFor(id);
  const dataTransfer = new DataTransfer();
  const send = (type, init = {}) =>
    row.dispatchEvent(
      new DragEvent(type, {
        bubbles: true,
        cancelable: true,
        dataTransfer,
        ...init,
      })
    );
  send("dragstart");
  dragAt(window, "dragleave", dataTransfer, -10, 40);
  if (back) {
    dragAt(
      window,
      "dragover",
      dataTransfer,
      x - window.mozInnerScreenX,
      y - window.mozInnerScreenY
    );
  }
  if (taken) {
    dataTransfer.dropEffect = "move";
  }
  send("dragend", { screenX: x, screenY: y });
}

/** @returns {{x: number, y: number}} a screen point beside every window. */
function besideTheWindow() {
  const wins = [...Services.wm.getEnumerator("navigator:browser")];
  return {
    x: Math.max(...wins.map(win => win.screenX + win.outerWidth)) + 60,
    y: window.screenY + 60,
  };
}

add_task(async function a_tab_let_go_outside_every_window_opens_in_a_peek() {
  const { tab, id } = await openFiledTab();
  const { x, y } = besideTheWindow();
  const opened = BrowserTestUtils.waitForNewWindow();
  // Another app's window under the pointer may take the drag, which on
  // Wayland leaves the tab where it was.
  dragOutTo(id, x, y, { taken: !ON_WAYLAND });
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  Assert.ok(isPeek(peek), "it opens a Peek");
  Assert.deepEqual(SvalPeek.windows(), [peek], "one");
  Assert.ok(tab.closing || !tab.isConnected, "the tab leaves the window");
  Assert.equal(
    peek.gBrowser.selectedBrowser.currentURI.spec,
    DRAG_PAGE,
    "the Peek shows its page"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  Assert.ok(!(await nodes(SvalPanel.engine))[id], "and it left the Workspace");
  Assert.ok(!document.querySelector(".sval-page-drop"), "the page is clear");
});

/**
 * Waits for the Peek `opened` gives, and checks that tab `id` moved into it
 * with its page.
 *
 * @param {Promise<Window>} opened The new window's wait, bounded by `within`.
 * @param {object} tab
 * @param {string} id
 */
async function movedIntoPeek(opened, tab, id) {
  const peek = await opened;
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  Assert.ok(isPeek(peek), "it opens a Peek");
  Assert.ok(tab.closing || !tab.isConnected, "the tab leaves the window");
  Assert.equal(
    peek.gBrowser.selectedBrowser.currentURI.spec,
    DRAG_PAGE,
    "the Peek shows its page"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  Assert.ok(!(await nodes(SvalPanel.engine))[id], "and it left the Workspace");
}

add_task(async function move_to_peek_opens_the_tab_in_a_peek() {
  const { tab, id } = await openFiledTab();
  const opened = within(
    BrowserTestUtils.waitForNewWindow(),
    20_000,
    "the Peek"
  );
  const menu = await rightClickOpens(
    SvalPanel._rowElementFor(id),
    SvalPanel._els.contextMenu
  );
  await pickMenuItem({ popup: menu }, "moveToPeek");
  await movedIntoPeek(opened, tab, id);
});

/**
 * Windows and GTK give a `dragleave` to nowhere the point of no motion the
 * pointer made, inside the window, so the leave alone says the drag left.
 */
add_task(async function a_leave_at_a_point_inside_still_leaves_the_window() {
  if (AppConstants.platform == "macosx") {
    return;
  }
  const { tab, id } = await openFiledTab();
  const { x, y } = besideTheWindow();
  const opened = within(
    BrowserTestUtils.waitForNewWindow(),
    20_000,
    "the Peek"
  );
  const row = SvalPanel._rowElementFor(id);
  const dataTransfer = new DataTransfer();
  const send = (type, init = {}) =>
    row.dispatchEvent(
      new DragEvent(type, {
        bubbles: true,
        cancelable: true,
        dataTransfer,
        ...init,
      })
    );
  send("dragstart");
  dragAt(window, "dragleave", dataTransfer, 0, 0);
  send("dragend", { screenX: x, screenY: y });
  await movedIntoPeek(opened, tab, id);
});

/**
 * A window GTK draws with a shadow margin gets a last `dragover` in that
 * margin, past the page's edge, after the `dragleave` to nowhere.
 */
add_task(async function a_dragover_past_the_page_edge_stays_outside() {
  const { tab, id } = await openFiledTab();
  const { x, y } = besideTheWindow();
  const opened = within(
    BrowserTestUtils.waitForNewWindow(),
    20_000,
    "the Peek"
  );
  const row = SvalPanel._rowElementFor(id);
  const dataTransfer = new DataTransfer();
  const send = (type, init = {}) =>
    row.dispatchEvent(
      new DragEvent(type, {
        bubbles: true,
        cancelable: true,
        dataTransfer,
        ...init,
      })
    );
  const margin = { x: window.innerWidth + 4, y: window.innerHeight / 2 };
  send("dragstart");
  dragAt(window, "dragleave", dataTransfer, margin.x, margin.y);
  dragAt(window, "dragover", dataTransfer, margin.x, margin.y);
  send("dragend", { screenX: x, screenY: y });
  await movedIntoPeek(opened, tab, id);
});

add_task(async function a_drag_let_go_inside_the_window_moves_nothing() {
  const { tab, id } = await openFiledTab();
  const inside = {
    x: window.mozInnerScreenX + window.innerWidth / 2,
    y: window.mozInnerScreenY + window.innerHeight / 2,
  };
  dragOutTo(id, inside.x, inside.y, { back: true });
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  Assert.equal(tab.documentGlobal, window, "the tab stays");
  Assert.ok((await nodes(SvalPanel.engine))[id], "in its Workspace");
  Assert.deepEqual(SvalPeek.windows(), [], "and no Peek opens");
});

add_task(async function after_a_drag_the_page_moves_with_the_panel_at_once() {
  const { id } = await openFiledTab();
  const frame = gBrowser.selectedBrowser.closest(".browserSidebarContainer");
  const page = () => frame.getBoundingClientRect();
  // Where the page stands once still, so a page that eases into place
  // after a drag fails the checks below.
  const atRest = () =>
    within(
      Promise.all(frame.getAnimations().map(a => a.finished)),
      5_000,
      "the page coming to rest"
    );
  atTaskEnd(() => SvalPanel.placePanel("left"));
  await SvalPanel.placePanel("right");
  await atRest();
  const beside = page();
  await SvalPanel.placePanel("left");
  await atRest();

  dragOutTo(id, window.mozInnerScreenX + 40, window.mozInnerScreenY + 40, {
    back: true,
  });
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  Assert.ok(!document.querySelector(".sval-page-drop"), "the drag is over");
  await SvalPanel.placePanel("right");
  const now = page();
  sameLength(
    now.left,
    beside.left,
    "the page's left edge stands at once where the panel's move puts it"
  );
  sameLength(now.right, beside.right, "and its right edge");
});

/**
 * Sends drag event `type` at the client point `x`, `y` of `win`, with the
 * screen point a real drag's events carry.
 *
 * @param {Window} win
 * @param {string} type
 * @param {DataTransfer} dataTransfer
 * @param {number} x
 * @param {number} y
 */
function dragAt(win, type, dataTransfer, x, y) {
  win.document.documentElement.dispatchEvent(
    new win.DragEvent(type, {
      bubbles: true,
      cancelable: true,
      dataTransfer,
      clientX: x,
      clientY: y,
      screenX: win.mozInnerScreenX + x,
      screenY: win.mozInnerScreenY + y,
    })
  );
}

add_task(async function the_card_is_a_row_until_it_leaves_the_panel() {
  const { id } = await openFiledTab();
  const row = SvalPanel._rowElementFor(id);
  const dataTransfer = new DataTransfer();
  row.dispatchEvent(
    new DragEvent("dragstart", {
      bubbles: true,
      cancelable: true,
      dataTransfer,
    })
  );
  const popup = document.querySelector('panel.sval-drag-popup[type="drag"]');
  Assert.ok(popup, "the drag shows its card");
  const look = () => popup.querySelector(".sval-drag-card").dataset.look;
  Assert.equal(look(), "row", "as the tab's row to start");
  // The row under the pointer and the drop line must show past the card.
  const style = getComputedStyle(popup.querySelector(".sval-drag-card"));
  Assert.less(Number(style.opacity), 1, "which the rows show through");
  Assert.notEqual(style.translate, "none", "and which sits beside the pointer");

  const panel = SvalPanel._els.container.getBoundingClientRect();
  const page = gBrowser.selectedBrowser.getBoundingClientRect();
  // Below the tab list, still on the panel.
  const inPanel = [panel.left + panel.width / 2, panel.bottom - 4];
  dragAt(window, "dragover", dataTransfer, ...inPanel);
  Assert.equal(look(), "row", "anywhere on the panel");
  dragAt(
    window,
    "dragover",
    dataTransfer,
    page.left + page.width / 2,
    page.top + page.height / 2
  );
  Assert.equal(look(), "card", "off it, a card");
  dragAt(window, "dragover", dataTransfer, ...inPanel);
  Assert.equal(look(), "row", "and back on it, the row again");

  row.dispatchEvent(
    new DragEvent("dragend", {
      bubbles: true,
      dataTransfer,
      screenX: window.mozInnerScreenX + inPanel[0],
      screenY: window.mozInnerScreenY + inPanel[1],
    })
  );
  Assert.ok(!popup.isConnected, "the card goes with the drag");
});

add_task(async function a_private_windows_last_tab_opens_in_a_private_peek() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await within(win.SvalPanel.started, 10_000, "its panel starting");
  const tab = win.gBrowser.selectedTab;
  await within(
    win.SvalPanel.observer.settled(),
    10_000,
    "its panel's observer settling"
  );
  const id = win.SvalPanel.observer.nodeIdFor(tab);
  Assert.ok(id, "the window's one tab is in its Workspace");
  Assert.equal(
    win.gBrowser.visibleTabs.length,
    1,
    "and the only tab the window shows"
  );

  const row = win.SvalPanel._rowElementFor(id);
  const dataTransfer = new win.DataTransfer();
  const opened = BrowserTestUtils.waitForNewWindow();
  row.dispatchEvent(
    new win.DragEvent("dragstart", {
      bubbles: true,
      cancelable: true,
      dataTransfer,
    })
  );
  dragAt(win, "dragleave", dataTransfer, -10, 40);
  row.dispatchEvent(
    new win.DragEvent("dragend", {
      bubbles: true,
      dataTransfer,
      screenX: besideTheWindow().x,
      screenY: besideTheWindow().y,
    })
  );
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  Assert.ok(isPeek(peek), "it opens a Peek");
  Assert.ok(
    PrivateBrowsingUtils.isWindowPrivate(peek),
    "a private one, as the window it left"
  );
  await TestUtils.waitForCondition(
    () => win.gBrowser.visibleTabs.some(t => t !== tab && !t.closing),
    "the window opens a tab to show in its place"
  );
});

add_task(async function under_reduced_motion_nothing_grows() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 1]] });
  const { id } = await openFiledTab();
  const { x, y } = besideTheWindow();
  const opened = BrowserTestUtils.waitForNewWindow();
  const row = SvalPanel._rowElementFor(id);
  const dataTransfer = new DataTransfer();
  row.dispatchEvent(
    new DragEvent("dragstart", {
      bubbles: true,
      cancelable: true,
      dataTransfer,
    })
  );
  // The pointer leaving the window, where a card's popup would open.
  dragAt(window, "dragleave", dataTransfer, -10, 40);
  row.dispatchEvent(
    new DragEvent("dragend", {
      bubbles: true,
      dataTransfer,
      screenX: x,
      screenY: y,
    })
  );
  Assert.ok(
    !document.querySelector(".sval-peek-grow"),
    "no card grows into the Peek"
  );
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  Assert.ok(isPeek(peek), "the Peek opens all the same");
  Assert.ok(
    !document.querySelector(".sval-peek-grow, .sval-drag-landing"),
    "and nothing is left to fade"
  );
});

add_task(async function with_motion_the_card_grows_into_the_peek() {
  if (ON_WAYLAND) {
    return; // No popup can be placed outside its window there.
  }
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  const { id } = await openFiledTab();
  const { x, y } = besideTheWindow();
  const opened = BrowserTestUtils.waitForNewWindow();
  dragOutTo(id, x, y);
  Assert.ok(
    document.querySelector(".sval-peek-grow"),
    "a card grows from the pointer"
  );
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  await TestUtils.waitForCondition(
    () => !document.querySelector(".sval-peek-grow"),
    "and goes once the Peek shows"
  );
});
