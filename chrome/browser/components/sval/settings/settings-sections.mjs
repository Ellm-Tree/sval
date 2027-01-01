/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's own sections of Settings that are drawn from a config, and the
 * settings Firefox's config modules read from the page that hosts them.
 */

import { Preferences } from "chrome://global/content/preferences/Preferences.mjs";
import { SettingGroupManager } from "chrome://browser/content/preferences/config/SettingGroupManager.mjs";

const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/settings.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
  DESKTOP_THEME_PREF:
    "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
  SvalDesktopTheme:
    "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
  capsOf: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  HOME_FAVORITES_PREF:
    "moz-src:///browser/components/sval/SvalHomePage.sys.mjs",
  NEW_TAB_URL_PREF: "moz-src:///browser/components/sval/SvalHomePage.sys.mjs",
  markedCaps: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  TRANSPARENCY_PREF:
    "moz-src:///browser/components/sval/SvalTransparency.sys.mjs",
  openSvalDialogPage: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  SvalLanguages: "moz-src:///browser/components/sval/SvalLanguages.sys.mjs",
  ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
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
        controlAttrs: {
          ...config.controlAttrs,
          label: already
            ? text("settings-default-is")
            : text("settings-default-is-not"),
        },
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
    icon: "default-browser",
    controlAttrs: { searchkeywords: text("settings-default-keywords") },
    items: [
      { id: "svalIsDefault", control: "moz-box-item" },
      {
        id: "svalAlwaysCheckDefault",
        controlAttrs: {
          label: text("settings-default-check-label"),
          description: text("settings-default-check-description"),
        },
      },
    ],
  });
}

/**
 * `item` with its words given here in place of Firefox's message.
 *
 * @param {object} item
 * @param {string} label
 * @param {string} [description]
 * @returns {object}
 */
function worded(item, label, description) {
  return {
    ...item,
    l10nId: undefined,
    controlAttrs: {
      ...item.controlAttrs,
      label,
      ...(description ? { description } : {}),
    },
  };
}

/**
 * `items` with Sval's words for the ones `words` names, by an item's id or,
 * for a choice that has none, its value, at any depth.
 *
 * @param {object[]} items
 * @param {{[key: string]: string[]}} words Each one's label and, where it
 *   has one, the line under it.
 * @returns {object[]}
 */
function reworded(items, words) {
  return items.map(item => {
    const mine = words[item.id ?? item.value];
    let next = mine ? worded(item, ...mine) : item;
    for (const key of ["items", "options"]) {
      if (next[key]) {
        next = { ...next, [key]: reworded(next[key], words) };
      }
    }
    return next;
  });
}

/**
 * A group's item by its id, wherever the group nests it.
 *
 * @param {string} groupId
 * @param {string} id
 * @returns {object}
 */
function itemOf(groupId, id) {
  const lookIn = items => {
    for (const item of items ?? []) {
      if (item.id === id) {
        return item;
      }
      const inside = lookIn(item.items) ?? lookIn(item.options);
      if (inside) {
        return inside;
      }
    }
    return null;
  };
  const item = lookIn(SettingGroupManager.get(groupId).items);
  if (!item) {
    throw new Error(`settings group ${groupId} has no item ${id}`);
  }
  return item;
}

/**
 * A section of Firefox's under an id of Sval's, with an icon and, where
 * `more` gives them, Sval's words for its heading, its line and its rows.
 *
 * @param {string} id
 * @param {string} from Firefox's group.
 * @param {string} icon Its name in `SvalIcons`.
 * @param {{label?: string, description?: string, words?: object, omit?: string[], unlinked?: string[], added?: object}} [more]
 *   `omit` names rows of Firefox's the section leaves out. `unlinked` names
 *   what loses its Learn more link, the section itself by `id`: a link
 *   stays only where the page it opens explains the setting it is beside.
 *   `added` maps a row of Firefox's that holds rows to Sval's rows after
 *   them.
 */
