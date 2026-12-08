/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Secure DNS card in Privacy and protection, drawn by
 * `sval-settings-section` like the rest of Settings. The choice is
 * `SvalSecureDns`'s, which the protection button's panel also offers. The
 * resolver, its status, the custom URL and the names that skip encrypted DNS
 * are Firefox's own DoH settings from `config/privacy.mjs`
 * (`dohProviderSelect`, `dohCustomProvider`, `dohStatusBox`,
 * `dohExceptionsButton`), so they keep Firefox's behaviour and the provider
 * list `DoHConfigController` gives them.
 *
 * Firefox's DoH group offers Default, Custom and Off, with fallback as a
 * checkbox under Custom; Sval offers its three choices as one radio group, so
 * the group is Sval's and its controls are Firefox's. Its provider select
 * reads the URL through `SvalSecureDns.canonicalURL`, so Mozilla's
 * Cloudflare URL reads as Cloudflare.
 *
 * `settings-page.mjs` loads this as a classic script into Settings and calls
 * `register` once Firefox's settings exist.
 */

"use strict";

{
  const { SvalSecureDns, CHOICES, MODE_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSecureDns.sys.mjs"
  );

  const GROUP_ID = "svalSecureDns";

  window.SvalSecureDnsSettings = {
    GROUP_ID,

    /**
     * Has an address that names the card (`privacy-secureDns`) show it, as
     * the protection button's panel sends the user there.
     */
    init() {
      window.SvalSettingsPage.registerParts("privacy", {
        show: async part => {
          if (part !== "secureDns") {
            return false;
          }
          await this.showSecureDns();
          return true;
        },
      });
    },

    /** Shows the card with the caret on its choice. */
    async showSecureDns() {
      const section = document.querySelector(
        `sval-settings-section[group-id="${GROUP_ID}"]`
      );
      if (!section) {
        return;
      }
      await section.updateComplete;
      section.scrollIntoView();
      section
        .querySelector("#sval-setting-svalSecureDnsChoice sval-choice")
        ?.focus();
    },

    register() {
      const { Preferences, SettingGroupManager } = window;
      if (Preferences.getSetting("svalSecureDnsChoice")) {
        return;
      }
      Preferences.addSetting({
        id: "svalSecureDnsChoice",
        pref: MODE_PREF,
        get: mode => SvalSecureDns.choiceOf(mode),
        set: value => SvalSecureDns.modeOf(value),
      });
      // The resolver and what goes with it matter only to encrypted DNS.
      Preferences.addSetting({
        id: "svalSecureDnsResolver",
        deps: ["svalSecureDnsChoice"],
        visible: ({ svalSecureDnsChoice }) =>
          svalSecureDnsChoice.value !== "network",
      });

      SettingGroupManager.registerGroups({
        [GROUP_ID]: {
          headingLevel: 2,
          icon: "site-network",
          controlAttrs: {
            label: "Secure DNS",
            description:
              "Choose how Sval looks up the address of every site you visit.",
            searchkeywords: "dns doh trr dns over https resolver ech",
          },
          items: [
            {
              id: "svalSecureDnsChoice",
              control: "sval-choice",
              controlAttrs: { "aria-label": "Secure DNS" },
              options: CHOICES.map(choice => ({
                value: choice.value,
                controlAttrs: {
                  label: choice.label,
                  description: choice.description,
                },
              })),
            },
            {
              id: "svalSecureDnsResolver",
              control: "moz-fieldset",
              controlAttrs: { label: "Resolver" },
              items: [
                {
                  id: "dohStatusBox",
                  control: "moz-message-bar",
                  controlAttrs: { role: "status" },
                },
                {
                  id: "dohProviderSelect",
                  l10nId: "preferences-doh-select-resolver-label",
                  control: "sval-select",
                  // Fluent sets on Sval's elements only the attributes
                  // they name.
                  controlAttrs: { "data-l10n-attrs": "label" },
                },
                {
                  id: "dohCustomProvider",
                  control: "sval-field",
                  l10nId: "preferences-doh-custom-provider-label",
                },
                {
                  id: "dohExceptionsButton",
                  control: "moz-box-button",
                  controlAttrs: {
                    label: "Internal names",
                    description:
                      "These domains always use your network's DNS, like names on a home or work network.",
                  },
                },
              ],
            },
          ],
        },
      });
    },
  };
}
