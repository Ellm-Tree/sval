/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The selection in a window's Workspace panel: the tab the user is working
 * in, the rows selected beside it (spec §10.5), and which rows are drawn as
 * selected.
 *
 * The panel makes one for its window and hands it what a selection reads of
 * the panel (`PanelView`). Everything else here is the selection's own.
 */

import {
  outermostIds,
  rangeIds,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import {
  ancestorIds,
  isWithin,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

/**
 * What the selection reads of its panel, and asks of it.
 *
 * @typedef {object} PanelView
 * @property {object} nodes The document's `nodes` map as the panel draws it.
 * @property {object[]} rows The rows drawn.
 * @property {object} settings The window's `SvalLocalSettings` store.
 * @property {?string} workspaceId The Workspace the panel draws.
 * @property {boolean} pinShown Whether a pin's page is selected over the tabs.
 * @property {string|null} shownId The node the window's selected tab stands
 *   for, or null for a tab with none, such as a pin's page or a tab not yet
 *   filed.
 * @property {Element} tree The rows' scrolled box.
 * @property {(id: string) => Element|null} rowElementFor A drawn row's element.
 * @property {(id: string) => string} movingId The node a move of a row moves.
 * @property {(element: Element, row: object) => void} paintSplit Repaints a
 *   split's row.
 * @property {() => void} render Redraws the rows.
 * @property {() => void} changed Called once the rows selected beyond the
 *   tab on screen change.
 */

/** One window's selection in its Workspace panel. */
export class SvalPanelSelection {
  /** @type {PanelView} */
  #view;

  /**
   * The rows selected beyond the tab on screen (spec §10.5), by row id: a
   * split's panes one by one. Empty while the tab on screen is the one
   * selected row. Kept in this window's memory alone.
   */
  #several = new Set();

  /** The row a Shift-click or Shift with an arrow selects from. */
  #anchor = null;

  /** The tab on screen's node when the selection last took it in. */
  #followed = null;

  /**
   * The selection and the containers above it when `reveal` last looked, as
   * one string per workspace this window has shown, so a redraw can tell a
   * selected tab that moved from one whose group the user has since folded.
   * Kept per workspace because a switch changes the chain without anything
   * moving: a switch back to a workspace whose group the user folded over
   * its selected tab keeps the fold.
   */
  #revealedPaths = new Map();

  /** @param {PanelView} view */
  constructor(view) {
    this.#view = view;
  }

  // ------------------------------------------------- the tab worked in

  /**
   * The node selected in the workspace this window shows, if it is still in
   * that workspace.
   *
   * Every window of a profile shares one settings store, and a window shows
   * only its own workspace (spec §10.7), so a node outside it has no row
   * here and is never this window's selection. A tab that cannot be
   * discarded stays in the window across a switch and can be selected from
   * the tab strip while it belongs to the workspace left; with it, this
   * window has no selection.
   *
   * @returns {string|null}
   */
  selectedId() {
    const { nodes, settings, workspaceId } = this.#view;
    const id = settings.selectionIn(workspaceId);
    return isWithin(nodes, id, workspaceId) ? id : null;
  }

  /**
   * The tab whose page the window shows, read from the browser at each call.
   * The row drawn as on screen is the browser's own selected tab: the
   * recorded selection follows it through events, and a missed or
   * reordered one would leave the page and its row apart.
   *
   * A pin's page is no row (pins spec §5), so with one shown no row is
   * viewed, and a collapsed group draws no path to one
   * (`SvalPanelModel.rows`). A tab kept from the workspace left has no row
   * here either.
   *
   * @returns {string|null}
   */
  viewedId() {
    const { nodes, pinShown, shownId, workspaceId } = this.#view;
    return !pinShown && isWithin(nodes, shownId, workspaceId) ? shownId : null;
  }

  /**
   * Where the user works: the node a new tab is filed beside or in. The
   * recorded selection, which a row's context menu can set to a group, or
   * nothing while a pin's page is shown.
   *
   * @returns {string|null}
   */
  workingId() {
    return this.#view.pinShown ? null : this.selectedId();
  }

  /**
   * Marks `id` as the node the user is working in, which is where new tabs go
   * and not only what is highlighted. Device-local (spec §5.6), and recorded
   * for the workspace this window shows.
   *
   * @param {string} id A node id.
   */
  async select(id) {
    const { rows, settings, workspaceId } = this.#view;
    if (!workspaceId) {
      return;
    }
    this.#followed = this.#view.shownId;
    // The tab already selected is selected again whenever its tabs come back
    // (a switch back to its workspace, a launch), and that is no new
    // selection: a group the user folded over it stays folded.
    const changed = settings.selectionIn(workspaceId) !== id;
    settings.setSelection(workspaceId, id);
    // A row drawn only because it led to the old selection goes with it.
    const pathDrawn = rows.some(row => row.showsSelection);
    // Leaving a pin's page for the selected tab changes no selection, and
    // the rows drawn while the page showed have no path to that tab.
    const viewed = this.viewedId();
    const unshown = viewed !== null && !rows.some(row => row.id === viewed);
    if (this.reveal({ force: changed }) || pathDrawn || unshown) {
      this.#view.render();
    } else {
      this.paint();
    }
    if (changed) {
      this.#scrollToViewed();
    }
    settings.saveSoon();
  }

  /**
   * Makes the tab on screen the selection once it has changed, whatever
   * brought it there. The panel calls this on every render, so a tab
   * selected before it had a node, such as one Undo Close Tab reopens, is
   * the selected row once its node is drawn. A row the user selected since
   * the tab on screen last changed, the row menu's, stays selected.
   */
  follow() {
    const { settings, shownId, workspaceId } = this.#view;
    if (!workspaceId || !shownId || shownId === this.#followed) {
      return;
    }
    this.#followed = shownId;
    if (settings.selectionIn(workspaceId) === shownId) {
      return;
    }
    settings.setSelection(workspaceId, shownId);
    this.reveal({ force: true });
    // The render that calls this draws the row next, so its scroll waits
    // until the row is there.
    Promise.resolve().then(() => this.#scrollToViewed());
    settings.saveSoon();
  }

  /**
   * Scrolls the tree the least that shows the row of the tab on screen, a
   * split's row for one of its panes. A tab is selected from outside the
   * panel too (Ctrl+Tab, Cmd+number, a link), and its row is where the
   * user looks for it. Only the tree scrolls: `scrollIntoView` would scroll
   * every scrolled box around it as well.
   */
  #scrollToViewed() {
    const { tree } = this.#view;
    // A row unfolding or folding moves the rows below it and changes how
    // far the tree scrolls, so the row is found where it comes to rest.
    const moving = tree
      .getAnimations({ subtree: true })
      .filter(
        each =>
          each.playState === "running" &&
          ["sval-row-opening", "sval-row-leaving"].includes(each.animationName)
      );
    if (moving.length) {
      Promise.all(moving.map(each => each.finished.catch(() => {}))).then(() =>
        this.#scrollToViewed()
      );
      return;
    }
    const viewed = this.viewedId();
    const row = this.#view.rows.find(
      each => each.id === viewed || each.panes?.some(p => p.id === viewed)
    );
    const element = row && this.#view.rowElementFor(row.id);
    if (!element || !tree.clientHeight) {
      return;
    }
    const box = tree.getBoundingClientRect();
    const rect = element.getBoundingClientRect();
    if (rect.top < box.top) {
      tree.scrollTop -= box.top - rect.top;
    } else if (rect.bottom > box.bottom) {
      tree.scrollTop += rect.bottom - box.bottom;
    }
  }

  /**
   * Opens every container above the selection, so the tab the user is
   * viewing always has a row. Every way a tab comes to be selected reaches
   * `select` (a row's click, `TabSelect` from the strip, Cmd+number, a
   * workspace switch's hand-over, a link, restoration, an agent), and that
   * call forces this when the selection changes. Spec §5.6 starts every
   * group a device has not seen collapsed, which is the state a tab arriving
   * from sync or first run is selected into.
   *
   * Otherwise it acts only when the chain above the selection differs from
   * the last time this window looked at its workspace: a peer moving the
   * selected tab into a group this device has never opened reveals it, and
   * a group the user folded over the selected tab stays folded until the
   * selection next changes. A workspace this window has not looked at yet
   * is recorded as it stands. A collapsed group still draws the path to
   * the selection (`SvalPanelModel.rows`), so a fold never hides it.
   *
   * Collapse is device-local (spec §5.6), so nothing here reaches the engine
   * or another device. The caller redraws, and flushes the settings.
   *
   * @param {object} [options]
   * @param {boolean} [options.force] Open the chain even if it was opened
   *   for this same selection before.
   * @returns {boolean} whether any container was opened.
   */
  reveal({ force = false } = {}) {
    const { nodes, settings, workspaceId } = this.#view;
    const id = this.selectedId();
    const above = ancestorIds(nodes, id);
    const path = [id, ...above].join(" ");
    const last = this.#revealedPaths.get(workspaceId);
    this.#revealedPaths.set(workspaceId, path);
    if (!force && (last === undefined || path === last)) {
      return false;
    }
    let opened = false;
    for (const container of above) {
      if (settings.isCollapsed(container)) {
        settings.setCollapsed(container, false);
        opened = true;
      }
    }
    return opened;
  }

  // ------------------------------------------------ the rows selected

  /** Whether rows are selected beyond the tab on screen. */
  get several() {
    return this.#several.size > 0;
  }

  /**
   * Whether `id`'s row is drawn and announced as selected: one of the rows
   * selected, or with none selected beyond it, the tab on screen's.
   *
   * @param {string} id A row id.
   * @returns {boolean}
   */
  has(id) {
    return this.#several.size ? this.#several.has(id) : this.viewedId() === id;
  }

  /**
   * The selection a command on `row` acts on (spec §10.5): every selected
   * row, in the order they are drawn, when `row` is one of two or more.
   *
   * @param {object|null} row
   * @returns {string[]|null} row ids, or null for a command on `row` alone.
   */
  around(row) {
    if (this.#several.size < 2 || !this.#several.has(row?.id)) {
      return null;
    }
    return this.chosen();
  }

  /**
   * The selection a command with no row of its own acts on, such as Close
   * Tab's key (spec §10.5): every selected row, in the order they are drawn.
   * One row can be left selected with another tab on screen, and the command
   * is for the row drawn as selected.
   *
   * @returns {string[]|null} row ids, or null when nothing is selected beyond
   *   the tab on screen.
   */
  chosen() {
    return this.#several.size
      ? this.#rowIds().filter(id => this.#several.has(id))
      : null;
  }

  /**
   * The nodes a move of the selected rows `ids` moves: a pane's split, as one
   * row's move does, and nothing inside another of them.
   *
   * @param {string[]} ids Row ids, in the order they are drawn.
   * @returns {string[]}
   */
  roots(ids) {
    return outermostIds(
      this.#view.nodes,
      ids.map(id => this.#view.movingId(id))
    );
  }

  /**
   * Adds a row to the selection or takes it out: Accel-click, Ctrl+Space.
   * The rows selected start from the tab on screen, when it has a row, as
   * Firefox's tab strip adds its selected tab to a multiselection.
   *
   * @param {string} id A row id.
   */
  toggle(id) {
    const before = this.#key();
    if (!this.#several.size) {
      const viewed = this.viewedId();
      if (viewed && this.#rowIds().includes(viewed)) {
        this.#several.add(viewed);
      }
    }
    if (!this.#several.delete(id)) {
      this.#several.add(id);
    }
    this.#anchor = id;
    this.paint();
    this.#announce(before);
  }

  /**
   * Selects every row from the anchor to `id`: Shift-click. The anchor is
   * the row last clicked, or the tab on screen's.
   *
   * @param {string} id A row id.
   * @param {object} [options]
   * @param {boolean} [options.add] Keep what is already selected, as
   *   Accel+Shift-click does.
   */
  selectTo(id, { add = false } = {}) {
    const before = this.#key();
    const ids = this.#rowIds();
    const anchor = ids.includes(this.#anchor)
      ? this.#anchor
      : this.selectedId();
    if (!add) {
      this.#several.clear();
    }
    for (const each of rangeIds(ids, anchor, id)) {
      this.#several.add(each);
    }
    this.#anchor = ids.includes(anchor) ? anchor : id;
    this.paint();
    this.#announce(before);
  }

  /**
   * Selects every row from the anchor to `to`, the row the focus moved to:
   * Shift with Up or Down. With nothing selected, the anchor is `from`, the
   * row the focus left.
   *
   * @param {string} from A row id.
   * @param {string} to A row id.
   */
  extend(from, to) {
    const before = this.#key();
    if (!this.#several.size || !this.#anchor) {
      this.#anchor = from;
    }
    this.#several = new Set(rangeIds(this.#rowIds(), this.#anchor, to));
    this.paint();
    this.#announce(before);
  }

  /**
   * Leaves the tab on screen the one selected row: Escape, a click.
   *
   * @param {string|null} [anchor] Where the next Shift-click starts.
   * @param {object} [options]
   * @param {boolean} [options.announce] Whether to call `PanelView.changed`.
   */
  clear(anchor = this.#anchor, { announce = true } = {}) {
    this.#anchor = anchor;
    if (this.#several.size) {
      this.#several.clear();
      this.paint();
      if (announce) {
        this.#view.changed();
      }
    }
  }

  /**
   * Keeps the selection to the rows drawn (spec §10.5): a row closed, moved
   * to another workspace, folded away or left by a switch leaves it.
   */
  prune() {
    const before = this.#key();
    const ids = new Set(this.#rowIds());
    for (const id of this.#several) {
      if (!ids.has(id)) {
        this.#several.delete(id);
      }
    }
    if (!ids.has(this.#anchor)) {
      this.#anchor = null;
    }
    this.#announce(before);
  }

  // ------------------------------------------- an extension's selection

  /**
   * Whether `id`'s row is one of the rows selected beyond the tab on
   * screen: what an extension reads as a highlighted tab.
   *
   * @param {string} id A row id.
   * @returns {boolean}
   */
  holds(id) {
    return this.#several.has(id);
  }

  /**
   * Takes a row out of the rows selected, and leaves the tab on screen the
   * one selected row once fewer than two are left, as Firefox's tab strip
   * keeps no multiselection of one tab: an extension unhighlighting a tab.
   *
   * @param {string} id A row id.
   */
  remove(id) {
    if (!this.#several.has(id)) {
      return;
    }
    if (this.#several.size <= 2) {
      this.clear();
      return;
    }
    this.toggle(id);
  }

  /**
   * Makes `ids` the rows selected, or none beyond the tab on screen for
   * fewer than two: an extension highlighting tabs.
   *
   * @param {string[]} ids Row ids.
   */
  choose(ids) {
    if (ids.length < 2) {
      this.clear(ids[0] ?? null);
      return;
    }
    const before = this.#key();
    this.#several = new Set(ids);
    this.#anchor = ids[0];
    this.paint();
    this.#announce(before);
  }

  /** @returns {string} the rows selected beyond the tab on screen, as one key. */
  #key() {
    return [...this.#several].sort().join(" ");
  }

  /** @param {string} before {@link #key} as it was before a change. */
  #announce(before) {
    if (this.#key() !== before) {
      this.#view.changed();
    }
  }

  /**
   * Repaints which rows are selected, and on a split's row which pane is
   * active, which follows the viewing.
   */
  paint() {
    for (const row of this.#view.rows) {
      const element = this.#view.rowElementFor(row.id);
      if (!element) {
        continue;
      }
      if (row.panes) {
        this.#view.paintSplit(element, row);
      } else {
        element.setAttribute(
          "aria-selected",
          this.has(row.id) ? "true" : "false"
        );
      }
    }
  }

  /** @returns {string[]} every drawn row's id, a split's panes one by one. */
  #rowIds() {
    return this.#view.rows
      .flatMap(row => row.panes ?? [row])
      .map(row => row.id);
  }
}
