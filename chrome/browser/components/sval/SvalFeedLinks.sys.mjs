/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The RSS and Atom feeds a page names in its `<link rel="alternate">`
 * elements, which New group offers as a Satellite Feed (feeds spec §4).
 * Firefox ESR has no feed detection of its own, so `SvalFeedLinksChild`
 * reads the links when asked, and nothing runs in a page until then.
 */

const ACTOR = "SvalFeedLinks";

let registered = false;

export const SvalFeedLinks = {
  /** Registers the actor. Runs once, at startup. */
  init() {
    if (registered) {
      return;
    }
    registered = true;
    ChromeUtils.registerWindowActor(ACTOR, {
      child: {
        esModuleURI:
          "moz-src:///browser/components/sval/SvalFeedLinksChild.sys.mjs",
      },
      allFrames: false,
      remoteTypes: ["web", "webIsolated", "webCOOP+COEP"],
    });
  },

  /**
   * The first feed the page in `browser` names, or null: for a page Sval
   * can't ask, such as one of its own, or one that names none.
   *
   * @param {?Element} browser A tab's browser.
   * @returns {Promise<?string>} The feed's address.
   */
  async firstFeed(browser) {
    let actor;
    try {
      actor =
        browser?.browsingContext?.currentWindowGlobal?.getActor(ACTOR) ?? null;
    } catch {
      // The page's process type is not one the actor is registered for.
      return null;
    }
    if (!actor) {
      return null;
    }
    try {
      const [url] = await actor.sendQuery("feeds");
      return url ?? null;
    } catch {
      // The page went away while it was asked.
      return null;
    }
  },
};
