/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * "Open every new window as a private window" (private-windows spec). Being
 * private is a window's own state, so nothing else about Sval differs: the
 * profile's engine runs and syncs, and a window already open stays as it is.
 *
 * Gecko decides, in the one function that opens every browser window
 * (`nsWindowWatcher::OpenWindowInternal`): a caller that says `private` or
 * `non-private` is taken at its word, and any other window is private while
 * {@link ALWAYS_PRIVATE_PREF} is on. The callers that say `non-private` are
 * those whose window can be nothing else: one for a Workspace, an agent, a
 * tab moved out of a normal window, a normal window brought back, or a page
 * in a normal window that opens one. `SvalAlwaysPrivate.on` is for code that
 * chooses among the open windows, or a new window's first page.
 *
 * Gecko's own "always private" (`browser.privatebrowsing.autostart`) starts
 * the whole browser another way, and Sval never leaves it on.
 */

/** Whether every new window is private. A policy can lock it either way. */
export const ALWAYS_PRIVATE_PREF = "browser.sval.privateWindows.always";

const GECKO_PREF = "browser.privatebrowsing.autostart";

export const SvalAlwaysPrivate = {
  /** @returns {boolean} whether a new window opens as a private one. */
  get on() {
    return Services.prefs.getBoolPref(ALWAYS_PRIVATE_PREF, false);
  },

  /**
   * `--private`: every window opened until Sval quits is private. The pref is
   * locked on for the run, so a stored `false` can't turn it off, and a lock
   * lasts as long as the process. Gecko saves what the user chose while a pref
   * is locked, and saves it even where it equals the default because the pref
   * is sticky. A policy's own lock stands.
   */
  turnOnForThisRun() {
    if (Services.prefs.prefIsLocked(ALWAYS_PRIVATE_PREF)) {
      return;
    }
    Services.prefs.getDefaultBranch("").setBoolPref(ALWAYS_PRIVATE_PREF, true);
    Services.prefs.lockPref(ALWAYS_PRIVATE_PREF);
  },

  /**
   * Moves a profile that has Gecko's setting on to Sval's, before the first
   * window opens (`SvalStartup`).
   */
  moveGeckoSetting() {
    if (!Services.prefs.prefHasUserValue(GECKO_PREF)) {
      return;
    }
    if (Services.prefs.getBoolPref(GECKO_PREF)) {
      Services.prefs.setBoolPref(ALWAYS_PRIVATE_PREF, true);
    }
    Services.prefs.clearUserPref(GECKO_PREF);
  },
};
