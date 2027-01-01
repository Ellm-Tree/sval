/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings is where extensions are managed. Every way Firefox opens the
 * add-ons page goes through `BrowserAddonUI.openAddonsMgr`, which Sval's
 * patch hands to `openInSettings`: the Tools menu, an extension's Manage
 * Extension, an install's prompt, an extension asking for its options or
 * its shortcuts. Each lands on the matching place in Settings' Extensions
 * or Keyboard shortcuts category, a theme on Extensions' Themes. The kinds
 * of add-on Settings doesn't list (dictionaries, language packs, plugins)
 * keep the add-ons page.
 *
 * The add-ons page, reached by its address, gets a row that leads back to
 * Settings in its tab, so the tab's Back and Forward move between them. Its
 * Themes list, which its own sidebar opens without `openAddonsMgr`, takes
 * the tab to Settings' themes.
 */

import { SvalChromePages } from "moz-src:///browser/components/sval/SvalChromePages.sys.mjs";
import { SvalPreferences } from "moz-src:///browser/components/sval/SvalPreferences.sys.mjs";
import {
  HTML_NS,
  htmlElement,
} from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/extensions.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
});

const ADDONS_URL = "about:addons";
const SETTINGS_URL = "about:preferences";
const THEMES_PANE = "extensions-themes";

let started = false;

/**
 * The Settings place that shows what an add-ons view shows.
 *
 * @param {string} [view] An add-ons view id, `addons://detail/<id>`.
 * @returns {?string} The pane, with its section after a dash, as
 *   `openPreferences` takes it, or null for a view Settings doesn't hold.
 */
export function settingsPaneFor(view) {
  const [, kind = "", param = "", sub = ""] =
    /^addons:\/\/([^/]*)\/?([^/]*)\/?(.*)$/.exec(view ?? "") ?? [];
  const extension = (id, card) =>
    `extensions-extension?${new URLSearchParams(card ? { id, card } : { id })}`;
  switch (kind) {
    case "":
    case "discover":
    case "updates":
    case "search":
      return "extensions";
    case "list":
      if (param === "extension") {
        return "extensions";
      }
      return param === "theme" ? THEMES_PANE : null;
    case "detail":
      return extension(
        decodeURIComponent(param),
        { preferences: "settings", permissions: "permissions" }[sub]
      );
    case "shortcuts":
      return param === "shortcuts"
        ? "keyboard"
        : extension(decodeURIComponent(param), "shortcuts");
  }
  return null;
}

/**
 * @param {MouseEvent} event
 * @returns {boolean} whether `event` is a plain primary click.
 */
function isPlainClick(event) {
  return (
    event.button === 0 &&
    !event.ctrlKey &&
    !event.metaKey &&
    !event.shiftKey &&
    !event.altKey
  );
}

/** @param {Window} win A page in a tab. */
function browserOf(win) {
  return win.browsingContext.top.embedderElement;
}

/**
 * The index of the Settings entry the add-ons page in `win` was reached
 * from: the entry before the add-ons page's first, when it is Settings.
 *
 * @param {Window} win The add-ons page.
 * @returns {number} -1 when the tab came to add-ons some other way.
 */
function settingsEntryIndex(win) {
  const history = win.browsingContext.top.sessionHistory;
  if (!history) {
    return -1;
  }
  let index = history.index;
  while (
    index > 0 &&
    history.getEntryAtIndex(index).URI.spec.startsWith(ADDONS_URL)
  ) {
    index--;
  }
  const spec = history.getEntryAtIndex(index).URI.spec;
  return SvalPreferences.isPreferencesURL(spec) ? index : -1;
}

/**
 * Takes the add-ons page in `win` back to Settings in its tab: back through
 * its history to the Settings it came from, or a load of Settings.
 *
 * @param {Window} win The add-ons page.
 */
function backToSettings(win) {
  const index = settingsEntryIndex(win);
  const browser = browserOf(win);
  if (index >= 0) {
    browser.gotoIndex(index);
    return;
  }
  win.location.href = SETTINGS_URL;
}

/**
 * The row above the add-ons page's header that leads back to Settings, in
 * the form of Settings' own way back from a site's page: a round back
 * button, then the crumb. {@link wordAddonsPage} gives it its words.
 *
 * @param {Document} doc The add-ons page.
 * @returns {Element}
 */
function backRow(doc) {
  const nav = htmlElement(doc, "nav", {
    id: "sval-addons-nav",
    className: "sval-addons-nav",
  });
  const back = htmlElement(doc, "button", {
    id: "sval-addons-back",
    className: "sval-addons-back",
    type: "button",
  });
  back.append(
    htmlElement(doc, "span", { className: "sval-addons-back-glyph" })
  );
  back.firstChild.setAttribute("aria-hidden", "true");
  const crumb = htmlElement(doc, "a", {
    id: "sval-addons-crumb",
    href: SETTINGS_URL,
  });
  const separator = htmlElement(doc, "span", { textContent: "›" });
  separator.setAttribute("aria-hidden", "true");
  nav.append(back, crumb, separator);
  return nav;
}