function registerAs(
  id,
  from,
  icon,
  { label, description, words, omit = [], unlinked = [], added = {} } = {}
) {
  const group = SettingGroupManager.get(from);
  const withoutLinks = rows =>
    rows.map(row => ({
      ...row,
      ...(unlinked.includes(row.id) ? { supportPage: undefined } : {}),
      ...(row.items
        ? { items: [...withoutLinks(row.items), ...(added[row.id] ?? [])] }
        : {}),
    }));
  const items = withoutLinks(
    group.items.filter(item => !omit.includes(item.id))
  );
  SettingGroupManager.registerGroup(id, {
    ...group,
    ...(unlinked.includes(id) ? { supportPage: undefined } : {}),
    icon,
    ...(label
      ? {
          l10nId: undefined,
          controlAttrs: { ...group.controlAttrs, label, description },
        }
      : {}),
    items: words ? reworded(items, words) : items,
  });
}

/**
 * The address `typed` names as one a new tab can open, or "" for none: a
 * web page's, with `https://` where the user left the scheme out.
 *
 * @param {string} typed
 * @returns {string}
 */
function newTabAddress(typed) {
  const address = String(typed).trim();
  if (!address) {
    return "";
  }
  try {
    const uri = Services.io.newURI(
      /^[a-z][a-z0-9+.-]*:\/\//i.test(address) ? address : `https://${address}`
    );
    return uri.schemeIs("https") || uri.schemeIs("http") ? uri.spec : "";
  } catch {
    return "";
  }
}

/**
 * General's New tabs: what a new tab opens with, and whether Sval's home
 * page shows pins. A window opens on a Workspace's tabs, and one on a
 * Workspace with none starts with a tab like any new one, so the one
 * choice sets what new tabs open and Firefox's setting for the home page
 * together. A page of the user's own is an address of Sval's keeping
 * (`SvalHomePage.watchNewTabAddress`), since Firefox keeps one for an
 * extension alone. Firefox's own rows for the home page are left out with
 * its list of several pages, each of which a window would open.
 */
function registerHome() {
  const HOME = "browser.startup.homepage";
  addPrefs([{ id: lazy.NEW_TAB_URL_PREF, type: "string" }]);
  Preferences.addSetting({
    id: "svalHomeFavorites",
    pref: lazy.HOME_FAVORITES_PREF,
  });
  // Whether the user chose a page of their own and has yet to give its
  // address, which is when the setting has one to keep.
  let choosingAddress = false;
  const address = () => Services.prefs.getStringPref(lazy.NEW_TAB_URL_PREF);
  Preferences.addSetting({
    id: "svalNewTabs",
    deps: ["homepageNewTabs", "homepageNewWindows"],
    setup: emitChange => {
      Services.prefs.addObserver(lazy.NEW_TAB_URL_PREF, emitChange);
      return () =>
        Services.prefs.removeObserver(lazy.NEW_TAB_URL_PREF, emitChange);
    },
    get: (_value, { homepageNewTabs }) =>
      choosingAddress || address() ? "custom" : homepageNewTabs.value,
    set: (value, { homepageNewTabs, homepageNewWindows }, setting) => {
      choosingAddress = value === "custom";
      if (choosingAddress) {
        setting.onChange();
        return;
      }
      // Before an extension's page is chosen, which takes the address's
      // place.
      Services.prefs.clearUserPref(lazy.NEW_TAB_URL_PREF);
      homepageNewTabs.value = value;
      // An extension's new tab page is new tabs' alone.
      homepageNewWindows.value = value === "blank" ? "blank" : "home";
    },
    // The choices Firefox's setting offers, an extension's page among them,
    // then a page of the user's own.
    getControlConfig: (config, { homepageNewTabs }) => {
      const shown = homepageNewTabs.getControlConfig(config);
      return {
        ...shown,
        options: [
          ...shown.options,
          {
            value: "custom",
            controlAttrs: { label: text("settings-new-tabs-custom") },
          },
        ],
      };
    },
  });
  Preferences.addSetting({
    id: "svalNewTabAddress",
    pref: lazy.NEW_TAB_URL_PREF,
    deps: ["svalNewTabs"],
    visible: ({ svalNewTabs }) => svalNewTabs.value === "custom",
    set: typed => {
      const url = newTabAddress(typed);
      // A Workspace with no tabs starts on the same page.
      if (url) {
        Services.prefs.setStringPref(HOME, url);
      } else {
        Services.prefs.clearUserPref(HOME);
      }
      return url;
    },
    // An address that changed nothing, or was no page's, is drawn again as
    // the setting has it.
    onUserChange: (_value, _deps, setting) => setting.onChange(),
  });
  SettingGroupManager.registerGroup("svalHome", {
    headingLevel: 2,
    icon: "home",
    controlAttrs: {
      label: text("settings-new-tabs-label"),
      description: text("settings-new-tabs-description"),
      searchkeywords: text("settings-new-tabs-keywords"),
    },
    items: [
      {
        ...reworded(
          [{ ...itemOf("homepage", "homepageNewTabs"), id: "svalNewTabs" }],
          {
            svalNewTabs: [text("settings-new-tabs-open-with")],
            home: [text("settings-new-tabs-home")],
            blank: [text("settings-new-tabs-blank")],
          }
        )[0],
        items: [
          {
            id: "svalNewTabAddress",
            control: "sval-field",
            controlAttrs: {
              id: "sval-new-tab-address",
              label: text("settings-new-tabs-address"),
              placeholder: "example.com",
              spellcheck: "false",
              autocomplete: "off",
            },
          },
        ],
      },
      {
        id: "svalHomeFavorites",
        controlAttrs: {
          id: "sval-home-favorites",
          label: text("settings-new-tabs-favorites"),
        },
      },
    ],
  });
}

