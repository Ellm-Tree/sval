/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's own sections of Settings that are drawn from a config, and the
 * settings Firefox's config modules read from the page that hosts them.
 */

import { Preferences } from "chrome://global/content/preferences/Preferences.mjs";
import { SettingGroupManager } from "chrome://browser/content/preferences/config/SettingGroupManager.mjs";
import { NEW_WINDOW_PAGES } from "chrome://browser/content/sval/settings/settings-panes-config.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
  HOME_FAVORITES_PREF:
    "moz-src:///browser/components/sval/SvalHomePage.sys.mjs",
  openSvalDialogPage: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  ShellService: "moz-src:///browser/components/shell/ShellService.sys.mjs",
});

/** The dialog that picks one item of a long list (`list-picker.js`). */
const LIST_PICKER_URL = "chrome://browser/content/sval/list-picker.xhtml";

/** What separates the codes in `intl.accept_languages`, as Firefox reads it. */
const LANGUAGE_SEPARATOR = /\s*(?:,|$)\s*/;

/**
 * Adds each pref Settings reads that no module has added yet.
 *
 * @param {Array<{id: string, type: string}>} prefs
 */
function addPrefs(prefs) {
  for (const pref of prefs) {
    if (!Preferences.get(pref.id)) {
      Preferences.add(pref);
    }
  }
}

/**
 * The settings Firefox's config modules name as dependencies or items, and
 * the prefs their settings read, which none of those modules defines. A
 * setting's dependencies are read once, when it is
 * made (`Setting.deps`), so these exist before any module is imported.
 */
export function registerHostSettings() {
  addPrefs([
    { id: "browser.privatebrowsing.autostart", type: "bool" },
    { id: "browser.ai.control.default", type: "string" },
    { id: "browser.ai.control.translations", type: "string" },
    { id: "browser.shell.checkDefaultBrowser", type: "bool" },
    { id: lazy.HOME_FAVORITES_PREF, type: "bool" },
  ]);
  Preferences.addSetting({
    id: "privateBrowsingAutoStart",
    pref: "browser.privatebrowsing.autostart",
  });
  Preferences.addSetting({
    id: "aiControlDefault",
    pref: "browser.ai.control.default",
  });
  Preferences.addSetting({
    id: "aiControlTranslations",
    pref: "browser.ai.control.translations",
  });
  // The proxy's button in Privacy and protection's Advanced.
  Preferences.addSetting({
    id: "connectionSettings",
    onUserClick: () =>
      window.gSubDialog.open(
        "chrome://browser/content/preferences/dialogs/connection.xhtml"
      ),
    controllingExtensionInfo: {
      storeId: "proxy.settings",
      l10nId: "extension-controlling-proxy-config",
      allowControl: true,
    },
  });
}

/**
 * Whether this build can tell, and set, the default browser. A Flatpak
 * sandbox lets it do neither (`nsIGIOService.isRunningUnderFlatpak`).
 *
 * @returns {boolean}
 */
function canCheckDefault() {
  return (
    lazy.AppConstants.HAVE_SHELL_SERVICE &&
    !window.gGIOService?.isRunningUnderFlatpak
  );
}

function isDefault() {
  return canCheckDefault() && lazy.ShellService.isDefaultBrowser(false, true);
}

/** Whether a policy or a locked pref keeps the user from making Sval the default. */
function mayMakeDefault() {
  return (
    Services.policies.isAllowed("setDefaultBrowser") &&
    !Services.prefs.prefIsLocked("pref.general.disable_button.default_browser")
  );
}

/**
 * General's default browser: whether Sval is the default, a button that
 * makes it the default, and whether Sval checks at each launch. The answer
 * comes from the system, which another app can change while the page is
 * open, so it is asked again each time the page comes back into view.
 */
function registerDefaultBrowser() {
  let making = false;
  Preferences.addSetting({
    id: "svalIsDefault",
    visible: canCheckDefault,
    setup(emitChange) {
      const recheck = () => {
        if (document.visibilityState === "visible") {
          emitChange();
        }
      };
      window.addEventListener("focus", recheck);
      document.addEventListener("visibilitychange", recheck);
      return () => {
        window.removeEventListener("focus", recheck);
        document.removeEventListener("visibilitychange", recheck);
      };
    },
    getControlConfig(config) {
      const already = isDefault();
      return {
        ...config,
        l10nId: already ? "is-default-browser-2" : "is-not-default-browser-2",
        options:
          already || !mayMakeDefault()
            ? []
            : [
                {
                  control: "moz-button",
                  l10nId: "set-as-my-default-browser-2",
                  slot: "actions",
                  disabled: making,
                  controlAttrs: { id: "setDefaultButton", type: "primary" },
                },
              ],
      };
    },
    onUserClick(event, deps, setting) {
      if (making || isDefault() || !mayMakeDefault()) {
        return;
      }
      making = true;
      setting.onChange();
      Services.prefs.setBoolPref("browser.shell.checkDefaultBrowser", true);
      lazy.ShellService.setDefaultBrowser(false)
        .catch(err => console.error(err))
        .finally(() => {
          making = false;
          setting.onChange();
        });
    },
  });
  Preferences.addSetting({
    id: "svalAlwaysCheckDefault",
    pref: "browser.shell.checkDefaultBrowser",
    visible: canCheckDefault,
  });
  SettingGroupManager.registerGroup("svalDefaultBrowser", {
    l10nId: "home-default-browser-title",
    controlAttrs: { searchkeywords: "default browser check" },
    items: [
      { id: "svalIsDefault", control: "moz-box-item" },
      { id: "svalAlwaysCheckDefault", l10nId: "always-check-default" },
    ],
  });
}