/**
 * The line under the crumb that says why finding or installing an add-on
 * opens Mozilla's site.
 *
 * @param {Document} doc The add-ons page.
 * @returns {Element}
 */
function sourceNote(doc) {
  return Object.assign(doc.createElementNS(HTML_NS, "p"), {
    id: "sval-addons-source",
    className: "sval-addons-source",
  });
}

/**
 * Writes the words of what Sval adds to the add-ons page, in the language
 * Sval is in.
 *
 * @param {Document} doc The add-ons page.
 */
function wordAddonsPage(doc) {
  const nav = doc.getElementById("sval-addons-nav");
  if (!nav) {
    return;
  }
  nav.setAttribute("aria-label", text("extensions-addons-nav-label"));
  const back = doc.getElementById("sval-addons-back");
  back.title = text("extensions-addons-back");
  back.setAttribute("aria-label", text("extensions-addons-back"));
  doc.getElementById("sval-addons-crumb").textContent = text(
    "extensions-addons-crumb"
  );
  doc.getElementById("sval-addons-source").textContent = text(
    "extensions-addons-source"
  );
}

/** @param {Document} doc The add-ons page, as its root is inserted. */
function mountAddonsPage(doc) {
  const win = doc.defaultView;
  // Before the sidebar's own handler (`categories-box`'s
  // `#handlePreferencesButton`), which would pick another tab.
  doc.addEventListener(
    "click",
    event => {
      if (!isPlainClick(event)) {
        return;
      }
      const path = event.composedPath();
      if (
        !path.some(
          node =>
            node.id === "preferencesButton" ||
            node.id === "sval-addons-back" ||
            node.id === "sval-addons-crumb"
        )
      ) {
        return;
      }
      event.preventDefault();
      event.stopPropagation();
      backToSettings(win);
    },
    { capture: true }
  );
  doc.addEventListener(
    "DOMContentLoaded",
    () => {
      const content = doc.getElementById("content");
      content?.prepend(backRow(doc), sourceNote(doc));
      wordAddonsPage(doc);
      onLanguageChange(win, () => wordAddonsPage(doc));
    },
    { once: true }
  );
  // In place of the view's history entry, so Back skips the view.
  doc.addEventListener("view-selected", event => {
    if (event.detail?.type === "list" && event.detail.param === "theme") {
      win.location.replace(`${SETTINGS_URL}#${THEMES_PANE}`);
    }
  });
}

export const SvalAddonsNav = {
  /**
   * Opens the Settings place that holds `view`, as `openAddonsMgr` would
   * open the add-ons page at it.
   *
   * @param {Window} win A browser window.
   * @param {string} [view] An add-ons view id.
   * @returns {?Promise<?Window>} Settings' page once it has loaded, which
   *   `openAddonsMgr`'s callers take as the add-ons page, or null for a
   *   view Settings doesn't hold.
   */
  openInSettings(win, view) {
    const pane = settingsPaneFor(view);
    if (!pane) {
      return null;
    }
    return win.openPreferences(pane).then(async () => {
      // A first window `openPreferences` opened is still starting.
      const settings = lazy.SvalPeek.settingsWindow();
      const browser = lazy.SvalTabBrowser.of(settings)
        ? lazy.SvalTabBrowser.of(settings).selectedBrowser
        : undefined;
      if (!browser) {
        return null;
      }
      // A new tab holds a blank page, itself complete, until Settings arrives.
      while (
        browser.contentDocument?.readyState !== "complete" ||
        !SvalPreferences.isPreferencesURL(browser.contentDocument.documentURI)
      ) {
        await new Promise(resolve =>
          browser.addEventListener("load", resolve, {
            capture: true,
            once: true,
          })
        );
      }
      return browser.contentWindow;
    });
  },

  /**
   * Shows an extension's options page that opens in a tab: brings forward
   * the tab holding it in the workspace `win` shows, or opens one there. The
   * window also holds hidden tabs of workspaces it has left, and selecting
   * one of those takes the window to its workspace
   * (`SvalWindowWorkspace.keptTabShown`).
   *
   * @param {Window} win A browser window.
   * @param {string} url The options page's address.
   * @param {object} [params] What `openTrustedLinkIn` takes for a new tab.
   */
  openOptionsInTab(win, url, params = {}) {
    const tabs = lazy.SvalTabBrowser.of(win);
    const existing = tabs.visibleTabs.find(
      tab => tab.linkedBrowser?.currentURI?.spec === url
    );
    if (existing) {
      win.focus();
      tabs.selectedTab = existing;
      return;
    }
    win.openTrustedLinkIn(
      url,
      tabs.selectedTab.isEmpty ? "current" : "tab",
      params
    );
  },

  /** Watches the add-ons page. Idempotent. */
  start() {
    if (started) {
      return;
    }
    started = true;
    SvalChromePages.on(url => url.startsWith(ADDONS_URL), mountAddonsPage);
  },
};
