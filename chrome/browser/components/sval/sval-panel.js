/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's workspace panel: the part that needs a chrome window.
 *
 * This file is added to the tree whole, with no patch, so it costs nothing on
 * the annual ESR rebase (spec §8.5). Everything that can be decided without a
 * document (which rows the tree produces, each row's ARIA numbers, what a
 * keystroke means, how a sync report is worded) lives in
 * `SvalPanelModel.sys.mjs`, so that half is testable under xpcshell. What is
 * left here is elements, attributes, focus, and the calls into the engine.
 *
 * This file declares `SvalPanel` and the state its parts share. A part with a
 * job of its own is a script beside it, `sval-panel-<job>.js`, which
 * `SvalWindow` loads after this one and which adds its methods to
 * `SvalPanel`.
 *
 * A workspace exists from the end of the first launch's first run (first-run
 * spec §3.4), and from the first launch of any profile that skips it. First
 * run asks before the workspace exists because a joining device's workspaces
 * come from pairing; every answer it asks for has a default, and Skip setup
 * leaves it from any screen, so the browser is never long without somewhere
 * to put a tab.
 *
 * Where those workspaces are kept is an ordinary setting with a default (spec
 * §6.4): the profile directory until the user points it somewhere else.
 * Pointing it at a folder their other devices can also see is the whole of
 * turning sync on: there is no second store, no separate local path and no
 * switch, and Sval then keeps the two in step on its own.
 */

