/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Drawing the workspace panel's tree: a row for each visible node, a split's
 * row and its panes, tab icons, and the words a row is read and shown by. A row
 * is rebuilt only when what it draws has changed.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

{
  /**
   * How long a tab's row takes to fade in as the tab opens and out as it
   * closes. Matches the `sval-row-opening` and `sval-row-leaving` animations in
   * `sval-panel.css`, and is how long a closed row is kept for its fade.
   */
  const ROW_FADE_MS = 150;

  /**
   * How long a read post takes to fade, then fold away. Matches the
   * `sval-read-post-fade` and `sval-read-post-fold` animations in
   * `sval-panel.css`.
   */
  const READ_POST_FOLD_MS = 300;

  /**
   * The page a pane waiting for a pick shows: Firefox's split-view picker
   * (`opentabs-splitview.mjs`, split-view spec §5.1).
   */
  const PICKER_URL = "about:opentabs";

  /**
   * Whether a Satellite Feed's item tab shows a page other than its item's,
   * where the user went from it or a site sent it.
   *
   * @param {object} row
   * @param {?object} item `SvalFeeds.itemOf`'s answer.
   * @returns {boolean}
   */
  const isOffItem = (row, item) =>
    !!item?.url && !!row.url && row.url !== item.url;

  /**
   * A media time as a player shows it: "1:05", or "1:02:05" past an hour.
   *
   * @param {number} seconds
   * @returns {string}
   */
  const mediaClock = seconds => {
    const whole = Math.max(0, Math.floor(seconds || 0));
    const hours = Math.floor(whole / 3600);
    const minutes = Math.floor((whole % 3600) / 60);
    const secs = String(whole % 60).padStart(2, "0");
    return hours
      ? `${hours}:${String(minutes).padStart(2, "0")}:${secs}`
      : `${minutes}:${secs}`;
  };

  /**
   * The message for what a row says of a tab Sval will not open on this
   * device (`SvalRestore.opensHere`), in its tooltip and its description.
   */
  const UNOPENABLE_TEXT = "panel-row-unopenable";

  /**
   * What keeps a Satellite Feed from filling, by its status: the messages
   * for the status line's label, for the label within a row's description
   * and for its one fix, and the command the fix runs (feeds spec §4).
   */
  const FEED_STATUS_TEXT = {
    "signed-out": {
      label: "panel-feed-signed-out",
      described: "panel-feed-signed-out-described",
      fix: "panel-feed-sign-in",
      command: "feedSignIn",
    },
    offline: {
      label: "panel-feed-offline",
      described: "panel-feed-offline-described",
      fix: "panel-feed-try-again",
      command: "refresh",
    },
    "service-error": {
      label: "panel-feed-service-error",
      described: "panel-feed-service-error-described",
      fix: "panel-feed-try-again",
      command: "refresh",
    },
  };

  const UPDATED_UNITS = [
    ["day", 24 * 60 * 60 * 1000],
    ["hour", 60 * 60 * 1000],
    ["minute", 60 * 1000],
  ];

  /**
   * When a Satellite Feed last filled, as its status line says it:
   * "Updated 40 minutes ago."
   *
   * @param {number} at Milliseconds since the epoch.
   * @returns {string}
   */
  function updatedText(at) {
    const ago = Math.max(0, Date.now() - at);
    if (ago < 60 * 1000) {
      return SvalPanel._text("panel-feed-updated-just-now");
    }
    const say = new Intl.RelativeTimeFormat(undefined, { numeric: "auto" });
    for (const [unit, ms] of UPDATED_UNITS) {
      if (ago >= ms || unit === "minute") {
        return SvalPanel._text("panel-feed-updated", {
          ago: say.format(-Math.floor(ago / ms), unit),
        });
      }
    }
    return "";
  }

  /** The message for what an isolated tab's mark means, in its tooltip. */
  const ISOLATED_TAB_TEXT = "panel-row-isolated-tooltip";

  /**
   * What a card's box sets: where it starts, how deep it is, and how it
   * steps off a block of its own lightness.
   */
  const CARD_PROPERTIES = [
    "--sval-card-depth",
    "--sval-card-from",
    "--sval-card-in-card",
    "--sval-s-level",
    "--sval-row-on-l",
    "--sval-frame-on-l",
    "--sval-surface-dark",
    "--sval-block-dir",
    "--sval-tint-alpha",
  ];

  Object.assign(SvalPanel, {
    /**
     * What the last render drew from, so the next one can tell a tab that
     * opened or closed from one that was only scrolled, folded or redrawn:
     * the workspace shown and the id of every tab node in the document.
     */
    _drawnFrom: null,

    /** When each tab's row started fading in, by node id. */
    _openingRows: new Map(),

    /**
     * When each group's box started unfolding, by node id: a group shown
     * inside one just opened.
     */
    _openingBoxes: new Map(),

    /**
     * Rows of tabs that have closed, kept while they fade out: each with its
     * element, the id of the group whose box held it (null for the tree), the
     * id of the row or box it follows there (null for the first), and when it
     * started.
     */
    _leavingRows: [],

    /**
     * Each drawn row's element and the {@link _rowSignature} it was built from,
     * by node id.
     */
    _rowEls: new Map(),

    /** Each drawn group's box ({@link _groupBox}), by node id. */
    _groupEls: new Map(),

    /**
     * Draws every row the collapse state says is visible.
     *
     * A row is rebuilt only when what it draws has changed ({@link _rowSignature})
     * and moved only when its place has, so a title changing in one tab touches
     * one row, and every other row keeps its element, its focus and any animation
     * it is part way through. Spec §10.4 wants this list virtualised, so
     * `aria-setsize` and `aria-posinset` are computed from the document rather
     * than from the rows drawn, and stay the full set size when only part of the
     * set is on screen.
     */
    render() {
      this._withTabLookups(() => this._drawRows());
      // A switch slides from the frame that first draws the workspace
      // switched to, with its rows and its colour (`SvalPanelSlide`).
      this.slide.drawn(this._workspace.id);
      // A tab that closes or leaves can take the media the footer shows.
      this._paintMediaBar();
    },

    /**
     * Draws once for every tab hidden or shown in this turn. Closing tabs
     * hides each of them while the close waits on the tree's write
     * (`SvalTabBrowser.closeTabs`), and a draw for each would draw every row
     * once per tab.
     */
    renderAfterThisTurn() {
      if (this._renderQueued) {
        return;
      }
      this._renderQueued = true;
      queueMicrotask(() => {
        this._renderQueued = false;
        if (!window.closed) {
          this.render();
        }
      });
    },

    /** Whether {@link renderAfterThisTurn} has a draw waiting. */
    _renderQueued: false,

    /**
     * The children of each node of `_nodes` (`SvalTree.childrenByParent`)
     * while a {@link _withTabLookups} pass runs, built on its first use in the
     * pass and dropped when the pass ends. `nodes` is the map it indexes,
     * and it is built again for any other `_nodes`.
     *
     * @type {?{nodes: ?object, byParent: ?Map<string|null, string[]>}}
     */
    _treeIndex: null,

    /**
     * Runs `fn` with the observer answering which tab each node has from one
     * read of the tabs (`SvalTabObserver.withTabLookups`), and the tree's
     * children from one index of it ({@link _childrenByParent}), for a pass
     * that asks them of many rows.
     *
     * @param {Function} fn Synchronous.
     */
    _withTabLookups(fn) {
      const outer = this._treeIndex;
      this._treeIndex ??= { nodes: null, byParent: null };
      try {
        if (this._observer) {
          this._observer.withTabLookups(fn);
        } else {
          fn();
        }
      } finally {
        if (!outer) {
          this._treeIndex = null;
        }
      }
    },

    /**
     * `SvalTree.childrenByParent(this._nodes)`, built once per
     * {@link _withTabLookups} pass and afresh outside one.
     *
     * @returns {Map<string|null, string[]>}
     */
    _childrenByParent() {
      const { childrenByParent } = this._modules.SvalTree;
      const index = this._treeIndex;
      if (!index) {
        return childrenByParent(this._nodes);
      }
      if (index.nodes !== this._nodes) {
        index.nodes = this._nodes;
        index.byParent = childrenByParent(this._nodes);
      }
      return index.byParent;
    },

    /**
     * The body of {@link render}.
     */
    _drawRows() {
      const tree = this._els.tree;

      this._renderSwitcher();
      this.selection.follow();
      const drawn = this._rows;
      this._rows = this._rowsToDraw();

      this.selection.prune();

      const hadFocus = tree.contains(document.activeElement);
      const drawsId = id => !!this._rowFor(id);
      const selected = this.selection.viewedId();
      if (!hadFocus && drawsId(selected)) {
        // The tree is entered on the tab being viewed (the ARIA tree pattern),
        // so Tab into the panel after Ctrl+Tab lands where the user is.
        this._focusedId = selected;
      } else if (this._focusedId && !drawsId(this._focusedId)) {
        // A focused row that leaves (closed, moved away, or gone in a peer's
        // change) hands focus to the row that takes its place, so a keyboard user
        // is not sent back to the top of the tree.
        const index = this._modules.SvalPanelModel.rowIndexIn(
          drawn,
          this._focusedId
        );
        this._focusedId =
          index >= 0
            ? (this._rows[Math.min(index, this._rows.length - 1)]?.id ?? null)
            : null;
      }
      if (!this._focusedId && this._rows.length) {
        this._focusedId = this._rows[0].id;
      }
      // A split's row is entered on one of its panes.
      this._focusedId = this._focusIdFor(this._focusedId);

      const now = this._noteRowMotion(drawn);
      const drawnEls = new Map();
      const groupEls = new Map();
      const surface = this.windowBlockSurface();
      // What each parent holds, in order: the tree, then each group's box,
      // which holds the group's row and the rows drawn under it.
      const lists = new Map([[tree, [{ element: this._els.topEdge }]]]);
      const keyOf = new Map([[tree, null]]);
      const want = (parent, entry, key) => {
        lists.get(parent).push(entry);
        for (const leaving of this._leavingRows) {
          if (leaving.parent === keyOf.get(parent) && leaving.after === key) {
            lists.get(parent).push({
              element: leaving.element,
              since: leaving.since,
            });
          }
        }
      };
      for (const leaving of this._leavingRows) {
        if (leaving.parent === null && leaving.after === null) {
          lists.get(tree).push({
            element: leaving.element,
            since: leaving.since,
          });
        }
      }
      // Rows and boxes that start unfolding in this render.
      const unfolding = [];
      const open = [];
      for (const row of this._rows) {
        const signature = this._rowSignature(row);
        const kept = this._rowEls.get(row.id);
        let element;
        if (kept?.signature === signature) {
          element = kept.element;
          if (row.panes) {
            this._paintPanesText(row, element);
          } else {
            if (kept.name !== row.name || kept.url !== row.url) {
              this._paintRowText(element.querySelector(".sval-row-name"), row);
            }
            const icon = element.querySelector(".sval-row-icon");
            if (icon && kept.url !== row.url) {
              this.fillTabIcon(icon, row.id, row.url);
            }
          }
        } else {
          element = this._rowElement(row);
        }
        drawnEls.set(row.id, {
          element,
          signature,
          name: row.name,
          url: row.url,
        });
        for (const pane of row.panes ?? []) {
          drawnEls.set(pane.id, {
            element: element.querySelector(
              `.sval-split-pane[data-node-id="${CSS.escape(pane.id)}"]`
            ),
            name: pane.name,
            url: pane.url,
          });
        }
        this._paintRowState(element, row);
        const since = this._openingRows.get(row.id);
        element.classList.toggle("sval-row-opening", since !== undefined);
        if (since === undefined) {
          element.style.removeProperty("animation-delay");
        }
        while (open.length && open.at(-1).depth >= row.depth) {
          open.pop();
        }
        if (since === now) {
          unfolding.push(element);
        }
        const parent = open.at(-1)?.box ?? tree;
        if (row.kind !== this._modules.SvalTree.GROUP) {
          want(parent, { element, since }, row.id);
          continue;
        }
        const box = this._groupEls.get(row.id) ?? this._groupBox(row.id);
        this._paintGroup(box, row, surface);
        groupEls.set(row.id, box);
        lists.set(box, []);
        keyOf.set(box, row.id);
        want(box, { element, since }, row.id);
        const boxSince = this._openingBoxes.get(row.id);
        if (boxSince === undefined) {
          box.classList.remove("sval-row-opening");
          box.style.removeProperty("height");
          box.style.removeProperty("animation-delay");
        } else if (boxSince === now) {
          unfolding.push(box);
        }
        want(parent, { element: box, since: boxSince }, row.id);
        open.push({ depth: row.depth, box });
      }
      lists
        .get(tree)
        .push(
          { element: this._els.dropLine },
          { element: this._els.dropMark },
          { element: this._els.dropBar },
          { element: this._els.bottomEdge }
        );
      this._rowEls = drawnEls;
      this._groupEls = groupEls;

      // An element is inserted only where it is not already in place.
      // Inserting restarts its CSS animation, so one in the middle of a fade
      // is resumed where it had reached by a negative delay. An element that
      // belongs in another parent is left for that parent's turn, which
      // moves it.
      const keep = new Set();
      for (const list of lists.values()) {
        for (const { element } of list) {
          keep.add(element);
        }
      }
      for (const [parent, list] of lists) {
        const here = new Set(list.map(({ element }) => element));
        const drop = gone => {
          if (!keep.has(gone)) {
            gone.remove();
          }
        };
        let next = parent.firstChild;
        for (const { element, since } of list) {
          while (next && !here.has(next)) {
            const gone = next;
            next = next.nextSibling;
            drop(gone);
          }
          if (element === next) {
            next = next.nextSibling;
            continue;
          }
          if (since !== undefined) {
            element.style.animationDelay = `${since - now}ms`;
          }
          parent.insertBefore(element, next);
        }
        while (next) {
          const gone = next;
          next = next.nextSibling;
          drop(gone);
        }
      }
      this._leavingRows = this._leavingRows.filter(
        leaving => leaving.element.isConnected
      );
      this._markGroupEnds();
      this._startUnfolding(unfolding);
      this.drag.paint();
      const onRow = document.activeElement?.closest?.(
        ".sval-row[data-node-id]"
      );
      if (hadFocus && !(onRow && tree.contains(onRow))) {
        // A focused row that was rebuilt or left took the focus with it, to the
        // document or to a row fading out. Putting it on the row that holds the
        // roving focus is what keeps keyboard-only use from falling out of the
        // panel on every mutation.
        this._rowElementFor(this._focusedId)?.focus();
      }
      this._fitGradients();
      // The pins that show follow the workspace and its document.
      this._pins?.render();
      this.drawIndicator();
    },

    /**
     * The rows the document gives this window (`SvalPanelModel.rows`), the
     * group colour the Edit dialog is trying included.
     *
     * @returns {object[]}
     */
    _rowsToDraw() {
      return this._rowsOf(this._drawnId, this.selection.viewedId());
    },

    /**
     * The rows a workspace's tab list draws, as {@link _rowsToDraw} draws
     * them for the workspace this window shows.
     *
     * @param {string} root A workspace id.
     * @param {?string} selected The tab drawn as the one being viewed.
     * @returns {object[]} `SvalPanelModel.rows`.
     */
    _rowsOf(root, selected) {
      return this._modules.SvalPanelModel.rows(this._nodes, {
        isCollapsed: id => this._settings.isCollapsed(id),
        root,
        selected,
        hidden: this._hiddenTabIds(),
        transparent: this.undo.transparentIds(),
        pendingName: id => this._observer?.pendingName(id),
        preview: this._groupPreview,
        drawnOver: new Map(
          [...this.extensionGroupColors()].map(([id, { color }]) => [id, color])
        ),
      });
    },

    /**
     * Where this panel's own rows are drawn, as {@link _rowElement} reads
     * it: the window its group blocks step from (`windowBlockSurface`).
     * Another workspace's list, drawn for a swipe's preview of it, has its
     * own.
     *
     * @returns {{surface: object}}
     */
    _drawnIn() {
      return { surface: this.windowBlockSurface() };
    },

    /**
     * The colour the Edit Group dialog is trying on a group, `{id, color}`,
     * which every draw of the rows wears in place of the group's own
     * ({@link previewGroupColor}); null when no dialog is.
     *
     * @type {?{id: string, color: string|object|null}}
     */
    _groupPreview: null,

    /**
     * Wears `color` on group `id`'s rows while the Edit Group dialog is open,
     * so each change shows on the panel, or puts the group's own colour back
     * with a null `id`.
     *
     * A change that leaves every row in the same coloured groups repaints
     * only the group's rows and the boxes of the group and the groups
     * nested in it, and lays its gradient under its rows again; the dialog sends
     * one on each frame of a drag. A change between a colour and none adds
     * or takes away the group's cards, so the rows are drawn again.
     *
     * @param {string|null} id A group id.
     * @param {string|object|null} [color] The colour, filtered for a group.
     */
    previewGroupColor(id, color = null) {
      const target = id ?? this._groupPreview?.id;
      if (!target) {
        return;
      }
      this._groupPreview = id ? { id, color } : null;
      this._withTabLookups(() => {
        const next = this._rowsToDraw();
        const blocksOf = row => row.chain.map(block => block.id).join(" ");
        if (
          next.length !== this._rows.length ||
          next.some(
            (row, index) =>
              row.id !== this._rows[index].id ||
              blocksOf(row) !== blocksOf(this._rows[index])
          )
        ) {
          this.render();
          return;
        }
        next.forEach((row, index) => {
          const drawn = this._rowEls.get(row.id);
          if (!drawn || !row.chain.some(block => block.id === target)) {
            return;
          }
          this._paintAccents(drawn.element, row);
          const box = this._groupEls.get(row.id);
          if (box) {
            this._paintGroup(box, row, this.windowBlockSurface());
          }
          // The next draw keeps the row only if it would draw this colour.
          drawn.signature = this._rowSignature(row);
          this._rows[index] = row;
        });
        this._fitGradients();
      });
    },

    /**
     * Everything {@link _rowElement} draws a row from but its name and address,
     * as one string, so a row whose string has not changed keeps its element.
     * State that changes
     * without the document changing (selection, the roving focus, a tab
     * loading, who controls an agent's tab) and the row's place among its
     * siblings are left out and painted on every row by {@link _paintRowState}
     * instead.
     *
     * @param {object} row A row from `SvalPanelModel.rows`.
     * @returns {string}
     */
    _rowSignature(row) {
      // A row's name and address change on their own as its page loads and
      // retitles itself, which an open mail or chat tab does all day, so they
      // are painted into the kept row ({@link _paintRowText}). Its place among
      // its siblings changes for every sibling opened or closed, so that is
      // painted too ({@link _paintRowState}); rebuilding for it would rebuild
      // every row of a workspace on each new tab.
      // A split's panes are painted the same way, all but whether one is
      // waiting for a pick, which is drawn differently.
      const panes = row.panes?.map(pane => [pane.id, pane.url === PICKER_URL]);
      return JSON.stringify([
        {
          ...row,
          name: row.panes ? row.name : null,
          url: null,
          setsize: null,
          posinset: null,
          panes,
        },
        !!this._agentLabel,
        row.tint ? this._blockSurfaceKey() : null,
      ]);
    },

    /**
     * Writes a row's name, and its address in the tooltip.
     *
     * @param {Element} name The row's `.sval-row-name`.
     * @param {object} row A row from `SvalPanelModel.rows`.
     */
    _paintRowText(name, row) {
      name.textContent = row.name || this._untitled(row.kind, row.url);
      if (row.url) {
        const why =
          row.kind === this._modules.SvalTree.TAB &&
          !this._observer?.isLoaded(row.id) &&
          !this._opensHere(row.id)
            ? `\n${this._text(UNOPENABLE_TEXT)}`
            : "";
        name.setAttribute("title", `${row.name}\n${row.url}${why}`);
      } else if (row.name) {
        name.setAttribute("title", row.name);
      } else {
        name.removeAttribute("title");
      }
    },

    /**
     * Paints the state of a row that changes without the row itself changing:
     * its place among its siblings, and what changes without the document
     * changing at all.
     *
     * @param {Element} el A `.sval-row`.
     * @param {object} row A row from `SvalPanelModel.rows`.
     */
    _paintRowState(el, row) {
      el.setAttribute("aria-setsize", String(row.setsize));
      el.setAttribute("aria-posinset", String(row.posinset));
      if (row.panes) {
        this._paintSplitState(el, row);
        return;
      }
      el.setAttribute(
        "aria-selected",
        this.selection.has(row.id) ? "true" : "false"
      );
      this._setTabStop(el, row.id === this._focusedId);
      this._paintRowSound(el, row);
      if (row.feed || row.feedItem) {
        this._paintFeedState(el, row);
      }
      if (row.kind === this._modules.SvalTree.TAB) {
        this._setTabLoaded(el, row.id, row);
      } else {
        this._describeRow(el, row);
      }
    },

    /**
     * Paints what this device holds of a Satellite Feed or one of its items,
     * which changes with each fetch and never with the document: the feed's
     * status, its loader, its unread count and its status or empty line,
     * and an item's second line and unread dot (feeds spec §4).
     *
     * @param {Element} el A `.sval-row`.
     * @param {object} row A row from `SvalPanelModel.rows`.
     */
    /**
     * A refresh turns the feed's glyph. Most refreshes answer in a moment,
     * so the glyph finishes the turn it is on, at least one whole turn, or
     * the refresh would show nothing.
     *
     * @param {Element} el The feed's row.
     * @param {string} id The feed's node.
     * @param {boolean} busy Whether the feed is fetching.
     */
    _paintFeedBusy(el, id, busy) {
      if (busy) {
        el.setAttribute("data-busy", "");
        return;
      }
      const glyph = el.querySelector(":scope > .sval-row-feed");
      if (
        !el.hasAttribute("data-busy") ||
        el.hasAttribute("data-busy-ending")
      ) {
        return;
      }
      if (!glyph?.getAnimations().length) {
        el.removeAttribute("data-busy");
        return;
      }
      el.setAttribute("data-busy-ending", "");
      glyph.addEventListener(
        "animationiteration",
        () => {
          el.removeAttribute("data-busy-ending");
          if (!this._modules.SvalFeeds.current?.statusOf(id).busy) {
            el.removeAttribute("data-busy");
          }
        },
        { once: true }
      );
    },

    _paintFeedState(el, row) {
      const feeds = this._modules.SvalFeeds.current;
      if (row.feedItem) {
        const item = feeds?.itemOf(row.feedItem, row.id);
        el.querySelector(":scope > .sval-row-detail").textContent =
          item?.detail ?? "";
        el.toggleAttribute("data-unread", !!item?.unread);
        el.toggleAttribute("data-read-leaving", !!this._readPosts?.has(row.id));
        el.toggleAttribute("data-off-item", isOffItem(row, item));
        return;
      }
      const { status, updatedAt, busy, signInItem } =
        feeds?.statusOf(row.id) ?? {};
      const problem = status && status !== "ok" ? status : null;
      this._paintFeedBusy(el, row.id, !!busy);
      if (problem) {
        el.setAttribute("data-feed-status", problem);
      } else {
        el.removeAttribute("data-feed-status");
      }
      const unread = Object.entries(this._nodes).filter(
        ([id, node]) =>
          node.placement?.parent === row.id && feeds?.itemOf(row.id, id)?.unread
      ).length;
      el.setAttribute("data-unread-count", String(unread));
      const count = el.querySelector(":scope > .sval-row-count");
      if (count) {
        count.textContent = String(unread);
        count.hidden = !unread;
      }
      const mark = el.querySelector(":scope > .sval-row-feed-mark");
      mark.hidden = !problem;
      if (problem) {
        mark.title = this._text(FEED_STATUS_TEXT[problem].label);
      }
      const line = el.querySelector(":scope > .sval-row-feed-line");
      const empty = !problem && status === "ok" && !row.hasChildren;
      // The feed fills, but its service turned away an item's page.
      const signIn = !problem && !empty && !!signInItem;
      line.hidden = !problem && !empty && !signIn;
      const label = line.querySelector(".sval-row-feed-label");
      const text = line.querySelector(".sval-row-feed-text");
      const fix = line.querySelector(".sval-row-feed-fix");
      if (signIn) {
        label.textContent = "";
        text.textContent = this._text("panel-feed-site-sign-in");
        fix.hidden = false;
        fix.textContent = this._text("panel-feed-sign-in");
        fix.setAttribute("data-command", "feedSiteSignIn");
        return;
      }
      if (empty) {
        label.textContent = "";
        text.textContent = this._text(
          row.feed === "rss" ? "panel-feed-empty-rss" : "panel-feed-empty"
        );
        fix.hidden = true;
        return;
      }
      if (!problem) {
        return;
      }
      label.textContent = this._text(FEED_STATUS_TEXT[problem].label);
      text.textContent = updatedAt ? updatedText(updatedAt) : "";
      fix.hidden = false;
      fix.textContent = this._text(FEED_STATUS_TEXT[problem].fix);
      fix.setAttribute("data-command", FEED_STATUS_TEXT[problem].command);
    },

    /**
     * What a row's media button offers: for its tab
     * (`SvalFirefox.mediaActionOf`), or for a collapsed group, whose tabs are
     * out of sight, for every tab in it (`SvalFirefox.soundActionOf`).
     *
     * @param {object} row A row from `SvalPanelModel.rows`.
     * @returns {?string}
     */
    _rowMedia(row) {
      const { TAB, GROUP } = this._modules.SvalTree;
      if (row.kind !== TAB && !(row.kind === GROUP && !row.expanded)) {
        return null;
      }
      const { SvalFirefox } = this._modules;
      const tabs = this._tabsUnder(row);
      return row.kind === TAB
        ? SvalFirefox.mediaActionOf(tabs)
        : SvalFirefox.soundActionOf(tabs);
    },

    /**
     * The label of the media button and its menu entries for `action`.
     *
     * @param {?string} action As `SvalFirefox.mediaActionOf` answers.
     * @returns {string}
     */
    _mediaLabel(action) {
      return this._text(
        {
          pause: "panel-media-pause",
          mute: "panel-media-mute",
          play: "panel-media-play",
          unmute: "panel-media-unmute",
        }[action] ?? "panel-media-pause"
      );
    },

    /**
     * The media button's tooltip for `tabs`: what a press does, named for
     * what it acts on (`SvalFirefox.mediaTargetsOf`), on one line for one
     * tab and one line each, three at most, for several.
     *
     * @param {object[]} tabs Firefox tabs.
     * @returns {string}
     */
    _mediaTooltip(tabs) {
      const { SvalFirefox } = this._modules;
      const { action, targets } = SvalFirefox.mediaTargetsOf(tabs);
      const names = targets.map(({ tab }) => SvalFirefox.mediaNameOf(tab));
      const named = {
        pause: "panel-media-pause-named",
        play: "panel-media-play-named",
        mute: "panel-media-mute-named",
        unmute: "panel-media-unmute-named",
      }[action];
      if (names.length === 1 && named) {
        return this._text(named, { name: names[0] });
      }
      const shown = names.slice(0, 3);
      if (names.length > shown.length) {
        shown.push(
          this._text("panel-media-more", {
            count: names.length - shown.length,
          })
        );
      }
      return [this._mediaLabel(action), ...shown].join("\n");
    },

    /**
     * Shows or hides a row's media button ({@link _rowMedia}).
     *
     * @param {Element} el A `.sval-row`.
     * @param {object} row A row from `SvalPanelModel.rows`.
     */
    _paintRowSound(el, row) {
      const button = el.querySelector(":scope > .sval-row-audio");
      if (!button) {
        return;
      }
      const action = this._rowMedia(row);
      if (action) {
        el.setAttribute("data-media", action);
        button.title = this._mediaTooltip(this._tabsUnder(row));
      } else {
        el.removeAttribute("data-media");
        button.removeAttribute("title");
      }
    },

    /**
     * The tab the footer's media controls act on
     * (`SvalFirefox.nowPlayingOf`), from every tab of this window, pins' and
     * hidden workspaces' included.
     *
     * @returns {?object}
     */
    _nowPlaying() {
      return this._modules.SvalFirefox.nowPlayingOf(
        Array.from(this._modules.SvalTabBrowser.of(window).tabs)
      );
    },

    /**
     * Draws the footer's now-playing card for {@link _nowPlaying}. It hides
     * while no tab has media, while that tab is the one this window shows,
     * and while its media plays in Picture-in-Picture or fullscreen, which
     * carry controls of their own.
     */
    _paintMediaBar() {
      const bar = this._els?.mediaBar;
      if (!bar) {
        return;
      }
      const { SvalFirefox, SvalTabBrowser } = this._modules;
      const tab = this._nowPlaying();
      const shown =
        !!tab &&
        tab !== SvalTabBrowser.of(window).selectedTab &&
        !SvalFirefox.inPictureInPictureOrFullscreen(tab);
      bar.hidden = !shown;
      this._mediaTab = shown ? tab : null;
      if (!shown) {
        this._stopMediaClock();
        this._mediaVideoAsked = null;
        return;
      }
      const [tabButton, , controls] = bar.children;
      const [icon, text] = tabButton.children;
      const [favicon] = icon.children;
      const [title, place] = text.children;
      const name = SvalFirefox.mediaNameOf(tab);
      title.textContent = name;
      place.textContent = this._mediaPlace(tab);
      // The frame's size (`sval-panel.css`, `.sval-media-icon`).
      let art = SvalFirefox.artworkOf(
        tab,
        Math.ceil(40 * window.devicePixelRatio)
      );
      if (art?.artwork && art.src === this._mediaArtRefusedSrc) {
        art = tab.image ? { src: tab.image, artwork: false } : null;
      }
      if (art) {
        favicon.setAttribute("src", art.src);
      } else {
        favicon.removeAttribute("src");
      }
      // A tab's icon is drawn at icon size, where a page's artwork fills
      // the frame.
      icon.toggleAttribute("data-art", !!art?.artwork);
      tabButton.title = this._text("panel-media-go-to-tab");
      tabButton.setAttribute(
        "aria-label",
        this._text("panel-media-go-to-tab-named", {
          name,
          place: place.textContent,
        })
      );

      const [pictureInPicture, previous, toggle, next] = controls.children;
      const action = SvalFirefox.mediaActionOf([tab]);
      bar.setAttribute("data-media", action);
      toggle.title = this._mediaTooltip([tab]);
      toggle.setAttribute(
        "aria-label",
        this._text(
          action === "pause"
            ? "panel-media-toggle-pause"
            : "panel-media-toggle-play"
        )
      );
      for (const [button, label, key] of [
        [previous, this._text("panel-media-previous"), "previoustrack"],
        [next, this._text("panel-media-next"), "nexttrack"],
      ]) {
        button.title = label;
        button.setAttribute("aria-label", label);
        button.disabled = !SvalFirefox.supports(tab, key);
      }
      this._paintMediaVideo(tab, pictureInPicture, `${name}\n${action}`);
      this._paintMediaPosition();
    },

    /**
     * Enables the card's Picture-in-Picture button while `tab` has a video
     * to open, as the page answers (`SvalMediaVideo.videoFrameOf`). The page
     * is asked again when the card's tab, its media's name or whether it
     * plays changes, which is when a video can come or go.
     *
     * @param {object} tab The card's tab.
     * @param {Element} button The Picture-in-Picture button.
     * @param {string} key What the answer holds for.
     */
    _paintMediaVideo(tab, button, key) {
      const last = this._mediaVideoAsked;
      if (last?.tab === tab && last.key === key) {
        return;
      }
      if (last?.tab !== tab) {
        button.disabled = true;
      }
      const asked = { tab, key };
      this._mediaVideoAsked = asked;
      this._modules.SvalMediaVideo.videoFrameOf(tab).then(frame => {
        if (this._mediaVideoAsked === asked) {
          button.disabled = !frame;
        }
      });
    },

    /**
     * Shows the card's tab icon in place of artwork that failed to load.
     */
    _mediaArtRefused() {
      const icon = this._els?.mediaBar?.querySelector(".sval-media-icon");
      const tab = this._mediaTab;
      if (!icon?.hasAttribute("data-art") || !tab) {
        return;
      }
      const [favicon] = icon.children;
      this._mediaArtRefusedSrc = favicon.getAttribute("src");
      icon.removeAttribute("data-art");
      if (tab.image) {
        favicon.setAttribute("src", tab.image);
      } else {
        favicon.removeAttribute("src");
      }
    },

    /**
     * Where the card's media plays: its Workspace, named as the switcher
     * names it, when that is not the one this window shows, or else its
     * site.
     *
     * @param {object} tab
     * @returns {string}
     */
    _mediaPlace(tab) {
      const { SvalPanelModel, SvalTabs, SvalWorkspaceEntries, siteOf } =
        this._modules;
      const workspace = SvalTabs.workspaceOfTab(window, tab);
      if (workspace && workspace !== this._workspace?.id) {
        const item = SvalPanelModel.switcherItemOf(
          this._nodes ?? {},
          workspace,
          this._workspace?.id ?? null
        );
        if (item) {
          return this._text("panel-media-in-workspace", {
            workspace: SvalWorkspaceEntries.switcherItemLabel(item),
          });
        }
      }
      const uri = tab.linkedBrowser?.currentURI;
      if (!uri) {
        return "";
      }
      try {
        return siteOf(uri.spec) ?? uri.host;
      } catch {
        return "";
      }
    },

    /**
     * Draws the card's position and length, and while the media plays,
     * draws them again each second. The scrubber hides for media of no
     * known length, such as a live stream, and is disabled for a page that
     * cannot jump to a time (`supportedKeys`).
     */
    _paintMediaPosition() {
      this._stopMediaClock();
      const tab = this._mediaTab;
      if (!tab) {
        return;
      }
      const { SvalFirefox } = this._modules;
      const [, position] = this._els.mediaBar.children;
      const [time, scrubber, length] = position.children;
      const state = SvalFirefox.positionOf(tab);
      const known =
        !!state && Number.isFinite(state.duration) && state.duration > 0;
      position.hidden = !known;
      if (!known) {
        return;
      }
      const at = Math.min(Math.max(state.position, 0), state.duration);
      scrubber.max = String(state.duration);
      scrubber.disabled = !SvalFirefox.supports(tab, "seekto");
      if (!this._mediaScrubbing) {
        scrubber.value = String(at);
        time.textContent = mediaClock(at);
      }
      length.textContent = mediaClock(state.duration);
      scrubber.setAttribute(
        "aria-valuetext",
        this._text("panel-media-position-value", {
          position: mediaClock(Number(scrubber.value)),
          length: mediaClock(state.duration),
        })
      );
      if (SvalFirefox.mediaActionOf([tab]) === "pause") {
        this._mediaClock = window.setTimeout(() => {
          this._mediaClock = null;
          this._paintMediaPosition();
        }, 1000);
      }
    },

    /** Stops {@link _paintMediaPosition}'s each-second redraw. */
    _stopMediaClock() {
      if (this._mediaClock) {
        window.clearTimeout(this._mediaClock);
        this._mediaClock = null;
      }
    },

    /**
     * Follows the card's scrubber: the time under it while it is dragged,
     * and on release, the media moved there.
     *
     * @param {boolean} released Whether the drag has ended (`change`).
     */
    _scrubMedia(released) {
      const tab = this._mediaTab;
      if (!tab) {
        return;
      }
      const [, position] = this._els.mediaBar.children;
      const [time, scrubber] = position.children;
      const seconds = Number(scrubber.value);
      time.textContent = mediaClock(seconds);
      this._mediaScrubbing = !released;
      if (released) {
        this._logMediaPress("mediaSeek", tab, "seekto");
        this._modules.SvalFirefox.seekTo(tab, seconds);
      }
    },

    /**
     * Logs a press of one of the card's controls: which, for which tab,
     * and whether its page offers the key the control sends.
     *
     * @param {string} command
     * @param {object} tab
     * @param {?string} key The `MediaControlKey` the control sends.
     */
    _logMediaPress(command, tab, key) {
      const { SvalFirefox, SvalLog } = this._modules;
      const id = this._observer?.nodeIdFor(tab) ?? "none";
      const offered = key ? SvalFirefox.supports(tab, key) : "n/a";
      SvalLog.debug(
        `media ${command} for tab ${id}, page offers it: ${offered}`
      );
    },

    /**
     * Runs one of the card's controls on {@link _nowPlaying}.
     *
     * @param {string} command One of the card's commands.
     */
    _runMediaBar(command) {
      const tab = this._nowPlaying();
      if (!tab) {
        return undefined;
      }
      const { SvalFirefox } = this._modules;
      switch (command) {
        case "mediaGoToTab": {
          this._logMediaPress(command, tab, null);
          const id = this._observer?.nodeIdFor(tab);
          if (id) {
            return this.goToTab(id);
          }
          this._modules.SvalTabBrowser.of(window).selectedTab = tab;
          return undefined;
        }
        case "mediaToggle":
          this._logMediaPress(command, tab, "playpause");
          SvalFirefox.actOnMedia([tab]);
          return undefined;
        case "mediaStop":
          this._logMediaPress(command, tab, "stop");
          SvalFirefox.stopMedia(tab);
          this._paintMediaBar();
          return undefined;
        case "mediaPictureInPicture":
          this._logMediaPress(command, tab, null);
          this._modules.SvalMediaVideo.open(tab);
          return undefined;
        case "mediaPrevious":
          this._logMediaPress(command, tab, "previoustrack");
          SvalFirefox.track(tab, "previous");
          return undefined;
        default:
          this._logMediaPress(command, tab, "nexttrack");
          SvalFirefox.track(tab, "next");
          return undefined;
      }
    },

    /**
     * Paints every drawn row's media button, and the switcher's, after a
     * tab started or stopped playing sound or was muted or unmuted.
     */
    _paintSound() {
      this._withTabLookups(() => {
        for (const row of this._rows ?? []) {
          const el = this._rowElementFor(row.id);
          if (el) {
            this._paintRowSound(el, row);
          }
        }
        this.switcher.paintSound();
        this._pins?.paintSound();
        this._paintMediaBar();
      });
    },

    /**
     * Says in a row's `aria-description` what the row shows only to the eye.
     * A tab: that it is not loaded here (the muted row), and whose it is in an
     * agent's workspace (the robot). A group: that it is one, which its folder
     * or colour block shows, its colour, how many tabs it holds while collapsed
     * (the count), and that the tab drawn under it while collapsed is only the
     * selection.
     *
     * @param {Element} el A `.sval-row`.
     * @param {object} row A row from `SvalPanelModel.rows`.
     */
    _describeRow(el, row) {
      const { TAB, GROUP } = this._modules.SvalTree;
      const parts = [];
      if (row.kind === TAB) {
        if (el.hasAttribute("data-unopenable")) {
          parts.push(this._text(UNOPENABLE_TEXT));
        } else if (el.getAttribute("data-loaded") === "false") {
          parts.push(this._text("panel-row-described-not-loaded"));
        }
        if (row.isolated) {
          parts.push(this._text("panel-row-described-isolated"));
        }
        if (el.hasAttribute("data-unread")) {
          parts.push(this._text("panel-row-described-unread"));
        }
        if (this._agentLabel) {
          parts.push(
            this._modules.SvalAgentControl.isWorkspaceHeld(this._drawnId)
              ? this._text("panel-row-described-you-control")
              : this._text("panel-row-described-agent-controls", {
                  agent: this._agentLabel,
                })
          );
        }
      } else if (row.kind === GROUP) {
        parts.push(
          this._text(
            row.feed ? "panel-row-described-feed" : "panel-row-described-group"
          )
        );
        const problem = el.getAttribute("data-feed-status");
        if (problem) {
          parts.push(this._text(FEED_STATUS_TEXT[problem].described));
        }
        if (row.color) {
          parts.push(this._modules.SvalColor.colorNameInSentence(row.color));
        }
        if (row.feed) {
          const unread = Number(el.getAttribute("data-unread-count") || 0);
          if (unread) {
            parts.push(
              this._text("panel-row-described-unread-count", { count: unread })
            );
          }
        } else if (row.hasChildren && !row.expanded) {
          parts.push(
            this._text("panel-row-described-tabs", { count: row.count })
          );
        }
        if (row.showsSelection) {
          parts.push(this._text("panel-row-described-shows-selection"));
        }
      }
      if (parts.length) {
        el.setAttribute(
          "aria-description",
          parts.reduce((described, part) =>
            this._text("panel-row-described-join", { described, part })
          )
        );
      } else {
        el.removeAttribute("aria-description");
      }
    },

    /**
     * Works out which tabs' rows fade in and which fade out in the render about
     * to happen, by comparing the document with the one the last render drew.
     *
     * Only within one workspace: a switch or the first render draws every row
     * at once, and fading each in would read as every tab having just opened.
     * Never under `prefers-reduced-motion`, where a closed row goes at once.
     * A row kept for its fade is out of the tree's semantics (no node id, no
     * focus, inert and hidden from assistive technology), so it is never
     * mistaken for a tab that is still open, and a close takes effect the
     * moment it happens whatever the eye is shown.
     *
     * @param {object[]} drawn The rows the last render drew.
     * @returns {number} the time this render is drawn at, on `performance.now`.
     */
    _noteRowMotion(drawn) {
      const now = performance.now();
      const { TAB } = this._modules.SvalTree;
      const tabs = new Set(
        Object.keys(this._nodes).filter(id => this._nodes[id].kind === TAB)
      );
      const before = this._drawnFrom;
      this._drawnFrom = { workspace: this._workspace.id, tabs };

      for (const opening of [this._openingRows, this._openingBoxes]) {
        for (const [id, since] of opening) {
          if (now - since >= ROW_FADE_MS) {
            opening.delete(id);
          }
        }
      }
      if (
        before?.workspace !== this._workspace.id ||
        window.matchMedia("(prefers-reduced-motion: reduce)").matches
      ) {
        return now;
      }

      for (const row of this._rows) {
        if (row.kind === TAB && !before.tabs.has(row.id)) {
          this._openingRows.set(row.id, now);
        }
      }

      const stillDrawn = new Set(this._rows.map(row => row.id));
      for (const row of drawn) {
        if (stillDrawn.has(row.id)) {
          continue;
        }
        const element = this._rowElementFor(row.id);
        if (row.kind !== TAB || tabs.has(row.id) || !element) {
          continue;
        }
        this._keepLeaving(element, now);
      }
      this._noteGroupMotion(drawn, now);
      return now;
    },

    /**
     * Works out which rows unfold and fold in the render about to happen
     * because a group in it was opened or closed ({@link _noteRowMotion}
     * calls it once that is allowed). The rows a group shows unfold, and the
     * rows it hid fold away where they stood. A group's box moves as one with
     * the rows it holds, so a group shown or hidden inside the one toggled
     * goes as a block. Only what is in view moves: a row past the panel's
     * edges is drawn or gone at once, where no one sees it, which keeps a
     * group of hundreds of tabs as quick as a small one.
     *
     * @param {object[]} drawn The rows the last render drew.
     * @param {number} now The time this render is drawn at.
     */
    _noteGroupMotion(drawn, now) {
      const { GROUP } = this._modules.SvalTree;
      const was = new Map(drawn.map(row => [row.id, row]));
      const toggled = new Set();
      for (const row of this._rows) {
        const before = was.get(row.id);
        if (
          row.hasChildren &&
          before?.hasChildren &&
          before.expanded !== row.expanded
        ) {
          toggled.add(row.id);
        }
      }
      if (!toggled.size) {
        return;
      }
      const view = this._els.tree.getBoundingClientRect();
      const inView = element => {
        const box = element.getBoundingClientRect();
        return box.bottom > view.top && box.top < view.bottom;
      };

      // A row folding from a group opened again goes at once: the group draws
      // it afresh, unfolding.
      this._leavingRows = this._leavingRows.filter(leaving => {
        if (!toggled.has(leaving.parent)) {
          return true;
        }
        leaving.element.remove();
        return false;
      });

      // Each row's containers, and of those the group whose box holds it.
      const walk = (rows, visit) => {
        const above = [];
        for (const row of rows) {
          while (above.length && above.at(-1).row.depth >= row.depth) {
            above.pop();
          }
          const box = above.findLast(each => each.row.kind === GROUP) ?? null;
          const entry = visit(row, above, box) ?? {};
          if (row.hasChildren) {
            above.push({ row, ...entry });
          }
        }
      };

      walk(this._rows, (row, above, box) => {
        const fresh =
          !was.has(row.id) && above.some(each => toggled.has(each.row.id));
        if (fresh && !box?.fresh) {
          if (row.kind === GROUP) {
            this._openingBoxes.set(row.id, now);
          } else {
            this._openingRows.set(row.id, now);
          }
        }
        return { fresh };
      });

      const stillDrawn = new Set(this._rows.map(row => row.id));
      walk(drawn, (row, above, box) => {
        const hidden =
          !stillDrawn.has(row.id) &&
          !!this._nodes[row.id] &&
          above.some(each => toggled.has(each.row.id));
        // A row in a box that folds away goes with the box.
        if (!hidden || (box && !stillDrawn.has(box.row.id))) {
          return;
        }
        const element =
          row.kind === GROUP
            ? this._groupEls.get(row.id)
            : this._rowElementFor(row.id);
        if (!element || !inView(element)) {
          return;
        }
        if (row.kind === GROUP) {
          // A box has no height of its own to fold from.
          element.style.height = `${element.getBoundingClientRect().height}px`;
        }
        this._keepLeaving(element, now);
      });
    },

    /**
     * Keeps a row or a group's box that has left the tree where it stood,
     * in its group's box after the row or box drawn before it, while it
     * folds away. It leaves the tree's semantics at once: no node id, no
     * focus, inert and hidden from assistive technology.
     *
     * @param {Element} element
     * @param {number} now The time this render is drawn at.
     */
    _keepLeaving(element, now) {
      let previous = element.previousElementSibling;
      while (previous && !this._drawKeyOf(previous)) {
        previous = previous.previousElementSibling;
      }
      const after = previous ? this._drawKeyOf(previous) : null;
      const parent =
        element.parentElement?.getAttribute("data-group-id") ?? null;
      for (const each of [
        element,
        ...element.querySelectorAll("[data-node-id], [data-group-id]"),
      ]) {
        each.removeAttribute("data-node-id");
        each.removeAttribute("data-group-id");
        each.removeAttribute("role");
        each.removeAttribute("tabindex");
        each.removeAttribute("draggable");
      }
      element.setAttribute("aria-hidden", "true");
      element.inert = true;
      element.classList.remove("sval-row-opening");
      element.classList.add("sval-row-leaving");
      const leaving = { element, parent, after, since: now };
      this._leavingRows.push(leaving);
      setTimeout(
        () => {
          element.remove();
          this._leavingRows = this._leavingRows.filter(l => l !== leaving);
          // The row above it ends its block once it has gone.
          this._markGroupEnds();
        },
        element.hasAttribute("data-read-leaving")
          ? READ_POST_FOLD_MS
          : ROW_FADE_MS
      );
    },

    /**
     * Starts the rows and group boxes that unfold in this render. A row or
     * box past the panel's edges is drawn at once, where no one sees it. A
     * box, sized by its rows, has a height only once drawn: it unfolds from
     * none to that.
     *
     * @param {Element[]} elements
     */
    _startUnfolding(elements) {
      if (!elements.length) {
        return;
      }
      const view = this._els.tree.getBoundingClientRect();
      const boxes = elements.map(element => element.getBoundingClientRect());
      elements.forEach((element, i) => {
        const { top, bottom, height } = boxes[i];
        const id = element.getAttribute("data-group-id");
        if (bottom < view.top || top > view.bottom) {
          if (id) {
            this._openingBoxes.delete(id);
          } else {
            this._openingRows.delete(element.getAttribute("data-node-id"));
            element.classList.remove("sval-row-opening");
          }
          return;
        }
        if (id) {
          element.style.height = `${height}px`;
          element.classList.add("sval-row-opening");
        }
      });
    },

    /**
     * One row.
     *
     * The row itself is the `treeitem` and holds the tree's focus through a
     * roving `tabindex`, so `document.activeElement` is the row the user is on
     * and the focus ring is the platform's own rather than something drawn here.
     * The controls inside a row are `tabindex="-1"` and each has an entry in the
     * keyboard map: spec §10.5 forbids a mouse-only action, while three tab
     * stops per row would make the tree unusable by keyboard for the opposite
     * reason.
     *
     * @param {object} row A row from `SvalPanelModel.rows`.
     * @param {object} [drawn] Where the row is drawn ({@link _drawnIn}):
     *   this panel's list, unless another workspace's is being drawn.
     * @returns {Element}
     */
    _rowElement(row, drawn = this._drawnIn()) {
      if (row.panes) {
        return this._splitRowElement(row, drawn);
      }
      const el = this._html("div");
      el.className = "sval-row";
      el.id = `sval-row-${row.id}`;
      el.setAttribute("role", "treeitem");
      el.setAttribute("aria-level", String(row.depth + 1));
      // The keys that act on the row itself (`SvalPanelModel.keyCommand`); its
      // menu, on Shift+F10, names the rest.
      const { MENU_KEYS: keys, ariaShortcut } = this._modules;
      el.setAttribute(
        "aria-keyshortcuts",
        [keys.rename, keys.delete, { keycode: "VK_F10", modifiers: "shift" }]
          .map(ariaShortcut)
          .join(" ")
      );
      el.setAttribute("data-node-id", row.id);
      el.setAttribute("data-kind", row.kind);
      el.style.setProperty("--sval-row-depth", String(row.depth));
      if (row.hasChildren) {
        el.setAttribute("aria-expanded", row.expanded ? "true" : "false");
      }
      // A workspace is not a row (spec §10.7), but one in a broken chain can be
      // drawn as one; it has no siblings here to be dragged among.
      if (row.kind !== this._modules.SvalTree.WORKSPACE) {
        el.setAttribute("draggable", "true");
      }

      const twisty = this._html("button");
      twisty.className = "sval-twisty";
      twisty.setAttribute("tabindex", "-1");
      // The row's own `aria-expanded` already announces this state, and Left and
      // Right already change it, so announcing the button too would read the
      // same fact twice.
      twisty.setAttribute("aria-hidden", "true");
      twisty.setAttribute("data-command", "toggle");
      twisty.hidden = !row.hasChildren;
      el.append(twisty);

      // Before the name, and only when there is one: spec §10.7 shows the emoji
      // wherever the place is named, and an empty element in its slot would
      // indent every nameless row differently from its siblings.
      if (row.feed) {
        // A Satellite Feed has no emoji: its service's glyph stands in the
        // emoji's slot, so it sits among groups as one (feeds spec §4).
        el.setAttribute("data-feed", row.feed);
        // Pointed at or focused, the glyph turns into Refresh. The row
        // menu's Refresh is the keyboard's way to the same command.
        const glyph = this._html("button");
        glyph.className = "sval-row-feed";
        glyph.setAttribute("tabindex", "-1");
        glyph.setAttribute("aria-hidden", "true");
        glyph.setAttribute("data-command", "refresh");
        glyph.title = this._text("panel-row-refresh-tooltip");
        el.append(glyph);
      } else if (row.emoji) {
        el.append(this._emojiElement(row.emoji, "sval-row-emoji"));
      } else if (row.kind === this._modules.SvalTree.GROUP) {
        // A group with no emoji of its own still has to read as a container, so
        // it takes a folder in the slot an emoji would fill.
        const folder = this._html("span");
        folder.className = "sval-row-folder";
        folder.setAttribute("aria-hidden", "true");
        el.append(folder);
      }
      this._paintAccents(el, row, drawn.surface);

      // Every tab row has the slot, filled or not, so names start at the same
      // place whether or not a favicon has arrived or the tab is live here.
      if (row.kind === this._modules.SvalTree.TAB) {
        el.append(this._tabIconElement(row.id, row.url));
        // Every tab in an agent's workspace is the agent's, a tab the user
        // handed over included, so every one wears the robot (spec §6).
        if (this._agentLabel) {
          const robot = this._html("span");
          robot.className = "sval-row-agent sval-agent-glyph";
          robot.setAttribute("aria-hidden", "true");
          el.append(robot);
        }
      }

      const name = this._html("span");
      name.className = "sval-row-name";
      this._paintRowText(name, row);
      el.append(name);

      // A Satellite Feed's item: the service's second line under its name,
      // and a dot until it is opened on this device (feeds spec §4).
      if (row.feedItem) {
        el.setAttribute("data-feed-item", "");
        const detail = this._html("span");
        detail.className = "sval-row-detail";
        el.append(detail);
        const unread = this._html("span");
        unread.className = "sval-row-unread";
        unread.setAttribute("aria-hidden", "true");
        el.append(unread);
        // As a pin's refresh button (pins spec §5): Go to Original Page in the
        // row's menu is the keyboard's way.
        const back = this._html("button");
        back.className = "sval-row-item-back";
        back.setAttribute("tabindex", "-1");
        back.setAttribute("aria-hidden", "true");
        back.setAttribute("data-command", "backToItem");
        back.title = this._text("panel-row-back-to-item-tooltip");
        el.append(back);
      }

      // An isolated tab's mark, the isolated Workspace's box with no name
      // (isolated tabs spec §5). The description says what it means
      // (`_describeRow`).
      if (row.isolated) {
        const mark = this._html("span");
        mark.className = "sval-row-isolated";
        mark.setAttribute("aria-hidden", "true");
        mark.title = this._text(ISOLATED_TAB_TEXT);
        el.append(mark);
      }

      // Shown by the stylesheet while the row is pointed at or focused, and
      // the tab stop after the row while the row holds the tree's focus
      // (`_setTabStop`). It comes straight after the name, so showing it
      // shortens the name and leaves the row's other buttons where the
      // pointer found them. A Satellite Feed holds its own items alone (feeds
      // spec §1.3), so it has none.
      if (row.kind === this._modules.SvalTree.GROUP && !row.feed) {
        const add = this._html("button");
        add.className = "sval-row-new-tab";
        add.setAttribute("tabindex", "-1");
        add.setAttribute("data-command", "addTabInRow");
        add.title = this._text("panel-row-new-tab-tooltip");
        el.append(add);
      }

      // Shown while what the row stands for plays sound, or holds media it
      // paused or muted (spec §10.7). Its menu's entry is the keyboard's way
      // to the same command.
      if (
        row.kind === this._modules.SvalTree.TAB ||
        row.kind === this._modules.SvalTree.GROUP
      ) {
        const audio = this._html("button");
        audio.className = "sval-row-audio";
        audio.setAttribute("tabindex", "-1");
        audio.setAttribute("aria-hidden", "true");
        audio.setAttribute("data-command", "media");
        el.append(audio);
      }

      // Shown by the stylesheet only while the group is collapsed, when its
      // children are out of sight and this is the only sign of what it holds.
      if (row.hasChildren && row.kind !== this._modules.SvalTree.TAB) {
        const count = this._html("span");
        count.className = "sval-row-count";
        // A bare number in the row's name; the description says "12 tabs".
        count.setAttribute("aria-hidden", "true");
        count.textContent = String(row.count);
        el.append(count);
      }

      // What keeps a Satellite Feed from filling, and under the row, the
      // status line holding its one fix, or the line saying it is empty
      // (feeds spec §4). `_paintFeedState` fills both.
      if (row.feed) {
        const mark = this._html("button");
        mark.className = "sval-row-feed-mark";
        mark.setAttribute("tabindex", "-1");
        mark.setAttribute("aria-hidden", "true");
        mark.setAttribute("data-command", "expand");
        el.append(mark);
        const line = this._html("div");
        line.className = "sval-row-feed-line";
        const label = this._html("span");
        label.className = "sval-row-feed-label";
        const text = this._html("span");
        text.className = "sval-row-feed-text";
        const fix = this._html("button");
        fix.className = "sval-row-feed-fix";
        fix.setAttribute("tabindex", "-1");
        line.append(label, text, fix);
        el.append(line);
      }

      // Only a tab closes. A group toggles, and is deleted from its menu
      // (spec §5.4).
      if (row.kind === this._modules.SvalTree.TAB) {
        const close = this._html("button");
        close.className = "sval-row-close";
        close.setAttribute("tabindex", "-1");
        close.setAttribute("aria-hidden", "true");
        close.setAttribute("data-command", "close");
        // The row's own key, which the tree answers and never remaps.
        close.title = this._text("panel-row-close-tab-tooltip", {
          shortcut: this._modules.shortcutText(this._modules.MENU_KEYS.delete),
        });
        el.append(close);
      }

      return el;
    },

    /**
     * Makes `el` the tree's one tab stop, or takes the stop off it. A
     * group's New tab button is a stop of its own while its row is the
     * tree's, so Tab reaches it from the row and Shift+Tab goes back.
     *
     * @param {Element} el A row's element.
     * @param {boolean} on Whether the row holds the tree's focus.
     */
    _setTabStop(el, on) {
      const tabindex = on ? "0" : "-1";
      el.setAttribute("tabindex", tabindex);
      el.querySelector(":scope > .sval-row-new-tab")?.setAttribute(
        "tabindex",
        tabindex
      );
    },

    /**
     * A split's row (split-view spec §6.3): the split glyph in the twisty's
     * slot, the split's name when it has one, and a tray holding each pane as
     * a tile, in pane order. The row is a `treeitem` that is always expanded,
     * and its tray is the `group` of its panes' `treeitem`s, which take the
     * tree's roving focus as tab rows do, so a pane is focused, selected and
     * acted on as its tab. Which tiles show their titles is the stylesheet's,
     * from the tray's width.
     *
     * @param {object} row A split row from `SvalPanelModel.rows`.
     * @param {object} drawn Where the row is drawn ({@link _drawnIn}).
     * @returns {Element}
     */
    _splitRowElement(row, drawn) {
      const el = this._html("div");
      el.className = "sval-row";
      el.id = `sval-row-${row.id}`;
      el.setAttribute("role", "treeitem");
      el.setAttribute("aria-level", String(row.depth + 1));
      el.setAttribute("aria-expanded", "true");
      el.setAttribute("data-node-id", row.id);
      el.setAttribute("data-kind", row.kind);
      el.setAttribute("draggable", "true");
      el.setAttribute("tabindex", "-1");
      el.style.setProperty("--sval-row-depth", String(row.depth));
      el.toggleAttribute("data-sval-named", !!row.name);
      if (row.name) {
        el.setAttribute("title", row.name);
      }
      this._paintAccents(el, row, drawn.surface);

      const glyph = this._html("span");
      glyph.className = "sval-split-glyph";
      glyph.setAttribute("aria-hidden", "true");
      el.append(glyph);

      const body = this._html("div");
      body.className = "sval-split-body";
      if (row.name) {
        const caption = this._html("span");
        caption.className = "sval-split-name";
        // The row's own label carries the name.
        caption.setAttribute("aria-hidden", "true");
        caption.textContent = row.name;
        body.append(caption);
      }
      const tray = this._html("div");
      tray.className = "sval-split-tray";
      tray.setAttribute("role", "group");
      tray.setAttribute("data-panes", String(row.panes.length));
      for (const pane of row.panes) {
        tray.append(this._paneElement(pane));
      }
      body.append(tray);
      el.append(body);
      this._paintPanesText(row, el);
      return el;
    },

    /**
     * One pane's tile in a split's tray: its favicon, or the picker's empty
     * slot, then its title.
     *
     * @param {object} pane A pane's row, from a split row's `panes`.
     * @returns {Element}
     */
    _paneElement(pane) {
      const cell = this._html("div");
      cell.className = "sval-split-pane";
      cell.id = `sval-row-${pane.id}`;
      cell.setAttribute("role", "treeitem");
      cell.setAttribute("aria-level", String(pane.depth + 1));
      cell.setAttribute("aria-posinset", String(pane.posinset));
      cell.setAttribute("aria-setsize", String(pane.setsize));
      cell.setAttribute("data-node-id", pane.id);
      cell.setAttribute("data-kind", pane.kind);
      cell.setAttribute("draggable", "true");
      cell.setAttribute("tabindex", "-1");
      const picker = pane.url === PICKER_URL;
      cell.toggleAttribute("data-sval-picker", picker);
      if (picker) {
        const slot = this._html("span");
        slot.className = "sval-split-pick";
        slot.setAttribute("aria-hidden", "true");
        cell.append(slot);
      } else {
        cell.append(this._tabIconElement(pane.id, pane.url));
      }
      const title = this._html("span");
      title.className = "sval-split-title";
      cell.append(title);
      return cell;
    },

    /**
     * Writes each pane's title, its tooltip and favicon where they changed
     * since the last draw, and the row's accessible name, which is the split's
     * name or else its pages' titles.
     *
     * @param {object} row A split row.
     * @param {Element} el Its `.sval-row`.
     */
    _paintPanesText(row, el) {
      const titles = [];
      for (const pane of row.panes) {
        const kept = this._rowEls.get(pane.id);
        const cell = el.querySelector(
          `.sval-split-pane[data-node-id="${CSS.escape(pane.id)}"]`
        );
        const picker = pane.url === PICKER_URL;
        const text = picker
          ? this._text("panel-split-pane-choose")
          : pane.name || this._untitled(pane.kind, pane.url);
        titles.push(text);
        if (
          kept?.element === cell &&
          kept.name === pane.name &&
          kept.url === pane.url
        ) {
          continue;
        }
        cell.querySelector(".sval-split-title").textContent = text;
        // Its name whether or not the stylesheet shows the title.
        cell.setAttribute("aria-label", text);
        if (picker) {
          cell.setAttribute(
            "title",
            this._text("panel-split-pane-choose-tooltip")
          );
        } else if (pane.url) {
          cell.setAttribute("title", `${text}\n${pane.url}`);
        } else {
          cell.setAttribute("title", text);
        }
        const icon = cell.querySelector(".sval-row-icon");
        if (icon && (kept?.element !== cell || kept.url !== pane.url)) {
          this.fillTabIcon(icon, pane.id, pane.url);
        }
      }
      el.setAttribute(
        "aria-label",
        row.name ||
          this._text("panel-split-label", {
            titles: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
              type: "unit",
              style: "short",
            }).format(titles),
          })
      );
    },

    /**
     * Paints what changes on a split's row without the row changing: which
     * pane is selected, which is active (the one most recently viewed, whose
     * title stays shown however narrow the tray), which holds the roving
     * focus, and which are loaded.
     *
     * @param {Element} el A split's `.sval-row`.
     * @param {object} row A split row.
     */
    _paintSplitState(el, row) {
      const active = this._activePane(row);
      let viewed = false;
      for (const pane of row.panes) {
        const cell = el.querySelector(
          `.sval-split-pane[data-node-id="${CSS.escape(pane.id)}"]`
        );
        if (!cell) {
          continue;
        }
        const selected = this.selection.has(pane.id);
        viewed ||= selected;
        cell.setAttribute("aria-selected", selected ? "true" : "false");
        cell.setAttribute("tabindex", pane.id === this._focusedId ? "0" : "-1");
        cell.toggleAttribute("data-sval-active", pane === active);
        this._setTabLoaded(cell, pane.id, pane);
      }
      el.toggleAttribute("data-sval-viewed", viewed);
    },

    /**
     * The pane of a split row that stays expanded: the one whose tab was
     * viewed last (`tab.lastAccessed`), the selected tab before any.
     * A pane with no tab in this window was not viewed here.
     *
     * @param {object} row A split row.
     * @returns {object} one of its panes.
     */
    _activePane(row) {
      let active = row.panes[0];
      let last = -1;
      for (const pane of row.panes) {
        const tab = this._observer?.tabFor(pane.id);
        // The selected tab's is the moment it is read, which can tie with the
        // moment the tab before it was left.
        const at = tab?.selected ? Infinity : (tab?.lastAccessed ?? 0);
        if (at > last) {
          active = pane;
          last = at;
        }
      }
      return active;
    },

    /**
     * The id that takes the tree's focus for `id`: a split's row is entered
     * on its active pane, and anything else on itself.
     *
     * @param {string|null} id A row id.
     * @returns {string|null}
     */
    _focusIdFor(id) {
      const row = id ? this._rows.find(each => each.id === id) : null;
      return row?.panes ? this._activePane(row).id : id;
    },

    /**
     * The row element an event happened in: a split's pane, which is a row of
     * its own to every handler, or else the row. A card's box keeps a margin
     * of the colour around it, beside and between rows, which belongs to the
     * row level with the pointer, or the nearest.
     *
     * @param {EventTarget} target
     * @param {?number} [y] The pointer's client y, for an event on a box.
     * @returns {Element|null}
     */
    _rowElementAt(target, y = null) {
      const row = target?.closest?.(".sval-split-pane, .sval-row");
      if (row || y === null) {
        return row ?? null;
      }
      const box = target?.closest?.(".sval-group[data-sval-card]");
      return box ? this.rowElementNearest(box, y) : null;
    },

    /**
     * The row drawn in `box` level with client y `y`, or else the one
     * nearest it.
     *
     * @param {Element} box A group's box.
     * @param {number} y
     * @returns {Element|null}
     */
    rowElementNearest(box, y) {
      let best = null;
      let distance = Infinity;
      for (const el of box.querySelectorAll(".sval-row[data-node-id]")) {
        const rect = el.getBoundingClientRect();
        const away = Math.max(0, rect.top - y, y - rect.bottom);
        if (away < distance) {
          best = el;
          distance = away;
        }
      }
      return best;
    },

    /**
     * The node a move of `row` moves: a pane's split, including a pane drawn
     * as an ordinary row because the rest of its run is hidden, or else the
     * row's own node (split-view spec §6.3).
     *
     * @param {object} row A row or a pane's row.
     * @returns {string}
     */
    _movingId(row) {
      return row.split ?? row.inSplit ?? row.id;
    },

    /**
     * The node id a drawn row or group box stands for, or null for anything
     * else in the tree, such as a row fading out.
     *
     * @param {Element} el
     * @returns {?string}
     */
    _drawKeyOf(el) {
      return (
        el.getAttribute("data-group-id") ??
        (el.classList.contains("sval-row")
          ? el.getAttribute("data-node-id")
          : null)
      );
    },

    /**
     * A group's box: the element that holds the group's row and the rows
     * drawn under it, so a coloured group's block is one element the
     * stylesheet draws, around whatever its rows are doing.
     *
     * @param {string} id The group's node id.
     * @returns {Element}
     */
    _groupBox(id) {
      const box = this._html("div");
      box.className = "sval-group";
      box.setAttribute("data-group-id", id);
      return box;
    },

    /**
     * Paints a group's box from its colour. The outermost coloured group in
     * a chain is a block, whose rows paint it and whose box carries its
     * colour for the cards in it. Each coloured group
     * inside it is a card, whose box paints the colour the card sits on
     * (`--sval-under`) and whose rows paint the card.
     *
     * @param {Element} box The group's box ({@link _groupBox}).
     * @param {object} row The group's row from `SvalPanelModel.rows`.
     * @param {object} surface The window the blocks step from
     *   (`windowBlockSurface`).
     */
    _paintGroup(box, row, surface) {
      const { chain } = row;
      const level = chain.length - 1;
      const coloured = !!row.color;
      const block = coloured && level === 0;
      const card = coloured && level > 0;
      box.toggleAttribute("data-sval-block", block);
      box.toggleAttribute("data-sval-card", card);
      box.style.setProperty("--sval-group-depth", String(row.depth));
      // A card on a block of its own lightness steps off that block, on its
      // side, and is as solid as the block; the card it sits in, if any,
      // steps one level less.
      const on = card ? this.cardSurface(chain, level) : null;
      const under =
        card && level > 1 ? this.cardSurface(chain, level - 1) : null;
      const set = {};
      if (card) {
        // A card's start is measured from the card it sits in, if any.
        Object.assign(set, {
          "--sval-card-depth": String(row.depth),
          "--sval-card-from": String(level > 1 ? chain[level - 1].depth : 0),
          "--sval-card-in-card": level > 1 ? "1" : "0",
          "--sval-s-level": String(level),
        });
      }
      if (on) {
        Object.assign(set, {
          "--sval-row-on-l": String(on.l),
          "--sval-surface-dark": on.surfaceDark ? "1" : "0",
          "--sval-block-dir": String(on.dir),
          "--sval-tint-alpha": "1",
        });
      }
      if (under) {
        set["--sval-frame-on-l"] = String(under.l);
      }
      for (const name of CARD_PROPERTIES) {
        if (name in set) {
          box.style.setProperty(name, set[name]);
        } else {
          box.style.removeProperty(name);
        }
      }
      this._paintBoxAccent(
        box,
        "--sval-base",
        block ? row.color : null,
        surface
      );
      this._paintBoxAccent(
        box,
        "--sval-under",
        card ? chain[level - 1].color : null,
        under ?? surface
      );
      this._markGradient(box, card ? chain[level - 1] : null);
      this.paintEdge(box, coloured ? row.color : null);
    },

    /**
     * {@link applyAccent} for a group's box, or every member of `prefix`
     * taken off it, so the rows and boxes inside inherit theirs.
     *
     * @param {Element} box
     * @param {string} prefix
     * @param {string|object|null} color
     * @param {object} on
     */
    _paintBoxAccent(box, prefix, color, on) {
      if (color) {
        this.applyAccent(box, color, prefix, on);
        return;
      }
      for (const member of this._accentMembers) {
        box.style.removeProperty(member ? `${prefix}-${member}` : prefix);
      }
    },

    /**
     * Draws `rows` into `list` afresh, each group's rows in its box, for a
     * list that is shown once and never redrawn, such as a swipe's preview
     * of another workspace.
     *
     * @param {Element} list The tree the rows go in.
     * @param {object[]} rows Rows from `SvalPanelModel.rows`.
     * @param {object} drawn Where the rows are drawn ({@link _drawnIn}).
     */
    _drawNested(list, rows, drawn) {
      const boxes = [];
      const open = [];
      for (const row of rows) {
        const el = this._rowElement(row, drawn);
        this._paintRowState(el, row);
        while (open.length && open.at(-1).depth >= row.depth) {
          open.pop();
        }
        const parent = open.at(-1)?.box ?? list;
        if (row.kind !== this._modules.SvalTree.GROUP) {
          parent.append(el);
          continue;
        }
        const box = this._groupBox(row.id);
        this._paintGroup(box, row, drawn.surface);
        box.append(el);
        parent.append(box);
        boxes.push(box);
        open.push({ depth: row.depth, box });
      }
      this._markGroupEnds(list, boxes);
    },

    /**
     * Marks the last row drawn in each coloured box, a row fading out
     * included, so the stylesheet ends the block's rail and trims a card's
     * last row inside the card. Marks each card drawn right under another
     * one too, so the two share one gap.
     *
     * @param {Element} [root] The tree the boxes are drawn in.
     * @param {Iterable<Element>} [boxes] Its group boxes.
     */
    _markGroupEnds(root = this._els.tree, boxes = this._groupEls.values()) {
      const ends = new Set();
      const cardEnds = new Set();
      for (const box of boxes) {
        const card = box.hasAttribute("data-sval-card");
        if (!card && !box.hasAttribute("data-sval-block")) {
          continue;
        }
        const last = [...box.querySelectorAll(".sval-row")].at(-1);
        (card ? cardEnds : ends).add(last);
      }
      let above = null;
      for (const row of root.querySelectorAll(".sval-row")) {
        const box = row.parentElement;
        if (box.firstElementChild === row) {
          box.toggleAttribute(
            "data-sval-under-card",
            box.hasAttribute("data-sval-card") && cardEnds.has(above)
          );
        }
        above = row;
        row.toggleAttribute("data-sval-group-end", ends.has(row));
        row.toggleAttribute("data-sval-nested-end", cardEnds.has(row));
      }
    },

    /**
     * Paints a row's own colours: the fill it wears hovered or selected,
     * the rail it hangs from and its text, solved on the block or card it
     * is drawn in.
     *
     * @param {Element} el The row.
     * @param {object} row A row from `SvalPanelModel.rows`.
     * @param {object} [surface] The window the blocks step from
     *   (`windowBlockSurface`).
     */
    _paintAccents(el, row, surface = this.windowBlockSurface()) {
      this.applyAccent(
        el,
        row.tint,
        "--sval-accent",
        this.cardSurface(row.chain) ?? surface
      );
      // `data-sval-fill` is what the stylesheet fills on: the row that carries the
      // colour is the group's header, and the rows under it wear a derivative.
      if (row.tint) {
        el.setAttribute("data-sval-fill", row.color ? "own" : "inherited");
      } else {
        el.removeAttribute("data-sval-fill");
      }
      this._markGradient(el, row.chain.at(-1));
    },

    /**
     * Names on `el` the coloured group whose two-colour fill it draws, for
     * {@link _placeGradients}.
     *
     * @param {Element} el A row, or a group's box.
     * @param {{id: string, color: string|object}} [block] The coloured group
     *   whose fill `el` draws.
     */
    _markGradient(el, block) {
      const { hasOwnLightness } = this._modules.SvalColor;
      if (block && hasOwnLightness(block.color) && block.color.to) {
        el.setAttribute("data-sval-gradient", block.id);
      } else {
        el.removeAttribute("data-sval-gradient");
      }
    },

    /**
     * Watches the boxes of the groups whose two-colour fill is drawn, and
     * lays each one's gradient across every row and box that paints a
     * stretch of it ({@link _placeGradients}). A box grows or shrinks
     * without a new draw, as it does while a row opens or leaves, so a
     * `ResizeObserver` places them again.
     */
    _fitGradients() {
      const tree = this._els.tree;
      this._gradientEls = [...tree.querySelectorAll("[data-sval-gradient]")];
      this._gradientWatch ??= new ResizeObserver(() => this._placeGradients());
      this._gradientWatch.disconnect();
      const ids = new Set(
        this._gradientEls.map(el => el.getAttribute("data-sval-gradient"))
      );
      for (const id of ids) {
        const box = this._groupEls.get(id);
        if (box) {
          this._gradientWatch.observe(box);
        }
      }
      if (this._gradientEls.length) {
        this._placeGradients();
      }
    },

    /**
     * Sizes each two-colour fill to the whole of its group's block or card
     * and moves it up by the element's place in it, so the rows and boxes
     * that paint it draw one gradient between them, its corners the
     * block's own. A card is the inside of its box, whose padding paints
     * the colour around it.
     */
    _placeGradients() {
      const areas = new Map();
      const areaOf = id => {
        if (!areas.has(id)) {
          const box = this._groupEls.get(id);
          let area = null;
          if (box?.isConnected) {
            const rect = box.getBoundingClientRect();
            area = { top: rect.top, height: rect.height };
            if (box.hasAttribute("data-sval-card")) {
              const style = getComputedStyle(box);
              const start = parseFloat(style.paddingBlockStart);
              area.top += start;
              area.height -= start + parseFloat(style.paddingBlockEnd);
            }
          }
          areas.set(id, area);
        }
        return areas.get(id);
      };
      for (const el of this._gradientEls ?? []) {
        const area = el.isConnected
          ? areaOf(el.getAttribute("data-sval-gradient"))
          : null;
        if (!area) {
          continue;
        }
        const at = el.getBoundingClientRect().top - area.top;
        el.style.setProperty("--sval-gradient-y", `${at}px`);
        el.style.setProperty("--sval-gradient-h", `${area.height}px`);
      }
    },

    /**
     * The favicon slot of a tab row.
     *
     * @param {string} id The tab's node id.
     * @param {string|null} url The node's address.
     * @returns {Element}
     */
    _tabIconElement(id, url) {
      const img = this._html("img");
      img.className = "sval-row-icon";
      img.setAttribute("alt", "");
      img.setAttribute("aria-hidden", "true");
      this.fillTabIcon(img, id, url);
      return img;
    },

    /**
     * Fills an icon slot: from the live tab when this window has one with a
     * favicon, otherwise from the icon this device keeps for the address
     * (`SvalFavoriteIcons`), otherwise from the favicon Firefox has cached for
     * it.
     *
     * **The kept icons are what a restored tab has.** Sval restores tabs lazily
     * (`SvalRestore`), so a tab nobody has opened this session carries no favicon
     * of its own, and neither does a tab that lives only on another device.
     * Places keeps an icon only while the page's history lasts. Both lookups
     * are local: the favicon service reads the profile's own database and makes
     * no request.
     *
     * @param {Element} img A `.sval-row-icon`.
     * @param {string} id The tab's node id.
     * @param {string|null} url The node's address.
     */
    async fillTabIcon(img, id, url) {
      const live = this._observer?.iconFor(id) ?? null;
      if (live) {
        img.setAttribute("src", live);
        return;
      }
      img.removeAttribute("src");
      if (!url || !/^https?:/i.test(url)) {
        return;
      }
      const kept = this._modules.SvalFavoriteIcons.iconFor(url);
      if (kept) {
        img.setAttribute("src", kept);
        return;
      }
      try {
        const { PlacesUtils } = this._modules;
        const favicon = await PlacesUtils.favicons.getFaviconForPage(
          Services.io.newURI(url)
        );
        // The slot may have been filled by a live icon, or the row rebuilt,
        // while the lookup was out.
        if (favicon && img.isConnected && !img.hasAttribute("src")) {
          img.setAttribute("src", favicon.dataURI.spec);
          return;
        }
      } catch (err) {
        // No cached favicon, or an address the service refuses: the slot stays
        // empty.
      }
      await this._fillFeedItemIcon(img, id);
    },

    /**
     * Fills a Satellite Feed item's empty icon slot with the icon of the
     * feed's website (feeds spec §4): the one the feed keeps, else the one
     * Firefox has cached. A post nobody has opened has none of its own.
     *
     * @param {Element} img
     * @param {string} id The item's node id.
     */
    async _fillFeedItemIcon(img, id) {
      const feed = this._nodes?.[id]?.placement?.parent;
      const feeds = this._modules.SvalFeeds.current;
      if (!feeds || !this._nodes?.[feed]?.source) {
        return;
      }
      let icon = feeds.iconOf(feed);
      if (!icon) {
        try {
          const favicon =
            await this._modules.PlacesUtils.favicons.getFaviconForPage(
              Services.io.newURI(feeds.siteOf(feed))
            );
          icon = favicon?.dataURI.spec;
        } catch (err) {
          // An address the service refuses has no icon to give.
        }
      }
      if (icon && img.isConnected && !img.hasAttribute("src")) {
        img.setAttribute("src", icon);
      }
    },

    /**
     * Fills the icon slot of every drawn tab row whose address has just had its
     * favicon stored (`favicon-changed`).
     *
     * @param {PlacesFavicon[]} events
     */
    _onFaviconsChanged(events) {
      const urls = new Set(events.map(event => event.url));
      this._withTabLookups(() => {
        for (const [id, { element }] of this._rowEls) {
          const node = this._nodes?.[id];
          const url = node?.content?.url;
          const img = element.querySelector(".sval-row-icon");
          if (!url || !img) {
            continue;
          }
          if (urls.has(url)) {
            this.fillTabIcon(img, id, url);
          }
        }
      });
    },

    /**
     * Fills the icon slot of every drawn tab row that has none, once the icons
     * this device keeps have been read or changed.
     */
    _fillEmptyTabIcons() {
      const empty = this._els?.tree?.querySelectorAll(
        ".sval-row-icon:not([src])"
      );
      this._withTabLookups(() => {
        for (const img of empty ?? []) {
          const id = img
            .closest("[data-node-id]")
            ?.getAttribute("data-node-id");
          if (id) {
            this.fillTabIcon(img, id, this._nodes?.[id]?.content?.url ?? null);
          }
        }
      });
    },

    /**
     * Marks a tab row as loaded or not, and as loading a page or not. A tab
     * Sval restored without loading, or one that lives on another device, is
     * drawn muted until it loads here.
     *
     * @param {Element} el A tab's `.sval-row`.
     * @param {string} id The tab's node id.
     * @param {object|null} [row] Its row from `SvalPanelModel.rows`.
     */
    _setTabLoaded(el, id, row = this._rowFor(id)) {
      el.setAttribute(
        "data-loaded",
        this._observer?.isLoaded(id) ? "true" : "false"
      );
      el.toggleAttribute("data-busy", !!this._observer?.isBusy(id));
      el.toggleAttribute(
        "data-unopenable",
        el.getAttribute("data-loaded") === "false" && !this._opensHere(id)
      );
      if (row) {
        this._describeRow(el, row);
      }
    },

    /**
     * Whether going to a tab's row opens its tab on this device
     * (`SvalRestore.opensHere`), in the jar `activate` opens it in.
     *
     * @param {string} id A tab's node id.
     * @returns {boolean}
     */
    _opensHere(id) {
      const node = this._nodes?.[id];
      const url = node?.content?.url;
      if (!url) {
        return true;
      }
      return this._modules.SvalRestore.opensHere(
        node,
        this._modules.SvalTabBrowser.of(window).defaultUserContextId ?? 0
      );
    },

    /**
     * The node ids of this window's tabs an extension hid (`tabs.hide`), which
     * Firefox's tab strip leaves out and so does the panel. A tab Sval hides
     * while its workspace is hidden (`SvalFirefox.hideForWorkspace`) is drawn
     * whenever its workspace is, before the hand-over shows the tab again.
     *
     * @returns {Set<string>}
     */
    _hiddenTabIds() {
      const { isHiddenForWorkspace } = this._modules.SvalFirefox;
      const ids = new Set();
      for (const tab of this._modules.SvalTabBrowser.of(window).tabs) {
        const id =
          tab.hidden &&
          !isHiddenForWorkspace(tab) &&
          this._observer?.nodeIdFor(tab);
        if (id) {
          ids.add(id);
        }
      }
      return ids;
    },

    /**
     * Updates one tab row's loaded state in place.
     *
     * @param {string} id The tab's node id.
     */
    _paintTabLoaded(id) {
      const el = this._rowElementFor(id);
      if (el) {
        this._setTabLoaded(el, id);
      }
    },

    /**
     * Updates one tab row's favicon in place.
     *
     * @param {string} id The tab's node id.
     */
    _paintTabIcon(id) {
      const img = this._rowElementFor(id)?.querySelector(".sval-row-icon");
      if (img) {
        this.fillTabIcon(img, id, this._nodes[id]?.content?.url ?? null);
      }
    },

    /**
     * Paints the title a tab's page has set, which its node does not hold
     * yet (`SvalTabObserver.pendingName`), into the row already drawn for it,
     * as a redraw from the document would. Nothing else in the panel changes.
     *
     * @param {string} id A tab's node id.
     */
    _paintTabName(id) {
      const name = this._observer?.pendingName(id);
      const kept = this._rowEls.get(id);
      // A labelled tab shows its label whatever title its page sets.
      if (name === undefined || !kept || this._nodes[id]?.appearance?.label) {
        return;
      }
      for (const row of this._rows) {
        const pane = row.panes?.find(p => p.id === id);
        if (pane) {
          pane.name = name;
          this._paintPanesText(row, this._rowEls.get(row.id).element);
        } else if (row.id === id && !row.panes) {
          row.name = name;
          this._paintRowText(kept.element.querySelector(".sval-row-name"), row);
        } else {
          continue;
        }
        kept.name = name;
        return;
      }
    },

    /**
     * What an empty name reads as, per kind. A node with no name still has to be
     * reachable and announceable, and an empty row announces as nothing.
     *
     * **A tab falls back to its address.** `SvalTabs` takes a name from
     * `tab.label ?? ""`, so a tab filed before its title has arrived has none,
     * and a row reading "Untitled tab" says nothing about which page it is
     * while the address Sval already holds says that.
     * A workspace and a group have no second identity, so theirs stay.
     *
     * @param {string} kind A `NodeKind`.
     * @param {string|null} [url] The tab's address, for the tab case.
     * @returns {string}
     */
    _untitled(kind, url = null) {
      const { WORKSPACE, GROUP } = this._modules.SvalTree;
      if (kind === WORKSPACE) {
        return this._text("panel-untitled-workspace");
      }
      return kind === GROUP
        ? this._text("panel-untitled-group")
        : this.tabPlaceholder(url);
    },

    /**
     * How a nameless tab reads: its host, its whole address, or "New tab".
     *
     * The host is the shortest thing that identifies the page, and `www.` is
     * dropped because it distinguishes nothing. An address with no host
     * (`file:`, `data:`, an `about:` page that is not a blank one) has no
     * shorter form, so the address itself is drawn. "New tab" is kept for a
     * page that is one: `isBlankPageURL` is Firefox's own answer to
     * that question (`browser/base/content/utilityOverlay.js`), so Sval and the
     * browser agree on which addresses are blank.
     *
     * @param {string|null} url The tab's address.
     * @returns {string}
     */
    tabPlaceholder(url) {
      if (!url || window.isBlankPageURL(url)) {
        return this._text("panel-new-tab-name");
      }
      let host = "";
      try {
        host = Services.io.newURI(url).displayHost;
      } catch {
        // Either a scheme that carries no host, whose getter throws rather than
        // answering empty, or an address the IO service will not parse at all.
        // Both leave the address itself as the most specific thing to say.
      }
      return host ? host.replace(/^www\./, "") : url;
    },

    /**
     * The title of the dialog that renames or edits a row, which names the
     * row's kind: the prompt asks about this workspace, this group or this
     * tab.
     *
     * @param {"rename"|"edit"} act
     * @param {string} kind A `NodeKind`.
     * @returns {string}
     */
    _kindTitle(act, kind) {
      const { WORKSPACE, GROUP } = this._modules.SvalTree;
      const named = kind === WORKSPACE || kind === GROUP ? kind : "tab";
      return this._text(`panel-${act}-title-${named}`);
    },

    /**
     * Flashes a row that has just landed or been made, so the eye can find it:
     * a drop or a merge can put it some distance from where it was picked up.
     * The animation is CSS's and is not run under `prefers-reduced-motion`.
     *
     * @param {string} id A node id.
     * @param {string} [kind] The animation's class: `sval-row-landed` for a
     *   move, `sval-row-new` for a group just made.
     */
    _flashRow(id, kind = "sval-row-landed") {
      const element = this._rowElementFor(id);
      if (!element) {
        return;
      }
      element.classList.add(kind);
      element.addEventListener(
        "animationend",
        () => element.classList.remove(kind),
        { once: true }
      );
    },

    /**
     * The live tabs this window holds for `row` and every tab inside it, as
     * Unload acts on them.
     *
     * @param {object} row
     * @returns {object[]} Firefox tabs.
     */
    _tabsUnder(row) {
      const { descendantIds, TAB } = this._modules.SvalTree;
      // The engine refuses a tab as a parent (`childrenByParent`), so a tab's
      // row stands for its own tab alone.
      const under =
        this._nodes[row.id]?.kind === TAB
          ? []
          : descendantIds(this._nodes, row.id, this._childrenByParent());
      return [row.id, ...under]
        .filter(id => this._nodes[id]?.kind === TAB)
        .map(id => this._observer?.tabFor(id))
        .filter(Boolean);
    },

    /**
     * @param {string} id A node id.
     * @returns {Element|null} that row's element.
     */
    _rowElementFor(id) {
      return (id && this._rowEls.get(id)?.element) || null;
    },

    /**
     * @param {string} id A node id.
     * @returns {object|null} that row, or null if it is not drawn.
     */
    _rowFor(id) {
      for (const row of this._rows) {
        if (row.id === id) {
          return row;
        }
        const pane = row.panes?.find(each => each.id === id);
        if (pane) {
          return pane;
        }
      }
      return null;
    },
  });
}
