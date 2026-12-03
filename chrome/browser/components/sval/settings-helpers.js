/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Plain functions more than one of Sval's settings scripts uses, as
 * `window.SvalSettingsHelpers`. `settings-page.mjs` loads this first, so each
 * of the others can take what it needs as its own block starts.
 */

"use strict";

{
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
    PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
    SvalPrivateJars:
      "moz-src:///browser/components/sval/SvalPrivateJars.sys.mjs",
  });

  /**
   * @param {number} n
   * @param {string} word
   * @returns {string} `n` and the word, plural unless `n` is 1.
   */
  const counted = (n, word) => `${n} ${word}${n === 1 ? "" : "s"}`;

  /**
   * This profile's browser windows that are not private, front to back. A
   * private window's panel holds a private session, which owns no engine, no
   * storage and no pairing (private-windows spec), so this page never binds to
   * one.
   *
   * @returns {object[]}
   */
  function profileWindows() {
    return lazy.BrowserWindowTracker.getOrderedWindows({ private: false });
  }

  /**
   * Sval's panel, in whichever of this profile's windows is running one.
   *
   * It owns the engine, the storage setting and adoption, all per profile,
   * so the page wants *a* panel: a tab session restore puts back into a
   * window whose panel never started, or has gone, is still a tab in a
   * profile where Sval is running.
   *
   * A panel is an answer only once it holds `settings`, the point in its
   * start past which everything the page reads exists, so one still
   * starting is skipped; this is read again on every call, so the page picks
   * up a panel that starts later.
   *
   * **Nothing in the page owns an engine, and nothing may acquire one.** The
   * panel owns it, one per profile: two engines for one device would undo
   * each other's deletions. Anything that touches the document is a call
   * into the panel whose words come back for the page to render.
   *
   * @returns {object|null} a started `SvalPanel`, or null if no window of this
   *   profile has one.
   */
  function profilePanel() {
    for (const win of profileWindows()) {
      if (win.SvalPanel?.settings) {
        return win.SvalPanel;
      }
    }
    return null;
  }

  /**
   * The profile's panel, waiting for one that is still starting.
   *
   * Waiting rather than refusing (spec §6.7): a code typed into a window
   * whose panel has not finished starting is not a state the user caused or
   * can act on, and the panel is moments away. `started` resolves whether
   * startup succeeded or failed, so this answers null only when no window of
   * this profile is running Sval.
   *
   * @returns {Promise<object|null>} a started `SvalPanel`, or null.
   */
  async function startedPanel() {
    if (profilePanel()) {
      return profilePanel();
    }
    await Promise.all(
      profileWindows()
        .map(win => win.SvalPanel?.started)
        .filter(Boolean)
    );
    return profilePanel();
  }

  /**
   * Whether every window is private ("Always use private browsing mode").
   * Sval then holds nothing on disk (private-windows spec), so storage,
   * syncing and pairing have nothing to act on, and pairing must not create
   * a key.
   *
   * @returns {boolean}
   */
  function isPrivateOnly() {
    return lazy.PrivateBrowsingUtils.permanentPrivateBrowsing;
  }

  /**
   * Whether the page is open in a private window. A site choice made there
   * is the window's alone or is not offered, since nothing a private window
   * does may be kept (private-windows spec).
   *
   * @returns {boolean}
   */
  function inPrivateWindow() {
    return lazy.PrivateBrowsingUtils.isContentWindowPrivate(window);
  }

  /**
   * Whose site choices the page shows and edits: in a private window, that
   * window's, each being a session of its own (`SvalPrivateJars`);
   * otherwise the stored ones, null.
   *
   * @returns {number|null}
   */
  function currentSiteSession() {
    return lazy.SvalPrivateJars.sessionOf(
      window.browsingContext.originAttributes
    );
  }

  /**
   * Adds setting `id` over pref `pref`, as a section's config names it, with
   * the pref added to `Preferences` first. A setting over a pref is drawn
   * by `sval-setting` from the pref's value, follows it as about:config or
   * sync moves it, and leaves the page while the pref is locked
   * (`Setting.visible`).
   *
   * @param {string} id
   * @param {string} pref
   * @param {object} [config] The rest of the setting's config.
   * @param {string} [config.type] The pref's type, `bool` unless given.
   * @returns {object} The setting.
   */
  function prefSetting(id, pref, { type = "bool", ...config } = {}) {
    const { Preferences } = window;
    if (!Preferences.get(pref)) {
      Preferences.add({ id: pref, type });
    }
    if (!Preferences.getSetting(id)) {
      Preferences.addSetting({ id, pref, ...config });
    }
    return Preferences.getSetting(id);
  }

  window.SvalSettingsHelpers = Object.freeze({
    counted,
    currentSiteSession,
    inPrivateWindow,
    isPrivateOnly,
    prefSetting,
    profilePanel,
    profileWindows,
    startedPanel,
  });
}
