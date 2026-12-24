/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Open tabs in the address bar, from every workspace (launcher spec §5, §6).
 *
 * An inactive workspace is data only (spec §10.4): its tabs are nodes of the
 * tree, not Firefox tabs, so `UrlbarProviderPlaces`' open pages and
 * `switchToTabHavingURI` cannot see them. `SvalLauncherTabs`, a provider on
 * the address bar's providers manager, lists the tree's tabs instead, read
 * from the window's tree at query time, as switch-to-tab rows carrying the
 * node: the tabs that match in the Open tabs section; with nothing typed,
 * the most recently used tabs, under Recent tabs, above Firefox's top sites
 * under Frequent sites; and in the Tabs search mode or after `%`, every tab.
 *
 * Frequent sites are `UrlbarProviderTopSites`' rows, which
 * `launcher-frequent-sites.patch` places in a group of their own. A site the
 * tree holds open as a tab is left out of them, as is a top site Firefox
 * offers as a switch to a tab, since an open tab is the way back to it.
 *
 * An open tab is never the row Enter takes: what was typed is searched for,
 * or visited when it is an address, as Firefox's address bar does (launcher
 * spec §3). The user's own tabs lead an agent's, tabs that match strongly
 * lead each, and the section's place among the others is
 * `SvalLauncherSections.ranked`'s.
 *
 * Picking a row goes through the panel's own select (`SvalPanel.goToTab`,
 * called from `launcher-enter.patch`), which changes workspace in the one
 * place a window does. Firefox's own switch-to-tab rows for
 * a page the tree holds as a tab are dropped (`launcher-tab-rows.patch`), so
 * a tab shows once. A pin's page is a real tab that no node describes, so
 * the provider lists the open pins' pages beside the tree's tabs, each with
 * the workspace picking it shows it in (`SvalPanel.workspaceOfPinPage`).
 * Where `SvalFavorites` lists a pin of this workspace, the pin's row stands
 * for its page (`SvalLauncherSections`).
 *
 * The rows follow the address bar's Open tabs setting
 * (`browser.urlbar.suggest.openpage`), which is what puts
 * `RESULT_SOURCE.TABS` among a query's sources.
 *
 * **No query, title, address or workspace name is ever logged** (Sval
 * `CONTRIBUTING.md` rule 10).
 */

import {
  UrlbarProvider,
  UrlbarUtils,
} from "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs";
import {
  fold,
  matchableUrl,
  onBoundary,
} from "moz-src:///browser/components/sval/SvalFavoritesProvider.sys.mjs";
import { agentLabelOf } from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import {
  TAB,
  appearanceOf,
  displayName,
  workspaceOfNode,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import { colorOf } from "moz-src:///browser/components/sval/SvalColor.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  workspaceIcon:
    "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
  workspaceName:
    "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  LAUNCHER_PREFS:
    "moz-src:///browser/components/sval/SvalLauncherPrefs.sys.mjs",
  launcherLimit: "moz-src:///browser/components/sval/SvalLauncherPrefs.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  pinGuidOf: "moz-src:///browser/components/sval/SvalPinTab.sys.mjs",
  pinPages: "moz-src:///browser/components/sval/SvalPinPages.sys.mjs",
  ProvidersManager:
    "moz-src:///browser/components/urlbar/UrlbarProvidersManager.sys.mjs",
  UrlbarProviderTopSites:
    "moz-src:///browser/components/urlbar/UrlbarProviderTopSites.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  UrlbarResult: "chrome://browser/content/urlbar/UrlbarResult.mjs",
  UrlbarTokenizer:
    "moz-src:///browser/components/urlbar/UrlbarTokenizer.sys.mjs",
  latestNodes: "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
  siteOf: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  refusedAddress:
    "moz-src:///browser/components/sval/SvalSyncableAddress.sys.mjs",
});

/** The Open tabs section's group, which the address bar's layout names. */
export const TABS_GROUP = "sval-tabs";

/** The group of the tabs listed while nothing is typed. */
export const RECENT_TABS_GROUP = "sval-recent-tabs";

/** How many tabs the empty address bar lists (the Launcher's design). */
export const RECENT_TABS = 5;

/** The group of the top sites listed while nothing is typed. */
export const FREQUENT_SITES_GROUP = "sval-frequent-sites";

/** How many top sites the empty address bar lists (the Launcher's design). */
export const FREQUENT_SITES = 5;

/** The Fluent file of the Launcher's strings, as `sval/<file>.ftl`. */
export const LAUNCHER_FTL = "sval/launcher.ftl";

