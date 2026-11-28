/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { html } from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";

/**
 * Draws `el` as it connects, in the same task. Its children show through
 * its shadow root's slots, so until it has drawn they have no box and
 * cannot take the focus: a redraw that builds a row and focuses the
 * control in it, as `SvalSettings._keepFocus` does, would find nothing to
 * focus. A row that moves into or out of a list reads its role again.
 *
 * @param {MozLitElement} el
 */
function drawAtOnce(el) {
  el.requestUpdate();
  el.performUpdate();
}

/**
 * Sval's list: a column of `sval-row` children, which assistive technology
 * reads as a list of its rows. It holds no controls of its own, so each
 * row's controls are reached by Tab, as in Firefox's own preference lists
 * (`moz-box-group`). Name it with `aria-label` or `aria-labelledby`.
 *
 * `sval-list.css` and `sval-row.css` draw it from the `--sval-list-*` and
 * `--sval-row-*` tokens a surface sets, so one list's padding and dividers
 * are set in one place.
 */
export class SvalList extends MozLitElement {
  #internals;

  constructor() {
    super();
    this.#internals = this.attachInternals();
    this.#internals.role = "list";
  }

  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
  }

  render() {
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/elements/sval-list.css"
      />
      <slot></slot>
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
 */
export class SvalRow extends MozLitElement {
  static properties = {
    level: { type: Number, reflect: true },
    clickable: { type: Boolean, reflect: true },
  };

  #internals;

  constructor() {
    super();
    this.#internals = this.attachInternals();
    this.level = 1;
    this.clickable = false;
  }

  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
  }

  updated(changes) {
    super.updated(changes);
    const listed = this.parentElement?.localName === "sval-list";
    this.#internals.role = listed ? "listitem" : null;
    this.#internals.ariaLevel = listed ? `${this.level}` : null;
  }

  render() {
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/elements/sval-row.css"
      />
      <div id="row" part="row">
        <slot></slot>
        <slot name="end"></slot>
      </div>
    `;
  }
}

customElements.define("sval-list", SvalList);
customElements.define("sval-row", SvalRow);
