/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * About Sval's sections drawn from configs: release candidates, after
 * Firefox's update settings, and in the category's Advanced, the
 * diagnostics log level and the ways to about:config and to
 * about:support.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const { prefSetting } = window.SvalSettingsHelpers;
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings.ftl");

  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
    SVAL_LOG_LEVEL_PREF: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    UpdateUtils: "resource://gre/modules/UpdateUtils.sys.mjs",
  });

  /**
   * Release candidates: on, the updater reads the beta feed, which carries
   * every candidate and every release (update-release-candidates.patch).
   */
  const RELEASE_CANDIDATES_PREF = "browser.sval.update.releaseCandidates";

  /** How much `SvalLog` writes, with each level's name. */
  const logLevels = () => [
    ["Off", text("settings-log-level-off")],
    ["Error", text("settings-log-level-error")],
    ["Warn", text("settings-log-level-warn")],
    ["Info", text("settings-log-level-info")],
    ["Debug", text("settings-log-level-debug")],
    ["All", text("settings-log-level-all")],
  ];

  window.SvalAboutSettings = {
    register() {
      const { Preferences, SettingGroupManager } = window;
      // Only where Sval updates itself on the release channel, the
      // condition Firefox's own update settings show on
      // (`UpdatesHelpers.showUpdatesSettings`). A .deb or .rpm updates
      // through its package manager, and a development build never updates.
      prefSetting("svalReleaseCandidates", RELEASE_CANDIDATES_PREF, {
        visible: () =>
          lazy.AppConstants.MOZ_UPDATER &&
          !Services.sysinfo.getProperty("isPackagedApp") &&
          lazy.UpdateUtils.UpdateChannel === "release",
      });
      prefSetting("svalLogLevel", lazy.SVAL_LOG_LEVEL_PREF, {
        type: "string",
      });
      for (const [id, url] of [
        ["svalAboutConfig", "about:config"],
        ["svalTroubleshooting", "about:support"],
      ]) {
        if (!Preferences.getSetting(id)) {
          Preferences.addSetting({
            id,
            onUserClick: () =>
              window.browsingContext.topChromeWindow?.openTrustedLinkIn(
                url,
                "tab"
              ),
          });
        }
      }

      SettingGroupManager.registerGroups({
        svalUpdates: {
          headingLevel: 2,
          icon: "update",
          controlAttrs: {
            label: text("settings-release-candidates-label"),
            searchkeywords: text("settings-release-candidates-keywords"),
          },
          items: [
            {
              id: "svalReleaseCandidates",
              controlAttrs: {
                id: "sval-release-candidates",
                label: text("settings-release-candidates-receive-label"),
                description: text(
                  "settings-release-candidates-receive-description"
                ),
              },
            },
          ],
        },
        svalLogLevel: {
          headingLevel: 2,
          icon: "profiler",
          controlAttrs: {
            label: text("settings-log-level-label"),
            searchkeywords: text("settings-log-level-keywords"),
          },
          items: [
            {
              id: "svalLogLevel",
              control: "sval-select",
              controlAttrs: {
                id: "sval-loglevel",
                label: text("settings-log-level-choose"),
              },
              options: logLevels().map(([value, label]) => ({
                value,
                controlAttrs: { label },
              })),
            },
          ],
        },
        svalAboutConfig: {
          headingLevel: 2,
          icon: "settings",
          controlAttrs: {
            label: text("settings-about-config-label"),
            description: text("settings-about-config-description"),
            searchkeywords: text("settings-about-config-keywords"),
          },
          items: [
            {
              id: "svalAboutConfig",
              control: "sval-button",
              controlAttrs: {
                id: "sval-advanced-open",
                label: text("settings-about-config-open"),
              },
            },
          ],
        },
        svalTroubleshooting: {
          headingLevel: 2,
          icon: "info",
          controlAttrs: {
            label: text("settings-troubleshooting-label"),
            description: text("settings-troubleshooting-description"),
            searchkeywords: text("settings-troubleshooting-keywords"),
          },
          items: [
            {
              id: "svalTroubleshooting",
              control: "sval-button",
              controlAttrs: {
                id: "sval-troubleshooting-open",
                label: text("settings-troubleshooting-open"),
              },
            },
          ],
        },
      });
    },
  };
}
