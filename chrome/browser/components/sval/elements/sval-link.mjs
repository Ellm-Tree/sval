/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { html, ifDefined } from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";

/**
 * Sval's link: a real `<a href>` in the shadow root, which takes the focus
 * (`delegatesFocus`), Enter and the accessible role, around the element's
 * own content. A click reaches listeners on the element, which may cancel
 * it and go where the link names themselves, as Settings does for its own
 * pages.
 *
 * Attributes:
 * - `href`: where the link leads.
 * - `look`: `accent` (the default), in the accent colour, or `plain`, in the
 *   page's ink until it is pointed at or focused.
 *
 * `aria-label`, `aria-describedby` and `title` move to the inner link, as
 * `sval-button`'s do, so the element has no accessible of its own.
 *
 * `sval-link.css` draws it from the `--sval-link-*` tokens.
 */
export class SvalLink extends MozLitElement {
  static shadowRootOptions = {
    ...MozLitElement.shadowRootOptions,
    delegatesFocus: true,
  };

  static properties = {
    href: { type: String },
    look: { type: String, reflect: true },
    ariaLabel: { type: String, mapped: true },
    ariaDescribedBy: { type: String, mapped: true },
    title: { type: String, mapped: true },
  };

  static queries = {
    linkEl: "a",
  };

  constructor() {
    super();
    this.look = "accent";
  }

  connectedCallback() {
    super.connectedCallback();
    // Ids resolve in the element's tree, which it has once connected.
    this.requestUpdate();
  }

  /** Clicks the inner link, as a click on a native link would. */
  click() {
    if (this.isConnected) {
      this.performUpdate();
    }
    this.linkEl?.click();
  }

  /**
   * Focuses the inner link, which an element created in the same task has
   * yet to draw.
   *
   * @param {FocusOptions} [options]
   */
  focus(options) {
    if (this.isConnected) {
      this.performUpdate();
    }
    this.linkEl?.focus(options);
  }

  #elementsFor(ids) {
    const root = this.getRootNode();
    if (!ids || !root.getElementById) {
      return null;
    }
    return ids
      .split(/\s+/)
      .filter(Boolean)
      .map(id => root.getElementById(id))
      .filter(Boolean);
  }

  updated(changes) {
    super.updated(changes);
    this.linkEl.ariaDescribedByElements = this.#elementsFor(
      this.ariaDescribedBy
    );
  }

  render() {
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/elements/sval-link.css"
      />
      <a
        part="link"
        href=${ifDefined(this.href ?? undefined)}
        aria-label=${ifDefined(this.ariaLabel ?? undefined)}
        title=${ifDefined(this.title ?? undefined)}
        ><slot></slot
      ></a>
    `;
  }
}

customElements.define("sval-link", SvalLink);