/**
 * General's Confirmations: the questions Sval asks before it quits and
 * before it opens many tabs at once, each Firefox's own setting.
 */
function registerConfirmations() {
  // The quit key as Firefox's setting reads it, which hides the row where
  // there is none.
  const key = window.browsingContext.topChromeWindow.document.getElementById(
    "key_quitApplication"
  );
  const quitKey = key
    ? lazy.markedCaps(lazy.capsOf(lazy.ShortcutUtils.prettifyShortcut(key)))
    : "";
  SettingGroupManager.registerGroup("svalConfirmations", {
    headingLevel: 2,
    icon: "confirmations",
    controlAttrs: {
      label: text("settings-confirmations-label"),
      searchkeywords: text("settings-confirmations-keywords"),
    },
    items: [
      {
        id: "warnOnQuitKey",
        controlAttrs: {
          label: text("settings-confirmations-quit", { key: quitKey }),
        },
      },
      {
        id: "warnOpenMany",
        controlAttrs: { label: text("settings-confirmations-many-tabs") },
      },
    ],
  });
}

/**
 * General's Media: Firefox's Picture-in-Picture and DRM settings, with its
 * switch for the keyboard's and a headset's media keys.
 */
function registerMedia() {
  const media = SettingGroupManager.get("media");
  SettingGroupManager.registerGroup("svalMedia", {
    ...media,
    icon: "media",
    items: reworded(
      [
        ...media.items,
        // Its Learn more page says nothing of media keys.
        {
          ...itemOf("keyboardAndScrolling", "mediaControlToggleEnabled"),
          supportPage: undefined,
        },
      ],
      {
        pictureInPictureToggleEnabled: [
          text("settings-media-pip-label"),
          text("settings-media-pip-description"),
        ],
        pictureInPictureEnableWhenSwitchingTabs: [
          text("settings-media-pip-switching"),
        ],
        playDRMContent: [
          text("settings-media-drm-label"),
          text("settings-media-drm-description"),
        ],
        mediaControlToggleEnabled: [
          text("settings-media-keys-label"),
          text("settings-media-keys-description"),
        ],
      }
    ),
  });
}

/**
 * Appearance's Accessibility: Firefox's settings for it, a card for each
 * thing a person changes: zoom, fonts, colors, scrolling and the keyboard.
 */
