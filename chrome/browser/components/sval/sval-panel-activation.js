/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Folding in the workspace panel's tree, and going to a tab: a group opened
 * or closed, a tab activated from its row or from elsewhere, and what a
 * pin's page being shown changes in the tree.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

/** How long a read post shows dimmed before it closes. */
const READ_POST_WAIT_MS = 1000;

/** How long a post stays shown before it counts as opened (feeds spec §1.3). */
const POST_OPENED_MS = 3000;

Object.assign(SvalPanel, {
  /**
   * Records a collapse and redraws. Collapse is device-local (spec §5.6), so
   * this never reaches the engine: it goes to `SvalLocalSettings`, saved
   * with the next write, because a collapse that does not survive a restart
   * is not one.
   * Collapsing a group above the selection still draws the selection
   * (`SvalPanelModel.rows`), and opens nothing.
   *
   * @param {string} id A node id.
   * @param {boolean} collapsed
   */
  async _setCollapsed(id, collapsed) {
    this._settings.setCollapsed(id, collapsed);
    this.render();
    this._focusRow(id);
    this._settings.saveSoon();
  },

  /**
   * Repaints what a pin's page being selected or left changes: which row is
   * viewed, and the window's title.
   */
  onPinSelectionChanged() {
    // A pin's page leaves no tab viewed, so a path a collapsed group drew to
    // the selection goes. Leaving the page selects a tab through
    // `SvalPanelSelection.select`.
    if (
      this._pins?.pages.selectedGuid &&
      this._rows.some(row => row.showsSelection)
    ) {
      this.render();
    } else {
      this.selection.paint();
    }
    if (this._titleArgs) {
      this._applyWindowTitle(...this._titleArgs);
    }
  },

  /**
   * Records that a pin's page was just selected in `workspaceId`, for a
   * switch back or a launch to land on (pins spec §5).
   *
   * @param {string} workspaceId
   * @param {string} guid
   */
  notePinViewed(workspaceId, guid) {
    this._settings.setLastPin(workspaceId, guid, this._modules.SvalClock.now());
    this._settings.saveSoon();
  },

  /** Moves focus from the pins row into the tab list (pins spec §12.3). */
  focusTreeFromPins() {
    (
      this._rowElementFor(this._focusedId) ??
      this._rowElementFor(this._rows[0]?.id)
    )?.focus();
  },

  /**
   * Goes to a tab, or folds a container. A workspace or group has no page to
   * open, so Enter on one does the thing it does have. A container is never
   * selected: the selection is the tab the user is viewing.
   *
   * **A row and a `<browser>` are one thing.** A node this window already has a
   * tab for is *shown*, not opened again: the panel is the only tab surface, so
   * two tabs for one row would be one row standing for two pages. A node with no
   * live tab (restored from another device, or one this window has not
   * materialised) gets one lazily through the same call restoration makes
   * (§10.4), which is what makes going to a row cost a page load only when the
   * user goes there.
   *
   * @param {object} row A row.
   */
  /**
   * Points an unloaded Satellite Feed tab back at its item's address, so it
   * loads the item when it loads again, as an unloaded pin loads its saved
   * page (feeds spec §1.3). The tree is written first, and the tab follows
   * it (`SvalRestore.matchNode`, which acts only on a tab with no page).
   *
   * @param {string} id A tab node whose loaded state changed.
   */
  _resetUnloadedFeedTab(id) {
    const node = this._nodes[id];
    const feed = node?.placement?.parent;
    const tab = this._observer?.tabFor(id);
    if (!this._nodes[feed]?.source || !tab) {
      return;
    }
    const item = this._modules.SvalFeeds.current?.itemOf(feed, id);
    if (
      !item?.url ||
      node.content?.url === item.url ||
      !this._modules.SvalFirefox.isLazy(tab)
    ) {
      return;
    }
    const content = {
      ...node.content,
      name: item.title,
      url: item.url,
      icon: null,
      back: [],
      forward: [],
    };
    this._engine
      .mutate({
        kind: "setContent",
        id,
        name: content.name,
        url: content.url,
        icon: null,
        local: true,
        back: [],
        forward: [],
        now: this._modules.SvalClock.now(),
      })
      .then(() => {
        if (this._observer?.tabFor(id) === tab) {
          this._modules.SvalRestore.matchNode(
            window,
            tab,
            { ...node, content },
            id,
            tab.userContextId
          );
        }
        return this.refresh();
      })
      .catch(err =>
        this._modules.SvalLog.warn(
          `feeds: an unloaded tab kept its page: ${this._modules.SvalLog.errorName(err)}`
        )
      );
  },

  /**
   * Follows the tab shown for a Satellite Feed's items: an item shown for
   * `POST_OPENED_MS` is opened, which clears its dot, and an opened item
   * the window leaves for another tab has been read (feeds spec §1.3). The
   * wait keeps a post Firefox shows on its own, as after the shown tab
   * closes, from counting as read.
   *
   * @param {?string} id The node of the tab now shown.
   */
  _noteFeedReading(id) {
    const feeds = this._modules.SvalFeeds.current;
    if (!feeds) {
      return;
    }
    const feedOf = node =>
      this._nodes[this._nodes[node]?.placement?.parent]?.source
        ? this._nodes[node].placement.parent
        : null;
    const reading = this._readingItem;
    this._readingItem = null;
    this._keepReadPost(id);
    if (reading && reading.id !== id && feeds.hidesRead(reading.feed)) {
      this._leaveReadPost(reading);
    }
    clearTimeout(this._openingItem);
    this._openingItem = null;
    const feed = id ? feedOf(id) : null;
    if (feed) {
      this._openingItem = setTimeout(() => {
        this._openingItem = null;
        feeds.markOpened(feed, id);
        this._readingItem = { id, feed };
      }, POST_OPENED_MS);
    }
  },

  /**
   * A read post on a feed that hides read posts dims and greys for a
   * moment, so the user sees which post is going, then closes as its
   * Close button would (feeds spec §4).
   *
   * @param {{id: string, feed: string}} post
   */
  _leaveReadPost({ id, feed }) {
    // Read posts waiting to close, to their timers.
    this._readPosts ??= new Map();
    this._rowElementFor(id)?.setAttribute("data-read-leaving", "");
    this._readPosts.set(
      id,
      setTimeout(() => this._closeReadPost(id, feed), READ_POST_WAIT_MS)
    );
  },

  /**
   * Closes read post `id`, unless the user went back to it. A post under
   * the pointer waits for the pointer to leave it, so no row moves under
   * the pointer.
   *
   * @param {string} id
   * @param {string} feed
   */
  _closeReadPost(id, feed) {
    if (!this._readPosts?.get(id)) {
      return;
    }
    const row = this._rowElementFor(id);
    if (row?.matches(":hover")) {
      row.addEventListener("mouseleave", () => this._closeReadPost(id, feed), {
        once: true,
      });
      return;
    }
    // The post stays dimmed through its close: a repaint before then would
    // show it in full color for a moment.
    if (
      this._modules.SvalFeeds.current?.markRead(feed, id) &&
      this._nodes[id]
    ) {
      // Closing: no timer left, and no second close.
      this._readPosts.set(id, null);
      this._close(id).finally(() => this._readPosts.delete(id));
    } else {
      this._keepReadPost(id);
    }
  },

  /**
   * Keeps post `id` in its feed: the user went back to it, or marked it
   * unread.
   *
   * @param {?string} id
   */
  _keepReadPost(id) {
    if (!this._readPosts?.has(id)) {
      return;
    }
    clearTimeout(this._readPosts.get(id));
    this._readPosts.delete(id);
    this._rowElementFor(id)?.removeAttribute("data-read-leaving");
  },

  async activate(row) {
    const { TAB } = this._modules.SvalTree;
    if (row.kind !== TAB) {
      await this._setCollapsed(row.id, row.expanded);
      return;
    }
    await this.selection.select(row.id);
    this._modules.SvalPanelReveal.dismiss(window);
    this._settings.setLastActive(row.id, this._modules.SvalClock.now());
    this._settings.saveSoon();
    // A row the user goes to may be a use (idle-tab archive spec §4.1). Its
    // tab is selected after the awaits above, where Gecko no longer handles
    // the click, so `SvalTabs` does not count the selection itself.
    this._observer?.noteUse(row.id);

    if (this._observer?.selectNode(row.id)) {
      return;
    }
    // A tab in an agent's popup is already open there. Opened here too, it
    // would be a second copy of the page.
    for (const win of this._modules.BrowserWindowTracker.orderedWindows) {
      if (
        !win.closed &&
        !win.toolbar.visible &&
        win.SvalPanel?.observer?.selectNode(row.id)
      ) {
        win.focus();
        return;
      }
    }
    const node = this._nodes[row.id];
    if (!node?.content?.url) {
      return;
    }
    // An isolated tab opens in its own jar, every other tab in the jar the
    // window's new tabs take.
    this._modules.SvalRestore.materialise(
      window,
      node,
      row.id,
      !this._isPrivate && node.lifecycle?.isolated
        ? this._modules.SvalWorkspaceJar.tabJar(row.id)
        : (this._modules.SvalTabBrowser.of(window).defaultUserContextId ?? 0)
    );
  },

  /**
   * Goes to an open tab of any workspace, as the address bar's open-tab row
   * does (launcher spec §6): the tab is selected as a click on its row
   * selects it ({@link activate}), in the window that shows its workspace.
   *
   * A workspace another window shows is that window's (spec §10.7), so that
   * window is brought forward and selects the tab, and this one stays where
   * it is. An agent's workspace no window shows gets a window of its own:
   * the Launcher never puts the user to work in an agent's workspace
   * (launcher spec §6), as does any workspace at `newWindow`. Any other
   * workspace is switched to here, through `SvalWindowWorkspace.switchTo`. The tab is marked used before a switch, so the window
   * that shows the workspace selects it as it starts or is handed over
   * (`SvalWindowWorkspace.whereLeft`), and no other tab of the workspace loads
   * on the way.
   *
   * Nothing here makes a node: a tab gone from the tree since its row was
   * drawn is not gone to.
   *
   * @param {string} id A tab's node id.
   * @param {object} [options]
   * @param {object|null} [options.leaving] An empty tab the row was picked
   *   in, closed once the window has gone to the tab
   *   ({@link _closeLeftTab}).
   * @param {boolean} [options.newWindow] Whether a workspace of another
   *   tab that no window shows opens in a window of its own.
   * @returns {Promise<boolean>} whether a window went to the tab.
   */
  async goToTab(id, { leaving = null, newWindow = false } = {}) {
    const leftId = leaving ? this._observer?.nodeIdFor(leaving) : null;
    const went = await this._goToTabOnce(id, newWindow);
    if (went && leaving) {
      await this._closeLeftTab(leaving, leftId);
    }
    return went;
  },

  /**
   * Goes to a pin's page: its pin is selected in this window's workspace
   * when that workspace shows the page, and otherwise in the first workspace
   * that does, in the window that shows it or here after a switch, as
   * {@link goToTab} goes to a workspace's tab.
   *
   * @param {object} tab A pin's page, in any window.
   * @param {object} [options]
   * @param {object|null} [options.leaving] As {@link goToTab}'s.
   * @returns {Promise<boolean>} whether a window went to it.
   */
  async goToPinPage(tab, { leaving = null } = {}) {
    const leftId = leaving ? this._observer?.nodeIdFor(leaving) : null;
    const went = await this._goToPinPageOnce(tab);
    if (went && leaving) {
      await this._closeLeftTab(leaving, leftId);
    }
    return went;
  },

  /**
   * The workspace {@link goToPinPage} shows a pin's page in: this window's,
   * else the first no other window shows, else the first.
   *
   * @param {object} tab A pin's page, in any window.
   * @returns {string|null} null when no workspace shows it.
   */
  workspaceOfPinPage(tab) {
    const showing = this._inMemory
      ? null
      : this._pins?.workspacesShowing(
          this._modules.pinGuidOf(tab),
          tab.userContextId
        );
    if (!showing?.length) {
      return null;
    }
    const elsewhere = this._workspace.shownElsewhere();
    return (
      showing.find(id => id === this._workspace.id || !elsewhere.has(id)) ??
      showing[0]
    );
  },

  /**
   * {@link goToPinPage}, without the tab it leaves.
   *
   * @param {object} tab
   * @returns {Promise<boolean>}
   */
  async _goToPinPageOnce(tab) {
    const guid = this._modules.pinGuidOf(tab);
    const workspace = this.workspaceOfPinPage(tab);
    if (!workspace) {
      return false;
    }
    const shownBy =
      workspace === this._workspace.id
        ? null
        : this._workspace.shownElsewhere().get(workspace);
    if (shownBy) {
      shownBy.focus();
      return shownBy.SvalPanel.goToPinPage(tab);
    }
    if (
      workspace !== this._workspace.id &&
      !(await this._workspace.switchTo(workspace))
    ) {
      return false;
    }
    const pin = this._pins.pinOf(guid);
    if (!pin) {
      return false;
    }
    this._pins.select(pin);
    return true;
  },

  /**
   * {@link goToTab}, without the tab it leaves.
   *
   * @param {string} id A tab's node id.
   * @param {boolean} newWindow
   * @returns {Promise<boolean>}
   */
  async _goToTabOnce(id, newWindow) {
    if (!this._engine) {
      return false;
    }
    const { agentLabelOf } = this._modules.SvalPanelModel;
    const { TAB, workspaceOfNode } = this._modules.SvalTree;
    const nodes = (await this._engine.tree()).nodes ?? {};
    if (nodes[id]?.kind !== TAB) {
      return false;
    }
    const workspace = workspaceOfNode(nodes, id);
    const row = { id, kind: TAB };
    if (workspace === this._workspace.id) {
      await this.activate(row);
      return true;
    }
    if (!workspace || this._inMemory) {
      return false;
    }
    const shownBy = this._workspace.shownElsewhere().get(workspace);
    if (shownBy) {
      shownBy.focus();
      // A window still starting selects what its start restores.
      if (this._modules.SvalWindowWorkspace.of(shownBy).id !== workspace) {
        return false;
      }
      await shownBy.SvalPanel.activate(row);
      return true;
    }
    // Before the switch, which is what lets the hand-over select it. Past
    // the checks above, the switch fails only for a workspace deleted
    // meanwhile, which takes the tab and its mark with it.
    this._settings.setLastActive(id, this._modules.SvalClock.now());
    if (newWindow || agentLabelOf(nodes, workspace) !== null) {
      return this.switcher.openInNewWindow(workspace) !== null;
    }
    if (!(await this._workspace.switchTo(workspace))) {
      return false;
    }
    await this.activate(row);
    return true;
  },

  /**
   * Closes the empty tab an open-tab row was picked in, as Firefox closes it
   * after a switch to a tab (`UrlbarInput.pickResult`), so ⌘T, two letters
   * and Enter leave no blank tab behind.
   *
   * A tab still in its window closes as any tab does, which removes its
   * node. A window's last tab stays: closing it would close the window, or
   * open a new blank tab in its place. Last is counted among the tabs on
   * screen, as `gBrowser.removeTab` counts it, because the window also
   * holds the hidden tabs of the workspaces it showed before. A switch of workspace takes the tab
   * out of the window and leaves its node in the workspace left
   * (`SvalTabObserver.releaseTabsOutside`), so the node is removed instead.
   *
   * @param {object} tab The empty tab.
   * @param {string|null} id Its node, read before the window went anywhere.
   */
  async _closeLeftTab(tab, id) {
    const { SvalTabBrowser } = this._modules;
    const win = tab.documentGlobal;
    if (!!SvalTabBrowser.of(win) && SvalTabBrowser.of(win).tabs.includes(tab)) {
      if (SvalTabBrowser.of(win).visibleTabs.some(other => other !== tab)) {
        await SvalTabBrowser.of(win).closeTabs([tab]);
      }
      return;
    }
    if (!id) {
      return;
    }
    const nodes = (await this._engine.tree()).nodes ?? {};
    await this._modules.SvalTabs.removeNodes(
      this._engine,
      this._settings,
      nodes,
      [id]
    );
    await this.refresh();
  },

  /**
   * Undo close tab's key, which Firefox's
   * `SessionWindowUI.restoreLastClosedTabOrWindowOrSession` hands to a
   * window that shows a workspace: the observer reopens that workspace's
   * last closed tab (`SvalTabs`' `reopenClosedTab`). The History panel's
   * Closed Tabs names the closed tab by its `closedId`.
   *
   * @param {number} [closedId] The session store's `closedId` of the closed
   *   tab to reopen, in place of the workspace's last.
   * @returns {boolean} whether the window took the key, so Firefox reopens
   *   nothing of its own.
   */
  reopenClosedTab(closedId = null) {
    if (!this._observer) {
      return false;
    }
    this._observer.reopenClosedTab(closedId);
    return true;
  },

  /**
   * Undo close tab's key while this window's latest close still waits for
   * its delete (`SvalTabs`' `undoPendingClose`), which Firefox's
   * `SessionWindowUI.restoreLastClosedTabOrWindowOrSession` asks first,
   * since Firefox keeps no closed tab for it yet.
   *
   * @returns {boolean} whether a close was waiting, so Firefox reopens
   *   nothing of its own.
   */
  undoPendingClose() {
    return this._observer?.undoPendingClose() ?? false;
  },

  /**
   * Undo close tab's key while the Undo message holds back tabs or a split
   * the user closed: Undo, since those are the tabs closed last.
   *
   * @returns {boolean} whether the key was taken.
   */
  undoHeldClose() {
    if (!this._holdsClosedTabs()) {
      return false;
    }
    this._guard("undoing a close", () => this.undo.take());
    return true;
  },

  /**
   * @returns {boolean} whether the Undo message holds back tabs or a split
   *   the user closed.
   */
  _holdsClosedTabs() {
    const { held } = this.undo;
    return !!held?.closesTabs && !held.settled;
  },

  /**
   * Whether a menu's Reopen Last Closed Tab has a tab to reopen, as
   * {@link undoHeldClose} and Firefox's recently-closed list have it.
   *
   * @returns {boolean}
   */
  canReopenTab() {
    return (
      this._holdsClosedTabs() ||
      !!this._modules.SvalHistorySidebar.closedTabs(window).length
    );
  },
});
