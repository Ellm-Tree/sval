/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Takes that a page is used, and where it is read (`SvalHandoffChild`), to
 * `SvalDirectPlaces`, which decides whether the user's other devices hear of
 * it, and whether a page Sval scrolled is at the place asked for, which its
 * message says.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalDirectPlaces:
    "moz-src:///browser/components/sval/SvalDirectPlaces.sys.mjs",
});

/** Passes on each page's use and reading, and how each scroll Sval made ended. */
export class SvalHandoffParent extends JSWindowActorParent {
  /**
   * @param {object} message
   * @param {string} message.name
   * @param {object} message.data
   */
  receiveMessage({ name, data }) {
    const browser = this.browsingContext.top.embedderElement;
    if (!browser) {
      return;
    }
    if (name === "SvalHandoff:Read") {
      // Another device opens this address, so it is the one Gecko holds to the
      // page's origin: a page's process could name any site in its message.
      const url = this.manager.documentURI?.spec;
      lazy.SvalDirectPlaces.read(browser, { ...data, url });
    } else if (name === "SvalHandoff:Used") {
      lazy.SvalDirectPlaces.use(browser);
    } else if (name === "SvalHandoff:Scrolled") {
      lazy.SvalDirectPlaces.scrolled(browser, data);
    }
  }
}
