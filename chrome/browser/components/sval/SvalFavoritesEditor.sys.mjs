/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Opens Manage Favorites, the Favorites editor (favorites editor spec), in
 * a browser window's modal dialog, and runs what the user chose to open or
 * export once it has closed.
 *
 * The dialog is the window's `gDialogBox`, which shows one dialog at a time
 * and queues the next until it closes. Opening favorites can ask how many
 * tabs to open in a dialog of its own, so the editor closes first and the
 * favorites open after.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { openSvalDialogPage } from "moz-src:///browser/components/sval/SvalDialog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  SvalFavoritesMenu:
    "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  favoritesToOpen:
    "moz-src:///browser/components/sval/SvalFavoritesEditorModel.sys.mjs",
  openIn: "moz-src:///browser/components/sval/SvalFavoritesOpenIn.sys.mjs",
});

export const EDITOR_URL =
  "chrome://browser/content/sval/favorites-editor.xhtml";

/** The editor's widest, in CSS pixels. */
const MAX_WIDTH = 1100;

/**
 * The room the editor leaves around it inside the window, at most, and as a
 * share of the window's height, so a short window keeps its height for the
 * rows.
 */
const MARGIN = 48;
const MARGIN_SHARE = 0.06;

/** Windows with the editor open, so a second ask does not queue another. */
const showing = new WeakSet();

export const SvalFavoritesEditor = {
  /**
   * Shows the editor in `win`, with `select` selected and scrolled into
   * view when given. Nothing in a private window, which has no Favorites
   * (favorites-native spec §15.2), or where the editor already shows.
   *
   * @param {Window} win A browser window.
   * @param {object} [options]
   * @param {string} [options.select] A favorite's or folder's guid.
   * @returns {Promise<void>} Once the editor has closed and what it chose
   *   to open has opened.
   */
  async open(win, { select = null } = {}) {
    if (
      showing.has(win) ||
      !win.gDialogBox ||
      lazy.PrivateBrowsingUtils.isWindowPrivate(win) ||
      !lazy.SvalFavoritesStore.instance
    ) {
      return;
    }
    showing.add(win);
    const bounds = win.windowUtils.getBoundsWithoutFlushing(
      lazy.SvalTabBrowser.of(win).selectedBrowser
    );
    const margin = Math.min(MARGIN, bounds.height * MARGIN_SHARE);
    const args = {
      select,
      width: Math.round(Math.min(MAX_WIDTH, bounds.width - 2 * MARGIN)),
      height: Math.round(bounds.height - 2 * margin),
      after: null,
    };
    try {
      await lazy.SvalFavoritesStore.instance.whenReady();
      await openSvalDialogPage(win, EDITOR_URL, args);
    } finally {
      showing.delete(win);
    }
    if (args.after) {
      await this.runAfter(win, args.after).catch(err =>
        SvalLog.error(
          `favorites editor: a command failed: ${SvalLog.errorName(err)}`
        )
      );
    }
  },

  /**
   * Runs what the editor closed to do, once the window's dialog box is
   * free: open favorites, as the Favorites menu's Open, Open in New Window,
   * Open in Private Window, Open All and Open in › do, or export.
   *
   * @param {Window} win
   * @param {object} after
   * @param {string[]} [after.open] Favorites and folders to open.
   * @param {string} [after.where] `window` or `private`, for one favorite.
   * @param {object} [after.openIn] Open in ›'s place, with `guids`.
   * @param {string[]} [after.guids]
   * @param {boolean} [after.export]
   * @returns {Promise<void>}
   */
  async runAfter(win, after) {
    if (after.export) {
      await win.SvalPanel?.openExport();
      return;
    }
    if (after.openIn) {
      await lazy.openIn(win, after.guids, after.openIn);
      return;
    }
    const store = lazy.SvalFavoritesStore.readyInstance;
    if (!store) {
      return;
    }
    const rows = lazy.favoritesToOpen(store, after.open ?? []);
    const one =
      rows.length === 1 && store.get(after.open[0])?.kind === "favorite";
    if (one) {
      lazy.SvalFavorites.open(win, rows[0], {
        where: after.where === "private" ? "window" : (after.where ?? "tab"),
        isPrivate: after.where === "private",
      });
      return;
    }
    await lazy.SvalFavoritesMenu.openAll(
      win,
      rows.map(row => row.url)
    );
  },
};