/** Firefox's button that opens the list of pages new windows open. */
const PAGES_BUTTON = "homepageGoToCustomHomepageUrlPanel";

/**
 * A Home page item of Firefox's, with the choice of pages of your own and
 * its button in Sval's words.
 *
 * @param {object} item
 * @returns {object}
 */
function inSvalWords(item) {
  if (item.id === "homepageNewWindows") {
    return {
      ...item,
      options: item.options.map(option =>
        option.value === "custom"
          ? {
              ...option,
              l10nId: undefined,
              controlAttrs: { label: "Pages you choose" },
            }
          : option
      ),
    };
  }
  if (item.id === PAGES_BUTTON) {
    return {
      ...item,
      l10nId: undefined,
      controlAttrs: { ...item.controlAttrs, label: NEW_WINDOW_PAGES },
    };
  }
  return item;
}

/**
 * Workspaces' home page: what new windows and new tabs open, Firefox's
 * settings for it, and whether Sval's home page shows pins. The choice of
 * pages of your own, its button and the page that lists them are named in
 * Sval's words, for what they act on.
 */
function registerHomepage() {
  Preferences.addSetting({
    id: "svalHomeFavorites",
    pref: lazy.HOME_FAVORITES_PREF,
  });
  const homepage = SettingGroupManager.get("homepage");
  SettingGroupManager.registerGroup("svalHomepage", {
    ...homepage,
    l10nId: undefined,
    controlAttrs: { label: "Home page", searchkeywords: "homepage new tab" },
    items: [
      ...homepage.items.map(inSvalWords),
      {
        id: "svalHomeFavorites",
        controlAttrs: {
          id: "sval-home-favorites",
          label: "Show pins on the home page",
        },
      },
    ],
  });
  SettingGroupManager.registerGroup("svalCustomHomepage", {
    ...SettingGroupManager.get("customHomepage"),
    l10nId: undefined,
    controlAttrs: { label: NEW_WINDOW_PAGES },
  });
}

/**
 * Appearance's Theme: Firefox's light or dark choice, with a way to the
 * theme add-ons, which Extensions lists. Firefox's own way to them is a
 * section of its own that names Firefox and opens the add-ons page.
 */
function registerAppearance() {
  Preferences.addSetting({
    id: "svalManageThemes",
    onUserClick: () => window.SvalSettingsPage.open("extensions", "themes"),
  });
  const group = SettingGroupManager.get("appearance");
  SettingGroupManager.registerGroup("svalAppearance", {
    ...group,
    items: [
      ...group.items,
      {
        id: "svalManageThemes",
        control: "moz-box-button",
        controlAttrs: { id: "sval-manage-themes", label: "Manage themes" },
      },
    ],
  });
}

/**
 * Search and Launcher's suggestions: Firefox's address bar group, whose
 * heading is its first item's, under a heading of the section's own that
 * names the Launcher, where they show, so it is not taken for Appearance's
 * Address bar.
 */
function registerAddressBarSuggestions() {
  const group = SettingGroupManager.get("firefoxSuggest");
  const [fieldset] = group.items;
  SettingGroupManager.registerGroup("svalAddressBarSuggestions", {
    subcategory: group.subcategory,
    supportPage: fieldset.supportPage,
    controlAttrs: {
      label: "Launcher suggestions",
      searchkeywords: "address bar suggestions history open tabs",
    },
    items: fieldset.items,
  });
}

/**
 * Firefox's search engine section, and the switch it holds for what the
 * address bar shows on a results page, which sits with the rest of what the
 * address bar shows, in Appearance.
 */
function registerSearchTerms() {
  const SEARCH_TERMS = "searchShowSearchTermCheckbox";
  const engine = SettingGroupManager.get("defaultEngine");
  SettingGroupManager.registerGroup("svalDefaultEngine", {
    ...engine,
    items: engine.items.filter(item => item.id !== SEARCH_TERMS),
  });
  SettingGroupManager.registerGroup("svalAddressBarSearchTerms", {
    items: engine.items.filter(item => item.id === SEARCH_TERMS),
  });
}