/**
 * The tabs a window may list: every tab node with an address, or only those
 * of the window's own workspace. A tab another device wrote at an address no
 * device opens (`refusedAddress`) is never listed.
 *
 * @param {object} nodes
 * @param {object} options
 * @param {string|null} options.currentWorkspaceId
 * @param {boolean} options.onlyCurrent
 * @param {string|null} options.exclude
 * @returns {object[]} `{ nodeId, workspaceId, title, url }`
 */
function candidates(nodes, { currentWorkspaceId, onlyCurrent, exclude }) {
  const out = [];
  for (const [id, n] of Object.entries(nodes)) {
    const url = n?.content?.url;
    if (
      n?.kind !== TAB ||
      !url ||
      id === exclude ||
      lazy.refusedAddress(n.content)
    ) {
      continue;
    }
    const workspaceId = workspaceOfNode(nodes, id);
    if (!workspaceId || (onlyCurrent && workspaceId !== currentWorkspaceId)) {
      continue;
    }
    out.push({ nodeId: id, workspaceId, title: displayName(n), url });
  }
  return out;
}

/**
 * The open pins' pages, as {@link candidates} answers tabs.
 *
 * @param {Window} win
 * @param {object} shown The tab the window shows, which is left out.
 * @returns {object[]} `{ pinGuid, jar, workspaceId, title, url }`
 */
function pinCandidates(win, shown) {
  if (win.SvalPanel.inMemory) {
    return [];
  }
  const out = [];
  for (const tab of lazy.pinPages(win)) {
    const url = tab.linkedBrowser?.currentURI?.spec;
    const workspaceId =
      tab === shown ? null : win.SvalPanel.workspaceOfPinPage(tab);
    if (workspaceId && url && url !== "about:blank") {
      out.push({
        pinGuid: lazy.pinGuidOf(tab),
        jar: tab.userContextId,
        workspaceId,
        title: tab.label ?? "",
        url,
      });
    }
  }
  return out;
}

/**
 * Whether `whole`, the folded text typed, matches a row strongly: it starts
 * a word of `title`, or starts the host of `url`, with or without `www.`.
 *
 * @param {string} whole
 * @param {string} title
 * @param {string} url
 * @returns {boolean}
 */
export function matchesStrongly(whole, title, url) {
  const host = (URL.parse(url)?.host ?? "").toLowerCase();
  return (
    onBoundary(whole, title) ||
    host.startsWith(whole) ||
    host.replace(/^www\./, "").startsWith(whole)
  );
}

/**
 * The tree's open tabs that match what was typed (launcher spec §5).
 *
 * Every word typed has to start a word of the tab's title or address, as the
 * address bar matches history (`onBoundary`). Archived tabs are not open: the
 * Archive is a list of its own. The window's own workspace comes first, then
 * the most recently used.
 *
 * @param {object} nodes The tree's `nodes`.
 * @param {string} text What was typed.
 * @param {object} options
 * @param {string|null} options.currentWorkspaceId The workspace the window
 *   shows.
 * @param {(id: string) => number|null} options.lastActive When this device
 *   last looked at a node (`SvalLocalSettings.lastActive`).
 * @param {boolean} [options.onlyCurrent] Only the window's own workspace's
 *   tabs, as in a private window (launcher spec §6).
 * @param {string|null} [options.exclude] The tab the window shows.
 * @param {object[]} [options.pins] The open pins' pages, as
 *   `pinCandidates` answers them.
 * @returns {Array<{nodeId: string, workspaceId: string, title: string,
 *   url: string, strong: boolean}>} `strong` as {@link matchesStrongly}
 *   answers for the whole text.
 */
export function matchTabs(
  nodes,
  text,
  {
    currentWorkspaceId,
    lastActive,
    onlyCurrent = false,
    exclude = null,
    pins = [],
  }
) {
  const words = fold(text).split(/\s+/).filter(Boolean);
  if (!words.length) {
    return [];
  }
  const whole = words.join(" ");
  const found = [];
  for (const tab of [
    ...candidates(nodes, { currentWorkspaceId, onlyCurrent, exclude }),
    ...pins,
  ]) {
    const address = matchableUrl(tab.url);
    if (!words.every(w => onBoundary(w, tab.title) || onBoundary(w, address))) {
      continue;
    }
    found.push({ ...tab, strong: matchesStrongly(whole, tab.title, tab.url) });
  }
  return ranked(found, { currentWorkspaceId, lastActive });
}

