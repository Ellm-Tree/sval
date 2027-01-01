/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's History panel (`history-panel.html`), in the browser window's
 * sidebar. From the top:
 *
 * - A search field, which filters the list showing. Down arrow moves into
 *   the list.
 * - All, Closed, Archived or Drafts, a `sval-choice` filter. A private
 *   window keeps no archive and no closed tab's text, and shows All alone
 *   and no filter.
 * - This Workspace or All Workspaces, which scopes every filter, and Group
 *   By, the grouping and order of All and Archived, in a `SvalMenu`. A
 *   private window records no history and lists all of it, so it has no
 *   scope switch. Closed and Drafts have no grouping.
 * - The list, a tree of rows: headers for a day or a site, which open and
 *   close, and a row per page, archived tab or closed tab.
 * - Clear Recent History…, which runs Firefox's `Tools:Sanitize`.
 *
 * All comes from Places' queries, the grouped ones Firefox's sidebar ran,
 * each listing the pages of the window's Workspace and those visited in
 * none, or under All Workspaces every page (`SvalVisitWorkspaces`). A page
 * whose tab was closed or archived in the scope is marked so, and its row
 * reopens that tab, the latest closed or archived first. A search
 * lists the pages it matches without headers, in the order chosen. Archived
 * Tabs lists `SvalArchive.entries()`, grouped as History is, under the
 * same day headers Places gives History. Closed lists the tabs Firefox
 * keeps as recently closed in the window, of the scope's Workspace
 * (`SvalHistorySidebar.closedTabs`), the latest first, and Drafts those
 * whose page held typed text. Such a tab shows a mark, and the text comes
 * back with the tab.
 *
 * A row's menu and click act through `SvalHistorySidebar`. A page's or an
 * archived tab's row is dragged as the Workspace panel's tab rows are
 * (`SvalTabDragOut`). A closed tab's row is not dragged.
 */

import {
  html,
  nothing,
  repeat,
  styleMap,
} from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  ARCHIVE_CHANGED_TOPIC:
    "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  MENU_IDS: "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  PANEL_URL: "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  PlacesUIUtils: "moz-src:///browser/components/places/PlacesUIUtils.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  SvalForgetSite: "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
  SvalHistorySidebar:
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
  SvalMarkupUI: "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs",
  takesMarkup: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
  SvalTabDragOut: "moz-src:///browser/components/sval/SvalTabDragOut.sys.mjs",
  pageSubject: "moz-src:///browser/components/sval/SvalTabDragOut.sys.mjs",
  SvalVisitWorkspaces:
    "moz-src:///browser/components/sval/SvalVisitWorkspaces.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  WINDOW_WORKSPACE_TOPIC:
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  chipElement: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
  keepKeyDescribed: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  opensElsewhere:
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  siteOf: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  workspaceChip:
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
});

const { textFrom, onLanguageChange } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/window.ftl");

/**
 * @param {string} value
 * @param {string} id The message that names the choice.
 * @returns {{value: string, label: string}} A choice whose label is read
 *   in the language Sval is in each time it is asked for.
 */
const choiceOf = (value, id) =>
  Object.freeze({
    value,
    get label() {
      return text(id);
    },
  });

/**
 * @param {Record<string, string>} ids Messages by key.
 * @returns {Record<string, string>} Each key's text, read in the language
 *   Sval is in each time it is asked for.
 */
const worded = ids =>
  Object.freeze(
    Object.defineProperties(
      {},
      Object.fromEntries(
        Object.entries(ids).map(([key, id]) => [
          key,
          { enumerable: true, get: () => text(id) },
        ])
      )
    )
  );

/** The browser window the panel is in. */
const win = window.browsingContext.topChromeWindow;

/** The lists, as the filter at the top names them. */
export const LISTS = Object.freeze([
  choiceOf("history", "history-list-all"),
  choiceOf("closed", "history-list-closed"),
  choiceOf("archived", "history-list-archived"),
  choiceOf("typed", "history-list-drafts"),
]);

/**
 * What a page's row says of a tab of its page closed or archived: a closed
 * tab that held typed text is a draft.
 */
export const MARKS = worded({
  draft: "history-mark-draft",
  closed: "history-mark-closed",
  archived: "history-mark-archived",
});

/** The scopes, as the Downloads panel names its own. */
export const SCOPES = Object.freeze([
  choiceOf("here", "history-scope-this-workspace"),
  choiceOf("all", "history-scope-all-workspaces"),
]);

/** History's groupings, in Group By's order. */
export const GROUPINGS = Object.freeze([
  choiceOf("date", "history-group-date"),
  choiceOf("site", "history-group-site"),
  choiceOf("dateSite", "history-group-date-site"),
  choiceOf("none", "history-group-none"),
]);

/** History's orders, below the groupings in Group By. */
export const SORTS = Object.freeze([
  choiceOf("recent", "history-sort-recent"),
  choiceOf("visited", "history-sort-visited"),
]);

/** The empty states, by `data-empty`. */
export const EMPTY = worded({
  here: "history-empty-this-workspace",
  all: "history-empty-all",
  matches: "history-empty-matches",
  archived: "history-empty-archived",
  closed: "history-empty-closed",
  typed: "history-empty-drafts",
});

/** What Firefox's session store tells of a change to its closed tabs. */
const CLOSED_CHANGED_TOPIC = "sessionstore-closed-objects-changed";

/**
 * The window's colours the panel draws with, read from its root: the
 * sidebar's, the tint's, and its menus', which `sval-header.css` and the
 * window's tint (`SvalPanel._applyWindowTint`) set there. The page is a
 * document of its own, which inherits none of them.
 */
const MIRRORED = Object.freeze([
  "--sidebar-background-color",
  "--sidebar-text-color",
  "--sval-window-color",
  "--sval-surface-dark",
  "--sval-surface",
  "--sval-text",
  "--sval-muted",
  "--sval-accent",
  "--sval-focus",
  "--sval-wash",
  "--sval-wash-strong",
  "--sval-pill-bg",
  "--sval-pill-border",
  "--sval-tint-selected",
  "--sval-tint-selected-hover",
  "--sval-popup-bg",
  "--sval-popup-image",
  "--sval-menu-bg",
  "--sval-menu-ink",
  "--sval-menu-edge",
  "--sval-menu-shadow",
  "--panel-background-color",
  "--panel-text-color",
  "--panel-border-color",
  // Firefox's design tokens, which `sval-menu.css` lays a menu out with.
  "--space-xxsmall",
  "--space-xsmall",
  "--space-small",
  "--space-xlarge",
  "--icon-size",
  "--size-item-small",
  "--font-weight-bold",
  "--font-weight-semibold",
  "--focus-outline-color",
  "--focus-outline-width",
  "--color-accent-primary",
  "--panel-border-radius",
  "--panel-box-shadow",
  "--panel-box-shadow-margin",
  "--panel-padding",
  "--panel-separator-padding",
  "--panel-menuitem-padding",
  "--panel-menuitem-margin",
  "--panel-menuitem-border-radius",
  "--panel-subview-body-padding",
  "--panel-subview-body-padding-block",
]);

/** The window's attributes `sval-menu.css` and the page's sheet key on. */
const MIRRORED_ATTRIBUTES = Object.freeze([
  "data-sval-tint",
  "data-sval-ink",
  "data-sval-agent",
  "privatebrowsingmode",
]);

/** Where Group By's choices are kept, as Firefox kept its sidebar's view. */
const STORE = Object.freeze({ id: "sval-history-panel" });

/** How long typing pauses before a search, as the sidebar's search waited. */
const SEARCH_DELAY_MS = 500;

/** How long the list waits after a change in Places before reading it. */
const REFRESH_DELAY_MS = 250;

