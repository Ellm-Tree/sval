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
  const LOG_LEVELS = [
    ["Off", "Off"],
    ["Error", "Errors"],
    ["Warn", "Warnings"],
    ["Info", "Info"],
    ["Debug", "Debug"],
    ["All", "Everything"],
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
            label: "Release candidates",
            searchkeywords: "release candidate beta updates",
          },
          items: [
            {
              id: "svalReleaseCandidates",
              controlAttrs: {
                id: "sval-release-candidates",
                label: "Receive release candidate updates",
                description:
                  "Try each release before the release ships. Regular releases still arrive either way.",
              },
            },
          ],
        },
        svalLogLevel: {
          headingLevel: 2,
          icon: "profiler",
          controlAttrs: {
            label: "Diagnostics log level",
            searchkeywords: "log console debug diagnostics",
          },
          items: [
            {
              id: "svalLogLevel",
              control: "sval-select",
              controlAttrs: {
                id: "sval-loglevel",
                label: "Choose how much Sval writes to the Browser Console",
              },
              options: LOG_LEVELS.map(([value, label]) => ({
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
            label: "Advanced preferences",
            description: "A wrong value in about:config can break Sval.",
            searchkeywords: "about:config preferences",
          },
          items: [
            {
              id: "svalAboutConfig",
              control: "sval-button",
              controlAttrs: {
                id: "sval-advanced-open",
                label: "Open about:config",
              },
            },
          ],
        },
        svalTroubleshooting: {
          headingLevel: 2,
          icon: "info",
          controlAttrs: {
            label: "Troubleshooting information",
            description:
              "See details about Sval and your computer to share when you report a problem.",
            searchkeywords: "about:support troubleshooting support diagnostics",
          },
          items: [
            {
              id: "svalTroubleshooting",
              control: "sval-button",
              controlAttrs: {
                id: "sval-troubleshooting-open",
                label: "Open about:support",
              },
            },
          ],
        },
      });
    },
  };
}