/**
 * The most recently used tabs, for the address bar with nothing typed
 * (launcher spec §5), as a ⌃Tab list orders them, across workspaces.
 *
 * @param {object} nodes The tree's `nodes`.
 * @param {object} options
 * @param {(id: string) => number|null} options.lastActive
 * @param {string|null} [options.currentWorkspaceId]
 * @param {boolean} [options.onlyCurrent]
 * @param {string|null} [options.exclude]
 * @param {boolean} [options.onlyUsed] Leaves out the tabs `lastActive` has
 *   no time for.
 * @returns {Array<{nodeId: string, workspaceId: string, title: string,
 *   url: string, strong: boolean}>} `strong` is always false.
 */
export function recentTabs(
  nodes,
  {
    lastActive,
    currentWorkspaceId = null,
    onlyCurrent = false,
    exclude = null,
    onlyUsed = false,
  }
) {
  const tabs = candidates(nodes, { currentWorkspaceId, onlyCurrent, exclude });
  return ranked(
    tabs
      .filter(tab => !onlyUsed || lastActive(tab.nodeId) != null)
      .map(tab => ({ ...tab, strong: false })),
    { currentWorkspaceId: null, lastActive }
  );
}

/**
 * `tabs` with the window's workspace first, then by use, newest first; a
 * stable sort, so ties keep the tree's order.
 *
 * @param {object[]} tabs
 * @param {object} options
 * @param {string|null} options.currentWorkspaceId
 * @param {(id: string) => number|null} options.lastActive
 * @returns {object[]}
 */
function ranked(tabs, { currentWorkspaceId, lastActive }) {
  const when = new Map(
    tabs.map(t => [t, (t.nodeId && lastActive(t.nodeId)) ?? -1])
  );
  return tabs.sort(
    (a, b) =>
      (b.workspaceId === currentWorkspaceId) -
        (a.workspaceId === currentWorkspaceId) || when.get(b) - when.get(a)
  );
}

/**
 * What one query found, by its context, which the provider and the muxer
 * read. Made once per query from the tree as it is then, and dropped with
 * the context.
 *
 * @type {WeakMap<object, {query: object, rows: object[],
 *   currentWorkspaceId: string|null, recent: boolean, pages: Set<string>,
 *   pinned: Set<string>, cut: Set<string>, sites: Set<string>|null}>} `pages`
 *   holds the addresses of the tree's tabs, `pinned` those of the open pins'
 *   pages, and `cut` those of the user's tabs that matched past the
 *   section's limit. `sites` is made from `pages` when a top site
 *   first asks for it, since a typed query has none.
 */
const found = new WeakMap();

/**
 * Reads the window's tree for a query, or answers what was already read for
 * it.
 *
 * @param {object} queryContext
 * @param {object} query The manager's query (`queryInstance`).
 * @param {Window|null} win The browser window the query is for.
 * @returns {object|null} null when the window has no tree to list.
 */
