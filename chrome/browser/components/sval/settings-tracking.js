/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Privacy and protection's sections drawn from configs: data breach
 * warnings, private windows, and, in the category's Advanced, more tracking
 * protection and bookmarklets. Firefox's tracking prefs are drawn as the
 * switches and selects `SvalTrackingSettings` lists, each read from and
 * written to the prefs it stands for: the switches in More tracking
 * protection, and the fingerprinting choice, which the Fingerprinting
 * section holds. The cookie choice is Cookies and site data's
 * (`settings-cookies.js`), which writes through {@link writeTracking}.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const { prefSetting } = window.SvalSettingsHelpers;

  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    ALWAYS_PRIVATE_PREF:
      "moz-src:///browser/components/sval/SvalAlwaysPrivate.sys.mjs",
    BOOKMARKLETS_PREF:
      "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
    BREACH_WARNINGS_PREF:
      "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs",
    ContentBlockingPrefs:
      "moz-src:///browser/components/protections/ContentBlockingPrefs.sys.mjs",
    SvalTrackingSettings:
      "moz-src:///browser/components/sval/SvalTrackingSettings.sys.mjs",
  });

  /**
   * @param {string} name A boolean or integer pref.
   * @returns {boolean|number}
   */
  function readPref(name) {
    return Services.prefs.getPrefType(name) === Ci.nsIPrefBranch.PREF_INT
      ? Services.prefs.getIntPref(name)
      : Services.prefs.getBoolPref(name);
  }

  /**
   * Writes `value`, or clears the user value when `value` is the default:
   * `ContentBlockingPrefs.prefsMatch` reads a pref with a user value as
   * changed, whatever the value.
   *
   * @param {string} name
   * @param {boolean|number} value
   */
  function writePref(name, value) {
    const defaults = Services.prefs.getDefaultBranch("");
    const isInt = typeof value === "number";
    const fallback = isInt
      ? defaults.getIntPref(name, NaN)
      : defaults.getBoolPref(name, !value);
    if (value === fallback) {
      Services.prefs.clearUserPref(name);
    } else if (isInt) {
      Services.prefs.setIntPref(name, value);
    } else {
      Services.prefs.setBoolPref(name, value);
    }
  }

  /**
   * Writes tracking prefs, then lets Firefox's level read them.
   * `ContentBlockingPrefs` observes only some of these prefs, and a level
   * left at standard or strict is written back over them at the next start.
   *
   * @param {Array<[string, boolean|number]>} entries Each pref and its value.
   */
  function writeTracking(entries) {
    for (const [name, value] of entries) {
      writePref(name, value);
    }
    lazy.ContentBlockingPrefs.matchCBCategory();
  }

  /**
   * Has `emitChange` run whenever one of `names` changes, and returns what
   * stops it, as a setting's `setup` does.
   *
   * @param {string[]} names
   * @param {function(): void} emitChange
   * @returns {function(): void}
   */
  function observePrefs(names, emitChange) {
    for (const name of names) {
      Services.prefs.addObserver(name, emitChange);
    }
    return () => {
      for (const name of names) {
        Services.prefs.removeObserver(name, emitChange);
      }
    };
  }

  /**
   * Adds setting `id` for one of `SvalTrackingSettings`' switches, on while
   * every pref it writes reads on. The pref that is locked hides it, as a
   * locked pref hides any setting.
   *
   * @param {string} id
   * @param {{[pref: string]: Array}} prefs Each pref, with its value on and
   *   off.
   */
  function addTrackingSwitch(id, prefs) {
    const names = Object.keys(prefs);
    window.Preferences.addSetting({
      id,
      get: () =>
        Object.entries(prefs).every(([name, [on]]) => readPref(name) === on),
      set: on => {
        const index = on ? 0 : 1;
        writeTracking(
          Object.entries(prefs).map(([name, values]) => [name, values[index]])
        );
      },
      visible: () => !names.some(name => Services.prefs.prefIsLocked(name)),
      setup: emitChange => observePrefs(names, emitChange),
    });
  }

  /**
   * Adds setting `id` for one of `SvalTrackingSettings`' choices: the option
   * whose prefs all read as it gives them, written with what goes with it.
   *
   * @param {string} id
   * @param {Array} options As `SvalTrackingSettings.CHOICES` gives them.
   */
  function addTrackingChoice(id, options) {
    const names = [
      ...new Set(
        options.flatMap(([, prefs, also]) => [
          ...Object.keys(prefs),
          ...Object.keys(also),
        ])
      ),
    ];
    window.Preferences.addSetting({
      id,
      get: () =>
        options.find(([, prefs]) =>
          Object.entries(prefs).every(
            ([name, value]) => readPref(name) === value
          )
        )?.[0] ?? "",
      set: value => {
        const chosen = options.find(([option]) => option === value);
        if (chosen) {
          const [, prefs, also] = chosen;
          writeTracking(Object.entries({ ...prefs, ...also }));
        }
      },
      visible: () => !names.some(name => Services.prefs.prefIsLocked(name)),
      setup: emitChange => observePrefs(names, emitChange),
    });
  }

  /** What each of `SvalTrackingSettings`' switches is called. */
  const SWITCH_LABELS = new Map([
    [
      "sval-query-stripping",
      "Strip tracking parameters from the addresses you open",
    ],
    ["sval-bounce-tracking", "Block redirect tracking"],
    [
      "sval-referrer-trim",
      "Never send a page's full address to the next site you go to",
    ],
  ]);

  /**
   * The setting of the fingerprinting choice, which the Fingerprinting
   * section (`settings-fingerprinting.js`) holds.
   */
  const FP_WINDOWS = "svalFingerprintingWindows";

  window.SvalPrivacySettings = {
    FP_WINDOWS,
    writeTracking,

    register() {
      const { SettingGroupManager } = window;
      const { SWITCHES, CHOICES } = lazy.SvalTrackingSettings;
      const settingOf = id => `sval-tracking-${id}`;
      for (const [id, prefs] of SWITCHES) {
        addTrackingSwitch(settingOf(id), prefs);
      }
      addTrackingChoice(FP_WINDOWS, new Map(CHOICES).get("sval-fp-windows"));

      prefSetting("svalBreachWarnings", lazy.BREACH_WARNINGS_PREF);
      prefSetting("svalAlwaysPrivate", lazy.ALWAYS_PRIVATE_PREF);
      prefSetting(
        "svalPrivateNotifications",
        "dom.webnotifications.privateBrowsing.enabled"
      );
      prefSetting(
        "svalPrivateDeleteDownloads",
        "browser.download.deletePrivate"
      );
      prefSetting("svalBookmarklets", lazy.BOOKMARKLETS_PREF);

      // Firefox's tracking protection prefs that Enhanced Tracking
      // Protection's pages reached (protections spec §3.3), which the
      // Tracking section's Advanced holds (`settings-fingerprinting.js`).
      this.trackingItems = SWITCHES.map(([id]) => ({
        id: settingOf(id),
        advanced: true,
        controlAttrs: { id, label: SWITCH_LABELS.get(id) },
      }));

      SettingGroupManager.registerGroups({
        svalBreaches: {
          headingLevel: 2,
          icon: "site-alert",
          controlAttrs: {
            label: "Data breach warnings",
            searchkeywords: "breach pwned leak",
          },
          items: [
            {
              id: "svalBreachWarnings",
              controlAttrs: {
                id: "sval-breach-warnings",
                label: "Warn about sites with a data breach in the last year",
                description:
                  "Sval checks sites against Have I Been Pwned's list of breaches, which Sval downloads from Mozilla only while this warning is on.",
              },
            },
          ],
        },
        // Gecko's `dom.webnotifications.privateBrowsing.enabled`, which Sval
        // ships off: a notification is shown by the system, outside the
        // private window.
        svalPrivateWindows: {
          headingLevel: 2,
          icon: "private",
          controlAttrs: {
            label: "Private windows",
            searchkeywords:
              "private notifications downloads always private browsing mode",
          },
          items: [
            {
              id: "svalAlwaysPrivate",
              controlAttrs: {
                id: "sval-always-private",
                label: "Open every new window as a private window",
                description:
                  "Private windows have your Favorites and leave out your Workspaces and pins. Windows that are already open don't change.",
              },
            },
            {
              id: "svalPrivateNotifications",
              controlAttrs: {
                id: "sval-private-notifications",
                label: "Let websites send notifications from private windows",
                description:
                  "Your system shows each notification outside the private window, and keeps the notification after the window closes.",
              },
            },
            {
              id: "svalPrivateDeleteDownloads",
              controlAttrs: {
                id: "sval-private-delete-downloads",
                label:
                  "Delete files downloaded in a private window when the window closes",
              },
            },
          ],
        },
        svalBookmarklets: {
          headingLevel: 2,
          icon: "favorite",
          controlAttrs: {
            label: "Bookmarklets",
            searchkeywords: "bookmarklet javascript favorites",
          },
          items: [
            {
              id: "svalBookmarklets",
              controlAttrs: {
                id: "sval-bookmarklets",
                label: "Run bookmarklets from Favorites",
              },
            },
          ],
        },
      });
    },
  };
}
