/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's Settings page (spec §10.8): the nav, the search field and every
 * category, drawn from `settings-panes-config.mjs`. Each category is its
 * title and its sections; each section drawn from a config registered with
 * `SettingGroupManager` is a `sval-settings-section`, so the page has one
 * way to draw a heading, a row and a control.
 *
 * The data under the page is Firefox's: prefs, read and written through
 * `Preferences` and its `Setting`s (`toolkit/content/preferences`), and the
 * configs of the Firefox settings Sval keeps, from Firefox's own modules
 * (`browser/components/preferences/config`). Those modules read globals of
 * the page that hosts them, named in each one's `global` comment and used
 * bare; `defineHostGlobals` gives them this page's.
 *
 * The address is the page's route: `#<category>` or `#<category>-<part>`,
 * where a category goes by its id or any of the `names` its config lists,
 * and Firefox's `LegacyPaneMappings` resolves the names Firefox's page had.
 * `gotoPref` is the route's entry for code outside the page: Firefox's
 * `openPreferences` calls it on a settings tab already open.
 */

import { Preferences } from "chrome://global/content/preferences/Preferences.mjs";
import { SettingGroupManager } from "chrome://browser/content/preferences/config/SettingGroupManager.mjs";
import {
  LEGACY_PANE_MAPPINGS,
  resolveLegacyCategory,
} from "chrome://browser/content/preferences/config/LegacyPaneMappings.mjs";
import {
  PANES,
  SUBPANES,
} from "chrome://browser/content/sval/settings/settings-panes-config.mjs";
import {
  registerHostSettings,
  registerSections,
} from "chrome://browser/content/sval/settings/settings-sections.mjs";
import {
  textOf,
  textSettled,
} from "chrome://browser/content/sval/settings/settings-text.mjs";

// Each registers its elements in this page as it is evaluated.
for (const url of [
  "chrome://browser/content/sval/elements/sval-elements.mjs",
  "chrome://browser/content/sval/settings/sval-settings-section.mjs",
  "chrome://browser/content/sval/settings/sval-advanced.mjs",
]) {
  ChromeUtils.importESModule(url, { global: "current" });
}

const { htmlElement } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDom.sys.mjs"
);
const { textFrom, onLanguageChange } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/settings.ftl");
const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalScope: "moz-src:///browser/components/sval/SvalScope.sys.mjs",
  SvalSettingsReload:
    "moz-src:///browser/components/sval/SvalSettingsReload.sys.mjs",
  iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
});

/** The Firefox modules whose sections Sval keeps, in the order they build on. */
const FIREFOX_CONFIGS = [
  "chrome://browser/content/preferences/config/languages.mjs",
  "chrome://browser/content/preferences/config/accessibility.mjs",
  "chrome://browser/content/preferences/config/about-firefox.mjs",
  "chrome://browser/content/preferences/config/appearance.mjs",
  "chrome://browser/content/preferences/config/tabs-browsing.mjs",
  "chrome://browser/content/preferences/config/downloads.mjs",
  "chrome://browser/content/preferences/config/account-sync.mjs",
  "chrome://browser/content/preferences/config/home-startup.mjs",
  "chrome://browser/content/preferences/config/search.mjs",
  "chrome://browser/content/preferences/config/privacy.mjs",
  "chrome://browser/content/preferences/config/permissions-data.mjs",
];

/** Firefox's elements that sections of Firefox's draw as themselves. */
const FIREFOX_ELEMENTS = [
  "chrome://browser/content/preferences/widgets/browser-language-restart-message.mjs",
  "chrome://browser/content/preferences/widgets/placeholder-message.mjs",
  "chrome://browser/content/preferences/widgets/update-information.mjs",
  "chrome://browser/content/preferences/widgets/update-state.mjs",
  "chrome://browser/content/preferences/widgets/dialog-button.mjs",
  "chrome://global/content/elements/moz-input-folder.mjs",
];

/**
 * Firefox's modules start some of their work when their category shows,
 * from the page's `paneshown` event: Files and applications reads the
 * handlers it lists, and Privacy reads how much data sites keep. The page
 * names the category of Firefox's each of these sections came from as it
 * shows the category of Sval's that holds the section.
 */
const FIREFOX_PANE_OF = new Map([
  ["svalFileTypes", "paneDownloads"],
  ["svalHistory", "panePrivacy"],
  ["svalHistoryChoices", "panePrivacy"],
]);

/** Sval's sections that are drawn from `settings-panes.html`. */
const MARKUP_URL = "chrome://browser/content/sval/settings-panes.html";

/** The Fluent files `settings-panes.html` names its messages from. */
const MARKUP_TEXT = [
  "branding/brand.ftl",
  "sval/settings.ftl",
  "sval/settings-sites.ftl",
  "sval/settings-sync.ftl",
  "sval/extensions.ftl",
  "sval/agents.ftl",
  "sval/launcher.ftl",
];

/**
 * Sval's scripts for its sections, in the order they build on, each with
 * the global it gives the page. Each such global has the one shape every
 * section's script has: `register()`, which declares its sections and
 * settings, called before the page draws, and `init(scope)`, which wires its
 * own parts once the page has drawn, with `scope` ending as the page goes.
 */
