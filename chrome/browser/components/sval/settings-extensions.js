/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings' Extensions category: the installed extensions,
 * each with its on/off switch, the installed theme add-ons, and an
 * extension's page at
 * `about:preferences#extensions-extension?id=<id>`, which holds what
 * about:addons' detail view shows: the extension's own settings page, its
 * shortcuts, its updates and what it is. `&card=<key>` scrolls the page to
 * one card. Every way into about:addons lands here
 * (`SvalAddonsNav.openInSettings`). The Keyboard shortcuts category lists
 * extensions' shortcuts and leads to each extension's card for them.
 *
 * Themes are listed under the extensions, at `#extensions-themes`, where a
 * theme's own address in about:addons leads too. A theme has no page: what
 * it does is its colours, which show once it is on.
 *
 * Every change goes through the add-on manager as about:addons makes it
 * (`addon-card.mjs`, `addon-details.mjs`, `addon-permissions-list.mjs`), and
 * the page redraws from the add-on manager's and `ExtensionPermissions`'
 * notifications, so it shows what about:addons shows.
 *
 * An extension's page is a part of the Extensions category
 * (`SvalSettingsPage.registerParts`), as a site's page is of Sites.
 */

"use strict";

{
  const { inPrivateWindow } = window.SvalSettingsHelpers;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/extensions.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
    AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
    Extension: "resource://gre/modules/Extension.sys.mjs",
    ExtensionPermissions: "resource://gre/modules/ExtensionPermissions.sys.mjs",
    ExtensionShortcutKeyMap:
      "resource://gre/modules/ExtensionShortcuts.sys.mjs",
    ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
    SvalAddonsNav: "moz-src:///browser/components/sval/SvalAddonsNav.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
    SvalUpdateDelay:
      "moz-src:///browser/components/sval/SvalUpdateDelay.sys.mjs",
    SvalExtensionSites:
      "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs",
    SITE_BRANCH:
      "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs",
    DEFAULT_BRANCH:
      "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs",
    AVAILABLE_BRANCH:
      "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
    SvalExtensionWorkspaces:
      "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
    siteOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    INSTALLED_BRANCH:
      "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
    OTHER_DEVICES_PART:
      "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
    SvalExtensionSync:
      "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
  });
  const { DEFAULT_WAIT_DAYS, MAX_WAIT_DAYS, WAIT_PREF } =
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalUpdateDelay.sys.mjs"
    );

  const CATEGORY = "extensions";
  const SUBCATEGORY = "extension?";
  const THEMES = "themes";
  const KEYBOARD_PANE = "keyboard";

  /** The confirmation that asks to remove an extension, by its `data-state`. */
  const REMOVE_STATE = "remove-extension";

  /** The confirmation that asks to remove a theme, by its `data-state`. */
  const REMOVE_THEME_STATE = "remove-theme";

  /** about:addons' `PRIVATE_BROWSING_PERMS` (`addon-card.mjs`). */
  const PRIVATE_BROWSING = {
    permissions: ["internal:privateBrowsingAllowed"],
    origins: [],
  };

  /** about:addons' icon for an extension without one (`addon-card.mjs`). */
  const GENERIC_ICON = "chrome://mozapps/skin/extensions/extensionGeneric.svg";

  /**
   * The commands Firefox names for an extension that gives them no
   * description, with about:addons' words for them (`addon-shortcuts.mjs`).
   */
  const BUILT_IN_COMMANDS = new Map([
    ["_execute_action", "shortcuts-browserAction2"],
    ["_execute_browser_action", "shortcuts-browserAction2"],
    ["_execute_page_action", "shortcuts-pageAction"],
    ["_execute_sidebar_action", "shortcuts-sidebarAction"],
  ]);

  /**
   * @param {string} id
   * @param {string} [card] The card the page scrolls to.
   * @returns {string} The subcategory that shows the extension's page.
   */
  const subcategoryOf = (id, card) =>
    `${SUBCATEGORY}${new URLSearchParams(card ? { id, card } : { id })}`;

  /**
   * @param {string} hash An address's hash, with its `#`.
   * @returns {boolean} Whether it is an extension page's.
   */
  const isPageHash = hash => hash.startsWith(`#${CATEGORY}-${SUBCATEGORY}`);

  /**
   * @param {object} addon
   * @param {number} perm One of `AddonManager.PERM_CAN_…`.
   * @returns {boolean}
   */
  const can = (addon, perm) => !!(addon.permissions & perm);

  /**
   * What the category lists: about:addons' list view's filter for its
   * extension sections (`aboutaddons.mjs`), which leaves out hidden add-ons
   * and those about to be uninstalled.
   *
   * @param {object} addon
   * @returns {boolean}
   */
  const listed = addon =>
    !addon.hidden &&
    !(addon.pendingOperations & lazy.AddonManager.PENDING_UNINSTALL);

  /**
   * The themes the category lists: those the user installed. The add-on
   * manager's built-in default theme is left out. It is what shows while
   * every other theme is off, and it can be neither turned off nor removed
   * (`AddonWrapper.permissions`).
   *
   * @param {object} addon
   * @returns {boolean}
   */
  const listedTheme = addon => listed(addon) && !addon.isBuiltin;

  /**
   * A command's shortcut as about:addons writes it (`getShortcutValue` in
   * `addon-shortcuts.mjs`).
   *
   * @param {string} shortcut As the manifest writes it, `Ctrl+Shift+Y`.
   * @returns {string}
   */
  function shortcutText(shortcut) {
    const modifiers = shortcut.split("+");
    const key = modifiers.pop();
    if (!modifiers.length) {
      return key;
    }
    return (
      lazy.ShortcutUtils.getModifierString(
        lazy.ShortcutUtils.getModifiersAttribute(modifiers)
      ) + key
    );
  }

  const SvalExtensionsSettings = {
    /** The extension whose page shows, or null. */
    _shown: null,

    /** Bumped by each draw, so an older one that finishes later is dropped. */
    _drawn: 0,

    /** Whether the Keyboard shortcuts category has shown. */
    _keysShown: false,

    get _ui() {
      return window.SvalSettingsUI;
    },

    /** The group of Firefox's settings for sites that install extensions. */
    INSTALL_GROUP_ID: "svalExtensionInstall",

    /** Declares Extensions' sections drawn from configs. */
    register() {
      this._registerUpdates();
      this._registerInstall();
    },

    /**
     * Registers the group that asks before a site installs an extension:
     * Firefox's own `warnAddonInstall` and `addonExceptions` settings from
     * `config/permissions-data.mjs`. Firefox's Site permissions category holds
     * them, and Sval's nav leaves it out.
     */
    _registerInstall() {
      const { SettingGroupManager } = window;
      SettingGroupManager.registerGroups({
        [this.INSTALL_GROUP_ID]: {
          headingLevel: 2,
          icon: "import",
          controlAttrs: { label: text("extensions-install-heading") },
          items: [
            {
              id: "warnAddonInstall",
              controlAttrs: {
                label: text("extensions-install-warn"),
              },
              items: [
                {
                  id: "addonExceptions",
                  l10nId: "permissions-addon-exceptions2",
                  control: "moz-box-button",
                },
              ],
            },
          ],
        },
      });
    },

    /** The group that sets how long extension updates wait. */
    UPDATES_GROUP_ID: "svalExtensionUpdates",

    /** Registers the update wait (SvalUpdateDelay). */
    _registerUpdates() {
      const { Preferences, SettingGroupManager } = window;
      if (Preferences.getSetting("svalExtensionUpdateWait")) {
        return;
      }
      Preferences.addAll([{ id: WAIT_PREF, type: "int" }]);
      Preferences.addSetting({
        id: "svalExtensionUpdateWait",
        pref: WAIT_PREF,
        get: days => String(days),
        // A field the user cleared or filled with something that is not a
        // count of days falls back to the default.
        set: value => {
          const days = Math.round(Number(value));
          return value !== "" && Number.isFinite(days) && days >= 0
            ? Math.min(days, MAX_WAIT_DAYS)
            : DEFAULT_WAIT_DAYS;
        },
      });
      SettingGroupManager.registerGroups({
        [this.UPDATES_GROUP_ID]: {
          headingLevel: 2,
          icon: "update",
          controlAttrs: {
            label: text("extensions-updates-heading"),
            searchkeywords: "extension update wait delay days",
          },
          items: [
            {
              id: "svalExtensionUpdateWait",
              control: "moz-input-number",
              controlAttrs: {
                min: "0",
                label: text("extensions-updates-wait"),
                description: text("extensions-updates-wait-description"),
              },
            },
          ],
        },
      });
    },

    /**
     * Installs the update a background check holds for `addon`
     * (`SvalUpdateDelay.updateNow`), then redraws. The waiting row says
     * when it failed.
     *
     * @param {object} addon
     * @returns {Promise<void>}
     */
    async updateNow(addon) {
      const outcome = await lazy.SvalUpdateDelay.updateNow(addon);
      if (outcome === "failed") {
        this._updateFailed.add(addon.id);
      } else {
        this._updateFailed.delete(addon.id);
      }
      this.draw();
    },

    /** Extensions whose last Update now failed, by id. */
    _updateFailed: new Set(),

    /**
     * Wires Extensions once the page has drawn.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const ui = this._ui;
      const byId = id => document.getElementById(id);
      this._els = {
        list: byId("sval-extensions-list"),
        empty: ui._emptyState(
          text("extensions-empty-title"),
          text("extensions-empty-body")
        ),
        message: ui._statusLine({ id: "sval-extensions-message" }),
        themes: byId("sval-themes-list"),
        themesHeading: byId("sval-themes-heading"),
        themesEmpty: ui._emptyState(
          text("extensions-themes-empty-title"),
          text("extensions-themes-empty-body")
        ),
        themesMessage: ui._statusLine({ id: "sval-themes-message" }),
        page: byId("sval-extension-page"),
        description: byId("sval-extension-description"),
        facts: byId("sval-extension-facts"),
        cards: byId("sval-extension-cards"),
        keys: byId("sval-keys-extensions"),
        keysList: byId("sval-keys-extensions-list"),
        other: byId("sval-extensions-other"),
        otherList: byId("sval-extensions-other-list"),
        otherMessage: ui._statusLine({ id: "sval-extensions-other-message" }),
      };
      this._els.otherList.after(this._els.otherMessage);
      this._els.empty.id = "sval-extensions-empty";
      this._els.empty.hidden = true;
      this._els.list.before(this._els.empty, this._els.message);
      this._els.themesHeading.querySelector("img").src =
        lazy.iconURL("colorshift");
      this._els.themesEmpty.id = "sval-themes-empty";
      this._els.themesEmpty.hidden = true;
      this._els.themes.before(this._els.themesEmpty, this._els.themesMessage);
      document.l10n.addResourceIds(["toolkit/about/aboutAddons.ftl"]);

      byId("sval-extensions-install").addEventListener("click", () =>
        this.installFromFile()
      );
      const find = byId("sval-extensions-find");
      find.href = Services.urlFormatter.formatURLPref(
        "extensions.getAddons.link.url"
      );
      const findThemes = byId("sval-themes-find");
      findThemes.href = Services.urlFormatter.formatURLPref(
        "lightweightThemes.getMoreURL"
      );
      for (const link of [find, findThemes]) {
        link.addEventListener("click", event => {
          event.preventDefault();
          window.browsingContext.topChromeWindow.openTrustedLinkIn(
            link.href,
            "tab"
          );
        });
      }

      const head = ui._subPageHead({
        id: "sval-extension",
        back: text("extensions-page-back"),
        onBack: () => this._backToList(),
      });
      this._els.page.prepend(head);
      this._els.title = head.querySelector("h1");

      window.SvalSettingsPage.registerParts(CATEGORY, {
        show: part => this.showSubcategory(part),
        hide: () => this._leavePage(),
      });
      // Keyboard shortcuts lists extensions' shortcuts once it first shows.
      document.addEventListener("sval-settings-shown", event => {
        if (event.detail.pane === KEYBOARD_PANE && !this._keysShown) {
          this._keysShown = true;
          this.draw();
        }
      });

      const redraw = () => this.draw();
      const listener = {
        onEnabled: redraw,
        onDisabled: redraw,
        onInstalled: redraw,
        onUninstalled: redraw,
        onUninstalling: redraw,
        onOperationCancelled: redraw,
        onPropertyChanged: redraw,
      };
      const permissions = type => {
        if (type === "change-permissions") {
          redraw();
        }
      };
      lazy.AddonManager.addAddonListener(listener);
      lifetime.add(() => lazy.AddonManager.removeAddonListener(listener));
      lazy.ExtensionPermissions.addListener(permissions);
      lifetime.add(() => lazy.ExtensionPermissions.removeListener(permissions));
      lifetime.pref(lazy.SITE_BRANCH, redraw);
      lifetime.pref(lazy.DEFAULT_BRANCH, redraw);
      lifetime.pref(lazy.AVAILABLE_BRANCH, redraw);
      lifetime.pref(lazy.INSTALLED_BRANCH, redraw);

      this.draw();
    },

    /** The extensions the category lists, by name. */
    async _extensions() {
      const addons = await lazy.AddonManager.getAddonsByTypes(["extension"]);
      return addons.filter(listed).sort((a, b) => a.name.localeCompare(b.name));
    },

    /** The themes the category lists, by name. */
    async _themes() {
      const addons = await lazy.AddonManager.getAddonsByTypes(["theme"]);
      return addons
        .filter(listedTheme)
        .sort((a, b) => a.name.localeCompare(b.name));
    },

    /** Redraws the lists, the page that shows, and the shortcuts. */
    draw() {
      this._drawing = this._draw().catch(err =>
        lazy.SvalLog.warn(
          `the extensions did not load: ${lazy.SvalLog.errorName(err)}`
        )
      );
    },

    /** Settles once the latest draw has finished. */
    _drawing: null,

    async _draw() {
      const ticket = ++this._drawn;
      const extensions = await this._extensions();
      const themes = await this._themes();
      const shown = this._shown
        ? (extensions.find(addon => addon.id === this._shown) ?? null)
        : null;
      const cards = shown ? await this._pageCards(shown) : null;
      const keys = this._keysShown
        ? await this._shortcutCards(extensions)
        : null;
      const others = await lazy.SvalExtensionSync.otherDevices();
      if (ticket !== this._drawn) {
        return;
      }
      this._drawOthers(others);
      const { _ui: ui, _els: els } = this;
      els.empty.hidden = !!extensions.length;
      ui._keepFocus(els.list, () =>
        els.list.replaceChildren(...extensions.map(addon => this._row(addon)))
      );
      els.themesEmpty.hidden = !!themes.length;
      ui._keepFocus(els.themes, () => this._placeThemeRows(themes));
      if (this._shown && !shown) {
        // Removed from elsewhere while its page showed.
        this._showList(this._leavePage());
      } else if (shown) {
        this._drawHead(shown);
        ui._keepFocus(els.cards, () => this._placeCards(cards));
      }
      if (keys) {
        els.keys.hidden = !keys.length;
        els.keysList.replaceChildren(...keys);
      }
    },

    /** Extensions being added from the other devices' list, by id. */
    _adding: new Set(),

    /** Whether the next draw shows the other devices' list, once it has one. */
    _revealOthers: false,

    /**
     * Draws the extensions and themes on the user's other devices that this
     * device lacks (extension sync spec §4), each with its Add.
     *
     * @param {object[]} others `{ id, type, name }` each, by name.
     */
    _drawOthers(others) {
      const { _ui: ui, _els: els } = this;
      els.other.hidden = !others.length;
      // Every add-on and pref notification redraws the category, and a list
      // that says the same keeps its rows, so a press on one lands.
      const drawn = JSON.stringify(
        others.map(e => [e.id, e.name, this._adding.has(e.id)])
      );
      if (els.otherList.dataset.drawn !== drawn) {
        els.otherList.dataset.drawn = drawn;
        ui._keepFocus(els.otherList, () =>
          els.otherList.replaceChildren(
            ...others.map(entry => this._otherRow(entry))
          )
        );
      }
      if (this._revealOthers) {
        this._revealOthers = false;
        if (others.length) {
          // As Settings' other sections an address opens at: scrolled to,
          // with the caret on the section's first control.
          els.other.scrollIntoView({ block: "start" });
          els.otherList.querySelector("sval-button")?.focus();
        }
      }
    },

    /**
     * @param {{id: string, type: string, name: string}} entry
     * @returns {Element} The add-on's row in the other devices' list.
     */
    _otherRow(entry) {
      const adding = this._adding.has(entry.id);
      const button = htmlElement(
        document,
        "sval-button",
        {
          slot: "end",
          type: "primary",
          size: "small",
          disabled: adding,
          dataset: { svalKey: `add:${entry.id}` },
          attrs: {
            "aria-label": text("extensions-other-add-label", {
              name: entry.name,
            }),
          },
        },
        adding ? text("extensions-other-adding") : text("extensions-other-add")
      );
      button.addEventListener("click", () => this.addFromOtherDevice(entry));
      return htmlElement(
        document,
        "sval-row",
        {
          className: "sval-extension-other",
          dataset: { extensionId: entry.id, state: adding ? "adding" : "" },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-tile sval-extension-tile" },
          htmlElement(document, "img", {
            src:
              entry.type === "theme"
                ? lazy.iconURL("colorshift")
                : GENERIC_ICON,
            alt: "",
          })
        ),
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-label" },
            entry.name
          )
        ),
        button
      );
    },

    /**
     * Installs an extension from the user's other devices, from
     * addons.mozilla.org, through Firefox's permission prompt. Once it is
     * installed, the add-on manager's notification moves it to the
     * Installed list; declined, it stays in this one.
     *
     * @param {{id: string, name: string}} entry
     */
    async addFromOtherDevice(entry) {
      if (this._adding.has(entry.id)) {
        return;
      }
      const message = this._els.otherMessage;
      this._adding.add(entry.id);
      delete message.dataset.failed;
      this._ui._say(message, "");
      this.draw();
      try {
        await lazy.SvalExtensionSync.add(entry.id, {
          browser: window.docShell.chromeEventHandler,
          uri: document.documentURIObject,
        });
      } catch (err) {
        lazy.SvalLog.warn(
          `an extension from another device was not added: ${lazy.SvalLog.errorName(err)}`
        );
        message.dataset.failed = entry.id;
        this._ui._say(
          message,
          text("extensions-other-add-failed", { name: entry.name })
        );
      } finally {
        this._adding.delete(entry.id);
        this.draw();
      }
    },

    /**
     * @param {object} addon
     * @param {number} size In CSS pixels.
     * @param {string} [generic] The icon of an add-on without one.
     * @returns {Element} The add-on's icon, or `generic`.
     */
    _icon(addon, size, generic = GENERIC_ICON) {
      return htmlElement(document, "img", {
        src:
          lazy.AddonManager.getPreferredIconURL(addon, size, window) || generic,
        alt: "",
      });
    },

    /**
     * The extension's on/off switch, which follows the add-on's state.
     *
     * @param {object} addon
     * @param {string} key The switch's `data-sval-key`.
     * @param {string} [label] Its accessible name, when no label names it.
     * @returns {Element} A `sval-switch`.
     */
    _enabledSwitch(addon, key, label) {
      const { AddonManager } = lazy;
      const input = htmlElement(document, "sval-switch", {
        checked: !addon.userDisabled,
        disabled: !can(
          addon,
          addon.userDisabled
            ? AddonManager.PERM_CAN_ENABLE
            : AddonManager.PERM_CAN_DISABLE
        ),
        dataset: { svalKey: key },
        ...(label ? { attrs: { "aria-label": label } } : {}),
      });
      input.addEventListener("change", () => {
        // The switch shows the add-on's state until it changes.
        input.checked = !addon.userDisabled;
        this.setEnabled(addon, addon.userDisabled).catch(err =>
          lazy.SvalLog.warn(
            `an extension was not switched: ${lazy.SvalLog.errorName(err)}`
          )
        );
      });
      return input;
    },

    /**
     * @param {object} addon
     * @returns {Element} The extension's row in the list, which opens its
     *   page.
     */
    _row(addon) {
      const link = htmlElement(
        document,
        "sval-link",
        {
          className: "sval-sites-link sval-extension-link",
          look: "plain",
          href: `#${CATEGORY}-${subcategoryOf(addon.id)}`,
          dataset: { svalKey: `extension:${addon.id}` },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-site" },
          addon.name
        )
      );
      link.addEventListener("click", event => {
        event.preventDefault();
        this.showExtension(addon.id);
      });
      const toggle = this._enabledSwitch(
        addon,
        `enabled:${addon.id}`,
        addon.name
      );
      toggle.slot = "end";
      const row = htmlElement(
        document,
        "sval-row",
        {
          className: "sval-extension",
          clickable: true,
          dataset: { extensionId: addon.id },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-tile sval-extension-tile" },
          this._icon(addon, 18)
        ),
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          link,
          addon.description
            ? htmlElement(
                document,
                "span",
                { className: "sval-note sval-extension-line" },
                addon.description
              )
            : null
        ),
        toggle
      );
      // The row opens the page, apart from its link, which opens it itself,
      // and its switch. A click in the switch reaches here retargeted to the
      // `sval-switch`, its checkbox being in its shadow root.
      row.addEventListener("click", event => {
        if (!event.target.closest("a, sval-switch")) {
          this.showExtension(addon.id);
        }
      });
      return row;
    },

    /**
     * Puts a row in the themes list for each theme. A row whose theme shows
     * as it did stays in place: switching one theme makes the add-on
     * manager switch others, the default theme among them, and each switch
     * redraws, which would otherwise replace the row under the pointer.
     *
     * @param {object[]} themes
     */
    _placeThemeRows(themes) {
      const list = this._els.themes;
      const kept = new Map(
        [...list.children].map(row => [row.dataset.themeId, row])
      );
      const rows = themes.map(addon => {
        const row = kept.get(addon.id);
        return row?.dataset.shows === this._themeShows(addon)
          ? row
          : this._themeRow(addon);
      });
      if (
        rows.length !== list.children.length ||
        rows.some((row, i) => row !== list.children[i])
      ) {
        list.replaceChildren(...rows);
      }
    },

    /**
     * @param {object} addon
     * @returns {string} What a theme's row shows of it.
     */
    _themeShows(addon) {
      return JSON.stringify([
        addon.name,
        addon.description,
        addon.userDisabled,
        addon.permissions,
        lazy.AddonManager.getPreferredIconURL(addon, 18, window),
      ]);
    },

    /**
     * A theme's row: its switch and its Remove. Turning a theme on turns
     * the theme that was on off, and turning it off puts back the default
     * theme, so the window shows its Workspace's colours again
     * (`XPIDatabase.updateAddonDisabledState`).
     *
     * @param {object} addon
     * @returns {Element}
     */
    _themeRow(addon) {
      const toggle = this._enabledSwitch(
        addon,
        `theme-enabled:${addon.id}`,
        addon.name
      );
      const end = htmlElement(
        document,
        "span",
        { slot: "end", className: "sval-agent-row-end" },
        toggle
      );
      if (can(addon, lazy.AddonManager.PERM_CAN_UNINSTALL)) {
        const remove = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            dataset: { svalKey: `theme-remove:${addon.id}` },
            attrs: {
              "aria-label": text("extensions-theme-remove-label", {
                name: addon.name,
              }),
            },
          },
          text("extensions-theme-remove")
        );
        remove.addEventListener("click", () =>
          this.askToRemove(addon, {
            state: REMOVE_THEME_STATE,
            message: this._els.themesMessage,
          })
        );
        end.append(remove);
      }
      return htmlElement(
        document,
        "sval-row",
        {
          className: "sval-extension",
          dataset: { themeId: addon.id, shows: this._themeShows(addon) },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-tile sval-extension-tile" },
          this._icon(addon, 18, lazy.iconURL("colorshift"))
        ),
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-label" },
            addon.name
          ),
          addon.description
            ? htmlElement(
                document,
                "span",
                { className: "sval-note sval-extension-line" },
                addon.description
              )
            : null
        ),
        end
      );
    },

    /**
     * Turns an extension on or off as about:addons' switch does: an
     * extension installed by another program asks for its permissions first
     * (`showPermissionsPrompt` in `aboutaddons-utils.mjs`).
     *
     * @param {object} addon
     * @param {boolean} on
     */
    async setEnabled(addon, on) {
      if (!on) {
        await addon.disable();
        return;
      }
      const perms = addon.installPermissions;
      if (
        addon.isWebExtension &&
        !addon.seen &&
        (perms?.origins.length || perms?.permissions.length)
      ) {
        Services.obs.notifyObservers(
          {
            wrappedJSObject: {
              target: window.docShell.chromeEventHandler,
              info: {
                type: "sideload",
                addon,
                icon: addon.iconURL,
                permissions: perms,
                resolve() {
                  addon.markAsSeen();
                  addon.enable();
                },
                reject() {},
              },
            },
          },
          "webextension-permission-prompt"
        );
        return;
      }
      await addon.enable();
    },

    /**
     * Lets an extension run in private windows or stops it, as about:addons
     * does: the permission changes, then a running extension reloads to take
     * it up (`addon-card.mjs`).
     *
     * @param {object} addon
     * @param {boolean} allowed
     */
    async setPrivateBrowsing(addon, allowed) {
      const extension = WebExtensionPolicy.getByID(addon.id)?.extension;
      await lazy.ExtensionPermissions[allowed ? "add" : "remove"](
        addon.id,
        PRIVATE_BROWSING,
        extension
      );
      if (addon.isActive) {
        await addon.reload();
      }
      this.draw();
    },

    /**
     * Grants or revokes one of an extension's optional permissions, as
     * about:addons' `setAddonPermission` does.
     *
     * @param {object} addon
     * @param {string} permission
     * @param {"permission"|"origin"|"data_collection"} type
     * @param {boolean} granted
     */
    async setOptionalPermission(addon, permission, type, granted) {
      const perms = { origins: [], permissions: [] };
      if (type === "origin") {
        perms.origins = [permission];
      } else if (type === "data_collection") {
        perms.data_collection = [permission];
      } else {
        perms.permissions = [permission];
      }
      const normalized = lazy.ExtensionPermissions.normalizeOptional(
        perms,
        addon.optionalPermissions
      );
      const extension = WebExtensionPolicy.getByID(addon.id)?.extension;
      await lazy.ExtensionPermissions[granted ? "add" : "remove"](
        addon.id,
        normalized,
        extension
      );
    },

    /**
     * Opens the extension's options in a tab, where about:addons opens an
     * options page of the tab kind (`openOptionsInTab`).
     *
     * @param {object} addon
     */
    openOptions(addon) {
      lazy.SvalAddonsNav.openOptionsInTab(
        window.browsingContext.topChromeWindow,
        addon.optionsURL,
        { relatedToCurrent: true }
      );
    },

    /**
     * Installs extensions from files the user picks, as about:addons'
     * "Install Add-on From File" does (`installAddonsFromFilePicker`): the
     * add-on manager asks for each one's permissions.
     */
    installFromFile() {
      const picker = Cc["@mozilla.org/filepicker;1"].createInstance(
        Ci.nsIFilePicker
      );
      picker.init(
        window.browsingContext,
        text("extensions-file-picker-title"),
        Ci.nsIFilePicker.modeOpenMultiple
      );
      picker.appendFilter(
        text("extensions-file-picker-filter"),
        "*.xpi;*.jar;*.zip"
      );
      picker.appendFilters(Ci.nsIFilePicker.filterAll);
      picker.open(async result => {
        if (result !== Ci.nsIFilePicker.returnOK) {
          return;
        }
        for (const file of picker.files) {
          try {
            const install = await lazy.AddonManager.getInstallForFile(
              file,
              null,
              { source: "sval-settings", method: "install-from-file" }
            );
            lazy.AddonManager.installAddonFromAOMWithOptions(
              window.docShell.chromeEventHandler,
              document.documentURIObject,
              install,
              {}
            );
          } catch (err) {
            lazy.SvalLog.warn(
              `an extension file did not open: ${lazy.SvalLog.errorName(err)}`
            );
          }
        }
      });
    },

    /**
     * Shows an extension's page from inside Settings, as a new history
     * entry.
     *
     * @param {string} id
     */
    showExtension(id) {
      if (this._shown === id) {
        return;
      }
      window.SvalSettingsPage.open(CATEGORY, subcategoryOf(id));
    },

    /**
     * Opens the extension's page the address names, the list of the
     * user's other devices' extensions, or the themes. A theme's page is the
     * themes. Any other part, or an extension the category doesn't list,
     * shows the list.
     *
     * @param {?string} subcategory `extension?id=…`, `otherDevices`,
     *   `themes`, or null.
     * @returns {boolean} Whether it showed what the address names, which
     *   `SvalSettingsPage.show` leaves be.
     */
    showSubcategory(subcategory) {
      if (!subcategory) {
        this._showList(this._leavePage());
        return false;
      }
      if (subcategory === lazy.OTHER_DEVICES_PART) {
        // The list draws after the add-on manager answers, and shows itself
        // then.
        this._leavePage();
        this._revealOthers = true;
        this.draw();
        return true;
      }
      if (subcategory === THEMES) {
        this._leavePage();
        this._showThemes();
        return true;
      }
      this._open(subcategory).catch(err =>
        lazy.SvalLog.warn(
          `an extension's page did not open: ${lazy.SvalLog.errorName(err)}`
        )
      );
      return true;
    },

    async _open(subcategory) {
      const id = subcategory.startsWith(SUBCATEGORY)
        ? new URLSearchParams(subcategory.slice(SUBCATEGORY.length)).get("id")
        : null;
      const addon = id && (await lazy.AddonManager.getAddonByID(id));
      if (addon?.type === "theme") {
        this._leavePage();
        history.replaceState(history.state, "", `#${CATEGORY}-${THEMES}`);
        this._showThemes();
        return;
      }
      if (!addon || addon.type !== "extension" || !listed(addon)) {
        this._showList(this._leavePage());
        return;
      }
      const hash = `#${CATEGORY}-${subcategoryOf(id)}`;
      if (location.hash !== hash) {
        history.replaceState(history.state, "", hash);
      }
      this._shown = id;
      const els = this._els;
      els.page.hidden = false;
      els.page.closest(".sval-settings-pane").dataset.subPage = "";
      document.querySelector("title").removeAttribute("data-l10n-id");
      document.title = text("extensions-page-document-title", {
        name: addon.name,
      });
      this._drawHead(addon);
      this._placeCards(await this._pageCards(addon));
      const card = new URLSearchParams(
        subcategory.slice(SUBCATEGORY.length)
      ).get("card");
      const title = card
        ? els.cards.querySelector(
            `[data-extension-card="${CSS.escape(card)}"] .sval-site-card-title`
          )
        : null;
      if (title) {
        // An extension that asks for its settings gets them shown.
        this._openOptions(title.closest("section"));
        title.tabIndex = -1;
        title.focus({ preventScroll: true });
        title.closest("section").scrollIntoView({ block: "start" });
        return;
      }
      els.title.focus({ preventScroll: true });
      els.page.scrollIntoView({ block: "start" });
    },

    /**
     * Puts the page's cards in place. The card that holds the extension's
     * own settings page stays where it is when the new cards keep it:
     * taking its `<browser>` out of the document would reload the
     * extension's page and lose what the user typed there.
     *
     * @param {Element[]} cards
     */
    _placeCards(cards) {
      const container = this._els.cards;
      const kept = cards.find(card => card.parentNode === container);
      if (!kept) {
        container.replaceChildren(...cards);
        return;
      }
      for (const child of [...container.children]) {
        if (child !== kept) {
          child.remove();
        }
      }
      const at = cards.indexOf(kept);
      kept.before(...cards.slice(0, at));
      kept.after(...cards.slice(at + 1));
    },

    /**
     * Hides the page, if it shows, and gives the category its list back.
     *
     * @returns {?string} The extension the page showed.
     */
    _leavePage() {
      const els = this._els;
      const id = this._shown;
      if (!els || !id) {
        return null;
      }
      this._shown = null;
      this._options = null;
      this._sitesMode = null;
      this._stopEditing(false);
      els.cards.replaceChildren();
      els.page.hidden = true;
      delete els.page.closest(".sval-settings-pane").dataset.subPage;
      document
        .querySelector(
          `dialog.sval-confirm[data-state="${REMOVE_STATE}"][open]`
        )
        ?.close();
      if (isPageHash(location.hash)) {
        history.replaceState(history.state, "", `#${CATEGORY}`);
      }
      document.l10n.setAttributes(
        document.querySelector("title"),
        "settings-page-title"
      );
      return id;
    },

    /**
     * Scrolls to the themes and moves focus to their heading, once the
     * lists above them are drawn and have taken their height.
     */
    async _showThemes() {
      await this._drawing;
      const heading = this._els.themesHeading;
      heading.closest("section").scrollIntoView({ block: "start" });
      heading.focus({ preventScroll: true });
    },

    /**
     * Back, from the button or the breadcrumb: to the entry before when the
     * page made one, whose `hashchange` leaves the page; otherwise straight
     * to the list.
     */
    _backToList() {
      window.SvalSettingsPage.back(CATEGORY);
    },

    /**
     * The list, with focus on the extension's link when it still lists it.
     *
     * @param {?string} id The extension the page showed.
     */
    _showList(id) {
      const els = this._els;
      (
        (id &&
          els.list.querySelector(
            `[data-extension-id="${CSS.escape(id)}"] .sval-extension-link`
          )) ||
        els.page
          .closest(".sval-settings-pane")
          .querySelector(".sval-pane-title")
      )?.focus();
    },

    /** @param {object} addon */
    _drawHead(addon) {
      const els = this._els;
      this._ui._setText(els.title, addon.name);
      this._ui._setText(els.description, addon.description ?? "");
      els.description.hidden = !addon.description;
      const src =
        lazy.AddonManager.getPreferredIconURL(addon, 22, window) ||
        GENERIC_ICON;
      els.title.style.setProperty("--sval-pane-icon", `url("${src}")`);
      this._drawFacts(addon);
    },

    /**
     * @param {object} addon
     * @returns {Promise<Element[]>} The page's cards, top to bottom.
     */
    async _pageCards(addon) {
      return [
        await this._generalCard(addon),
        this._optionsCard(addon),
        await this._permissionsCard(addon),
        this._sitesCard(addon),
        await this._shortcutsCard(addon),
        this._removeCard(addon),
      ].filter(Boolean);
    },

    /**
     * @param {string} key The card's name.
     * @param {string} title
     * @param {...Element} rows
     * @returns {Element}
     */
    _card(key, title, ...rows) {
      const id = `sval-extension-${key}-title`;
      return htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { extensionCard: key },
          attrs: { "aria-labelledby": id },
        },
        htmlElement(
          document,
          "div",
          { className: "sval-site-card-head" },
          htmlElement(
            document,
            "h2",
            { className: "sval-site-card-title", id },
            title
          )
        ),
        ...rows
      );
    },

    /**
     * On or off, private windows, and options.
     *
     * @param {object} addon
     * @returns {Promise<Element>}
     */
    async _generalCard(addon) {
      const rows = [];
      const enabled = this._enabledSwitch(addon, "page-enabled");
      rows.push(
        window.SvalSitePageSettings._sitePageRow(
          "extension-enabled",
          this._rowLabel(enabled, text("extensions-page-run")),
          "",
          enabled
        )
      );

      const { AddonManager } = lazy;
      if (addon.incognito === "not_allowed") {
        rows.push(
          window.SvalSitePageSettings._sitePageRow(
            "extension-private",
            text("extensions-page-private"),
            text("extensions-page-private-never-description"),
            window.SvalSitePageSettings._sitePageValue(
              "extension-private",
              text("extensions-page-private-never")
            )
          )
        );
      } else if (
        !can(addon, AddonManager.PERM_CAN_CHANGE_PRIVATEBROWSING_ACCESS)
      ) {
        rows.push(
          window.SvalSitePageSettings._sitePageRow(
            "extension-private",
            text("extensions-page-private"),
            text("extensions-page-private-always-description", {
              name: addon.name,
            }),
            window.SvalSitePageSettings._sitePageValue(
              "extension-private",
              text("extensions-page-private-always")
            )
          )
        );
      } else {
        const perms = await lazy.ExtensionPermissions.get(addon.id);
        const allowed = perms.permissions.includes(
          PRIVATE_BROWSING.permissions[0]
        );
        const input = htmlElement(document, "sval-switch", {
          checked: allowed,
          dataset: { svalKey: "page-private" },
        });
        input.addEventListener("change", () =>
          this.setPrivateBrowsing(addon, input.checked).catch(err =>
            lazy.SvalLog.warn(
              `an extension's private windows access was not changed: ${lazy.SvalLog.errorName(err)}`
            )
          )
        );
        rows.push(
          window.SvalSitePageSettings._sitePageRow(
            "extension-private",
            this._rowLabel(input, text("extensions-page-private")),
            text("extensions-page-private-description", { name: addon.name }),
            input
          )
        );
      }

      const workspaces = this._workspacesRow(addon);
      if (workspaces) {
        rows.push(workspaces);
      }

      const waiting = lazy.SvalUpdateDelay.waiting(addon.id);
      if (waiting) {
        const button = htmlElement(
          document,
          "sval-button",
          {
            dataset: { svalKey: "page-update-now" },
          },
          text("extensions-page-update-now")
        );
        button.addEventListener("click", () =>
          this.updateNow(addon).catch(err =>
            lazy.SvalLog.warn(
              `an extension update did not install: ${lazy.SvalLog.errorName(err)}`
            )
          )
        );
        const on = new Intl.DateTimeFormat(undefined, {
          dateStyle: "medium",
        }).format(waiting.installsOn);
        const failed = this._updateFailed.has(addon.id);
        const row = window.SvalSitePageSettings._sitePageRow(
          "extension-update-waiting",
          text("extensions-page-update-waiting"),
          failed
            ? text("extensions-page-update-failed")
            : text("extensions-page-update-installs-on", {
                version: waiting.version,
                date: on,
              }),
          button
        );
        if (failed) {
          row.dataset.state = "failed";
        }
        rows.push(row);
      }

      if (
        addon.optionsURL &&
        addon.isActive &&
        addon.optionsType !== AddonManager.OPTIONS_TYPE_INLINE_BROWSER
      ) {
        const button = htmlElement(
          document,
          "sval-button",
          {
            dataset: { svalKey: "page-options" },
          },
          text("extensions-page-options-open")
        );
        button.addEventListener("click", () => this.openOptions(addon));
        rows.push(
          window.SvalSitePageSettings._sitePageRow(
            "extension-options",
            text("extensions-page-options"),
            "",
            button
          )
        );
      }
      if (can(addon, AddonManager.PERM_CAN_UPGRADE)) {
        rows.push(this._autoUpdateRow(addon));
        if (!waiting) {
          rows.push(this._checkRow(addon));
        }
      }
      return this._card(
        "general",
        text("extensions-page-general-card"),
        ...rows
      );
    },

    /**
     * Whether a background check installs this extension's updates, as
     * about:addons' Allow automatic updates sets it.
     *
     * @param {object} addon
     * @returns {Element}
     */
    _autoUpdateRow(addon) {
      const { AddonManager } = lazy;
      // The default follows `extensions.update.autoUpdateDefault`, which no
      // control in Sval changes, so the switch shows what it means.
      const on =
        addon.applyBackgroundUpdates == AddonManager.AUTOUPDATE_DEFAULT
          ? AddonManager.autoUpdateDefault
          : addon.applyBackgroundUpdates == AddonManager.AUTOUPDATE_ENABLE;
      const input = htmlElement(document, "sval-switch", {
        checked: on,
        disabled: inPrivateWindow(),
        dataset: { svalKey: "page-auto-update" },
      });
      input.addEventListener("change", () => {
        addon.applyBackgroundUpdates = input.checked
          ? AddonManager.AUTOUPDATE_ENABLE
          : AddonManager.AUTOUPDATE_DISABLE;
      });
      return window.SvalSitePageSettings._sitePageRow(
        "extension-auto-update",
        this._rowLabel(input, text("extensions-page-auto-update")),
        "",
        input
      );
    },

    /** The last Check for updates' outcome, by extension id. */
    _checked: new Map(),

    /**
     * Looks for a newer version now and installs one it finds, as
     * about:addons' Check for Updates does when the user asks. A check the
     * user asks for never waits (`SvalUpdateDelay` holds background ones).
     *
     * @param {object} addon
     * @returns {Element}
     */
    _checkRow(addon) {
      const button = htmlElement(
        document,
        "sval-button",
        {
          dataset: { svalKey: "page-check-updates" },
        },
        text("extensions-page-check-now")
      );
      const outcome = this._checked.get(addon.id);
      const said = {
        checking: "extensions-page-check-checking",
        installed: "extensions-page-check-installed",
        none: "extensions-page-check-none",
        failed: "extensions-page-check-failed",
      }[outcome];
      const sub = said ? text(said, { version: addon.version }) : "";
      button.disabled = outcome === "checking";
      button.addEventListener("click", () => {
        this._checked.set(addon.id, "checking");
        this.draw();
        lazy.SvalUpdateDelay.updateNow(addon)
          .then(
            result => this._checked.set(addon.id, result),
            err => {
              this._checked.set(addon.id, "failed");
              lazy.SvalLog.warn(
                `an extension update check failed: ${lazy.SvalLog.errorName(err)}`
              );
            }
          )
          .finally(() => this.draw());
      });
      const row = window.SvalSitePageSettings._sitePageRow(
        "extension-check-updates",
        text("extensions-page-check"),
        sub,
        button
      );
      if (outcome === "failed") {
        row.dataset.state = "failed";
      }
      return row;
    },

    /** The options card on show, with the extension instance it loaded. */
    _options: null,

    /**
     * The extension's own settings page, inside the card as about:addons
     * shows it (`inline-options-browser`), or an Open button for a page
     * the extension asks to open in a tab. The same card returns while the
     * same running extension shows, so a redraw keeps its page.
     *
     * @param {object} addon
     * @returns {?Element}
     */
    _optionsCard(addon) {
      if (
        !addon.optionsURL ||
        !addon.isActive ||
        addon.optionsType !== lazy.AddonManager.OPTIONS_TYPE_INLINE_BROWSER
      ) {
        return null;
      }
      const ui = this._ui;
      const instance = WebExtensionPolicy.getByID(addon.id)?.instanceId;
      if (
        this._options?.id === addon.id &&
        this._options.instance === instance
      ) {
        return this._options.card;
      }
      // Settings' collapsed disclosure, whose body loads the extension's
      // page the first time it opens.
      const advanced = ui._advanced({
        label: text("extensions-page-options-show"),
        className: "sval-extension-options",
      });
      const card = this._card(
        "settings",
        text("extensions-page-options-card"),
        advanced
      );
      card.classList.add("sval-extension-options-card");
      if (inPrivateWindow() && addon.incognito === "not_allowed") {
        this._options = { id: addon.id, instance, card, addon: null };
        advanced.append(
          htmlElement(
            document,
            "p",
            { className: "sval-note" },
            text("extensions-page-options-private", { name: addon.name })
          )
        );
        return card;
      }
      this._options = { id: addon.id, instance, card, addon };
      advanced.addEventListener("toggle", () => this._loadOptions());
      return card;
    },

    /**
     * Opens the extension's settings when `card` is the card that holds
     * them.
     *
     * @param {?Element} card
     */
    _openOptions(card) {
      if (!card || this._options?.card !== card) {
        return;
      }
      card.querySelector("sval-advanced").open = true;
      this._loadOptions();
    },

    /**
     * Loads the extension's own settings page into its card once the card
     * is open: about:addons' element for an extension's options page, which
     * loads the page in the extension's process and sizes itself to it.
     */
    _loadOptions() {
      const { card, addon } = this._options ?? {};
      const advanced = card?.querySelector("sval-advanced");
      if (
        !addon ||
        !advanced.open ||
        advanced.querySelector("inline-options-browser")
      ) {
        return;
      }
      import("chrome://mozapps/content/extensions/components/inline-options-browser.mjs")
        .then(() => {
          if (advanced.querySelector("inline-options-browser")) {
            return null;
          }
          const options = htmlElement(document, "inline-options-browser");
          options.setAddon(addon);
          advanced.append(options);
          return options.render();
        })
        .catch(err =>
          lazy.SvalLog.warn(
            `an extension's settings did not load: ${lazy.SvalLog.errorName(err)}`
          )
        );
    },

    /**
     * Who made the extension, its version, when it last changed here and its
     * homepage, from what the add-on manager keeps, under its description.
     *
     * @param {object} addon
     */
    _drawFacts(addon) {
      const facts = [];
      const fact = (key, label, value) =>
        facts.push(
          htmlElement(
            document,
            "div",
            { className: "sval-extension-fact", dataset: { fact: key } },
            htmlElement(document, "dt", {}, label),
            htmlElement(document, "dd", {}, value)
          )
        );
      if (addon.creator?.name) {
        fact("author", text("extensions-page-fact-author"), addon.creator.name);
      }
      if (addon.version) {
        fact("version", text("extensions-page-fact-version"), addon.version);
      }
      if (addon.updateDate) {
        fact(
          "updated",
          text("extensions-page-fact-updated"),
          new Intl.DateTimeFormat(undefined, { dateStyle: "medium" }).format(
            addon.updateDate
          )
        );
      }
      const homepage = this._webURL(addon.homepageURL);
      if (homepage) {
        const link = htmlElement(
          document,
          "sval-link",
          {
            attrs: { href: homepage },
            dataset: { svalKey: "page-homepage" },
          },
          new URL(homepage).host
        );
        link.addEventListener("click", event => {
          event.preventDefault();
          window.browsingContext.topChromeWindow.openTrustedLinkIn(
            homepage,
            "tab"
          );
        });
        fact("homepage", text("extensions-page-fact-homepage"), link);
      }
      this._els.facts.replaceChildren(...facts);
      this._els.facts.hidden = !facts.length;
    },

    /**
     * @param {?string} url As the extension's manifest gives it.
     * @returns {?string} The URL, when it is a web page's.
     */
    _webURL(url) {
      try {
        const parsed = new URL(url);
        return ["http:", "https:"].includes(parsed.protocol) ? url : null;
      } catch {
        return null;
      }
    },

    /**
     * The Workspaces the extension is available in (extension Workspaces
     * spec §1.9), a switch for each under Turn all on and Turn all off.
     * Every one on is every Workspace, a Workspace made later included,
     * and none on is none.
     *
     * @param {object} addon
     * @returns {?Element} None before any Workspace is known.
     */
    _workspacesRow(addon) {
      const scopes = lazy.SvalExtensionWorkspaces;
      const offered = scopes.offered();
      if (!offered.length) {
        return null;
      }
      const ids = offered.map(each => each.id);
      const scope = scopes.availableIn(addon.id) ?? ids;
      const toggles = [];
      const apply = () => {
        const next = toggles
          .filter(toggle => toggle.checked)
          .map(toggle => toggle.dataset.workspace);
        lazy.SvalExtensionSites.changeAndReload(addon.id, () =>
          scopes.setAvailableIn(
            addon.id,
            next.length === ids.length ? null : next
          )
        ).catch(err =>
          lazy.SvalLog.warn(
            `an extension's Workspaces did not apply: ${lazy.SvalLog.errorName(err)}`
          )
        );
      };
      const list = htmlElement(document, "sval-list", {
        className: "sval-extension-workspaces",
        attrs: { "aria-label": text("extensions-page-workspaces") },
      });
      for (const { id, name, emoji } of offered) {
        const toggle = htmlElement(document, "sval-switch", {
          slot: "end",
          checked: scope.includes(id),
          disabled: inPrivateWindow(),
          dataset: { svalKey: `page-workspace-${id}`, workspace: id },
          attrs: { "aria-label": name },
        });
        toggle.addEventListener("change", apply);
        toggles.push(toggle);
        list.append(
          htmlElement(
            document,
            "sval-row",
            { dataset: { workspace: id } },
            // Every row keeps the emoji's column, so the names line up.
            htmlElement(
              document,
              "span",
              { className: "sval-im-emoji" },
              emoji ?? ""
            ),
            htmlElement(document, "span", {}, name),
            toggle
          )
        );
      }
      const all = (key, label, checked) => {
        const button = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            disabled: inPrivateWindow(),
            dataset: { svalKey: key },
          },
          label
        );
        button.addEventListener("click", () => {
          for (const toggle of toggles) {
            toggle.checked = checked;
          }
          apply();
        });
        return button;
      };
      return window.SvalSitePageSettings._sitePageRow(
        "extension-workspaces",
        text("extensions-page-workspaces"),
        text("extensions-page-workspaces-description", { name: addon.name }),
        htmlElement(
          document,
          "div",
          { className: "sval-ext-workspaces" },
          htmlElement(
            document,
            "div",
            { className: "sval-ext-workspaces-all" },
            all(
              "page-workspaces-all",
              text("extensions-page-workspaces-all-on"),
              true
            ),
            all(
              "page-workspaces-none",
              text("extensions-page-workspaces-all-off"),
              false
            )
          ),
          list
        )
      );
    },

    /**
     * The label that names `control`, as a page row's words.
     *
     * @param {Element} control Its `data-sval-key` gives its id.
     * @param {string} words
     * @returns {HTMLLabelElement}
     */
    _rowLabel(control, words) {
      control.id = `sval-extension-${control.dataset.svalKey}`;
      const label = this._ui._fieldLabel(control, words);
      label.classList.add("sval-site-row-label");
      return label;
    },

    /**
     * What the extension may do, in Mozilla's words for its install prompt
     * (`Extension.formatPermissionStrings`, as about:addons' permissions
     * list calls it), and a switch for each optional permission.
     *
     * @param {object} addon
     * @returns {Promise<Element>}
     */
    async _permissionsCard(addon) {
      const ui = this._ui;
      const empty = { origins: [], permissions: [], data_collection: [] };
      const required = { ...(addon.userPermissions ?? empty) };
      const optional = { ...(addon.optionalPermissions ?? empty) };
      const granted = await lazy.ExtensionPermissions.get(addon.id);
      optional.origins = [
        ...new Set([
          ...(addon.optionalOriginsNormalized ?? []),
          ...granted.origins.filter(o => !required.origins.includes(o)),
        ]),
      ];
      const words = lazy.Extension.formatPermissionStrings(
        { permissions: required, optionalPermissions: optional },
        { buildOptionalOrigins: true }
      );

      const lines = [...words.msgs];
      const collection = words.dataCollectionPermissions;
      if (collection?.msg && !collection.hasNone) {
        lines.push(collection.msg);
      }
      const rows = [];
      if (lines.length) {
        rows.push(
          htmlElement(
            document,
            "sval-list",
            {
              className: "sval-extension-permissions",
              attrs: { "aria-labelledby": "sval-extension-permissions-title" },
            },
            ...lines.map(line => htmlElement(document, "sval-row", {}, line))
          )
        );
      }

      const allSitesGranted = granted.origins.some(origin =>
        lazy.Extension.isAllSitesPermission(origin)
      );
      const optionalEntries = [
        ...Object.entries(words.optionalPermissions).map(e => [
          ...e,
          "permission",
        ]),
        ...Object.entries(words.optionalOrigins).map(e => [...e, "origin"]),
        ...Object.entries(words.optionalDataCollectionPermissions ?? {}).map(
          e => [...e, "data_collection"]
        ),
      ];
      optionalEntries.forEach(([perm, phrase, type], i) => {
        const input = htmlElement(document, "sval-switch", {
          checked: lazy.Extension.isAllSitesPermission(perm)
            ? allSitesGranted
            : granted.permissions.includes(perm) ||
              granted.origins.includes(perm) ||
              !!granted.data_collection?.includes(perm),
          dataset: { svalKey: `page-optional-${i}` },
        });
        input.addEventListener("change", () =>
          this.setOptionalPermission(addon, perm, type, input.checked).catch(
            err =>
              lazy.SvalLog.warn(
                `an extension's permission was not changed: ${lazy.SvalLog.errorName(err)}`
              )
          )
        );
        rows.push(
          window.SvalSitePageSettings._sitePageRow(
            `extension-optional-${i}`,
            this._rowLabel(input, phrase),
            text("extensions-page-permission-optional"),
            input
          )
        );
      });

      if (!rows.length) {
        rows.push(
          ui._emptyState(
            text("extensions-page-permissions-empty-title"),
            text("extensions-page-permissions-empty-body", { name: addon.name })
          )
        );
      }
      return this._card(
        "permissions",
        text("extensions-page-permissions-card"),
        ...rows
      );
    },

    /**
     * Where the extension runs, as one choice of three, and under the last
     * two the sites it names, each with its remove button, and a field that
     * adds one (`SvalExtensionSites`; extension Workspaces spec §3.6). Every
     * site and Every site except these share one stored default, so the page
     * keeps the second chosen while its list is empty. A switch is saved and
     * synced, so a private window shows the choice and the sites alone.
     *
     * @param {object} addon
     * @returns {Element}
     */
    _sitesCard(addon) {
      const ui = this._ui;
      const sites = lazy.SvalExtensionSites;
      const offByDefault = sites.offByDefault(addon.id);
      const named = offByDefault
        ? sites.sitesOn(addon.id)
        : sites.sitesOff(addon.id);
      let mode = "only";
      if (!offByDefault) {
        const kept =
          this._sitesMode?.id === addon.id ? this._sitesMode.mode : "every";
        mode = named.length || kept === "except" ? "except" : "every";
      }
      this._sitesMode = { id: addon.id, mode };
      const choices = [
        ["every", text("extensions-page-sites-every")],
        ["except", text("extensions-page-sites-except")],
        ["only", text("extensions-page-sites-only")],
      ];
      const title = text("extensions-page-sites-card", { name: addon.name });
      const list = htmlElement(document, "sval-list", {
        className: "sval-blocking-list",
        attrs: { "aria-label": title },
      });
      const listRow = (site, remove) =>
        list.append(
          htmlElement(
            document,
            "sval-row",
            { dataset: { extensionSite: site } },
            htmlElement(
              document,
              "span",
              { className: "sval-agent-site", title: site },
              site
            ),
            remove
          )
        );
      if (inPrivateWindow()) {
        named.forEach(site => listRow(site, null));
        return this._card(
          "sites",
          title,
          window.SvalSitePageSettings._sitePageValue(
            "extension-sites-mode",
            choices.find(([value]) => value === mode)[1],
            mode
          ),
          ...(mode === "every" ? [] : [list]),
          htmlElement(
            document,
            "p",
            { className: "sval-note" },
            text("extensions-page-sites-private-note")
          )
        );
      }
      const warn = err =>
        lazy.SvalLog.warn(
          `an extension's site switch did not apply: ${lazy.SvalLog.errorName(err)}`
        );
      const switchOff = (site, off) =>
        sites
          .setOff(addon.id, site, off)
          .then(() => sites.reloadSite(site))
          .catch(warn);
      const choice = window.SvalSitePageSettings._sitePageSelect(
        "extension-sites-mode",
        choices,
        mode,
        chosen => {
          this._sitesMode = { id: addon.id, mode: chosen };
          sites
            .changeAndReload(addon.id, async () => {
              await sites.setOffByDefault(addon.id, chosen === "only");
              if (chosen === "every") {
                for (const site of sites.sitesOff(addon.id)) {
                  await sites.setOff(addon.id, site, false);
                }
              }
            })
            .catch(warn)
            .finally(() => this.draw());
        }
      );
      choice.dataset.svalKey = "sites-mode";
      choice.setAttribute("aria-label", title);
      const rows = [choice];
      if (mode !== "every") {
        named.forEach((site, i) => {
          const remove = ui._iconButton(
            "close",
            text("extensions-page-sites-remove", { site }),
            {
              slot: "end",
              className: "sval-agent-remove",
              dataset: { svalKey: `sites-remove-${i}` },
            }
          );
          remove.addEventListener("click", () => switchOff(site, offByDefault));
          listRow(site, remove);
        });
        const entry = htmlElement(document, "sval-field", {
          size: "compact",
          mono: true,
          className: "sval-add-input",
          placeholder: "example.com",
          spellcheck: false,
          dataset: { svalKey: "sites-entry" },
          attrs: {
            "aria-label":
              mode === "only"
                ? text("extensions-page-sites-entry-on", { name: addon.name })
                : text("extensions-page-sites-entry-off", { name: addon.name }),
          },
        });
        const add = htmlElement(
          document,
          "sval-button",
          {
            dataset: { svalKey: "sites-add" },
          },
          text("extensions-page-sites-add")
        );
        const addSite = () => {
          const { site } = lazy.siteOfEntry(entry.value);
          entry.error = site ? "" : text("extensions-page-sites-invalid");
          if (site) {
            switchOff(site, !offByDefault);
          }
        };
        add.addEventListener("click", addSite);
        entry.addEventListener("keydown", event => {
          if (event.key === "Enter") {
            addSite();
          }
        });
        rows.push(
          list,
          htmlElement(
            document,
            "div",
            { className: "sval-site-entry" },
            entry,
            add
          )
        );
      }
      return this._card("sites", title, ...rows);
    },

    /**
     * @param {object} addon
     * @returns {?Element} The card that removes the extension, when it can
     *   be removed.
     */
    _removeCard(addon) {
      if (!can(addon, lazy.AddonManager.PERM_CAN_UNINSTALL)) {
        return null;
      }
      // The agent page's Unpair card (`settings-agents.js`): a line on what
      // removing does, and a button that names the extension.
      const button = htmlElement(
        document,
        "sval-button",
        {
          type: "danger",
          dataset: { svalKey: "page-remove" },
        },
        text("extensions-page-remove", { name: addon.name })
      );
      button.addEventListener("click", () => this.askToRemove(addon));
      return htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { extensionCard: "remove" },
          attrs: { "aria-label": text("extensions-page-remove-card") },
        },
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          text("extensions-page-remove-note", { name: addon.name })
        ),
        button
      );
    },

    /**
     * Asks whether to remove `addon`, and removes it at once on a yes.
     *
     * @param {object} addon
     * @param {object} [where]
     * @param {string} [where.state] The confirmation's `data-state`.
     * @param {Element} [where.message] The status line that says it went.
     */
    async askToRemove(
      addon,
      { state = REMOVE_STATE, message = this._els.message } = {}
    ) {
      const ui = this._ui;
      // A synced extension, while another device syncs, asks where to go
      // from instead (extension sync spec §6).
      let where;
      try {
        where = await lazy.SvalExtensionSync.removeAsking(
          window.browsingContext.topChromeWindow,
          addon
        );
      } catch (err) {
        lazy.SvalLog.warn(
          `an extension was not removed: ${lazy.SvalLog.errorName(err)}`
        );
        return;
      }
      if (where !== null) {
        if (where !== "cancelled") {
          this._removed(addon, message);
        }
        return;
      }
      const { ok } = await ui._confirm({
        title: text("extensions-remove-title", { name: addon.name }),
        body: text("extensions-remove-body", { name: addon.name }),
        ok: text("extensions-remove-confirm"),
        tone: "danger",
        state,
      });
      if (!ok) {
        return;
      }
      try {
        await addon.uninstall();
      } catch (err) {
        lazy.SvalLog.warn(
          `an extension was not removed: ${lazy.SvalLog.errorName(err)}`
        );
        return;
      }
      this._removed(addon, message);
    },

    /**
     * Says the extension is gone, and leaves its page if it showed.
     *
     * @param {object} addon
     * @param {Element} message The status line that says it went.
     */
    _removed(addon, message) {
      this._ui._say(message, text("extensions-removed", { name: addon.name }));
      if (this._shown === addon.id) {
        this._backToList();
      }
    },

    /**
     * An extension's commands, each with its name in about:addons' words
     * when the extension gives none (`addon-shortcuts.mjs`).
     *
     * @param {object} addon
     * @returns {Promise<?Array<{name: string, title: string, shortcut: string, default: string}>>}
     *   None when the extension isn't running or has no commands.
     */
    async _commands(addon) {
      const shortcuts = WebExtensionPolicy.getByID(addon.id)?.extension
        ?.shortcuts;
      if (!shortcuts) {
        return null;
      }
      const commands = await shortcuts.allCommands();
      if (!commands.length) {
        return null;
      }
      const ids = commands.map(c =>
        c.description ? null : BUILT_IN_COMMANDS.get(c.name)
      );
      const wanted = ids.filter(Boolean);
      const values = wanted.length
        ? await document.l10n.formatValues(wanted)
        : [];
      const word = new Map(wanted.map((id, i) => [id, values[i]]));
      return commands.map((command, i) => ({
        name: command.name,
        title: word.get(ids[i]) || command.description || command.name,
        shortcut: command.shortcut ?? "",
        default: shortcuts.manifestCommands?.get(command.name)?.shortcut ?? "",
      }));
    },

    /**
     * A table of commands and their shortcuts, as the Keyboard shortcuts
     * category draws Firefox's (`SvalKeyboardSettings.table`).
     *
     * @param {string} headingId The id of the heading that names it, which
     *   its rows' ids start with.
     * @param {object[]} commands `_commands`' answer.
     * @param {?object} addon The extension whose shortcuts the table
     *   changes, or null for a table that only shows them.
     * @returns {Element}
     */
    _commandTable(headingId, commands, addon) {
      const keys = window.SvalKeyboardSettings;
      return keys.table(
        headingId,
        commands.map((command, i) => {
          const id = `${headingId}-${i}`;
          const row = keys.row(
            id,
            command.title,
            command.shortcut
              ? shortcutText(command.shortcut)
              : text("extensions-shortcut-none")
          );
          row.classList.toggle("sval-keys-unassigned", !command.shortcut);
          if (addon && !inPrivateWindow()) {
            this._editableRow(row, id, addon, command);
          }
          return row;
        })
      );
    },

    /**
     * The extension's commands, each with Change, Clear and Reset, as the
     * Keyboard shortcuts category changes Firefox's keys.
     *
     * @param {object} addon
     * @returns {Promise<?Element>}
     */
    async _shortcutsCard(addon) {
      const commands = await this._commands(addon);
      if (!commands) {
        return null;
      }
      // `_card` names its heading by its key.
      return this._card(
        "shortcuts",
        text("extensions-page-shortcuts-card"),
        this._commandTable("sval-extension-shortcuts-title", commands, addon)
      );
    },

    /** The row whose shortcut is being changed, or null. */
    _editing: null,

    /**
     * Gives `row` its Change, Clear and Reset buttons, and the field that
     * takes a new shortcut.
     *
     * @param {Element} row
     * @param {string} id
     * @param {object} addon
     * @param {object} command One of `_commands`' answers.
     */
    _editableRow(row, id, addon, command) {
      const input = window.SvalKeyboardSettings.buttons(row, id, {
        attrs: {
          "aria-label": text("extensions-shortcut-new-label", {
            command: command.title,
          }),
        },
        placeholder: text("extensions-shortcut-placeholder"),
      });
      const action = name => row.querySelector(`[data-action="${name}"]`);
      action("clear").hidden = !command.shortcut;
      action("reset").hidden = command.shortcut === command.default;
      const warn = err =>
        lazy.SvalLog.warn(
          `an extension's shortcut was not changed: ${lazy.SvalLog.errorName(err)}`
        );
      const shortcuts = () =>
        WebExtensionPolicy.getByID(addon.id)?.extension?.shortcuts;
      action("change").addEventListener("click", () => {
        this._stopEditing(false);
        this._editing = row;
        row.classList.add("sval-keys-editing");
        action("change").hidden = true;
        action("cancel").hidden = false;
        input.hidden = false;
        input.value = "";
        input.focus();
      });
      // Pressing Cancel would take the focus from the field, whose focusout
      // ends the change and hides Cancel before its click.
      action("cancel").addEventListener("mousedown", event =>
        event.preventDefault()
      );
      action("cancel").addEventListener("click", () => this._stopEditing(true));
      input.addEventListener("focusout", () => this._stopEditing(false));
      input.addEventListener("keydown", event =>
        this._onShortcutKey(event, addon, command).catch(warn)
      );
      action("clear").addEventListener("click", () =>
        shortcuts()
          ?.updateCommand({ name: command.name, shortcut: "" })
          .then(() => this.draw(), warn)
      );
      action("reset").addEventListener("click", () =>
        shortcuts()
          ?.resetCommand(command.name)
          .then(() => this.draw(), warn)
      );
      row.dataset.command = command.name;
    },

    /**
     * Ends a change: the field goes and the Change button is back.
     *
     * @param {boolean} focus Whether the Change button takes focus.
     */
    _stopEditing(focus) {
      const row = this._editing;
      if (!row) {
        return;
      }
      this._editing = null;
      row.classList.remove("sval-keys-editing");
      const input = row.querySelector(".sval-keys-new");
      input.hidden = true;
      input.value = "";
      row.querySelector('[data-action="cancel"]').hidden = true;
      const change = row.querySelector('[data-action="change"]');
      change.hidden = false;
      if (focus) {
        change.focus();
      }
    },

    /**
     * A key pressed in a shortcut's field. A valid shortcut no other
     * extension or Sval uses is saved; any other says why in the field, as
     * about:addons' editor checks it (`onShortcutChange`).
     *
     * @param {KeyboardEvent} event
     * @param {object} addon
     * @param {object} command
     */
    async _onShortcutKey(event, addon, command) {
      const input = event.target;
      if (event.key === "Tab") {
        return;
      }
      event.preventDefault();
      event.stopPropagation();
      if (event.key === "Escape") {
        this._stopEditing(true);
        return;
      }
      const { ShortcutUtils } = lazy;
      const refuse = reason => {
        input.value = reason;
        input.select();
      };
      const { getShortcutForEvent } = await import(
        // about:addons' shortcut editor.
        "chrome://mozapps/content/extensions/components/addon-shortcuts.mjs"
      );
      const shortcut = getShortcutForEvent(event);
      if (ShortcutUtils.getSystemActionForEvent(event)) {
        refuse(
          text("extensions-shortcut-used-by-brand", {
            shortcut: shortcutText(shortcut),
          })
        );
        return;
      }
      if (["Shift", "Control", "Alt", "Meta"].includes(event.key)) {
        // Modifiers alone, `Command+Shift+`, shown as they are held.
        input.value = shortcutText(shortcut);
        return;
      }
      const chrome = window.browsingContext.topChromeWindow;
      switch (ShortcutUtils.validate(shortcut)) {
        case ShortcutUtils.IS_VALID:
          break;
        case ShortcutUtils.MODIFIER_REQUIRED:
          refuse(
            text("extensions-shortcut-modifier-required", {
              platform: lazy.AppConstants.platform,
            })
          );
          return;
        default:
          refuse(text("extensions-shortcut-invalid"));
          return;
      }
      if (ShortcutUtils.isSystem(chrome, shortcut)) {
        refuse(
          text("extensions-shortcut-used-by-brand", {
            shortcut: shortcutText(shortcut),
          })
        );
        return;
      }
      const taken = new lazy.ExtensionShortcutKeyMap();
      await taken.buildForAddonIds(
        (await this._extensions()).map(each => each.id)
      );
      const users = [...(taken.get(shortcut) ?? [])].filter(
        user =>
          !(user.addonName === addon.name && user.commandName === command.name)
      );
      if (users.length) {
        refuse(
          text("extensions-shortcut-used-by-extension", {
            name: users[0].addonName,
            shortcut: shortcutText(shortcut),
          })
        );
        return;
      }
      await WebExtensionPolicy.getByID(
        addon.id
      )?.extension?.shortcuts?.updateCommand({ name: command.name, shortcut });
      this._stopEditing(true);
      this.draw();
    },

    /**
     * One card per extension that has commands, as the Keyboard shortcuts
     * category draws Firefox's groups, each with a button to the
     * extension's own card, where they change.
     *
     * @param {object[]} extensions
     * @returns {Promise<Element[]>}
     */
    async _shortcutCards(extensions) {
      const cards = [];
      for (const addon of extensions) {
        const commands = await this._commands(addon);
        if (!commands) {
          continue;
        }
        const headingId = `sval-keys-extension-${cards.length}`;
        const change = htmlElement(
          document,
          "sval-button",
          {
            dataset: { svalKey: `keys-change:${addon.id}` },
            attrs: { "aria-describedby": headingId },
          },
          text("extensions-shortcuts-change")
        );
        change.addEventListener("click", () =>
          window.SvalSettingsPage.open(
            CATEGORY,
            subcategoryOf(addon.id, "shortcuts")
          )
        );
        cards.push(
          htmlElement(
            document,
            "section",
            {
              className: "sval-card sval-keys-group",
              dataset: { extensionId: addon.id },
              attrs: { "aria-labelledby": headingId },
            },
            htmlElement(
              document,
              "div",
              { className: "sval-keys-group-head" },
              htmlElement(document, "h2", { id: headingId }, addon.name),
              change
            ),
            this._commandTable(headingId, commands, null)
          )
        );
      }
      return cards;
    },
  };

  window.SvalExtensionsSettings = SvalExtensionsSettings;
}
