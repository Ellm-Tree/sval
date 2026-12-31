/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { html, nothing } from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";

const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/settings.ftl");

/**
 * Settings' one Advanced disclosure (spec §10.8, "Advanced settings are one
 * pattern"): collapsed, named Advanced, holding its children. Its children
 * stay in the light DOM, so Settings' search reads and marks them while it is
 * closed, and opens it when one matches. Whether it is open is not kept.
 *
 * Attributes:
 * - `open`: shows its children. A user's toggle fires `toggle`.
 * - `kind`: `card`, the default, a disclosure at the foot of a card, under a
 *   rule; `category`, the disclosure at the foot of a category, a card of
 *   its own whose summary heads the sections it holds.
 * - `label`: the summary's words, Advanced unless a card names its own.
 * - `note`: a short state after the label, such as how many settings in it
 *   differ from Sval's.
 * - `marks` (property): image URLs drawn after the label, such as the marks
 *   of the apps a disclosure of setup instructions covers. They are
 *   decorative, since the label names the disclosure.
 *
 * It hides itself while every child is hidden, so a category's Advanced
 * holding only sections that are not shown takes no place.
 */
export class SvalAdvanced extends MozLitElement {
  static properties = {
    open: { type: Boolean, reflect: true, noAccessor: true },
    kind: { type: String, reflect: true },
    label: { type: String },
    note: { type: String },
    marks: { type: Array, attribute: false },
  };

  static queries = {
    details: "details",
  };

  #open = false;

  /**
   * Whether it shows its children. Setting it opens or closes it at once,
   * so what it holds can be scrolled to or read straight after.
   */
  get open() {
    return this.#open;
  }

  set open(value) {
    const old = this.#open;
    this.#open = !!value;
    // Before its first draw, the draw opens it.
    if (this.hasUpdated) {
      this.details.open = this.#open;
    }
    this.requestUpdate("open", old);
  }

  constructor() {
    super();
    this.kind = "card";
    this.label = text("settings-advanced-label");
    this.note = "";
    this.marks = [];
  }

  /**
   * Opens every Advanced holding `el`, so that it shows.
   *
   * @param {Element} el
   */
  static reveal(el) {
    for (
      let advanced = el.closest("sval-advanced");
      advanced;
      advanced = advanced.parentElement?.closest("sval-advanced")
    ) {
      advanced.open = true;
    }
  }

  #onToggle(event) {
    if (this.open === event.target.open) {
      return;
    }
    this.open = event.target.open;
    this.dispatchEvent(new Event("toggle"));
  }

  render() {
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/settings/sval-advanced.css"
      />
      <details part="details" ?open=${this.open} @toggle=${this.#onToggle}>
        <summary part="summary">
          <span class="label">${this.label}</span>
          ${this.marks.length
            ? html`<span class="marks" aria-hidden="true"
                >${this.marks.map(src => html`<img src=${src} alt="" />`)}</span
              >`
            : nothing}
          ${this.note ? html`<span class="note">${this.note}</span>` : nothing}
          <span class="chevron" aria-hidden="true"></span>
        </summary>
        <div class="body" part="body"><slot></slot></div>
      </details>
    `;
  }
}

customElements.define("sval-advanced", SvalAdvanced);
