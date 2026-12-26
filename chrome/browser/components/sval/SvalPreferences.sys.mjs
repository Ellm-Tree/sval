/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What other code asks about Settings, Sval's own page at
 * `about:preferences` (`settings/settings.xhtml`, spec §10.8).
 */

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
});

/**
 * The addresses `about:preferences` answers to. `about:settings` is the same
 * page under its other name (`AboutRedirector.cpp`'s `kRedirMap`).
 */
const PREFERENCES_URLS = ["about:preferences", "about:settings"];

/**
 * Whether `spec` is the preferences page, whatever its hash or query.
 *
 * @param {string} spec
 * @returns {boolean}
 */
function isPreferencesURL(spec) {
  return PREFERENCES_URLS.some(
    url =>
      spec === url || spec.startsWith(`${url}#`) || spec.startsWith(`${url}?`)
  );
}

export const SvalPreferences = {
  isPreferencesURL,

  /**
   * The Settings tab of the workspace `win` shows, which opening Settings
   * brings forward. The window also holds hidden tabs of workspaces it has
   * left, and selecting one of those takes the window to its workspace
   * (`SvalWindowWorkspace.keptTabShown`).
   *
   * @param {Window} win A browser window.
   * @returns {Element|undefined}
   */
  settingsTabIn(win) {
    return lazy.SvalTabBrowser.of(win).visibleTabs.find(tab =>
      isPreferencesURL(tab.linkedBrowser?.currentURI?.spec ?? "")
    );
  },

  /**
   * The form data the session store may keep and put back for a tab, or null
   * for Settings'. The session store sets each saved field back once the page
   * loads and fires `input` on it (`SessionStoreUtils::RestoreFormData`), and
   * a switch or field in Settings writes its pref on `input`. Settings' saved
   * fields are the prefs as they were when the tab was last saved, so putting
   * them back would undo every change made since. The prefs are what Settings
   * shows, so nothing of Settings needs keeping.
   *
   * @param {?object} formdata A tab's `formdata`, whose `url` is its page's
   *   address without the fragment.
   * @returns {?object}
   */
  restorableFormData(formdata) {
    return formdata && isPreferencesURL(formdata.url ?? "") ? null : formdata;
  },
};
