/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Takes where a page is read (`SvalHandoffChild`) to `SvalDirectPlaces`,
 * which decides whether the user's other devices hear of it.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalDirectPlaces:
    "moz-src:///browser/components/sval/SvalDirectPlaces.sys.mjs",
});

/** Passes each page's reading on. */
export class SvalHandoffParent extends JSWindowActorParent {
  /**
   * @param {object} message
   * @param {string} message.name
   * @param {object} message.data
   */
  receiveMessage({ name, data }) {
    const browser = this.browsingContext.top.embedderElement;
    if (name === "SvalHandoff:Read" && browser) {
      lazy.SvalDirectPlaces.read(browser, data);
    }
  }
}