function registerAccessibility() {
  registerAs("svalZoom", "zoom", "zoom", {
    label: text("settings-zoom-label"),
    description: text("settings-zoom-description"),
    // Zooming the text alone breaks the layout of pages built for zooming
    // the whole page.
    omit: ["zoomText", "zoomWarning"],
    words: { defaultZoom: [text("settings-zoom-default")] },
  });
  registerAs("svalFonts", "fonts", "fonts", {
    label: text("settings-fonts-label"),
    description: text("settings-fonts-description"),
    words: {
      defaultFont: [text("settings-fonts-font")],
      defaultFontSize: [text("settings-fonts-size")],
      advancedFonts: [text("settings-fonts-more")],
    },
  });
  const contrast = SettingGroupManager.get("contrast");
  SettingGroupManager.registerGroup("svalColors", {
    ...contrast,
    l10nId: undefined,
    icon: "contrast",
    controlAttrs: {
      ...contrast.controlAttrs,
      label: text("settings-colors-label"),
      description: text("settings-colors-description"),
    },
    items: [
      ...reworded(contrast.items, {
        contrastControlSettings: [text("settings-colors-replace")],
        contrastSettingsAuto: [text("settings-colors-replace-auto")],
        contrastSettingsOff: [text("settings-colors-replace-never")],
        contrastSettingsOn: [text("settings-colors-replace-always")],
        colors: [text("settings-colors-choose")],
      }),
      itemOf("motionAndLink", "alwaysUnderlineLinks"),
    ],
  });
  SettingGroupManager.registerGroup("svalScrolling", {
    headingLevel: 2,
    icon: "scroll-wheel",
    controlAttrs: {
      label: text("settings-scrolling-label"),
      searchkeywords: text("settings-scrolling-keywords"),
    },
    items: [
      itemOf("motionAndLink", "useSmoothScrolling"),
      worded(
        itemOf("keyboardAndScrolling", "useAutoScroll"),
        text("settings-scrolling-autoscroll-label"),
        text("settings-scrolling-autoscroll-description")
      ),
    ],
  });
  SettingGroupManager.registerGroup("svalKeyboardNav", {
    headingLevel: 2,
    icon: "keyboard",
    controlAttrs: {
      label: text("settings-keyboard-nav-label"),
      searchkeywords: text("settings-keyboard-nav-keywords"),
    },
    items: [
      itemOf("keyboardAndScrolling", "useFullKeyboardNavigation"),
      worded(
        itemOf("pageNavigation", "useCursorNavigation"),
        text("settings-keyboard-nav-caret-label"),
        text("settings-keyboard-nav-caret-description")
      ),
      worded(
        itemOf("pageNavigation", "searchStartTyping"),
        text("settings-keyboard-nav-find-typing")
      ),
    ],
  });
}

/**
 * Sections of Firefox's that Sval shows as they are, each with an icon and,
 * where Firefox's words don't say what the section is for, Sval's.
 */
