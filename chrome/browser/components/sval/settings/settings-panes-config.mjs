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

/**
 * What the pages new windows open are called, on the Home page section's
 * button that opens the list of them, on the list's page and on its card.
 */
export const NEW_WINDOW_PAGES = "Pages for new windows";

/** @type {Array<PaneConfig|{separator: true}>} */
export const PANES = [
  {
    id: "general",
    title: "General",
    icon: "settings",
    names: ["paneGeneral", "sync", "downloads", "languages"],
    sections: [
      "svalDefaultBrowser",
      "svalWarnings",
      "svalBatterySaver",
      "browserLanguage",
      "svalWebsiteLanguage",
      "translations",
      "svalSpellCheck",
      "downloads",
      "applications",
      "pageNavigation",
      "media",
      "performance",
    ],
  },
  {
    id: "workspaces",
    title: "Workspaces & Tabs",
    icon: "workspaces",
    names: ["home", "svalWorkspaces"],
    sections: [
      "svalHomepage",
      "svalTabArchive",
      "svalPins",
      "importBrowserData",
    ],
  },
  {
    id: "links",
    title: "Links",
    icon: "links",
    names: ["svalLinks"],
    sections: ["svalLinksApps", "svalLinksInPages", "svalLinkRules"],
  },
  {
    id: "devices",
    title: "Sync and devices",
    icon: "sync",
    names: ["svalSync", "svalDevices"],
    sections: ["svalSync", "svalYourDevices", { advanced: ["svalSyncKey"] }],
  },
  {
    id: "appearance",
    title: "Appearance",
    icon: "eye",
    names: ["accessibility"],
    sections: [
      "svalPanelSide",
      "svalAppearance",
      "svalAddressBar",
      "svalAddressPins",
      { heading: "Accessibility" },
      "zoom",
      "fonts",
      "contrast",
      "keyboardAndScrolling",
      "motionAndLink",
    ],
  },
  {
    id: "search",
    title: "Search and Launcher",
    icon: "search",
    sections: [
      "svalDefaultEngine",
      "svalKagi",
      "searchShortcuts",
      "searchSuggestions",
      "svalLauncher",
      "svalAddressBarSuggestions",
    ],
  },
  {
    id: "privacy",
    title: "Privacy and protection",
    icon: "privacy",
    names: ["svalAds", "passwordsAutofill"],
    sections: [
      "svalBlocking",
      "svalCookies",
      "svalFingerprinting",
      "svalSignals",
      "httpsOnly",
      "svalSecureDns",
      "svalBreaches",
      "browsingProtection",
      "svalPasswords",
      "history2",
      "svalPrivateWindows",
      {
        advanced: [
          "svalMoreTracking",
          "svalBookmarklets",
          "certificates",
          "networkProxy",
        ],
      },
    ],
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
      "svalExtensionUpdates",
      "svalExtensions",
      "svalExtensionsOtherDevices",
      "svalThemes",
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
      "svalAgentsTailnet",
      { advanced: ["svalWebDriver"] },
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
      "updates",
      "svalUpdates",
      "support",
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
    id: "customHomepage",
    parent: "workspaces",
    title: NEW_WINDOW_PAGES,
    sections: ["svalCustomHomepage"],
  },
  {
    id: "history",
    parent: "privacy",
    title: "History",
    sections: ["historyAdvanced"],
  },
];
