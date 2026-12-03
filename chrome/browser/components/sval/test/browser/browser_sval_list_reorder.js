/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A `reorderable` `sval-list` (`elements/sval-list.mjs`) lets the user move
 * its rows: each row that moves shows a grip named for the row, Ctrl+Shift
 * with Up or Down moves the row holding the focus and Up or Down on the
 * grip does too, a drag by the grip moves a row to the line it shows, and
 * each move fires `reorder` with Firefox's detail. Once the list's owner
 * draws the new order, the focus is back in the moved row and the list's
 * status says where the row stands. A row marked `fixed` keeps its place,
 * and a list that is not reorderable moves nothing.
 */

const HTML_NS = "http://www.w3.org/1999/xhtml";

/**
 * A box over the window's content holding `children`, removed when the task
 * ends.
 *
 * @param {...Node} children
 * @returns {Element}
 */
function stage(...children) {
  const box = document.createElementNS(HTML_NS, "div");
  box.style.cssText =
    "position: fixed; inset-block-start: 120px; inset-inline-start: 120px; z-index: 2147483647; display: flex; flex-direction: column; gap: 8px; padding: 8px; width: 420px";
  box.append(...children);
  document.documentElement.append(box);
  atTaskEnd(() => box.remove());
  return box;
}

/**
 * @param {string} tag
 * @param {object} [attrs]
 * @param {...Node|string} children
 * @returns {Element}
 */
function make(tag, attrs = {}, ...children) {
  const el = document.createElementNS(HTML_NS, tag);
  for (const [name, value] of Object.entries(attrs)) {
    el.setAttribute(name, value);
  }
  el.append(...children);
  return el;
}

/**
 * A list of a fixed heading row and rows named `labels`, each with a
 * button, whose owner draws each `reorder` it fires, as a setting's config
 * writes the new order and Settings draws the rows again.
 *
 * @param {string[]} labels
 * @param {object} [options]
 * @param {boolean} [options.reorderable]
 * @returns {Promise<{list: Element, rows: Element[], moves: object[]}>}
 */
async function listOf(labels, { reorderable = true } = {}) {
  const heading = make("sval-row", { fixed: "" }, "Your languages");
  const rows = labels.map(label => {
    const row = make(
      "sval-row",
      {},
      make("span", {}, label),
      make("button", { slot: "end", "data-probe": label }, "Remove")
    );
    row.label = label;
    return row;
  });
  const list = make("sval-list", { "aria-label": "Probe" }, heading, ...rows);
  list.reorderable = reorderable;
  const moves = [];
  list.addEventListener("reorder", event => {
    moves.push(event.detail);
    for (const row of list.reorderArrayFromEvent(list.movableRows, event)) {
      list.append(row);
    }
  });
  stage(list);
  for (const el of [list, heading, ...rows]) {
    await fieldDrawn(el);
  }
  return { list, rows, moves };
}

/**
 * @param {Element} list
 * @returns {string[]} The labels of `list`'s rows that move, in order.
 */
const order = list => list.movableRows.map(row => row.label);

/**
 * Waits for `list`'s status to say `label`'s row stands at `position`.
 *
 * @param {Element} list
 * @param {string} label
 * @param {number} position
 */
async function announced(list, label, position) {
  const status = list.statusEl;
  await TestUtils.waitForCondition(
    () =>
      status.dataset.position === `${position}` &&
      status.dataset.count === `${list.movableRows.length}` &&
      status.textContent.includes(label),
    `the status saying ${label} stands at ${position}`
  );
}

/**
 * Waits for `list` to show `labels` in that order.
 *
 * @param {Element} list
 * @param {string[]} labels
 * @param {string} what
 */
async function shows(list, labels, what) {
  await TestUtils.waitForCondition(
    () => order(list).join() === labels.join(),
    what
  );
}

/**
 * Dispatches a drag event at `target`, `at` of the way down it, carrying
 * the one `DataTransfer` a drag hands every event.
 *
 * @param {string} type
 * @param {Element} target
 * @param {DataTransfer} dataTransfer
 * @param {number} [at]
 * @returns {DragEvent}
 */
function drag(type, target, dataTransfer, at = 0.5) {
  const box = target.getBoundingClientRect();
  const event = new DragEvent(type, {
    bubbles: true,
    cancelable: true,
    composed: true,
    dataTransfer,
    clientX: box.x + box.width / 2,
    clientY: box.y + box.height * at,
  });
  target.dispatchEvent(event);
  return event;
}

add_task(async function each_row_that_moves_has_a_grip_named_for_it() {
  const { list, rows } = await listOf(["English", "French", "German"]);
  const heading = list.firstElementChild;
  Assert.deepEqual(order(list), ["English", "French", "German"]);
  Assert.ok(!heading.gripEl, "the fixed heading has no grip");
  for (const row of rows) {
    Assert.ok(row.gripEl?.checkVisibility(), `${row.label} shows a grip`);
    const grip = await accessibleOf(row.gripEl.buttonEl);
    Assert.equal(grip.role, Ci.nsIAccessibleRole.ROLE_PUSHBUTTON);
    Assert.stringContains(grip.name, row.label, "named for its row");
  }
  const status = await accessibleOf(list.statusEl);
  Assert.equal(
    status.role,
    Ci.nsIAccessibleRole.ROLE_STATUSBAR,
    "the list has a status to say where a row lands"
  );

  list.reorderable = false;
  await fieldDrawn(list);
  for (const row of rows) {
    await fieldDrawn(row);
    Assert.ok(!row.gripEl, `${row.label} drops its grip with reordering`);
  }
});