const PANE_SCRIPTS = [
  ["settings-helpers.js"],
  ["settings-ui.js"],
  ["settings-pairing.js", "SvalPairingSettings"],
  ["settings-storage.js", "SvalStorageSettings"],
  ["settings-devices.js", "SvalDevicesSettings"],
  ["settings-blocking.js", "SvalBlockingSettings"],
  ["settings-sites.js", "SvalSitesSettings"],
  ["settings-tracking.js", "SvalPrivacySettings"],
  ["settings-fingerprinting.js", "SvalFingerprintingSettings"],
  ["settings-agents.js", "SvalAgentsSettings"],
  ["settings-agent-policy.js"],
  ["settings-agents-tailnet.js"],
  ["settings-passwords.js", "SvalPasswordsSettings"],
  ["settings-kagi.js", "SvalKagiSettings"],
  ["settings-appearance.js", "SvalAppearanceSettings"],
  ["settings-advanced.js", "SvalAboutSettings"],
  ["settings-site-page.js", "SvalSitePageSettings"],
  ["settings-secure-dns.js", "SvalSecureDnsSettings"],
  ["settings-cookies.js", "SvalCookiesSettings"],
  ["settings-site-defaults.js", "SvalSiteDefaultsSettings"],
  ["settings-archive.js", "SvalArchiveSettings"],
  ["settings-feeds.js", "SvalFeedsSettings"],
  ["settings-battery-saver.js", "SvalBatterySaverSettings"],
  ["settings-keyboard.js", "SvalKeyboardSettings"],
  ["settings-extensions.js", "SvalExtensionsSettings"],
  ["settings-links.js", "SvalLinksSettings"],
];

/** Every category and page by its id. */
const ALL = new Map(
  [...PANES, ...SUBPANES].filter(pane => pane.id).map(pane => [pane.id, pane])
);

/** Every name a category's address has had, in lower case, to its id. */
const NAMES = new Map();
for (const pane of ALL.values()) {
  for (const alias of [pane.id, ...(pane.names ?? [])]) {
    NAMES.set(alias.toLowerCase(), pane.id);
  }
}

/**
 * The category a name in an address names, or null.
 *
 * @param {string} alias As an address has it: `sites`, `paneSearch`,
 *   `svalSites`.
 * @returns {?string}
 */
function paneIdOf(alias) {
  const friendly = /^pane[A-Z]/.test(alias)
    ? alias[4].toLowerCase() + alias.slice(5)
    : alias;
  return NAMES.get(friendly.toLowerCase()) ?? null;
}

/**
 * Parts of a category in Firefox's page whose topic is a category of its
 * own in Sval's, by the address that named them.
 */
const MOVED_PARTS = new Map([["privacy-logins", "passwords"]]);

/**
 * The category and the part of it an address's hash names. A category
 * Settings doesn't know goes to General.
 *
 * @param {string} hash Without the `#`.
 * @returns {{pane: string, part: ?string}}
 */
function parseRoute(hash) {
  const dash = hash.indexOf("-");
  const category = dash == -1 ? hash : hash.slice(0, dash);
  const part = dash == -1 ? null : hash.slice(dash + 1) || null;
  // A site's page was a part of Sval's Protections, whose other addresses
  // lead to Privacy and protection.
  if (/^(pane)?svalProtections$/i.test(category) && part?.startsWith("site?")) {
    return { pane: "sites", part };
  }
  // An address Firefox's page or Sval's earlier one had may name a part of
  // a category whose topic moved, or a category Settings doesn't have.
  const friendly = /^pane[A-Z]/.test(category)
    ? category[4].toLowerCase() + category.slice(5)
    : category;
  const moved = MOVED_PARTS.get(`${friendly}-${part}`);
  if (moved) {
    return { pane: moved, part: null };
  }
  const movedPart = part && LEGACY_PANE_MAPPINGS.has(`${friendly}-${part}`);
  const direct = paneIdOf(category);
  if (direct && !movedPart) {
    return { pane: direct, part };
  }
  const resolved = resolveLegacyCategory(category, part);
  return {
    pane: paneIdOf(resolved.category) ?? direct ?? "general",
    part: resolved.subcategory,
  };
}

/**
 * Asks whether to restart Sval for a change that takes effect at the next
 * start, in Firefox's words for it, and answers with the button pressed: 0
 * restart now, 1 cancel, 2 later. Firefox's settings call it by this name.
 *
 * @param {boolean} enabling Whether the change turns a feature on.
 * @param {number} defaultButton The button Enter presses.
 * @param {boolean} offerRevert A cancel that undoes the change.
 * @param {boolean} offerLater A "restart later".
 * @returns {Promise<number>}
 */
