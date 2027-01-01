/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings' categories and what each shows, top to bottom (spec §10.8).
 * A section is named by its id: the id its config is registered under with
 * `SettingGroupManager`, Firefox's or Sval's, which `sval-settings-section`
 * draws, or the `data-sval-pane` of one of Sval's sections in
 * `settings-panes.html`.
 *
 * `names` are the other names a category's address has had, which other
 * code, saved tabs and bookmarks still open: `#paneSync` is General,
 * `#svalSites-site?host=…` a site's page in Sites. Names Firefox's page had
 * go through Firefox's `LegacyPaneMappings` first.
 */

/**
 * @typedef {object} PaneConfig
 * @property {string} id What the address names it by.
 * @property {string} title Its title, in the nav and over its sections, as
 *   its message in `settings.ftl`.
 * @property {string} [icon] Its icon's name in `SvalIcons`.
 * @property {Array<string|{heading: string}|{advanced: string[]}>} sections
 *   What it shows, top to bottom: a section by its id, a heading over the
 *   sections after it, as its message in `settings.ftl`, or the category's
 *   Advanced, holding the sections it
 *   names (spec §10.8, "Advanced settings are one pattern").
 * @property {string[]} [names] The other names its address has had.
 * @property {string} [parent] The category a page of a category's opens
 *   from, and goes back to.
 */

/** @type {Array<PaneConfig|{separator: true}>} */
export const PANES = [
  {
    id: "general",
    title: "settings-pane-general",
    icon: "settings",
    names: ["paneGeneral", "sync", "languages", "home"],
    sections: [
      "svalDefaultBrowser",
      "svalHome",
      "svalConfirmations",
      "svalBrowserLanguage",
      "svalWebsiteLanguage",
      "translations",
      "svalSpelling",
      "svalMedia",
      "svalPerformance",
    ],
  },
  {
    id: "appearance",
    title: "settings-pane-appearance",
    icon: "eye",
    names: ["accessibility"],
    sections: [
      "svalAppearance",
      "svalPanel",
      "svalSwitcherCard",
      "svalAddressBar",
      "svalAddressDisplay",
      "svalAddressPins",
      { heading: "settings-heading-accessibility" },
      "svalTextSize",
      "svalZoom",
      "svalFonts",
      "svalColors",
      "svalScrolling",
      "svalKeyboardNav",
    ],
  },
  {
    id: "tabs",
    title: "settings-pane-tabs",
    icon: "workspaces",
    names: ["workspaces", "svalWorkspaces", "tabsBrowsing"],
    sections: ["svalTabArchive", "svalFeeds", "svalTabSwitching"],
  },
  {
    id: "links",
    title: "settings-pane-links",
    icon: "links",
    names: ["svalLinks"],
    sections: ["svalLinksApps", "svalLinksInPages", "svalLinkRules"],
  },
  {
    id: "search",
    title: "settings-pane-search",
    icon: "search",
    sections: [
      "svalSearchEngines",
      "svalKagi",
      "svalLauncher",
      "svalAddressBarSuggestions",
    ],
  },
  {
    id: "downloads",
    title: "settings-pane-downloads",
    icon: "downloads",
    sections: ["svalDownloadFolder", "svalFileTypes"],
  },
  {
    id: "privacy",
    title: "settings-pane-privacy",
    icon: "privacy",
    names: ["svalAds"],
    sections: [
      { heading: "settings-heading-blocking" },
      "svalBlocking",
      "svalTracking",
      "svalFingerprinting",
      { heading: "settings-heading-connections" },
      "svalHttpsOnly",
      "svalSecureDns",
      { heading: "settings-heading-warnings" },
      "svalDangerous",
      "svalBreaches",
      { advanced: ["svalBookmarklets", "svalCertificates", "svalProxy"] },
    ],
  },
  {
    id: "browsingData",
    title: "settings-pane-browsing-data",
    icon: "history",
    sections: ["svalHistory", "svalCookies", "svalPrivateWindows"],
  },
  {
    id: "passwords",
    title: "settings-pane-passwords",
    icon: "password",
    names: ["passwordsAutofill"],
    sections: ["svalPasswords"],
  },
  {
    id: "sites",
    title: "settings-pane-sites",
    icon: "sites",
    names: ["svalSites", "permissionsData"],
    sections: ["svalSitePage", "svalSiteDefaults", "svalSites"],
  },
  {
    id: "extensions",
    title: "settings-pane-extensions",
    icon: "extensions-settings",
    names: ["svalExtensions"],
    sections: [
      "svalExtensionPage",
      "svalExtensions",
      "svalExtensionsOtherDevices",
      "svalThemes",
      "svalExtensionUpdates",
      "svalExtensionInstall",
    ],
  },
  {
    id: "agents",
    title: "settings-pane-agents",
    icon: "agents",
    names: ["svalAgents"],
    sections: [
      "svalAgentPage",
      "svalAgentAccess",
      "svalAgentClients",
      "svalAgentsPaired",
      "svalAgentLimits",
      { advanced: ["svalWebDriver"] },
    ],
  },
  {
    id: "devices",
    title: "settings-pane-devices",
    icon: "sync",
    names: ["svalSync", "svalDevices"],
    sections: [
      "svalSync",
      "svalCrosslink",
      "svalYourDevices",
      { advanced: ["svalSyncKey"] },
    ],
  },
  {
    id: "keyboard",
    title: "settings-pane-keyboard",
    icon: "keyboard",
    names: ["svalKeyboard"],
    sections: ["svalKeyboard"],
  },
  { separator: true },
  {
    id: "about",
    title: "settings-pane-about",
    icon: "sval",
    sections: [
      "svalAppUpdates",
      "svalUpdates",
      "svalHelp",
      "svalImportExport",
      {
        advanced: ["svalLogLevel", "svalAboutConfig", "svalTroubleshooting"],
      },
    ],
  },
];

/**
 * Pages a category's setting opens in place of the category, with a way
 * back to it. They have no place in the nav.
 *
 * @type {PaneConfig[]}
 */
export const SUBPANES = [
  {
    id: "history",
    parent: "browsingData",
    title: "settings-pane-history",
    sections: ["svalHistoryChoices"],
  },
];
