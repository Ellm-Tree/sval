/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The defaults at the top of Sites, drawn by
 * `sval-settings-section` like the rest of Settings, in the site menu's
 * controls (`SvalSiteControls`): what a site gets until it has a choice of
 * its own. JavaScript is Gecko's `javascript.enabled`, which
 * `SvalJavascript`'s site rules depart from; video and audio is the media
 * gate's default (protections spec §4.3). Each permission's default is the
 * `permissions.default.<type>` pref, which `SitePermissions.getDefault` and
 * `PermissionManager` answer a site with no choice from, offered with the
 * states the site menu offers. Pop-ups are Firefox's own
 * `popupAndRedirectPolicy` from `config/permissions-data.mjs`, and so are
 * pausing notifications and `enabledLNA`, which shows the local network
 * permissions where Firefox does.
 *
 * `settings-page.mjs` loads this as a classic script into Settings and calls
 * `register` once Firefox's settings exist.
 */

"use strict";

{
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings-sites.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    MEDIA_CHOICES:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    MEDIA_DEFAULT_PREF:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    PERMISSION_ICONS:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    SitePermissions: "resource:///modules/SitePermissions.sys.mjs",
    SvalJavascript: "moz-src:///browser/components/sval/SvalJavascript.sys.mjs",
    SvalSiteProtections:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    permissionLabel:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    permissionWords:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
  });

  const GROUP_ID = "svalSiteDefaults";

  /**
   * The permissions with a default, in the site menu's order, each with
   * whether only `enabledLNA` shows it. Pop-ups take their place among them.
   */
  const PERMISSIONS = [
    { type: "camera" },
    { type: "microphone" },
    { type: "geo" },
    { type: "desktop-notification" },
    { type: "popup" },
    { type: "local-network", lna: true },
    { type: "loopback-network", lna: true },
    { type: "xr" },
  ];

  /** @param {string} type */
  const settingOf = type => `svalSiteDefault-${type}`;

  /**
   * One row of the site menu's Permissions: the permission's glyph and
   * name, and its `sval-select`. `value` is the chosen state, as a string,
   * and a pick fires `change` from this row, the element `sval-setting`
   * reads the value of.
   */
  class SvalPermissionDefault extends HTMLElement {
    #select = htmlElement(document, "sval-select", {
      className: "sval-site-select",
    });

    static get observedAttributes() {
      return ["disabled"];
    }

    connectedCallback() {
      if (this.#select.isConnected) {
        return;
      }
      const ui = window.SvalSettingsUI;
      const label = this.getAttribute("label");
      this.#select.setAttribute("aria-label", label);
      this.#select.addEventListener("change", event => {
        event.stopPropagation();
        this.dispatchEvent(new Event("change", { bubbles: true }));
      });
      this.append(
        ui._glyph(this.getAttribute("icon"), "sval-site-perm-icon"),
        htmlElement(
          document,
          "span",
          { className: "sval-default-name" },
          label
        ),
        this.#select
      );
    }

    attributeChangedCallback() {
      this.#select.disabled = this.hasAttribute("disabled");
    }

    set choices(choices) {
      this.#select.options = choices;
    }

    get choices() {
      return this.#select.options;
    }

    set value(value) {
      this.#select.value = value;
    }

    get value() {
      return this.#select.value;
    }

    focus(options) {
      this.#select.focus(options);
    }
  }

  customElements.define("sval-permission-default", SvalPermissionDefault);

  /**
   * @param {string} type
   * @returns {Array<[string, string]>} The states the site menu offers for
   *   the permission, with Ask once, as `permissionWords` reads Unknown and
   *   Prompt alike.
   */
  function choicesOf(type) {
    const SP = lazy.SitePermissions;
    const words = lazy.permissionWords();
    const states = SP.getAvailableStates(type)
      .filter(state => words.has(state))
      .map(state => (state === SP.PROMPT ? SP.UNKNOWN : state));
    return [...new Set(states)].map(state => [String(state), words.get(state)]);
  }

  window.SvalSiteDefaultsSettings = {
    GROUP_ID,

    register() {
      const { Preferences, SettingGroupManager } = window;
      if (Preferences.getSetting("svalSiteJavascript")) {
        return;
      }
      const SP = lazy.SitePermissions;
      const jsPref = lazy.SvalJavascript.ENABLED_PREF;
      if (!Preferences.get(jsPref)) {
        Preferences.add({ id: jsPref, type: "bool" });
      }
      Preferences.addSetting({ id: "svalSiteJavascript", pref: jsPref });

      const sp = lazy.SvalSiteProtections;
      Preferences.addSetting({
        id: "svalSiteMedia",
        get: () => sp.mediaDefault(),
        set: value => sp.setMediaDefault(value),
        setup: emitChange => {
          Services.prefs.addObserver(lazy.MEDIA_DEFAULT_PREF, emitChange);
          return () =>
            Services.prefs.removeObserver(lazy.MEDIA_DEFAULT_PREF, emitChange);
        },
      });

      const prefTypes = PERMISSIONS.filter(({ type }) => type !== "popup");
      Preferences.addAll(
        prefTypes.map(({ type }) => ({
          id: `permissions.default.${type}`,
          type: "int",
        }))
      );
      for (const { type, lna } of prefTypes) {
        Preferences.addSetting({
          id: settingOf(type),
          pref: `permissions.default.${type}`,
          get: state => String(state === SP.PROMPT ? SP.UNKNOWN : state),
          set: state => Number(state),
          ...(lna && {
            deps: ["enabledLNA"],
            visible: ({ enabledLNA }) => enabledLNA.value,
          }),
        });
      }
      Preferences.addSetting({
        id: settingOf("popup"),
        deps: ["popupAndRedirectPolicy"],
        get: (_value, { popupAndRedirectPolicy }) =>
          String(popupAndRedirectPolicy.value ? SP.BLOCK : SP.ALLOW),
        set: (state, { popupAndRedirectPolicy }) => {
          popupAndRedirectPolicy.value = Number(state) === SP.BLOCK;
        },
        disabled: ({ popupAndRedirectPolicy }) =>
          popupAndRedirectPolicy.disabled,
      });
      Preferences.addSetting({ id: "svalSitePermissionDefaults" });

      SettingGroupManager.registerGroups({
        [GROUP_ID]: {
          headingLevel: 2,
          icon: "site-settings",
          controlAttrs: {
            label: text("settings-sites-defaults-heading"),
            description: text("settings-sites-defaults-description"),
            searchkeywords:
              "permissions javascript autoplay video audio camera microphone location notifications pop-ups popups",
          },
          items: [
            {
              id: "svalSiteJavascript",
              control: "sval-switch",
              controlAttrs: {
                label: text("settings-sites-defaults-javascript"),
                description: text(
                  "settings-sites-defaults-javascript-description"
                ),
              },
            },
            {
              id: "svalSiteMedia",
              control: "sval-choice",
              controlAttrs: {
                label: text("settings-sites-defaults-media"),
                look: "segments",
              },
              options: lazy.MEDIA_CHOICES.map(([value, label]) => ({
                value,
                controlAttrs: { label },
              })),
            },
            {
              id: "svalSitePermissionDefaults",
              control: "moz-fieldset",
              controlAttrs: {
                label: text("settings-sites-defaults-permissions"),
              },
              items: PERMISSIONS.map(({ type }) => ({
                id: settingOf(type),
                control: "sval-permission-default",
                controlAttrs: {
                  label: lazy.permissionLabel(type),
                  icon: lazy.PERMISSION_ICONS[type],
                  ".choices": choicesOf(type),
                },
              })),
            },
            {
              id: "notificationsDoNotDisturb",
              l10nId: "permissions-notification-pause",
            },
          ],
        },
      });
    },
  };
}
