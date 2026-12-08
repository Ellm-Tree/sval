/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * General's Performance: when `SvalBatterySaver` turns on, as one radio
 * group over its mode pref, then hardware acceleration. The
 * header's Battery Saver popover links here, as `general-batterySaver`,
 * which {@link show} shows.
 *
 * `settings-page.mjs` loads this as a classic script into Settings and calls
 * `register` once Firefox's settings exist.
 */

"use strict";

{
  const { MODE_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalBatterySaver.sys.mjs"
  );

  const GROUP_ID = "svalPerformance";
  const SETTING_ID = "svalBatterySaverMode";
  const HW_SETTING_ID = "svalHardwareAcceleration";

  window.SvalBatterySaverSettings = {
    GROUP_ID,

    register() {
      const { Preferences, SettingGroupManager } = window;
      if (Preferences.getSetting(SETTING_ID)) {
        return;
      }
      Preferences.addAll([{ id: MODE_PREF, type: "string" }]);
      Preferences.addSetting({ id: SETTING_ID, pref: MODE_PREF });
      // Firefox's settings add the pref, inverted.
      Preferences.addSetting({
        id: HW_SETTING_ID,
        pref: "layers.acceleration.disabled",
      });

      SettingGroupManager.registerGroups({
        [GROUP_ID]: {
          headingLevel: 2,
          icon: "performance",
          controlAttrs: {
            label: "Battery and performance",
            searchkeywords:
              "battery saver power energy plugged unplugged performance hardware acceleration",
          },
          items: [
            {
              id: SETTING_ID,
              control: "sval-choice",
              controlAttrs: {
                label: "Turn on Battery Saver",
                description:
                  "Battery Saver makes your battery last longer. While Battery Saver is on, Sval draws fewer frames on a fast screen, slows tabs in the background, and puts a Workspace to sleep 30 minutes after you leave it.",
              },
              options: [
                {
                  value: "unplugged",
                  controlAttrs: { label: "When your computer is on battery" },
                },
                { value: "always", controlAttrs: { label: "Always" } },
                { value: "never", controlAttrs: { label: "Never" } },
              ],
            },
            // Firefox's switch for its recommended settings only shows or
            // hides this one, so the card offers this one itself.
            {
              id: HW_SETTING_ID,
              controlAttrs: {
                label: "Use hardware acceleration",
                description:
                  "Sval draws pages and video with your computer's graphics chip. If pages look wrong or video stutters, turn hardware acceleration off and restart Sval.",
              },
            },
          ],
        },
      });
    },

    /** Shows General's parts an address names: Battery Saver. */
    init() {
      window.SvalSettingsPage.registerParts("general", {
        show: async part => {
          if (part !== "batterySaver") {
            return false;
          }
          await this.show();
          return true;
        },
      });
    },

    /** Scrolls to the section and puts the caret on its choice. */
    async show() {
      const section = document.querySelector(
        `sval-settings-section[group-id="${GROUP_ID}"]`
      );
      if (!section) {
        return;
      }
      await section.updateComplete;
      section.scrollIntoView();
      section.querySelector(`#sval-setting-${SETTING_ID} sval-choice`)?.focus();
    },
  };
}
