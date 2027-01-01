/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { html, nothing } from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";
import { drawInLanguage } from "chrome://browser/content/sval/elements/sval-form-control.mjs";

const { iconURL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
);
const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/common.ftl");

/**
 * Draws `el` as it connects, in the same task. Its children show through
 * its shadow root's slots, so until it has drawn they have no box and
 * cannot take the focus: a redraw that builds a row and focuses the
 * control in it, as `SvalSettingsUI._keepFocus` does, would find nothing to
 * focus. A row that moves into or out of a list reads its role again.
 *
 * @param {MozLitElement} el
 */
function drawAtOnce(el) {
  el.requestUpdate();
  el.performUpdate();
}

/**
 * The keys that move a row one place, by `KeyboardEvent.key`: Ctrl+Shift
 * with an arrow from anywhere in the row, as Firefox's reorderable lists
 * take them on every platform (`isReorderKeyboardEvent`), and an arrow
 * alone on the row's grip, whose only use is moving it.
 */
const STEPS = new Map([
  ["ArrowUp", -1],
  ["ArrowDown", 1],
]);

/**
 * Sval's list: a column of `sval-row` children, which assistive technology
 * reads as a list of its rows. It holds no controls of its own, so each
 * row's controls are reached by Tab, as in Firefox's own preference lists
 * (`moz-box-group`). Name it with `aria-label` or `aria-labelledby`.
 *
 * A child is a row, or an element that draws one, as a `sval-setting` does;
 * the list reads the first row in the child.
 *
 * `reorderable` lets the user move its rows: each row shows a grip, which a
 * drag moves to the place a line marks, and Ctrl+Shift with Up or Down
 * moves the row holding the focus one place, as do Up and Down on the grip.
 * A row marked `fixed`, or in a child marked `fixed`, keeps its place and
 * counts in no index, as a list's heading and closing rows do. The list
 * moves nothing itself: it fires `reorder`, whose detail is Firefox's
 * (`moz-reorderable-list`), so the list's owner writes the new order and
 * draws the rows again. Once a row lands where the event put it, the focus
 * goes back into it, and a polite status says where it is.
 *
 * `sval-list.css` and `sval-row.css` draw it from the `--sval-list-*` and
 * `--sval-row-*` tokens a surface sets, so one list's padding and dividers
 * are set in one place.
 *
 * @fires reorder `detail` holds `draggedElement` and `targetElement`, the
 *   rows; `position`, -1 to land before the target and 0 after it;
 *   `draggedIndex` and `targetIndex`; and `insertAt`, the moved row's index
 *   once it has left its own place.
 */
export class SvalList extends MozLitElement {
  static properties = {
    reorderable: { type: Boolean, reflect: true },
  };

  static queries = {
    dropEl: "#drop",
    statusEl: "#status",
  };

  #internals;
  #observer = null;

  /** @type {Element[]} The rows that move, top to bottom. */
  #rows = [];

  /** @type {?Element} The row a drag carries. */
  #dragged = null;

  /**
   * The move the list waits to see drawn: the row's label and the element
   * it was moved as, the index it lands at, and what takes the focus there.
   *
   * @type {?{row: Element, label: string, from: number, at: number,
   *   rows: Set<Element>, focused: ?Element, keyboard: boolean,
   *   grip: boolean}}
   */
  #landing = null;

