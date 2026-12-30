/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Bringing the workspace panel up: on the profile's engine, with its sync
 * pass, restore and tab observer in order, or on a tree in memory for a
 * private or automated window, and trying again after a failed pass.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /**
   * How long a device whose startup pass failed waits before its first retry.
   *
   * Until the first pass succeeds this is the only clock the device has: the
   * engine's exchanges with the shared folder once a window's tabs are
   * attached (`SvalEngine.addFlusher`), which a failed start never gets to.
   */
  _startRetryMs: 5000,

  /**
   * The longest a retry waits.
   *
   * **The wait doubles up to this and then holds**, because the two cases the
   * retry has to serve want opposite things. A cloud folder that needs a
   * minute to deliver a file is why the retry exists, and it wants the first
   * tries close together; a path that is permanently wrong, such as a folder
   * deleted or a volume never mounted, is served just as well by a try a
   * minute, and five seconds forever costs a disk hit every five seconds for
   * the life of the session. A minute's ceiling keeps the device looking
   * indefinitely, so a folder that comes back is still noticed without anyone
   * pressing anything.
   */
  _startRetryMaxMs: 60000,

  /** What the next retry will wait, in milliseconds. Doubles on each failure. */
  _startRetryWaitMs: null,

  /** The pending startup retry's timer, or null. */
  _startRetryTimer: null,

  /**
   * Says that startup did not finish, in the critical dialog (messages spec
   * §4). A sync key that cannot be read never gets here: the panel starts
   * without syncing and its indicator says so. Nothing tries startup again
   * after a throw (`_scheduleStartRetry` is for a failed pass), so the dialog
   * offers a restart.
   *
   * @param {Error} err What `_start` threw.
   */
  _startFailed(err) {
    this._modules.SvalLog.error(
      `the panel failed to start: ${this._modules.describeError(err)}`
    );
    this._modules.SvalCritical.show(window, {
      kind: "open",
      cause: this._localCause(err),
    });
    // What the window drew at its load was the Workspace this start would
    // have shown.
    if (this._firstDraw || this._landingPin) {
      this._firstDraw = null;
      this._landingPin = null;
      this.render();
    }
    this.drawIndicator();
  },

  /**
   * Why this device's own copy failed (messages spec §4), from the error's
   * name and the free space on the profile's volume.
   *
   * @param {Error} err A failed pass's or startup's error.
   * @returns {string|null} A `SvalPanelModel.localCause`.
   */
  _localCause(err) {
    let free = Infinity;
    try {
      free = Services.dirsvc.get("ProfD", Ci.nsIFile).diskSpaceAvailable;
    } catch {
      // A volume that cannot say leaves the error's name to decide.
    }
    return this._modules.SvalPanelModel.localCause(err?.code ?? null, free);
  },

  /**
   * Starts the panel on a tree in memory: in a private window
   * (private-windows spec), or one a WebDriver client opened
   * (`SvalWebDriver`).
   *
   * The window shows one temporary workspace of its own tabs, on the
   * session's tree and settings, which hold everything in memory and cannot
   * write. Nothing of the profile's saved, synced state starts here: no
   * engine, no identity, no restore, no sync, no agents, no settings sync, no
   * push, and no record of which workspace the window shows.
   *
   * @param {object} session `SvalPrivateSession`, or what
   *   `SvalWebDriver.sessionFor` answers.
   * @param {object} options
   * @param {boolean} options.isPrivate Whether the window is private.
   */
  async _startInMemory(session, { isPrivate }) {
    this._inMemory = true;
    this._workspace.inMemory = true;
    this._isPrivate = isPrivate;
    // The same browser as any other window: the region says nothing about
    // what is browsed here.
    this._applyRegion();
    const container = document.getElementById("sval-panel-container");
    if (!container) {
      throw new Error("panel container missing");
    }
    if (window.closed) {
      return;
    }
    // Registered before the session is joined, so a window that closes while
    // it starts still gives its workspace back.
    let forgetChanges = () => {};
    window.addEventListener(
      "unload",
      () => {
        // The observer's last flush settles first, so nothing it still has
        // queued lands after the workspace has gone. `detach` never rejects.
        // The session waits for it: this window's own callbacks stop running
        // once its document has gone, which the flush can outlast.
        const flushed = this._observer?.detach();
        forgetChanges();
        session
          .releaseWindow(window, { after: flushed })
          .catch(err =>
            this._modules.SvalLog.warn(
              `could not drop an in-memory window's workspace: ${this._modules.describeError(err)}`
            )
          );
      },
      { once: true }
    );
    // The profile's side and width are read only by the window that starts a session,
    // while the session's worker loads.
    const joined = await session.forWindow(window, {
      layout: () => this._profileLayout(),
    });
    if (window.closed) {
      return;
    }
    this._engine = joined.tree;
    this._settings = joined.settings;
    this._memoryNodeIds = joined.nodeIds;
    this._build(container);
    // Another window's change, such as a tab dragged out of this one, is
    // drawn here as it happens.
    forgetChanges = joined.tree.addChangeListener(() =>
      this._refreshIfChanged().catch(err =>
        this._modules.SvalLog.warn(
          `could not redraw after an in-memory change: ${this._modules.describeError(err)}`
        )
      )
    );
    this._applyPlacement();
    this._hideSwitcher();
    this.drawIndicator();
    // A profile whose windows are all private never reaches `_start`, and
    // private windows are where Kagi's header matters. Once per process.
    this._modules.SvalKagi.watchSearch(
      this._modules.SvalSettingsSync.searchService()
    );
    if (isPrivate) {
      this._syncWhileOpen();
    }
    this._workspace.setShown(joined.workspaceId);
    this._modules.SvalDownloadWorkspaces.workspaceShown(window);
    await this._attachTabs();
    await this.refresh();
  },

  /**
   * Keeps the profile syncing while this private window is open, with no
   * normal window needed: the engine's clock exchanges files with the shared
   * folder only while it has a flusher (`SvalEngine.addFlusher`), and this
   * window has nothing of its own to write. During first run nothing syncs.
   */
  async _syncWhileOpen() {
    await this._modules.SvalSession.launched;
    const { SvalEngine } = this._modules;
    const engine = SvalEngine.sharedInstance;
    if (window.closed || !engine || !SvalEngine.pastFirstRun) {
      return;
    }
    const stop = engine.addFlusher(() => {});
    window.addEventListener("unload", stop, { once: true });
  },

  /**
   * Which side the profile's panel is on and how wide it is, read without
   * writing: the private path never opens `SvalLocalSettings`, which moves a
   * damaged file aside.
   *
   * @returns {Promise<{placement: string, panelWidth: number|null}>}
   */
  async _profileLayout() {
    let stored = null;
    try {
      stored = await IOUtils.readJSON(
        this._modules.SvalLocalSettings.profilePath()
      );
    } catch {}
    return this._modules.SvalLocalSettings.layoutOf(stored);
  },

  /**
   * Takes the switcher out of an in-memory window: it is where a saved
   * workspace is made, and this window's are never saved.
   */
  _hideSwitcher() {
    const { switcher } = this._els;
    switcher.hidden = true;
    // The bar holds the switcher and nothing else, and an empty bar would
    // still take a row of the panel.
    switcher.parentElement.hidden = true;
  },

  /**
   * Draws the panel as the window loads, before its first paint, from what
   * the process already holds: the profile's engine with its document read,
   * the tree it last answered (`SvalTreeSnapshot`) and the profile's
   * settings. It draws the Workspace the window's start comes to, as
   * `SvalWindowWorkspace.resolve` picks it, or with none free the nameless
   * one `adoptOrCreate` makes, and writes nothing. The start draws over it
   * from the engine once the window shows its Workspace.
   *
   * A window draws nothing here before first run has ended, before the
   * engine has read the document or while the document holds no Workspace,
   * and on a tree in memory.
   */
  drawBeforeFirstPaint() {
    const { SvalEngine, SvalLocalSettings, SvalPanelModel, SvalTree } =
      this._modules;
    if (
      this.built ||
      !window.toolbar.visible ||
      window.PrivateBrowsingUtils.isWindowPrivate(window) ||
      this._modules.SvalWebDriver.sessionFor(window)
    ) {
      return;
    }
    const engine = SvalEngine.sharedInstance;
    const settings = SvalLocalSettings.openedProfile();
    if (
      !engine ||
      !settings ||
      !SvalEngine.pastFirstRun ||
      !engine.hasRead(SvalTree.SYNC_DOCUMENT)
    ) {
      return;
    }
    const nodes = this._modules.latestNodes(engine);
    if (!nodes || !SvalTree.workspaceIds(nodes).length) {
      return;
    }
    const container = document.getElementById("sval-panel-container");
    if (!container) {
      return;
    }
    const handed = SvalPanelModel.pendingHandOffs().find(
      ([win]) => win === window
    )?.[1];
    const preferred = handed ?? this._workspace.remembered();
    // An extension's window makes a Workspace of its own
    // (`SvalWindowWorkspace`), whose page is the start page.
    const workspace =
      !preferred && SvalPanelModel.isExtensionWindow(window)
        ? null
        : SvalPanelModel.currentWorkspace(
            nodes,
            preferred,
            this._workspace.takenElsewhere()
          );
    // The window's styles were computed as it loaded, so each change of
    // look below would start a transition from the look it had then. It
    // first paints in its own look, with transitions off until the styles
    // are computed.
    const root = document.documentElement;
    root.setAttribute("data-sval-first-draw", "");
    // It shows before the system makes it the active window, and would
    // first paint in the inactive look and fade from it.
    root.setAttribute("data-sval-not-yet-active", "");
    window.addEventListener(
      "activate",
      () => root.removeAttribute("data-sval-not-yet-active"),
      { once: true }
    );
    this._markHandedToAgent();
    this._firstDraw = { workspace, engine };
    this._settings = settings;
    this._treeNodes = nodes;
    this._nodes = this.undo.viewOf(nodes);
    this._build(container);
    // The pin the window lands on, picked as its start picks it
    // (`SvalWindowWorkspace.handOver`): one looked at after the tab looked
    // at last.
    if (workspace) {
      const { TAB, descendantIds } = SvalTree;
      const tabs = descendantIds(nodes, workspace).filter(
        id => nodes[id]?.kind === TAB
      );
      this._landingPin = this._modules.whereLeft(settings, workspace, tabs).pin;
      this._landsOnItsPage = !!this._landingPin || !!tabs.length;
    }
    this._applyPlacement();
    this.render();
    root.getBoundingClientRect();
    root.removeAttribute("data-sval-first-draw");
  },

  /**
   * Whether the window's first tab leaves start page `uri` unloaded
   * (`gBrowserInit._handleURIToLoad`): a window drawn as it loads on a
   * Workspace with a tab or a pin to land on shows that, and closes its
   * first tab, so the start page would only flash past.
   *
   * @param {string} uri The page the window was opened to load.
   * @returns {boolean}
   */
  skipsStartPage(uri) {
    return !!this._landsOnItsPage && uri === window.HomePage.get(window);
  },

  /**
   * Gives a window opened for an agent the agent's band and hue from its
   * first paint. The rest of its marking needs the tree
   * (`_applyAgentMarking`), which also takes this away from a window that
   * ends up the user's.
   */
  _markHandedToAgent() {
    if (this._modules.SvalPanelModel.isHandedToAgent(window)) {
      document.documentElement.setAttribute("data-sval-agent", "");
    }
  },

  /**
   * Brings the panel up.
   *
   * **Only first run asks anything, and only on a fresh profile** (first-run
   * spec §3), from `_startFromSync`. Nothing else needs asking: there is one
   * storage location and it has a default (spec §6.4), so the document exists,
   * persists and is found without a decision from anyone.
   *
   * **The order is sync, adopt, restore, attach, and each step needs the one
   * before it.** The sync pass runs before anything is created, so a device
   * pointed at a folder a peer has already published to adopts that peer's
   * workspace instead of minting one of its own; creating first would leave
   * two devices holding two workspaces in one tree. Restore
   * runs before the observer attaches, so every tab it opens is already tagged
   * and the observer files no strays.
   */
  async _start() {
    // Every start decides first run afresh, and the sync key may change
    // before it does.
    this._modules.SvalEngine.pastFirstRun = false;
    // The first window of a launch takes the saved session's front window,
    // which names the workspace it showed, once the store has read it.
    await this._modules.SvalSessionStore.promiseInitialized;
    if (window.closed) {
      return;
    }
    // A window Sval opened for a workspace (spec §10.7) is told which one
    // through `SvalPanelModel.handWorkspaceTo`, and this is where that becomes
    // the window's own record of what it shows. First, before the sync pass
    // that can fail and return: a torn-off window whose pass failed still has
    // to be on the workspace it was torn off for when the pass next succeeds.
    // Nothing downstream needs a path of its own after this: a torn-off window
    // is a window that remembers a workspace, as one the session brought back
    // is.
    this._markHandedToAgent();
    const handed = this._modules.SvalPanelModel.takeHandedWorkspace(window);
    if (!handed && !window.toolbar.visible) {
      this._startLoose();
      return;
    }
    if (handed) {
      this._workspace.remember(handed);
    }
    // Until the session store has reopened the last session's windows, a
    // window it reopens remembers nothing yet, and would land on the first
    // workspace in the list. The store then gives the window the workspace
    // it showed, and the tabs it held, on top of that one's.
    await this._modules.SvalWindowWorkspace.untilSessionReopened();
    if (window.closed) {
      return;
    }

    // **Read here, before anything else in this method can write it.** What
    // this window remembered on the way in is what tells a window Sval put on a
    // workspace (torn off, or brought back by the session with what it was
    // showing) from an ordinary new window, which remembers nothing. The sync
    // pass below redraws on its way out, a redraw resolves the workspace
    // through `SvalWindowWorkspace.show`, which records it: read any later
    // and every window looks like one that remembered something.
    const remembered = this._workspace.remembered();
    this._workspace.restoreMade();
    // A window reopened on the Workspace a window just closed showed, as
    // Undo Close Window reopens one, can start before that window's last
    // flush decides whether to delete it. Until then the Workspace is taken
    // elsewhere (`SvalPanelModel.holdWhileClosing`), and this window's first
    // draw would put it on another. Nothing draws this window before it has
    // an engine, so it waits here for the decision.
    if (remembered) {
      await this._modules.SvalPanelModel.closedWindowsDecided(remembered);
    }

    // The footer is always on: it carries the feedback button as well as
    // the sync indicator, which `drawIndicator` shows or hides.
    this._els.footer.hidden = false;
    this._els.tree.hidden = false;
    this._els.header.hidden = false;

    // Shared with every other window of this profile (`SvalSession`). The
    // launch's read of this device's copy goes first, so a window drawn from
    // it starts from the workspaces this device last saved.
    await this._modules.SvalSession.launch();
    this._engine = await this._modules.SvalSession.start({
      root: this._localRoot(),
      sharedRoot: this.sharedRootSetting(),
      settings: this._settings,
    });
    this._listenToEngine();
    this._watchTabCommands();

    // Each window redraws when an agent's workspace is added. Adopting a key
    // runs `_start` again, so the window's earlier listener goes first.
    const { SvalAgents } = this._modules;
    this._forgetAgentListener?.();
    this._forgetAgentListener = SvalAgents.addChangeListener(() =>
      this.refresh()
    );
    // An agent's tab rows say who has the workspace (agent-control spec §6).
    const { SvalAgentControl } = this._modules;
    this._forgetControlListener?.();
    const onControl = () => {
      if (this._agentLabel) {
        this.render();
      }
    };
    Services.obs.addObserver(onControl, SvalAgentControl.CONTROL_TOPIC);
    // Another device's agent workspace is labelled with that device's name,
    // and a phone's or tablet's workspace wears its kind's mark.
    const { DEVICE_NAMES_TOPIC } = this._modules;
    const onDevices = () => this.render();
    Services.obs.addObserver(onDevices, DEVICE_NAMES_TOPIC);
    // An extension coloured a group, or its colours went with it.
    const { GROUP_COLORS_TOPIC } = this._modules;
    const onGroupColors = () => this.render();
    Services.obs.addObserver(onGroupColors, GROUP_COLORS_TOPIC);
    // A Satellite Feed fetched, failed, or had an item opened: what this
    // device holds of it changed while the document did not.
    const { FEEDS_CHANGED_TOPIC } = this._modules;
    const onFeeds = () => {
      this.render();
      this._fillEmptyTabIcons();
    };
    Services.obs.addObserver(onFeeds, FEEDS_CHANGED_TOPIC);
    // The desktop switched its theme, or Settings' switch for it changed.
    const { DESKTOP_THEME_TOPIC } = this._modules;
    const onDesktopTheme = () => this.render();
    Services.obs.addObserver(onDesktopTheme, DESKTOP_THEME_TOPIC);
    // Settings' switch for transparency on this device.
    const { TRANSPARENCY_PREF } = this._modules;
    const onTransparency = () => this.render();
    Services.prefs.addObserver(TRANSPARENCY_PREF, onTransparency);
    this._forgetControlListener = () => {
      Services.obs.removeObserver(onControl, SvalAgentControl.CONTROL_TOPIC);
      Services.obs.removeObserver(onDevices, DEVICE_NAMES_TOPIC);
      Services.obs.removeObserver(onGroupColors, GROUP_COLORS_TOPIC);
      Services.obs.removeObserver(onFeeds, FEEDS_CHANGED_TOPIC);
      Services.obs.removeObserver(onDesktopTheme, DESKTOP_THEME_TOPIC);
      Services.prefs.removeObserver(TRANSPARENCY_PREF, onTransparency);
    };

    await this._startFromSync(remembered);
  },

  /**
   * The Workspace of the page that opened this popup. A popup in an isolated
   * tab's jar is that tab's own (`SvalIsolatedTabs`), so it has none.
   *
   * @returns {string|null} The Workspace, or null for a popup with no
   *   opener, one whose opener is in no Workspace, and one on an isolated
   *   tab's island.
   */
  _openerWorkspace() {
    const bc =
      this._modules.SvalTabBrowser.of(window).selectedBrowser?.browsingContext;
    if (
      this._modules.SvalWorkspaceJar.isOwnJar(
        bc?.originAttributes?.userContextId ?? 0
      )
    ) {
      return null;
    }
    const opener = (bc?.crossGroupOpener ?? bc?.opener)?.top;
    return this._modules.workspaceOfBrowser(opener?.embedderElement) ?? null;
  },

  /**
   * Starts a popup: a page's, such as a sign-in, or an extension's
   * (`windows.create` with `type: "popup"`). It files no tab, because a
   * closed window's tabs stay in their Workspace, so a filed tab would
   * outlive the popup in the sidebar. Its page keeps the jar and the opener
   * Gecko gave it.
   *
   * A page's popup shows its opener's Workspace, which its visits, its
   * downloads and the extensions it offers go by (`SvalTabs.workspaceOfTab`).
   * An extension's belongs to no Workspace and wears the look of the window
   * the user was in, the one `windows.create` places it from
   * (`windowTracker.getTopNormalWindow`).
   *
   * An agent's popup is handed the agent's Workspace instead
   * (`SvalAgentTabRegistry` `onWindowBeforeShow`) and files its tab there,
   * because the agent acts on a tab by its node.
   */
  _startLoose() {
    const opener = this._openerWorkspace();
    if (opener) {
      this._workspace.setShown(opener);
    }
    const parent = this._modules.BrowserWindowTracker.getTopWindow();
    const workspace =
      opener ?? (parent && this._modules.SvalWindowWorkspace.of(parent).id);
    if (!parent?.SvalPanel || !workspace) {
      return;
    }
    const { color, transparency } = parent.SvalPanel.shownLookOf(workspace);
    this._applyWindowTint(color, transparency);
  },

  /**
   * Selects the pin a launch lands on once Favorites can say whether it
   * still shows in this workspace. A selection the user made meanwhile
   * stands.
   *
   * @param {string} guid
   * @param {object} landed The tab selected as the window's tabs were
   *   restored.
   */
  async _landOnPin(guid, landed) {
    try {
      await this._modules.SvalFavoritesStore.startFor(this._engine);
    } catch {
      // `_start` warned of this failure as it started Favorites.
      return;
    }
    await this._pins?.refresh();
    if (
      window.closed ||
      this._modules.SvalTabBrowser.of(window).selectedTab !== landed
    ) {
      return;
    }
    const pin = this._pins?.pinOf(guid);
    if (pin) {
      this._pins.select(pin);
    }
  },

  /**
   * Everything after the engine exists: the pass that reads the document off
   * disk, and the workspace, restore and observer that depend on it.
   *
   * Separate from `_start` because **a failed pass has to be tried again
   * without the window being reopened.** The engine's clock reads the shared
   * folder only while a tab observer is attached, and the observer only
   * attaches once a pass has succeeded, so a device
   * whose first pass failed has no clock of its own at all, and a cloud folder
   * that has not finished downloading or a file briefly held open by another
   * process would leave it out of sync for the whole session with nothing on
   * screen to say so.
   *
   * @param {string|null} remembered The workspace this window arrived knowing
   *   about, read before anything could overwrite it. Carried across retries
   *   because a torn-off window whose first pass failed is still that window.
   * @returns {Promise<void>}
   */
  async _startFromSync(remembered) {
    const { SvalRestore } = this._modules;

    // The pass reads this device's copy out of the profile first (local-copy
    // spec §4.4), so a device with one draws its workspaces whether or not the
    // shared folder answers. It leaves the shared folder alone: what to ask of
    // the folder depends on what this pass finds in the document.
    let sharedFolder = this.sharedRootSetting();
    let synced;
    // This window's own pass, for first run's gate: `syncState.lastPass` is
    // any window's, and a second window's pass finds the file this one's
    // wrote.
    let ownPass = null;
    // A later window of the session draws what the engine holds and runs its
    // pass once it is drawn, because every window waits on its turn in the one
    // worker and a pass reads every document the profile syncs.
    // The pass `SvalSession.launch` ran is the first window's own: no other
    // pass came before it.
    const launchPass = this._modules.SvalSession.takeLaunchPass(this._engine);
    const drawn = await this._drawFromEngine();
    if (drawn) {
      synced = true;
    } else if (launchPass) {
      // It wrote the profile alone, as this window's pass with a folder
      // chosen does.
      ownPass = sharedFolder ? null : launchPass;
      synced = true;
      await this.refresh();
      this._drawSyncState();
    } else if (sharedFolder) {
      synced = (await this._runPass({ shared: "skip" })) !== null;
    } else {
      ownPass = await this.syncNow();
      synced = !!ownPass;
    }
    if (synced) {
      this._modules.markCopyRead(this._engine);
    }
    if (!synced) {
      // The pass failed, so this device cannot know whether the folder already
      // holds a workspace: an own file that exists but cannot be read yet is
      // ordinary in the cloud folders spec §6.4 is designed for. Creating one on
      // that ignorance is how two devices end up with two. `syncNow` has
      // already said what went wrong.
      this._scheduleStartRetry(remembered);
      return;
    }

    // First run asks here: after the pass, which says whether this profile is
    // new, and before anything can create a workspace (first-run spec §3.4).
    // It can choose a shared folder, so the folder is read again after it.
    if ((await this._maybeRunFirstRun(ownPass)) === "nested") {
      return;
    }
    this._modules.SvalEngine.pastFirstRun = true;
    sharedFolder = this.sharedRootSetting();
    this._reconcilePasswordManager();

    // A joining device whose pairing has not landed makes no workspace of its
    // own: pairing would publish it into the other device's document
    // (first-run spec §3.4). The claim that lands starts this again. It holds
    // before the folder wait below, because nothing the folder answers is used
    // while the claim is pending.
    if (
      this._modules.SvalFirstRun.pairing &&
      !this._modules.SvalTree.workspaceIds(this._nodes).length
    ) {
      if (!this._heldByPairing) {
        this._heldByPairing = true;
        this._modules.SvalFirstRun.afterPairing(() => {
          this._heldByPairing = false;
          if (!window.closed) {
            this._startFromSync(this._workspace.remembered()).catch(err =>
              this._modules.SvalLog.warn(
                `startup after pairing failed: ${this._modules.SvalLog.errorName(err)}`
              )
            );
          }
        });
      }
      return;
    }

    if (sharedFolder) {
      const { SvalTree } = this._modules;
      // A document with no workspace in it, pointed at a shared folder, cannot
      // know whether that folder holds one until it has answered (local-copy
      // spec §4.4). The profile file alone does not say: the first pass writes
      // it even for an empty document, so a second window, or a relaunch before
      // the folder answered, finds one. Creating a workspace on that ignorance
      // is how two devices end up with two, so it waits for the folder, and
      // waits as a failed pass does, silently, when it does not answer.
      // A device that holds no usable sync key cannot read the folder at all,
      // so there is nothing to wait for: it starts on its own workspaces, and
      // the panel says why it is not syncing.
      const canRead =
        this.syncState.keyState ===
        this._modules.SvalIdentity.SYNC_KEY_STATES.present;
      if (canRead && !SvalTree.workspaceIds(this._nodes).length) {
        if ((await this.syncWithFolder()) !== "reached") {
          this._scheduleStartRetry(remembered);
          return;
        }
      } else if (!drawn) {
        // The profile copy is enough to draw from. The folder gets its turn in
        // the background.
        await this._syncInBackground();
      }
    }
    // The folder answered, so the next failure is a new one and starts the
    // wait over. A device that reads its folder every launch but one must not
    // carry a minute's patience into the launch after it.
    this._startRetryWaitMs = null;

    // A window closed meanwhile, such as one closed over first run's dialog,
    // shows nothing, so it makes no workspace: the engine outlives it.
    if (window.closed) {
      return;
    }
    // Through the funnel like every other change of workspace, so the window's
    // record of what it shows is written even if everything after this fails.
    await this._workspace.show(await this._workspace.adoptOrCreate());
    // A launch lands where this device left the workspace, as a switch back
    // to it does (`SvalWindowWorkspace.handOver`): on the tab looked at last, or on a pin
    // looked at after it. The pin is chosen here, before selecting the tab
    // marks that tab as looked at.
    let pinGuid = null;
    const show = ids => {
      const left = this._workspace.whereLeft(ids);
      pinGuid = left.pin;
      return left.tab;
    };
    const restored = await SvalRestore.restoreOnce(window, {
      engine: this._engine,
      workspaceId: this._workspace.id,
      show,
      lastActive: id => this._settings.lastActive(id),
    });
    let wanted = restored?.wanted ?? null;
    // Once a session, as the tree is first restored: the settings would
    // otherwise keep a mark for every agent tab ever closed, and a record
    // for every node another device deleted.
    if (restored) {
      const tabs = this._modules.SvalAgentControl.forgetGoneTabs(this._nodes);
      const nodes = this._settings.forgetGoneNodes(this._nodes);
      if (tabs || nodes) {
        this._settings.saveSoon();
      }
    }
    // A popup (`toolbar.visible` false, as `BrowserDOMWindow` tells them
    // apart) shows the one page that opened it, such as an agent's sign-in
    // window, which `SvalAgentGate` hands the agent's workspace. Restoring the
    // workspace into it would bury that page among the workspace's tabs and
    // close it as an empty tab before it had loaded.
    if (
      !restored &&
      remembered &&
      remembered === this._workspace.id &&
      window.toolbar.visible
    ) {
      // `restoreOnce` belongs to the first window of a session, so that the
      // second window a user opens does not open the tree's tabs all over
      // again. A window that arrived already knowing its workspace is not that
      // window: it was opened *for* that workspace, and a torn-off window with
      // none of its workspace's tabs in it is a window showing nothing. It
      // therefore restores on its own behalf, which duplicates nothing:
      // `restore` matches by the node id a tab already carries, and no other
      // window shows this workspace (§10.7). It lands where this device left
      // the workspace, as a launch and a switch do.
      ({ wanted } = await SvalRestore.restore(window, {
        engine: this._engine,
        workspaceId: this._workspace.id,
        show,
      }));
    } else if (!restored && window.toolbar.visible) {
      // Any other new window lands on the workspace it took as a switch to it
      // does: on the tab this device last looked at there,
      // with the tabs another window kept loaded for it among the
      // workspace's own. Its startup tab goes once there is one of those to
      // show, and stays as the workspace's tab when the workspace has none.
      // A window holding only the tabs opened in it would also close with
      // the last of them, putting the user in another window's workspace
      // while this one still had tabs. A window that opened with a tab of the
      // tree already in it, one dragged out of another window
      // (`replaceTabWithWindow`), keeps that tab on screen.
      const startupTab = !this._modules.SvalTabs.nodeIdOf(
        this._modules.SvalTabBrowser.of(window).selectedTab
      );
      ({ wanted } = await SvalRestore.restore(window, {
        engine: this._engine,
        workspaceId: this._workspace.id,
        show: startupTab ? show : undefined,
      }));
    }
    // User Timing marks are how a launch's milestones are timed: the Gecko
    // profiler shows them, and scripts/perf.sh reads them from the window.
    performance.mark("sval-tabs-restored");
    // A window that remembers a workspace lets go below of the tabs it holds
    // that its workspace does not. Those are left unfiled until then, because
    // one can carry the node of a tab another window shows, which filing
    // would copy.
    await this._attachTabs({ keep: remembered ? wanted : null });
    // A window that remembered a workspace it could not have, such as the
    // second of two windows a session saved on one workspace, was given
    // another one while nothing mirrored its strip, so the hand-over skipped
    // it. The hand-over runs now that the observer is attached: it
    // materialises the adopted workspace and releases the rest.
    if (remembered && remembered !== this._workspace.id) {
      await this._workspace.handOver(this._workspace.id, { hold: false });
    } else if (remembered && wanted && !window.closed) {
      // A window back on its own workspace can hold tabs the tree has since
      // moved to another workspace. They go as a move's do, and the window
      // showing that workspace, now or later, opens them.
      await this._observer?.releaseTabsOutside(wanted, { hold: false });
    }
    const landed = this._modules.SvalTabBrowser.of(window).selectedTab;
    await this.refresh();
    if (pinGuid) {
      await this._landOnPin(pinGuid, landed);
    }
    if (this._landingPin) {
      this._landingPin = null;
      this._pins?.render();
    }
    this._openFirstRunPages();
    performance.mark("sval-panel-ready");
    if (drawn) {
      // `_runPass` reports its own failure, and the engine's clock runs the
      // passes from here. Kept, so that a test which gives the window another
      // engine can let this pass finish first.
      this._passAfterDrawing = this._syncInBackground();
    }
  },

  /**
   * Draws this window from the tree the profile's engine already holds, when
   * a pass has read the document off disk and it has a workspace to show.
   * A tree with none goes through the pass, which first run, pairing and the
   * shared folder's wait decide on.
   *
   * @returns {Promise<boolean>} whether the window was drawn.
   */
  async _drawFromEngine() {
    const { SvalTree } = this._modules;
    if (!this._engine.hasRead(SvalTree.SYNC_DOCUMENT)) {
      return false;
    }
    const nodes = (await this._engine.tree()).nodes ?? {};
    if (!SvalTree.workspaceIds(nodes).length) {
      return false;
    }
    await this.refresh(nodes);
    return true;
  },

  /**
   * Arranges another go at startup for a device whose pass failed.
   *
   * **A transient failure must not be permanent.** The folders spec §6.4 is
   * designed for hand a device a directory that is not there yet, a file still
   * downloading, and a file another process has open for a moment; every one of
   * those reads as a failed pass and every one of them clears by itself. What
   * must not happen is no further pass for the rest of the session, because
   * the engine's clock reads the folder only for an observer, which never
   * attached.
   *
   * Nothing is scheduled once the observer exists: from then on the engine's
   * clock runs the passes, and two clocks would mean two passes where one
   * would do.
   *
   * **The wait doubles to `_startRetryMaxMs` and holds there.** A folder that
   * is merely slow is served by the early tries; a folder that will never
   * answer is served by one try a minute, and the device goes on watching for
   * it indefinitely either way. See `_startRetryMaxMs`.
   *
   * @param {string|null} remembered Passed through to `_startFromSync`.
   */
  _scheduleStartRetry(remembered) {
    if (this._observer || this._startRetryTimer !== null) {
      return;
    }
    const wait = this._startRetryWaitMs ?? this._startRetryMs;
    this._startRetryWaitMs = Math.min(wait * 2, this._startRetryMaxMs);
    // The backoff is otherwise invisible: a device that has stopped trying and
    // one trying once a minute look the same.
    this._modules.SvalLog.debug(
      `retrying startup in ${wait}ms, then ${this._startRetryWaitMs}ms`
    );
    this._startRetryTimer = window.setTimeout(() => {
      this._startRetryTimer = null;
      this._startFromSync(remembered).catch(err =>
        this._modules.SvalLog.debug(
          `retrying startup failed: ${this._modules.describeError(err)}`
        )
      );
    }, wait);
  },

  /**
   * Starts mirroring this window's tab strip into the tree.
   *
   * Separate from `_start` because a window can acquire its workspace later
   * (a device whose sync pass failed gets one when the folder becomes readable,
   * or the user presses "New workspace"), at which point the tabs already open
   * have to start being tracked without the window being reopened.
   *
   * @param {object} [options]
   * @param {?string[]} [options.keep] As `SvalTabs.attach` takes it, for a
   *   caller that lets the rest go once this resolves.
   * @returns {Promise<void>}
   */
  async _attachTabs({ keep = null } = {}) {
    if (this._observer || !this._workspace.id) {
      return;
    }
    const { SvalTabBrowser, SvalTabs, SvalTree } = this._modules;
    if (this._inMemory) {
      // No sync document: nothing here is ever published, and the tree in
      // memory writes a page's address and title as they arrive.
      this._observer = await SvalTabs.attach(window, {
        engine: this._engine,
        workspaceId: this._workspace.id,
        nodeIds: this._memoryNodeIds,
        settings: this._settings,
        onTreeChanged: nodes => this.refresh(nodes),
        onTabSelected: id => {
          this.selection.select(id);
          // The now-playing card hides while its tab is the one shown.
          this._paintMediaBar();
        },
        onTabIconChanged: id => this._paintTabIcon(id),
        onTabLoadChanged: id => {
          this._paintTabLoaded(id);
          this._resetUnloadedFeedTab(id);
        },
        onTitleHeld: id => this._paintTabName(id),
        onTabHiddenChanged: () => this.renderAfterThisTurn(),
        onTabSoundChanged: () => this._paintSound(),
      });
      const shown = this._observer.nodeIdFor(
        SvalTabBrowser.of(window).selectedTab
      );
      if (shown) {
        await this.selection.select(shown);
      }
      return;
    }
    this._observer = await SvalTabs.attach(window, {
      engine: this._engine,
      workspaceId: this._workspace.id,
      copyRead: this._modules.isCopyRead(this._engine),
      keep,
      syncDocument: SvalTree.SYNC_DOCUMENT,
      settings: this._settings,
      // What keeps the panel from being stale about its own window: a tab
      // opened, closed or dragged in the browser changes the tree, and the tree
      // is what the rows are drawn from.
      onTreeChanged: nodes => this.refresh(nodes),
      // The selection is the tab the user is viewing, so it follows the
      // browser's own tab selection rather than only the panel's clicks: a
      // workspace switch shows a tab without anyone clicking its row.
      onTabSelected: id => {
        this.selection.select(id);
        // The now-playing card hides while its tab is the one shown.
        this._paintMediaBar();
        this._noteFeedReading(id);
      },
      // A favicon arrives after the page does, and redrawing every row for it
      // would take focus from whichever one the user is on.
      onTabIconChanged: id => this._paintTabIcon(id),
      onTabLoadChanged: id => {
        this._paintTabLoaded(id);
        this._resetUnloadedFeedTab(id);
      },
      onTitleHeld: id => this._paintTabName(id),
      // A tab an extension hid has no row, as in Firefox's tab strip, and
      // comes back when it is shown.
      onTabHiddenChanged: () => this.renderAfterThisTurn(),
      onKeptTabShown: id => this._workspace.keptTabShown(id),
      onTabSoundChanged: () => this._paintSound(),
    });
    // A tab restored at launch was selected before the observer existed, so no
    // `TabSelect` will report it. Read what the window shows now.
    const shown = this._observer.nodeIdFor(
      SvalTabBrowser.of(window).selectedTab
    );
    if (shown) {
      await this.selection.select(shown);
    }
    // A window opened from an isolated tab carries that tab's jar into a
    // window that may show another workspace, and no `TabOpen` reached the
    // observer for it.
    await this._observer.keepTabsInJar?.();
  },
});