async function confirmRestartPrompt(
  enabling,
  defaultButton,
  offerRevert,
  offerLater
) {
  const [message, title, restart, revert, later] =
    await document.l10n.formatValues([
      {
        id: enabling
          ? "feature-enable-requires-restart"
          : "feature-disable-requires-restart",
      },
      { id: "should-restart-title" },
      { id: "should-restart-ok" },
      { id: "cancel-no-restart-button" },
      { id: "restart-later" },
    ]);
  const prompts = Services.prompt;
  let flags = prompts.BUTTON_POS_0 * prompts.BUTTON_TITLE_IS_STRING;
  flags += offerRevert
    ? prompts.BUTTON_POS_1 * prompts.BUTTON_TITLE_IS_STRING
    : prompts.BUTTON_POS_1 * prompts.BUTTON_TITLE_CANCEL;
  if (offerLater) {
    flags += prompts.BUTTON_POS_2 * prompts.BUTTON_TITLE_IS_STRING;
  }
  flags +=
    [
      prompts.BUTTON_POS_0_DEFAULT,
      prompts.BUTTON_POS_1_DEFAULT,
      prompts.BUTTON_POS_2_DEFAULT,
    ][defaultButton] ?? 0;
  const button = prompts.confirmEx(
    window,
    title,
    message,
    flags,
    restart,
    offerRevert ? revert : null,
    offerLater ? later : null,
    null,
    {}
  );
  // Escape answers Cancel, which is Later where there is one.
  return button == 1 && offerLater && !offerRevert ? 2 : button;
}

/**
 * Defines global `global` of this page, which Firefox's setting modules
 * read, as the value `get` gives the first time it is read.
 *
 * @param {string} global
 * @param {function(): any} get
 */
function hostGlobal(global, get) {
  Object.defineProperty(window, global, {
    configurable: true,
    enumerable: true,
    get() {
      const value = get();
      Object.defineProperty(window, global, { value, configurable: true });
      return value;
    },
  });
}

/**
 * Gives Firefox's setting modules the globals they read from the page that
 * hosts them. `gSubDialog` is the settings tab's own dialog box in the
 * browser window, so Firefox's dialogs open in Sval's tab dialog frame.
 * Firefox's page builds its default-browser groups from
 * `createDefaultBrowserConfig` and `createStartupConfig`; General draws
 * Sval's own section in their place, so the groups Firefox's modules build
 * from these hold nothing.
 */
