/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Open in ›, in the Favorites menu's context menu and in Manage Favorites
 * (favorites editor spec §4.3): each of the user's Workspaces, as the page
 * menu's Open Link in Workspace lists them, and a Workspace that holds groups
 * as a submenu of its own: the Workspace first, then its groups, a group
 * that holds groups again a submenu. Choosing one opens the favorites as new
 * tabs there, at the top of the Workspace or at the end of the group.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  GROUP,
  childrenByParent,
  displayName,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  SvalFavoritesMenu:
    "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  favoritesToOpen:
    "moz-src:///browser/components/sval/SvalFavoritesEditorModel.sys.mjs",
});

/** The item id every place in the submenu carries; its data names the place. */
export const OPEN_IN_ID = "openIn";

/** How deep the submenu follows groups inside groups. */
const MAX_DEPTH = 16;

/**
 * Whether a tab can be filed in `node`: a group the user fills, which a
 * feed, filling itself from a service, is not.
 *
 * @param {object|undefined} node
 * @returns {boolean}
 */
function takesTabs(node) {
  return node?.kind === GROUP && !node.source;
}

/**
 * The items of Open in ›.
 *
 * @param {Window} win A browser window, whose panel lists the Workspaces.
 * @returns {Array<object|string>} `SvalMenu` items, each place with the id
 *   {@link OPEN_IN_ID} and `{ workspace, parent }` as its data.
 */
export function openInItems(win) {
  const panel = win.SvalPanel;
  const nodes = panel?.nodes;
  if (!nodes || !panel.switcher) {
    return [];
  }
  const byParent = childrenByParent(nodes);
  const groupsIn = id =>
    (byParent.get(id) ?? []).filter(g => takesTabs(nodes[g]));
  const groupItem = (workspace, id, depth) => {
    const place = {
      id: OPEN_IN_ID,
      label: displayName(nodes[id]) || "Group",
      data: { workspace, parent: id },
    };
    const inner = depth < MAX_DEPTH ? groupsIn(id) : [];
    if (!inner.length) {
      return place;
    }
    return {
      id: `${OPEN_IN_ID}:${id}`,
      label: place.label,
      items: [
        place,
        "separator",
        ...inner.map(g => groupItem(workspace, g, depth + 1)),
      ],
    };
  };
  return panel.switcher.openLinkItems().map(entry => {
    const workspace = entry.data;
    const place = {
      ...entry,
      id: OPEN_IN_ID,
      data: { workspace, parent: null },
    };
    const groups = groupsIn(workspace);
    if (!groups.length) {
      return place;
    }
    return {
      ...entry,
      id: `${OPEN_IN_ID}:${workspace}`,
      items: [
        place,
        "separator",
        ...groups.map(g => groupItem(workspace, g, 1)),
      ],
    };
  });
}

/**
 * Opens the favorites `guids` stand for in the place `to` names: one
 * favorite as choosing it does, several as Open All does. A Workspace this
 * window does not show is brought to the screen first, as Open Link in
 * Workspace brings it.
 *
 * @param {Window} win The window the menu is in.
 * @param {string[]} guids
 * @param {{workspace: string, parent: ?string}} to
 * @returns {Promise<void>}
 */
export async function openIn(win, guids, { workspace, parent }) {
  const store = lazy.SvalFavoritesStore.readyInstance;
  const rows = store ? lazy.favoritesToOpen(store, guids) : [];
  if (!rows.length) {
    return;
  }
  let target = win;
  if (lazy.SvalWindowWorkspace.of(win).id !== workspace) {
    const nodes = win.SvalPanel?.nodes;
    target = nodes ? await lazy.SvalPeek.showWorkspace(workspace, nodes) : null;
  }
  if (!target) {
    SvalLog.warn("favorites: the Workspace to open in is gone");
    return;
  }
  if (rows.length === 1) {
    lazy.SvalFavorites.open(target, rows[0], { where: "tab", parent });
    return;
  }
  await lazy.SvalFavoritesMenu.openAll(
    target,
    rows.map(row => row.url),
    { parent }
  );
}
