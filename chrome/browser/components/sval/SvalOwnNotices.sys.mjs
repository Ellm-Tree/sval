/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What Sval says about itself on the notices button (messages spec §5): a
 * pairing that ended without joining, and a default search engine Sval had
 * to change. Neither is about a page or a window, so each is a notice of the
 * whole app, which every window shows until the user answers it.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  removeNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
  showNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
});

const PAIRING_NOTICE = "pairing-ended";
const SEARCH_NOTICE = "search-engine-changed";

/** Why a pairing ended, by the reason {@link sayPairingEnded} is given. */
const PAIRING_ENDED = {
  refused: "The code from your other device didn't work.",
  stopped: "Sval stopped looking for the code from your other device.",
};

/**
 * Says that the pairing first run left claiming ended without joining, with
 * the way to pair again. Settings pairs only through an ordinary window, so
 * the button opens Settings in one, whichever window it is pressed in.
 *
 * @param {"refused"|"stopped"} why Whether the code was refused, or no
 *   ordinary window was left to claim it.
 */
export function sayPairingEnded(why) {
  lazy.showNotice(
    PAIRING_NOTICE,
    PAIRING_ENDED[why],
    [
      {
        key: "enter-code",
        label: "Enter code again",
        run: async () => {
          const win = await lazy.SvalPeek.ordinaryWindow();
          win.SvalPanel.openSettingsPage("claim");
        },
      },
      { key: "dismiss", label: "Not now" },
    ],
    {
      place: "toolbar",
      title: "This device isn't syncing with your other device",
      icon: "sync",
    }
  );
}

/** Takes the pairing notice away once this device has joined another. */
export function forgetPairingEnded() {
  lazy.removeNotice(PAIRING_NOTICE);
}

function saySearchEngineChanged(text) {
  lazy.showNotice(
    SEARCH_NOTICE,
    text,
    [
      {
        key: "search-settings",
        label: "Search settings",
        run: async () => {
          const win = await lazy.SvalPeek.ordinaryWindow();
          win.openPreferences("paneSearch");
        },
      },
      { key: "dismiss", label: "OK" },
    ],
    {
      place: "toolbar",
      title: "Your search engine changed",
      icon: "search",
    }
  );
}

/**
 * Says that the default search engine is gone and another took its place.
 *
 * @param {string} oldEngine
 * @param {string} newEngine
 */
export function saySearchEngineRemoved(oldEngine, newEngine) {
  saySearchEngineChanged(
    `${oldEngine} is no longer available in Sval. You now search with ${newEngine}.`
  );
}

/**
 * Says that the search settings could not be read, so the default search
 * engine went back to Sval's own.
 *
 * @param {string} newEngine
 */
export function saySearchSettingsReset(newEngine) {
  saySearchEngineChanged(
    `Sval couldn't read your search settings. You now search with ${newEngine}.`
  );
}
