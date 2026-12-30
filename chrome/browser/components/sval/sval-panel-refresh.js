/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Following the document: each time it changes, read it, bring this window
 * in step with it (tabs whose nodes are gone, kept tabs, workspace jars,
 * splits), and redraw.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /**
   * Redraws only if the document is not the one already drawn.
   *
   * For the passes a person did not ask for. Rows are rebuilt wholesale, which
   * moves focus back onto its row afterwards, so redrawing every few seconds
   * for a document that has not changed would be a visible cost paid for
   * nothing. The engine answers the same `nodes` object until the document
   * changes (`SvalTreeSnapshot`), so an unchanged document costs a
   * comparison by identity. A document can change in what it records beside
   * its nodes, such as the files of other devices it has taken in, so a new
   * object is compared with the drawn tree as canonical JSON. The rows are
   * a function of the nodes together with this device's collapse state and
   * what waits on an Undo message, and neither changes with a pass.
   *
   * @returns {Promise<boolean>} whether anything was redrawn.
   */
  async _refreshIfChanged() {
    const nodes = (await this._engine.tree()).nodes ?? {};
    if (nodes === this._treeNodes) {
      return false;
    }
    if (JSON.stringify(nodes) === JSON.stringify(this._treeNodes)) {
      // The same nodes in a new object, which the next read is compared
      // with by identity.
      this._treeNodes = nodes;
      return false;
    }
    await this.refresh(nodes);
    return true;
  },

  /**
   * Makes new tabs in this window open in the jar of the workspace it shows
   * (isolated workspaces spec §4, `workspace-jar-for-new-tabs.patch`).
   *
   * @returns {boolean} whether the jar changed.
   */
  _setJar() {
    if (this._isPrivate) {
      return false;
    }
    const jar = this._modules.SvalWorkspaceJar.userContextIdFor(
      this._nodes,
      this._workspace.id
    );
    const { SvalTabBrowser } = this._modules;
    if ((SvalTabBrowser.of(window).defaultUserContextId ?? 0) === jar) {
      return false;
    }
    SvalTabBrowser.of(window).defaultUserContextId = jar;
    return true;
  },

  /**
   * Follows each workspace's jar after the document changed: when one was
   * isolated or stopped being isolated, here or on another device, every tab
   * of it in this window reopens in the new jar (spec §5), and then the jars
   * no workspace uses any more go (`SvalTabObserver.keepTabsInJar`).
   *
   * @returns {Promise<void>}
   */
  async _keepJar() {
    if (this._isPrivate) {
      return;
    }
    this._setJar();
    // Every tab, every time: a jar can change for a workspace this window
    // does not show, and one of its tabs (an agent's) can be here. Queued and
    // not awaited, because the observer's own queue is what calls `refresh`
    // (`onTreeChanged`), and awaiting the queue from inside it never ends.
    this._observer?.keepTabsInJar?.({ wait: false, nodes: this._nodes });
  },

  /**
   * Shows in this window the splits and the order of tabs the document
   * holds, after anything that can have changed them or put a pane's tab
   * here (split-view spec §6.1, `SvalTabObserver.arrange`). Queued and not
   * awaited, as in `_keepJar`.
   */
  arrange() {
    this._observer?.arrange?.();
  },

  /**
   * Redraws from `nodes`, the tree the tab observer read after its change,
   * or from a fresh read of the engine's tree. A popup that files no tab
   * (`_startLoose`) has no engine and draws no tree.
   *
   * @param {object} [nodes] The document's `nodes` map.
   */
  async refresh(nodes) {
    if (!nodes && !this._engine) {
      return;
    }
    const next = nodes ?? (await this._engine.tree()).nodes ?? {};
    // The tree as last drawn, which holds each node this redraw finds gone.
    const before = this._treeNodes;
    this._treeNodes = next;
    // A closed window takes no workspace and keeps no tab.
    if (window.closed) {
      return;
    }
    // Without what waits on an Undo message, so every row, count and menu
    // treats it as gone (`SvalPanelUndo.viewOf`).
    this._nodes = this.undo.viewOf(this._treeNodes);
    this.undo.showStrandedHides();
    this._dropOrphanTabs(before);
    // Before drawing: a pass can have taken away the workspace this window
    // was showing, and `render` draws whatever workspace the window shows.
    await this._workspace.resolve();
    // The window shows a Workspace of its own, which is what it draws from
    // here on.
    if (this._workspace.id) {
      this._firstDraw = null;
    }
    this._keepKeptTabsWithTheirWindows();
    await this._keepJar();
    this.arrange();
    const revealed = this.selection.reveal();
    this.render();
    if (revealed) {
      this._settings.saveSoon();
    }
  },

  /**
   * Keeps every kept tab in a workspace no window shows (spec §10.7), after
   * the document changed: a peer's pass or a refile can put a kept tab's
   * node in a workspace a window shows, and that window takes it. Hung on
   * every redraw, as {@link _dropOrphanTabs} is. This window takes its own
   * workspace's kept tabs, and a window showing a workspace this window
   * keeps a tab of is told to take it.
   */
  _keepKeptTabsWithTheirWindows() {
    if (this._inMemory) {
      return;
    }
    this._workspace.takeKeptTabsLater();
    const { isHiddenForWorkspace } = this._modules.SvalFirefox;
    if (
      this._modules.SvalTabBrowser.of(window).tabs.some(tab =>
        isHiddenForWorkspace(tab)
      )
    ) {
      for (const other of this._workspace.shownElsewhere().values()) {
        this._modules.SvalWindowWorkspace.of(other).takeKeptTabs();
      }
    }
  },

  /**
   * Takes out of this window any tab whose node the document no longer holds.
   *
   * Hung on every redraw, because the redraw is the one thing that happens
   * whenever the document has changed: a pass, this window's own mutation, or
   * another window's. A node another device deletes leaves this window holding
   * an undrawn tab for it, and an undrawn tab is invisible in a browser whose
   * only tab surface is this panel.
   * `SvalTabObserver.closeOrphanTabs` carries the rest of the reasoning and the
   * one state it refuses to act on.
   *
   * @param {?object} before The tree this window drew last, where a tab
   *   whose page the user stays on goes back to.
   */
  _dropOrphanTabs(before) {
    if (!this._observer) {
      return;
    }
    this._observer.closeOrphanTabs(this._treeNodes, {
      movingOn: this._workspace.handingOver,
      before,
    });
  },
});
