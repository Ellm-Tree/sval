/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Archiving idle tabs in Workspaces and idle Peeks (idle-tab archive spec
 * §5, archive controls spec §2), drawn by `sval-settings-section` like the
 * rest of Settings. Every one is a synced pref (`SvalArchive`,
 * `SvalPeek`): checking a box chooses its default time, and how long the
 * Archive keeps a tab is always offered, because a workspace's own choice can
 * archive while the box is clear. The Peeks' rows sit in Links, under the
 * Peek switch (`peekItem`).
 *
 * `settings-page.mjs` loads this as a classic script into Settings and calls
 * `register` once Firefox's settings exist.
 */

"use strict";

{
  const {
    ARCHIVE_TIMES,
    AUTO_ARCHIVE_PREF,
    DEFAULT_CHOICE,
    GROUPS_AND_SPLITS_PREF,
    NEVER,
    RETENTION_DAYS,
    RETENTION_PREF,
  } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
  );

  const { IDLE_CHOICES, IDLE_PREF: PEEK_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
  );

  const GROUP_ID = "svalTabArchive";

  /** What checking Archive idle Peeks chooses, in minutes. */
  const PEEK_DEFAULT_MINUTES = 360;

  /** How each Peek time reads, by minutes. */
  const PEEK_TIMES = Object.freeze({
    60: "1 hour",
    360: "6 hours",
    1440: "1 day",
    10080: "1 week",
  });

  window.SvalArchiveSettings = {
    GROUP_ID,

    register() {
      const { Preferences, SettingGroupManager } = window;
      if (Preferences.getSetting("svalAutoArchive")) {
        return;
      }
      Preferences.addAll([
        { id: AUTO_ARCHIVE_PREF, type: "string" },
        { id: RETENTION_PREF, type: "int" },
        { id: GROUPS_AND_SPLITS_PREF, type: "bool" },
        { id: PEEK_PREF, type: "int" },
      ]);
      Preferences.addSetting({
        id: "svalAutoArchive",
        pref: AUTO_ARCHIVE_PREF,
        get: choice => choice !== NEVER,
        set: on => (on ? DEFAULT_CHOICE : NEVER),
      });
      Preferences.addSetting({
        id: "svalAutoArchiveAfter",
        pref: AUTO_ARCHIVE_PREF,
        deps: ["svalAutoArchive"],
        disabled: ({ svalAutoArchive }) => !svalAutoArchive.value,
        get: choice => (choice === NEVER ? DEFAULT_CHOICE : choice),
      });
      Preferences.addSetting({
        id: "svalArchiveGroupsAndSplits",
        pref: GROUPS_AND_SPLITS_PREF,
        deps: ["svalAutoArchive"],
        disabled: ({ svalAutoArchive }) => !svalAutoArchive.value,
      });
      Preferences.addSetting({
        id: "svalPeekArchive",
        pref: PEEK_PREF,
        get: minutes => minutes !== 0,
        set: on => (on ? PEEK_DEFAULT_MINUTES : 0),
      });
      Preferences.addSetting({
        id: "svalPeekArchiveAfter",
        pref: PEEK_PREF,
        deps: ["svalPeekArchive"],
        disabled: ({ svalPeekArchive }) => !svalPeekArchive.value,
        get: minutes => String(minutes || PEEK_DEFAULT_MINUTES),
        set: minutes => Number(minutes),
      });
      Preferences.addSetting({
        id: "svalArchiveRetention",
        pref: RETENTION_PREF,
        get: days => String(days),
        set: days => Number(days),
      });

      // Links' section holds this row, under the Peek switch.
      this.peekItem = {
        id: "svalPeekArchive",
        controlAttrs: { label: "Archive idle Peeks" },
        items: [
          {
            id: "svalPeekArchiveAfter",
            control: "sval-select",
            controlAttrs: { label: "A Peek is idle after" },
            options: IDLE_CHOICES.filter(minutes => minutes).map(minutes => ({
              value: String(minutes),
              controlAttrs: { label: PEEK_TIMES[minutes] },
            })),
          },
        ],
      };

      SettingGroupManager.registerGroups({
        [GROUP_ID]: {
          headingLevel: 2,
          icon: "archived",
          controlAttrs: {
            label: "Idle tabs",
            description:
              "Tabs you haven't used on any device leave their Workspace. You'll find them in History, under Archived Tabs.",
            searchkeywords:
              "archive idle tabs auto close unused groups splits never",
          },
          items: [
            {
              id: "svalAutoArchive",
              controlAttrs: { label: "Archive idle tabs in Workspaces" },
              items: [
                {
                  id: "svalAutoArchiveAfter",
                  control: "sval-select",
                  controlAttrs: { label: "A tab is idle after" },
                  options: ARCHIVE_TIMES.map(time => ({
                    value: time.value,
                    controlAttrs: { label: time.label.toLowerCase() },
                  })),
                },
                {
                  id: "svalArchiveGroupsAndSplits",
                  controlAttrs: {
                    label: "Also archive tabs in groups and Splits",
                    description:
                      "A tab you set to Never archive stays in its Workspace.",
                  },
                },
              ],
            },
            {
              id: "svalArchiveRetention",
              control: "sval-select",
              controlAttrs: { label: "Keep archived tabs for" },
              options: RETENTION_DAYS.map(days => ({
                value: String(days),
                controlAttrs: { label: `${days} days` },
              })),
            },
          ],
        },
      });
    },
  };
}
