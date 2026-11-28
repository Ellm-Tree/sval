/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The defaults at the top of Sites, drawn by Firefox's
 * `setting-group` like the rest of its settings, in the site menu's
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
 * `SvalPreferences` loads this as a classic script into the preferences page;
 * `settings-pane.js` calls `register` once the page's own settings exist.
 */

"use strict";

{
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
   * and a pick fires `change` from this row, the element `setting-group`
   * reads the value of.
   */
  class SvalPermissionDefault extends HTMLElement {
    #select = document.createElement("sval-select");

    static get observedAttributes() {
      return ["disabled"];
    }

    connectedCallback() {
      if (this.#select.isConnected) {
        return;
      }
      const icon = document.createElement("span");
      icon.className = `sval-glyph sval-glyph-${this.getAttribute("icon")} sval-site-perm-icon`;
      icon.setAttribute("aria-hidden", "true");
      const name = document.createElement("span");
      name.className = "sval-default-name";
      name.textContent = this.getAttribute("label");
      this.#select.className = "sval-site-select";
      this.#select.setAttribute("aria-label", this.getAttribute("label"));
      this.#select.addEventListener("change", event => {
        event.stopPropagation();
        this.dispatchEvent(new Event("change", { bubbles: true }));
      });
      this.append(icon, name, this.#select);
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
          controlAttrs: {
            label: "Defaults",
            description:
              "Every site gets these settings until you make a choice for it. You'll find a site's own choices on its page.",
            searchkeywords:
              "permissions javascript autoplay video audio camera microphone location notifications pop-ups popups",
          },
          items: [
            {
              id: "svalSiteJavascript",
              control: "sval-switch",
              controlAttrs: {
                label: "Run JavaScript on every site",
                description:
                  "The JavaScript button next to the address bar turns JavaScript on or off for one site.",
              },
            },
            {
              id: "svalSiteMedia",
              control: "sval-choice",
              controlAttrs: { label: "Video and audio", look: "segments" },
              options: lazy.MEDIA_CHOICES.map(([value, label]) => ({
                value,
                controlAttrs: { label },
              })),
            },
            {
              id: "svalSitePermissionDefaults",
              control: "moz-fieldset",
              controlAttrs: { label: "Permissions" },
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
