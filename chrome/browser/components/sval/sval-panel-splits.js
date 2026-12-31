/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Split view edits from the workspace panel (split-view spec §6): making a
 * split, adding a page to one, separating it, renaming it.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /**
   * "Create Split…" on a tab's row: shows the tab, then opens Firefox's
   * picker beside it as the second pane ({@link openSplitPicker},
   * split-view spec §6.3).
   *
   * @param {object} row A tab's row.
   */
  async _openSplitPicker(row) {
    await this.activate(row);
    await this.openSplitPicker();
  },

  /**
   * The add-split command (`Browser:AddTabSplitView`), Sval's in place of
   * `BrowserCommands.addTabSplitView`: a pane showing Firefox's picker,
   * `about:opentabs`, beside the selected tab, as the rightmost pane of its
   * split while the split has room, or as a split of the two
   * (split-view spec §6.3). The picker's choice then takes the pane's place
   * (`SvalTabBrowser`'s split's `replaceTab`). A full split is left as it
   * is.
   */
  async openSplitPicker() {
    const { SvalPanelModel, SvalTabBrowser } = this._modules;
    const model = SvalTabBrowser.of(window);
    const tab = model.selectedTab;
    if (
      !tab ||
      tab.hidden ||
      (tab.splitview?.tabs.length ?? 0) >= SvalPanelModel.SPLIT_MAX_PANES
    ) {
      return;
    }
    await this.splitWithPage(tab, model.addTrustedTab("about:opentabs"));
  },

  /**
   * Puts `tab`, just opened in the background, beside `viewed` in a split
   * once the tab observer has filed it, in the one write {@link splitBeside}
   * makes, then shows it once the window shows the split, unless the user
   * has gone to another tab since. A tab the tree cannot split stays a tab
   * of its own.
   *
   * @param {object} viewed The tab the user is on.
   * @param {object} tab The new pane's tab.
   */
  async splitWithPage(viewed, tab) {
    const observer = this._observer;
    await observer?.settled();
    const viewedId = observer?.nodeIdFor(viewed);
    const id = observer?.nodeIdFor(tab);
    if (
      viewedId &&
      id &&
      !viewed.closing &&
      !tab.closing &&
      !(await this.splitBeside(viewedId, id))
    ) {
      this._modules.SvalLog.warn("a page asked for in a split stayed a tab");
    }
    await observer?.arranged();
    const model = this._modules.SvalTabBrowser.of(window);
    if (!tab.closing && model.selectedTab === viewed) {
      model.selectedTab = tab;
    }
  },

  /**
   * Separate: the split goes, and its tabs stay where it was, in order, as
   * ordinary tabs (split-view spec §5.2). The window follows the tree.
   *
   * @param {string} split A split's id.
   */
  async separate(split) {
    await this._removeSubtree(split, { keepContents: true });
  },

  /**
   * Closes a split with every page in it, behind the Undo message
   * (`SvalPanelUndo`). Reopening closed tabs brings back the pages alone, and
   * Undo keeps the split, its name, its widths and its place.
   *
   * @param {string} split A split's id.
   * @param {object} [options] As `_deferRemoval` takes them.
   */
  async closeSplit(split, options) {
    await this._deferRemoval(
      this._text("panel-undo-closed-split"),
      [split],
      options
    );
  },

  /**
   * Closes the split `tab` is a pane of, for a control that knows the
   * window's tabs: the header's split menu and the Ctrl+Tab switcher.
   * Firefox closes a split the document does not hold, such as one the
   * document could not take. Neither control is in the tree, so focus stays
   * out of it.
   *
   * @param {object} tab A pane's tab.
   * @returns {Promise<void>}
   */
  closeSplitOf(tab) {
    return this._guard("closing a split", async () => {
      // A split just made is written by the observer's queue.
      await this._observer?.settled();
      const id = this._observer?.nodeIdFor(tab);
      if (id && this._modules.SvalPanelModel.isPane(this._nodes, id)) {
        await this.closeSplit(this._nodes[id].placement.parent, {
          focusTree: false,
        });
      } else {
        tab.splitview?.close();
      }
    });
  },

  /**
   * Rename Split…: sets the split's name. Unlike every other name, an empty
   * one is an answer here: it takes the name away, and the row shows its
   * pages' titles again (split-view spec §6.3).
   *
   * @param {string} split A split's id.
   */
  async _renameSplit(split) {
    const { openSvalDialog, SvalPanelModel } = this._modules;
    const current = this._nodes[split]?.content?.name ?? "";
    const answer = await openSvalDialog(window, {
      icon: "pencil",
      title: this._text("panel-rename-split-title"),
      body: this._text("panel-rename-split-body"),
      // An empty name gives the split back its pages' titles.
      field: {
        label: this._text("panel-name-field"),
        value: current,
        optional: true,
      },
      primary: this._text("panel-rename-confirm"),
    });
    const name = SvalPanelModel.chosenOverName(answer.ok, answer.value);
    if (name === null || name === current) {
      return;
    }
    await this._engine.mutate({
      kind: "rename",
      id: split,
      name,
      now: this._modules.SvalClock.now(),
    });
    await this.refresh();
    this._focusRow(split);
  },

  /**
   * An Alt-click on a tab's row while another is viewed: the one write
   * `SvalPanelModel.altClickSplitOps` gives, after which the window shows
   * the split the tree holds (split-view spec §6.1).
   *
   * @param {object} row The clicked tab's row.
   */
  async _altClickSplit(row) {
    if (await this.splitBeside(this.selection.viewedId(), row.id)) {
      this._focusRow(row.id);
    }
  },

  /**
   * Splits tab `id` with tab `viewed`, the one the user views, in the one
   * write `SvalPanelModel.altClickSplitOps` gives: `id` joins `viewed`'s
   * split as its rightmost pane while the split has room, and the two make a
   * new split, `viewed` on the left, otherwise. The window then shows the
   * split the tree holds (split-view spec §6.1). An Alt-click on a row, and
   * a Quick Peek's "Open in Split" (`SvalQuickPeek`) and a tab dropped on
   * the page (`SvalTabDragOut`), which puts it where it was dropped.
   *
   * @param {string|null} viewed A tab's id.
   * @param {string} id A tab's id.
   * @param {object} [options]
   * @param {number} [options.at] Where `id` goes, counting panes from the
   *   left (`altClickSplitOps`).
   * @returns {Promise<boolean>} whether the split was written.
   */
  async splitBeside(viewed, id, { at = Infinity } = {}) {
    const ops = this._modules.SvalPanelModel.altClickSplitOps(
      this._nodes,
      viewed,
      id,
      () => crypto.randomUUID(),
      { at }
    );
    if (!ops) {
      return false;
    }
    try {
      await this._engine.mutate({
        kind: "batch",
        ops,
        now: this._modules.SvalClock.now(),
      });
    } catch (err) {
      this._logRefusal(id, err);
      await this.refresh();
      return false;
    }
    await this.refresh();
    return true;
  },

  /**
   * Adds tab `tab` to split `split` as its rightmost pane, in the one write
   * `SvalPanelModel.joinSplitOps` gives: "Add to Split" or a drop on the
   * split's row. The window then shows the split the tree holds (split-view
   * spec §6.1).
   *
   * @param {string} split A split's id.
   * @param {string} tab A tab's id.
   */
  async _joinSplit(split, tab) {
    const ops = this._modules.SvalPanelModel.joinSplitOps(
      this._nodes,
      split,
      tab
    );
    if (!ops) {
      return;
    }
    try {
      await this._engine.mutate({
        kind: "batch",
        ops,
        now: this._modules.SvalClock.now(),
      });
    } catch (err) {
      this._logRefusal(tab, err);
      await this.refresh();
      return;
    }
    await this.refresh();
    this._focusRow(tab);
  },

  /**
   * "Add Tab to Split…" on a pane: shows the pane, then adds a pane showing
   * Firefox's picker to its split, as the add-split shortcut does in a split
   * ({@link openSplitPicker}, split-view spec §6.3).
   *
   * @param {object} row A pane's row.
   */
  async _addPickerPane(row) {
    await this.activate(row);
    await this.openSplitPicker();
  },
});