var SvalPanel = {
  _initialized: false,

  /** Formats a message of `sval/panel.ftl`. */
  _text: ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  ).textFrom("sval/panel.ftl"),

  /**
   * Resolves when `init` has finished, whether it succeeded or not. A test
   * that needs the window's own panel out of its way has to know when startup
   * is done, and polling for a side effect of startup cannot tell "not yet"
   * from "never".
   */
  _started: Promise.withResolvers(),

  /**
   * Resolves once the panel is drawn for the user: before first run's
   * dialog opens over it, which `started` waits for, or when `init` has
   * finished.
   */
  _drawn: Promise.withResolvers(),

  /** The panel's own elements, filled in by `_build`. */
  _els: null,

  /** A `SvalLocalSettings` store for this profile. */
  _settings: null,

  /**
   * A `SvalEngine`, or null before the panel has started. One exists with or
   * without a storage folder; only a sync pass needs the folder.
   */
  _engine: null,

  /** The `SvalTabObserver` watching this window, or null. */
  _observer: null,

  /** This window's pins row (`SvalPinsRow`), or null in a private window. */
  _pins: null,

  /**
   * The document's `nodes` map as last read, without what waits on an Undo
   * message (`SvalPanelUndo.viewOf`), and the rows drawn from it.
   */
  _nodes: {},
  _rows: [],

  /** The document's `nodes` map as last read, whole. */
  _treeNodes: {},

  /** The row the tree's focus sits on, as a node id. */
  _focusedId: null,

  /** Removes this window's agent-workspace listener, or null. */
  _forgetAgentListener: null,

  /**
   * The label of the agent whose workspace this window shows, or null when it
   * shows one of the user's (agent-control spec §6). Set by
   * {@link _renderSwitcher}, before the rows are drawn from it.
   */
  _agentLabel: null,

  /** The layer over this window's tabs while it shows an agent's workspace. */
  _agentMarking: null,

  /** Stops redrawing this window's rows when an agent tab changes hands. */
  _forgetControlListener: null,

  /**
   * What `drawBeforeFirstPaint` drew from, until the window shows a
   * Workspace of its own: `workspace`, the Workspace the window's start
   * comes to, or null for the nameless one it makes, and `engine`, the
   * engine whose tree it read.
   *
   * @type {?{workspace: ?string, engine: object}}
   */
  _firstDraw: null,

  /** See {@link landingPin}. */
  _landingPin: null,

  /** See `skipsStartPage`. */
  _landsOnItsPage: false,

  // ------------------------------------------------------------ the surface
  //
  // What modules outside the panel read of it. Each answers from the state
  // the panel's own parts keep, which only those parts write. The methods
  // they call are the parts' members without an underscore.

  /** Whether `init` has run in this window. */
  get initialized() {
    return this._initialized;
  },

  /** Resolves when `init` has finished, whether it succeeded or not. */
  get started() {
    return this._started.promise;
  },

  /** See `_drawn`. */
  get drawn() {
    return this._drawn.promise;
  },

  /** Whether the panel's frame is built, which a popup's never is. */
  get built() {
    return !!this._els;
  },

  /** `#sval-panel-container`, once the frame is built. */
  get container() {
    return this._els?.container;
  },

  /**
   * Which workspace this window shows, and what the other windows show.
   *
   * @returns {SvalWindowWorkspace}
   */
  get _workspace() {
    return this._modules.SvalWindowWorkspace.of(window);
  },

  /**
   * The Workspace the panel draws: the one the window shows, or before it
   * shows one, the one it drew at its load (`_firstDraw`).
   *
   * @returns {string|null}
   */
  get _drawnId() {
    return this._workspace.id ?? this._firstDraw?.workspace ?? null;
  },

  /**
   * The Workspace the panel draws ({@link _drawnId}), for the parts drawn
   * beside the rows.
   *
   * @returns {string|null}
   */
  get drawnWorkspaceId() {
    return this._drawnId;
  },

  /**
   * The pin the window lands on, as its panel drew it before its start had
   * selected it: until then the row draws that pin open.
   *
   * @returns {string|null}
   */
  get landingPin() {
    return this._landingPin;
  },

  /**
   * The tab this window's user is working in, and the rows selected beside
   * it.
   *
   * @returns {SvalPanelSelection}
   */
  get selection() {
    if (!this._selection) {
      const panel = this;
      this._selection = new this._modules.SvalPanelSelection({
        get nodes() {
          return panel._nodes;
        },
        get rows() {
          return panel._rows;
        },
        get settings() {
          return panel._settings;
        },
        get workspaceId() {
          return panel._drawnId;
        },
        get pinShown() {
          return !!panel._pins?.pages.selectedGuid;
        },
        get shownId() {
          const tab = panel._modules.SvalTabBrowser.of(window)?.selectedTab;
          return (tab && panel._observer?.nodeIdFor(tab)) || null;
        },
        get tree() {
          return panel._els.tree;
        },
        rowElementFor: id => panel._rowElementFor(id),
        movingId: id => panel._movingId(panel._rowFor(id) ?? { id }),
        paintSplit: (element, row) => panel._paintSplitState(element, row),
        render: () => panel.render(),
        // Extensions read the rows selected as their highlighted tabs, and
        // hear of a change through this event (`ext-sval.js`).
        changed: () =>
          window.dispatchEvent(new CustomEvent("SvalPanelSelectionChange")),
      });
    }
    return this._selection;
  },

  /**
   * This window's drags in the tree.
   *
   * @returns {SvalPanelDrag}
   */
  get drag() {
    if (!this._dragPart) {
      const panel = this;
      this._dragPart = new this._modules.SvalPanelDrag(window, {
        get nodes() {
          return panel._nodes;
        },
        get rows() {
          return panel._rows;
        },
        get els() {
          return panel._els;
        },
        get workspace() {
          return panel._workspace;
        },
        get selection() {
          return panel.selection;
        },
        get engine() {
          return panel._engine;
        },
        get observer() {
          return panel._observer;
        },
        rowFor: id => panel._rowFor(id),
        rowElementFor: id => panel._rowElementFor(id),
        rowElementAt: (target, y) => panel._rowElementAt(target, y),
        guard: (what, action) => panel._guard(what, action),
        merge: plan => panel._merge(plan),
        applyMove: (move, options) => panel._applyMove(move, options),
        flashRow: (id, kind) => panel._flashRow(id, kind),
        focusRow: id => panel._focusRow(id),
        logRefusal: (id, err) => panel._logRefusal(id, err),
        refresh: () => panel.refresh(),
        pinsDragEnded: () => panel._pins?.dragEnded(),
        unpin: (guid, place) => panel._pins?.unpinGuid(guid, place),
      });
    }
    return this._dragPart;
  },

  /**
   * This window's row menu, whose entries also fill the menu bar's Tab menu.
   *
   * @returns {SvalPanelRowMenu}
   */
  get rowMenu() {
    if (!this._rowMenu) {
      const panel = this;
      this._rowMenu = new this._modules.SvalPanelRowMenu(window, {
        get nodes() {
          return panel._nodes;
        },
        get workspace() {
          return panel._workspace;
        },
        get selection() {
          return panel.selection;
        },
        get pins() {
          return panel._pins;
        },
        get observer() {
          return panel._observer;
        },
        get inMemory() {
          return !!panel._inMemory;
        },
        get isPrivate() {
          return panel.isPrivate;
        },
        get built() {
          return panel.built;
        },
        rowFor: id => panel._rowFor(id),
        rowElementFor: id => panel._rowElementFor(id),
        focusRow: id => panel._focusRow(id),
        movingId: row => panel._movingId(row),
        tabsUnder: row => panel._tabsUnder(row),
        mediaLabel: action => panel._mediaLabel(action),
        untitled: kind => panel._untitled(kind),
        closesSelection: ids => panel._closesSelection(ids),
        transparentIds: () => panel.undo.transparentIds(),
        moveToWorkspaceItems: ids => panel.switcher.moveToWorkspaceItems(ids),
        guard: (what, action) => panel._guard(what, action),
        run: (command, row) => panel.run(command, row),
        moveInto: (...args) => panel._moveInto(...args),
        newGroupWith: ids => panel._newGroupWith(ids),
        joinSplit: (split, id) => panel._joinSplit(split, id),
        moveToWorkspace: (moving, workspace) =>
          panel.moveToWorkspace(moving, workspace),
        archive: ids => panel._archive(ids),
        canReopenTab: () => panel.canReopenTab(),
        setNeverArchive: (ids, on) => panel._setNeverArchive(ids, on),
      });
    }
    return this._rowMenu;
  },

  /**
   * This window's page turn (`SvalPanelSlide`).
   *
   * @returns {SvalPanelSlide}
   */
  get slide() {
    if (!this._slidePart) {
      const panel = this;
      this._slidePart = new this._modules.SvalPanelSlide(window, {
        get els() {
          return panel._els;
        },
        look: () => panel.windowLook,
        lookOf: id => panel._lookOf(...panel._lookArgsOf(id)).look,
        drawPage: id => panel._pageOf(id),
        wear: id =>
          id
            ? panel._applyWindowTint(...panel._lookArgsOf(id), { own: false })
            : panel._applyWindowTint(...panel._tintArgs),
        forward: id => {
          const items = panel.switcher.list();
          return (
            items.findIndex(item => item.id === id) >=
            items.findIndex(item => item.current)
          );
        },
      });
    }
    return this._slidePart;
  },

  /**
   * This window's strip of Workspaces, shown in place of the switcher's
   * button when the setting picks it.
   *
   * @returns {SvalPanelStrip}
   */
  get strip() {
    if (!this._stripPart) {
      const panel = this;
      this._stripPart = new this._modules.SvalPanelStrip(window, {
        get nodes() {
          return panel._nodes;
        },
        get workspace() {
          return panel._workspace;
        },
        get inMemory() {
          return !!panel._inMemory;
        },
        get els() {
          return panel._els;
        },
        get wheelRestMs() {
          return panel.switcher.wheelRestMs;
        },
        get wheelGesturePx() {
          return panel.switcher.wheelGesturePx;
        },
        switcherList: () => panel.switcher.list(),
        pickWorkspace: (...args) => panel.switcher.pick(...args),
        agentAppEntries: items => panel.switcher.agentAppEntries(items),
        adoptList: list => panel.switcher.adoptList(list),
        openSwitcher: (...args) => panel.switcher.open(...args),
        openWorkspaceMenu: (...args) =>
          panel.switcher.openWorkspaceMenu(...args),
        onSwitcherDrag: event => panel.switcher.onDrag(event),
        workspaceSound: id => panel.switcher.workspaceSound(id),
        workspaceTabs: id => panel.switcher.workspaceTabs(id),
        mediaTooltip: tabs => panel._mediaTooltip(tabs),
        workspaceColor: (...args) => panel.workspaceColor(...args),
        workspaceSwatch: (...args) => panel.workspaceSwatch(...args),
      });
    }
    return this._stripPart;
  },

  /**
   * This window's Workspace switcher: its menus, and going from one
   * Workspace to another.
   *
   * @returns {SvalPanelSwitcher}
   */
  get switcher() {
    if (!this._switcherPart) {
      const panel = this;
      this._switcherPart = new this._modules.SvalPanelSwitcher(window, {
        get nodes() {
          return panel._nodes;
        },
        get workspace() {
          return panel._workspace;
        },
        get drawnId() {
          return panel._drawnId;
        },
        get engine() {
          return panel._engine;
        },
        get settings() {
          return panel._settings;
        },
        get pins() {
          return panel._pins;
        },
        get agentMarking() {
          return panel._agentMarking;
        },
        get inMemory() {
          return !!panel._inMemory;
        },
        get built() {
          return panel.built;
        },
        get els() {
          return panel._els;
        },
        get strip() {
          return panel.strip;
        },
        guard: (what, action) => panel._guard(what, action),
        run: (command, row) => panel.run(command, row),
        refresh: () => panel.refresh(),
        render: () => panel.render(),
        get slide() {
          return panel.slide;
        },
        mediaLabel: action => panel._mediaLabel(action),
        mediaTooltip: tabs => panel._mediaTooltip(tabs),
        tabsOfNodes: ids => panel._tabsOfNodes(ids),
      });
    }
    return this._switcherPart;
  },

  /**
   * This window's Undo message, and the delete waiting on it.
   *
   * @returns {SvalPanelUndo}
   */
  get undo() {
    if (!this._undo) {
      const panel = this;
      this._undo = new this._modules.SvalPanelUndo(window, {
        get region() {
          return panel._els?.undoRegion ?? null;
        },
        get engine() {
          return panel._engine;
        },
        refocus: () =>
          panel._focusRow(panel._focusedId ?? panel.selection.selectedId()),
        async committed(held) {
          await panel.refresh();
          if (held.tree?.workspace) {
            panel._refreshOtherWindows();
          }
          if (held.pins) {
            panel.renderPinsEverywhere();
          }
        },
      });
    }
    return this._undo;
  },

  /** The document's `nodes` map as last read. */
  get nodes() {
    return this._nodes;
  },

  /** The window's engine, or the in-memory tree of a private window. */
  get engine() {
    return this._engine;
  },

  /** The `SvalTabObserver` watching this window, or null. */
  get observer() {
    return this._observer;
  },

  /** The window's `SvalLocalSettings` store. */
  get settings() {
    return this._settings;
  },

  /** This window's pins row, or null. */
  get pins() {
    return this._pins;
  },

  /** Whether the window's tree is in memory: a private or automated window. */
  get inMemory() {
    return this._inMemory;
  },

  /** Whether the window is private. */
  get isPrivate() {
    return this._isPrivate;
  },

  /** The id of the node a drag from this window's tree carries, if any. */
  get draggedId() {
    return this.drag.id;
  },

  /** The label of the agent whose workspace this window shows, or null. */
  get agentLabel() {
    return this._agentLabel;
  },

  /** The layer over this window's tabs while it shows an agent's workspace. */
  get agentMarking() {
    return this._agentMarking;
  },

  /**
   * What the passes of this window's engine have found, which every window
   * on that engine reads. A window with no engine, or on a tree in memory,
   * reads the state of an engine nothing has passed on.
   *
   * @returns {SvalSyncState}
   */
  get syncState() {
    const { SvalSyncState } = this._modules;
    const engine = this._engine ?? this._firstDraw?.engine;
    return engine && !this._inMemory
      ? SvalSyncState.of(engine)
      : SvalSyncState.none;
  },

  async init() {
    if (this._initialized) {
      return;
    }
    this._initialized = true;
    this._attachWorkspace();

    // A private window, and a window a WebDriver client opened, get Sval's
    // panel like any other, on a tree that cannot be written anywhere
    // (private-windows spec, `SvalWebDriver`). Neither reaches `_start`.
    const isPrivate = window.PrivateBrowsingUtils.isWindowPrivate(window);
    const session = isPrivate
      ? this._modules.SvalPrivateSession
      : this._modules.SvalWebDriver.sessionFor(window);
    if (session) {
      try {
        await this._startInMemory(session, { isPrivate });
      } catch (err) {
        this._modules.SvalLog.error(
          `the in-memory panel could not start: ${this._modules.describeError(err)}`
        );
      } finally {
        this._started.resolve();
        this._drawn.resolve();
      }
      return;
    }

    // `_start` reads the profile's keys before it can make the engine, and the
    // worker's start does not need them, so it runs alongside those reads.
    this._modules.SvalEngine.prestart();
    this._applyRegion();
    this._startPush();
    // A colour resolves to a value of each theme's own (yellow's tint), so
    // the home page hears a change of theme as it hears a recolour.
    window
      .matchMedia("(prefers-color-scheme: dark)")
      .addEventListener("change", () =>
        Services.obs.notifyObservers(
          window,
          this._modules.SvalPanelModel.WINDOW_WORKSPACE_TOPIC
        )
      );

    const container = document.getElementById("sval-panel-container");
    if (!container) {
      this._modules.SvalLog.error(
        "panel container missing — the mount point patch did not apply"
      );
      this._started.resolve();
      this._drawn.resolve();
      return;
    }

    try {
      this._settings = await this._modules.SvalLocalSettings.openProfile();
      // Before anything can take or read an agent tab: agent access starts
      // in `_start`, and the layer is drawn on the first render.
      this._modules.SvalAgentControl.useSettings(this._settings);
      // A window drawn at its load keeps that frame, which its start draws
      // over in place.
      if (!this.built) {
        this._build(container);
        this._applyPlacement();
      }
      await this._start();
      if (this._engine) {
        this._modules.SvalWebDriver.deleteLeftWorkspaces(
          this._settings,
          this._engine
        );
      }
    } catch (err) {
      this._startFailed(err);
    } finally {
      this._started.resolve();
      this._drawn.resolve();
    }
  },

  /**
   * Takes the region from the operating system (spec §10.9). A failure here
   * costs region-gated features, never the panel.
   */
  _applyRegion() {
    try {
      this._modules.SvalRegion.applyFromOperatingSystem();
    } catch (err) {
      this._modules.SvalLog.error(
        `could not take the region from the operating system: ${this._modules.describeError(err)}`
      );
    }
  },

  /**
   * Web Push connects only while some site may notify (spec §10.9). A failure
   * here leaves the connection off, which costs notifications, never the panel.
   */
  _startPush() {
    try {
      this._modules.SvalPush.start();
    } catch (err) {
      this._modules.SvalLog.error(
        `could not start the push connection gate: ${this._modules.describeError(err)}`
      );
    }
  },

  /**
   * Shows or hides the panel in this window: the header's panel toggle
   * (`SvalHeader`), which `sval-header.css` draws as on while the panel shows.
   * The panel slides over the page (`slide`). Zero-G keeps the panel hidden,
   * so there the toggle slides it in for a moment, as the edge does.
   */
  toggleVisible() {
    if (this._modules.zeroG()) {
      this._modules.SvalPanelReveal.toggleMomentary(window);
      return;
    }
    const container = document.getElementById("sval-panel-container");
    if (container) {
      this.setVisible(container.hasAttribute("sval-collapsed"));
    }
  },

  /**
   * Shows or hides the panel for good, in Zero-G too: Zero-G itself hides
   * the panel as it starts and gives it back as it ends (`SvalToolbar`).
   *
   * @param {boolean} show
   */
  setVisible(show) {
    const container = document.getElementById("sval-panel-container");
    if (container && show === container.hasAttribute("sval-collapsed")) {
      this._modules.slide(container, show);
    }
  },

  /**
   * The panel toggle's key, its Workspaces menu item (`SvalMenuBar`) and
   * the Launcher's command: shows the panel with focus on the row of the
   * tab being viewed, which always has one (`SvalPanelSelection.reveal`), or
   * hides it. Focus in the panel as it hides goes to the page, so it is not
   * left in a panel out of sight.
   */
  toggleFromKey() {
    const container = document.getElementById("sval-panel-container");
    if (!container || container.hidden) {
      return;
    }
    // Zero-G keeps the panel hidden: the key slides it in for a moment.
    if (this._modules.zeroG()) {
      if (this._modules.SvalPanelReveal.toggleMomentary(window)) {
        this._focusRow(this.selection.viewedId());
      }
      return;
    }
    const show = container.hasAttribute("sval-collapsed");
    if (!show && container.contains(document.activeElement)) {
      this._modules.SvalTabBrowser.of(window).selectedBrowser.focus();
    }
    this.toggleVisible();
    if (show) {
      this._focusRow(this.selection.viewedId());
    }
  },

  /**
   * The modules this file reaches for. A lazy getter rather than top-level
   * imports because `sval-panel.js` is a classic script in the chrome window,
   * which has no static `import`; lazy so a window that never reaches the
   * panel does not pull in the engine's chrome-side module.
   */
  get _modules() {
    if (!this.__modules) {
      this.__modules = {};
      ChromeUtils.defineESModuleGetters(this.__modules, {
        htmlElement: "moz-src:///browser/components/sval/SvalDom.sys.mjs",
        shadeScrollEdges: "moz-src:///browser/components/sval/SvalDom.sys.mjs",
        askNewContainer:
          "moz-src:///browser/components/sval/SvalNewWorkspace.sys.mjs",
        AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
        openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
        AgentWindowMarking:
          "moz-src:///browser/components/sval/SvalAgentMarking.sys.mjs",
        SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
        SvalDirect: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
        notesInTabs:
          "moz-src:///browser/components/sval/SvalAgentToolsMarkup.sys.mjs",
        brandURL: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
        modelBrandOf:
          "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
        chooseEmoji:
          "moz-src:///browser/components/sval/SvalEmojiPicker.sys.mjs",
        drawableEmojiGroups:
          "moz-src:///browser/components/sval/SvalEmojiPicker.sys.mjs",
        EMOJI_GROUPS:
          "moz-src:///browser/components/sval/SvalEmojiData.sys.mjs",
        SvalBlocking: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
        SvalCritical: "moz-src:///browser/components/sval/SvalCritical.sys.mjs",
        SvalFeedbackForm:
          "moz-src:///browser/components/sval/SvalFeedbackForm.sys.mjs",
        SvalToolbar: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
        zeroG: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
        toolbarPlace: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
        setToolbarPlace:
          "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
        endLaunchSplash:
          "moz-src:///browser/components/sval/SvalWindow.sys.mjs",
        LEVEL_PREF: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
        SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
        SvalFavorites:
          "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
        SvalFavoriteIcons:
          "moz-src:///browser/components/sval/SvalFavoriteIcons.sys.mjs",
        FAVORITE_ICONS_CHANGED_TOPIC:
          "moz-src:///browser/components/sval/SvalFavoriteIcons.sys.mjs",
        SvalFavoritesStore:
          "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
        FAVORITES_ROOT:
          "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
        SvalFavoritesMenu:
          "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs",
        SvalFavoritesView:
          "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
        SvalFavoritesEditor:
          "moz-src:///browser/components/sval/SvalFavoritesEditor.sys.mjs",
        SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
        canUnload: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
        isKeptLoaded:
          "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
        setKeptLoaded:
          "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
        copyMarkdownLink:
          "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
        copyCleanAddress:
          "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
        unloadTabs: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
        ARCHIVE_TIMES: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
        AUTO_ARCHIVE_PREF:
          "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
        NEVER: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
        SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
        choiceLabel: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
        SvalClock: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
        SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
        SvalExtensionGroupColors:
          "moz-src:///browser/components/sval/SvalExtensionGroupColors.sys.mjs",
        GROUP_COLORS_TOPIC:
          "moz-src:///browser/components/sval/SvalExtensionGroupColors.sys.mjs",
        SvalExtensionTheme:
          "moz-src:///browser/components/sval/SvalExtensionTheme.sys.mjs",
        SvalDesktopTheme:
          "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
        DESKTOP_THEME_TOPIC:
          "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs",
        TRANSPARENCY_PREF:
          "moz-src:///browser/components/sval/SvalTransparency.sys.mjs",
        windowMaterial:
          "moz-src:///browser/components/sval/SvalTransparency.sys.mjs",
        SvalDeviceNames:
          "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
        SvalDownloadWorkspaces:
          "moz-src:///browser/components/sval/SvalDownloadWorkspaces.sys.mjs",
        DEVICE_NAMES_TOPIC:
          "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
        SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
        liveOf: "moz-src:///browser/components/sval/SvalSiteControls.sys.mjs",
        SvalMediaVideo:
          "moz-src:///browser/components/sval/SvalMediaVideo.sys.mjs",
        SvalFeeds: "moz-src:///browser/components/sval/SvalFeeds.sys.mjs",
        SvalFeedLinks:
          "moz-src:///browser/components/sval/SvalFeedLinks.sys.mjs",
        FEEDS_CHANGED_TOPIC:
          "moz-src:///browser/components/sval/SvalFeeds.sys.mjs",
        HIDE_READ_PREF: "moz-src:///browser/components/sval/SvalFeeds.sys.mjs",
        signInPageFor:
          "moz-src:///browser/components/sval/SvalFeedServices.sys.mjs",
        slide: "moz-src:///browser/components/sval/SvalSlide.sys.mjs",
        REOPEN_TAB_COMMAND:
          "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        SvalPanelRowMenu:
          "moz-src:///browser/components/sval/SvalPanelRowMenu.sys.mjs",
        SvalPanelSlide:
          "moz-src:///browser/components/sval/SvalPanelSlide.sys.mjs",
        SvalPanelSwitcher:
          "moz-src:///browser/components/sval/SvalPanelSwitcher.sys.mjs",
        SvalPanelStrip:
          "moz-src:///browser/components/sval/SvalPanelStrip.sys.mjs",
        SvalPanelDrag:
          "moz-src:///browser/components/sval/SvalPanelDrag.sys.mjs",
        SvalPanelUndo:
          "moz-src:///browser/components/sval/SvalPanelUndo.sys.mjs",
        SvalPanelSelection:
          "moz-src:///browser/components/sval/SvalPanelSelection.sys.mjs",
        SvalPanelReveal:
          "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs",
        pinGuidOf: "moz-src:///browser/components/sval/SvalPinTab.sys.mjs",
        SvalFirstRun: "moz-src:///browser/components/sval/SvalFirstRun.sys.mjs",
        SvalFirstRunModel:
          "moz-src:///browser/components/sval/SvalFirstRunModel.sys.mjs",
        SvalIdentity: "moz-src:///browser/components/sval/SvalIdentity.sys.mjs",
        SvalSecretStore:
          "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs",
        SvalRemoteFolder:
          "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs",
        SvalCloudSignIn:
          "moz-src:///browser/components/sval/SvalCloudSignIn.sys.mjs",
        SvalSharedFolder:
          "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs",
        SvalSerialQueue:
          "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs",
        SvalBackupKey:
          "moz-src:///browser/components/sval/SvalBackupKey.sys.mjs",
        SvalICloudKeychain:
          "moz-src:///browser/components/sval/SvalICloudKeychain.sys.mjs",
        SvalHomePage: "moz-src:///browser/components/sval/SvalHomePage.sys.mjs",
        SvalKagi: "moz-src:///browser/components/sval/SvalKagi.sys.mjs",
        SvalPasswordManager:
          "moz-src:///browser/components/sval/SvalPasswordManager.sys.mjs",
        SvalPinsRow: "moz-src:///browser/components/sval/SvalPinsRow.sys.mjs",
        SvalFolderUpkeep:
          "moz-src:///browser/components/sval/SvalFolderUpkeep.sys.mjs",
        SvalScope: "moz-src:///browser/components/sval/SvalScope.sys.mjs",
        SvalSession: "moz-src:///browser/components/sval/SvalSession.sys.mjs",
        SvalSyncState:
          "moz-src:///browser/components/sval/SvalSyncState.sys.mjs",
        tidySeparators: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
        SvalLocalSettings:
          "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs",
        SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
        MENU_KEYS: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        NEW_WORKSPACE_KEY:
          "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        SWIPE_WORKSPACES_PREF:
          "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        dropSide:
          "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
        showDropLine:
          "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
        describeKey: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        ariaShortcut: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        shortcutText: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        clickText: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
        describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
        SvalIsolatedTabs:
          "moz-src:///browser/components/sval/SvalIsolatedTabs.sys.mjs",
        SvalKeyJoin: "moz-src:///browser/components/sval/SvalKeyJoin.sys.mjs",
        SvalPairing: "moz-src:///browser/components/sval/SvalPairing.sys.mjs",
        forgetPairingEnded:
          "moz-src:///browser/components/sval/SvalOwnNotices.sys.mjs",
        sayPairingEnded:
          "moz-src:///browser/components/sval/SvalOwnNotices.sys.mjs",
        SvalPairingLook:
          "moz-src:///browser/components/sval/SvalPairing.sys.mjs",
        SvalPreferences:
          "moz-src:///browser/components/sval/SvalPreferences.sys.mjs",
        SvalPrivateSession:
          "moz-src:///browser/components/sval/SvalPrivateSession.sys.mjs",
        SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
        tabSubject: "moz-src:///browser/components/sval/SvalTabDragOut.sys.mjs",
        SvalPush: "moz-src:///browser/components/sval/SvalPush.sys.mjs",
        SvalRegion: "moz-src:///browser/components/sval/SvalRegion.sys.mjs",
        SvalRestore: "moz-src:///browser/components/sval/SvalRestore.sys.mjs",
        SvalSearchConfig:
          "moz-src:///browser/components/sval/SvalSearchConfig.sys.mjs",
        SvalSettingsSync:
          "moz-src:///browser/components/sval/SvalSettingsSync.sys.mjs",
        SvalTabBrowser:
          "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
        SvalHistorySidebar:
          "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
        SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
        siteOf: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
        SvalWindowWorkspace:
          "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
        whereLeft:
          "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
        workspaceOfBrowser:
          "moz-src:///browser/components/sval/SvalVisitWorkspaces.sys.mjs",
        takeArcCard: "moz-src:///browser/components/sval/SvalCard.sys.mjs",
        latestNodes:
          "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
        markCopyRead:
          "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
        isCopyRead:
          "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
        SvalWebDriver:
          "moz-src:///browser/components/sval/SvalWebDriver.sys.mjs",
        SvalWorkspaceJar:
          "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
        BrowserWindowTracker:
          "resource:///modules/BrowserWindowTracker.sys.mjs",
        PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
        PrivateBrowsingUtils:
          "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
        SearchService:
          "moz-src:///toolkit/components/search/SearchService.sys.mjs",
        SvalSessionStore:
          "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
        setTimeout: "resource://gre/modules/Timer.sys.mjs",
        ShellService:
          "moz-src:///browser/components/shell/ShellService.sys.mjs",
      });
      // `defineESModuleGetters` resolves each entry to the *export of that
      // name*, and `SvalPanelModel.sys.mjs` exports a set of functions rather
      // than one object of that name, so it is imported as a namespace
      // instead. Still lazily, for the same reason as the others.
      ChromeUtils.defineLazyGetter(this.__modules, "SvalPanelModel", () =>
        ChromeUtils.importESModule(
          "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
        )
      );
      ChromeUtils.defineLazyGetter(this.__modules, "SvalWorkspaceEntries", () =>
        ChromeUtils.importESModule(
          "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs"
        )
      );
      ChromeUtils.defineLazyGetter(this.__modules, "SvalTree", () =>
        ChromeUtils.importESModule(
          "moz-src:///browser/components/sval/SvalTree.sys.mjs"
        )
      );
      ChromeUtils.defineLazyGetter(this.__modules, "SvalAgentControl", () =>
        ChromeUtils.importESModule(
          "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
        )
      );
    }
    return this.__modules;
  },

  // ---------------------------------------------------------------- structure

  /**
   * Builds the panel's frame once. Rows are rebuilt on every render; this is
   * not.
   *
   * The elements are HTML inside the XUL `vbox` the mount point provides,
   * because ARIA tree semantics are what spec §10.5 requires and a XUL
   * `richlistbox` announces as a list. It also keeps roving `tabindex`
   * ordinary: every XUL element carries `-moz-user-focus: ignore` from
   * `toolkit/content/xul.css`, which HTML children do not inherit.
   *
   * @param {Element} container `#sval-panel-container`.
   */
  _build(container) {
    const { htmlElement } = this._modules;
    this.undo.dismiss();
    // Only what this build makes: the toolbar shares the container
    // (`SvalToolbar`), which owns it.
    for (const child of container.querySelectorAll(
      ":scope > :is(.sval-panel, .sval-panel-resizer)"
    )) {
      child.remove();
    }

    const root = htmlElement(document, "div", {
      attrs: { class: "sval-panel" },
    });

    // A window shows one workspace and the switcher is how the user goes to
    // another (spec §10.7). It sits above the tree because it names what the
    // tree is: the rows below it are this workspace's children and nothing
    // else, so a person who cannot see which workspace they are in cannot
    // read the panel at all.
    //
    // `aria-haspopup="menu"` and a `<menupopup>` rather than a `<select>`:
    // the list has to be able to carry each workspace's colour and emoji
    // (§10.7), which a native dropdown cannot, and a XUL popup brings
    // keyboard navigation, dismissal and platform placement with it.
    const switcher = htmlElement(document, "button", {
      attrs: {
        class: "sval-switcher",
        "data-command": "switchWorkspace",
        "aria-haspopup": "menu",
        "aria-expanded": "false",
      },
    });
    const switcherBar = htmlElement(document, "div", {
      attrs: { class: "sval-switcher-bar" },
    });
    // The strip of Workspaces stands in for the button when Settings ›
    // Workspaces picks it (`SvalPanelStrip.applyKind`).
    const strip = this.strip.build();
    switcherBar.append(switcher, strip);
    root.append(switcherBar);

    // What the panel draws of the workspace it shows: its pins, the header
    // and its tabs, the page a switch turns as one (`SvalPanelSlide`). The
    // page moves, so the tab list, which scrolls, never does itself.
    const page = htmlElement(document, "div", {
      attrs: { class: "sval-page" },
    });
    root.append(page);

    // The pins sit under the workspace, which decides which of them show
    // (pins spec §4), and above the tabs. `SvalPinsRow` fills it.
    const pins = htmlElement(document, "div");
    pins.hidden = true;
    page.append(pins);

    // Favorites sit in the panel's footer, fixed while the tabs scroll, as a
    // place of their own: a favorite opens from any workspace (import spec §2), so it
    // belongs to none. A private window shows them too: they are the
    // profile's, and opening one saves nothing. A window a WebDriver client
    // opened has none.
    const favorites = htmlElement(document, "button", {
      attrs: {
        class: "sval-favorites",
        "data-command": "openFavorites",
        "aria-haspopup": "menu",
        "aria-expanded": "false",
      },
    });
    const favoritesLabel = htmlElement(document, "span", {
      attrs: { class: "sval-label" },
    });
    favorites.append(favoritesLabel);
    const favoritesBar = htmlElement(document, "div", {
      attrs: { class: "sval-favorites-bar" },
    });
    favoritesBar.append(favorites);
    favoritesBar.hidden = this._inMemory && !this._isPrivate;

    const header = htmlElement(document, "div", {
      attrs: { class: "sval-panel-header sval-edge-above" },
    });
    const addTab = htmlElement(document, "button", {
      attrs: {
        class: "sval-newtab",
        "data-command": "addTab",
      },
    });
    const addTabLabel = htmlElement(document, "span", {
      attrs: { class: "sval-label" },
    });
    addTab.append(addTabLabel);
    // Settings › Keyboard can remap the key while the window is open, and
    // tells no one (`CustomKeys.changeKey`), so the tooltip is written again
    // each time the pointer or the focus reaches the button.
    for (const type of ["mouseover", "focus"]) {
      addTab.addEventListener(type, () => this._describeNewTab());
    }
    // "New workspace" is not here: a workspace is made where workspaces are
    // chosen, the switcher (`SvalPanelSwitcher.fill`).
    // Named in its tooltip as New tab is, which is all the 48px panel shows
    // of either name.
    const addGroup = htmlElement(document, "button", {
      attrs: {
        class: "sval-newtab is-folder",
        "data-command": "addGroup",
      },
    });
    const addGroupLabel = htmlElement(document, "span", {
      attrs: { class: "sval-label" },
    });
    addGroup.append(addGroupLabel);
    // New tab first: with Firefox's strip gone the panel is the only tab
    // surface, so the commonest act a tab surface has needs the first place in
    // it rather than only a keyboard shortcut.
    header.append(addTab, addGroup);

    // `aria-label` rather than a visible heading: the tree *is* the panel, and
    // a heading above it would cost every user a row of chrome to say so.
    // `_renderSwitcher` names it for the workspace it shows.
    // Several rows can be selected at once (spec §10.5).
    const tree = htmlElement(document, "div", {
      attrs: {
        class: "sval-tree",
        role: "tree",
        "aria-multiselectable": "true",
      },
    });

    // Marks at the tree's two ends. While one is out of view, rows lie past
    // that edge, and the part across it casts a shadow over them.
    const topEdge = htmlElement(document, "div", {
      attrs: {
        class: "sval-tree-edge",
        "aria-hidden": "true",
      },
    });
    const bottomEdge = htmlElement(document, "div", {
      attrs: {
        class: "sval-tree-edge",
        "aria-hidden": "true",
      },
    });

    const footer = htmlElement(document, "div", {
      attrs: { class: "sval-panel-footer sval-edge-below" },
    });
    // The sync indicator (spec §3) and the dismiss button a state may have.
    // `drawIndicator` fills it, and hides the row with no folder chosen.
    const syncRow = htmlElement(document, "div", {
      attrs: { class: "sval-sync-row" },
    });
    syncRow.hidden = true;
    const indicator = htmlElement(document, "button", {
      attrs: { class: "sval-sync-indicator" },
    });
    // A polite status region, so a state that needs a label is announced
    // when it appears; `drawIndicator` leaves an unchanged one alone, so it
    // is said once.
    const syncLabel = htmlElement(document, "span", {
      attrs: {
        class: "sval-sync-label",
        role: "status",
        "aria-live": "polite",
      },
    });
    indicator.append(
      htmlElement(document, "span", {
        attrs: { class: "sval-sync-icon", "aria-hidden": "true" },
      }),
      syncLabel
    );
    const syncActions = htmlElement(document, "span", {
      attrs: { class: "sval-sync-actions" },
    });
    syncRow.append(indicator, syncActions);
    // Send Feedback (feedback spec §2), across from the indicator and on its
    // own when no folder is chosen.
    const feedback = htmlElement(document, "button", {
      attrs: {
        class: "sval-feedback-button",
        "data-command": "toggleFeedback",
      },
    });
    // The window's now-playing card (spec §10.7), across the top of the
    // footer, drawn by `_paintMediaBar` and hidden while nothing plays
    // elsewhere. Its tab, with a speaker on its art, goes to the tab;
    // Picture-in-Picture, at the controls' start, opens its video in a
    // player of its own; Stop, at their end, ends the media and puts the
    // card away.
    const mediaBar = htmlElement(document, "div", {
      attrs: {
        class: "sval-media-bar",
        role: "group",
      },
    });
    mediaBar.hidden = true;
    const mediaTab = htmlElement(document, "button", {
      attrs: {
        class: "sval-media-tab",
        "data-command": "mediaGoToTab",
      },
    });
    const mediaIcon = htmlElement(document, "span", {
      attrs: {
        class: "sval-media-icon",
        "aria-hidden": "true",
      },
    });
    mediaIcon.append(
      htmlElement(document, "img", {
        attrs: { class: "sval-media-favicon", alt: "" },
      }),
      htmlElement(document, "span", { attrs: { class: "sval-media-badge" } })
    );
    // Artwork that fails to load, as one the page's rules refuse, gives way
    // to the tab's icon.
    mediaIcon.firstChild.addEventListener("error", () =>
      this._mediaArtRefused()
    );
    const mediaText = htmlElement(document, "span", {
      attrs: { class: "sval-media-text" },
    });
    mediaText.append(
      htmlElement(document, "span", { attrs: { class: "sval-media-title" } }),
      htmlElement(document, "span", { attrs: { class: "sval-media-place" } })
    );
    mediaTab.append(mediaIcon, mediaText);
    // Where the media is, and its length; dragging the scrubber moves it
    // there on release (`_scrubMedia`).
    const mediaPosition = htmlElement(document, "div", {
      attrs: { class: "sval-media-position" },
    });
    const mediaScrubber = htmlElement(document, "input", {
      attrs: {
        class: "sval-media-scrubber",
        type: "range",
        min: "0",
        step: "any",
      },
    });
    mediaScrubber.addEventListener("input", () => this._scrubMedia(false));
    mediaScrubber.addEventListener("change", () => this._scrubMedia(true));
    mediaPosition.append(
      htmlElement(document, "span", { attrs: { class: "sval-media-time" } }),
      mediaScrubber,
      htmlElement(document, "span", { attrs: { class: "sval-media-time" } })
    );
    const mediaControls = htmlElement(document, "div", {
      attrs: { class: "sval-media-controls" },
    });
    mediaControls.append(
      htmlElement(document, "button", {
        attrs: {
          class: "sval-media-control",
          "data-command": "mediaPictureInPicture",
          disabled: "",
        },
      })
    );
    for (const command of ["mediaPrevious", "mediaToggle", "mediaNext"]) {
      mediaControls.append(
        htmlElement(document, "button", {
          attrs: { class: "sval-media-control", "data-command": command },
        })
      );
    }
    mediaControls.append(
      htmlElement(document, "button", {
        attrs: {
          class: "sval-media-control",
          "data-command": "mediaStop",
        },
      })
    );
    mediaBar.append(mediaTab, mediaPosition, mediaControls);
    footer.append(mediaBar, favoritesBar, syncRow, feedback);

    const undoRegion = this._buildUndoRegion();
    page.append(header, tree);
    root.append(footer);
    document.getElementById("tabbrowser-tabbox").append(undoRegion);
    container.append(root, this._buildResizer(container));
    // The records' set stands beside Favorites while the toolbar is in the
    // panel.
    this._modules.SvalToolbar.footerBuilt(window, favoritesBar);

    // One marker for every between-rows drop, moved rather than re-made, and
    // kept after the last row by each render.
    const dropLine = htmlElement(document, "div", {
      attrs: {
        class: "sval-drop-line",
        "aria-hidden": "true",
      },
    });
    dropLine.hidden = true;
    // The two halves a drop in a row's middle draws over the row, New group
    // then the split, and the bar a page reordered in its split draws between
    // tiles. Overlays, like the line, so no row moves under the pointer.
    const dropMark = htmlElement(document, "div", {
      attrs: {
        class: "sval-drop-mark",
        "aria-hidden": "true",
      },
    });
    for (const half of ["group", "split"]) {
      const element = htmlElement(document, "div", {
        attrs: {
          class: "sval-drop-half",
          "data-half": half,
        },
      });
      element.append(
        htmlElement(document, "span", { attrs: { class: "sval-drop-icon" } }),
        htmlElement(document, "span", { attrs: { class: "sval-drop-label" } })
      );
      dropMark.append(element);
    }
    dropMark.hidden = true;
    const dropBar = htmlElement(document, "div", {
      attrs: {
        class: "sval-drop-bar",
        "aria-hidden": "true",
      },
    });
    dropBar.hidden = true;
    const dropAnnounce = htmlElement(document, "div", {
      attrs: {
        class: "sval-visually-hidden",
        "aria-live": "polite",
      },
    });
    root.append(dropAnnounce);

    // A fresh footer has no indicator drawn, whatever the last one showed.
    this._shownIndicator = null;
    this._shownIndicatorActions = null;
    this._rowEls = new Map();
    this._els = {
      container,
      root,
      switcher,
      strip,
      favorites,
      favoritesBar,
      header,
      tree,
      topEdge,
      bottomEdge,
      dropLine,
      dropMark,
      dropBar,
      dropAnnounce,
      footer,
      mediaBar,
      undoRegion,
      syncRow,
      indicator,
      syncLabel,
      syncActions,
      pins,
      page,
    };
    this._labelFrame();
    if (!this._followsLanguage) {
      this._followsLanguage = true;
      ChromeUtils.importESModule(
        "moz-src:///browser/components/sval/SvalText.sys.mjs"
      ).onLanguageChange(window, () => this._languageChanged());
    }
    this._applyPanelWidth();

    this._edgeObserver?.disconnect();
    this._edgeObserver = this._modules.shadeScrollEdges(tree, {
      topMarker: topEdge,
      bottomMarker: bottomEdge,
      top: header,
      bottom: footer,
    });

    tree.addEventListener("keydown", this);
    tree.addEventListener("overflow", this);
    tree.addEventListener("underflow", this);
    root.addEventListener("click", this);
    tree.addEventListener("dblclick", this);
    tree.addEventListener("contextmenu", this);
    this.switcher.listen(root, switcher);
    this.drag.listen(tree);
    window.addEventListener("unload", this, { once: true });

    // A row outlives renders, so a favicon cached after its row was built
    // reaches it here rather than through the next redraw.
    // What this build of the panel listens to, ended by the next build and
    // by the window going.
    this._listening?.end();
    const listening = this._modules.SvalScope.forWindow(window);
    this._listening = listening;
    const onFavicons = events => this._onFaviconsChanged(events);
    PlacesObservers.addListener(["favicon-changed"], onFavicons);
    listening.add(() =>
      PlacesObservers.removeListener(["favicon-changed"], onFavicons)
    );
    listening.topic(this._modules.SvalSyncState.CHANGED_TOPIC, () =>
      this.drawIndicator()
    );
    // The strip and the switcher mark each Workspace another window shows,
    // so they follow every other window's switch and close.
    const onOtherWindow = subject => {
      if (subject !== window) {
        this.switcher.refillOpen();
        this.strip.render();
      }
    };
    listening.topic("sval-window-workspace-shown", onOtherWindow);
    listening.topic("domwindowclosed", onOtherWindow);
    listening.topic(this._modules.FAVORITE_ICONS_CHANGED_TOPIC, () =>
      this._fillEmptyTabIcons()
    );

    // A private window shows no pins (pins spec §7).
    this._pins?.stop();
    this._pins = this._inMemory
      ? null
      : new this._modules.SvalPinsRow(window, this, pins);

    // The menus are parked in `#mainPopupSet`, outside the container this
    // empties, so each builder removes the one an earlier build parked: a
    // window keeps one of each, and an id names one element.
    this._els.contextMenu = this.rowMenu.build();
    this._els.workspaceMenu = this.switcher.buildWorkspaceMenu();
    this._els.switcherMenu = this.switcher.buildMenu();
    this._els.favoritesMenu = this._buildFavoritesMenu(favoritesBar);

    // Settings › Appearance picks the switcher and what the strip shows, the
    // strip's label row folds it, and every window follows as the choice is
    // made.
    const {
      SWITCHER_PREF,
      STRIP_NAMES_PREF,
      STRIP_NAMES_AT_PREF,
      STRIP_FOLDED_PREF,
    } = this._modules.SvalPanelModel;
    listening.pref(SWITCHER_PREF, () => this.strip.applyKind());
    for (const pref of [
      STRIP_NAMES_PREF,
      STRIP_NAMES_AT_PREF,
      STRIP_FOLDED_PREF,
    ]) {
      listening.pref(pref, () => this.strip.render());
    }
    this.strip.applyKind();
  },

  /** Whether this window's panel hears Sval's language change. */
  _followsLanguage: false,

  /**
   * Writes the text of the frame `_build` makes, which no render draws:
   * the footer's and the header's buttons, the now-playing card's fixed
   * labels and the panel's edge.
   */
  _labelFrame() {
    const { container, favorites, header, footer, mediaBar } = this._els;
    const label = (element, id, ...attributes) => {
      const text = this._text(id);
      for (const attribute of attributes) {
        element.setAttribute(attribute, text);
      }
      return text;
    };
    favorites.querySelector(".sval-label").textContent = this._text(
      "panel-favorites-button"
    );
    header.querySelector('[data-command="addTab"] > .sval-label').textContent =
      this._text("panel-new-tab-button");
    this._describeNewTab();
    const addGroup = header.querySelector('[data-command="addGroup"]');
    addGroup.querySelector(".sval-label").textContent = label(
      addGroup,
      "panel-new-group-button",
      "title"
    );
    label(
      footer.querySelector(".sval-feedback-button"),
      "panel-feedback-button",
      "title",
      "aria-label"
    );
    label(mediaBar, "panel-media-card-label", "aria-label");
    label(
      mediaBar.querySelector(".sval-media-scrubber"),
      "panel-media-position-label",
      "aria-label"
    );
    label(
      mediaBar.querySelector('[data-command="mediaPictureInPicture"]'),
      "panel-media-picture-in-picture",
      "title",
      "aria-label"
    );
    label(
      mediaBar.querySelector('[data-command="mediaStop"]'),
      "panel-media-stop",
      "title",
      "aria-label"
    );
    label(
      container.querySelector(":scope > .sval-panel-resizer"),
      "panel-resize-label",
      "aria-label"
    );
  },

  /**
   * Names New Tab's key in the button's tooltip, as the key is assigned
   * (`describeKey`).
   */
  _describeNewTab() {
    this._modules.describeKey(
      this._els.header.querySelector('[data-command="addTab"]'),
      "key_newNavigatorTab",
      this._text("panel-new-tab-button")
    );
  },

  /**
   * Reads again, in the language Sval changed to, every string the panel
   * keeps on show. The frame is labelled in place and the rows are drawn
   * afresh by a render, so the tree keeps its scroll position, its focus
   * and its selection, and a delete waiting on Undo still waits. A window
   * whose frame is not built yet reads its text as it builds.
   */
  _languageChanged() {
    if (!this._els) {
      return;
    }
    this._labelFrame();
    this.strip.label();
    this._pins?.label();
    // Each formats its fixed items as it is built, and takes the place of
    // the one of its name.
    this._els.contextMenu = this.rowMenu.build();
    this._els.workspaceMenu = this.switcher.buildWorkspaceMenu();
    // What each kept row and the footer's indicator were drawn from holds
    // no language, so neither would be drawn again for it.
    this._rowEls = new Map();
    this._shownIndicator = null;
    this._shownIndicatorActions = null;
    const { tree } = this._els;
    const scrolled = tree.scrollTop;
    this.render();
    tree.scrollTop = scrolled;
  },

  /**
   * @param {string} tag An HTML tag name.
   * @returns {Element} An HTML element.
   */
  _html(tag) {
    return document.createElementNS("http://www.w3.org/1999/xhtml", tag);
  },

  // ------------------------------------------------------------------- events

  handleEvent(event) {
    switch (event.type) {
      case "overflow":
      case "underflow":
        // Gecko's scroll port events, to chrome alone: `detail` 1 is the
        // horizontal axis, which the tree never scrolls.
        if (event.target === this._els.tree && event.detail !== 1) {
          event.target.toggleAttribute(
            "sval-scrolls",
            event.type === "overflow"
          );
        }
        break;
      case "unload":
        // A workspace is this window's own to delete, if nobody touched it,
        // when this window created it and no other window shows it. A window
        // on a tree in memory writes nothing, and a popup shows its opener's
        // workspace (§10.7).
        if (this._observer) {
          const dropUntouched =
            !this._inMemory &&
            window.toolbar.visible &&
            this._workspace.id === this._workspace.madeId &&
            !this._workspace.shownElsewhere().has(this._workspace.id);
          // A window an extension opened takes its workspace with it,
          // whatever the workspace holds: the extension is done with what it
          // put there. As Sval quits the window is no one's to close, and
          // the session brings it back on its workspace.
          const dropUsed =
            dropUntouched &&
            this._modules.SvalPanelModel.isExtensionWindow(window) &&
            !Services.startup.shuttingDown;
          const flushed = this._observer.detach({ dropUntouched, dropUsed });
          if (dropUntouched && this._workspace.id) {
            this._modules.SvalPanelModel.holdWhileClosing(
              this._workspace.id,
              flushed
            );
          }
        }
        if (this._startRetryTimer !== null) {
          window.clearTimeout(this._startRetryTimer);
          this._startRetryTimer = null;
        }
        this._forgetAgentListener?.();
        this._forgetControlListener?.();
        this._agentMarking?.destroy();
        break;
      case "keydown":
        this._onKeyDown(event);
        break;
      case "click":
        this._onClick(event);
        break;
      case "dblclick":
        this._onDoubleClick(event);
        break;
      case "contextmenu":
        this._onContextMenu(event);
        break;
    }
  },
};