function defineHostGlobals() {
  window.Preferences = Preferences;
  window.SettingGroupManager = SettingGroupManager;
  // A page under a category is an entry of its own, so the browser's Back
  // returns from it to the category that opened it.
  window.gotoPref = route => {
    const { pane, part } = parseRoute(
      String(route ?? location.hash).replace(/^#/, "")
    );
    return ALL.get(pane)?.parent
      ? SvalSettingsPage.open(pane, part)
      : SvalSettingsPage.go(route ?? location.hash);
  };
  window.srdSectionEnabled = () => true;
  window.gAppUpdater = null;
  window.createDefaultBrowserConfig = () => ({ items: [] });
  window.createStartupConfig = () => ({ items: [] });
  window.CONFIRM_RESTART_PROMPT_RESTART_NOW = 0;
  window.confirmRestartPrompt = confirmRestartPrompt;
  hostGlobal("gSubDialog", () =>
    lazy.SvalTabBrowser.of(window.browsingContext.topChromeWindow)
      .getTabDialogBox(window.browsingContext.embedderElement)
      .getTabDialogManager()
  );
  for (const [global, url] of [
    ["BackgroundUpdate", "resource://gre/modules/BackgroundUpdate.sys.mjs"],
    ["DownloadUtils", "resource://gre/modules/DownloadUtils.sys.mjs"],
    ["FxAccounts", "resource://gre/modules/FxAccounts.sys.mjs"],
    ["LangPackMatcher", "resource://gre/modules/LangPackMatcher.sys.mjs"],
    ["NimbusFeatures", "resource://nimbus/ExperimentAPI.sys.mjs"],
    ["UIState", "resource://services-sync/UIState.sys.mjs"],
    ["UpdateListener", "resource://gre/modules/UpdateListener.sys.mjs"],
    ["UpdateUtils", "resource://gre/modules/UpdateUtils.sys.mjs"],
  ]) {
    hostGlobal(global, () => ChromeUtils.importESModule(url)[global]);
  }
  hostGlobal("fxAccounts", () =>
    ChromeUtils.importESModule(
      "resource://gre/modules/FxAccounts.sys.mjs"
    ).getFxAccountsSingleton()
  );
  for (const [global, contract, iface] of [
    [
      "gApplicationUpdateService",
      "@mozilla.org/updates/update-service;1",
      Ci.nsIApplicationUpdateService,
    ],
    [
      "gHandlerService",
      "@mozilla.org/uriloader/handler-service;1",
      Ci.nsIHandlerService,
    ],
    ["gMIMEService", "@mozilla.org/mime;1", Ci.nsIMIMEService],
  ]) {
    hostGlobal(global, () => Cc[contract].getService(iface));
  }
  window.TAB_SESSION_ID = crypto.randomUUID();
  // Whether Firefox's page may show an AI feature: neither the feature's
  // own choice nor the default for every feature blocks it.
  window.canShowAiFeature = (featureSetting, defaultSetting) =>
    featureSetting.value != "blocked" &&
    !(featureSetting.value == "default" && defaultSetting.value == "blocked");
  window.gGIOService =
    "@mozilla.org/gio-service;1" in Cc
      ? Cc["@mozilla.org/gio-service;1"].getService(Ci.nsIGIOService)
      : null;
}

/**
 * The page: its categories, which one shows, and its search.
 */
export const SvalSettingsPage = {
  /** The category showing, by id. */
  shown: null,

  /** The part of it the address names, if any. */
  part: null,

  /** Each category's element, by id. */
  panes: new Map(),

  /** Sval's sections drawn from `settings-panes.html`, by id. */
  markup: new Map(),

  /**
   * Sval's controls from `settings-panes.html` that a declared section
   * holds as its `part`s, by id.
   */
  markupParts: new Map(),

  /**
   * A row of a declared section that holds one of Sval's own controls
   * from `settings-panes.html` (`sval-setting`'s `part`): the element whose
   * `data-sval-part` is `part`. Its setting stands for the control, so the
   * row is drawn, shown and found by search as every other row is.
   *
   * @param {string} id The row's setting id.
   * @param {string} part
   * @param {object} [more] More of the row's config, such as `advanced`.
   * @returns {object} The row's config.
   */
  partItem(id, part, more = {}) {
    if (!Preferences.getSetting(id)) {
      Preferences.addSetting({ id });
    }
    const node = this.markupParts.get(part);
    if (!node) {
      throw new Error(`settings-panes.html has no part ${part}`);
    }
    return { id, control: "sval-part", part: node, ...more };
  },

  /** Settles once every section is drawn and bound. */
  ready: null,

  /** What shows each category's parts, by the category's id. */
  parts: new Map(),

  /** The search the page is showing, in lower case, or "". */
  query: "",

  /**
   * Has `handler` show the parts of category `id` that an address names:
   * a site's page (`sites-site?host=…`), a place in a card
   * (`devices-offer`). `show(part, how)` runs each time the category shows,
   * with the part or null; `how.first` is whether this is the page's first
   * showing of any category, and `how.opened` whether the page itself
   * opened the part, as against an address or Back, and it answers whether
   * it showed the part: a part it leaves is scrolled to, as the section or
   * row whose config names it as `subcategory`. `hide()`, if it has
   * one, runs as another category takes the category's place. Code that
   * only follows which category shows listens for `sval-settings-shown`.
   *
   * @param {string} id
   * @param {{show: function(?string, {first: boolean, opened: boolean}): any, hide?: function(): void}} handler
   */
  registerParts(id, handler) {
    this.parts.set(id, handler);
  },

  /**
   * Opens a part of a category from inside the page, as a page of its own
   * the browser's Back returns from.
   *
   * @param {string} id The category.
   * @param {?string} part
   */
  open(id, part = null) {
    const hash = part ? `#${id}-${part}` : `#${id}`;
    if (location.hash !== hash) {
      history.pushState({ ...history.state, svalOpened: true }, "", hash);
    }
    return this.show(id, part, { opened: true });
  },

  /**
   * Leaves a part of category `id` for the category: Back to the entry
   * before, when the page opened the part as an entry of its own, or the
   * category in the part's place.
   *
   * @param {string} id
   */
  back(id) {
    if (history.state?.svalOpened) {
      history.back();
      return;
    }
    this.go(id);
  },

  /**
   * Shows the category and part `route` names: an address's hash, with or
   * without its `#`, or a category's name, as `gotoPref` is given one.
   *
   * @param {string} route
   * @returns {Promise<void>}
   */
  async go(route) {
    await mounted;
    const parsed = parseRoute((route ?? "").replace(/^#/, ""));
    const { part } = parsed;
    // An address may name a card by the category that held it before the
    // card moved to another.
    const card = part && `[data-subcategory="${CSS.escape(part)}"]`;
    const pane =
      card && !this.panes.get(parsed.pane)?.querySelector(card)
        ? ([...this.panes].find(([, el]) => el.querySelector(card))?.[0] ??
          parsed.pane)
        : parsed.pane;
    const hash = part ? `#${pane}-${part}` : `#${pane}`;
    // The bare address is General's, and stays as it was opened.
    const bare = !location.hash && hash === `#${PANES[0].id}`;
    if (location.hash !== hash && !bare) {
      history.replaceState(history.state, "", hash);
    }
    await this.show(pane, part);
  },

  /**
   * Shows category `id`, and the part of it `part` names.
   *
   * @param {string} id
   * @param {?string} part
   * @param {{opened?: boolean}} [how]
   */
  async show(id, part = null, { opened = false } = {}) {
    if (this.query) {
      const field = document.getElementById("sval-settings-search-field");
      field.value = "";
      this.search("");
    }
    const first = this.shown === null;
    if (this.shown !== id) {
      this.parts.get(this.shown)?.hide?.();
    }
    this.shown = id;
    this.part = part;
    const pane = ALL.get(id);
    const navId = pane?.parent ?? id;
    for (const [paneId, el] of this.panes) {
      el.hidden = paneId !== id;
    }
    for (const link of document.querySelectorAll(
      "#sval-settings-nav [data-pane]"
    )) {
      if (link.dataset.pane === navId) {
        link.setAttribute("aria-current", "page");
      } else {
        link.removeAttribute("aria-current");
      }
    }
    document.getElementById("sval-settings-main").scrollTop = 0;
    this._announceFirefoxPanes(pane);
    const handled = await this.parts.get(id)?.show(part, { first, opened });
    if (part && !handled) {
      const target = this.panes
        .get(id)
        ?.querySelector(`[data-subcategory="${CSS.escape(part)}"]`);
      if (target) {
        customElements.get("sval-advanced").reveal(target);
        target.scrollIntoView();
      }
    }
    if (!part && (first || opened)) {
      this.panes.get(id)?.querySelector(".sval-pane-title")?.focus();
    }
    document.dispatchEvent(
      new CustomEvent("sval-settings-shown", {
        detail: { pane: id, part, first },
      })
    );
  },

  /** The Firefox categories announced, so each is announced once. */
  _announced: new Set(),

  /**
   * Fires `paneshown` for each of Firefox's categories whose sections
   * `pane` holds (`FIREFOX_PANE_OF`).
   *
   * @param {?object} pane A category's config, or null for search.
   */
  _announceFirefoxPanes(pane) {
    const names = pane
      ? pane.sections
          .flatMap(entry => entry.advanced ?? entry)
          .map(id => FIREFOX_PANE_OF.get(id))
          .filter(Boolean)
      : ["paneSearchResults"];
    for (const category of new Set(names)) {
      if (this._announced.has(category)) {
        continue;
      }
      this._announced.add(category);
      window.dispatchEvent(
        new CustomEvent("paneshown", { detail: { category } })
      );
    }
  },

  /** The disclosures a search opened, closed again once it ends. */
  _searchOpened: new Set(),

  /**
   * Shows what matches `query` in every category, each match under its
   * category's title, or the category showing again when it is empty. A
   * section matches by its heading, its keywords or its words; inside a
   * section of settings, only the matching rows show, unless its heading
   * matched. Sval's sections drawn from markup match card by card.
   *
   * @param {string} query
   */
  search(query) {
    const words = query.trim().toLowerCase();
    this.query = words;
    if (words) {
      this._announceFirefoxPanes(null);
    }
    const holder = document.getElementById("sval-settings-panes");
    holder.toggleAttribute("data-searching", !!words);
    let found = 0;
    for (const [id, el] of this.panes) {
      if (ALL.get(id)?.parent) {
        el.hidden = !!words || id !== this.shown;
        continue;
      }
      let paneFound = 0;
      for (const unit of searchUnits(el)) {
        if (markUnit(unit, words)) {
          paneFound++;
        }
      }
      for (const advanced of el.querySelectorAll("sval-advanced")) {
        // One that holds no settings matches by its own words.
        const show =
          !words ||
          !!advanced.querySelector(
            "[data-search-hit], sval-setting:not([data-search-miss])"
          ) ||
          (!advanced.querySelector("sval-setting") && matches(advanced, words));
        advanced.toggleAttribute("data-search-miss", !show);
        if (words && show && !advanced.open) {
          advanced.open = true;
          this._searchOpened.add(advanced);
        }
      }
      el.hidden = words ? !paneFound : id !== this.shown;
      found += paneFound;
    }
    if (!words) {
      for (const advanced of this._searchOpened) {
        advanced.open = false;
      }
      this._searchOpened.clear();
    }
    document.getElementById("sval-settings-no-results").hidden =
      !words || !!found;
    document.dispatchEvent(
      new CustomEvent("sval-settings-searched", { detail: { query, found } })
    );
  },
};

/**
 * What a search shows or hides as one in a category: each section of
 * settings, each heading over sections, and each card of Sval's markup
 * sections, those in an Advanced included.
 *
 * @param {Element} paneEl
 * @returns {Element[]}
 */
function searchUnits(paneEl) {
  const units = [];
  const visit = holder => {
    for (const child of holder.children) {
      if (child.localName === "dialog" || child.matches("[data-search-skip]")) {
        continue;
      }
      if (child.matches(".sval-settings, sval-advanced")) {
        visit(child);
      } else {
        units.push(child);
      }
    }
  };
  visit(paneEl.querySelector(":scope > .sval-settings-sections"));
  return units;
}

/**
 * Marks whether `unit` matches `words`, and inside a section of settings
 * which of its rows do.
 *
 * @param {Element} unit
 * @param {string} words Lower case, or "" for no search.
 * @returns {boolean} Whether anything in it matches.
 */
function markUnit(unit, words) {
  const clear = el => {
    el.removeAttribute("data-search-miss");
    el.removeAttribute("data-search-hit");
  };
  if (!words) {
    clear(unit);
    for (const el of unit.querySelectorAll(
      "[data-search-miss], [data-search-hit]"
    )) {
      clear(el);
    }
    return false;
  }
  if (unit.matches(".sval-settings-heading")) {
    unit.setAttribute("data-search-miss", "");
    return false;
  }
  if (unit.localName === "sval-settings-section") {
    const title = unit.querySelector(".sval-settings-section-title");
    const headingHit =
      (title && matches(title, words)) ||
      (unit.dataset.searchKeywords ?? "").toLowerCase().includes(words);
    let rowHit = false;
    for (const row of unit.rows) {
      const hit = headingHit || matches(row, words);
      row.toggleAttribute("data-search-miss", !hit);
      rowHit ||= hit && !row.hidden;
    }
    const hit = !unit.hidden && (headingHit || rowHit);
    unit.toggleAttribute("data-search-miss", !hit);
    unit.toggleAttribute("data-search-hit", hit);
    return hit;
  }
  const hit = !unit.hidden && matches(unit, words);
  unit.toggleAttribute("data-search-miss", !hit);
  unit.toggleAttribute("data-search-hit", hit);
  return hit;
}

/**
 * Whether `el` holds `words`: in its text, its controls' labels and
 * descriptions, or the keywords it and its rows carry.
 *
 * @param {Element} el
 * @param {string} words Lower case.
 * @returns {boolean}
 */
function matches(el, words) {
  const held = [
    el.textContent,
    el.dataset?.searchKeywords ?? "",
    ...[
      ...el.querySelectorAll(
        "[data-search-keywords], [label], [description], [aria-label]"
      ),
    ].flatMap(node => [
      node.dataset.searchKeywords ?? "",
      node.getAttribute("label") ?? "",
      node.getAttribute("description") ?? "",
      node.getAttribute("aria-label") ?? "",
    ]),
  ]
    .join(" ")
    .replace(/\s+/g, " ")
    .toLowerCase();
  return held.includes(words);
}

/**
 * The element for one entry of a category's `sections`: a heading, the
 * category's Advanced and the sections it holds, one of Sval's sections from
 * its markup, or a section of settings.
 *
 * @param {string|{heading: string}|{advanced: string[]}} entry
 * @returns {?Element}
 */
function sectionElement(entry) {
  if (entry.advanced) {
    return htmlElement(
      document,
      "sval-advanced",
      { kind: "category" },
      ...entry.advanced.map(sectionElement)
    );
  }
  if (entry.heading) {
    return htmlElement(
      document,
      "h2",
      { className: "sval-settings-heading" },
      text(entry.heading)
    );
  }
  const markup = SvalSettingsPage.markup.get(entry);
  if (markup) {
    return markup;
  }
  let config;
  try {
    config = SettingGroupManager.get(entry);
  } catch (err) {
    lazy.SvalLog.warn(`settings has no section ${entry}`);
    return null;
  }
  return htmlElement(document, "sval-settings-section", {
    groupId: entry,
    getSetting: Preferences.getSetting.bind(Preferences),
    config,
  });
}

/**
 * Draws a category: its title, wearing its icon, and its sections. A page
 * of a category's has a way back to the category before its title.
 *
 * @param {object} pane Its config.
 * @returns {Element}
 */
function paneElement(pane) {
  const above = ALL.get(pane.parent);
  const icon = pane.icon ?? above?.icon;
  const head = window.SvalSettingsUI._subPageHead({
    id: `sval-pane-${pane.id}`,
    back: above ? text(above.title) : "",
    onBack: () => SvalSettingsPage.back(pane.parent),
    title: text(pane.title),
    icon: icon ? lazy.iconURL(icon) : "",
  });
  const sections = htmlElement(
    document,
    "div",
    { className: "sval-settings-sections" },
    ...pane.sections.map(sectionElement)
  );
  const advanced = sections.querySelector(":scope > sval-advanced");
  if (advanced) {
    advanced.id = `sval-${pane.id}-advanced`;
  }
  return htmlElement(
    document,
    "section",
    {
      className: "sval-pane sval-settings-pane",
      id: `sval-pane-${pane.id}`,
      hidden: true,
      dataset: { pane: pane.id },
      attrs: { "aria-labelledby": `sval-pane-${pane.id}-title` },
    },
    head,
    sections
  );
}

/**
 * Draws the nav: Settings' name, then a link per category, a separator
 * where the config has one, and the user's Sval Card at its foot.
 */
function drawNav() {
  const nav = document.getElementById("sval-settings-nav");
  const brand = htmlElement(
    document,
    "h1",
    { className: "sval-settings-brand" },
    text("settings-page-title")
  );
  const list = htmlElement(document, "ul", {
    className: "sval-settings-nav-list",
  });
  for (const pane of PANES) {
    if (pane.separator) {
      list.append(
        htmlElement(document, "li", {
          className: "sval-settings-nav-separator",
          attrs: { role: "separator" },
        })
      );
      continue;
    }
    const link = htmlElement(
      document,
      "a",
      {
        href: `#${pane.id}`,
        id: `sval-nav-${pane.id}`,
        className: "sval-settings-nav-item",
        // The title names the link when the nav narrows to its icons.
        title: text(pane.title),
        dataset: { pane: pane.id },
      },
      htmlElement(
        document,
        "span",
        { className: "sval-settings-nav-label" },
        text(pane.title)
      )
    );
    link.style.setProperty(
      "--sval-nav-icon",
      `url("${lazy.iconURL(pane.icon)}")`
    );
    link.addEventListener("click", event => {
      if (event.button || event.metaKey || event.ctrlKey || event.shiftKey) {
        return;
      }
      event.preventDefault();
      SvalSettingsPage.open(pane.id);
    });
    list.append(htmlElement(document, "li", {}, link));
  }
  nav.append(brand, policiesNotice(), list, ...cardButtons());
}

/**
 * A notice in the nav while an organization's policies manage Sval,
 * leading to the policies themselves, as Firefox's page has.
 *
 * @returns {Element|string}
 */
function policiesNotice() {
  if (Services.policies.status != Services.policies.ACTIVE) {
    return "";
  }
  const link = document.createElement("sval-link");
  link.id = "sval-settings-policies";
  link.setAttribute("href", "about:policies");
  link.addEventListener("click", event => {
    event.preventDefault();
    window.browsingContext.topChromeWindow.openTrustedLinkIn(
      "about:policies",
      "tab"
    );
  });
  const write = () => {
    const words = textOf(document, { l10nId: "managed-notice-nav" }, write);
    if (words) {
      link.textContent = words.label;
    }
  };
  write();
  return link;
}

/**
 * The user's Sval Card at the foot of the nav, which opens the card dialog
 * over the browser window, as the View menu's item does: the card itself,
 * redrawn when an Arc import or another device's sync changes it, and its
 * icon, which takes the card's place while the nav shows only icons.
 *
 * @returns {Element[]}
 */
function cardButtons() {
  const openCard = () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalCardArt.sys.mjs"
    ).openCardDialog(window.browsingContext.topChromeWindow);
  const face = document.createElement("button");
  face.id = "sval-nav-card";
  face.type = "button";
  face.setAttribute("aria-label", text("settings-page-card"));
  face.addEventListener("click", openCard);
  const icon = document.createElement("button");
  icon.id = "sval-card-button";
  icon.type = "button";
  icon.className = "sval-settings-nav-item";
  icon.title = text("settings-page-card");
  icon.setAttribute("aria-label", text("settings-page-card"));
  icon.style.setProperty(
    "--sval-nav-icon",
    'url("chrome://browser/content/sval/card/card-icon.svg")'
  );
  icon.addEventListener("click", openCard);
  const { readCard, CARD_PREF } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalCard.sys.mjs"
  );
  const draw = async () => {
    const card = readCard();
    face.hidden = !card;
    if (!card) {
      face.replaceChildren();
      return;
    }
    const { renderCard } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalCardArt.sys.mjs"
    );
    face.replaceChildren(await renderCard(document, card));
  };
  draw().catch(() => {});
  lazy.SvalScope.forWindow(window).pref(CARD_PREF, () =>
    draw().catch(() => {})
  );
  return [face, icon];
}

