/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The window wearing the workspace it shows: the accent and tint of its
 * colour, an agent's marking, and the workspace's name in the window title.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

Object.assign(SvalPanel, {
  /** Every custom property `applyAccent` sets under its prefix, "" the prefix itself. */
  _accentMembers: [
    "",
    "invert",
    "h",
    "bh",
    "bc",
    "bd",
    "bdd",
    "bdir",
    "cup",
    "cdown",
    "lmin",
    "lmax",
    "text",
    "muted",
    "fill",
    "fill-hover",
    "fill-selected",
    "backing",
  ],

  /**
   * Sets the colour of the outline around a coloured group's box, the one
   * its folder and rail are drawn in, or takes it off.
   *
   * @param {Element} box
   * @param {string|object|null} color A group colour, already filtered.
   */
  paintEdge(box, color) {
    const { SvalColor } = this._modules;
    let set = {};
    if (SvalColor.hasOwnLightness(color)) {
      const { mark } = SvalColor.ownBlock(color, this._moreContrast());
      set = { "--sval-edge": mark, "--sval-edge-invert": mark };
    } else if (color) {
      set = SvalColor.groupProperties(color, "--sval-edge");
    }
    for (const name of ["--sval-edge", "--sval-edge-invert"]) {
      if (name in set) {
        box.style.setProperty(name, set[name]);
      } else {
        box.style.removeProperty(name);
      }
    }
  },

  /**
   * The Workspace colour the window wears ({@link _applyWindowTint}), or
   * null: Sval's dialogs over the window solve their card from it
   * (`SvalDialogBox.fitFrame`).
   *
   * @type {string|object|null}
   */
  windowColor: null,

  /** What the window's title was last prefaced from (`_applyWindowTitle`). */
  _titleArgs: null,

  /**
   * The workspace, colour and transparency {@link _renderSwitcher} last
   * announced on `WINDOW_WORKSPACE_TOPIC`, so a redraw that changes none
   * stays quiet.
   */
  _shownWorkspace: null,

  /**
   * The colour and transparency the window shows: the Edit dialog's choice
   * while it is open, else the workspace's own ({@link _renderSwitcher}).
   */
  _shownLook: null,

  /**
   * The colour and transparency workspace `id` is drawn in: for the one this
   * window shows, what the window shows, the Edit dialog's choice included,
   * so its home page follows each choice as the window does; for another,
   * its own.
   *
   * @param {string|null} id A workspace id.
   * @returns {{color: string|object|null, transparency: number}}
   */
  shownLookOf(id) {
    if (id && id === this._workspace.id && this._shownLook) {
      return this._shownLook;
    }
    return {
      color: this.workspaceWindowColor(id),
      transparency: this.workspaceTransparency(id),
    };
  },

  /**
   * Paints `element`'s accent from a group colour, or clears it: the
   * colour's ink on light and dark surfaces, which `sval-panel.css` picks
   * between with `light-dark()`, its block members, from which
   * `sval-panel.css` draws a group's block, how far the block may step off
   * this window (`SvalColor.groupBounds`), and the text solved on that block
   * (`SvalColor.groupInk`).
   *
   * A colour of its own lightness (`SvalColor.ownBlock`) gives its fills at
   * rest, hovered and selected instead, its text solved on them, and its
   * rail's and folder's ink as both of its marks, since it is drawn the same
   * on any window. Its `-backing`, and `data-sval-backed` on the element
   * for its own accent, put the text on a solid backing where no one ink
   * reads across the block. A two-colour fill is one layer sized to
   * `--sval-gradient-h` and moved up by `--sval-gradient-y`, which the
   * panel sets to the whole block's height and the element's place in it,
   * so the rows draw one gradient between them ({@link _placeGradients}).
   * Every other colour sets its fills `initial`, so
   * a card never takes the fill of the row it is drawn in.
   *
   * `data-sval-color` is what the stylesheet keys on: the preset's name, or
   * `custom`. A node with no colour, or one this build cannot draw (which
   * `SvalColor.colorOf` has already turned into null), draws with no accent.
   *
   * @param {Element} element
   * @param {string|object|null} color A group colour, already filtered.
   * @param {string} [prefix] The custom-property family to set: the row's own
   *   accent, or `--sval-base` for the outermost colour a nested group sits in.
   * @param {{l: number, surfaceDark: boolean, dir: number}} [on] The window
   *   the block sits on; this one when absent.
   */
  applyAccent(element, color, prefix = "--sval-accent", on = null) {
    const { SvalColor } = this._modules;
    const more = this._moreContrast();
    let set = {
      [`${prefix}-fill`]: "initial",
      [`${prefix}-fill-hover`]: "initial",
      [`${prefix}-fill-selected`]: "initial",
    };
    let backed = false;
    if (SvalColor.hasOwnLightness(color)) {
      const block = SvalColor.ownBlock(color, more);
      backed = block.backed;
      const layer = color.to
        ? " 0 calc(-1 * var(--sval-gradient-y, 0px)) / 100% var(--sval-gradient-h, 100%) no-repeat"
        : "";
      set = {
        [prefix]: block.mark,
        [`${prefix}-invert`]: block.mark,
        [`${prefix}-text`]: block.text,
        [`${prefix}-muted`]: block.muted,
        [`${prefix}-fill`]: block.rest + layer,
        [`${prefix}-fill-hover`]: block.hover + layer,
        [`${prefix}-fill-selected`]: block.selected + layer,
        ...(block.backing ? { [`${prefix}-backing`]: block.backing } : {}),
      };
    } else if (color) {
      const surface = on ?? this.windowBlockSurface();
      const { text, muted } = SvalColor.groupInk(color, surface, more);
      set = {
        ...set,
        ...SvalColor.groupProperties(color, prefix),
        ...SvalColor.groupBoundProperties(color, surface, more, prefix),
        [`${prefix}-text`]: text,
        [`${prefix}-muted`]: muted,
      };
    }
    for (const member of this._accentMembers) {
      const name = member ? `${prefix}-${member}` : prefix;
      if (name in set) {
        element.style.setProperty(name, set[name]);
      } else {
        element.style.removeProperty(name);
      }
    }
    if (prefix !== "--sval-accent") {
      return;
    }
    element.toggleAttribute("data-sval-backed", backed);
    if (color) {
      element.setAttribute(
        "data-sval-color",
        SvalColor.isPreset(color) ? color : "custom"
      );
    } else {
      element.removeAttribute("data-sval-color");
    }
  },

  /**
   * The colour a workspace marks its window with: its own, filtered, or none
   * for an agent's. An agent's workspace wears the agent's hue, never a colour
   * of its own: colours are how the user marks their own places, and an
   * agent's must not pass for one (agent-control spec §6).
   *
   * @param {string|null} id A workspace id.
   * @returns {string|object|null} a Workspace colour.
   */
  workspaceColor(id) {
    const { agentLabelOf } = this._modules.SvalPanelModel;
    const { appearanceOf } = this._modules.SvalTree;
    if (!id || agentLabelOf(this._nodes, id, this.switcher.devices())) {
      return null;
    }
    return this._modules.SvalColor.colorOf(
      appearanceOf(this._nodes, id).color,
      "workspace"
    );
  },

  /**
   * The colour workspace `id`'s window is drawn in on this device: its own
   * ({@link workspaceColor}), or with the desktop's theme on, from the
   * theme's background to its own (`SvalDesktopTheme.windowColor`). None
   * for an agent's, which wears the agent's hue, and none in a private
   * window, which wears Sval's private colours ({@link windowLookOf}).
   *
   * @param {string|null} id A workspace id.
   * @returns {string|object|null}
   */
  workspaceWindowColor(id) {
    const { agentLabelOf } = this._modules.SvalPanelModel;
    if (
      !id ||
      this._modules.PrivateBrowsingUtils.isWindowPrivate(window) ||
      agentLabelOf(this._nodes, id, this.switcher.devices())
    ) {
      return null;
    }
    return this._modules.SvalDesktopTheme.windowColor(
      this.workspaceColor(id),
      this._settings.desktopStart(id)
    );
  },

  /**
   * How see-through a workspace asks its window to be, as stored or Sval's
   * default when it holds none (`SvalColor.transparencyOf`), with no colour
   * too, since no colour is Sval's own (`SvalColor.windowLook`): 0 for an
   * agent's, which wears the agent's hue ({@link workspaceColor}).
   *
   * @param {string|null} id A workspace id.
   * @returns {number}
   */
  workspaceTransparency(id) {
    const { agentLabelOf } = this._modules.SvalPanelModel;
    const { appearanceOf } = this._modules.SvalTree;
    if (!id || agentLabelOf(this._nodes, id, this.switcher.devices())) {
      return 0;
    }
    return this._modules.SvalColor.transparencyOf(
      appearanceOf(this._nodes, id).transparency
    );
  },

  /**
   * The colour a Workspace colour's window is in this appearance, opaque, as
   * a tile or a dot that stands for the Workspace.
   *
   * @param {string|object} color A Workspace colour, already filtered.
   * @returns {string} a CSS colour, or a CSS gradient for a colour that runs
   *   to a second one.
   */
  workspaceSwatch(color) {
    return this._modules.SvalColor.swatchOf(color, "workspace", {
      scheme: this._scheme(),
      more: this._moreContrast(),
    });
  },

  /** @returns {"dark"|"light"} the system appearance this window follows. */
  _scheme() {
    return window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light";
  },

  /** @returns {boolean} whether this window asks for more contrast. */
  _moreContrast() {
    return window.matchMedia("(prefers-contrast: more)").matches;
  },

  /**
   * The material this window shows what is behind it through, or null for
   * a window that draws its colour solid (`SvalTransparency`).
   *
   * @returns {"hud"|"acrylic"|"blur"|null}
   */
  seeThrough() {
    return this._modules.windowMaterial(window);
  },

  /**
   * The window's look in the current appearance for `color` at
   * `transparency` (`SvalColor.windowLook`), with the colours an
   * extension's theme gives the window laid over it
   * ({@link extensionTheme}), or null for none. A private window has none:
   * it wears Sval's private colours (`sval-header.css`) whatever its
   * Workspace's colour and transparency.
   *
   * @param {string|object|null} color
   * @param {number} [transparency]
   * @returns {object|null}
   */
  windowLookOf(color, transparency = 0) {
    return this._lookOf(color, transparency).look;
  },

  /**
   * What {@link windowLookOf} answers, with the colour the look is drawn
   * from, which is the extension's frame where its theme sets one, and the
   * properties the theme lays over a window that keeps its palette
   * (`SvalColor.extensionLook`).
   *
   * @param {string|object|null} color
   * @param {number} transparency
   * @returns {{look: object|null, color: string|object|null,
   *   properties: object}}
   */
  _lookOf(color, transparency) {
    const { SvalColor } = this._modules;
    if (this._modules.PrivateBrowsingUtils.isWindowPrivate(window)) {
      return { look: null, color: null, properties: {} };
    }
    const context = {
      scheme: this._scheme(),
      more: this._moreContrast(),
      seeThrough: this.seeThrough(),
    };
    const theme = this.extensionTheme();
    const frame = theme?.colors.frame;
    const base = frame ? { rgb: frame.rgb } : color;
    const look = SvalColor.windowLook({ color: base, transparency }, context);
    // A window in the desktop theme's background alone takes the theme's
    // text and accent as an extension's theme would give them.
    const laying = theme
      ? theme.colors
      : this._modules.SvalDesktopTheme.lookColors(color);
    if (!laying) {
      return { look, color: look ? base : null, properties: {} };
    }
    const key = `${SvalColor.colorKey(base)}|${transparency}|${context.scheme}|${context.more}|${context.seeThrough}`;
    if (this._extensionLooks?.theme !== laying) {
      this._extensionLooks = { theme: laying, byKey: new Map() };
    }
    let answer = this._extensionLooks.byKey.get(key);
    if (!answer) {
      const laid = SvalColor.extensionLook(look, laying, context);
      answer = { ...laid, color: laid.look ? base : null };
      this._extensionLooks.byKey.set(key, answer);
    }
    return answer;
  },

  /**
   * The colours extensions draw over groups in this window
   * (`SvalExtensionGroupColors.drawn`), none in a private window or an
   * agent's, which ignore every extension's colours ({@link extensionTheme}).
   *
   * @returns {Map<string, {color: string, extension: string}>} By group.
   */
  extensionGroupColors() {
    if (
      this._modules.PrivateBrowsingUtils.isWindowPrivate(window) ||
      this._agentLabel
    ) {
      return new Map();
    }
    return this._modules.SvalExtensionGroupColors.drawn();
  },

  /**
   * The colours an extension's theme gives this window
   * (`SvalExtensionTheme.colorsOf`), or null. A private window and an
   * agent's ignore every extension's colours: a private window wears Sval's
   * private colours, and an agent's the agent's hue (agent-control spec
   * §6).
   *
   * @returns {{id: string, name: string, colors: object}|null}
   */
  extensionTheme() {
    if (
      this._modules.PrivateBrowsingUtils.isWindowPrivate(window) ||
      this._agentLabel ||
      (!this._nodes && document.documentElement.hasAttribute("data-sval-agent"))
    ) {
      return null;
    }
    return this._modules.SvalExtensionTheme.colorsOf(window, this._scheme());
  },

  /**
   * Tints the whole window with the workspace's colour, or clears the tint:
   * every colour `SvalColor` solves for it, as custom properties, the side
   * its ink is on as `data-sval-ink`, and on a window that can see through
   * `data-sval-see-through` with the colour at its share as
   * `--sval-tint-accent`, and a window whose colour runs to a second one
   * `data-sval-fade`. A see-through window on Windows and Linux also
   * carries `windowsmica`, which puts the system's backdrop behind it:
   * Acrylic on Windows (`nsWindow::UpdateMicaBackdrop`), the compositor's
   * blur on Linux (`nsWindow::SetMicaBackdrop`). Without it the window's
   * clear parts show what is behind them sharp.
   * The stylesheets key on `data-sval-tint`.
   *
   * The look follows the system's appearance, its contrast and its
   * transparency setting ({@link _watchAppearance}).
   *
   * A swipe wears the look of the workspace it would go to for a moment
   * (`SvalPanelSlide`), which is not the window's own: it is kept neither
   * for the window's next draw nor for its next launch.
   *
   * @param {string|object|null} color A Workspace colour, already filtered.
   * @param {number} [transparency] As stored.
   * @param {object} [options]
   * @param {boolean} [options.own] Whether the look is the window's own.
   */
  _applyWindowTint(color, transparency = 0, { own = true } = {}) {
    if (own) {
      this._tintArgs = [color, transparency];
      this._watchAppearance();
      this._keepLook();
    }
    const root = document.documentElement;
    // What a ring's drag laid (`_turnWindow`), which the properties below
    // carry.
    root.style.removeProperty("background-image");
    const shown = this._lookOf(color, transparency);
    const { look } = shown;
    // The rows are drawn against the window's own look, which a look worn
    // for a moment leaves as it is.
    if (own) {
      this.windowLook = look;
      this.windowColor = shown.color;
    }
    for (const name of this._tintProperties ?? []) {
      root.style.removeProperty(name);
    }
    this._tintProperties = [];
    const properties = look
      ? this._modules.SvalColor.windowProperties(look)
      : shown.properties;
    for (const [name, value] of Object.entries(properties)) {
      root.style.setProperty(name, value);
      this._tintProperties.push(name);
    }
    if (!look) {
      root.removeAttribute("data-sval-tint");
      this._setInk(null);
      root.removeAttribute("data-sval-see-through");
      root.removeAttribute("data-sval-translucent");
      root.removeAttribute("data-sval-fade");
      root.removeAttribute("windowsmica");
      return;
    }
    root.setAttribute("data-sval-tint", "true");
    this._setInk(look.side);
    root.toggleAttribute("data-sval-see-through", !!look.accent);
    // The window runs from one colour to another, which the root alone
    // draws across the whole window (`sval-panel.css`).
    root.toggleAttribute("data-sval-fade", look.fade);
    // Some of what is behind the window shows, which the window's menus
    // follow (`sval-menu.css`); at no transparency the window is opaque,
    // and so are the menus of a window whose extension colours its popups.
    root.toggleAttribute(
      "data-sval-translucent",
      look.transparency > 0 && !("--sval-popup-bg" in properties)
    );
    root.toggleAttribute(
      "windowsmica",
      look.material === "acrylic" || look.material === "blur"
    );
  },

  /**
   * Marks which side the tinted window's text is on, once the tint is laid.
   * Extensions' toolbar buttons show their light or dark icon by the
   * toolbar's `brighttext`, which `ToolbarIconColor` reads from the text's
   * colour and keeps until it hears of a new theme.
   *
   * @param {?("light"|"dark")} side Null for an untinted window.
   */
  _setInk(side) {
    const root = document.documentElement;
    if (root.getAttribute("data-sval-ink") === side) {
      return;
    }
    if (side) {
      root.setAttribute("data-sval-ink", side);
    } else {
      root.removeAttribute("data-sval-ink");
    }
    window.ToolbarIconColor.inferFromText("nativethemechange", window);
  },

  /**
   * The window a group's block sits on, as `SvalColor.groupBlock` takes it:
   * this window's colour, or Sval's untinted window, which is dark in both
   * appearances for a private or an agent's window (`sval-panel.css`).
   *
   * @param {?object} [look] The window's look (`SvalColor.windowLook`):
   *   this window's, unless another workspace's is being drawn.
   * @returns {{l: number, surfaceDark: boolean, dir: number}}
   */
  windowBlockSurface(look = this.windowLook) {
    if (look) {
      return look.block;
    }
    const root = document.documentElement;
    const alwaysDark =
      root.hasAttribute("privatebrowsingmode") ||
      root.hasAttribute("data-sval-agent");
    return this._modules.SvalColor.untintedSurface(
      alwaysDark ? "dark" : this._scheme()
    );
  },

  /**
   * The window a sample of a group's block is drawn for, as this window's
   * panel shows it (`SvalColorPicker`): the share of the window's colour a
   * block lets through (`--sval-tint-alpha`), and the window the block
   * steps from ({@link windowBlockSurface}).
   *
   * @returns {{alpha: number, on: object}}
   */
  blockWindow() {
    const look = this.windowLook;
    return {
      alpha: look ? 1 - look.transparency / 2 : 1,
      on: this.windowBlockSurface(),
    };
  },

  /**
   * The window a row's innermost card sits on, for {@link applyAccent}: the
   * outermost block when that has a lightness of its own, so the card steps
   * off it and its text is solved there, else null for this window.
   *
   * @param {Array<{color: string|object}>} chain A row's coloured groups,
   *   outermost first (`SvalPanelModel.rows`).
   * @param {number} [level] How many cards deep, the innermost's when absent.
   * @returns {{l: number, surfaceDark: boolean, dir: number}|null}
   */
  cardSurface(chain, level = chain.length - 1) {
    const { SvalColor } = this._modules;
    const outermost = chain[0]?.color;
    if (level < 1 || !SvalColor.hasOwnLightness(outermost)) {
      return null;
    }
    return SvalColor.ownSurface(outermost, this._moreContrast(), level);
  },

  /**
   * What the rows' group blocks are measured from, for a row's signature: a
   * row whose window changed under it is drawn again with its text solved
   * on the new one.
   *
   * @returns {string}
   */
  _blockSurfaceKey() {
    const on = this.windowLook?.block;
    return [
      on ? `${on.l}|${on.surfaceDark}|${on.dir}` : this._scheme(),
      this._moreContrast(),
    ].join("|");
  },

  /**
   * Listens, once per window, for the system changes the window's look
   * depends on, and draws the window again on each.
   */
  /**
   * Paints the look {@link _keepLook} kept, for a window's first paint
   * before the tree has said what its Workspace looks like. The panel paints
   * the Workspace's own look over it once it draws.
   */
  paintKeptLook() {
    let kept = null;
    try {
      kept = JSON.parse(
        Services.xulStore.getValue(
          document.documentURI,
          "sval-panel-container",
          "sval-look"
        ) || "null"
      );
    } catch {
      // A value this build cannot read paints nothing early.
    }
    if (kept) {
      this._applyWindowTint(kept.color ?? null, kept.transparency ?? 0);
    }
  },

  /**
   * Keeps the look of the window the user is in for the first paint of a
   * window Sval opens with none of the user's windows open, as at a launch
   * (`SvalWindow.mount`). A window on a tree in memory keeps nothing, and
   * neither does one painting the kept look, which has no Workspace yet.
   */
  _keepLook() {
    if (
      this._inMemory ||
      !this._workspace?.id ||
      !this._tintArgs ||
      this._modules.BrowserWindowTracker.getTopWindow({ private: false }) !==
        window
    ) {
      return;
    }
    const [color, transparency] = this._tintArgs;
    Services.xulStore.setValue(
      document.documentURI,
      "sval-panel-container",
      "sval-look",
      JSON.stringify({ color, transparency })
    );
  },

  _watchAppearance() {
    if (this._watchingAppearance) {
      return;
    }
    this._watchingAppearance = true;
    // `BrowserWindowTracker` moves a window to the front of its order in a
    // listener of its own, which a window that painted the kept look at
    // mount adds after this one. Reading the order once the event is done
    // finds this window at the front either way.
    window.addEventListener("activate", () =>
      Services.tm.dispatchToMainThread(() => this._keepLook())
    );
    // `LightweightThemeConsumer` has handed the window's theme to
    // `SvalExtensionTheme`, or taken it away.
    // A window can hear one before its frame is built, as its theme is read
    // before its first layout (`onBeforeInitialXULLayout`), and the frame
    // draws the look once it is.
    window.addEventListener("windowlwthemeupdate", () => {
      if (this._nodes && this.built) {
        this.render();
      } else if (this._tintArgs) {
        this._applyWindowTint(...this._tintArgs);
      }
    });
    for (const query of [
      "(prefers-color-scheme: dark)",
      "(prefers-contrast: more)",
      "(prefers-reduced-transparency: reduce)",
    ]) {
      window.matchMedia(query).addEventListener("change", () => {
        if (this._nodes) {
          this.render();
        } else if (this._tintArgs) {
          this._applyWindowTint(...this._tintArgs);
        }
      });
    }
  },

  /**
   * The colour the Edit Workspace dialog is trying on this window, `{color,
   * transparency}`, which the window wears in place of the workspace's own
   * (`_renderSwitcher`); null when no dialog is.
   *
   * @type {?object}
   */
  _colorPreview: null,

  /**
   * Wears `look` on the window while the Edit Workspace dialog is open, so
   * each change shows on the real window, or puts the workspace's own colour
   * back with null.
   *
   * @param {?{color: (string|object|null), transparency: number}} look
   * @param {boolean} [done] False while a drag goes on, when only the window
   *   and its switcher are drawn again; the rows follow when it ends.
   */
  previewColor(look, done = true) {
    const shown = this._shownLook;
    if (
      !done &&
      look &&
      shown &&
      this.windowLook &&
      look.transparency === shown.transparency &&
      this._modules.SvalColor.turnedOnly(look.color, shown.color)
    ) {
      this._colorPreview = look;
      this._turnWindow(look);
      return;
    }
    this._colorPreview = look;
    if (done) {
      this.render();
    } else {
      this._renderSwitcher();
    }
  },

  /**
   * Lays the window's gradient at the angle `look` turns it to, while a
   * drag on the ring goes on. An angle changes no colour the window solves
   * (`SvalColor.windowLook`), so of what `_applyWindowTint` sets only the
   * gradient the root draws changes. It is set on the root itself, which
   * leaves the style of the rest of the window as it is; the drag's end
   * sets everything as `_applyWindowTint` does, the same gradient
   * included, and takes this away.
   *
   * @param {{color: object, transparency: number}} look
   */
  _turnWindow(look) {
    const shown = this._lookOf(look.color, look.transparency);
    const turned = shown.look;
    this.windowLook = turned;
    this.windowColor = shown.color;
    this._shownLook = look;
    document.documentElement.style.backgroundImage =
      turned.accentFill ?? turned.fill;
  },

  /**
   * Marks the window as an agent's, or clears the mark: the striped band and
   * the agent hue `sval-panel.css` draws on `data-sval-agent`, and the overlay
   * over the window (`SvalAgentMarking`) (agent-control spec §6).
   *
   * @param {string|null} agent The agent's label, or null for a window that
   *   shows one of the user's workspaces.
   * @param {string|null} mark The URL of the agent's mark, its app's or the
   *   robot.
   */
  _applyAgentMarking(agent, mark) {
    const root = document.documentElement;
    root.toggleAttribute("data-sval-agent", !!agent);
    // The window's marks, its tab rows' and its agent bar's, draw this.
    if (mark) {
      root.style.setProperty("--sval-agent-mark", `url("${mark}")`);
    } else {
      root.style.removeProperty("--sval-agent-mark");
    }
    // What a screen reader says of the window as it enters the panel. The
    // window's own accessible is named by its title, which starts with the
    // agent's label, and takes no description from the document's markup
    // (the root chrome document reports no `aria-describedby`).
    if (agent) {
      this._els.tree.setAttribute("aria-description", `controlled by ${agent}`);
    } else {
      this._els.tree.removeAttribute("aria-description");
    }
    if (agent && !this._agentMarking) {
      this._agentMarking = new this._modules.AgentWindowMarking(window);
    }
    this._agentMarking?.update(agent);
  },

  /**
   * Prefaces the window's title with the workspace it shows.
   *
   * `titlepreface` on the document element is Firefox's own hook for this
   * (`SvalTabBrowser.getWindowTitleForBrowser` reads it, and `ext-sval.js`'s
   * `setTitlePreface` is the WebExtension route to the same attribute), so this
   * needs no patch, and `updateTitlebar` makes it take effect at once rather
   * than at the next tab switch.
   *
   * Every window does this, not only a torn-off one. A window that was torn off
   * is deliberately indistinguishable from any other afterwards: the hand-off
   * is consumed at startup and the workspace is kept where a restart reads it
   * (`SvalPanelSwitcher.openInNewWindow`), so there is no flag to branch on, and a title
   * that named the workspace in some windows and not others would be the odd
   * behaviour.
   *
   * @param {string|null} emoji
   * @param {string} name The label the switcher drew, placeholder included.
   * @param {string} [placeholder] The name of a nameless workspace.
   */
  _applyWindowTitle(emoji, name, placeholder) {
    this._titleArgs = [emoji, name, placeholder];
    const { windowTitlePreface } = this._modules.SvalPanelModel;
    let preface = windowTitlePreface(emoji, name, placeholder);
    // A pin's page is titled for its pin, before its page's own title.
    const pin = this._pins?.selectedPin;
    if (pin) {
      preface += `${pin.name} / `;
    }
    const root = document.documentElement;
    if (preface) {
      root.setAttribute("titlepreface", preface);
    } else {
      root.removeAttribute("titlepreface");
    }
    const { SvalTabBrowser } = this._modules;
    if (SvalTabBrowser.of(window)) {
      SvalTabBrowser.of(window).updateTitlebar();
    }
  },
});
