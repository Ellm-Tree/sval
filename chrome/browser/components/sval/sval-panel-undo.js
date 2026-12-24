/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Deleting document nodes behind the panel's Undo message
 * (`SvalPanelUndo`): several tabs, a split, a group or a Workspace leave the
 * panel at once, their tabs hidden and unloaded, and the delete is made when
 * the message goes.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /**
   * The message's live region, always in the panel so a screen reader
   * announces what is put in it (`role="status"`, as the picker's toast).
   *
   * @returns {Element}
   */
  _buildUndoRegion() {
    this.undo.watch();
    return this._modules.htmlElement(document, "div", {
      attrs: { class: "sval-undo-region", role: "status" },
    });
  },

  /**
   * Holds back the delete of nodes in the document: several tabs, a split, a
   * group, or a Workspace, with everything inside each.
   *
   * Their rows leave at once. Their tabs in this window are hidden, and
   * unloaded once the message shows, so a deleted tab plays nothing and
   * holds no memory while the message shows; the tab on screen hands over first to the tab a close
   * would land on (`_findTabToBlurTo`), or to a new home tab when they are
   * every tab the window has (`keepOneTab`). A Workspace the window shows
   * is left as a switch leaves one (`SvalWindowWorkspace.resolve`), and any of
   * its tabs a window kept loaded is unloaded.
   *
   * Before any of it, each tab's page is asked whether it may close
   * (`_pagesLetGo`), and Stay on Page holds nothing back and deletes nothing.
   *
   * @param {string} text What went, in a few words.
   * @param {string[]} ids Node ids, all tabs or one container, a split
   *   among them.
   * @param {object} [options]
   * @param {boolean} [options.keepContents] The group's contents move out
   *   to its parent when the delete is made, and show there meanwhile.
   * @param {Function} [options.save] Writes a copy of the nodes elsewhere
   *   once their pages let go and before their rows leave, answering a
   *   function that takes the copy back, which Undo calls. Nothing is held
   *   back when it answers none.
   * @param {boolean} [options.focusTree] Gives focus to the row that takes
   *   the place of what went.
   * @param {?object} [options.hidden] What {@link _hideTabsForDelete}
   *   answered for tabs the close hid before it was held.
   */
  async _deferRemoval(
    text,
    ids,
    { keepContents = false, save = null, focusTree = true, hidden = null } = {}
  ) {
    await this.undo.commit();
    await this._observer?.settled();
    if (!keepContents && !(await this._pagesLetGo(ids))) {
      return;
    }
    const { rowIndexIn } = this._modules.SvalPanelModel;
    const { SPLIT, TAB, WORKSPACE, descendantIds } = this._modules.SvalTree;
    const present = ids.filter(id => this._nodes[id]);
    if (!present.length) {
      return;
    }
    const takeBackSave = save ? await save() : null;
    if (save && !takeBackSave) {
      return;
    }
    const workspace = this._nodes[present[0]].kind === WORKSPACE;
    const going = keepContents
      ? present
      : [
          ...present.flatMap(each => descendantIds(this._nodes, each)),
          ...present,
        ];
    const index = rowIndexIn(this._rows, present[0]);
    const pending = {
      tree: { ids: present, keepContents, workspace },
      closesTabs: present.every(id =>
        [SPLIT, TAB].includes(this._nodes[id].kind)
      ),
      tabs: [],
      home: null,
      selected: null,
      showing: workspace && present.includes(this._workspace.id),
      shownElsewhere: workspace
        ? (this._workspace.shownElsewhere().get(present[0]) ?? null)
        : null,
    };
    pending.undo = async () => {
      await takeBackSave?.();
      await this._undoTreeRemoval(pending);
    };
    pending.going = going;
    pending.commit = options => this._commitTreeRemoval(pending, options);
    await this.undo.defer(text, pending, async () => {
      if (!workspace && !keepContents) {
        Object.assign(pending, hidden ?? this._hideTabsForDelete(going));
      }
      await this.refresh();
      if (focusTree && index >= 0 && !workspace) {
        const landing = this._rows[Math.min(index, this._rows.length - 1)];
        // Focus leaves the tree where it is, as after a close made at once
        // (`_removeSubtree`): the tab selected in the closed ones' place
        // has scrolled the tree to its own row.
        this._focusRow(landing?.id, { preventScroll: true });
        // The tab switch the delete started can end after this and give the
        // page focus, which keeps the undo key from the message. The tree
        // takes it back while the message shows.
        if (pending.selected) {
          this._modules.SvalTabBrowser.of(window).afterTabSwitch(() => {
            const { focusedElement } = document.commandDispatcher;
            if (
              this.undo.held === pending &&
              focusedElement?.localName === "browser"
            ) {
              this._focusRow(landing?.id, { preventScroll: true });
            }
          });
        }
      }
      if (workspace) {
        this._refreshOtherWindows();
      }
    });
    // The unload follows the message, since it waits for each page's
    // process to hand over the page's session state
    // (`SvalFirefox.unloadForDelete`). Undo, or the delete made first,
    // leaves the tabs to them. A page holding text the user typed stays
    // loaded, muted, so Undo gives it back as it was, rich text editors
    // and the page's own state included ({@link _keepsLoaded}).
    if (pending.settled) {
      return;
    }
    const tabs = workspace ? this._tabsOfNodes(going) : pending.tabs;
    pending.muted = [];
    await Promise.all(
      tabs.map(async tab => {
        await this._flushTyping(tab);
        if (pending.settled) {
          return null;
        }
        if (!this._keepsLoaded(tab)) {
          return this._modules.SvalFirefox.unloadForDelete(
            tab.documentGlobal,
            tab
          );
        }
        // Only a tab playing sound is muted, as Firefox's own tab close
        // mutes one (`removeTab`), and transiently: the session store keeps
        // no record of it (`TabState`), so the tab reopens with its sound.
        if (tab.hasAttribute("soundplaying") && !tab.linkedBrowser.audioMuted) {
          tab.linkedBrowser.mute(true);
          pending.muted.push(tab);
        }
        return null;
      })
    );
  },

  /**
   * Hides this window's tabs for `ids`, handing the tab on screen over
   * first, since `hideTab` declines the selected tab.
   *
   * @param {string[]} ids Node ids.
   * @returns {{tabs: object[], home: object|null, selected: object|null}}
   *   the tabs hidden, the home tab opened for the window's sake, and the
   *   tab that was on screen when it was among them.
   */
  _hideTabsForDelete(ids) {
    const { SvalTabBrowser } = this._modules;
    const tabs = ids.map(id => this._observer?.tabFor(id)).filter(Boolean);
    if (!tabs.length) {
      return { tabs, home: null, selected: null };
    }
    const selected = tabs.includes(SvalTabBrowser.of(window).selectedTab)
      ? SvalTabBrowser.of(window).selectedTab
      : null;
    let home = this._observer.keepOneTab(ids);
    if (selected && SvalTabBrowser.of(window).selectedTab === selected) {
      let next = SvalTabBrowser.of(window)._findTabToBlurTo(selected, [
        ...tabs,
      ]);
      if (!next) {
        home = this._observer.openUnfiledTab();
        next = home;
      }
      if (next && SvalTabBrowser.of(window).selectedTab !== next) {
        SvalTabBrowser.of(window).selectedTab = next;
      }
    }
    for (const tab of tabs) {
      this._modules.SvalFirefox.hideForDelete(window, tab);
    }
    return { tabs, home, selected };
  },

  /**
   * Every normal window's tabs for `ids`, such as the tabs a switch kept
   * loaded for a Workspace (`hideForWorkspace`).
   *
   * @param {string[]} ids Node ids.
   * @returns {object[]}
   */
  _tabsOfNodes(ids) {
    const wanted = new Set(ids);
    const tabs = [];
    const { SvalTabBrowser, SvalTabs } = this._modules;
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      const strip = SvalTabBrowser.of(win) ? SvalTabBrowser.of(win).tabs : [];
      for (const tab of strip) {
        if (wanted.has(SvalTabs.nodeIdOf(tab))) {
          tabs.push(tab);
        }
      }
    }
    return tabs;
  },

  /**
   * Undo of a held-back delete of nodes: their rows and tabs show again where
   * they were, each tab loading when it is next selected. The tab that was
   * on screen is selected again, and a home tab opened for the window's sake
   * closes if nobody used it (`tab.isEmpty`). A Workspace this window or
   * another showed is shown there again.
   *
   * @param {object} pending What {@link _deferRemoval} held back.
   */
  async _undoTreeRemoval(pending) {
    const { SvalTabBrowser } = this._modules;
    const { isHiddenForDelete } = this._modules.SvalFirefox;
    for (const tab of pending.tabs) {
      if (!tab.closing && isHiddenForDelete(tab)) {
        SvalTabBrowser.of(window).showTab(tab);
      }
    }
    for (const tab of pending.muted ?? []) {
      if (!tab.closing) {
        tab.linkedBrowser.unmute();
      }
    }
    await this.refresh();
    if (pending.tree.workspace) {
      this._refreshOtherWindows();
    }
    if (pending.selected && !pending.selected.closing) {
      SvalTabBrowser.of(window).selectedTab = pending.selected;
    }
    const { home } = pending;
    if (home && !home.closing && home.isEmpty) {
      SvalTabBrowser.of(window).removeTab(home);
    }
    const [id] = pending.tree.ids;
    if (pending.showing && this._treeNodes[id]) {
      await this._workspace.switchTo(id);
    }
    // The window that showed it, if still open, shows it again.
    const other = pending.shownElsewhere?.closed
      ? null
      : pending.shownElsewhere;
    if (other?.SvalPanel?._engine && this._treeNodes[id]) {
      await this._modules.SvalWindowWorkspace.of(other).switchTo(id);
    }
  },

  /**
   * Makes a held-back delete of nodes ({@link _deleteNodes}), from the
   * document as it stands when the message goes.
   *
   * @param {object} pending What {@link _deferRemoval} held back.
   * @param {object} options
   * @param {boolean} options.closing As `SvalPanelUndo.commit`.
   * @param {boolean} options.inUnload As `SvalPanelUndo.commit`.
   * @returns {Promise<void>|Array<Promise|Function>} the delete, or with
   *   `closing` its steps (`finishBeforeShutdown`).
   */
  _commitTreeRemoval(pending, { closing, inUnload }) {
    if (closing) {
      return this._deleteNodes(pending, this._treeNodes, { closing, inUnload });
    }
    return (async () => {
      await this._observer?.settled();
      const nodes = (await this._engine.tree()).nodes ?? {};
      await this._deleteNodes(pending, nodes);
    })();
  },

  /**
   * Deletes nodes from the document and closes this window's tabs for them:
   * the one place a delete the user asked for is made, at once
   * (`_removeSubtree`) or when the Undo message goes
   * ({@link _commitTreeRemoval}).
   *
   * The engine deletes each node with everything the document holds beneath
   * it (`SvalTabs.removeNodes`), or moves a container's contents out to its
   * parent first (`removeKeepingChildren`), each in one call, so no peer
   * reads a container half emptied. Each tab closes as a person's close
   * does, shown first if the Undo message hid it, so Firefox's
   * recently-closed list can hand it back (`SvalTabObserver.closeNodes`).
   * An agent paired with a deleted Workspace is no longer paired, unless the
   * user lets it connect without asking (agent-control spec §5.1).
   *
   * @param {object} removal What goes.
   * @param {object} removal.tree `{ ids, keepContents, workspace }`: the
   *   nodes to delete, whether what is inside the one container moves out
   *   to its parent, and whether it is a Workspace.
   * @param {string[]} removal.going The nodes whose tabs close.
   * @param {object[]} removal.tabs The tabs hidden for it in this window.
   * @param {boolean} removal.closesTabs Whether it is tabs or a split the
   *   user closed.
   * @param {object} nodes The document's nodes as read before the delete.
   * @param {object} [options]
   * @param {boolean} [options.closing] As `SvalPanelUndo.commit`.
   * @param {boolean} [options.inUnload] As `SvalPanelUndo.commit`.
   * @returns {Promise<void>|Array<Promise|Function>} the delete, or with
   *   `closing` its steps (`finishBeforeShutdown`).
   */
  _deleteNodes(removal, nodes, { closing = false, inUnload = false } = {}) {
    const { going } = removal;
    const { ids, keepContents, workspace } = removal.tree;
    // The delete's posted write, then what follows it.
    const remove = () => {
      if (keepContents) {
        const [id] = ids;
        if (!nodes[id]) {
          return [];
        }
        return [
          this._engine.mutate({ kind: "removeKeepingChildren", id }),
          () => this._settings.forgetNode(id),
        ];
      }
      return [
        this._modules.SvalTabs.removeNodes(
          this._engine,
          this._settings,
          nodes,
          ids
        ),
      ];
    };
    const closeTabs = () => {
      const { isHiddenForDelete } = this._modules.SvalFirefox;
      for (const tab of removal.tabs) {
        if (!tab.closing && isHiddenForDelete(tab)) {
          this._modules.SvalTabBrowser.of(window).showTab(tab);
        }
      }
      if (!keepContents) {
        this._observer?.closeNodes(going, nodes);
      }
    };
    // A group or a Workspace deleted with what is in it is backed up first,
    // so Restore Workspaces from Backup… brings it back once Undo has gone.
    // The worker takes the backup before the delete posted after it. Closed
    // tabs and splits take none, since only the newest few are kept and
    // everyday closes would push out a deleted Workspace's.
    const backUp = () => {
      if (
        this._inMemory ||
        keepContents ||
        removal.closesTabs ||
        going.length <= ids.length
      ) {
        return [];
      }
      return [
        this._engine
          .backUpBeforeDelete(this._modules.SvalTree.SYNC_DOCUMENT)
          .catch(err =>
            this._modules.SvalLog.warn(
              `no backup before a delete: ${this._modules.describeError(err)}`
            )
          ),
      ];
    };
    const after = () => {
      // Read as stored, so a selection already gone from `_nodes` is cleared
      // with the rest.
      const selected = this._settings.selectionIn(this._workspace.id);
      if (going.includes(selected)) {
        this._settings.setSelection(this._workspace.id, null);
      }
      this._settings.saveSoon();
      if (workspace) {
        return this._modules.SvalAgents.store?.workspaceDeleted(ids[0]);
      }
      return undefined;
    };
    if (closing) {
      const backedUp = backUp();
      // Posted before the closes, so each close's own delete finds its node
      // gone (`SvalTabObserver.#remove` reads the document first).
      const removed = remove();
      if (!inUnload) {
        closeTabs();
      }
      return [...backedUp, ...removed, after];
    }
    return (async () => {
      backUp();
      const [removed, then] = remove();
      await removed;
      then?.();
      closeTabs();
      await after();
    })();
  },

  /** Redraws every normal window's pins row. */
  renderPinsEverywhere() {
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      win.SvalPanel?._pins?.render();
    }
  },

  /** Redraws every other normal window's panel. */
  _refreshOtherWindows() {
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      if (win !== window && win.SvalPanel?._engine) {
        win.SvalPanel.refresh().catch(err =>
          this._modules.SvalLog.error(
            `redrawing another window failed: ${this._modules.describeError(err)}`
          )
        );
      }
    }
  },
});