/**
 * Puts Sval's sections and parts from `settings-panes.html` aside, by id,
 * for the page and the declared sections to take.
 */
async function loadMarkup() {
  const source = await (await fetch(MARKUP_URL)).text();
  const parsed = new DOMParser().parseFromString(source, "text/html");
  // The page draws, measures and searches these sections as soon as it has
  // them, so their words are written here, at once: a `DOMLocalization` made
  // synchronous applies its messages before `translateFragment` returns
  // (`DOMLocalization::TranslateElements`). Its promise rejects, unhandled,
  // when the markup names a message the files lack. The page's own
  // `document.l10n` would write the words a frame or more after the sections
  // are in the page, and lacks these files, so the nodes go on without
  // their `data-l10n-id`.
  const named = parsed.querySelectorAll("[data-l10n-id]");
  new DOMLocalization(MARKUP_TEXT, true).translateFragment(parsed.body);
  for (const el of named) {
    el.removeAttribute("data-l10n-id");
    el.removeAttribute("data-l10n-attrs");
  }
  for (const part of parsed.querySelectorAll("[data-sval-part]")) {
    part.remove();
    SvalSettingsPage.markupParts.set(
      part.dataset.svalPart,
      document.importNode(part, true)
    );
  }
  for (const section of parsed.querySelectorAll("[data-sval-pane]")) {
    const card = document.importNode(section, true);
    // A card's heading wears the icon it names, as a declared section's
    // does (`sval-settings-section`).
    for (const heading of card.querySelectorAll("h2[data-sval-icon]")) {
      const icon = document.createElement("img");
      icon.src = lazy.iconURL(heading.dataset.svalIcon);
      icon.alt = "";
      heading.classList.add("sval-heading-icon");
      heading.prepend(icon);
    }
    SvalSettingsPage.markup.set(section.dataset.svalPane, card);
  }
}

