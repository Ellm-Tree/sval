/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Satellite Feeds in Settings › Tabs (feeds spec §4): whether a new RSS
 * Satellite Feed hides each post once it is read. A synced pref, and only
 * the default: each feed keeps its own choice, which New Satellite Feed
 * starts at this one.
 *
 * `settings-page.mjs` loads this as a classic script into Settings and calls
 * `register` once Firefox's settings exist.
 */

"use strict";

{
  const { HIDE_READ_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFeeds.sys.mjs"
  );

  const GROUP_ID = "svalFeeds";

  window.SvalFeedsSettings = {
    GROUP_ID,

    register() {
      const { Preferences, SettingGroupManager } = window;
      if (Preferences.getSetting("svalFeedsHideRead")) {
        return;
      }
      Preferences.addAll([{ id: HIDE_READ_PREF, type: "bool" }]);
      Preferences.addSetting({
        id: "svalFeedsHideRead",
        pref: HIDE_READ_PREF,
      });
      SettingGroupManager.registerGroups({
        [GROUP_ID]: {
          headingLevel: 2,
          icon: "satellite-feed",
          controlAttrs: {
            label: "Satellite Feeds",
            searchkeywords: "satellite feeds rss atom read hide posts",
          },
          items: [
            {
              id: "svalFeedsHideRead",
              controlAttrs: {
                label: "Hide RSS posts after you read them",
              },
            },
          ],
        },
      });
    },
  };
}
