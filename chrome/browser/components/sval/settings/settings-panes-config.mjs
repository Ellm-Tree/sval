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
 * @property {string} title Its title, in the nav and over its sections.
 * @property {string} [icon] Its icon's name in `SvalIcons`.
 * @property {Array<string|{heading: string}|{advanced: string[]}>} sections
 *   What it shows, top to bottom: a section by its id, a heading over the
 *   sections after it, or the category's Advanced, holding the sections it
 *   names (spec §10.8, "Advanced settings are one pattern").
 * @property {string[]} [names] The other names its address has had.
 * @property {string} [parent] The category a page of a category's opens
 *   from, and goes back to.
 */

/** @type {Array<PaneConfig|{separator: true}>} */
export const PANES = [
  {
    id: "general",
    title: "General",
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
    title: "Appearance",
    icon: "eye",
    names: ["accessibility"],
    sections: [
      "svalAppearance",
      "svalPanel",
      "svalSwitcherCard",
      "svalAddressBar",
      "svalAddressDisplay",
      "svalAddressPins",
      { heading: "Accessibility" },
      "svalZoom",
      "svalFonts",
      "svalColors",
      "svalScrolling",
      "svalKeyboardNav",
    ],
  },
  {
    id: "tabs",
    title: "Tabs",
    icon: "workspaces",
    names: ["workspaces", "svalWorkspaces", "tabsBrowsing"],
    sections: ["svalTabArchive", "svalFeeds", "svalTabSwitching"],
  },
  {
    id: "links",
    title: "Links",
    icon: "links",
    names: ["svalLinks"],
    sections: ["svalLinksApps", "svalLinksInPages", "svalLinkRules"],
  },
  {
    id: "search",
    title: "Search and Launcher",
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
    title: "Downloads",
    icon: "downloads",
    sections: ["svalDownloadFolder", "svalFileTypes"],
  },
  {
    id: "privacy",
    title: "Privacy and protection",
    icon: "privacy",
    names: ["svalAds"],
    sections: [
      { heading: "Blocking and tracking" },
      "svalBlocking",
      "svalTracking",
      "svalFingerprinting",
      { heading: "Connections" },
      "svalHttpsOnly",
      "svalSecureDns",
      { heading: "Warnings" },
      "svalDangerous",
      "svalBreaches",
      { advanced: ["svalBookmarklets", "svalCertificates", "svalProxy"] },
    ],
  },
  {
    id: "browsingData",
    title: "History and data",
    icon: "history",
    sections: ["svalHistory", "svalCookies", "svalPrivateWindows"],
  },
  {
    id: "passwords",
    title: "Passwords",
    icon: "password",
    names: ["passwordsAutofill"],
    sections: ["svalPasswords"],
  },
  {
    id: "sites",
    title: "Sites",
    icon: "sites",
    names: ["svalSites", "permissionsData"],
    sections: ["svalSitePage", "svalSiteDefaults", "svalSites"],
  },
  {
    id: "extensions",
    title: "Extensions",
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
    title: "Agents",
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
    title: "Sync and devices",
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
    title: "Keyboard shortcuts",
    icon: "keyboard",
    names: ["svalKeyboard"],
    sections: ["svalKeyboard"],
  },
  { separator: true },
  {
    id: "about",
    title: "About Sval",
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
    title: "History",
    sections: ["svalHistoryChoices"],
  },
];