  constructor() {
    super();
    this.#internals = this.attachInternals();
    this.#internals.role = "list";
    this.reorderable = false;
    this.addEventListener("keydown", this.#onKeydown);
    this.addEventListener("dragstart", this.#onDragStart);
    this.addEventListener("dragover", this.#onDragOver);
    this.addEventListener("dragleave", this.#onDragLeave);
    this.addEventListener("drop", this.#onDrop);
    this.addEventListener("dragend", this.#onDragEnd);
  }

  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
    // A setting draws its row after the list sees the setting, and a row
    // hides or is marked fixed on its own, so the list reads its rows
    // whenever its tree changes.
    this.#observer ??= new MutationObserver(() => this.#readRows());
    this.#observer.observe(this, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["hidden", "fixed"],
    });
    this.#readRows();
  }

  disconnectedCallback() {
    super.disconnectedCallback();
    this.#observer?.disconnect();
    this.#landing = null;
  }

  updated(changes) {
    super.updated(changes);
    if (changes.has("reorderable")) {
      this.#readRows();
    }
  }

  /** The rows that move, top to bottom. */
  get movableRows() {
    return [...this.#rows];
  }

  /**
   * Reorders `array`, which holds an entry per movable row, as a `reorder`
   * event from this list moves the rows, as `moz-box-group`'s method of the
   * name does, so a config written for Firefox's lists reads the new order.
   *
   * @param {any[]} array
   * @param {CustomEvent} event
   * @returns {any[]}
   */
  reorderArrayFromEvent(array, event) {
    const { draggedIndex, insertAt } = event.detail;
    const result = Array.from(array);
    const [moved] = result.splice(draggedIndex, 1);
    result.splice(insertAt, 0, moved);
    return result;
  }

  /**
   * @param {Element} child
   * @returns {?Element} the row `child` is or draws.
   */
  #rowOf(child) {
    if (child.hidden || child.hasAttribute("fixed")) {
      return null;
    }
    const row =
      child.localName === "sval-row" ? child : child.querySelector("sval-row");
    return row && !row.hasAttribute("fixed") ? row : null;
  }

  #readRows() {
    const rows = this.reorderable
      ? [...this.children].map(child => this.#rowOf(child)).filter(Boolean)
      : [];
    const kept = new Set(rows);
    for (const row of this.#rows) {
      if (!kept.has(row)) {
        row.movable = false;
      }
    }
    for (const row of rows) {
      if (!row.movable) {
        row.movable = true;
        // A row drawn in the same task has its grip to take the focus.
        row.performUpdate?.();
      }
    }
    this.#rows = rows;
    this.#land();
  }

  /**
   * @param {Event} event
   * @returns {?Element} the movable row `event` reached.
   */
  #rowIn(event) {
    const path = event.composedPath();
    return this.#rows.find(row => path.includes(row)) ?? null;
  }

  /** @param {KeyboardEvent} event */
  #onKeydown = event => {
    const step = STEPS.get(event.key);
    if (
      !this.reorderable ||
      !step ||
      event.defaultPrevented ||
      event.altKey ||
      event.metaKey
    ) {
      return;
    }
    const row = this.#rowIn(event);
    if (!row) {
      return;
    }
    const path = event.composedPath();
    const grip = path.includes(row.gripEl);
    const chord = event.ctrlKey && event.shiftKey;
    const plain = !event.ctrlKey && !event.shiftKey;
    // Ctrl+Shift with an arrow selects text in a field, so a field keeps it.
    const field = path[0]?.matches?.("input, textarea, [contenteditable]");
    if (!(chord && !field) && !(plain && grip)) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    const from = this.#rows.indexOf(row);
    const to = from + step;
    if (to < 0 || to >= this.#rows.length) {
      return;
    }
    // The element in the row's own tree that holds the focus, which takes
    // it again once the row has moved.
    const focused = grip
      ? row.gripEl
      : path.find(el => el !== row && el.parentNode && row.contains(el));
    this.#reorder(
      {
        draggedElement: row,
        targetElement: this.#rows[to],
        position: Math.min(step, 0),
        draggedIndex: from,
        targetIndex: to,
        insertAt: to,
      },
      { focused, grip, keyboard: true }
    );
  };

