/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What the panel does for the workspace its window shows
 * (`SvalWindowWorkspace`, spec §10.7): what it lends that class, where in
 * the workspace a tab opened from inside it goes, and its page turn
 * (`SvalPanelSlide`).
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /**
   * Lends the window's `SvalWindowWorkspace` the panel's data and the things
   * only a view does (`SvalWindowWorkspace.attach`). The data is read each
   * time it is wanted: a start replaces the engine, the settings and the
   * observer.
   */
  _attachWorkspace() {
    const panel = this;
    this._workspace.attach({
      get engine() {
        return panel._engine;
      },
      get settings() {
        return panel._settings;
      },
      get observer() {
        return panel._observer;
      },
      get pins() {
        return panel._pins;
      },
      get nodes() {
        return panel._nodes;
      },
      redraw: nodes => this.refresh(nodes),
      sync: () => this.syncNow(),
      shown: () => {
        this._setJar();
        // The row that had focus belongs to the workspace being left, so it
        // is not in the new row list; `render` puts focus on the first row
        // of what it draws rather than leaving the tree with no tab stop.
        this._focusedId = null;
      },
      leave: (id, swipe) => this.slide.leave(id, swipe),
    });
  },

  /**
   * Where a tab opened from inside the user's work goes (a link opened in a
   * new tab, or a row's own New tab): the selected node if it can hold
   * children, that node's parent if the selection is itself a tab, the
   * split's parent if that tab is in a split, which a tab joins only by the
   * user splitting it (split-view spec §6.1), and the workspace this window
   * shows otherwise. A pin's page is in no place in the tree, so with one
   * shown the selection kept under it says nothing of where its links go,
   * and they go in the workspace (pins spec §5). The user's own new tab,
   * from the header's button or the keyboard, is not asked: it opens at the
   * top of the workspace (`SvalTabs`' `openNewTab`).
   *
   * Resolved against the tree on every call rather than cached, because a
   * selection can name a node another device deleted between two tabs opening.
   *
   * Only inside the workspace this window shows, which is all
   * `SvalPanelSelection.workingId` answers with.
   *
   * Never inside a delete held for Undo, which takes everything beneath it
   * when it is made. The home tab a delete opens to keep the window open
   * is filed before the redraw that drops the deleted rows from `_nodes`,
   * so the held view is read here (`SvalPanelUndo.viewOf`).
   *
   * @param {string} [chosen] A node the command named, such as a group's
   *   New tab button, asked about in place of the selection.
   * @returns {Promise<string>} a node id that exists and can hold a tab.
   */
  async _newTabParent(chosen) {
    const { isPane } = this._modules.SvalPanelModel;
    const { WORKSPACE, GROUP } = this._modules.SvalTree;
    const current = this._workspace.id;
    const nodes = this.undo.viewOf(this._nodes);
    const selected = chosen ?? this.selection.workingId();
    const node = selected ? nodes[selected] : null;
    let parent;
    if (node && (node.kind === WORKSPACE || node.kind === GROUP)) {
      parent = selected;
    } else {
      parent = node?.placement?.parent;
      if (isPane(nodes, selected)) {
        parent = nodes[parent].placement?.parent;
      }
    }
    // A Satellite Feed holds its own items alone, so what is added beside
    // one of them goes beside the feed (feeds spec §1.3).
    while (nodes[parent]?.source) {
      parent = nodes[parent].placement?.parent;
    }
    return parent && nodes[parent] ? parent : current;
  },

  /**
   * The colour and transparency workspace `id` wears, as `_renderSwitcher`
   * reads them for the workspace a window shows.
   *
   * @param {string} id A workspace id.
   * @returns {Array} `[color, transparency]`, as `_applyWindowTint` takes
   *   them.
   */
  _lookArgsOf(id) {
    const { SvalColor, SvalTree } = this._modules;
    return [
      this.workspaceWindowColor(id),
      SvalColor.transparencyOf(
        SvalTree.appearanceOf(this._nodes, id).transparency
      ),
    ];
  },

  /**
   * Workspace `id`'s page as the panel would draw it, for a swipe's view of
   * it (`SvalPanelSlide`): its pins (`SvalPinsRow.previewOf`), the header
   * and its tab list, drawn in its own look.
   *
   * @param {string} id A workspace id.
   * @returns {Element[]}
   */
  _pageOf(id) {
    const list = this._html("div");
    list.className = "sval-tree";
    const rows = this._rowsOf(id, null);
    const drawn = {
      ends: this._modules.SvalPanelModel.blockEnds(rows),
      surface: this.windowBlockSurface(
        this._lookOf(...this._lookArgsOf(id)).look
      ),
    };
    for (const row of rows) {
      const el = this._rowElement(row, drawn);
      this._paintRowState(el, row);
      list.append(el);
    }
    const pins = this._pins?.previewOf(id);
    const header = this._els.header.cloneNode(true);
    header.style.removeProperty("transform");
    return [pins && !pins.hidden ? pins : null, header, list].filter(Boolean);
  },
});
