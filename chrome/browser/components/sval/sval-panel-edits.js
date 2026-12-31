/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Changing the tree from the workspace panel: adding, renaming, editing,
 * closing, deleting, moving and merging rows, isolating a workspace, and the
 * prompts and confirmations those ask.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /**
   * Adds a workspace and goes to it.
   *
   * Making a place and then not being taken to it is the odd behaviour: a new
   * workspace is empty, so the window that asked for it is the window that
   * wants to start filling it, and the switcher would otherwise be the only
   * way to reach something the user just created.
   *
   * The workspace and its look are one batch, so it reaches other devices
   * whole.
   */
  async addWorkspace() {
    if (this._inMemory) {
      return;
    }
    const made = await this._promptForNewWorkspace();
    if (made === null) {
      return;
    }
    const id = crypto.randomUUID();
    await this._engine.mutate({
      kind: "batch",
      ops: [
        {
          kind: "addWorkspace",
          name: made.name,
          isolated: made.isolated,
          id,
        },
        ...this._chosenAppearanceOps(id, made),
      ],
      now: this._modules.SvalClock.now(),
    });
    this._keepDesktopStart(id, made.desktopStart);
    this._settings.setCollapsed(id, false);
    await this.refresh();
    // Before the switch. A window that had no workspace yet (one whose sync
    // pass failed, so `_start` stopped before creating anything) has one now,
    // because the redraw above resolved it, so this is where its observer
    // starts rather than at the next window. The switch then tells that
    // observer where to file, which is why attaching first costs nothing.
    await this._attachTabs();
    await this._workspace.switchTo(id);
    await this.selection.select(id);
  },

  /**
   * The operation that gives a workspace or group being made the colour,
   * emoji and transparency its dialog chose, for the batch that makes it;
   * none if it chose none of them.
   *
   * @param {string} id The new node.
   * @param {{color: string|object|null, emoji: string|null,
   *   transparency: number|null}} made What
   *   `SvalPanelModel.chosenContainer` returned.
   * @returns {object[]}
   */
  _chosenAppearanceOps(id, made) {
    if (!made.color && !made.emoji && made.transparency === null) {
      return [];
    }
    return [
      {
        kind: "setAppearance",
        id,
        color: made.color,
        emoji: made.emoji,
        transparency: made.transparency ?? null,
      },
    ];
  },

  /**
   * Asks what a new workspace should be: a name, which is required, and a
   * colour and emoji, which are not.
   *
   * The emoji starts as a random one this system can draw, from
   * `randomWorkspaceEmoji`, shown in the dialog where it can be changed or
   * removed; nothing is written until the user confirms.
   *
   * @param {object} [options]
   * @param {string} [options.name] The name the dialog starts with.
   * @returns {Promise<{name: string, color: string|null, emoji: string|null}|
   *   null>} what to create, or null if the user cancelled.
   */
  async _promptForNewWorkspace({ name = "" } = {}) {
    const { EMOJI_GROUPS, drawableEmojiGroups } = this._modules;
    const { randomWorkspaceEmoji } = this._modules.SvalPanelModel;
    const answer = await this._promptForContainer({
      title: this._text("panel-new-workspace-title"),
      purpose: "new-workspace",
      submitLabel: this._text("panel-container-create"),
      tintsWindow: true,
      name,
      color: null,
      transparency: this._modules.SvalColor.DEFAULT_TRANSPARENCY,
      emoji:
        randomWorkspaceEmoji(drawableEmojiGroups(EMOJI_GROUPS, document)) ?? "",
      isolated: false,
      desktop: this._modules.SvalDesktopTheme.colors?.background ?? null,
      desktopStart: null,
    });
    const made = this._modules.SvalPanelModel.chosenContainer(!!answer, answer);
    return (
      made && {
        ...made,
        isolated: answer.isolated === true,
        desktopStart: answer.desktopStart ?? null,
      }
    );
  },

  /**
   * Keeps how Workspace `id`'s window takes the desktop's theme on this
   * device, as its dialog chose (`SvalLocalSettings.desktopStart`).
   *
   * @param {string} id
   * @param {{own: true}|{a: number}|null|undefined} start Undefined where
   *   the dialog offered no choice.
   */
  _keepDesktopStart(id, start) {
    if (start === undefined) {
      return;
    }
    this._settings.setDesktopStart(id, start);
    this._settings.saveSoon();
  },

  /**
   * Asks what a new group should be, in the same dialog as a new workspace.
   * Its emoji starts empty: a group is often a short-lived sorting of tabs,
   * and a random emoji on each would be noise the user did not ask for.
   *
   * @returns {Promise<{name: string, color: string|null, emoji: string|null}|
   *   null>} what to create, or null if the user cancelled.
   */
  async _promptForNewGroup() {
    const offered = await this._feedOfPage();
    const answer = await this._promptForContainer({
      title: this._text(
        offered ? "panel-new-feed-title" : "panel-new-group-title"
      ),
      purpose: "new-group",
      submitLabel: this._text("panel-container-create"),
      tintsWindow: false,
      name: "",
      color: null,
      emoji: "",
      feed: {
        on: !!offered,
        source: offered,
        hideRead: Services.prefs.getBoolPref(
          this._modules.HIDE_READ_PREF,
          false
        ),
        openPage: url => this._openInPeek(url),
      },
    });
    const made = this._modules.SvalPanelModel.chosenContainer(
      !!answer,
      answer,
      "group"
    );
    return made && { ...made, feed: answer.feed ?? null };
  },

  /**
   * The Satellite Feed the page this window shows offers: the first RSS or
   * Atom feed the page names, or null (feeds spec §4).
   *
   * @returns {Promise<?object>} A source, as the tree holds one.
   */
  async _feedOfPage() {
    // New group opens at once whatever the page does: a page too busy to
    // answer in time offers no feed.
    const feed = await Promise.race([
      this._modules.SvalFeedLinks.firstFeed(
        this._modules.SvalTabBrowser.of(window).selectedBrowser
      ),
      new Promise(resolve => window.setTimeout(() => resolve(null), 500)),
    ]);
    return feed
      ? {
          service: "rss",
          host: new URL(feed).host,
          query: feed,
          every_minutes: 30,
        }
      : null;
  },

  /**
   * Opens `url` in a new tab of the Workspace this window shows, beside the
   * dialog that asked for it, as Forgejo's token page opens.
   *
   * @param {string} url
   */
  /**
   * Opens a page the Satellite Feed dialog links to in a Peek, a window of
   * its own, since a tab would open behind the dialog. It loads in this
   * Workspace's jar, where the user is signed in to the service.
   *
   * @param {string} url
   */
  _openInPeek(url) {
    this._modules.SvalPeek.open(Services.io.newURI(url), {
      userContextId: this._modules.SvalWorkspaceJar.userContextIdFor(
        this._nodes,
        this._workspace.id
      ),
    });
  },

  /**
   * The dialog behind {@link _promptForNewWorkspace},
   * {@link _promptForNewGroup} and {@link edit}.
   *
   * The dialog cannot open the emoji picker itself (see `SvalNewWorkspace`), so
   * choosing an emoji closes it and this opens the picker, then shows the
   * dialog again with everything the user had entered.
   *
   * @param {{title: string, purpose: string, submitLabel: string,
   *   tintsWindow: boolean, name: string, color: string|object|null,
   *   transparency?: number, emoji: string}} start What the dialog shows
   *   first.
   * @returns {Promise<{name: string, color: string|object|null,
   *   transparency: number, emoji: string}|null>} the dialog's fields as submitted, for
   *   `SvalPanelModel.chosenContainer` to read, or null if the user cancelled.
   */
  async _promptForContainer(start) {
    const { askNewContainer } = this._modules;
    let state = start;
    for (;;) {
      const answer = await askNewContainer(window, state);
      if (answer.action !== "pickEmoji") {
        return answer.action === "create" ? answer : null;
      }
      state = {
        ...start,
        name: answer.name ?? "",
        color: answer.color ?? null,
        transparency: answer.transparency ?? 0,
        emoji: answer.emoji ?? "",
        isolated: answer.isolated,
        desktopStart:
          "desktopStart" in answer ? answer.desktopStart : start.desktopStart,
        ...(answer.lookError && { lookError: true }),
        // The kind the user chose outlasts the feed the page offered.
        ...(start.feed && { feed: { ...start.feed, on: !!answer.feed } }),
        ...(start.autoArchive && {
          autoArchive: {
            ...start.autoArchive,
            value: answer.autoArchive ?? start.autoArchive.value,
          },
        }),
        focus: "emoji",
      };
      // `undefined` is a dismissed picker, which keeps the emoji the dialog
      // had; `null` is "No emoji".
      const picked = await this._promptForEmoji(state.emoji);
      if (picked !== undefined) {
        state.emoji = picked ?? "";
      }
    }
  },

  /**
   * Opens a tab: at the end of the workspace from the header's button, as
   * Firefox's new-tab command does, and inside the row from a row's context
   * menu.
   *
   * Nothing is written here and no node is minted: the tab is opened in the
   * window, and the `TabOpen` that follows is what files it. One path for "a
   * tab appeared" is what keeps a row and a tab from disagreeing about where
   * the tab lives.
   *
   * @param {object|null} row The row the command was aimed at, if any.
   */
  _addTab(row) {
    this._observer?.openNewTab({ parent: row?.id });
  },

  /**
   * Adds a group inside whatever the user is working in, which is what makes
   * the button predictable: the group lands where a link opened in a new tab
   * would have.
   *
   * The engine's `addGroup` takes no position and appends, so the group is
   * then moved to the place a group lands by default, after the groups
   * already there and ahead of the tabs (`SvalPanelModel.defaultSlot`). The
   * group, its look and its place are one batch, so it reaches other devices
   * whole.
   *
   * A Satellite Feed from the header's button goes at the top level of the
   * workspace: its tabs come from the feed, so nothing the user is working
   * in says where it belongs. A row's own New Group files it in the row.
   *
   * @param {object|null} row The row the command was aimed at, if any.
   */
  async _addGroup(row) {
    const { defaultSlot } = this._modules.SvalPanelModel;
    const { GROUP } = this._modules.SvalTree;
    const chosenParent = this._newGroupParent();
    if (!chosenParent) {
      return;
    }
    const made = await this._promptForNewGroup();
    if (made === null) {
      return;
    }
    const parent = made.feed && !row ? this._workspace.id : chosenParent;
    const id = crypto.randomUUID();
    // The token stays on this device, in the system store, and is kept
    // before the feed is written, which starts its first fetch (feeds spec
    // §1).
    if (made.feed?.secret) {
      await this._modules.SvalFeeds.current?.keepSecret(id, made.feed.secret, {
        service: made.feed.service,
        host: made.feed.host,
        query: made.feed.query,
      });
    }
    const nodes = (await this._engine.tree()).nodes ?? {};
    const slot = defaultSlot({ ...nodes, [id]: { kind: GROUP } }, parent, id);
    await this._engine.mutate({
      kind: "batch",
      ops: [
        { kind: "addGroup", parent, name: made.name, id },
        ...(made.feed
          ? [
              {
                kind: "setSource",
                id,
                service: made.feed.service,
                host: made.feed.host,
                query: made.feed.query,
                everyMinutes: made.feed.everyMinutes,
                hideRead: made.feed.hideRead,
              },
            ]
          : []),
        ...this._chosenAppearanceOps(id, made),
        ...(slot.after === null
          ? []
          : [{ kind: "moveNode", id, newParent: parent, ...slot }]),
      ],
      now: this._modules.SvalClock.now(),
    });
    // Spec §5.6 defaults every id this device has not seen to collapsed, which
    // is right for a group arriving from sync and wrong for one just made
    // here: both it and its parent are expanded so the new group is visible.
    this._settings.setCollapsed(parent, false);
    this._settings.setCollapsed(id, false);
    await this.refresh();
    // Focused, so F2 names it and the arrow keys start from it, but not
    // selected: the selection is the active tab's, and a group made beside it
    // does not take that away. A pulse is what finds the row for the eye.
    this._focusRow(id);
    this._flashRow(id, "sval-row-new");
  },

  /**
   * Renames a node.
   *
   * The engine's `rename` stamps only the content group, so a name set here
   * never competes with a move or a pin another device made (spec §5.1). That
   * is why nothing else in this file may stand in for it: the `add*` calls
   * recompute a node's order key and would silently reorder it, and
   * remove-then-add turns an edit into a deletion, which a peer's concurrent
   * edit is allowed to beat (spec §5.4).
   *
   * The prompt starts from the name the document holds rather than
   * the placeholder a nameless row draws, so accepting the dialog unchanged
   * cannot write a label of Sval's own into the synced document.
   *
   * @param {object} row The row the user asked to rename.
   */
  async _rename(row) {
    if (this._nodes[row.id]?.kind === this._modules.SvalTree.TAB) {
      // A window with one temporary workspace names no tab, as its menu
      // offers no Rename (`SvalPanelModel.contextMenuItems`).
      if (!this._inMemory) {
        await this.renameTab(row.id);
      }
      return;
    }
    const current = this._nodes[row.id]?.content?.name ?? "";
    const name = await this._promptForName(
      this._kindTitle("rename", this._nodes[row.id]?.kind),
      null,
      current
    );
    if (name === null || name === current) {
      return;
    }
    await this._engine.mutate({
      kind: "rename",
      id: row.id,
      name,
      now: this._modules.SvalClock.now(),
    });
    await this.refresh();
    this._focusRow(row.id);
  },

  /**
   * Rename Tab…: gives a tab a label, shown in place of its page's title
   * however the tab navigates. An empty name is an answer, as Rename Split's
   * is: it takes the label away, and the row shows the page's title again.
   *
   * The label is the engine's `setLabel`, in the appearance group, so a
   * navigation on another device never competes with it (spec §5.1).
   *
   * @param {string} id A tab's node id.
   */
  async renameTab(id) {
    const { openSvalDialog, SvalPanelModel, SvalTree } = this._modules;
    const shown = SvalTree.displayName(this._nodes[id]);
    const answer = await openSvalDialog(window, {
      icon: "pencil",
      title: this._text("panel-rename-tab-title"),
      body: this._text("panel-rename-tab-body"),
      field: {
        label: this._text("panel-name-field"),
        value: shown,
        optional: true,
      },
      primary: this._text("panel-rename-confirm"),
    });
    const name = SvalPanelModel.chosenOverName(answer.ok, answer.value);
    // The field starts from what the row shows, so accepting it unchanged
    // writes nothing, and a page's title never becomes a label unasked.
    const label = name || null;
    if (
      name === null ||
      name === shown ||
      label === (this._nodes[id]?.appearance?.label ?? null)
    ) {
      return;
    }
    await this.setTabLabel(id, label);
  },

  /**
   * Sets a tab's label, or clears it with null so the tab shows its page's
   * title (Remove Name).
   *
   * @param {string} id A tab's node id.
   * @param {string|null} label
   */
  async setTabLabel(id, label) {
    await this._engine.mutate({
      kind: "setLabel",
      id,
      label,
      now: this._modules.SvalClock.now(),
    });
    await this.refresh();
    this._focusRow(id);
  },

  /**
   * Edits a workspace or group in the dialog it was created in: its name,
   * colour and emoji, each starting from what the document holds.
   *
   * Save writes inside the dialog (`save` in the state), so a look the engine
   * refuses is said where the person chose it and the dialog stays open for
   * another Save. The rename and the archive choice are written before the
   * look and stay written when it is refused.
   *
   * A changed name is written with `rename`, for the reason {@link _rename}
   * gives. A changed look is written with `setAppearance`, which replaces the
   * appearance group entire (spec §5.1, §5.3), so every field is sent. A
   * colour this build's palette does not know is sent back as the document
   * holds it unless the user picked another: dropping it would delete a colour
   * chosen on a device whose palette is larger than this one's. Stamping only
   * `appearance_at` is what keeps recolouring on one device from losing a
   * rename made on another at the same moment.
   *
   * @param {object} row The workspace or group; only its id is read.
   */
  async edit(row) {
    const { chosenContainer } = this._modules.SvalPanelModel;
    const { WORKSPACE, appearanceOf } = this._modules.SvalTree;
    const node = this._nodes[row.id];
    if (!node) {
      return;
    }
    const held = {
      name: node.content?.name ?? "",
      ...appearanceOf(this._nodes, row.id),
    };
    const ownArchive = this._autoArchiveField(row.id);
    let archived = ownArchive?.value;
    let wrote = false;
    const kind = node.kind === WORKSPACE ? "workspace" : "group";
    const { SvalColor } = this._modules;
    const { sameColor } = SvalColor;
    const source = node.source ?? null;
    const save = async fields => {
      const made = chosenContainer(true, fields, kind);
      if (made === null) {
        return { ok: true };
      }
      // Source, name, archiving and look are one batch, so a refusal leaves
      // the node as it was. The secret is kept first, so the fetch a changed
      // source starts signs in.
      const ops = [];
      const next = source && fields.feed;
      const signIn = next && (next.secret || next.forgetSignIn);
      if (
        next &&
        (next.host !== source.host ||
          next.query !== source.query ||
          next.everyMinutes !== source.every_minutes ||
          next.hideRead !== !!source.hide_read)
      ) {
        // The source is a fact group of its own, so it never competes with
        // the rename or the look (feeds spec §1.1).
        ops.push({
          kind: "setSource",
          id: row.id,
          service: source.service,
          host: next.host,
          query: next.query,
          everyMinutes: next.everyMinutes,
          hideRead: next.hideRead,
        });
      }
      if (signIn) {
        await this._modules.SvalFeeds.current?.keepSecret(row.id, next.secret, {
          service: source.service,
          host: next.host,
          query: next.query,
        });
      }
      if (made.name !== held.name) {
        ops.push({ kind: "rename", id: row.id, name: made.name });
      }
      const archiving =
        ownArchive &&
        typeof fields.autoArchive === "string" &&
        fields.autoArchive !== archived;
      if (archiving) {
        // Lifecycle only, so it never competes with the rename or the look.
        ops.push({
          kind: "setAutoArchive",
          id: row.id,
          choice: fields.autoArchive || null,
        });
      }
      const keep = sameColor(fields.color, held.color);
      const color = keep ? held.color : made.color;
      // The dialog opens on what the window shows, which for a Workspace
      // that holds no transparency is Sval's default; left there, the
      // Workspace keeps holding none.
      const shown =
        kind === "workspace"
          ? SvalColor.transparencyOf(held.transparency)
          : held.transparency;
      const transparency =
        fields.transparency === shown ? held.transparency : made.transparency;
      if (
        kind === "workspace" &&
        !agents &&
        "desktopStart" in fields &&
        JSON.stringify(fields.desktopStart) !==
          JSON.stringify(this._settings.desktopStart(row.id))
      ) {
        wrote = true;
        this._keepDesktopStart(row.id, fields.desktopStart);
      }
      const look =
        !keep ||
        transparency !== held.transparency ||
        made.emoji !== held.emoji;
      if (look) {
        ops.push({
          kind: "setAppearance",
          id: row.id,
          color,
          emoji: made.emoji,
          transparency,
        });
      }
      if (ops.length) {
        // Set first: a cancel while this is in flight still follows its write.
        wrote = true;
        try {
          await this._engine.mutate({
            kind: "batch",
            ops,
            now: this._modules.SvalClock.now(),
          });
        } catch (err) {
          if (!look) {
            throw err;
          }
          this._modules.SvalLog.warn(
            `edit: the look was not written: ${this._modules.SvalLog.errorName(err)}`
          );
          return { ok: false, field: "look" };
        }
        held.name = made.name;
        if (archiving) {
          archived = fields.autoArchive;
        }
        if (look) {
          held.color = color;
          held.emoji = made.emoji;
          held.transparency = transparency;
        }
      }
      // A sign-in alone changes no source, so nothing else fetches it.
      if (signIn && !ops.some(op => op.kind === "setSource")) {
        await this._modules.SvalFeeds.current?.refresh(row.id);
      }
      return { ok: true };
    };
    // The workspace this window shows tries each colour on the window
    // itself, and a group on its rows; a closed dialog puts their own
    // colour back.
    // An agent's Workspace wears the agent's colour on every window
    // (`sval-panel.css`), so its own colour is not offered.
    const agents =
      node.kind === WORKSPACE &&
      this._modules.SvalPanelModel.agentLabelOf(this._nodes, row.id) !== null;
    const live =
      node.kind === WORKSPACE && row.id === this._workspace.id && !agents;
    const group = node.kind === this._modules.SvalTree.GROUP;
    let preview;
    if (live) {
      preview = (fields, done) =>
        this.previewColor(
          {
            color: this._modules.SvalDesktopTheme.windowColor(
              SvalColor.colorOf(fields.color, "workspace"),
              fields.desktopStart
            ),
            transparency: fields.transparency ?? 0,
          },
          done
        );
    } else if (group) {
      preview = fields =>
        this.previewGroupColor(
          row.id,
          SvalColor.colorOf(fields.color, "group")
        );
    }
    let answer;
    // The window behind the dialog is left unscrimmed (`sval-header.css`).
    document.documentElement.toggleAttribute("data-sval-no-scrim", true);
    try {
      answer = await this._promptForContainer({
        title: source
          ? this._text("panel-edit-feed-title")
          : this._kindTitle("edit", node.kind),
        purpose: `edit-${node.kind}`,
        submitLabel: this._text("panel-container-save"),
        tintsWindow: node.kind === WORKSPACE,
        name: held.name,
        color: held.color,
        transparency: SvalColor.transparencyOf(held.transparency),
        emoji: held.emoji ?? "",
        ...(agents && {
          colorLocked: this._text("panel-edit-agent-color-locked"),
        }),
        ...(node.kind === WORKSPACE &&
          !agents && {
            desktop: this._modules.SvalDesktopTheme.colors?.background ?? null,
            desktopStart: this._settings.desktopStart(row.id),
          }),
        ...(ownArchive && { autoArchive: ownArchive }),
        // Edit… on a Satellite Feed shows its kind and service fixed; a
        // group of tabs never becomes one, so its Edit shows no switch.
        ...(source && {
          feed: {
            on: !!source,
            locked: true,
            source,
            signedIn:
              !!source &&
              !!(await this._modules.SvalFeeds.current?.hasSecret(row.id)),
            openPage: url => this._openInPeek(url),
          },
        }),
        overriddenBy: this._overriddenBy(row.id),
        save,
        preview,
      });
      // A cancel after a refused Save still follows a rename that was
      // written.
      if (answer || wrote) {
        await this.refresh();
      }
    } finally {
      document.documentElement.removeAttribute("data-sval-no-scrim");
      if (live) {
        this.previewColor(null);
      } else if (group) {
        this.previewGroupColor(null);
      }
    }
    if (!answer && !wrote) {
      return;
    }
    this._focusRow(row.id);
  },

  /**
   * The name of the extension whose colours show in place of a Workspace's
   * or a group's own while the Edit dialog changes them: a Workspace's,
   * the extension whose theme colours this window ({@link extensionTheme});
   * a group's, the extension that coloured it
   * ({@link extensionGroupColors}). Null when none does.
   *
   * @param {string} id A Workspace or group id.
   * @returns {string|null}
   */
  _overriddenBy(id) {
    const { WORKSPACE } = this._modules.SvalTree;
    if (this._nodes[id]?.kind === WORKSPACE) {
      return this.extensionTheme()?.name ?? null;
    }
    const extension = this.extensionGroupColors().get(id)?.extension;
    return extension
      ? (WebExtensionPolicy.getByID(extension)?.name ?? extension)
      : null;
  },

  /**
   * The Edit dialog's field for a workspace's own choice for archiving idle
   * tabs (idle-tab archive spec §5): the global choice, named, then each
   * time and Never, starting on what the document holds. None for a group,
   * for an agent's workspace, which is never archived, or on a tree in
   * memory, which is never swept.
   *
   * @param {string} id A node id.
   * @returns {object|undefined} `{ choices, value }`, or undefined.
   */
  _autoArchiveField(id) {
    const { agentLabelOf } = this._modules.SvalPanelModel;
    const { WORKSPACE } = this._modules.SvalTree;
    if (
      this._inMemory ||
      this._nodes[id]?.kind !== WORKSPACE ||
      agentLabelOf(this._nodes, id) !== null
    ) {
      return undefined;
    }
    const { ARCHIVE_TIMES, AUTO_ARCHIVE_PREF, NEVER, choiceLabel } =
      this._modules;
    const global = Services.prefs.getStringPref(AUTO_ARCHIVE_PREF, NEVER);
    return {
      choices: [
        {
          value: "",
          label: this._text("panel-archive-use-default", {
            choice: choiceLabel(global),
          }),
        },
        ...ARCHIVE_TIMES,
        { value: NEVER, label: choiceLabel(NEVER) },
      ],
      value: this._nodes[id]?.lifecycle?.auto_archive ?? "",
    };
  },

  /**
   * Asks for an emoji, in Sval's picker (`SvalEmojiPicker`) shown in the
   * window's modal dialog.
   *
   * Sval draws its own picker because Gecko cannot open the OS's from chrome
   * code: on macOS it is reachable only through the native Edit menu, on
   * Windows it is Win+. The emoji it offers are data to regenerate
   * (`scripts/generate-emoji-data.py`) when Unicode adds some.
   *
   * @param {string} initial The emoji the document holds, so a dismissal and
   *   an unchanged answer both write nothing.
   * @returns {Promise<string|null|undefined>}
   *   {@link SvalPanelModel.chosenEmoji}'s result.
   */
  async _promptForEmoji(initial = "") {
    const { ok, value } = await this._modules.chooseEmoji(window, initial);
    return this._modules.SvalPanelModel.chosenEmoji(ok, value);
  },

  /**
   * Closes a tab, which deletes its node: there is no closed state, no
   * tombstone and no retention window (spec §5.4). Firefox's own
   * recently-closed list is what makes a closed tab recoverable, locally.
   *
   * Only a tab closes. A tab is a leaf (the engine refuses a tab as a parent,
   * `tree::move_node`), so there is nothing inside it to ask about.
   *
   * A tab this window holds closes as Close Tab closes it
   * (`SvalTabBrowser.closeTabs`): at once on screen, and for good once its
   * delete lands. A node with no tab here is deleted, and closed as a
   * person's close is ({@link _removeSubtree}).
   *
   * @param {string|string[]} id A tab node id, or several.
   */
  async _close(id) {
    const ids = [id].flat();
    const tabs = ids.map(each => this._observer?.tabFor(each));
    if (!this._observer || !tabs.every(Boolean)) {
      await this._removeSubtree(id);
      return;
    }
    const index = this._modules.SvalPanelModel.rowIndexIn(this._rows, ids[0]);
    // So closing every tab the window shows leaves it open, as the panel's
    // removal does (`SvalTabObserver.keepOneTab`).
    this._observer.keepOneTab(ids);
    // Closed as one, so Undo Close Tab brings the whole selection back.
    const closed = await this._modules.SvalTabBrowser.of(window).closeTabs(
      tabs,
      { countsAsOne: tabs.length > 1 }
    );
    if (!closed) {
      return;
    }
    const selected = this._settings.selectionIn(this._workspace.id);
    if (ids.includes(selected)) {
      this._settings.setSelection(this._workspace.id, null);
      this._settings.saveSoon();
    }
    if (index >= 0) {
      const landing = this._rows[Math.min(index, this._rows.length - 1)];
      this._focusRow(landing?.id);
    }
  },

  /**
   * Close on a tab's row: the tab, or every selected row when the row is
   * one of a selection (spec §10.5). A selection closes only when every row
   * of it is a tab, because a group is deleted by an entry that asks first.
   *
   * @param {object} row
   * @returns {Promise<void>|undefined}
   */
  _closeRows(row) {
    if (row.kind !== this._modules.SvalTree.TAB) {
      return undefined;
    }
    const several = this.selection.around(row);
    return several ? this._closeSelection(several) : this._closeTab(row.id);
  },

  /**
   * Closes every selected row, behind one Undo message.
   *
   * @param {string[]} several The selected rows.
   * @returns {Promise<void>|undefined} undefined when one of them is no tab,
   *   and nothing closes.
   */
  _closeSelection(several) {
    return this._closesSelection(several)
      ? this._deferRemoval(
          this._text("panel-undo-closed-tabs", { count: several.length }),
          several
        )
      : undefined;
  },

  /**
   * Closes tab `id`. An isolated tab's delete waits behind the Undo message
   * (isolated tabs spec §4): the pass after the delete removes the tab's
   * own jar with its sign-ins, and Firefox forgets the jar's closed tabs
   * with it (`SvalSessionStore`'s `forgetJar`), so Undo Close
   * Tab can't bring the tab back signed in. A tab holding text the user
   * typed waits too, with its page kept loaded ({@link _deferRemoval}), so
   * Undo gives back what a reload can't rebuild. Any other tab closes at
   * once.
   *
   * A close the page does not ask about shows at once, as any close does
   * (`SvalTabBrowser.closeTabs`): the tab hides before its page is asked
   * whether it holds typed text, and a close that is then made neither way
   * shows it again.
   *
   * @param {string} id A tab's node id.
   * @param {Function} [close] Closes the tab when its close is not held.
   * @returns {Promise<void>}
   */
  async _closeTab(id, close = () => this._close(id)) {
    const { SvalTabBrowser, SvalWorkspaceJar } = this._modules;
    if (!this._mayHoldClose(id)) {
      return close();
    }
    if (SvalWorkspaceJar.isIsolated(this._nodes, id)) {
      return this._deferRemoval(this._text("panel-undo-closed-isolated-tab"), [
        id,
      ]);
    }
    const tab = this._observer?.tabFor(id);
    const hidden =
      tab && !SvalTabBrowser.of(window).asksOnClose(tab)
        ? this._hideTabsForDelete([id])
        : null;
    try {
      if (await this._holdsClose(id)) {
        await this._deferRemoval(
          this._text("panel-undo-closed-typed-page"),
          [id],
          { hidden }
        );
      } else {
        await close();
      }
    } finally {
      if (hidden) {
        this._showUnclosedTabs(hidden);
      }
    }
    return undefined;
  },

  /**
   * Shows again the tabs {@link _hideTabsForDelete} hid for a close that was
   * made neither at once nor behind the Undo message, and selects again the
   * tab that was on screen.
   *
   * @param {object} hidden What {@link _hideTabsForDelete} answered.
   */
  _showUnclosedTabs(hidden) {
    const { SvalTabBrowser } = this._modules;
    const { isHiddenForDelete } = this._modules.SvalFirefox;
    const held = this.undo.held?.tabs ?? [];
    const unclosed = hidden.tabs.filter(
      tab =>
        tab.isConnected &&
        !tab.closing &&
        isHiddenForDelete(tab) &&
        !held.includes(tab)
    );
    if (!unclosed.length) {
      return;
    }
    for (const tab of unclosed) {
      SvalTabBrowser.of(window).showTab(tab);
    }
    if (hidden.selected && unclosed.includes(hidden.selected)) {
      SvalTabBrowser.of(window).selectedTab = hidden.selected;
    }
    if (hidden.home && !hidden.home.closing && hidden.home.isEmpty) {
      SvalTabBrowser.of(window).removeTab(hidden.home);
    }
  },

  /**
   * Whether closing tab `id` may wait behind the Undo message, before its
   * page is asked whether it holds typed text ({@link _holdsClose}). A pane
   * closes with its split's own change (`SvalTabObserver`'s split act),
   * which the held delete does not make.
   *
   * @param {string} id A node id.
   * @returns {boolean}
   */
  _mayHoldClose(id) {
    const { TAB } = this._modules.SvalTree;
    return (
      this._nodes[id]?.kind === TAB &&
      !this._modules.SvalPanelModel.isPane(this._nodes, id) &&
      (!this._isPrivate ||
        this._modules.SvalWorkspaceJar.isIsolated(this._nodes, id))
    );
  },

  /**
   * Whether closing tab `id` waits behind the Undo message
   * ({@link _closeTab}): an isolated tab, or one holding text the user
   * typed ({@link _keepsLoaded}). The session store collects a page's
   * fields on a timer (`browser.sessionstore.interval`), so the page's
   * state is flushed first, and text typed a moment before counts.
   *
   * @param {string} id A node id.
   * @returns {Promise<boolean>}
   */
  async _holdsClose(id) {
    if (!this._mayHoldClose(id)) {
      return false;
    }
    if (this._modules.SvalWorkspaceJar.isIsolated(this._nodes, id)) {
      return true;
    }
    const tab = this._observer?.tabFor(id);
    if (!tab) {
      return false;
    }
    await this._flushTyping(tab);
    return this._mayHoldClose(id) && this._keepsLoaded(tab);
  },

  /**
   * Brings the session store's record of `tab`'s page up to date, so
   * {@link _keepsLoaded} reads the text typed a moment before.
   *
   * @param {object} tab A Firefox tab.
   * @returns {Promise<void>}
   */
  async _flushTyping(tab) {
    const { SvalFirefox } = this._modules;
    if (!this._isPrivate && !SvalFirefox.isLazy(tab)) {
      await SvalFirefox.flushState(window, tab);
    }
  },

  /**
   * Whether a held close keeps `tab`'s page loaded behind the Undo message:
   * the page holds text the user typed (`SvalFirefox.hasTypedText`). A
   * private window keeps no closed tab's text, so it holds none. A page
   * using the camera, microphone or screen (`liveOf`) is unloaded, since a
   * hidden page would go on capturing after the user closed it.
   *
   * @param {?object} tab A Firefox tab.
   * @returns {boolean}
   */
  _keepsLoaded(tab) {
    return (
      !!tab &&
      !tab.closing &&
      !this._isPrivate &&
      !this._modules.liveOf(tab.linkedBrowser).length &&
      this._modules.SvalFirefox.hasTypedText(tab)
    );
  },

  /**
   * Close Tab, from its key and the menu bar alike, on a tab whose close is
   * held ({@link _holdsClose}) closes it as the panel's Close does
   * ({@link _closeTab}). The command reaches Firefox's listener on
   * `mainCommandSet` (browser-sets.js), so a capturing listener there runs
   * before it, and after the window's own, such as a Quick Peek's. A close
   * that is not held closes the tab as `SvalTabBrowser.closeTabs` does. The
   * window's last tab is left to Firefox: it takes the window with it,
   * which keeps its node (`SvalTabObserver`).
   *
   * With rows selected, Close Tab, Reload and Mute act on all of
   * them ({@link _runOnSelection}).
   */
  _watchTabCommands() {
    if (this._tabCommandsWatched) {
      return;
    }
    this._tabCommandsWatched = true;
    // Another tab on screen ends the selection, as it ends Firefox's own
    // multiselection (`updateCurrentBrowser`), so Close Tab never closes rows
    // selected before the user went elsewhere. Extensions hear of the switch
    // and its highlighted tab from `TabSelect` itself (`ext-sval.js`). A tab
    // that closes or moves to another window hands over to one the user did
    // not pick, and the rows selected beside it stay selected.
    this._modules.SvalTabBrowser.of(window).tabContainer.addEventListener(
      "TabSelect",
      event => {
        // `TabSelect` also reports the tab on screen taking another page.
        const { previousTab, previousLeaves } = event.detail;
        if (previousTab !== event.target && !previousLeaves) {
          this.selection.clear(undefined, { announce: false });
        }
      }
    );
    document.getElementById("mainCommandSet")?.addEventListener(
      "command",
      event => {
        if (event.defaultPrevented) {
          return;
        }
        if (this._runOnSelection(event)) {
          event.preventDefault();
          event.stopImmediatePropagation();
          return;
        }
        if (event.target?.id !== "cmd_close") {
          return;
        }
        const { SvalTabBrowser } = this._modules;
        const tab = SvalTabBrowser.of(window).selectedTab;
        const id = this._observer?.nodeIdFor(tab);
        if (
          !id ||
          !this._mayHoldClose(id) ||
          !SvalTabBrowser.of(window).tabs.some(
            other => other !== tab && !other.closing
          )
        ) {
          return;
        }
        event.preventDefault();
        event.stopImmediatePropagation();
        this._closeTab(id, () =>
          tab.closing ? false : SvalTabBrowser.of(window).closeTabs([tab])
        ).catch(err =>
          this._modules.SvalLog.warn(
            `a tab did not close: ${this._modules.describeError(err)}`
          )
        );
      },
      true
    );
  },

  /**
   * Runs Close Tab, Reload, Reload Without the Cache or Mute on every
   * selected row (spec §10.5), from its key and its menu item alike. Under a
   * Quick Peek the command is the Quick Peek's page's.
   *
   * @param {Event} event A `command` event.
   * @returns {boolean} whether the command was the selection's.
   */
  _runOnSelection(event) {
    const { SvalTabBrowser } = this._modules;
    const { frontTab, selectedTab } = SvalTabBrowser.of(window);
    const several = this.selection.chosen();
    if (!several || !this._observer || frontTab !== selectedTab) {
      return false;
    }
    switch (event.target?.id) {
      case "cmd_close":
        (several.length === 1
          ? this._closeRows(this._rowFor(several[0]))
          : this._closeSelection(several)
        )?.catch(err =>
          this._modules.SvalLog.warn(
            `the selected tabs did not close: ${this._modules.describeError(err)}`
          )
        );
        return true;
      case "Browser:Reload":
      case "Browser:ReloadSkipCache": {
        const skipCache =
          event.shiftKey || event.target.id === "Browser:ReloadSkipCache";
        for (const tab of this._tabsOf(several)) {
          // A sleeping tab loads its page afresh when it is next shown.
          if (tab.linkedPanel) {
            tab.linkedBrowser.reloadWithFlags(
              skipCache
                ? window.kSkipCacheFlags
                : Ci.nsIWebNavigation.LOAD_FLAGS_NONE
            );
          }
        }
        return true;
      }
      case "cmd_toggleMute": {
        const tabs = this._tabsOf(several);
        const lead = tabs.includes(selectedTab) ? selectedTab : tabs[0];
        const mute = !lead?.muted;
        for (const tab of tabs) {
          if (!!tab.muted !== mute) {
            tab.toggleMuteAudio();
          }
        }
        return true;
      }
      default:
        return false;
    }
  },

  /**
   * The tab nodes a command on the selected rows acts on: each tab, and each
   * tab in a selected group.
   *
   * @param {string[]} several The selected rows.
   * @returns {string[]} in the order they are drawn, each once.
   */
  _tabIdsOf(several) {
    const { TAB, descendantIds } = this._modules.SvalTree;
    const ids = several.flatMap(id => [id, ...descendantIds(this._nodes, id)]);
    return [...new Set(ids)].filter(id => this._nodes[id]?.kind === TAB);
  },

  /**
   * @param {string[]} several The selected rows.
   * @returns {object[]} this window's tabs for {@link _tabIdsOf}.
   */
  _tabsOf(several) {
    return this._tabIdsOf(several)
      .map(id => this._observer.tabFor(id))
      .filter(Boolean);
  },

  /**
   * The addresses of the selected tabs, for Copy Clean Address. A tab this
   * window has not opened yet answers from the tree.
   *
   * @returns {nsIURI[]|null} null when no row is selected beyond the
   *   tab on screen.
   */
  selectedAddresses() {
    const several = this.selection.chosen();
    if (!several || !this._observer) {
      return null;
    }
    return this._tabIdsOf(several)
      .map(
        id =>
          this._observer.tabFor(id)?.linkedBrowser.currentURI ??
          URL.parse(this._nodes[id].content?.url ?? "")?.URI
      )
      .filter(uri => uri?.spec);
  },

  /**
   * Archive Tab on a tab's menu (archive controls spec §6): the tabs go to
   * the Archive at once, as one write, a pane with its whole split. Each
   * window takes out its tabs for them once the pass the Archive asks for
   * has run (`SvalTabObserver.closeOrphanTabs`).
   *
   * The pages are asked first ({@link _pagesLetGo}), a pane's whole split
   * with it, and Stay on Page archives nothing. This window's tabs for what
   * went then leave with no second question.
   *
   * @param {string[]} ids Tabs' node ids.
   * @returns {Promise<void>}
   */
  async _archive(ids) {
    const { isPane } = this._modules.SvalPanelModel;
    const taken = ids.map(id =>
      isPane(this._nodes, id) ? this._nodes[id].placement.parent : id
    );
    if (!(await this._pagesLetGo(taken))) {
      return;
    }
    const swept = await this._modules.SvalArchive.instance.archiveNow(ids);
    this._observer?.releaseAsked(swept.tabs);
    await this.refresh();
  },

  /**
   * Never Archive on a tab's menu (archive controls spec §5): sets the mark
   * on every tab of `ids`, or clears it on all of them.
   *
   * @param {string[]} ids Tabs' node ids.
   * @param {boolean} on Whether to set the mark.
   * @returns {Promise<void>}
   */
  async _setNeverArchive(ids, on) {
    await this._modules.SvalArchive.instance.setNeverArchive(ids, on);
    await this.refresh();
  },

  /**
   * @param {string[]} ids Selected rows.
   * @returns {boolean} whether Close can close them: every one is a tab.
   */
  _closesSelection(ids) {
    const { TAB } = this._modules.SvalTree;
    return ids.every(id => this._nodes[id]?.kind === TAB);
  },

  /**
   * "New Group with Selection" (spec §10.5): a new group in the first
   * selected row's place, holding every selected row in its order, asked for
   * and made as a drop of one row onto another makes one ({@link _merge}).
   *
   * @param {object} row The row the menu was opened on.
   * @returns {Promise<boolean>|undefined}
   */
  _groupSelection(row) {
    const several = this.selection.around(row);
    return several
      ? this._newGroupWith(this.selection.roots(several))
      : undefined;
  },

  /**
   * Makes a new group in the place of the first of `ids`, holding all of
   * them: "New Group with Selection", and "Move to Group"'s "New Group…".
   *
   * @param {string[]} ids The nodes the group takes, in the order they are
   *   drawn.
   * @returns {Promise<boolean>|undefined}
   */
  _newGroupWith(ids) {
    const plan = this._modules.SvalPanelModel.groupSelectionTarget(
      this._nodes,
      ids
    );
    return plan ? this._merge(plan) : undefined;
  },

  /**
   * "Delete group": asks whether the group's contents move out of it or go
   * with it, then deletes the group (spec §5.4).
   *
   * An empty group is deleted without asking. The entry already named the
   * act, and there are no contents to ask about.
   *
   * Moving out is the engine's `removeKeepingChildren`: the group's
   * immediate children go to its parent, in their order, at the group's
   * place, and the group is removed, in one call. A refusal leaves the group
   * standing with everything in it, and is logged.
   *
   * @param {string} id A group id.
   */
  async _deleteGroup(id) {
    const { descendantTabCount, descendantGroupCount, deleteGroupText } =
      this._modules.SvalPanelModel;
    const { GROUP, descendantIds } = this._modules.SvalTree;
    if (this._nodes[id]?.kind !== GROUP) {
      return;
    }
    const name = this._nodes[id]?.content?.name || this._untitled(GROUP);
    const text = this._text("panel-undo-deleted-group", { name });
    if (!descendantIds(this._nodes, id).length) {
      await this._deferRemoval(text, [id]);
      return;
    }
    const answer = await this._askDeleteGroup(
      deleteGroupText(
        name,
        descendantTabCount(this._nodes, id),
        descendantGroupCount(this._nodes, id)
      )
    );
    if (answer === "delete") {
      await this._deferRemoval(text, [id]);
      return;
    }
    if (answer === "move") {
      await this._deferRemoval(text, [id], { keepContents: true });
    }
  },

  /**
   * Pin, Pin to This Workspace and Move Group to Favorites on a group: the
   * group becomes a folder in the pins row or at the end of Favorites,
   * holding its groups as folders and its tabs as pins or favorites
   * (`SvalPanelModel.favoritesTreeOf`), and leaves the Workspace as Delete
   * Group takes it, behind the Undo message.
   *
   * The folder is written before the group's row leaves, and the group
   * stays when the folder could not be written. Undo takes the folder back
   * with the group's delete. The two live in separate documents, so the
   * order makes a failure leave a copy in both and never lose the tabs.
   *
   * @param {string} id A group id.
   * @param {"pin"|"pinHere"|"favorites"} where
   */
  async _keepGroup(id, where) {
    const { GROUP } = this._modules.SvalTree;
    const store = this._modules.SvalFavoritesStore.readyInstance;
    if (this._nodes[id]?.kind !== GROUP || !store) {
      return;
    }
    const folder = this._modules.SvalPanelModel.favoritesTreeOf(
      this._nodes,
      id,
      this._untitled(GROUP)
    );
    const save = async () => {
      const entry = await store.insertTree(
        where === "favorites" ? [folder] : [],
        {
          pins: where === "favorites" ? [] : [folder],
          pinScope: where === "pinHere" ? [this._workspace.id] : null,
          answerEntry: true,
        }
      );
      return entry && (() => store.undoChange(entry));
    };
    const text = this._text(
      where === "favorites"
        ? "panel-undo-moved-group-to-favorites"
        : "panel-undo-pinned-group",
      { name: folder.title }
    );
    await this._deferRemoval(text, [id], { save });
  },

  /**
   * "Delete workspace": confirms, then deletes the workspace and everything in
   * it. The confirmation says the tabs go too, and offers no way to keep
   * them: a workspace is a root, with no level above it to move them to
   * (spec §5.4).
   *
   * The window then shows another workspace, by the rule that a window follows
   * the document (spec §10.7). The last workspace is never deleted, because a
   * window with no workspace has nothing to show and no way to make one.
   *
   * @param {string} id A workspace id.
   */
  async _deleteWorkspace(id) {
    const { descendantTabCount, descendantGroupCount, deleteWorkspaceText } =
      this._modules.SvalPanelModel;
    const { WORKSPACE, workspaceIds } = this._modules.SvalTree;
    if (
      this._inMemory ||
      this._nodes[id]?.kind !== WORKSPACE ||
      workspaceIds(this._nodes).length < 2
    ) {
      return;
    }
    const name = this._nodes[id]?.content?.name || this._untitled(WORKSPACE);
    const confirmed = await this._confirmDeleteWorkspace(
      deleteWorkspaceText(
        name,
        descendantTabCount(this._nodes, id),
        descendantGroupCount(this._nodes, id)
      )
    );
    if (confirmed) {
      await this._deferRemoval(
        this._text("panel-undo-deleted-workspace", { name }),
        [id]
      );
    }
  },

  /**
   * Asks the pages open for `ids`, and for everything inside them, whether
   * they may close, before a delete writes anything or hides a tab: a page
   * holding unsaved work shows its leave prompt
   * (`SvalTabBrowser.runBeforeUnloadForTabs`).
   * Every window's tabs are asked, since a Workspace's tabs can be loaded in
   * another window. Stay on Page refuses the whole delete, so a tab is never
   * left open with no node and no row. The tabs then close with no second
   * question (`SvalTabObserver.closeNodes`).
   *
   * @param {string[]} ids Node ids.
   * @returns {Promise<boolean>} whether every page may close.
   */
  async _pagesLetGo(ids) {
    const { SvalTabBrowser, SvalTabs } = this._modules;
    const { descendantIds } = this._modules.SvalTree;
    const going = new Set(
      ids.flatMap(id => [id, ...descendantIds(this._nodes, id)])
    );
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      const tabs = (SvalTabBrowser.of(win)?.tabs ?? []).filter(
        tab => !tab.closing && going.has(SvalTabs.nodeIdOf(tab))
      );
      if (
        tabs.length &&
        (await SvalTabBrowser.of(win).runBeforeUnloadForTabs(tabs))
      ) {
        return false;
      }
    }
    return true;
  },

  /**
   * Deletes `id` and everything inside it at once, with no Undo message: a
   * closed tab, or a split whose panes stay.
   *
   * **The pages are asked first** ({@link _pagesLetGo}), and Stay on Page
   * leaves the document, the rows and the tabs as they were.
   *
   * The delete itself is `_deleteNodes`, which a delete held behind the
   * Undo message makes too.
   *
   * @param {string|string[]} id A node id, or several, removed in one batch.
   * @param {object} [options]
   * @param {boolean} [options.keepContents] Move what is inside `id` out to
   *   its parent, at its place, and remove `id` alone.
   */
  async _removeSubtree(id, { keepContents = false } = {}) {
    await this.undo.commit();
    const { rowIndexIn } = this._modules.SvalPanelModel;
    const { SPLIT, TAB, descendantIds } = this._modules.SvalTree;
    const ids = [id].flat();
    // Every tab event this window has seen is filed first, so a tab just
    // opened inside `id` is among what goes.
    await this._observer?.settled();
    if (!keepContents && !(await this._pagesLetGo(ids))) {
      return;
    }
    const index = rowIndexIn(this._rows, ids[0]);
    const going = keepContents
      ? ids
      : [...ids.flatMap(each => descendantIds(this._nodes, each)), ...ids];

    // Before anything is closed: if these tabs are every tab the window has,
    // the window would close under the awaits below and the rest of this
    // removal would never run: the settings write and the sync pass. A
    // torn-off window showing a one-tab workspace is the ordinary case for
    // that. `SvalTabObserver.keepOneTab` is where the reasoning lives.
    this._observer?.keepOneTab(going);

    try {
      await this._deleteNodes(
        {
          tree: { ids, keepContents, workspace: false },
          going,
          tabs: [],
          closesTabs: ids.every(each =>
            [SPLIT, TAB].includes(this._nodes[each]?.kind)
          ),
        },
        // The tree as it stood before the delete, which is where each closed
        // tab's node sat.
        this._nodes
      );
    } catch (err) {
      if (!keepContents) {
        throw err;
      }
      this._logRefusal(id, err);
      await this.refresh();
      return;
    }
    await this.refresh();
    // Focus lands where the removed row was, so closing several rows by
    // keyboard does not send focus back to the top of the tree each time.
    // It leaves the tree where it is: the tab selected in the closed one's
    // place has already scrolled the tree to its own row.
    if (index >= 0) {
      const landing = this._rows[Math.min(index, this._rows.length - 1)];
      this._focusRow(landing?.id, { preventScroll: true });
    }
  },

  /**
   * Logs a tree edit the engine refused (a move, a split, a group's removal),
   * by the node's id and the engine's message, which names nodes by id alone.
   *
   * @param {string} id The node the user asked to change.
   * @param {Error} err What the mutation threw.
   */
  _logRefusal(id, err) {
    this._modules.SvalLog.warn(
      `the engine refused an edit of ${id}: ${this._modules.describeError(err)}`
    );
  },

  /**
   * Moves a node one step in a direction: Alt with an arrow, or "Move Up" and
   * "Move Down" in the context menu. `SvalPanelModel.moveTarget` turns the
   * direction into the sibling pair `moveNode` orders against, and returns
   * null when there is nowhere to go, in which case nothing happens.
   *
   * @param {string} id A node id.
   * @param {string} command One of moveBefore, moveAfter, moveIn, moveOut.
   * @param {string} [focus] The row that keeps the focus: a pane whose split
   *   moves stays the focused pane.
   */
  async _move(id, command, focus = id) {
    const target = this._modules.SvalPanelModel.moveTarget(
      this._nodes,
      id,
      command
    );
    if (target) {
      await this._applyMove(target, { focus });
    }
  },

  /**
   * Moves every selected row one step in a direction, in one batch: Alt with
   * an arrow on one of them (spec §10.5).
   *
   * @param {string[]} several The selected rows, as `SvalPanelSelection.around`
   *   gives them.
   * @param {string} command One of moveBefore, moveAfter, moveIn, moveOut.
   * @param {string} focus The row that keeps the focus.
   */
  async _moveSelection(several, command, focus) {
    const targets = this._modules.SvalPanelModel.moveTargets(
      this._nodes,
      this.selection.roots(several),
      command
    );
    if (targets.length) {
      await this._applyMove(targets, { focus });
    }
  },

  /**
   * Files a node, or a selection's nodes in their order, inside `parent`, at
   * the place a node lands when nobody named one
   * (`SvalPanelModel.defaultSlot`): "Move to Group" in the context menu.
   *
   * @param {string|string[]} id A node id, or a selection's.
   * @param {string} parent A workspace or group id.
   * @param {string} [focus] The row that keeps the focus, as {@link _move}.
   */
  async _moveInto(id, parent, focus = [id].flat()[0]) {
    const targets = this._modules.SvalPanelModel.moveIntoTargets(
      this._nodes,
      [id].flat(),
      parent
    );
    if (targets.length) {
      await this._applyMove(targets, { focus });
    }
  },

  /**
   * Moves a tab or group, with everything in it, into another workspace
   * (import spec §6). It lands where a moved node lands when nobody named a
   * place (`SvalPanelModel.defaultSlot`). The window stays on its workspace,
   * so any of the moved tabs this window holds leave it, kept in the
   * document, as a switch releases a workspace's tabs; they
   * materialise wherever the other workspace is shown, and one the release
   * kept loaded moves to the window showing it (`SvalWindowWorkspace.takeKeptTabs`).
   *
   * A move into an agent's workspace hands what moves to the agent
   * (agent-control spec §5.4): the tree's agent mark makes it the agent's
   * for every check (`SvalAgentTabRegistry`), once the user has agreed.
   *
   * A selection moves in one batch, in its order, after one question
   * (spec §10.5).
   *
   * @param {string|string[]} id A tab or group id, or a selection's nodes.
   * @param {string} workspaceId The workspace to move it to, or the empty
   *   string to make a new one first, as "New workspace…" does.
   * @param {object} [options]
   * @param {string} [options.name] What the new workspace's dialog starts
   *   with.
   */
  async moveToWorkspace(id, workspaceId, { name = "" } = {}) {
    if (this._inMemory) {
      return;
    }
    const { moveIntoTargets } = this._modules.SvalPanelModel;
    const { WORKSPACE } = this._modules.SvalTree;
    const ids = [id].flat();
    let targets;
    let first = [];
    let handOver = null;
    let made = null;
    let destination = null;
    if (workspaceId) {
      const agent = this._modules.SvalPanelModel.agentLabelOf(
        this._nodes,
        workspaceId
      );
      if (agent !== null) {
        handOver = await this._confirmHandToAgent(ids, workspaceId, agent);
      }
      const ok = handOver
        ? handOver.ok
        : await this.confirmJarCrossing(ids, workspaceId);
      if (!ok) {
        return;
      }
      targets = moveIntoTargets(this._nodes, ids, workspaceId);
    } else {
      made = await this._promptForNewWorkspace({ name });
      if (made === null) {
        return;
      }
      if (!(await this.confirmJarCrossing(ids, null, made))) {
        return;
      }
      // Made in the batch that moves the node into it, so no device is sent
      // an empty workspace and a refused move leaves none behind.
      destination = crypto.randomUUID();
      first = [
        {
          kind: "addWorkspace",
          name: made.name,
          isolated: made.isolated,
          id: destination,
        },
        ...this._chosenAppearanceOps(destination, made),
      ];
      targets = moveIntoTargets(
        { ...this._nodes, [destination]: { kind: WORKSPACE } },
        ids,
        destination
      );
    }
    // Every moving tab is marked before the move makes it the agent's,
    // whichever window holds it and whether or not it stays loaded: one that
    // comes back at its address alone has no earlier entries to keep.
    if (handOver && !handOver.history) {
      for (const nodeId of handOver.tabs) {
        this._modules.SvalAgentControl.markUserHistory(nodeId);
      }
      first = [...first, ...this._trailClears(handOver.tabs)];
    }
    if (!targets.length || !(await this._applyMove(targets, { first }))) {
      return;
    }
    if (destination) {
      this._keepDesktopStart(destination, made.desktopStart);
    }
    if (first.length) {
      // `_applyMove` opens only a parent the panel already knew of.
      this._settings.setCollapsed(targets[0].newParent, false);
      this.render();
    }
    await this.releaseTabsElsewhere();
    if (handOver && !handOver.history) {
      // The release kept each tab's page state, Back list and all, and the
      // agent's window would make the tab again from it. Dropped once the
      // release is done, so the tab arrives at its address alone, as its
      // cleared trail says.
      this._modules.SvalSessionStore.forgetPages(handOver.tabs);
    }
    // What stayed loaded goes to the window that shows its workspace now.
    const shownBy =
      workspaceId && this._workspace.shownElsewhere().get(workspaceId);
    if (shownBy) {
      await this._modules.SvalWindowWorkspace.of(shownBy).takeKeptTabs();
    }
  },

  /**
   * Lets go of every tab in this window whose node is no longer in the
   * workspace the window shows. If the selected tab is among them, the window
   * first shows what closing it would show (`_findTabToBlurTo`), a pin's page
   * included, for the reasons `SvalWindowWorkspace.handOver` gives.
   *
   * @returns {Promise<void>}
   */
  async releaseTabsElsewhere() {
    const observer = this._observer;
    const current = this._workspace.id;
    if (!observer || !current) {
      return;
    }
    const { descendantIds } = this._modules.SvalTree;
    const keep = [current, ...descendantIds(this._nodes, current)];
    const model = this._modules.SvalTabBrowser.of(window);
    const leaving = model.tabs.filter(tab => {
      const id = observer.nodeIdFor(tab);
      return id && !keep.includes(id);
    });
    if (leaving.includes(model.selectedTab)) {
      const next = model._findTabToBlurTo(model.selectedTab, leaving);
      if (next) {
        model.selectedTab = next;
      } else {
        observer.openUnfiledTab();
      }
    }
    await observer.releaseTabsOutside(keep, { hold: false });
  },

  /**
   * Makes one move, from whichever route asked for it: a key, the menu, or a
   * drop.
   *
   * **The engine decides whether the move is allowed**, not this method.
   * `tree::move_node` refuses an absent parent, a tab as parent and a move
   * that would cycle, with the document unchanged, and that refusal arrives
   * here as a throw. So nothing device-local is written until the mutation has
   * come back, and a refusal redraws from the engine's tree.
   *
   * A selection's moves are one batch, applied in order, so they land
   * together or not at all.
   *
   * @param {object|object[]} target `{ id, newParent, before, after }`, or
   *   several.
   * @param {object} [options]
   * @param {boolean} [options.flash] Whether to flash the row where it lands,
   *   which a drop wants: the pointer has already let go, and the row can
   *   land some distance from where it was picked up.
   * @param {object[]} [options.first] Operations that make what the move
   *   needs, such as the workspace it goes into, applied in one batch with
   *   it so the two land together or not at all.
   * @param {string|null} [options.focus] The row that takes the focus after,
   *   when it is not the moved node's own.
   * @returns {Promise<boolean>} whether the move happened.
   */
  async _applyMove(target, { flash = false, first = [], focus = null } = {}) {
    const { moveOps } = this._modules.SvalPanelModel;
    const { isWithin } = this._modules.SvalTree;
    const targets = [target].flat();
    const { id } = targets[0];
    // A tree in memory holds the workspace of every window on it; a move
    // never leaves this one.
    if (
      this._inMemory &&
      targets.some(
        each => !isWithin(this._nodes, each.newParent, this._workspace.id)
      )
    ) {
      return false;
    }
    const reparented = targets.filter(
      each =>
        each.newParent !== (this._nodes[each.id]?.placement?.parent ?? null)
    );
    const ops = [...first, ...moveOps(this._nodes, targets)];
    try {
      await this._engine.mutate(
        ops.length > 1
          ? { kind: "batch", ops, now: this._modules.SvalClock.now() }
          : { ...ops[0], now: this._modules.SvalClock.now() }
      );
    } catch (err) {
      // The move did not happen (the engine leaves the document byte-for-byte
      // unchanged when it refuses), so the panel must not act as though it
      // did. `refresh` draws from the engine's tree, which is the one place
      // that knows, and the collapse below is not written at all: a parent
      // opened for a node that never arrived in it is this method's own
      // optimism showing on screen. The panel never plans a move the engine
      // refuses, so a refusal means its picture was stale; the redraw is the
      // answer and nothing is said (spec §5.2, §10.7).
      this._logRefusal(id, err);
      await this.refresh();
      this._focusRow(focus ?? id);
      return false;
    }
    // A node moved into a collapsed parent would vanish from the panel, and
    // a move whose result cannot be seen is indistinguishable from a
    // deletion. After the mutation, so a refused move opens nothing.
    for (const parent of new Set(reparented.map(each => each.newParent))) {
      this._expandTo(parent);
    }
    await this.refresh();
    this._focusRow(focus ?? id);
    if (flash) {
      for (const each of targets) {
        this._flashRow(each.id);
      }
    }
    return true;
  },

  /**
   * Opens `id` and every container above it, so whatever is inside `id` is
   * drawn. "Move to Group" can name a group under a collapsed one, and
   * opening only the group itself would still leave the node out of sight.
   *
   * @param {string} id A workspace or group id.
   */
  _expandTo(id) {
    const { ancestorIds } = this._modules.SvalTree;
    const chain =
      id in this._nodes ? [id, ...ancestorIds(this._nodes, id)] : [];
    for (const container of chain) {
      this._settings.setCollapsed(container, false);
    }
  },

  /**
   * Makes a new group holding two nodes: a tab dropped on a tab, or a group
   * dropped on a group.
   *
   * **The group is asked for before anything is written**, in the dialog
   * "New group" uses, and cancelling it is how the user changes their mind:
   * Sval never names a group itself (`_promptForName`), so the dialog is
   * unavoidable, and putting it first means a cancel leaves the document
   * as it was rather than undoing something already done.
   *
   * The group is made in one batch: create it, give it its look, put it
   * where the target was, move the target in, move the dragged node in after
   * it. The engine applies a batch whole or not at all, so no device is ever
   * sent a half-built group, and a refusal leaves the tree as it was.
   *
   * A selection's group is made the same way, from
   * `SvalPanelModel.groupSelectionTarget`, with every selected node moved in
   * in its order.
   *
   * @param {object} plan `SvalPanelModel.mergeTarget`'s answer, or
   *   `groupSelectionTarget`'s with its `members`.
   * @returns {Promise<boolean>} whether the group was made.
   */
  async _merge(plan) {
    const members = plan.members ?? [plan.target, plan.id];
    const focus = plan.id ?? members[0];
    this.drag.holdMerge(plan);
    let made;
    try {
      made = await this._promptForNewGroup();
    } finally {
      this.drag.holdMerge(null);
    }
    if (made === null) {
      return false;
    }

    const group = crypto.randomUUID();
    try {
      await this._engine.mutate({
        kind: "batch",
        ops: this._modules.SvalPanelModel.newGroupOps(this._nodes, plan, {
          id: group,
          name: made.name,
          lookOps: this._chosenAppearanceOps(group, made),
        }),
        now: this._modules.SvalClock.now(),
      });
    } catch (err) {
      this._logRefusal(focus, err);
      await this.refresh();
      this._focusRow(focus);
      return false;
    }

    this._settings.setCollapsed(group, false);
    this._expandTo(plan.parent);
    await this.refresh();
    this._focusRow(focus);
    // Every row flashes: the group took the first one's place, and the
    // others may have come from anywhere.
    for (const id of members) {
      this._flashRow(id);
    }
    return true;
  },

  /**
   * Asks for a name.
   *
   * Every name that reaches a Sval document comes through this one call, and
   * it only ever returns what the user typed. **An empty answer is a refusal,
   * and nothing is substituted for it**: a prefilled field that a user
   * confirms without reading writes Sval's words into their data on every
   * device they own.
   *
   * @param {string} title
   * @param {string|null} body A sentence under the title, or null for none.
   * @param {string} [initial] What the field starts with. Only ever a value
   *   the document already holds (a rename starts from the current name),
   *   never a placeholder the panel drew or a label Sval chose.
   * @returns {Promise<string|null>} the name, or null if the user cancelled
   *   or left the field empty.
   */
  async _promptForName(title, body, initial = "") {
    const { openSvalDialog, SvalPanelModel } = this._modules;
    const answer = await openSvalDialog(window, {
      icon: "pencil",
      title,
      body,
      field: { label: this._text("panel-name-field"), value: initial },
      primary: this._text("panel-rename-confirm"),
    });
    return SvalPanelModel.chosenName(answer.ok, answer.value);
  },

  /**
   * Isolates workspace `id` or stops isolating it (isolated workspaces spec
   * §5), once the user has agreed to what it costs. Every tab of the
   * workspace reopens in its new jar, which `_keepJar` does on the refresh
   * this change causes, here and on every other device.
   *
   * @param {string} id A workspace id.
   * @param {boolean} isolated What to make it.
   */
  async _setIsolation(id, isolated) {
    const { isolationText } = this._modules.SvalPanelModel;
    const { WORKSPACE } = this._modules.SvalTree;
    if (this._inMemory || this._nodes[id]?.kind !== WORKSPACE) {
      return;
    }
    if (
      this._modules.SvalWorkspaceJar.isIsolated(this._nodes, id) === isolated
    ) {
      return;
    }
    const { title, body, primary, tone } = isolationText(
      this._nodes[id]?.content?.name || this._untitled(WORKSPACE),
      isolated
    );
    const answer = await this._modules.openSvalDialog(window, {
      title,
      body,
      primary,
      tone,
    });
    if (!answer.ok) {
      return;
    }
    await this._engine.mutate({
      kind: "setIsolation",
      id,
      isolated,
      now: this._modules.SvalClock.now(),
    });
    // An agent paired with the workspace keeps the user's latest choice, for
    // the workspace made for it if this one is deleted.
    await this._modules.SvalAgents.store?.setIsolated(id, isolated);
    await this.refresh();
  },

  /**
   * Gives tab `id` a cookie jar of its own, with the sign-ins on its site
   * moved or copied there as the user chooses, or takes it back into its
   * Workspace's (isolated tabs spec §2, §4) once the user has agreed to
   * lose the tab's own sign-ins. The write goes first: the tab reloads in
   * its new jar from the refresh it causes, here and on every other device
   * (`keepTabsInJar`), and a jar no tab names any more goes with its data
   * at the pass after (`SvalWorkspaceJar.prune`). The sign-ins go into the
   * new jar between the two, once the tree holds the tab isolated, so the
   * jar is made from a read that names it and holds them as the tab
   * reloads.
   *
   * @param {string} id A tab's id.
   * @param {boolean} isolated What to make it.
   */
  async _setTabIsolation(id, isolated) {
    const { TAB } = this._modules.SvalTree;
    const { SvalPanelModel, SvalWorkspaceJar } = this._modules;
    const settled = () =>
      this._inMemory ||
      this._nodes[id]?.kind !== TAB ||
      SvalWorkspaceJar.isIsolated(this._nodes, id) === isolated;
    if (settled()) {
      return;
    }
    const tab = this._observer?.tabFor(id) ?? null;
    const site = isolated ? this._modules.siteOf(this._tabUrl(id, tab)) : null;
    const answer = await this._modules.openSvalDialog(
      window,
      isolated
        ? { ...SvalPanelModel.isolateTabText(site), state: "isolate-tab" }
        : { ...SvalPanelModel.shareTabText(), state: "stop-isolating-tab" }
    );
    // The tab may have closed, or changed on another device, while the
    // dialog was up.
    if (!answer.ok || settled()) {
      return;
    }
    // The jar the sign-ins are in: the one the tab's page uses.
    const from =
      tab?.userContextId ??
      SvalWorkspaceJar.userContextIdFor(this._nodes, this._workspace.id);
    await this._engine.mutate({
      kind: "setIsolation",
      id,
      isolated,
      now: this._modules.SvalClock.now(),
    });
    const { move, signedOut } = SvalPanelModel.ISOLATE_SIGN_INS;
    if (site && answer.choice && answer.choice !== signedOut) {
      this._modules.SvalIsolatedTabs.carrySignIns(
        from,
        SvalWorkspaceJar.tabJar(id),
        { site, move: answer.choice === move }
      );
    }
    await this.refresh();
  },

  /**
   * The address tab `id` shows: its tab's own, which the node's follows a
   * moment behind, or the node's.
   *
   * @param {string} id A tab's id.
   * @param {object|null} tab Its Firefox tab, when this window holds one.
   * @returns {string}
   */
  _tabUrl(id, tab) {
    const { SvalFirefox } = this._modules;
    if (tab && !tab.closing) {
      return SvalFirefox.isLazy(tab)
        ? (SvalFirefox.lazyUrl(tab) ?? this._nodes[id]?.content?.url ?? "")
        : tab.linkedBrowser.currentURI.spec;
    }
    return this._nodes[id]?.content?.url ?? "";
  },

  /**
   * Asks before a move takes a tab or group into a workspace with another
   * cookie jar (isolated workspaces spec §6): it opens there fresh, and may
   * have to sign in again. Moves between workspaces sharing a jar ask
   * nothing.
   *
   * @param {string|string[]} id The tab or group moving, or a selection's
   *   nodes, asked about once.
   * @param {string|null} destination The workspace it moves to, or null for
   *   the workspace `made` describes, about to be made.
   * @param {{name: string, isolated: boolean}|null} [made] That new
   *   workspace.
   * @param {string} [source] The workspace it moves from.
   * @param {object} [nodes] The tree to read them in, when the caller's read
   *   is newer than the panel's.
   * @returns {Promise<boolean>} whether to go ahead.
   */
  async confirmJarCrossing(
    id,
    destination,
    made,
    source = this._workspace.id,
    nodes = this._nodes
  ) {
    const { moveAcrossJarsText } = this._modules.SvalPanelModel;
    const { WORKSPACE } = this._modules.SvalTree;
    // An isolated tab keeps its own jar in any Workspace.
    const crossing = this._tabsMoving(nodes, id).filter(
      tab => !this._modules.SvalWorkspaceJar.isIsolated(nodes, tab)
    );
    if (
      !crossing.length ||
      !this._crossesJar(nodes, source, destination, made)
    ) {
      return true;
    }
    const name = destination
      ? nodes[destination]?.content?.name || this._untitled(WORKSPACE)
      : made.name;
    const { isIsolated } = this._modules.SvalWorkspaceJar;
    const { title, body, primary } = moveAcrossJarsText(name, crossing.length, {
      into: destination ? isIsolated(nodes, destination) : !!made?.isolated,
      from: isIsolated(nodes, source),
    });
    const answer = await this._modules.openSvalDialog(window, {
      title,
      body,
      primary,
    });
    return answer.ok;
  },

  /**
   * Whether a move from workspace `source` into `destination`, or into the
   * workspace `made` describes, takes tabs into another cookie jar. Two
   * different workspaces share a jar only when neither is isolated.
   *
   * @param {object} nodes
   * @param {string} source
   * @param {string|null} destination
   * @param {{isolated: boolean}|null} [made]
   * @returns {boolean}
   */
  _crossesJar(nodes, source, destination, made = null) {
    const { isIsolated } = this._modules.SvalWorkspaceJar;
    return (
      isIsolated(nodes, source) ||
      (destination ? isIsolated(nodes, destination) : !!made?.isolated)
    );
  },

  /**
   * @param {object} nodes
   * @param {string|string[]} id A tab or group, or a selection's nodes.
   * @returns {string[]} the tab nodes a move of `id` moves, each once.
   */
  _tabsMoving(nodes, id) {
    const { outermostIds } = this._modules.SvalPanelModel;
    const { TAB, descendantIds } = this._modules.SvalTree;
    return outermostIds(nodes, [id].flat())
      .flatMap(each => [each, ...descendantIds(nodes, each)])
      .filter(each => nodes[each]?.kind === TAB);
  },

  /**
   * The writes that empty the Back and Forward pages of `tabs`' nodes. A tab
   * handed to an agent without the user's history comes back at its node's
   * address alone, and a node's pages would restore that history.
   *
   * @param {string[]} tabs Tab node ids.
   * @returns {object[]} `setContent` ops, one per node with pages.
   */
  _trailClears(tabs) {
    const { trailOfNode } = this._modules.SvalTree;
    const ops = [];
    for (const id of tabs) {
      const node = this._nodes[id];
      const trail = node && trailOfNode(node);
      if (!trail || (!trail.back.length && !trail.forward.length)) {
        continue;
      }
      const { name = "", url, icon = null, local = false } = node.content;
      ops.push({
        kind: "setContent",
        id,
        name,
        url,
        icon,
        local,
        back: [],
        forward: [],
      });
    }
    return ops;
  },

  /**
   * Asks before a move hands a tab or group to an agent, by taking it into
   * the agent's workspace (agent-control spec §5.4). The one question also
   * says what the move does to its sign-ins, so a move across jars asks
   * nothing more ({@link confirmJarCrossing}).
   *
   * It offers to include the tabs' history only when a tab would take some
   * along: one within one jar, in any window, that a release keeps loaded
   * (`SvalFirefox.mustStayLoaded`, read after a flush, as the release reads
   * it). Any other tab comes back at its node's address alone.
   *
   * A selection is asked about once, for every tab in it (spec §10.5).
   *
   * @param {string|string[]} id The tab or group moving, or a selection's
   *   nodes.
   * @param {string} destination The agent's workspace.
   * @param {string} agent The agent's label.
   * @returns {Promise<{ok: boolean, history: boolean, tabs: string[]}>}
   *   whether to go ahead, whether the user chose to include the history,
   *   and the tab nodes that move. A tick of the notes' checkbox is
   *   recorded here, before the move, so the agent is not asked about
   *   notes the user just let it read (markup spec §6.3).
   */
  async _confirmHandToAgent(id, destination, agent) {
    const nodes = this._nodes;
    const { isIsolated } = this._modules.SvalWorkspaceJar;
    const tabs = this._tabsMoving(nodes, id);
    let signIns = "kept";
    if (isIsolated(nodes, destination)) {
      signIns = "separate";
    } else if (this._crossesJar(nodes, this._workspace.id, destination)) {
      signIns = "shared";
    }
    let history = false;
    const held = [];
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      for (const n of tabs) {
        const tab = win.SvalPanel?.observer?.tabFor(n);
        if (tab) {
          held.push([win, tab]);
        }
      }
    }
    // Only an agent paired with this device has a policy to record in.
    const store = this._modules.SvalAgents.store;
    const paired = store?.agentOfWorkspace(destination) ?? null;
    const notes = paired
      ? this._modules.notesInTabs(held.map(([, tab]) => tab.linkedBrowser))
      : { count: 0, sites: [] };
    if (signIns === "kept") {
      const { SvalFirefox } = this._modules;
      for (const [win, tab] of held) {
        if (SvalFirefox.isLazy(tab)) {
          continue;
        }
        await SvalFirefox.flushState(win, tab);
        if (
          SvalFirefox.mustStayLoaded(tab) &&
          tab.linkedBrowser.browsingContext?.sessionHistory?.count > 1
        ) {
          history = true;
          break;
        }
      }
    }
    const answer = await this._modules.openSvalDialog(
      window,
      this._modules.SvalPanelModel.handToAgentText(
        agent,
        tabs.length,
        signIns,
        history,
        notes.count
      )
    );
    if (answer.ok && notes.count && answer.checked?.notes) {
      await store.allowMarkupOn(paired.agentId, notes.sites);
    }
    return {
      ok: answer.ok,
      history: history && !!answer.checked?.history,
      tabs,
    };
  },

  /**
   * Asks whether to delete a workspace. Cancel has focus, because what it
   * guards takes every tab in the workspace with it.
   *
   * @param {{title: string, body: string}} text
   *   {@link SvalPanelModel.deleteWorkspaceText}'s result.
   * @returns {Promise<boolean>} whether the user chose to delete.
   */
  async _confirmDeleteWorkspace({ title, body }) {
    const answer = await this._modules.openSvalDialog(window, {
      icon: "trash",
      tone: "danger",
      title,
      body,
      primary: this._text("panel-delete-workspace-confirm"),
    });
    return answer.ok;
  },

  /**
   * Asks what "Delete group" does with the group's contents. Either answer
   * can be undone from the Undo message, so the question is not drawn as a
   * warning. Cancel has focus, and Escape answers it, so no key press
   * deletes anything unasked.
   *
   * @param {{title: string, body: string, keep: string, remove: string}} text
   *   {@link SvalPanelModel.deleteGroupText}'s result.
   * @returns {Promise<string|null>} `"move"`, `"delete"`, or null for cancel.
   */
  async _askDeleteGroup({ title, body, keep, remove }) {
    const answer = await this._modules.openSvalDialog(window, {
      icon: "trash",
      focus: "cancel",
      title,
      body,
      extra: keep,
      primary: remove,
    });
    if (answer.ok) {
      return "delete";
    }
    return answer.extra ? "move" : null;
  },
});