add_task(async function keys_move_a_row_and_the_focus_stays_with_it() {
  const { list, rows, moves } = await listOf(["English", "French", "German"]);
  const [english, french] = rows;

  french.gripEl.focus();
  EventUtils.synthesizeKey("KEY_ArrowDown", { ctrlKey: true, shiftKey: true });
  await shows(list, ["English", "German", "French"], "French moved down");
  Assert.deepEqual(
    {
      draggedElement: moves[0].draggedElement,
      targetElement: moves[0].targetElement,
      position: moves[0].position,
      draggedIndex: moves[0].draggedIndex,
      targetIndex: moves[0].targetIndex,
      insertAt: moves[0].insertAt,
    },
    {
      draggedElement: french,
      targetElement: rows[2],
      position: 0,
      draggedIndex: 1,
      targetIndex: 2,
      insertAt: 2,
    },
    "reorder carries Firefox's detail"
  );
  await TestUtils.waitForCondition(
    () => french.shadowRoot.activeElement === french.gripEl,
    "the moved row's grip keeps the focus"
  );
  await announced(list, "French", 3);

  EventUtils.synthesizeKey("KEY_ArrowDown", { ctrlKey: true, shiftKey: true });
  Assert.equal(moves.length, 1, "the last row moves no further down");

  EventUtils.synthesizeKey("KEY_ArrowUp");
  await shows(list, ["English", "French", "German"], "Up on the grip");
  Assert.equal(moves.length, 2);

  // From a control in the row, the chord moves the row and the control
  // keeps the focus.
  const remove = english.querySelector("button");
  remove.focus();
  EventUtils.synthesizeKey("KEY_ArrowDown", { ctrlKey: true, shiftKey: true });
  await shows(list, ["French", "English", "German"], "English moved down");
  await TestUtils.waitForCondition(
    () => document.activeElement === remove,
    "the row's own control keeps the focus"
  );
  EventUtils.synthesizeKey("KEY_ArrowDown");
  Assert.equal(moves.length, 3, "a plain arrow off the grip moves nothing");
  await announced(list, "English", 2);
});

add_task(async function a_row_is_dragged_by_its_grip_to_the_line() {
  const { list, rows, moves } = await listOf(["English", "French", "German"]);
  const [english, french, german] = rows;
  const dataTransfer = new DataTransfer();
  drag("dragstart", english.gripEl, dataTransfer);
  Assert.ok(english.hasAttribute("dragging"), "the dragged row fades");

  Assert.ok(
    drag("dragover", german, dataTransfer, 0.75).defaultPrevented,
    "a row takes the drop"
  );
  const line = list.dropEl;
  Assert.ok(line.checkVisibility(), "a line marks where it lands");
  const lineBox = line.getBoundingClientRect();
  Assert.lessOrEqual(
    Math.abs(
      lineBox.top + lineBox.height / 2 - german.getBoundingClientRect().bottom
    ),
    2,
    "under the row the drop is over the bottom half of"
  );
  drag("dragover", german, dataTransfer, 0.25);
  Assert.lessOrEqual(
    Math.abs(
      lineBox.height / 2 +
        line.getBoundingClientRect().top -
        german.getBoundingClientRect().top
    ),
    2,
    "and over the row for its top half"
  );
  Assert.ok(
    !drag("dragover", list.firstElementChild, dataTransfer, 0.5)
      .defaultPrevented,
    "the fixed heading takes no drop"
  );
  Assert.ok(!line.checkVisibility(), "and shows no line");

  drag("dragover", german, dataTransfer, 0.75);
  drag("drop", german, dataTransfer, 0.75);
  drag("dragend", english.gripEl, dataTransfer);
  await shows(list, ["French", "German", "English"], "English dropped last");
  Assert.equal(moves[0].draggedIndex, 0);
  Assert.equal(moves[0].targetIndex, 2);
  Assert.equal(moves[0].position, 0);
  Assert.equal(moves[0].insertAt, 2, "counted once it left its place");
  Assert.ok(!english.hasAttribute("dragging"), "the row shows again");
  Assert.ok(!line.checkVisibility(), "and the line goes");
  await announced(list, "English", 3);

  // A drop on the edge the row already has moves nothing.
  const again = new DataTransfer();
  drag("dragstart", french.gripEl, again);
  drag("dragover", german, again, 0.25);
  drag("drop", german, again, 0.25);
  drag("dragend", french.gripEl, again);
  Assert.equal(moves.length, 1, "a drop next to itself fires nothing");
});

add_task(async function a_list_that_is_not_reorderable_moves_nothing() {
  const { list, rows, moves } = await listOf(["English", "French"], {
    reorderable: false,
  });
  Assert.ok(!rows[0].gripEl, "no grip");
  const remove = rows[0].querySelector("button");
  remove.focus();
  EventUtils.synthesizeKey("KEY_ArrowDown", { ctrlKey: true, shiftKey: true });
  const dataTransfer = new DataTransfer();
  drag("dragstart", rows[0], dataTransfer);
  Assert.ok(
    !drag("dragover", rows[1], dataTransfer, 0.75).defaultPrevented,
    "a row takes no drop"
  );
  drag("drop", rows[1], dataTransfer, 0.75);
  Assert.deepEqual(moves, [], "and no reorder fires");
  Assert.deepEqual(order(list), [], "with no rows that move");
  Assert.deepEqual(
    [...list.children].slice(1).map(row => row.label),
    ["English", "French"],
    "the rows stay where they are"
  );
});
