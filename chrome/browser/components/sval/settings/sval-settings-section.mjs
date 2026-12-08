/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import {
  html,
  ifDefined,
  nothing,
  repeat,
} from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";
import { textOf } from "chrome://browser/content/sval/settings/settings-text.mjs";

// Registers `sval-setting` and `sval-advanced`, which the section draws
// with.
for (const url of [
  "chrome://browser/content/sval/settings/sval-setting.mjs",
  "chrome://browser/content/sval/settings/sval-advanced.mjs",
]) {
  ChromeUtils.importESModule(url, { global: "current" });
}

const { iconURL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
);

/**
 * One section of a Settings category: a card with its heading, which wears
 * the icon its config names (`icon`, a name in `SvalIcons`), at most one
 * line under it, and a row per setting, drawn from the section's config
 * (`SettingGroupConfig`, as `SettingGroupManager` holds it). Every section
 * drawn from a config is one of these, Firefox's and Sval's alike, so a
 * heading is drawn in one place and once.
 *
 * Settings whose config carries `advanced: true` go in the card's one
 * Advanced disclosure, at its end (spec §10.8, "Advanced settings are one
 * pattern"). The section hides itself while none of its settings shows.
 *
 * With `bare`, the section is its rows alone, with no card or heading, for
 * settings drawn from a config inside a card of Sval's markup.
 *
 * Properties:
 * - `groupId`: the section's id, which its config is registered under.
 * - `bare`: draw the rows alone.
 * - `config`: the config.
 * - `getSetting`: finds a setting's `Setting` by id.
 */
export class SvalSettingsSection extends MozLitElement {
  static properties = {
    groupId: { type: String, reflect: true, attribute: "group-id" },
    bare: { type: Boolean, reflect: true },
    config: { type: Object, attribute: false },
    getSetting: { type: Object, attribute: false },
  };

  constructor() {
    super();
    this.groupId = "";
    this.bare = false;
    this.config = null;
    this.getSetting = null;
    this.addEventListener("visibility-change", this.#onVisibility);
  }

  createRenderRoot() {
    return this;
  }

  /** The rows of the section's own settings, nested ones aside. */
  get rows() {
    return [
      ...this.querySelectorAll(
        ":scope > section > sval-setting, :scope > section > sval-advanced > sval-setting"
      ),
    ];
  }

  async getUpdateComplete() {
    const result = await super.getUpdateComplete();
    await Promise.all(
      [...this.querySelectorAll("sval-setting")].map(el => el.updateComplete)
    );
    this.#onVisibility();
    return result;
  }

  /** Hides the card while none of its settings shows. */
  #onVisibility = () => {
    if (!this.config) {
      return;
    }
    const rows = this.rows;
    this.hidden =
      !!this.config.hidden || (!!rows.length && rows.every(row => row.hidden));
  };

  #redraw = () => this.requestUpdate();

  willUpdate() {
    if (this.config?.subcategory) {
      this.dataset.subcategory = this.config.subcategory;
    }
  }

  rowsTemplate(items) {
    return repeat(
      items,
      item => item.key ?? item.id,
      item =>
        html`<sval-setting
          .config=${item}
          .setting=${this.getSetting(item.id)}
          .getSetting=${this.getSetting}
        ></sval-setting>`
    );
  }

  render() {
    if (!this.config) {
      return nothing;
    }
    const words = textOf(this.ownerDocument, this.config, this.#redraw) ?? {
      label: "",
      description: "",
      attrs: {},
    };
    this.dataset.searchKeywords = [
      this.config.controlAttrs?.searchkeywords,
      words.attrs.searchkeywords,
    ]
      .filter(Boolean)
      .join(" ");
    const items = this.config.items ?? [];
    const plain = items.filter(item => !item.advanced);
    const advanced = items.filter(item => item.advanced);
    const heading = `${this.groupId}-heading`;
    if (this.bare) {
      return html`<section class="sval-settings-rows">
        ${this.rowsTemplate(items)}
      </section>`;
    }
    return html`<section
      class="sval-card sval-settings-section"
      aria-labelledby=${ifDefined(words.label ? heading : undefined)}
    >
      ${words.label
        ? html`<h2
            class=${this.config.icon
              ? "sval-settings-section-title sval-heading-icon"
              : "sval-settings-section-title"}
            id=${heading}
          >
            ${this.config.icon
              ? html`<img src=${iconURL(this.config.icon)} alt="" />`
              : nothing}${words.label}
          </h2>`
        : nothing}
      ${words.description
        ? html`<p class="sval-settings-section-description">
            ${words.description}${this.config.supportPage
              ? html` <a
                  is="moz-support-link"
                  support-page=${this.config.supportPage}
                ></a>`
              : nothing}
          </p>`
        : nothing}
      ${this.rowsTemplate(plain)}
      ${advanced.length
        ? html`<sval-advanced>${this.rowsTemplate(advanced)}</sval-advanced>`
        : nothing}
    </section>`;
  }
}

customElements.define("sval-settings-section", SvalSettingsSection);
