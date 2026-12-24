/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's own sections of Settings that are drawn from a config, and the
 * settings Firefox's config modules read from the page that hosts them.
 */

import { Preferences } from "chrome://global/content/preferences/Preferences.mjs";
import { SettingGroupManager } from "chrome://browser/content/preferences/config/SettingGroupManager.mjs";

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
            ? "Sval is your default browser."
            : "Sval isn't your default browser.",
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
    controlAttrs: { searchkeywords: "default browser check" },
    items: [
      { id: "svalIsDefault", control: "moz-box-item" },
      {
        id: "svalAlwaysCheckDefault",
        controlAttrs: {
          label: "Check when Sval starts",
          description:
            "If another browser has become the default, Sval asks whether to switch back.",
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
  const text = String(typed).trim();
  if (!text) {
    return "";
  }
  try {
    const uri = Services.io.newURI(
      /^[a-z][a-z0-9+.-]*:\/\//i.test(text) ? text : `https://${text}`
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
          { value: "custom", controlAttrs: { label: "A page you choose" } },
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
      label: "New tabs",
      description: "A Workspace with no tabs starts with a new tab too.",
      searchkeywords: "home page homepage new tab new window blank address",
    },
    items: [
      {
        ...reworded(
          [{ ...itemOf("homepage", "homepageNewTabs"), id: "svalNewTabs" }],
          {
            svalNewTabs: ["New tabs open with"],
            home: ["Sval Home"],
            blank: ["A blank page"],
          }
        )[0],
        items: [
          {
            id: "svalNewTabAddress",
            control: "sval-field",
            controlAttrs: {
              id: "sval-new-tab-address",
              label: "The page's address",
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
          label: "Show pins on Sval Home",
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
      label: "Confirmations",
      searchkeywords: "quit warn confirm ask tabs",
    },
    items: [
      {
        id: "warnOnQuitKey",
        controlAttrs: { label: `Ask before quitting with ${quitKey}` },
      },
      {
        id: "warnOpenMany",
        controlAttrs: { label: "Ask before opening many tabs at once" },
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
          "Show the Picture-in-Picture button on videos",
          "Picture-in-Picture plays a video in a small window that stays on top of your other windows.",
        ],
        pictureInPictureEnableWhenSwitchingTabs: [
          "Move a playing video to Picture-in-Picture when you switch tabs",
        ],
        playDRMContent: [
          "Play copy-protected video (DRM)",
          "Streaming services such as Netflix need DRM to play video. Sval downloads Google's Widevine software when you turn DRM on.",
        ],
        mediaControlToggleEnabled: [
          "Control what's playing with media keys",
          "The play, pause, and skip keys on your keyboard or headset work in Sval, even while you're in another app.",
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
    label: "Zoom",
    description: "Websites open at this size.",
    // Zooming the text alone breaks the layout of pages built for zooming
    // the whole page.
    omit: ["zoomText", "zoomWarning"],
    words: { defaultZoom: ["Default zoom"] },
  });
  registerAs("svalFonts", "fonts", "fonts", {
    label: "Fonts",
    description:
      "Websites use this font and size when they don't choose their own.",
    words: {
      defaultFont: ["Font"],
      defaultFontSize: ["Size"],
      advancedFonts: ["More font settings"],
    },
  });
  const contrast = SettingGroupManager.get("contrast");
  SettingGroupManager.registerGroup("svalColors", {
    ...contrast,
    l10nId: undefined,
    icon: "contrast",
    controlAttrs: {
      ...contrast.controlAttrs,
      label: "Colors and links",
      description:
        "For steadier contrast, Sval can show every website in colors you choose.",
    },
    items: [
      ...reworded(contrast.items, {
        contrastControlSettings: ["Replace websites' colors with yours"],
        contrastSettingsAuto: ["Only when your system asks for more contrast"],
        contrastSettingsOff: ["Never"],
        contrastSettingsOn: ["Always"],
        colors: ["Choose colors…"],
      }),
      itemOf("motionAndLink", "alwaysUnderlineLinks"),
    ],
  });
  SettingGroupManager.registerGroup("svalScrolling", {
    headingLevel: 2,
    icon: "scroll-wheel",
    controlAttrs: {
      label: "Scrolling",
      searchkeywords: "smooth scrolling autoscroll",
    },
    items: [
      itemOf("motionAndLink", "useSmoothScrolling"),
      worded(
        itemOf("keyboardAndScrolling", "useAutoScroll"),
        "Use autoscrolling",
        "Click the middle mouse button on a page, then move the pointer to scroll."
      ),
    ],
  });
  SettingGroupManager.registerGroup("svalKeyboardNav", {
    headingLevel: 2,
    icon: "keyboard",
    controlAttrs: {
      label: "Keyboard on web pages",
      searchkeywords: "tab key focus cursor keys caret find as you type",
    },
    items: [
      itemOf("keyboardAndScrolling", "useFullKeyboardNavigation"),
      worded(
        itemOf("pageNavigation", "useCursorNavigation"),
        "Move through pages with a text cursor",
        "The arrow keys move a cursor through a page's text, as they do in a document."
      ),
      worded(
        itemOf("pageNavigation", "searchStartTyping"),
        "Find text on a page as soon as you start typing"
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
    label: "Saving downloads",
    description: "Sval saves downloads in this folder.",
    words: { alwaysAsk: ["Ask where to save each file"] },
  });
  registerAs("svalFileTypes", "applications", "files", {
    label: "Files and apps",
    description:
      "Choose what Sval does with each kind of file, and with links that open another app, such as email links.",
    words: {
      handleNewFileTypes: ["For every other kind of file"],
      // The choice's two options, by their values.
      false: ["Save the file"],
      true: ["Ask whether to open or save the file"],
    },
  });
  registerAs("svalHttpsOnly", "httpsOnly", "protection-on", {
    label: "Secure connections",
    description:
      "A secure connection keeps others on your network from reading or changing a page. Asking before a site loads without one is called HTTPS-Only Mode.",
    words: {
      httpsOnlyRadioGroup: [
        "Ask before loading a site that has no secure connection",
      ],
      httpsOnlyRadioEnabled: ["In every window"],
      httpsOnlyRadioEnabledPBM: ["Only in private windows"],
      httpsOnlyRadioDisabled: [
        "Never",
        "Sval still uses a secure connection for some sites.",
      ],
      httpsOnlyExceptionButton: [
        "Sites allowed to load without a secure connection",
      ],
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
      label: "Dangerous sites and downloads",
      description:
        "Sval checks sites and downloads against lists of known scams and harmful software.",
    },
    items: [
      worded(
        {
          ...itemOf("browsingProtection", WARNING),
          controlAttrs: warningAttrs,
        },
        "With any of these off, you have less protection from scams, harmful sites, and dangerous downloads."
      ),
      ...reworded(
        dangerous.items.filter(item => item.id !== WARNING),
        {
          enableSafeBrowsing: ["Block dangerous and deceptive sites"],
          blockDownloads: ["Block dangerous downloads"],
          blockUncommonUnwanted: ["Warn about unwanted and uncommon software"],
        }
      ),
    ],
  });
  registerAs("svalHistory", "history2", "history", {
    label: "History",
    description: "Choose what Sval remembers after you close it.",
    words: {
      remember: ["Remember history"],
      custom: ["Remember only what you choose"],
      dontremember: [
        "Never remember history",
        "Sval stops saving the pages you visit, your downloads, and what you type in search boxes and forms. History already saved stays until you clear it.",
      ],
    },
  });
  registerAs("svalHistoryChoices", "historyAdvanced", "history", {
    label: "What Sval remembers",
    description:
      "Choose whether Sval saves your browsing, download, search, and form history.",
    // Private windows are a card of their own, and no history setting.
    omit: ["privateBrowsingAutoStart"],
  });
  registerAs("svalCertificates", "certificates", "certificate", {
    label: "Certificates",
    description:
      "A certificate proves that a secure connection reaches the real website.",
    unlinked: ["svalCertificates", "certEnableThirdPartyToggle"],
    words: {
      certEnableThirdPartyToggle: [
        "Trust the root certificates installed on this computer",
        "Security software and work computers install certificates of their own to check secure connections.",
      ],
    },
  });
  registerAs("svalProxy", "networkProxy", "proxy", {
    label: "Proxy",
    description:
      "A proxy stands between Sval and the internet, such as one your workplace runs.",
    unlinked: ["svalProxy"],
  });
  registerAs("svalAppUpdates", "updates", "update", {
    words: { installationFieldset: ["Installing updates"] },
  });
  const community = [
    [
      "svalReddit",
      "reddit",
      "r/Sval on Reddit",
      "https://www.reddit.com/r/Sval/",
    ],
    [
      "svalBluesky",
      "bluesky",
      "Sval on Bluesky",
      "https://bsky.app/profile/sval-browser.bsky.social",
    ],
  ];
  for (const [id] of community) {
    Preferences.addSetting({ id });
  }
  registerAs("svalHelp", "support", "help", {
    label: "Help",
    words: {
      supportGetHelp: ["Sval's documentation"],
      supportPrivacy: ["Privacy policy"],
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
    label: "Import and export",
    description:
      "Bring your tabs, Favorites, and history from another browser, or take them to another browser.",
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
      label: "Theme",
      description:
        "Choose light or dark for Sval and for websites that have a dark version.",
    },
    items: [
      ...reworded(group.items, { auto: ["Follow system"] }),
      {
        id: "svalDesktopTheme",
        controlAttrs: {
          id: "sval-desktop-theme",
          label: "Use Omarchy's theme colors",
          description:
            "Sval's windows start from your Omarchy theme's background and fade into each Workspace's color.",
        },
      },
      {
        id: "svalTransparency",
        controlAttrs: {
          id: "sval-transparency",
          label: "Show Workspace transparency",
          description:
            "Turn this setting off to make Sval's windows, menus, and dialogs solid on this device, so Sval uses less of your computer's graphics chip.",
        },
      },
      {
        id: "svalManageThemes",
        control: "moz-box-button",
        controlAttrs: { id: "sval-manage-themes", label: "Manage themes" },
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
    topSitesSuggestion: ["Frequent sites"],
    enableRecentSearches: ["Recent searches"],
  };
  SettingGroupManager.registerGroup("svalAddressBarSuggestions", {
    subcategory: group.subcategory,
    icon: "history",
    controlAttrs: {
      label: "Before you type",
      description:
        "Choose what the Launcher lists with your recent tabs before you type.",
      searchkeywords: "address bar launcher empty frequent sites recent",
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
      label: "Search engines",
      description:
        "To search with another engine, type the engine's keyword in the Launcher, then your search.",
      searchkeywords: "default search engine shortcuts keywords",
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
                  label: "Default search engine",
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
  return SettingGroupManager.get("websiteLanguage").items.map(item => ({
    ...item,
    options: item.options?.map(option =>
      option.slot === "header"
        ? {
            ...option,
            l10nId: undefined,
            controlAttrs: {
              ...option.controlAttrs,
              label: "Languages, in order",
            },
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
            controlAttrs: { label: "Installed dictionaries" },
          },
          ...builtIn.map((language, i) => ({
            id: `svalBuiltInDictionary-${i}`,
            control: "moz-box-item",
            controlAttrs: { label: language, description: "Comes with Sval" },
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
  const [first, ...rest] = SettingGroupManager.get("spellCheck").items;
  return [
    first,
    { id: "svalDictionaries", control: "moz-box-group" },
    ...reworded(rest, { downloadDictionaries: ["Get more dictionaries"] }),
  ];
}

/**
 * General's three language sections, each Firefox's settings: Sval's own
 * language, the languages websites are asked for, and spelling.
 */
function registerLanguage() {
  registerAs("svalBrowserLanguage", "browserLanguage", "language", {
    label: "Sval's language",
    description: "The language of Sval's menus, messages, and notifications.",
    words: { browserLanguagePreferred: ["Language"] },
  });
  SettingGroupManager.registerGroup("svalWebsiteLanguage", {
    headingLevel: 2,
    icon: "sites",
    controlAttrs: {
      label: "Website language",
      description:
        "Websites that come in several languages use the first language on this list. To let websites fall back to the others, turn on Tell sites all your languages in Privacy and protection › Fingerprinting.",
      searchkeywords: "language locale websites pages",
    },
    items: websiteLanguageItems(),
  });
  SettingGroupManager.registerGroup("svalSpelling", {
    headingLevel: 2,
    icon: "spellcheck",
    controlAttrs: {
      label: "Spelling",
      searchkeywords: "spell check dictionary dictionaries",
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