/** Draws the page and binds every section. */
async function mount() {
  document
    .getElementById("sval-settings-nav")
    .setAttribute("aria-label", text("settings-page-nav"));
  const field = document.getElementById("sval-settings-search-field");
  field.setAttribute("placeholder", text("settings-page-search"));
  field.setAttribute("aria-label", text("settings-page-search"));
  Preferences.forceEnableInstantApply();
  defineHostGlobals();
  registerHostSettings();
  // Into this page's own module map, which Firefox's modules share with
  // the page: a setting module reads its host page's globals as it runs.
  for (const url of [...FIREFOX_ELEMENTS, ...FIREFOX_CONFIGS]) {
    if (window.closed) {
      return;
    }
    ChromeUtils.importESModule(url, { global: "current" });
  }
  await loadMarkup();
  for (const [file] of PANE_SCRIPTS) {
    Services.scriptloader.loadSubScript(
      `chrome://browser/content/sval/${file}`,
      window
    );
  }
  const scripts = PANE_SCRIPTS.filter(([, global]) => global).map(
    ([, global]) => window[global]
  );
  for (const script of scripts) {
    script.register?.();
  }
  registerSections();

  drawNav();
  const holder = document.getElementById("sval-settings-panes");
  for (const pane of ALL.values()) {
    const el = paneElement(pane);
    SvalSettingsPage.panes.set(pane.id, el);
    holder.append(el);
  }
  // Sections Sval's markup holds inside its own cards.
  for (const el of holder.querySelectorAll("sval-settings-section[group-id]")) {
    if (!el.config) {
      el.getSetting = Preferences.getSetting.bind(Preferences);
      el.config = SettingGroupManager.get(el.groupId);
    }
  }
  const empty = window.SvalSettingsUI._emptyState(
    text("settings-page-no-results-title"),
    text("settings-page-no-results-body")
  );
  empty.id = "sval-settings-no-results";
  empty.classList.add("sval-card");
  empty.hidden = true;
  holder.append(empty);

  await Promise.all(
    [...holder.querySelectorAll("sval-settings-section")].map(
      el => el.updateComplete
    )
  );
  // Ends as the page goes, so nothing a script starts outlives the
  // document it writes into.
  const scope = lazy.SvalScope.forWindow(window);
  for (const script of scripts) {
    script.init?.(scope);
  }

  field.addEventListener("input", () => SvalSettingsPage.search(field.value));
  document.addEventListener("keydown", event => {
    if (
      event.key.toLowerCase() === "f" &&
      (window.AppConstants.platform == "macosx"
        ? event.metaKey
        : event.ctrlKey) &&
      !event.altKey
    ) {
      event.preventDefault();
      field.focus();
    }
  });
  window.addEventListener("hashchange", () =>
    SvalSettingsPage.go(location.hash)
  );
  await textSettled(document);
}