function lookUp(queryContext, query, win) {
  const known = found.get(queryContext);
  if (known?.query === query) {
    return known;
  }
  // A Peek has no panel, and its tab rows go to the tabs of the ordinary
  // window, or of the private window a private Peek was opened from
  // (`SvalLauncherTabs.pick`).
  const host =
    win && lazy.SvalPeek.isPeek(win) ? lazy.SvalPeek.homeOf(win) : win;
  const panel = host?.SvalPanel;
  const nodes = panel?.engine ? lazy.latestNodes(panel.engine) : null;
  if (
    !nodes ||
    !queryContext.sources?.includes(UrlbarUtils.RESULT_SOURCE.TABS)
  ) {
    found.delete(queryContext);
    return null;
  }
  const shown = lazy.SvalTabBrowser.of(host).selectedTab;
  const options = {
    currentWorkspaceId: lazy.SvalWindowWorkspace.of(host).id,
    lastActive: id => panel.settings.lastActive(id),
    onlyCurrent: !!panel.inMemory,
    exclude: panel.observer?.nodeIdFor(shown) ?? null,
  };
  const limit = lazy.launcherLimit(lazy.LAUNCHER_PREFS.limitTabs);
  // Without `%` or another restriction character, which is no part of a
  // tab's title.
  const text = (queryContext.tokens ?? [])
    .filter(t => !lazy.UrlbarTokenizer.isRestrictionToken(t))
    .map(t => t.value)
    .join(" ");
  const pins = pinCandidates(host, shown);
  const all = text ? matchTabs(nodes, text, { ...options, pins }) : [];
  const devices = panel.switcher.devices();
  // A private window's tabs are its own, in no workspace of the user's.
  const workspaceOfRow = workspaceId => {
    if (panel.inMemory) {
      return {
        workspaceName: null,
        agent: false,
        color: null,
        mark: null,
        emoji: null,
      };
    }
    const agent = agentLabelOf(nodes, workspaceId, devices);
    return {
      workspaceName: lazy.workspaceName({
        agent,
        name: nodes[workspaceId]?.content?.name ?? "",
      }),
      agent: !!agent,
      // An agent's workspace wears the agent's look, never a colour of its
      // own (`SvalPanel.workspaceColor`).
      color: agent
        ? null
        : colorOf(appearanceOf(nodes, workspaceId).color, "workspace"),
      ...lazy.workspaceIcon(nodes, workspaceId),
    };
  };
  const inMode = !!queryContext.searchMode || !!queryContext.restrictSource;
  // Nothing typed in a mode of its own, such as the Tabs search mode, asks
  // for every tab.
  const recent = !text && !inMode;
  const listed = text
    ? all
    : [
        ...recentTabs(nodes, {
          ...options,
          // A tab this device never showed is no recent tab of the user's.
          onlyUsed: recent,
        }),
        // The pins are on screen already, so recent tabs leave them out.
        ...(recent ? [] : pins.map(pin => ({ ...pin, strong: false }))),
      ];
  const workspaces = new Map();
  const described = listed.map(row => {
    if (!workspaces.has(row.workspaceId)) {
      workspaces.set(row.workspaceId, workspaceOfRow(row.workspaceId));
    }
    return { ...row, ...workspaces.get(row.workspaceId) };
  });
  // The user's own tabs lead an agent's, and a strong match leads a weaker
  // one (launcher spec §5), so the limit cuts an agent's tabs first and
  // never a strong match before a weaker one. The sort is stable, so each
  // kind keeps its tabs' order.
  const rank = row => (row.agent ? 2 : 0) + (row.strong ? 0 : 1);
  let most = Infinity;
  if (text) {
    most = limit;
  } else if (recent) {
    most = RECENT_TABS;
  }
  described.sort((a, b) => rank(a) - rank(b));
  const rows = described.slice(0, most);
  const cut = new Set(
    described
      .slice(most)
      .filter(row => !row.agent)
      .map(row => row.url)
  );
  const pages = new Set();
  for (const n of Object.values(nodes)) {
    if (n?.kind === TAB && n.content?.url) {
      pages.add(n.content.url);
    }
  }
  const entry = {
    query,
    rows,
    currentWorkspaceId: options.currentWorkspaceId,
    recent,
    pages,
    pinned: new Set(pins.map(pin => pin.url)),
    cut: text ? cut : new Set(),
    sites: null,
  };
  found.set(queryContext, entry);
  return entry;
}

/**
 * A switch-to-tab result for one of the tree's tabs.
 *
 * @param {object} queryContext
 * @param {object} row A {@link lookUp} row.
 * @param {object} extra What the result adds (`group`, `rowLabel`).
 * @returns {UrlbarResult}
 */
function resultFor(queryContext, row, extra) {
  const { TABS, OTHER_LOCAL } = UrlbarUtils.RESULT_SOURCE;
  const here = found.get(queryContext)?.currentWorkspaceId ?? null;
  return new lazy.UrlbarResult({
    type: UrlbarUtils.RESULT_TYPE.TAB_SWITCH,
    // A query restricted to open tabs (`%`, the Tabs search mode) accepts
    // only that source (`Query.add`'s `acceptableSources`).
    source: queryContext.restrictSource === TABS ? TABS : OTHER_LOCAL,
    payload: {
      url: row.url,
      title: row.title || row.url,
      icon: UrlbarUtils.getIconForUrl(row.url),
      ...(row.pinGuid
        ? { svalPinGuid: row.pinGuid, userContextId: row.jar }
        : { svalNodeId: row.nodeId }),
      svalWorkspaceName: row.workspaceName,
      svalWorkspaceColor: row.color ?? "",
      svalWorkspaceMark: row.mark ?? "",
      svalWorkspaceEmoji: row.emoji ?? "",
      svalAgent: row.agent,
      svalHere: row.workspaceId === here,
    },
    highlights: {
      url: UrlbarUtils.HIGHLIGHT.TYPED,
      title: UrlbarUtils.HIGHLIGHT.TYPED,
    },
    ...extra,
  });
}

/** The tree's tabs that match a query, in the Open tabs section. */
export class SvalLauncherTabsProvider extends UrlbarProvider {
  get name() {
    return "SvalLauncherTabs";
  }

  get type() {
    return UrlbarUtils.PROVIDER_TYPE.PROFILE;
  }

  async isActive(queryContext, controller) {
    const entry = lookUp(
      queryContext,
      this.queryInstance,
      controller?.browserWindow ?? null
    );
    return !!entry?.rows.length;
  }