const NHQO = Ci.nsINavHistoryQueryOptions;

/**
 * The type a History row's drag carries, which says nothing: what is
 * dragged is this process's own record (`SvalPanelDrag.pageDragStarted`).
 */
const HISTORY_DRAG_TYPE = "application/x-sval-history-row";

/**
 * The formats a row's time is written in, made once for a listing.
 *
 * @returns {{time: object, dateTime: object}}
 */
function timeFormats() {
  return {
    time: new Services.intl.DateTimeFormat(undefined, { timeStyle: "short" }),
    dateTime: new Services.intl.DateTimeFormat(undefined, {
      dateStyle: "short",
      timeStyle: "short",
    }),
  };
}

/**
 * When a page was visited or a tab archived, as Places' own date column
 * wrote it: the time alone today, the date and time before.
 *
 * @param {number} ms Milliseconds since the epoch.
 * @param {{time: object, dateTime: object}} formats
 * @returns {string}
 */
export function rowTime(ms, formats) {
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  return (ms >= today.getTime() ? formats.time : formats.dateTime).format(ms);
}

/**
 * The day headers Places gives History (`nsNavHistory::GetDateQuery`),
 * with their ranges, for the Archive's tabs: Today, Yesterday, Last 7 days
 * once anything is older than yesterday, This month once anything is older
 * than a week, each of the five months before, and Older than 6 months. As
 * in History, Last 7 days and This month hold Today's and Yesterday's too.
 *
 * @param {Date} now
 * @returns {Array<{title: string, begin: number, end: number,
 *   shownFrom: number, shownTo: number}>} In milliseconds. A header shows
 *   when anything falls between `shownFrom` and `shownTo`, and holds what
 *   falls between `begin` and `end`. What is later than now counts as
 *   today's.
 */
export function dayRanges(now) {
  const bundle = Services.strings.createBundle(
    "chrome://places/locale/places.properties"
  );
  const day = offset => {
    const at = new Date(now);
    at.setHours(0, 0, 0, 0);
    at.setDate(at.getDate() + offset);
    return at.getTime();
  };
  const month = offset => {
    const at = new Date(now.getFullYear(), now.getMonth() + offset, 1);
    return at.getTime();
  };
  // A tab another device archived while its clock ran ahead counts as
  // today's, which Places' own ranges, ending tomorrow, would leave out.
  const tomorrow = Infinity;
  const ranges = [
    {
      title: bundle.GetStringFromName("finduri-AgeInDays-is-0"),
      begin: day(0),
      end: tomorrow,
    },
    {
      title: bundle.GetStringFromName("finduri-AgeInDays-is-1"),
      begin: day(-1),
      end: day(0),
    },
    {
      title: bundle.formatStringFromName("finduri-AgeInDays-last-is", [7]),
      begin: day(-7),
      end: tomorrow,
      shownFrom: day(-7),
      shownTo: day(-1),
    },
    {
      title: bundle.GetStringFromName("finduri-AgeInMonths-is-0"),
      begin: month(0),
      end: tomorrow,
      shownFrom: month(0),
      shownTo: day(-7),
    },
  ];
  const monthName = new Services.intl.DateTimeFormat(undefined, {
    month: "long",
  });
  const monthYear = new Services.intl.DateTimeFormat(undefined, {
    month: "long",
    year: "numeric",
  });
  for (let back = 1; back <= 5; back++) {
    const begin = month(-back);
    const year = new Date(begin).getFullYear();
    ranges.push({
      title: (year < now.getFullYear() ? monthYear : monthName).format(begin),
      begin,
      end: month(1 - back),
    });
  }
  ranges.push({
    title: bundle.formatStringFromName("finduri-AgeInMonths-isgreater", [6]),
    begin: 0,
    end: month(-5),
  });
  return ranges.map(range => ({
    shownFrom: range.begin,
    shownTo: range.end,
    ...range,
  }));
}

/**
 * The query History lists: the page's search, the Workspace's pages, and
 * the grouping and order chosen, as Firefox's sidebar asked Places for them
 * (`searchHistory`). A search lists its matches without headers.
 *
 * @param {object} view
 * @param {string} view.term
 * @param {?string} view.workspace Null for every Workspace.
 * @param {string} view.groupBy One of {@link GROUPINGS}.
 * @param {string} view.sort One of {@link SORTS}.
 * @returns {{query: nsINavHistoryQuery, options: nsINavHistoryQueryOptions}}
 */
export function historyQuery({ term, workspace, groupBy, sort }) {
  const places = lazy.PlacesUtils.history;
  const query = places.getNewQuery();
  const options = places.getNewQueryOptions();
  query.svalWorkspace = workspace;
  const order =
    sort === "visited"
      ? NHQO.SORT_BY_VISITCOUNT_DESCENDING
      : NHQO.SORT_BY_DATE_DESCENDING;
  options.sortingMode = order;
  if (term) {
    query.searchTerms = term;
    options.resultType = NHQO.RESULTS_AS_URI;
    options.includeHidden = true;
    return { query, options };
  }
  switch (groupBy) {
    case "site":
      options.resultType = NHQO.RESULTS_AS_SITE_QUERY;
      break;
    case "dateSite":
      options.resultType = NHQO.RESULTS_AS_DATE_SITE_QUERY;
      break;
    case "none":
      options.resultType = NHQO.RESULTS_AS_URI;
      break;
    default:
      options.resultType = NHQO.RESULTS_AS_DATE_QUERY;
  }
  return { query, options };
}

/**
 * Counts the pages under a header's Places container, and finds its newest,
 * off the main thread.
 *
 * @param {nsINavHistoryQueryResultNode} node
 * @returns {Promise<{count: number, newest: ?string}>}
 */
function measureContainer(node) {
  const places = lazy.PlacesUtils.history;
  const container = lazy.PlacesUtils.asQuery(node);
  const options = container.queryOptions.clone();
  options.resultType = NHQO.RESULTS_AS_URI;
  options.sortingMode = NHQO.SORT_BY_DATE_DESCENDING;
  options.maxResults = 0;
  return new Promise((resolve, reject) => {
    let count = 0;
    let newest = null;
    places.asyncExecuteLegacyQuery(container.query, options, {
      handleResult(results) {
        for (let row; (row = results.getNextRow()); ) {
          count++;
          newest ??= row.getResultByName("url");
        }
      },
      handleError(error) {
        reject(new Error(`a header's pages did not load: ${error.result}`));
      },
      handleCompletion() {
        resolve({ count, newest });
      },
    });
  });
}

/**
 * An archived tab's row.
 *
 * @param {object} entry As `SvalArchive.entries` lists it.
 * @param {number} depth
 * @param {string} parentKey
 * @returns {object}
 */
function archivedRow(entry, depth, parentKey) {
  return {
    type: "archived",
    key: `${parentKey}a:${entry.id}`,
    url: entry.url ?? "",
    title: entry.title || entry.url || "",
    time: entry.closedAt,
    entry,
    depth,
  };
}

/**
 * A closed tab's row.
 *
 * @param {object} entry As `SvalHistorySidebar.closedTabs` lists it.
 * @returns {object}
 */
function closedRow(entry) {
  return {
    type: "closed",
    key: `c:${entry.closedId}`,
    url: entry.url,
    title: entry.title,
    time: entry.closedAt,
    text: entry.text,
    entry,
    depth: 0,
  };
}

/**
 * Archived tabs by site, as Places groups pages by site: by the address's
 * host, and an address with none under Places' own name for local files.
 *
 * @param {object[]} entries Newest first.
 * @returns {Map<string, object[]>} each site's, newest site first.
 */