/** Settles once every section is drawn and bound. */
const mounted = new Promise(resolve => {
  const start = () =>
    mount()
      .catch(err =>
        lazy.SvalLog.warn(`settings did not load: ${lazy.describeError(err)}`)
      )
      .finally(resolve);
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", start, { once: true });
  } else {
    start();
  }
});

/**
 * Where an element is, for the same element of the page built again: for
 * the document and then each shadow tree down to it, the nearest id above
 * it there and the way down from that by each child's place.
 *
 * @param {Element} el
 * @returns {Array<{id: ?string, places: number[]}>}
 */
function whereIs(el) {
  const steps = [];
  for (let node = el; node; ) {
    const root = node.getRootNode();
    const places = [];
    let at = node;
    while (at !== root && !at.id) {
      places.unshift([...at.parentNode.children].indexOf(at));
      at = at.parentNode;
    }
    steps.unshift({ id: at === root ? null : at.id, places });
    node = root.host ?? null;
  }
  return steps;
}

/**
 * @param {Array<{id: ?string, places: number[]}>} steps As {@link whereIs}
 *   gives them.
 * @returns {?Element} The element there, or the last one on the way whose
 *   shadow tree holds no such place.
 */
function elementAt(steps) {
  let root = document;
  let el = null;
  for (const { id, places } of steps) {
    let at = id ? root.getElementById(id) : root;
    for (const place of places) {
      at = at?.children[place];
    }
    if (!at) {
      return el;
    }
    el = at;
    root = el.shadowRoot;
    if (!root) {
      return el;
    }
  }
  return el;
}