/**
 * Website language: Firefox's list of the languages pages are asked for, in
 * order, headed by one Add language button that opens a picker of the
 * languages not in the list, with a search field. Picking one puts it first
 * in the list, as Firefox's own Add does.
 */
function registerWebsiteLanguage() {
  Preferences.addSetting({
    id: "svalAddWebsiteLanguage",
    deps: ["availableLanguages", "acceptLanguages"],
    async onUserClick(event, { availableLanguages, acceptLanguages }) {
      const accepted = new Set(acceptLanguages.value.split(LANGUAGE_SEPARATOR));
      const collator = new Services.intl.Collator(undefined, {
        usage: "sort",
      });
      const items = availableLanguages.value
        .filter(language => !accepted.has(language.code))
        .sort((a, b) => collator.compare(a.displayName, b.displayName))
        .map(language => ({
          value: language.code,
          label: `${language.displayName} [${language.code}]`,
        }));
      const args = {
        title: "Add a language",
        placeholder: "Search languages",
        none: "No languages match.",
        items,
      };
      await lazy.openSvalDialogPage(
        window.browsingContext.topChromeWindow,
        LIST_PICKER_URL,
        args
      );
      if (!args.result) {
        return;
      }
      const languages = acceptLanguages.value
        .split(LANGUAGE_SEPARATOR)
        .filter(Boolean);
      acceptLanguages.value = [args.result, ...languages].join(",");
    },
  });
  const group = SettingGroupManager.get("websiteLanguage");
  SettingGroupManager.registerGroup("svalWebsiteLanguage", {
    ...group,
    items: group.items.map(item => ({
      ...item,
      options: item.options?.map(option =>
        option.slot === "header"
          ? {
              ...option,
              items: [
                {
                  id: "svalAddWebsiteLanguage",
                  control: "moz-button",
                  slot: "actions",
                  controlAttrs: { label: "Add language" },
                },
              ],
            }
          : option
      ),
    })),
  });
}

/**
 * Spell check: Firefox's switch and its link to more dictionaries, with the
 * dictionaries installed between them, each with Remove, which uninstalls
 * it. The list follows installs and removals made anywhere.
 */
function registerSpellCheck() {
  /** @type {object[]} The installed dictionaries, by name. */
  let dictionaries = [];
  Preferences.addSetting({
    id: "svalDictionaries",
    setup(emitChange) {
      const read = async () => {
        const addons = await lazy.AddonManager.getAddonsByTypes(["dictionary"]);
        dictionaries = addons.sort((a, b) => a.name.localeCompare(b.name));
        emitChange();
      };
      const listener = {
        onInstalled: addon => addon.type === "dictionary" && read(),
        onUninstalled: addon => addon.type === "dictionary" && read(),
      };
      lazy.AddonManager.addAddonListener(listener);
      read();
      return () => lazy.AddonManager.removeAddonListener(listener);
    },
    visible: () => !!dictionaries.length,
    getControlConfig(config) {
      return {
        ...config,
        options: [
          {
            id: "svalDictionariesHeader",
            control: "moz-box-item",
            slot: "header",
            controlAttrs: { label: "Installed dictionaries" },
          },
          ...dictionaries.map(addon => ({
            id: `svalDictionary-${addon.id}`,
            control: "moz-box-item",
            controlAttrs: { label: addon.name },
            options: [
              {
                control: "moz-button",
                slot: "actions",
                iconSrc: "chrome://global/skin/icons/delete.svg",
                controlAttrs: {
                  "aria-label": `Remove ${addon.name}`,
                  action: "remove",
                  addonid: addon.id,
                },
              },
            ],
          })),
        ],
      };
    },
    async onUserClick(event) {
      const button = event.target.closest?.('[action="remove"]');
      const id = button?.getAttribute("addonid");
      if (!id) {
        return;
      }
      const addon = await lazy.AddonManager.getAddonByID(id);
      await addon?.uninstall();
    },
  });
  const group = SettingGroupManager.get("spellCheck");
  const [first, ...rest] = group.items;
  SettingGroupManager.registerGroup("svalSpellCheck", {
    ...group,
    items: [
      first,
      { id: "svalDictionaries", control: "moz-box-group" },
      ...rest,
    ],
  });
}

/** Registers Sval's sections drawn from configs that build on Firefox's. */
export function registerSections() {
  registerDefaultBrowser();
  registerWebsiteLanguage();
  registerSpellCheck();
  registerHomepage();
  registerAppearance();
  registerAddressBarSuggestions();
  registerSearchTerms();
}