function bySite(entries) {
  const local = Services.strings
    .createBundle("chrome://places/locale/places.properties")
    .GetStringFromName("localhost");
  const sites = new Map();
  for (const entry of entries) {
    let host = "";
    try {
      host = new URL(entry.url ?? "").host;
    } catch {
      // An entry with no address has no host.
    }
    const site = host || local;
    if (!sites.has(site)) {
      sites.set(site, []);
    }
    sites.get(site).push(entry);
  }
  return sites;
}

/**
 * A Workspace's chip (`SvalLauncherRows.chipElement`), which names its
 * Workspace in its tooltip too: a narrow row shows the chip without its
 * name (`history-panel.css`).
 *
 * @param {object} data As `chipElement` takes it.
 * @returns {Element}
 */
function chip(data) {
  const el = lazy.chipElement(document, data);
  el.title = data.name;
  return el;
}

/**
 * Whether a Places date container is Today's: its range starts at today's
 * midnight or later.
 *
 * @param {nsINavHistoryQueryResultNode} node
 * @returns {boolean}
 */
function isToday(node) {
  const midnight = new Date();
  midnight.setHours(0, 0, 0, 0);
  const begin = lazy.PlacesUtils.asQuery(node).query.absoluteBeginTime;
  return begin >= midnight.getTime() * 1000;
}

/**
 * `sval-history-panel`: the panel's one element, drawn in the page's light
 * DOM so the page's sheet and `SvalMenu`'s popups reach every part.
 */
export class SvalHistoryPanel extends MozLitElement {
  static properties = {
    list: { type: String, state: true },
    scope: { type: String, state: true },
    groupBy: { type: String, state: true },
    sort: { type: String, state: true },
    term: { type: String, state: true },
  };

  /** Whether the window is private: History alone, every Workspace's. */
  #private = lazy.PrivateBrowsingUtils.isWindowPrivate(win);

  /** The Workspace the window shows, which "This Workspace" lists. */
  #shownWorkspace = lazy.SvalWindowWorkspace.of(win).id;

  /** History's Places result, open while it is listed. */
  #result = null;

  /** The top level of the list showing: headers and rows. */
  #items = [];

  /** The archive's entries, newest first. */
  #entries = [];

  /**
   * By address, the latest tab of a page closed or archived in the scope,
   * which All marks the page's row with: `{ type, entry }`.
   */
  #marks = new Map();

  /** Whether the list showing has been read once. */
  #loaded = false;

  /** The keys of the headers open, and the groupings Today was opened in. */
  #open = new Set();
  #todaySeeded = new Set();

  /**
   * Each header's count and icon, by key, shown until a reread of the list
   * counts it again, and the reread each header element was counted for.
   */
  #measures = new Map();
  #reads = 0;

  /** The Workspace of each page's latest visit, by `url\ntime`. */
  #latest = new Map();

  /** The key of the row the keyboard is on. */
  #current = null;

  #formats = timeFormats();
  #searchTimer = null;
  #refreshTimer = null;
  #observer = null;
  #menu = null;
  #groupMenu = null;

  /** What follows a row's drag over the window's page (`SvalTabDragOut`). */
  #dragOut = null;
  #cleanups = [];

  constructor() {
    super();
    this.list = "history";
    this.scope = this.#private ? "all" : "here";
    this.groupBy = this.#stored("groupBy", GROUPINGS, "date");
    this.sort = this.#stored("sort", SORTS, "recent");
    this.term = "";
  }

  createRenderRoot() {
    return this;
  }

  connectedCallback() {
    super.connectedCallback();
    this.#mirrorWindow();
    if (!this.#private && lazy.SvalHistorySidebar.takeArchivedWish(win)) {
      this.list = "archived";
    }
    this.#observer = new IntersectionObserver(entries => this.#onSeen(entries));
    this.#listen();
    this.#reload();
  }

  disconnectedCallback() {
    super.disconnectedCallback();
    this.#stop();
  }

