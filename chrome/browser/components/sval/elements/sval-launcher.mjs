/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { html } from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";

/**
 * The elements the Launcher's list is drawn with (`SvalLauncherView`).
 *
 * The address field names the selected row with `aria-activedescendant`,
 * and Gecko looks that id up in the field's own tree
 * (`Element::GetAttrAssociatedElementInternal`), so every element a key can
 * select is light DOM: the listbox, its options and their buttons. What an
 * element only shows, its icon, title, address and parts, is drawn in its
 * own shadow root from Sval's sheets.
 *
 * - `sval-launcher-view`: the list's card, the listbox and the line under it.
 * - `sval-launcher-list`: the listbox, a column of rows and sections.
 * - `sval-launcher-section`: a section's rows, a group named by its heading.
 * - `sval-launcher-row`: one row, its option and the buttons beside it.
 * - `sval-launcher-option`: what a row shows, which the keys select.
 */

const XHTML = "http://www.w3.org/1999/xhtml";

const SHEETS = html`
  <link
    rel="stylesheet"
    href="chrome://browser/content/sval/sval-launcher-rows.css"
  />
  <link
    rel="stylesheet"
    href="chrome://browser/content/sval/elements/sval-launcher-view.css"
  />
`;

/**
 * Draws `el` as it connects, in the same task, so its slots place its
 * children before the next paint.
 *
 * @param {MozLitElement} el
 */
function drawAtOnce(el) {
  el.requestUpdate();
  el.performUpdate();
}

/**
 * The list's card: the listbox, then the line under it. The card is a box of
 * its own inside the element, so it can grow from a field while the
 * element keeps its place (`sval-launcher.css`).
 */
class SvalLauncherPanel extends MozLitElement {
  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
  }

  /** @returns {Element} the box that paints the card. */
  get card() {
    return this.renderRoot.querySelector(".card");
  }

  /** @returns {Element} the list's top edge, which shades scrolled rows. */
  get top() {
    return this.renderRoot.querySelector(".top");
  }

  /** @returns {Element} the line under the rows, hidden from screen readers. */
  get foot() {
    return this.renderRoot.querySelector(".sval-launcher-foot");
  }

  render() {
    return html`${SHEETS}
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/sval-tokens.css"
      />
      <div class="card" part="card">
        <div class="body">
          <div class="top sval-edge-above"></div>
          <slot></slot>
          <div
            class="sval-launcher-foot sval-edge-below"
            aria-hidden="true"
          ></div>
        </div>
      </div>`;
  }
}

/**
 * The listbox: its rows and sections in a column that scrolls, between the
 * markers of its two ends (`SvalDom.shadeScrollEdges`).
 */
class SvalLauncherList extends MozLitElement {
  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
  }

  /** @returns {Element[]} the first and the last thing in the list. */
  get ends() {
    return [...this.renderRoot.querySelectorAll(".end")];
  }

  render() {
    return html`${SHEETS}
      <div class="end"></div>
      <slot></slot>
      <div class="end"></div>`;
  }
}

/**
 * A section: a group named by its heading, which it draws above its rows.
 * Fluent writes the heading's words into `label`, and takes away an
 * `aria-label` its message does not hold (`L10nOverlays`), so the group's
 * name is written again from `label` whenever either changes.
 */
class SvalLauncherSection extends MozLitElement {
  static get observedAttributes() {
    return [...super.observedAttributes, "label", "aria-label"];
  }

  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
  }

  attributeChangedCallback(attr, oldValue, newValue) {
    super.attributeChangedCallback(attr, oldValue, newValue);
    const words = this.getAttribute("label");
    if (words && this.getAttribute("aria-label") !== words) {
      this.setAttribute("aria-label", words);
    }
  }

  render() {
    return html`${SHEETS}<slot></slot>`;
  }
}

/** One row: its option, then its buttons. */
class SvalLauncherRow extends MozLitElement {
  connectedCallback() {
    super.connectedCallback();
    drawAtOnce(this);
  }

  render() {
    return html`${SHEETS}<slot></slot>`;
  }
}

/**
 * What a row shows. The view fills its shadow root before the row is in the
 * list, so the root is made with the element. A row moves into its section
 * once the list is laid out, which disconnects it for a moment, so the root
 * stays in the document's translation for the option's whole life: the view
 * that fills it connects and disconnects it, where a Lit element would take
 * it out on every move and drop a translation pending in it.
 */
export class SvalLauncherOption extends HTMLElement {
  constructor() {
    super();
    const root = this.attachShadow({ mode: "open" });
    for (const href of [
      "chrome://browser/content/sval/sval-launcher-rows.css",
      "chrome://browser/content/sval/elements/sval-launcher-view.css",
    ]) {
      const link = this.ownerDocument.createElementNS(XHTML, "link");
      link.rel = "stylesheet";
      link.href = href;
      root.append(link);
    }
  }
}

customElements.define("sval-launcher-view", SvalLauncherPanel);
customElements.define("sval-launcher-list", SvalLauncherList);
customElements.define("sval-launcher-section", SvalLauncherSection);
customElements.define("sval-launcher-row", SvalLauncherRow);
customElements.define("sval-launcher-option", SvalLauncherOption);