  /**
   * Fires `reorder` for a move, and waits to see it drawn.
   *
   * @param {object} detail
   * @param {object} how
   * @param {?Element} how.focused What takes the focus once it lands.
   * @param {boolean} how.grip Whether the grip held the focus.
   * @param {boolean} how.keyboard Whether a key moved it.
   */
  #reorder(detail, { focused = null, grip = false, keyboard = false }) {
    const row = detail.draggedElement;
    this.#landing = {
      row,
      label: row.label ?? "",
      from: detail.draggedIndex,
      at: detail.insertAt,
      rows: new Set(this.#rows),
      focused,
      grip,
      keyboard,
    };
    this.dispatchEvent(new CustomEvent("reorder", { bubbles: true, detail }));
    this.#land();
  }

  /**
   * Finishes a move once the list draws it: the moved row stands at the
   * index it was moved to, or a row its owner drew afresh with its label
   * does. Rows may share a label, so a row drawn before the move counts
   * only as the moved row itself.
   */
  #land() {
    const landing = this.#landing;
    const row = landing && this.#rows[landing.at];
    const moved =
      row === landing?.row
        ? landing.at !== landing.from
        : !!row &&
          !landing.rows.has(row) &&
          !!landing.label &&
          row.label === landing.label;
    if (!moved) {
      return;
    }
    this.#landing = null;
    if (landing.keyboard && !row.matches(":focus-within")) {
      if (
        !landing.grip &&
        landing.focused?.isConnected &&
        row.contains(landing.focused)
      ) {
        landing.focused.focus();
      } else {
        row.focusGrip();
      }
    }
    this.#announce(row, landing.at);
  }

  /**
   * Says where `row` stands, through the list's polite status, which
   * carries the position and the count in `data-position` and `data-count`.
   *
   * @param {Element} row
   * @param {number} at
   */
  #announce(row, at) {
    const region = this.statusEl;
    if (!region) {
      return;
    }
    const place = { position: at + 1, count: this.#rows.length };
    region.dataset.position = `${at + 1}`;
    region.dataset.count = `${this.#rows.length}`;
    // A status read twice in a row says the same words only if they change
    // in between, so it empties first.
    region.textContent = "";
    region.textContent = row.label
      ? text("elements-list-moved", { label: row.label, ...place })
      : text("elements-list-item-moved", place);
  }

  /** @param {DragEvent} event */
  #onDragStart = event => {
    const row = this.reorderable && this.#rowIn(event);
    if (!row || !event.composedPath().includes(row.gripEl)) {
      return;
    }
    event.stopPropagation();
    this.#dragged = row;
    const data = event.dataTransfer;
    data.effectAllowed = "move";
    data.setData("text/plain", row.label ?? "");
    const box = row.getBoundingClientRect();
    data.setDragImage(row, event.clientX - box.left, event.clientY - box.top);
    row.toggleAttribute("dragging", true);
  };

  /**
   * Where a drop at `event`'s point lands: the movable row under it, and
   * whether before it (-1) or after it (0), by the row's halves.
   *
   * @param {DragEvent} event
   * @returns {?{row: Element, index: number, position: number}}
   */
  #dropAt(event) {
    for (const [index, row] of this.#rows.entries()) {
      const box = row.getBoundingClientRect();
      if (event.clientY >= box.top && event.clientY < box.bottom) {
        const position = event.clientY < box.top + box.height / 2 ? -1 : 0;
        return { row, index, position };
      }
    }
    return null;
  }

  /**
   * Shows the line where a drop lands, or hides it for null.
   *
   * @param {?{row: Element, position: number}} target
   */
  #showDrop(target) {
    const line = this.dropEl;
    if (!line) {
      return;
    }
    line.hidden = !target;
    if (!target) {
      return;
    }
    const box = target.row.getBoundingClientRect();
    const edge = target.position < 0 ? box.top : box.bottom;
    line.style.insetBlockStart = `${edge - this.getBoundingClientRect().top}px`;
  }

  /** @param {DragEvent} event */
  #onDragOver = event => {
    if (!this.#dragged) {
      return;
    }
    const target = this.#dropAt(event);
    this.#showDrop(target);
    if (!target) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    event.dataTransfer.dropEffect = "move";
  };

  /** @param {DragEvent} event */
  #onDragLeave = event => {
    if (this.#dragged && !this.contains(event.relatedTarget)) {
      this.#showDrop(null);
    }
  };

  /** @param {DragEvent} event */
  #onDrop = event => {
    const dragged = this.#dragged;
    const target = dragged && this.#dropAt(event);
    if (!target) {
      this.#onDragEnd();
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    this.#onDragEnd();
    const from = this.#rows.indexOf(dragged);
    const { index, position, row } = target;
    // A drop on the row itself, or on the edge it already has with its
    // neighbour, leaves the order as it is.
    if (
      from === -1 ||
      row === dragged ||
      (position === 0 && index === from - 1) ||
      (position === -1 && index === from + 1)
    ) {
      return;
    }
    this.#reorder(
      {
        draggedElement: dragged,
        targetElement: row,
        position,
        draggedIndex: from,
        targetIndex: index,
        insertAt: (position < 0 ? index : index + 1) - (from < index ? 1 : 0),
      },
      {}
    );
  };

  #onDragEnd = () => {
    this.#dragged?.removeAttribute("dragging");
    this.#dragged = null;
    this.#showDrop(null);
  };

  render() {
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/elements/sval-list.css"
      />
      <slot></slot>
      ${this.reorderable
        ? html`<div id="drop" part="drop" hidden></div>
            <span id="status" role="status" aria-live="polite"></span>`
        : nothing}
    `;
  }
}

/**
 * One row: its content in a line, and controls at its end (`slot="end"`).
 * In a `sval-list` it is a list item, at its `level` for a row nested under
 * the one before it; elsewhere, as a setting's row in a card, it has no
 * role of its own.
 *
 * Attributes:
 * - `level`: 1 (the default), or 2 for a row under the one before it.
 * - `clickable`: the row's whole area does what its main control does, so
 *   it takes the pointer and the hover fill. The row's owner handles the
 *   click; keyboard users reach the control itself.
 * - `fixed`: in a reorderable list, the row keeps its place.
 * - `movable`: set by a reorderable list on each row that moves, which
 *   shows the row's grip.
 * - `dragging`: set by the list while a drag carries the row.
 *
 * `label` is the row's name, which its grip and the list's status name it
 * by, and which a list's owner reads from a `reorder` event's rows.
 */
export class SvalRow extends MozLitElement {
  /**
   * The grip's tooltip, which a grip drawn outside a row, as Settings'
   * Links rules draw theirs, shows too. A focused grip moves its row by Up
   * and Down alone, in both.
   */
  static get GRIP_TITLE() {
    return text("elements-list-grip");
  }

  static properties = {
    level: { type: Number, reflect: true },
    clickable: { type: Boolean, reflect: true },
    fixed: { type: Boolean, reflect: true },
    movable: { type: Boolean, reflect: true },
    label: { type: String },
  };

  static queries = {
    gripEl: "#grip",
  };

  #internals;

  constructor() {
    super();
    this.#internals = this.attachInternals();
    this.level = 1;
    this.clickable = false;
    this.fixed = false;
    this.movable = false;
    this.label = "";
  }

  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
    drawInLanguage(this, true);
  }

  disconnectedCallback() {
    super.disconnectedCallback();
    drawInLanguage(this, false);
  }

  updated(changes) {
    super.updated(changes);
    const listed = this.parentElement?.localName === "sval-list";
    this.#internals.role = listed ? "listitem" : null;
    this.#internals.ariaLevel = listed ? `${this.level}` : null;
  }

  /**
   * Focuses the grip. A row its list's owner drew afresh shows a grip that
   * has yet to draw its button, which takes the focus, so it draws first.
   */
  focusGrip() {
    const grip = this.gripEl;
    if (grip?.isUpdatePending) {
      grip.performUpdate();
    }
    grip?.focus();
  }

  gripTemplate() {
    if (!this.movable) {
      return nothing;
    }
    return html`<sval-button
      id="grip"
      part="grip"
      type="icon"
      size="small"
      draggable="true"
      .icon=${iconURL("drag")}
      aria-label=${this.label ? `Move ${this.label}` : "Move item"}
      title=${SvalRow.GRIP_TITLE}
    ></sval-button>`;
  }

  render() {
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/elements/sval-row.css"
      />
      <div id="row" part="row">
        ${this.gripTemplate()}
        <slot></slot>
        <slot name="end"></slot>
      </div>
    `;
  }
}

customElements.define("sval-list", SvalList);
customElements.define("sval-row", SvalRow);