function registerFirefoxSections() {
  registerAs("svalDownloadFolder", "downloads", "folder", {
    label: text("settings-downloads-folder-label"),
    description: text("settings-downloads-folder-description"),
    words: { alwaysAsk: [text("settings-downloads-always-ask")] },
  });
  registerAs("svalFileTypes", "applications", "files", {
    label: text("settings-file-types-label"),
    description: text("settings-file-types-description"),
    words: {
      handleNewFileTypes: [text("settings-file-types-other")],
      // The choice's two options, by their values.
      false: [text("settings-file-types-other-save")],
      true: [text("settings-file-types-other-ask")],
    },
  });
  registerAs("svalHttpsOnly", "httpsOnly", "protection-on", {
    label: text("settings-https-label"),
    description: text("settings-https-description"),
    words: {
      httpsOnlyRadioGroup: [text("settings-https-ask")],
      httpsOnlyRadioEnabled: [text("settings-https-ask-every-window")],
      httpsOnlyRadioEnabledPBM: [text("settings-https-ask-private")],
      httpsOnlyRadioDisabled: [
        text("settings-https-ask-never"),
        text("settings-https-ask-never-description"),
      ],
      httpsOnlyExceptionButton: [text("settings-https-exceptions")],
    },
  });
  // The warning that the protection is off heads the section, over the
  // switch it is about, and stays for as long as the switch is off.
  const WARNING = "safeBrowsingWarningMessageBox";
  const dangerous = SettingGroupManager.get("browsingProtection");
  const warningAttrs = {
    ...itemOf("browsingProtection", WARNING).controlAttrs,
  };
  delete warningAttrs.dismissable;
  SettingGroupManager.registerGroup("svalDangerous", {
    ...dangerous,
    l10nId: undefined,
    icon: "warning",
    controlAttrs: {
      ...dangerous.controlAttrs,
      label: text("settings-dangerous-label"),
      description: text("settings-dangerous-description"),
    },
    items: [
      worded(
        {
          ...itemOf("browsingProtection", WARNING),
          controlAttrs: warningAttrs,
        },
        text("settings-dangerous-warning")
      ),
      ...reworded(
        dangerous.items.filter(item => item.id !== WARNING),
        {
          enableSafeBrowsing: [text("settings-dangerous-sites")],
          blockDownloads: [text("settings-dangerous-downloads")],
          blockUncommonUnwanted: [text("settings-dangerous-uncommon")],
        }
      ),
    ],
  });
  registerAs("svalHistory", "history2", "history", {
    label: text("settings-history-label"),
    description: text("settings-history-description"),
    words: {
      remember: [text("settings-history-remember")],
      custom: [text("settings-history-custom")],
      dontremember: [
        text("settings-history-never"),
        text("settings-history-never-description"),
      ],
    },
  });
  registerAs("svalHistoryChoices", "historyAdvanced", "history", {
    label: text("settings-history-choices-label"),
    description: text("settings-history-choices-description"),
    // Private windows are a card of their own, and no history setting.
    omit: ["privateBrowsingAutoStart"],
  });
  registerAs("svalCertificates", "certificates", "certificate", {
    label: text("settings-certificates-label"),
    description: text("settings-certificates-description"),
    unlinked: ["svalCertificates", "certEnableThirdPartyToggle"],
    words: {
      certEnableThirdPartyToggle: [
        text("settings-certificates-third-party-label"),
        text("settings-certificates-third-party-description"),
      ],
    },
  });
  registerAs("svalProxy", "networkProxy", "proxy", {
    label: text("settings-proxy-label"),
    description: text("settings-proxy-description"),
    unlinked: ["svalProxy"],
  });
  registerAs("svalAppUpdates", "updates", "update", {
    words: { installationFieldset: [text("settings-updates-installing")] },
  });
  const community = [
    [
      "svalReddit",
      "reddit",
      text("settings-help-reddit"),
      "https://www.reddit.com/r/Sval/",
    ],
    [
      "svalBluesky",
      "bluesky",
      text("settings-help-bluesky"),
      "https://bsky.app/profile/sval-browser.bsky.social",
    ],
  ];
  for (const [id] of community) {
    Preferences.addSetting({ id });
  }
  registerAs("svalHelp", "support", "help", {
    label: text("settings-help-label"),
    words: {
      supportGetHelp: [text("settings-help-docs")],
      supportPrivacy: [text("settings-help-privacy")],
    },
    added: {
      supportLinksGroup: community.map(([id, logo, label, href]) => ({
        id,
        control: "moz-box-link",
        logoSrc: `chrome://browser/content/sval/community/${logo}.svg`,
        controlAttrs: { label, href },
      })),
    },
  });
  registerAs("svalImportExport", "importBrowserData", "import", {
    label: text("settings-import-export-label"),
    description: text("settings-import-export-description"),
  });
}

/**
 * Appearance's Theme: Firefox's light or dark choice, with a way to the
 * theme add-ons, which Extensions lists. Firefox's own way to them is a
 * section of its own that names Firefox and opens the add-ons page. On a
 * desktop with a theme of its own, Omarchy's, a switch for whether Sval's
 * windows take its colours (`SvalDesktopTheme`). A switch for whether this
 * device draws the Workspaces' transparency (`SvalTransparency`).
 */