  /**
   * With nothing typed, above the other rows Firefox lists then
   * (`UrlbarProviderTopSites.PRIORITY`), and level with the top sites, which
   * `launcher-frequent-sites.patch` raises to match: the manager queries only
   * the active providers of the highest priority, so the list is the recent
   * tabs and the frequent sites alone (launcher spec §5).
   *
   * @param {object} queryContext
   * @returns {number}
   */
  getPriority(queryContext) {
    return found.get(queryContext)?.recent
      ? lazy.UrlbarProviderTopSites.PRIORITY + 1
      : 0;
  }

  async startQuery(queryContext, addCallback) {
    const entry = found.get(queryContext);
    for (const row of entry?.rows ?? []) {
      addCallback(
        this,
        resultFor(
          queryContext,
          row,
          entry.recent
            ? {
                group: RECENT_TABS_GROUP,
                rowLabel: { id: "launcher-section-recent-tabs" },
              }
            : {
                group: TABS_GROUP,
                rowLabel: { id: "launcher-section-tabs" },
              }
        )
      );
    }
  }
}

export const SvalLauncherTabs = {
  /**
   * Whether the muxer drops a result of another provider: Firefox's
   * switch-to-tab row for a page open as a tab of the tree or a pin's page,
   * which Sval's own row stands for (launcher spec §6), a history row of a
   * tab the section's limit left out, whose Enter would load a second copy
   * of it, and a frequent site open in a tab (launcher spec §5).
   *
   * @param {UrlbarResult} result
   * @param {object} queryContext
   * @returns {boolean}
   */
  replaces(result, queryContext) {
    const { TAB_SWITCH } = UrlbarUtils.RESULT_TYPE;
    const entry = found.get(queryContext);
    if (result.providerName === "UrlbarProviderTopSites") {
      if (result.type === TAB_SWITCH) {
        return true;
      }
      const { url } = result.payload;
      if (!entry || !url) {
        return false;
      }
      // An address with no site, such as a file's, stands for itself.
      entry.sites ??= new Set([...entry.pages].map(u => lazy.siteOf(u) ?? u));
      return entry.sites.has(lazy.siteOf(url) ?? url);
    }
    if (!entry || this.isTab(result)) {
      return false;
    }
    return result.type === TAB_SWITCH
      ? entry.pages.has(result.payload.url) ||
          entry.pinned.has(result.payload.url)
      : result.type === UrlbarUtils.RESULT_TYPE.URL &&
          !result.heuristic &&
          result.source === UrlbarUtils.RESULT_SOURCE.HISTORY &&
          entry.cut.has(result.payload.url);
  },

  /**
   * @param {UrlbarResult} result
   * @returns {boolean} whether it is a row of this provider, a tab of the
   *   tree or a pin's page.
   */
  isTab(result) {
    return !!(result.payload.svalNodeId || result.payload.svalPinGuid);
  },

  /**
   * Goes to the tab a row carries, and closes the empty tab it was picked
   * from, as `UrlbarInput.pickResult` closes one after a switch to a tab.
   * From a Peek, the ordinary window goes to it.
   *
   * @param {Window} win
   * @param {UrlbarResult} result A row of this provider.
   * @param {object} from The tab the row was picked in.
   * @param {object} [options]
   * @param {boolean} [options.newWindow] Whether a workspace no window
   *   shows opens in a window of its own (`SvalPanel.goToTab`).
   */
  pick(win, result, from, { newWindow = false } = {}) {
    const inPeek = lazy.SvalPeek.isPeek(win);
    const leaving =
      !inPeek && from && !from.splitview && from.isEmpty ? from : null;
    (async () => {
      const host = inPeek ? await lazy.SvalPeek.homeFor(win) : win;
      const { svalPinGuid, userContextId } = result.payload;
      if (svalPinGuid) {
        const page = lazy
          .pinPages(host)
          .find(
            tab =>
              lazy.pinGuidOf(tab) === svalPinGuid &&
              tab.userContextId === userContextId
          );
        if (page) {
          await host.SvalPanel.goToPinPage(page, { leaving });
        }
        return;
      }
      await host.SvalPanel.goToTab(result.payload.svalNodeId, {
        leaving,
        newWindow,
      });
    })().catch(err =>
      lazy.SvalLog.error(
        `going to an open tab failed: ${lazy.describeError(err)}`
      )
    );
  },

  /**
   * Registers the provider on the address bar's providers manager, once
   * for the process, before any window queries it.
   */
  register() {
    const manager = lazy.ProvidersManager.getInstanceForSap("urlbar");
    const provider = new SvalLauncherTabsProvider();
    if (!manager.getProvider(provider.name)) {
      manager.registerProvider(provider);
    }
  },
};