  /**
   * Drops the panel's listeners and timers. The sidebar unloads the page
   * without disconnecting the element, and an observer left registered
   * would wake a page with no window to run in.
   */
  #stop() {
    for (const cleanup of this.#cleanups.splice(0)) {
      cleanup();
    }
    this.#observer?.disconnect();
    this.#closeResult();
    clearTimeout(this.#searchTimer);
    clearTimeout(this.#refreshTimer);
  }

  // ------------------------------------------------------------ public

  /**
   * Shows a list: "history", "closed", "archived" or "typed". A private
   * window has only "history".
   *
   * @param {string} list
   */
  showList(list) {
    if (this.#private || list === this.list) {
      return;
    }
    this.list = list;
    this.#current = null;
    this.#reload();
  }

  /** The search field, which `SvalSidebarFocused` focuses. */
  get searchField() {
    return this.querySelector("#sval-history-search");
  }

  /** The list's rows as drawn, for a reader and a test. */
  get rows() {
    return this.#flatten();
  }

  // ------------------------------------------------------------ the window

  /**
   * Gives the page the window's colours and the attributes its sheets key
   * on, now and each time they change.
   */
  #mirrorWindow() {
    const root = win.document.documentElement;
    const sheet = new CSSStyleSheet();
    document.adoptedStyleSheets = [...document.adoptedStyleSheets, sheet];
    const copy = () => {
      const style = win.getComputedStyle(root);
      const declarations = MIRRORED.map(property => {
        const value = style.getPropertyValue(property).trim();
        return value ? `${property}: ${value};` : "";
      }).join(" ");
      sheet.replaceSync(
        `:root { color-scheme: ${style.colorScheme}; ${declarations} }`
      );
      for (const attribute of MIRRORED_ATTRIBUTES) {
        const value = root.getAttribute(attribute);
        if (value === null) {
          document.documentElement.removeAttribute(attribute);
        } else {
          document.documentElement.setAttribute(attribute, value);
        }
      }
    };
    copy();
    const mutations = new win.MutationObserver(copy);
    mutations.observe(root, { attributes: true });
    const scheme = window.matchMedia("(prefers-color-scheme: dark)");
    scheme.addEventListener("change", copy);
    this.#cleanups.push(() => {
      mutations.disconnect();
      scheme.removeEventListener("change", copy);
    });
  }

  /** Listens for what changes a list: Places, the Archive, the Workspace. */
  #listen() {
    const unload = () => this.#stop();
    window.addEventListener("unload", unload, { once: true });
    this.#cleanups.push(() => window.removeEventListener("unload", unload));
    const refresh = () => this.#refreshSoon();
    const placesEvents = [
      "page-visited",
      "page-removed",
      "history-cleared",
      "page-title-changed",
    ];
    // A visit's Workspace changed where no Places event says so.
    const purged = () => {
      this.#latest.clear();
      this.#refreshSoon();
    };
    PlacesObservers.addListener(placesEvents, refresh);
    PlacesObservers.addListener(["purge-caches"], purged);
    const archived = () => {
      if (this.list === "archived" || this.list === "history") {
        this.#refreshSoon();
      }
    };
    Services.obs.addObserver(archived, lazy.ARCHIVE_CHANGED_TOPIC);
    const closedChanged = () => {
      if (this.list !== "archived") {
        this.#refreshSoon();
      }
    };
    Services.obs.addObserver(closedChanged, CLOSED_CHANGED_TOPIC);
    const shown = subject => {
      if (subject !== win) {
        // Another window's Workspace is renamed or recoloured as it shows
        // one: the chips redraw.
        this.requestUpdate();
        return;
      }
      const now = lazy.SvalWindowWorkspace.of(win).id;
      if (now === this.#shownWorkspace) {
        this.requestUpdate();
        return;
      }
      // Each Workspace the window comes to show starts on its own.
      this.#shownWorkspace = now;
      this.scope = this.#private ? "all" : "here";
      this.#reload();
    };
    Services.obs.addObserver(shown, lazy.WINDOW_WORKSPACE_TOPIC);
    // The day headers are Places' words and the times are written in the
    // app's language, both made as a list is read.
    onLanguageChange(window, () => {
      // Nothing is left to draw into once the panel has stopped.
      if (this.#cleanups.length) {
        this.#formats = timeFormats();
        this.#reload();
      }
    });
    const focused = () => this.searchField?.focus();
    window.addEventListener("SvalSidebarFocused", focused);
    this.#cleanups.push(() => {
      PlacesObservers.removeListener(placesEvents, refresh);
      PlacesObservers.removeListener(["purge-caches"], purged);
      Services.obs.removeObserver(archived, lazy.ARCHIVE_CHANGED_TOPIC);
      Services.obs.removeObserver(closedChanged, CLOSED_CHANGED_TOPIC);
      Services.obs.removeObserver(shown, lazy.WINDOW_WORKSPACE_TOPIC);
      window.removeEventListener("SvalSidebarFocused", focused);
    });
  }

  // ------------------------------------------------------------ choices

  /**
   * A Group By choice kept from before, or `fallback`.
   *
   * @param {string} field
   * @param {object[]} choices
   * @param {string} fallback
   * @returns {string}
   */
  #stored(field, choices, fallback) {
    const value = Services.xulStore.getValue(lazy.PANEL_URL, STORE.id, field);
    return choices.some(choice => choice.value === value) ? value : fallback;
  }

  /**
   * @param {string} field
   * @param {string} value
   */
  #store(field, value) {
    Services.xulStore.setValue(lazy.PANEL_URL, STORE.id, field, value);
  }

  #onListChange(event) {
    this.showList(event.target.value);
  }

  #onScopeChange(event) {
    this.scope = event.target.value;
    this.#reload();
  }

  #onSearch(event) {
    clearTimeout(this.#searchTimer);
    const term = event.target.value.trim();
    this.#searchTimer = setTimeout(() => {
      if (term !== this.term) {
        this.term = term;
        this.#current = null;
        this.#reload();
      }
    }, SEARCH_DELAY_MS);
  }

  #onSearchKey(event) {
    if (event.key !== "ArrowDown") {
      return;
    }
    const rows = this.#flatten();
    if (!rows.length) {
      return;
    }
    event.preventDefault();
    this.#focusRow(
      rows.find(row => row.key === this.#current)?.key ?? rows[0].key
    );
  }

  /**
   * Opens Group By's menu under its button.
   *
   * @param {MouseEvent} event
   */
  #openGroupBy(event) {
    const button = event.currentTarget;
    this.#groupMenu ??= lazy.SvalMenu.create(document, {
      name: "sval-history-group-by-menu",
      build: () => [
        ...GROUPINGS.map(choice => ({
          id: `group-${choice.value}`,
          label: choice.label,
          type: "radio",
          checked: this.groupBy === choice.value,
          attributes: { name: "sval-history-group" },
          data: { groupBy: choice.value },
        })),
        "separator",
        ...SORTS.map(choice => ({
          id: `sort-${choice.value}`,
          label: choice.label,
          type: "radio",
          // An archived tab has no visits to count, so Archived Tabs lists
          // the newest first whatever History is sorted by.
          disabled: this.list === "archived" && choice.value === "visited",
          checked:
            this.list === "archived"
              ? choice.value === "recent"
              : this.sort === choice.value,
          attributes: { name: "sval-history-sort" },
          data: { sort: choice.value },
        })),
      ],
      onCommand: (id, data) => {
        if (data.groupBy && data.groupBy !== this.groupBy) {
          this.groupBy = data.groupBy;
          this.#store("groupBy", data.groupBy);
          this.#current = null;
          this.#reload();
        } else if (data.sort && data.sort !== this.sort) {
          this.sort = data.sort;
          this.#store("sort", data.sort);
          this.#reload();
        }
      },
      onShowing: () => button.setAttribute("aria-expanded", "true"),
      onHidden: () => button.setAttribute("aria-expanded", "false"),
    });
    this.#groupMenu.openFrom(button, "after_end");
  }

  // ------------------------------------------------------------ reading

  /** The Workspace "This Workspace" lists, or null for every one. */
  get #workspace() {
    return this.scope === "all" ? null : this.#shownWorkspace;
  }

  /** Whether Closed or Drafts is showing: closed tabs, ungrouped. */
  get #showsClosed() {
    return this.list === "closed" || this.list === "typed";
  }

  /** The scope's closed tabs, the latest first. */
  #closedEntries() {
    return lazy.SvalHistorySidebar.closedTabs(win, {
      workspace: this.#workspace,
    });
  }

  /**
   * Reads which pages All marks: the scope's closed tabs, then its archived
   * ones. A private window keeps neither.
   */
  async #loadMarks() {
    if (this.#private) {
      return;
    }
    const marks = new Map();
    for (const entry of this.#closedEntries()) {
      if (!marks.has(entry.url)) {
        marks.set(entry.url, { type: "closed", entry });
      }
    }
    const archive = lazy.SvalArchive.instance;
    const entries = archive?.ready ? await archive.entries() : [];
    const workspace = this.#workspace;
    for (const entry of entries) {
      if (
        entry.url &&
        !entry.refused &&
        (!workspace || entry.peek || entry.workspace === workspace) &&
        !marks.has(entry.url)
      ) {
        marks.set(entry.url, { type: "archived", entry });
      }
    }
    if (this.list === "history") {
      this.#marks = marks;
      this.requestUpdate();
    }
  }

  /** Reads the list showing again, keeping the headers open. */
  #reload() {
    clearTimeout(this.#refreshTimer);
    this.#reads++;
    if (this.#showsClosed) {
      this.#closeResult();
      try {
        this.#loadClosed();
      } catch (err) {
        lazy.SvalLog.warn(
          `history: closed tabs did not load: ${lazy.SvalLog.errorName(err)}`
        );
      }
    } else if (this.list === "archived") {
      this.#closeResult();
      this.#loadArchived().catch(err =>
        lazy.SvalLog.warn(
          `history: the Archive did not load: ${lazy.SvalLog.errorName(err)}`
        )
      );
    } else {
      try {
        this.#loadHistory();
      } catch (err) {
        lazy.SvalLog.warn(
          `history: history did not load: ${lazy.SvalLog.errorName(err)}`
        );
      }
    }
  }

  #refreshSoon() {
    clearTimeout(this.#refreshTimer);
    this.#refreshTimer = setTimeout(() => this.#reload(), REFRESH_DELAY_MS);
  }

  #closeResult() {
    if (this.#result) {
      this.#result.root.containerOpen = false;
      this.#result = null;
    }
  }

  #loadHistory() {
    this.#closeResult();
    const { query, options } = historyQuery({
      term: this.term,
      workspace: this.#workspace,
      groupBy: this.groupBy,
      sort: this.sort,
    });
    this.#result = lazy.PlacesUtils.history.executeQuery(query, options);
    const root = this.#result.root;
    root.containerOpen = true;
    // Today opens the first time a grouping lists it, so a Today that comes
    // into the list later, as a scope's change brings it, opens too.
    const seed = !this.term && !this.#todaySeeded.has(this.groupBy);
    this.#items = this.#itemsOf(root, 0, "", seed);
    if (seed && this.#items.some(item => this.#open.has(item.key))) {
      this.#todaySeeded.add(this.groupBy);
    }
    this.#loaded = true;
    this.requestUpdate();
    this.#loadMarks().catch(err =>
      lazy.SvalLog.warn(
        `history: closed and archived tabs did not load: ${lazy.SvalLog.errorName(err)}`
      )
    );
  }

  /**
   * The rows of a Places container: a header for each container in it, and
   * a page for each address. A header open is read at once.
   *
   * @param {nsINavHistoryContainerResultNode} container
   * @param {number} depth
   * @param {string} parentKey
   * @param {boolean} seed Whether Today opens, as it does first.
   * @returns {object[]}
   */
  #itemsOf(container, depth, parentKey, seed) {
    const items = [];
    const { PlacesUtils } = lazy;
    for (let i = 0; i < container.childCount; i++) {
      const node = container.getChild(i);
      if (PlacesUtils.nodeIsContainer(node)) {
        const site = PlacesUtils.nodeIsHost(node);
        const key = `${parentKey}${site ? "s" : "d"}:${node.title}`;
        if (seed && !site && depth === 0 && isToday(node)) {
          this.#open.add(key);
        }
        const header = {
          type: "header",
          kind: site ? "site" : "day",
          key,
          title: node.title,
          depth,
          node,
          children: null,
        };
        if (this.#open.has(key)) {
          this.#openNode(header);
        }
        items.push(header);
      } else if (PlacesUtils.nodeIsURI(node)) {
        items.push({
          type: "page",
          key: `${parentKey}p:${node.uri}`,
          url: node.uri,
          title: node.title || node.uri,
          time: node.time / 1000,
          node,
          depth,
        });
      }
    }
    return items;
  }

  /** @param {object} header A History header whose node is to be read. */
  #openNode(header) {
    const container = lazy.PlacesUtils.asContainer(header.node);
    container.containerOpen = true;
    header.children = this.#itemsOf(
      container,
      header.depth + 1,
      `${header.key}/`,
      false
    );
  }

  async #loadArchived() {
    const archive = lazy.SvalArchive.instance;
    this.#entries = archive?.ready ? await archive.entries() : [];
    if (this.list !== "archived") {
      return;
    }
    const term = this.term.toLowerCase();
    const workspace = this.#workspace;
    const listed = this.#entries.filter(
      entry =>
        (!term ||
          (entry.title ?? "").toLowerCase().includes(term) ||
          (entry.url ?? "").toLowerCase().includes(term)) &&
        // A Peek's page is in no Workspace, as a page visited in none is
        // listed in every Workspace's History.
        (!workspace || entry.peek || entry.workspace === workspace)
    );
    if (term) {
      this.#items = listed.map(entry => archivedRow(entry, 0, ""));
    } else {
      const seedKey = `archived:${this.groupBy}`;
      this.#items = this.#archivedItems(
        listed,
        0,
        "",
        this.groupBy,
        !this.#todaySeeded.has(seedKey)
      );
      if (this.#items.some(item => this.#open.has(item.key))) {
        this.#todaySeeded.add(seedKey);
      }
    }
    this.#loaded = true;
    this.requestUpdate();
  }

  #loadClosed() {
    const term = this.term.toLowerCase();
    const typedOnly = this.list === "typed";
    this.#items = this.#closedEntries()
      .filter(
        entry =>
          (!typedOnly || entry.text) &&
          (!term ||
            entry.title.toLowerCase().includes(term) ||
            entry.url.toLowerCase().includes(term) ||
            entry.text.toLowerCase().includes(term))
      )
      .map(closedRow);
    this.#loaded = true;
    this.requestUpdate();
  }

  /**
   * The rows of archived tabs grouped by `groupBy`, as History groups its
   * pages: under Places' day headers, under a header for each site, newest
   * site first, under days then sites, or with no headers. A header open
   * is read at once.
   *
   * @param {object[]} entries Newest first.
   * @param {number} depth
   * @param {string} parentKey
   * @param {string} groupBy One of {@link GROUPINGS}.
   * @param {boolean} seed Whether Today opens, as it does first.
   * @returns {object[]}
   */
  #archivedItems(entries, depth, parentKey, groupBy, seed) {
    const header = (kind, title, inside, inner) => {
      const key = `${parentKey}${kind === "site" ? "s" : "d"}:${title}`;
      const newest = inside[0];
      this.#measures.set(key, {
        count: inside.length,
        icon:
          kind === "site"
            ? newest.icon || (newest.url ? `page-icon:${newest.url}` : null)
            : null,
      });
      const item = {
        type: "header",
        kind,
        key,
        title,
        depth,
        entries: inside,
        inner,
        children: null,
      };
      if (this.#open.has(key)) {
        item.children = this.#archivedItems(
          inside,
          depth + 1,
          `${key}/`,
          inner,
          false
        );
      }
      return item;
    };
    switch (groupBy) {
      case "site":
        return [...bySite(entries)].map(([site, inside]) =>
          header("site", site, inside, "none")
        );
      case "date":
      case "dateSite": {
        const items = [];
        dayRanges(new Date()).forEach((range, index) => {
          if (
            !entries.some(
              entry =>
                entry.closedAt >= range.shownFrom &&
                entry.closedAt < range.shownTo
            )
          ) {
            return;
          }
          if (seed && index === 0) {
            this.#open.add(`${parentKey}d:${range.title}`);
          }
          items.push(
            header(
              "day",
              range.title,
              entries.filter(
                entry =>
                  entry.closedAt >= range.begin && entry.closedAt < range.end
              ),
              groupBy === "dateSite" ? "site" : "none"
            )
          );
        });
        return items;
      }
      default:
        return entries.map(entry => archivedRow(entry, depth, parentKey));
    }
  }

  // ------------------------------------------------------------ headers

  /**
   * Opens or closes a header.
   *
   * @param {object} header
   * @param {boolean} opens
   */
  #setOpen(header, opens) {
    if (opens === this.#open.has(header.key)) {
      return;
    }
    if (opens) {
      this.#open.add(header.key);
      if (header.node) {
        this.#openNode(header);
      } else {
        header.children = this.#archivedItems(
          header.entries,
          header.depth + 1,
          `${header.key}/`,
          header.inner,
          false
        );
      }
    } else {
      this.#open.delete(header.key);
      if (header.node) {
        lazy.PlacesUtils.asContainer(header.node).containerOpen = false;
      }
      header.children = null;
      // The keyboard's row, inside, moves to the header.
      if (this.#current?.startsWith(`${header.key}/`)) {
        this.#current = header.key;
      }
    }
    this.requestUpdate();
  }

  /**
   * Counts a header's pages and finds its site's icon as it comes into
   * view, once for each time its list is read.
   *
   * @param {IntersectionObserverEntry[]} entries
   */
  #onSeen(entries) {
    for (const { target, isIntersecting } of entries) {
      if (!isIntersecting) {
        continue;
      }
      this.#observer.unobserve(target);
      const header = this.#flatten().find(
        row => row.key === target.dataset.key
      );
      if (!header?.node || header.measuring) {
        continue;
      }
      header.measuring = true;
      measureContainer(header.node)
        .then(({ count, newest }) => {
          this.#measures.set(header.key, {
            count,
            icon: newest ? `page-icon:${newest}` : null,
          });
          this.requestUpdate();
        })
        .catch(err =>
          lazy.SvalLog.warn(`history: ${lazy.SvalLog.errorName(err)}`)
        );
    }
  }

  // ------------------------------------------------------------ chips

  /**
   * The chip of the Workspace a row's page was last visited in, or an
   * archived tab came from, under All Workspaces; null otherwise, and for a
   * page visited in none.
   *
   * @param {object} row
   * @returns {?Element}
   */
  #chipFor(row) {
    if (this.scope !== "all" || this.#private) {
      return null;
    }
    if (row.type === "closed") {
      return row.entry.workspace
        ? chip(lazy.workspaceChip(win, row.entry.workspace))
        : null;
    }
    if (row.type === "archived") {
      return row.entry.peek
        ? chip({
            name: text("history-peek-chip"),
            color: null,
            emoji: null,
            agent: false,
          })
        : chip(lazy.workspaceChip(win, row.entry.workspace));
    }
    const id = this.#latestOf(row);
    return id ? chip(lazy.workspaceChip(win, id)) : null;
  }

  /**
   * The Workspace of a page's latest visit, asked of Places off the main
   * thread: undefined until it answers.
   *
   * @param {object} row A page's row.
   * @returns {?string|undefined}
   */
  #latestOf(row) {
    const key = `${row.url}\n${row.time}`;
    if (!this.#latest.has(key)) {
      this.#latest.set(key, undefined);
      lazy.SvalVisitWorkspaces.latestOf(row.url)
        .then(id => {
          this.#latest.set(key, id);
          if (id) {
            this.requestUpdate();
          }
        })
        .catch(err =>
          lazy.SvalLog.warn(
            `history: a page's workspace: ${lazy.SvalLog.errorName(err)}`
          )
        );
    }
    return this.#latest.get(key);
  }

  // ------------------------------------------------------------ the keyboard

  /**
   * The rows drawn, top to bottom: each header, and inside an open one its
   * rows.
   *
   * @returns {object[]}
   */
  #flatten() {
    const rows = [];
    const walk = (items, holder) => {
      for (const item of items) {
        item.parent = holder;
        rows.push(item);
        if (item.type === "header" && item.children) {
          walk(item.children, item);
        }
      }
    };
    walk(this.#items, null);
    return rows;
  }

  /** @param {string} key */
  #focusRow(key) {
    this.#current = key;
    this.requestUpdate();
    this.updateComplete.then(() => {
      this.querySelector(
        `.sval-history-row[data-key="${CSS.escape(key)}"]`
      )?.focus();
    });
  }

  #onListKey(event) {
    const rows = this.#flatten();
    const index = rows.findIndex(row => row.key === this.#current);
    const row = rows[index];
    if (!row) {
      return;
    }
    const isHeader = row.type === "header";
    const isOpen = isHeader && this.#open.has(row.key);
    let next = null;
    switch (event.key) {
      case "ArrowDown":
        next = rows[index + 1];
        break;
      case "ArrowUp":
        next = rows[index - 1];
        if (!next) {
          event.preventDefault();
          this.searchField?.focus();
          return;
        }
        break;
      case "Home":
        next = rows[0];
        break;
      case "End":
        next = rows.at(-1);
        break;
      case "ArrowRight":
        if (isHeader && !isOpen) {
          this.#setOpen(row, true);
        } else if (isHeader && row.children?.length) {
          next = row.children[0];
        }
        break;
      case "ArrowLeft":
        if (isOpen) {
          this.#setOpen(row, false);
        } else if (row.parent) {
          next = row.parent;
        }
        break;
      case "Enter":
        if (isHeader) {
          this.#setOpen(row, !isOpen);
        } else {
          this.#activate(row, event);
        }
        break;
      case "ContextMenu":
        if (!isHeader) {
          this.#openRowMenu(row, null, event.target);
        }
        break;
      default:
        return;
    }
    event.preventDefault();
    if (next) {
      this.#focusRow(next.key);
    }
  }

  // ------------------------------------------------------------ a row

  /**
   * The closed or archived tab a row reopens: a closed tab's, an archived
   * tab's, or the one its page is marked with. Null for an unmarked page.
   *
   * @param {object} row
   * @returns {?{type: string, entry: object}}
   */
  #tabOf(row) {
    if (row.type === "closed" || row.type === "archived") {
      return { type: row.type, entry: row.entry };
    }
    return row.type === "page" ? (this.#marks.get(row.url) ?? null) : null;
  }

  /**
   * Reopens the tab a row holds in its Workspace: a closed tab
   * (`reopenClosed`) or an archived one (`restoreToItsWorkspace`). An unmarked
   * page opens as Firefox's sidebar opened it, by its click's modifiers
   * (`PlacesUIUtils.openNodeWithEvent`).
   *
   * @param {object} row
   * @param {Event} event
   */
  #activate(row, event) {
    const tab = this.#tabOf(row);
    if (tab?.type === "closed") {
      lazy.SvalHistorySidebar.reopenClosed(win, tab.entry.closedId);
    } else if (tab?.type === "archived") {
      lazy.SvalHistorySidebar.restoreToItsWorkspace(win, tab.entry);
    } else {
      lazy.PlacesUIUtils.openNodeWithEvent(row.node, event);
    }
  }

  #onRowClick(event, row) {
    // A double click acts once.
    if (event.detail > 1 || event.button === 2) {
      return;
    }
    this.#current = row.key;
    if (row.type === "header") {
      this.#setOpen(row, !this.#open.has(row.key));
      return;
    }
    this.#activate(row, event);
  }

  #onRowAuxClick(event, row) {
    if (event.button === 1 && row.type !== "header") {
      this.#activate(row, event);
    }
  }

  #onRowContextMenu(event, row) {
    event.preventDefault();
    if (row.type === "header") {
      return;
    }
    this.#current = row.key;
    this.requestUpdate();
    this.#openRowMenu(row, event, event.currentTarget);
  }

  /**
   * The Workspace a row would open in elsewhere, by "Open in <Workspace>":
   * its page's latest visit's, or the one an archived tab came from.
   *
   * @param {object} row
   * @returns {Promise<?string>}
   */
  async #workspaceOf(row) {
    if (row.type === "closed") {
      return null;
    }
    if (row.type === "archived") {
      return row.entry.peek ? null : row.entry.workspace;
    }
    return lazy.SvalVisitWorkspaces.latestOf(row.url);
  }

  /**
   * A row's menu (`buildRowMenu`), at the pointer or under the row.
   *
   * @param {object} row
   * @param {?MouseEvent} event
   * @param {Element} anchor
   */
  async #openRowMenu(row, event, anchor) {
    const there = await this.#workspaceOf(row).catch(() => null);
    const items = buildRowMenu(row, {
      win,
      there,
      all: this.scope === "all",
      private: this.#private,
      reopens: !!this.#tabOf(row),
    });
    this.#menu?.popup.remove();
    this.#menu = lazy.SvalMenu.create(document, {
      name: "sval-history-row-menu",
      items,
      transient: true,
      onCommand: id => this.#runMenuItem(id, row, there, anchor),
    });
    this.#menu.openAt(event, anchor);
  }

  /**
   * @param {string} id
   * @param {object} row
   * @param {?string} there
   * @param {Element} anchor
   */
  #runMenuItem(id, row, there, anchor) {
    const sidebar = lazy.SvalHistorySidebar;
    const archived = row.type === "archived";
    const fail = what => err =>
      lazy.SvalLog.warn(`history: ${what}: ${lazy.SvalLog.errorName(err)}`);
    const hintAt = anchor.isConnected ? anchor : undefined;
    if (id === lazy.MENU_IDS.reopen) {
      this.#activate(row, null);
      return;
    }
    if (row.type === "closed") {
      switch (id) {
        case lazy.MENU_IDS.copyText:
          sidebar.copyTypedText(win, row.text, hintAt);
          break;
        case lazy.MENU_IDS.copy:
          sidebar.copyAddress(win, row.url, { clean: false, anchor: hintAt });
          break;
        case lazy.MENU_IDS.delete:
          try {
            sidebar.deleteClosed(win, row.entry.closedId);
          } catch (err) {
            fail("a delete failed")(err);
          }
          break;
      }
      return;
    }
    switch (id) {
      case lazy.MENU_IDS.openHere:
        if (archived) {
          sidebar.restoreHere(win, row.entry);
        } else {
          sidebar
            .openHere(win, row.url)
            .catch(fail("opening in this Workspace failed"));
        }
        break;
      case lazy.MENU_IDS.markup:
        lazy.SvalMarkupUI.openAndEnter(win, row.url).catch(
          fail("opening in Markup failed")
        );
        break;
      case lazy.MENU_IDS.openThere:
        if (archived) {
          sidebar.restoreToItsWorkspace(win, row.entry);
        } else {
          sidebar
            .openInWorkspace(row.url, there)
            .catch(fail("opening in a Workspace failed"));
        }
        break;
      case lazy.MENU_IDS.peek:
        if (archived) {
          sidebar.restoreToPeek(row.entry);
        } else {
          sidebar.openInPeek(row.url);
        }
        break;
      case lazy.MENU_IDS.quickPeek:
        if (archived) {
          sidebar.quickPeekArchived(win, row.entry);
        } else {
          sidebar.openInQuickPeek(win, row.url);
        }
        break;
      case lazy.MENU_IDS.split:
        if (archived) {
          sidebar.splitArchived(win, row.entry);
        } else {
          sidebar.splitWithThisTab(win, row.url);
        }
        break;
      case lazy.MENU_IDS.copy:
      case lazy.MENU_IDS.copyClean:
        sidebar.copyAddress(win, row.url, {
          clean: id === lazy.MENU_IDS.copyClean,
          anchor: hintAt,
        });
        break;
      case lazy.MENU_IDS.delete:
        (archived
          ? sidebar.deleteArchived(row.entry)
          : sidebar.deletePage(row.url)
        ).catch(fail("a delete failed"));
        break;
      case lazy.MENU_IDS.forget: {
        const site = lazy.siteOf(row.url);
        if (site) {
          lazy.SvalForgetSite.confirm(win, site).catch(
            fail("forgetting a site failed")
          );
        }
        break;
      }
    }
  }

  /**
   * A row dragged, as a tab's row of the Workspace panel is dragged
   * (`SvalTabDragOut`): onto the Workspace panel it opens as a tab where it
   * is dropped (`SvalPanelDrag`), onto the page it makes a Split, and out of
   * every window it opens in a Peek. History tells this window it is the
   * drag's source, so the drag carries no address another page could
   * forge, and gives another app nothing, as a tab's drag gives it nothing.
   *
   * @param {DragEvent} event
   * @param {object} row
   */
  #onDragStart(event, row) {
    if (
      row.type === "header" ||
      row.type === "closed" ||
      !row.url ||
      row.entry?.refused
    ) {
      event.preventDefault();
      return;
    }
    const page = {
      url: row.url,
      title: row.title,
      icon: this.#iconOf(row),
      entry: row.type === "archived" ? row.entry : null,
      row: event.currentTarget,
    };
    const dt = event.dataTransfer;
    dt.setData(HISTORY_DRAG_TYPE, "");
    dt.effectAllowed = "copyMove";
    win.SvalPanel?.drag?.pageDragStarted(page);
    this.#dragOut?.end();
    this.#dragOut = lazy.SvalTabDragOut.start(win, lazy.pageSubject(win, page));
    if (this.#dragOut) {
      const { image, x, y } = this.#dragOut.dragImage;
      dt.setDragImage(image, x, y);
      // The card lands itself, as a tab's does (`SvalPanelDrag`).
      dt.mozShowFailAnimation = false;
      // The arrow over the drop that opens a Peek, as a tab's drag
      // (`SvalPanelDrag`).
      dt.mozCursor = "default";
    }
  }

  /** @param {DragEvent} event */
  #onDragEnd(event) {
    this.#dragOut?.end(event);
    this.#dragOut = null;
    win.SvalPanel?.drag?.pageDragEnded();
  }

  /**
   * @param {object} row
   * @returns {string}
   */
  #iconOf(row) {
    if (row.type === "archived" && row.entry.icon) {
      return row.entry.icon;
    }
    return row.url ? `page-icon:${row.url}` : "";
  }

  // ------------------------------------------------------------ drawing

  /** The empty state's case, or null with rows to show. */
  #emptyCase() {
    if (!this.#loaded || this.#items.length) {
      return null;
    }
    if (this.term) {
      return "matches";
    }
    if (this.#showsClosed) {
      return this.list;
    }
    if (this.list === "archived") {
      return "archived";
    }
    return this.scope === "all" ? "all" : "here";
  }

  #rowTemplate(row) {
    const current = row.key === this.#current;
    const tabIndex =
      current || (!this.#current && row === this.#flatten()[0]) ? 0 : -1;
    const common = {
      key: row.key,
      level: row.depth + 1,
      tabIndex,
      current,
    };
    if (row.type === "header") {
      return this.#headerTemplate(row, common);
    }
    return this.#pageTemplate(row, common);
  }

  #headerTemplate(row, { key, level, tabIndex, current }) {
    const isOpen = this.#open.has(key);
    const measure = this.#measures.get(key);
    const icon = row.kind === "site" ? measure?.icon : null;
    return html`<div
      class="sval-history-row sval-history-header"
      role="treeitem"
      data-key=${key}
      data-kind=${row.kind}
      aria-level=${level}
      aria-expanded=${isOpen ? "true" : "false"}
      aria-selected=${current ? "true" : "false"}
      tabindex=${tabIndex}
      style=${styleMap({ "--sval-history-depth": String(row.depth) })}
      @click=${event => this.#onRowClick(event, row)}
      @contextmenu=${event => this.#onRowContextMenu(event, row)}
      @focus=${() => this.#onRowFocus(row)}
    >
      <span class="sval-history-chevron" aria-hidden="true"></span>
      ${row.kind === "site"
        ? html`<img
            class="sval-history-icon"
            alt=""
            src=${icon ?? "chrome://global/skin/icons/defaultFavicon.svg"}
          />`
        : nothing}
      <span class="sval-history-title">${row.title}</span>
      <span class="sval-history-count"
        >${measure ? String(measure.count) : ""}</span
      >
    </div>`;
  }

  #pageTemplate(row, { key, level, tabIndex, current }) {
    const archived = row.type === "archived";
    const restored = archived && !!row.entry.restored;
    const typed = row.type === "closed" && !!row.text;
    const tab = row.type === "page" ? this.#marks.get(row.url) : null;
    const mark = tab?.type === "closed" && tab.entry.text ? "draft" : tab?.type;
    const time = rowTime(row.time, this.#formats);
    return html`<div
      class="sval-history-row sval-history-page"
      role="treeitem"
      data-key=${key}
      data-kind=${row.type}
      ?data-restored=${restored}
      ?data-typed=${typed}
      data-mark=${mark ?? nothing}
      aria-level=${level}
      aria-selected=${current ? "true" : "false"}
      tabindex=${tabIndex}
      draggable=${row.type === "closed" || (archived && row.entry.refused)
        ? "false"
        : "true"}
      title=${`${row.title}\n${row.url}`}
      style=${styleMap({ "--sval-history-depth": String(row.depth) })}
      @click=${event => this.#onRowClick(event, row)}
      @auxclick=${event => this.#onRowAuxClick(event, row)}
      @contextmenu=${event => this.#onRowContextMenu(event, row)}
      @dragstart=${event => this.#onDragStart(event, row)}
      @dragend=${this.#onDragEnd}
      @focus=${() => this.#onRowFocus(row)}
    >
      <img class="sval-history-icon" alt="" src=${this.#iconOf(row)} />
      <span class="sval-history-title">${row.title}</span>
      ${typed
        ? html`<img
            class="sval-history-typed-mark"
            alt=""
            src=${lazy.iconURL("keyboard")}
          />`
        : nothing}
      ${mark
        ? html`<span class="sval-history-mark">${MARKS[mark]}</span>`
        : nothing}
      ${this.#chipFor(row) ?? nothing}
      <span class="sval-history-time"
        >${restored ? text("history-time-restored", { time }) : time}</span
      >
    </div>`;
  }

  #onRowFocus(row) {
    if (this.#current !== row.key) {
      this.#current = row.key;
      this.requestUpdate();
    }
  }

  render() {
    const rows = this.#flatten();
    const empty = this.#emptyCase();
    const showsClosed = this.#showsClosed;
    return html`
      <div class="sval-history-head">
        <div class="sval-history-search-row">
          <sval-field
            id="sval-history-search"
            type="search"
            placeholder=${text("history-search")}
            aria-label=${text("history-search")}
            aria-controls="sval-history-list"
            @input=${this.#onSearch}
            @keydown=${this.#onSearchKey}
          ></sval-field>
          <sval-button
            id="sval-history-group-by"
            type="icon"
            icon=${lazy.iconURL("group-by")}
            aria-label=${text("history-group-by")}
            title=${text("history-group-by")}
            aria-haspopup="menu"
            aria-expanded="false"
            ?hidden=${showsClosed}
            @click=${this.#openGroupBy}
          ></sval-button>
        </div>
        ${this.#private
          ? nothing
          : html`<sval-choice
              id="sval-history-lists"
              look="segments"
              aria-label=${text("history-lists-label")}
              .value=${this.list}
              @change=${this.#onListChange}
            >
              ${LISTS.map(
                choice =>
                  html`<sval-choice-option
                    class="sval-history-segment"
                    value=${choice.value}
                    >${choice.label}</sval-choice-option
                  >`
              )}
            </sval-choice>`}
        ${this.#private
          ? nothing
          : html`<sval-choice
              id="sval-history-scope"
              look="segments"
              aria-label=${text("history-scope-label")}
              .value=${this.scope}
              @change=${this.#onScopeChange}
            >
              ${SCOPES.map(
                choice =>
                  html`<sval-choice-option
                    class="sval-history-segment"
                    value=${choice.value}
                    >${choice.label}</sval-choice-option
                  >`
              )}
            </sval-choice>`}
      </div>
      <div
        id="sval-history-list"
        role="tree"
        aria-label=${text("history-list-label")}
        ?hidden=${!!empty}
        @keydown=${this.#onListKey}
      >
        ${repeat(
          rows,
          row => row.key,
          row => this.#rowTemplate(row)
        )}
      </div>
      <div id="sval-history-empty" role="status" data-empty=${empty ?? nothing}>
        ${empty ? EMPTY[empty] : ""}
      </div>
      <div class="sval-history-foot">
        <sval-button id="sval-history-clear"
          >${text("history-clear-recent")}</sval-button
        >
      </div>
    `;
  }

  firstUpdated() {
    const clear = this.querySelector("#sval-history-clear");
    lazy.keepKeyDescribed(
      clear,
      "key_sanitize",
      () => text("history-clear-recent-tooltip"),
      win.document
    );
    clear.addEventListener("click", () =>
      win.document.getElementById("Tools:Sanitize").doCommand()
    );
    lazy.SvalHistorySidebar.alignHeader(
      win,
      getComputedStyle(this).getPropertyValue("--sval-history-inset")
    );
  }

  updated() {
    const read = String(this.#reads);
    for (const el of this.querySelectorAll(".sval-history-header")) {
      if (el.dataset.read !== read) {
        el.dataset.read = read;
        this.#observer.observe(el);
      }
    }
  }
}

/**
 * A closed tab's row's menu: reopening it, its typed text and address, and
 * taking it out of the list.
 *
 * @param {object} row
 * @returns {Array<object|string>} `SvalMenu` items.
 */
function closedRowMenu(row) {
  return [
    { id: lazy.MENU_IDS.reopen, label: text("history-menu-reopen-tab") },
    {
      id: lazy.MENU_IDS.copyText,
      label: text("history-menu-copy-typed-text"),
      hidden: !row.text,
    },
    "separator",
    {
      id: lazy.MENU_IDS.copy,
      label: text("history-menu-copy-address"),
      disabled: !row.url,
    },
    "separator",
    { id: lazy.MENU_IDS.delete, label: text("history-menu-delete-closed-tab") },
  ];
}

/**
 * A row's menu: where to open its page, its address, and taking it away.
 * On an archived tab's row each place to open it restores it there. A
 * private window offers no Peek and no Forget, and names no Workspace.
 * "Open in <Workspace>" shows only where the list holds every Workspace's
 * rows, and only for a row of a Workspace other than the window's that a
 * link can open in.
 *
 * @param {object} row
 * @param {object} context
 * @param {Window} context.win
 * @param {?string} context.there The row's Workspace.
 * @param {boolean} context.all Whether the list shows All Workspaces.
 * @param {boolean} context.private
 * @param {boolean} [context.reopens] Whether the row holds a closed or
 *   archived tab to reopen where it was.
 * @returns {Array<object|string>} `SvalMenu` items.
 */
export function buildRowMenu(
  row,
  { win: browserWin, there, all, private: priv, reopens = false }
) {
  if (row.type === "closed") {
    return closedRowMenu(row);
  }
  const elsewhere = all && lazy.opensElsewhere(browserWin, there);
  const site = lazy.siteOf(row.url);
  // An archived tab at an address no web page could open opens nowhere
  // (`SvalArchive.openWith`).
  const refused = row.type === "archived" && !!row.entry.refused;
  return [
    {
      id: lazy.MENU_IDS.reopen,
      label: text("history-menu-reopen-tab"),
      hidden: !reopens,
      disabled: refused,
    },
    {
      id: lazy.MENU_IDS.openHere,
      label: text("history-menu-open-here"),
      disabled: refused,
    },
    {
      id: lazy.MENU_IDS.openThere,
      label: elsewhere
        ? text("history-menu-open-there", {
            name: lazy.workspaceChip(browserWin, there).name,
          })
        : "",
      hidden: !elsewhere,
      disabled: refused,
    },
    {
      id: lazy.MENU_IDS.peek,
      label: text("history-menu-open-peek"),
      hidden: priv,
      disabled: refused,
    },
    {
      id: lazy.MENU_IDS.quickPeek,
      label: text("history-menu-open-quick-peek"),
      disabled: refused || !lazy.SvalHistorySidebar.canQuickPeek(browserWin),
    },
    {
      id: lazy.MENU_IDS.split,
      label: text("history-menu-split"),
      disabled: refused,
    },
    // Opens the page in this Workspace in the mode (markup spec §2). Notes
    // sync, so a private window takes none.
    {
      id: lazy.MENU_IDS.markup,
      label: text("history-menu-create-markup"),
      hidden: priv || row.type === "archived" || !lazy.takesMarkup(row.url),
    },
    "separator",
    { id: lazy.MENU_IDS.copy, label: text("history-menu-copy-address") },
    {
      id: lazy.MENU_IDS.copyClean,
      label: text("history-menu-copy-clean-address"),
    },
    "separator",
    {
      id: lazy.MENU_IDS.delete,
      label: text(
        row.type === "archived"
          ? "history-menu-delete-archived-tab"
          : "history-menu-delete-page"
      ),
    },
    {
      id: lazy.MENU_IDS.forget,
      label: text("history-menu-forget-site"),
      hidden: priv,
      disabled: !site,
    },
  ];
}

customElements.define("sval-history-panel", SvalHistoryPanel);