function registerAppearance() {
  Preferences.addSetting({
    id: "svalManageThemes",
    onUserClick: () => window.SvalSettingsPage.open("extensions", "themes"),
  });
  addPrefs([
    { id: lazy.DESKTOP_THEME_PREF, type: "bool" },
    { id: lazy.TRANSPARENCY_PREF, type: "bool" },
  ]);
  Preferences.addSetting({
    id: "svalTransparency",
    pref: lazy.TRANSPARENCY_PREF,
  });
  Preferences.addSetting({
    id: "svalDesktopTheme",
    pref: lazy.DESKTOP_THEME_PREF,
    visible: () => lazy.SvalDesktopTheme.available,
  });
  const group = SettingGroupManager.get("appearance");
  SettingGroupManager.registerGroup("svalAppearance", {
    ...group,
    l10nId: undefined,
    icon: "theme-auto",
    controlAttrs: {
      ...group.controlAttrs,
      label: text("settings-theme-label"),
      description: text("settings-theme-description"),
    },
    items: [
      ...reworded(group.items, {
        auto: [text("settings-theme-follow-system")],
      }),
      {
        id: "svalDesktopTheme",
        controlAttrs: {
          id: "sval-desktop-theme",
          label: text("settings-theme-omarchy-label"),
          description: text("settings-theme-omarchy-description"),
        },
      },
      {
        id: "svalTransparency",
        controlAttrs: {
          id: "sval-transparency",
          label: text("settings-theme-transparency-label"),
          description: text("settings-theme-transparency-description"),
        },
      },
      {
        id: "svalManageThemes",
        control: "moz-box-button",
        controlAttrs: {
          id: "sval-manage-themes",
          label: text("settings-theme-manage"),
        },
      },
    ],
  });
}

/**
 * Search and Launcher's Before you type: Firefox's two address bar switches
 * for what the Launcher lists while its field is empty. Its switches for
 * the sources of what it lists as you type are the Launcher card's own, one
 * to a section.
 */
function registerAddressBarSuggestions() {
  const group = SettingGroupManager.get("firefoxSuggest");
  const [fieldset] = group.items;
  const words = {
    topSitesSuggestion: [text("settings-search-before-frequent")],
    enableRecentSearches: [text("settings-search-before-recent")],
  };
  SettingGroupManager.registerGroup("svalAddressBarSuggestions", {
    subcategory: group.subcategory,
    icon: "history",
    controlAttrs: {
      label: text("settings-search-before-label"),
      description: text("settings-search-before-description"),
      searchkeywords: text("settings-search-before-keywords"),
    },
    items: reworded(
      fieldset.items.filter(item => Object.hasOwn(words, item.id)),
      words
    ),
  });
}

/**
 * Search and Launcher's engines. The default engine heads the list of
 * engines it is chosen from. The switch the default
 * engine's section holds for what the address bar shows on a results page
 * sits with the rest of what the address bar shows, in Appearance.
 */