/**
 * What the page shows that its address doesn't say, for the page built
 * again in another language (`SvalSettingsReload`): how far it is
 * scrolled, which Advanced are open and where the focus is. A search is
 * left out, since its words are the old language's.
 *
 * @returns {object}
 */
function placeInPage() {
  let focused = document.activeElement;
  while (focused?.shadowRoot?.activeElement) {
    focused = focused.shadowRoot.activeElement;
  }
  const onPage = focused && focused !== document.body;
  return {
    scrollTop: SvalSettingsPage.query
      ? null
      : document.getElementById("sval-settings-main").scrollTop,
    open: Array.from(document.querySelectorAll("sval-advanced"))
      .filter(advanced => advanced.open)
      .map(whereIs),
    focus: onPage ? whereIs(focused) : null,
    focusShows: onPage && focused.matches(":focus-visible"),
  };
}

/**
 * Puts the page where {@link placeInPage} found it.
 *
 * @param {object} place
 */
function returnTo(place) {
  for (const steps of place.open) {
    const advanced = elementAt(steps);
    if (advanced?.localName === "sval-advanced") {
      advanced.open = true;
    }
  }
  const scroller = document.getElementById("sval-settings-main");
  if (place.scrollTop !== null) {
    scroller.scrollTop = place.scrollTop;
  }
  // After a search the page is laid out anew, so the focus is scrolled to.
  (place.focus && elementAt(place.focus))?.focus({
    preventScroll: place.scrollTop !== null,
    focusVisible: place.focusShows,
  });
}

SvalSettingsPage.ready = mounted.then(async () => {
  const again = lazy.SvalSettingsReload.take(window);
  try {
    await SvalSettingsPage.go(location.hash || "general");
    if (again) {
      returnTo(again.state);
    }
  } finally {
    again?.uncover();
  }
  // Says every section is drawn and bound, for whatever drives the page
  // from outside it.
  document.documentElement.dataset.svalSettings = "ready";
});

// Settings formats its words as it is built, so it shows another language
// by being built again, once it is built: a page still loading holds words
// of both languages.
onLanguageChange(window, () =>
  SvalSettingsPage.ready
    .catch(() => {})
    .then(() => {
      if (!window.closed) {
        lazy.SvalSettingsReload.reload(window, placeInPage());
      }
    })
);

window.SvalSettingsPage = SvalSettingsPage;
