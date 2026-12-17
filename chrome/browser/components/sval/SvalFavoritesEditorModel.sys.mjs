/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What the Favorites editor draws and where its moves land (favorites
 * editor spec §4), from a read of the Favorites store. Nothing here holds
 * state: the editor passes the store and what is open each time, so a
 * change from any device is drawn from the store's latest read.
 */

import {
  FAVORITES_ROOT,
  isBookmarklet,
} from "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs";

/** How deep the outline draws, past which a folder shows closed. */
const MAX_DEPTH = 64;

/**
 * The rows the outline draws: Favorites' children, depth first, each open
 * folder's children under it.
 *
 * @param {object} store A `SvalFavoritesStore`.
 * @param {Set<string>} open The guids of the open folders.
 * @returns {object[]} `{ guid, kind, name, url, depth, parentGuid, index,
 *   open, empty }` in drawn order.
 */
export function outlineRows(store, open) {
  const rows = [];
  const walk = (parentGuid, depth) => {
    for (const row of store.children(parentGuid)) {
      const folder = row.kind === "folder";
      const children = folder ? store.children(row.guid) : [];
      const isOpen = folder && open.has(row.guid) && depth < MAX_DEPTH;
      rows.push({
        guid: row.guid,
        kind: row.kind,
        name: row.name,
        url: row.url,
        depth,
        parentGuid,
        index: row.index,
        open: isOpen,
        empty: folder && !children.length,
      });
      if (isOpen) {
        walk(row.guid, depth + 1);
      }
    }
  };
  walk(FAVORITES_ROOT, 0);
  return rows;
}

/**
 * The favorites a search shows, in outline order: those whose name or
 * address holds every word of `query`, ignoring case. Folders and
 * separators are left out.
 *
 * @param {object} store A `SvalFavoritesStore`.
 * @param {string} query
 * @returns {object[]} Rows as {@link outlineRows} gives them, at depth 0,
 *   each with `folder`, the name of the folder it is in, or "" in
 *   Favorites itself.
 */
export function searchRows(store, query) {
  const words = query.toLocaleLowerCase().split(/\s+/).filter(Boolean);
  if (!words.length) {
    return [];
  }
  const rows = [];
  const walk = (parentGuid, folder, depth) => {
    for (const row of store.children(parentGuid)) {
      if (row.kind === "folder") {
        if (depth < MAX_DEPTH) {
          walk(row.guid, row.name, depth + 1);
        }
        continue;
      }
      if (row.kind !== "favorite") {
        continue;
      }
      const text = `${row.name}\n${row.url ?? ""}`.toLocaleLowerCase();
      if (words.every(word => text.includes(word))) {
        rows.push({
          guid: row.guid,
          kind: row.kind,
          name: row.name,
          url: row.url,
          depth: 0,
          parentGuid,
          index: row.index,
          open: false,
          empty: false,
          folder,
        });
      }
    }
  };
  walk(FAVORITES_ROOT, "", 0);
  return rows;
}

/**
 * Of `guids`, those a change acts on: each once, less any inside another
 * of them, which goes with the one it is in, in the order of `rows`.
 *
 * @param {object} store A `SvalFavoritesStore`.
 * @param {object[]} rows The drawn rows.
 * @param {Iterable<string>} guids
 * @returns {string[]}
 */
export function outermost(store, rows, guids) {
  const chosen = new Set(guids);
  return rows
    .map(row => row.guid)
    .filter(guid => chosen.has(guid))
    .filter(
      guid =>
        ![...chosen].some(
          other => other !== guid && store.isWithin(guid, other)
        )
    );
}

/**
 * Where a drop on the row at `at` lands: `zone` is `before` or `after` the
 * row, or `into` a folder. A drop after an open folder goes first inside
 * it, where the line under it is drawn.
 *
 * @param {object[]} rows The drawn rows.
 * @param {number} at
 * @param {"before"|"after"|"into"} zone
 * @returns {{parentGuid: string, index: number, depth: number}|null}
 */
export function dropPlace(rows, at, zone) {
  const row = rows[at];
  if (!row) {
    return null;
  }
  if (zone === "into") {
    return row.kind === "folder"
      ? { parentGuid: row.guid, index: -1, depth: row.depth + 1 }
      : null;
  }
  if (zone === "after" && row.open) {
    return { parentGuid: row.guid, index: 0, depth: row.depth + 1 };
  }
  return {
    parentGuid: row.parentGuid,
    index: zone === "before" ? row.index : row.index + 1,
    depth: row.depth,
  };
}

/**
 * Whether a drop at `place` would put one of `guids` inside itself.
 *
 * @param {object} store A `SvalFavoritesStore`.
 * @param {string[]} guids
 * @param {{parentGuid: string}} place
 * @returns {boolean}
 */
export function dropsIntoItself(store, guids, place) {
  return guids.some(guid => store.isWithin(place.parentGuid, guid));
}

/**
 * Where pasted or new items go: into the focused row when it is an open
 * folder, else before it, else at the end of Favorites.
 *
 * @param {object[]} rows The drawn rows.
 * @param {string|null} focus The focused row's guid.
 * @returns {{parentGuid: string, index: number}}
 */
export function insertPlace(rows, focus) {
  const row = rows.find(r => r.guid === focus);
  if (!row) {
    return { parentGuid: FAVORITES_ROOT, index: -1 };
  }
  if (row.open) {
    return { parentGuid: row.guid, index: 0 };
  }
  return { parentGuid: row.parentGuid, index: row.index };
}

/**
 * The favorites opening `guids` opens, in order: each favorite, and the
 * favorites directly inside each folder. A bookmarklet acts on the page it
 * is run on, so one is opened only on its own. A refused address, another
 * device's that no device opens (`refusedAddress`), is never opened,
 * copied or dragged out, as the Favorites menu offers it only Delete.
 *
 * @param {object} store A `SvalFavoritesStore`.
 * @param {string[]} guids
 * @returns {object[]} Store rows.
 */
export function favoritesToOpen(store, guids) {
  const out = [];
  for (const guid of guids) {
    const row = store.get(guid);
    if (row?.kind === "favorite" && row.url && !row.refused) {
      out.push(row);
    } else if (row?.kind === "folder") {
      out.push(...store.favoritesIn(guid));
    }
  }
  return out.length > 1 ? out.filter(row => !isBookmarklet(row.url)) : out;
}

/**
 * The links an address list on the clipboard holds, as `text/x-moz-url`
 * writes them (address, then title, a line each) or as plain text, one
 * address a line.
 *
 * @param {string} text
 * @param {boolean} mozUrl Whether `text` is `text/x-moz-url`.
 * @returns {Array<{url: string, title?: string}>}
 */
export function linksFromText(text, mozUrl) {
  const lines = text.split(/\r?\n/);
  if (mozUrl) {
    const links = [];
    for (let i = 0; i < lines.length; i += 2) {
      const url = lines[i]?.trim();
      if (url) {
        links.push({ url, title: lines[i + 1]?.trim() || undefined });
      }
    }
    return links;
  }
  return lines
    .map(line => line.trim())
    .filter(Boolean)
    .map(url => ({ url }));
}