function registerSearch() {
  const SEARCH_TERMS = "searchShowSearchTermCheckbox";
  const engine = SettingGroupManager.get("defaultEngine");
  const engines = SettingGroupManager.get("searchShortcuts");
  SettingGroupManager.registerGroup("svalSearchEngines", {
    headingLevel: 2,
    icon: "search",
    controlAttrs: {
      label: text("settings-search-engines-label"),
      description: text("settings-search-engines-description"),
      searchkeywords: text("settings-search-engines-keywords"),
    },
    items: [
      ...engine.items
        .filter(item => item.id !== SEARCH_TERMS)
        .map(item =>
          item.id === "defaultEngineNormal"
            ? {
                ...item,
                l10nId: undefined,
                controlAttrs: {
                  ...item.controlAttrs,
                  label: text("settings-search-engines-default"),
                },
              }
            : item
        ),
      ...engines.items,
    ],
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
 *
 * @returns {object[]} The list's rows.
 */
function websiteLanguageItems() {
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
        title: text("settings-website-language-add-title"),
        placeholder: text("settings-website-language-add-placeholder"),
        none: text("settings-website-language-add-none"),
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
  return SettingGroupManager.get("websiteLanguage").items.map(item => ({
    ...item,
    options: item.options?.map(option =>
      option.slot === "header"
        ? {
            ...option,
            l10nId: undefined,
            controlAttrs: {
              ...option.controlAttrs,
              label: text("settings-website-language-order"),
            },
            items: [
              {
                id: "svalAddWebsiteLanguage",
                control: "moz-button",
                slot: "actions",
                controlAttrs: { label: text("settings-website-language-add") },
              },
            ],
          }
        : option
    ),
  }));
}

/**
 * Spell check: Firefox's switch and its link to more dictionaries, with the
 * dictionaries installed between them, each with Remove, which uninstalls
 * it. The list follows installs and removals made anywhere.
 *
 * @returns {object[]} Spell check's rows.
 */
function spellCheckItems() {
  /** @type {object[]} The installed dictionaries, by name. */
  let dictionaries = [];
  // The dictionaries that come with Sval, which nothing removes, as the
  // languages their files are named for (`mozHunspell::LoadDictionaryList`).
  const builtIn = [];
  const dir = Services.dirsvc.get("GreD", Ci.nsIFile);
  dir.append("dictionaries");
  if (dir.exists()) {
    for (const file of dir.directoryEntries) {
      if (file.leafName.endsWith(".dic")) {
        const code = file.leafName.slice(0, -".dic".length);
        builtIn.push(
          Services.intl.getLocaleDisplayNames(undefined, [code])[0] ?? code
        );
      }
    }
  }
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
    visible: () => !!(builtIn.length + dictionaries.length),
    getControlConfig(config) {
      return {
        ...config,
        options: [
          {
            id: "svalDictionariesHeader",
            control: "moz-box-item",
            slot: "header",
            controlAttrs: { label: text("settings-spelling-installed") },
          },
          ...builtIn.map((language, i) => ({
            id: `svalBuiltInDictionary-${i}`,
            control: "moz-box-item",
            controlAttrs: {
              label: language,
              description: text("settings-spelling-built-in"),
            },
          })),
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
                  "aria-label": text("settings-spelling-remove", {
                    name: addon.name,
                  }),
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
  const [first, ...rest] = SettingGroupManager.get("spellCheck").items;
  return [
    first,
    { id: "svalDictionaries", control: "moz-box-group" },
    ...reworded(rest, {
      downloadDictionaries: [text("settings-spelling-more")],
    }),
  ];
}

/**
 * The rows of General's "Sval's language": a menu of the languages the
 * release has, each by its own name, and under it a row that says what the
 * menu can't: a pack downloading, a download that failed, or a list of
 * languages that didn't load.
 *
 * Choosing a language installs its pack and makes it Sval's
 * (`SvalLanguages.setLanguage`), which leaves Website language as it was.
 * Sval is in the language once that ends.
 *
 * @returns {object[]} The rows.
 */
function ownLanguageItems() {
  /**
   * `languages` is the release's, null until its list has loaded.
   * `downloading` is `{ code, share }` while a pack downloads, `share` the
   * part done. `failed` is the language whose pack could not be had.
   */
  const card = {
    languages: null,
    listFailed: false,
    downloading: null,
    failed: null,
  };
  const redraws = new Set();
  const redraw = () => redraws.forEach(emitChange => emitChange());
  const watch = emitChange => {
    redraws.add(emitChange);
    return () => redraws.delete(emitChange);
  };
  const chosen = () => Services.locale.requestedLocale;
  const nameOf = code =>
    card.languages?.find(language => language.code === code)?.name ??
    lazy.SvalLanguages.nameOf(code);

  const load = async () => {
    card.languages = null;
    card.listFailed = false;
    redraw();
    try {
      card.languages = await lazy.SvalLanguages.languages();
    } catch {
      card.listFailed = true;
    }
    redraw();
  };

  const choose = async code => {
    card.failed = null;
    // A language whose pack is in place changes at once, with no download
    // to show.
    if (!Services.locale.availableLocales.includes(code)) {
      card.downloading = { code, share: 0 };
    }
    redraw();
    try {
      await lazy.SvalLanguages.setLanguage(code, {
        onProgress(got, of) {
          card.downloading = { code, share: of > 0 ? got / of : 0 };
          redraw();
        },
      });
    } catch {
      card.failed = code;
    }
    card.downloading = null;
    redraw();
  };

  /** What the row under the menu says, or null for nothing. */
  const said = () => {
    if (card.downloading) {
      return {
        state: "downloading",
        label: text("settings-language-downloading", {
          language: nameOf(card.downloading.code),
          share: card.downloading.share,
        }),
      };
    }
    if (card.failed) {
      return {
        state: "download-failed",
        label: text("settings-language-download-failed", {
          language: nameOf(card.failed),
        }),
        action: text("settings-language-try-again"),
      };
    }
    if (card.listFailed) {
      return {
        state: "list-failed",
        label: nameOf(chosen()),
        description: text("settings-language-list-failed"),
        action: text("settings-language-try-again"),
      };
    }
    // With one language there is nothing to choose, so the row names it
    // where the menu would.
    if ((card.languages?.length ?? 0) < 2) {
      return { state: "only", label: nameOf(chosen()) };
    }
    return null;
  };

  Preferences.addSetting({
    id: "svalLanguage",
    setup(emitChange) {
      const unwatch = watch(emitChange);
      Services.obs.addObserver(emitChange, "intl:requested-locales-changed");
      load();
      return () => {
        unwatch();
        Services.obs.removeObserver(
          emitChange,
          "intl:requested-locales-changed"
        );
      };
    },
    visible: () => (card.languages?.length ?? 0) > 1,
    disabled: () => !!card.downloading,
    get: () => card.downloading?.code ?? chosen(),
    set(code) {
      choose(code);
    },
    getControlConfig: config => ({
      ...config,
      options: (card.languages ?? []).map(language => ({
        value: language.code,
        controlAttrs: { label: language.name },
      })),
    }),
  });
  Preferences.addSetting({
    id: "svalLanguageStatus",
    setup: watch,
    visible: () => !!said(),
    getControlConfig(config) {
      const { state, label, description, action } = said() ?? {};
      return {
        ...config,
        controlAttrs: {
          ...config.controlAttrs,
          label,
          description,
          "data-state": state,
        },
        options: action
          ? [
              {
                control: "moz-button",
                slot: "actions",
                controlAttrs: { label: action, action: state },
              },
            ]
          : [],
      };
    },
    onUserClick(event) {
      switch (event.target.closest?.("[action]")?.getAttribute("action")) {
        case "download-failed":
          choose(card.failed);
          break;
        case "list-failed":
          load();
          break;
      }
    },
  });
  return [
    {
      id: "svalLanguage",
      control: "sval-select",
      controlAttrs: { label: text("settings-language-preferred") },
    },
    { id: "svalLanguageStatus", control: "moz-box-item" },
  ];
}

/**
 * General's three language sections: Sval's own language, the languages
 * websites are asked for, and spelling. The last two are Firefox's
 * settings.
 */
function registerLanguage() {
  SettingGroupManager.registerGroup("svalBrowserLanguage", {
    headingLevel: 2,
    icon: "language",
    controlAttrs: {
      label: text("settings-language-label"),
      description: text("settings-language-description"),
      searchkeywords: text("settings-language-keywords"),
    },
    items: ownLanguageItems(),
  });
  SettingGroupManager.registerGroup("svalWebsiteLanguage", {
    headingLevel: 2,
    icon: "sites",
    controlAttrs: {
      label: text("settings-website-language-label"),
      description: text("settings-website-language-description"),
      searchkeywords: text("settings-website-language-keywords"),
    },
    items: websiteLanguageItems(),
  });
  SettingGroupManager.registerGroup("svalSpelling", {
    headingLevel: 2,
    icon: "spellcheck",
    controlAttrs: {
      label: text("settings-spelling-label"),
      searchkeywords: text("settings-spelling-keywords"),
    },
    items: spellCheckItems(),
  });
}

/** Registers Sval's sections drawn from configs that build on Firefox's. */
export function registerSections() {
  registerDefaultBrowser();
  registerHome();
  registerConfirmations();
  registerLanguage();
  registerMedia();
  registerAppearance();
  registerAccessibility();
  registerAddressBarSuggestions();
  registerSearch();
  registerFirefoxSections();
}
