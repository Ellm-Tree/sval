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

  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings.ftl");

  const GROUP_ID = "svalTabArchive";

  /** What checking Archive idle Peeks chooses, in minutes. */
  const PEEK_DEFAULT_MINUTES = 360;

  /** How each Peek time reads, by minutes. */
  const peekTimes = () =>
    Object.freeze({
      60: text("settings-archive-peeks-after-hour"),
      360: text("settings-archive-peeks-after-six-hours"),
      1440: text("settings-archive-peeks-after-day"),
      10080: text("settings-archive-peeks-after-week"),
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
        controlAttrs: { label: text("settings-archive-peeks") },
        items: [
          {
            id: "svalPeekArchiveAfter",
            control: "sval-select",
            controlAttrs: { label: text("settings-archive-peeks-after") },
            options: IDLE_CHOICES.filter(minutes => minutes).map(minutes => ({
              value: String(minutes),
              controlAttrs: { label: peekTimes()[minutes] },
            })),
          },
        ],
      };

      SettingGroupManager.registerGroups({
        [GROUP_ID]: {
          headingLevel: 2,
          icon: "archived",
          controlAttrs: {
            label: text("settings-archive-label"),
            description: text("settings-archive-description"),
            searchkeywords: text("settings-archive-keywords"),
          },
          items: [
            {
              id: "svalAutoArchive",
              controlAttrs: { label: text("settings-archive-tabs") },
              items: [
                {
                  id: "svalAutoArchiveAfter",
                  control: "sval-select",
                  controlAttrs: { label: text("settings-archive-tabs-after") },
                  options: ARCHIVE_TIMES.map(time => ({
                    value: time.value,
                    // The times read here as they do in a sentence, each a
                    // message named for its value.
                    controlAttrs: {
                      label: text(`settings-archive-tabs-after-${time.value}`),
                    },
                  })),
                },
                {
                  id: "svalArchiveGroupsAndSplits",
                  controlAttrs: {
                    label: text("settings-archive-groups-label"),
                    description: text("settings-archive-groups-description"),
                  },
                },
              ],
            },
            {
              id: "svalArchiveRetention",
              control: "sval-select",
              controlAttrs: { label: text("settings-archive-keep") },
              options: RETENTION_DAYS.map(days => ({
                value: String(days),
                controlAttrs: {
                  label: text("settings-archive-keep-days", { days }),
                },
              })),
            },
          ],
        },
      });
    },
  };
}
