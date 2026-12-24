/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Which history the address bar offers in the workspace its window shows
 * (launcher spec §5).
 *
 * An isolated workspace's pages are offered in that workspace alone, and it
 * is offered no other workspace's. An agent's workspace's pages are offered
 * only there. A page visited in no workspace (`SvalVisitWorkspaces`) is
 * offered everywhere, and a page visited in several is offered wherever one
 * of those visits is.
 *
 * Firefox's providers read history in SQL with limits of their own, so each
 * query carries {@link visiblePage} and binds {@link SvalLauncherHistory.params}
 * (`launcher-history-workspaces.patch`). Rows filtered after a query would
 * leave its limit filled with pages nobody sees.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  WORKSPACE: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  agentLabelOf: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  userNodes:
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
});

/** What a query with no window binds: every page is offered. */
const EVERYTHING = Object.freeze({ svalOnly: null, svalHidden: null });

/**
 * Each query's parameters, noted as it starts, so every provider of one
 * query answers for the same workspace.
 *
 * @type {WeakMap<object, {svalOnly: string|null, svalHidden: string|null}>}
 */
const noted = new WeakMap();

/**
 * The user's nodes as the latest query read them. A Peek or a private window
 * can outlive every window with the user's tree, and its queries still leave
 * out the isolated workspaces' pages.
 *
 * @type {object|null}
 */
let lastNodes = null;

/**
 * The SQL condition a page's row in `moz_places` meets when the window's
 * workspace offers it. It reads `:svalOnly`, the one workspace offered, and
 * `:svalHidden`, a JSON list of workspaces left out, each null for none.
 *
 * @param {string} id The page's id in the query, as `h.id`.
 * @returns {string}
 */
export function visiblePage(id) {
  return `(
    (:svalOnly IS NULL AND :svalHidden IS NULL)
    OR NOT EXISTS (SELECT 1 FROM moz_historyvisits WHERE place_id = ${id})
    OR EXISTS (
      SELECT 1 FROM moz_historyvisits sv
      LEFT JOIN sval_visit_workspaces sw ON sw.visit_id = sv.id
      WHERE sv.place_id = ${id}
        AND (sw.workspace IS NULL
          OR sw.workspace = :svalOnly
          OR (:svalOnly IS NULL AND sw.workspace NOT IN (
            SELECT value FROM json_each(:svalHidden))))
    ))`;
}

/**
 * The parameters of {@link visiblePage} for a window.
 *
 * @param {object} nodes The user's tree's `nodes`.
 * @param {string|null} here The workspace the window shows, or null for a
 *   window that shows none of the user's, such as a private one.
 * @returns {{svalOnly: string|null, svalHidden: string|null}}
 */
export function paramsFor(nodes, here) {
  if (here && lazy.SvalWorkspaceJar.isIsolated(nodes, here)) {
    return { svalOnly: here, svalHidden: null };
  }
  const hidden = Object.keys(nodes).filter(
    id =>
      id !== here &&
      nodes[id]?.kind === lazy.WORKSPACE &&
      (lazy.SvalWorkspaceJar.isIsolated(nodes, id) ||
        lazy.agentLabelOf(nodes, id) !== null)
  );
  return {
    svalOnly: null,
    svalHidden: hidden.length ? JSON.stringify(hidden) : null,
  };
}

export const SvalLauncherHistory = {
  /**
   * Notes the workspace a query is for, before any provider is asked.
   *
   * @param {object} queryContext
   * @param {Window|null} win The browser window the query is for.
   */
  note(queryContext, win) {
    if (!win) {
      return;
    }
    const nodes = lazy.userNodes() ?? lastNodes;
    if (!nodes) {
      return;
    }
    lastNodes = nodes;
    const inWorkspace = !lazy.SvalPeek.isPeek(win) && !win.SvalPanel?.inMemory;
    const here = inWorkspace
      ? (lazy.SvalWindowWorkspace.of(win)?.id ?? null)
      : null;
    noted.set(queryContext, paramsFor(nodes, here));
  },

  /**
   * What a query with {@link visiblePage} in it binds.
   *
   * @param {object} queryContext
   * @returns {{svalOnly: string|null, svalHidden: string|null}}
   */
  params(queryContext) {
    return noted.get(queryContext) ?? EVERYTHING;
  },

  /**
   * The frequent sites the window's workspace offers.
   *
   * @param {object} queryContext
   * @param {object[]} sites `TopSites`' links, each with a `url`.
   * @returns {Promise<object[]>}
   */
  async visibleSites(queryContext, sites) {
    const params = this.params(queryContext);
    if (!sites.length || (!params.svalOnly && !params.svalHidden)) {
      return sites;
    }
    const db = await lazy.PlacesUtils.promiseLargeCacheDBConnection();
    const rows = await db.executeCached(
      `SELECT h.url FROM moz_places h
       JOIN json_each(:urls) u
         ON h.url_hash = hash(u.value) AND h.url = u.value
       WHERE NOT ${visiblePage("h.id")}`,
      { ...params, urls: JSON.stringify(sites.map(site => site.url)) }
    );
    const hidden = new Set(rows.map(row => row.getResultByName("url")));
    return sites.filter(site => !hidden.has(site.url));
  },
};
