/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings' sections for how Sval looks and lists: Appearance's Workspace
 * appearance, Address bar and Pinned to the address bar, Workspaces' Pins,
 * all drawn by `sval-settings-section`, and Search and Launcher's Launcher
 * sections (launcher spec §5), a list this script draws.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const { prefSetting, profilePanel } = window.SvalSettingsHelpers;
  const ui = window.SvalSettingsUI;

  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    AUTOHIDE_PREF: "moz-src:///browser/components/sval/SvalFullScreen.sys.mjs",
    DISPLAY_PREF:
      "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
    addressTail:
      "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
    displayDomain:
      "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
    fitAddress: "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
    IN_PANEL_PREF: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
    tailChunks: "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs",
    ZERO_G_PREF: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
    LAUNCHER_PREFS:
      "moz-src:///browser/components/sval/SvalLauncherPrefs.sys.mjs",
    PINS_LINES_PREF: "moz-src:///browser/components/sval/SvalPinsModel.sys.mjs",
    REVEAL_PREF: "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs",
    STRIP_NAMES: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    STRIP_NAMES_PREF:
      "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    STRIP_NAMES_AT: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    STRIP_NAMES_AT_PREF:
      "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    STRIP_WHEELS: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    STRIP_WHEEL_PREF:
      "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    SWITCHER_KINDS: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    SWITCHER_PREF: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    stripTranslate: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
    SECTION_LIMIT_PREFS:
      "moz-src:///browser/components/sval/SvalLauncherPrefs.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalSiteControls:
      "moz-src:///browser/components/sval/SvalSiteControls.sys.mjs",
    describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    launcherLimit:
      "moz-src:///browser/components/sval/SvalLauncherPrefs.sys.mjs",
    launcherOrder:
      "moz-src:///browser/components/sval/SvalLauncherPrefs.sys.mjs",
  });

  /** How long each step of a switcher choice's preview shows. */
  const PREVIEW_STEP_MS = 1400;

  /**
   * The Workspaces a switcher choice's preview draws: their colours, the
   * second-to-last none.
   */
  const PREVIEW_COLORS = [
    "#1F6BFF",
    "#FFC22A",
    null,
    "#22C55E",
    "#14B8A6",
    "#EF4444",
    "#F97316",
  ];

  /**
   * The preview's width, and its strip's tiles: named beside, named below,
   * and not named; the gap between them; and the menu's rows.
   */
  const PREVIEW = {
    width: 104,
    named: 34,
    below: 22,
    icon: 13,
    gap: 2,
    rows: 5,
  };

  /** The page the address bar section shows an example of. */
  const EXAMPLE_ADDRESS =
    "https://www.allrecipes.com/recipe/10813/best-chocolate-chip-cookies/?servings=24#reviews";

  /** The setting of the panel's side, which the panel keeps. */
  const SIDE = "svalPanelPlacement";
  /** The site controls' buttons the Pinned card offers, with their words. */
  const ADDRESS_PINS = [
    {
      key: "javascript",
      label: "JavaScript button",
      description:
        "Turns JavaScript on or off for the site you're on, then reloads the tab.",
    },
    {
      key: "remove",
      label: "Remove from this site button",
      description:
        "Removes something from a site every time you visit, as a rule in My filters.",
    },
    {
      key: "snip",
      label: "Snip button",
      description: "Removes something from the open page until you reload.",
    },
  ];

  /**
   * One option of a choice in the cards look, with its picture.
   *
   * @param {string} value
   * @param {string} label
   * @param {?string} description
   * @param {Element} picture Its picture, a `slot="preview"` element.
   * @returns {object} The option's config.
   */
  function cardOption(value, label, description, picture) {
    return {
      value,
      controlAttrs: description ? { label, description } : { label },
      preview: picture,
    };
  }

  /**
   * A choice's picture, which `_buildSwitcherPreview` draws into when it
   * holds a switcher's choice.
   *
   * @param {object} dataset What tells it apart for the sheet.
   * @param {...Element} children
   * @returns {Element}
   */
  function preview(dataset, ...children) {
    return ui._el(
      "span",
      {
        slot: "preview",
        className: "sval-pick-preview",
        ariaHidden: "true",
        dataset,
      },
      ...children
    );
  }

  /**
   * @param {Array<[string, string]>} pairs Each option's value and label.
   * @returns {object[]} The options' configs.
   */
  const plainOptions = pairs =>
    pairs.map(([value, label]) => ({ value, controlAttrs: { label } }));

  const SvalAppearanceSettings = {
    /** The switcher choices' pictures, drawn by `init`. */
    _previews: [],

    /** Whether a move of the panel to the other side is under way. */
    _moving: false,

    /** The Workspace appearance section's status line. */
    _sideStatus: null,

    register() {
      const { Preferences, SettingGroupManager, SvalSettingsPage } = window;

      prefSetting("svalPinsLines", lazy.PINS_LINES_PREF, {
        type: "int",
        get: lines => String(lines),
        set: lines => Number(lines),
      });
      // Zero-G stands over the toolbar's place: picking it leaves that
      // place as it is, and picking a place ends Zero-G.
      Preferences.addSetting({
        id: "svalToolbarPlace",
        get: () => {
          if (Services.prefs.getBoolPref(lazy.ZERO_G_PREF, false)) {
            return "zero-g";
          }
          return Services.prefs.getBoolPref(lazy.IN_PANEL_PREF, false)
            ? "panel"
            : "above";
        },
        set: where => {
          if (where !== "zero-g") {
            Services.prefs.setBoolPref(lazy.IN_PANEL_PREF, where === "panel");
          }
          Services.prefs.setBoolPref(lazy.ZERO_G_PREF, where === "zero-g");
        },
        setup: emitChange => {
          const prefs = [lazy.IN_PANEL_PREF, lazy.ZERO_G_PREF];
          for (const pref of prefs) {
            Services.prefs.addObserver(pref, emitChange);
          }
          return () => {
            for (const pref of prefs) {
              Services.prefs.removeObserver(pref, emitChange);
            }
          };
        },
      });
      Preferences.addSetting({
        id: SIDE,
        // The panel keeps its side, per profile, and moves it in every
        // window (`SvalPanel.placePanel`), which first run applies its own
        // answer through.
        get: () => profilePanel()?.settings?.placement ?? null,
        set: side => {
          this.choosePanelSide(side);
        },
        disabled: () => this._moving || !profilePanel()?.settings?.placement,
      });
      prefSetting("svalFullscreenAutohide", lazy.AUTOHIDE_PREF);
      prefSetting("svalPanelReveal", lazy.REVEAL_PREF, {
        deps: ["svalToolbarPlace"],
        // With the toolbar in the panel, the edge is also the mouse's way
        // to the toolbar while the panel is hidden.
        getControlConfig: (config, { svalToolbarPlace }) =>
          svalToolbarPlace.value !== "above"
            ? {
                ...config,
                controlAttrs: {
                  ...config.controlAttrs,
                  description:
                    "Holding the pointer at the edge is also how you reach the toolbar with the mouse while the Workspace panel is hidden.",
                },
              }
            : config,
      });
      const choiceOf = (id, pref, values, more = {}) =>
        prefSetting(id, pref, {
          type: "string",
          get: value => (values.includes(value) ? value : values[0]),
          ...more,
        });
      choiceOf("svalSwitcher", lazy.SWITCHER_PREF, lazy.SWITCHER_KINDS);
      // The strip's choices show only while the strip is chosen, and where
      // names sit only while the strip shows names.
      const onStrip = ({ svalSwitcher }) => svalSwitcher.value === "strip";
      choiceOf("svalStripNames", lazy.STRIP_NAMES_PREF, lazy.STRIP_NAMES, {
        deps: ["svalSwitcher"],
        visible: onStrip,
      });
      choiceOf("svalStripAt", lazy.STRIP_NAMES_AT_PREF, lazy.STRIP_NAMES_AT, {
        deps: ["svalSwitcher", "svalStripNames"],
        visible: deps => onStrip(deps) && deps.svalStripNames.value !== "none",
      });
      choiceOf("svalStripWheel", lazy.STRIP_WHEEL_PREF, lazy.STRIP_WHEELS, {
        deps: ["svalSwitcher"],
        visible: onStrip,
      });
      prefSetting("svalUrlbarDisplay", lazy.DISPLAY_PREF, { type: "string" });
      for (const { key } of ADDRESS_PINS) {
        const pref = lazy.SvalSiteControls.PINS_PREF;
        // The site menu's pin buttons write the same pref.
        Preferences.addSetting({
          id: `svalAddressPin-${key}`,
          get: () => lazy.SvalSiteControls.pins().includes(key),
          set: pinned => lazy.SvalSiteControls.setPinned(key, pinned),
          visible: () => !Services.prefs.prefIsLocked(pref),
          setup: emitChange => {
            Services.prefs.addObserver(pref, emitChange);
            return () => Services.prefs.removeObserver(pref, emitChange);
          },
        });
      }

      const switcherPreviews = [
        "menu",
        "strip",
        "all",
        "current",
        "none",
        "below",
        "beside",
        "slide",
        "switch",
      ].map(kind => [kind, preview({ preview: kind })]);
      this._previews = switcherPreviews.map(([, box]) => box);
      const pictureOf = new Map(switcherPreviews);
      this._sideStatus = ui._statusLine({ id: "sval-side-status" });
      Preferences.addSetting({ id: "svalPanelSideStatus" });
      const el = (className, ...children) =>
        ui._el("span", { className }, ...children);

      SettingGroupManager.registerGroups({
        // Pins (pins spec §4): how many rows of them the panel shows.
        svalPins: {
          headingLevel: 2,
          controlAttrs: { label: "Pins", searchkeywords: "pins rows lines" },
          items: [
            {
              id: "svalPinsLines",
              control: "sval-select",
              controlAttrs: {
                id: "sval-pins-lines",
                label: "Rows of pins to show",
              },
              options: plainOptions(
                ["1", "2", "3", "4", "6", "8"].map(n => [n, n])
              ),
            },
          ],
        },
        // How the Workspace panel looks and behaves: where the toolbar and
        // the panel sit, its tab previews, the hidden panel's edge, and the
        // Workspace switcher at its top. Each choice applies as it is made.
        svalPanelSide: {
          headingLevel: 2,
          controlAttrs: {
            label: "Workspace panel",
            searchkeywords:
              "panel side left right toolbar zero-g floating switcher strip preview edge",
          },
          items: [
            {
              id: "svalToolbarPlace",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-toolbar",
                look: "cards",
                class: "sval-pick-cards",
                label: "Address bar placement",
              },
              options: [
                cardOption(
                  "above",
                  "At the top of the window",
                  "The address bar and the toolbar buttons sit in a row across the top of the window.",
                  preview(
                    { toolbar: "above" },
                    el("sval-pv-header"),
                    el("sval-pv-side")
                  )
                ),
                cardOption(
                  "panel",
                  "In the Workspace panel",
                  "The address bar and the toolbar buttons sit at the top of the Workspace panel, and the page runs the full height of the window.",
                  preview(
                    { toolbar: "panel" },
                    el("sval-pv-side", el("sval-pv-rows"))
                  )
                ),
                cardOption(
                  "zero-g",
                  "Zero-G",
                  "The Workspace panel hides, and the address bar and the site controls float in a glass bar over the top of the page.",
                  preview(
                    { toolbar: "zero-g" },
                    el("sval-pv-corner"),
                    el("sval-pv-pill")
                  )
                ),
              ],
            },
            {
              id: "svalFullscreenAutohide",
              controlAttrs: {
                id: "sval-fullscreen-autohide",
                label: "Hide the toolbar in full screen",
              },
            },
            {
              id: SIDE,
              control: "sval-choice",
              controlAttrs: {
                name: "sval-side",
                look: "segments",
                label: "Side",
              },
              options: plainOptions([
                ["left", "Left"],
                ["right", "Right"],
              ]),
            },
            {
              id: "svalPanelSideStatus",
              control: "sval-part",
              part: this._sideStatus,
            },
            {
              id: "tabHoverPreview",
              controlAttrs: {
                id: "sval-hover-preview",
                label: "Show a preview when you point at a tab",
                description:
                  "The preview also shows when you move to a tab with the keyboard.",
              },
            },
            {
              id: "svalPanelReveal",
              controlAttrs: {
                id: "sval-panel-reveal",
                label:
                  "Show the hidden Workspace panel when you hold the pointer at the edge of the window",
              },
            },
            {
              id: "svalSwitcher",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-switcher",
                look: "cards",
                class: "sval-pick-cards",
                label: "Workspace switcher",
              },
              options: [
                cardOption("menu", "Menu", null, pictureOf.get("menu")),
                cardOption("strip", "Strip", null, pictureOf.get("strip")),
              ],
            },
            {
              id: "svalStripNames",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-strip-names",
                look: "cards",
                class: "sval-pick-cards",
                label: "Names in the strip",
              },
              options: [
                cardOption(
                  "all",
                  "Every Workspace",
                  null,
                  pictureOf.get("all")
                ),
                cardOption(
                  "current",
                  "Only the current Workspace",
                  null,
                  pictureOf.get("current")
                ),
                cardOption(
                  "none",
                  "None",
                  "Point at a Workspace's icon to see the Workspace's name.",
                  pictureOf.get("none")
                ),
              ],
            },
            {
              id: "svalStripAt",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-strip-at",
                look: "cards",
                class: "sval-pick-cards",
                label: "Name position",
              },
              options: [
                cardOption(
                  "below",
                  "Under the icon",
                  null,
                  pictureOf.get("below")
                ),
                cardOption(
                  "beside",
                  "Next to the icon",
                  null,
                  pictureOf.get("beside")
                ),
              ],
            },
            {
              id: "svalStripWheel",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-strip-wheel",
                look: "cards",
                class: "sval-pick-cards",
                label: "Scrolling over the strip",
              },
              options: [
                cardOption(
                  "slide",
                  "Slides the strip",
                  null,
                  pictureOf.get("slide")
                ),
                cardOption(
                  "switch",
                  "Switches Workspaces",
                  null,
                  pictureOf.get("switch")
                ),
              ],
            },
          ],
        },
        // How the address bar shows where you are, after Theme. Whether a
        // results page shows its search words there is Firefox's own
        // setting, from the search engine's config, which
        // `settings-sections.mjs` registers after this script registers.
        svalAddressBar: {
          headingLevel: 2,
          controlAttrs: {
            label: "Address bar",
            searchkeywords: "address url domain path full search terms",
          },
          // Read once the page draws, when that config is there.
          get items() {
            return (this._items ??= [
              {
                id: "svalUrlbarDisplay",
                control: "sval-choice",
                controlAttrs: {
                  name: "sval-urlbar-display",
                  look: "segments",
                  label: "Address shown",
                },
                options: plainOptions([
                  ["domain", "Site name"],
                  ["path", "Site and path"],
                  ["full", "Full address"],
                ]),
              },
              SvalSettingsPage.partItem(
                "svalUrlbarExample",
                "svalUrlbarExample"
              ),
              ...SettingGroupManager.get("svalAddressBarSearchTerms").items,
            ]);
          },
        },
        // The site controls' pinnable buttons (`SvalSiteControls`): the
        // same pref as the site menu's pin buttons.
        svalAddressPins: {
          headingLevel: 2,
          controlAttrs: {
            label: "Pinned to the address bar",
            description:
              "Pinned buttons show in the address bar on every site, and you can also pin a button from the site menu.",
            searchkeywords: "pin toolbar buttons javascript snip remove",
          },
          items: ADDRESS_PINS.map(({ key, label, description }) => ({
            id: `svalAddressPin-${key}`,
            controlAttrs: { id: `sval-address-pin-${key}`, label, description },
          })),
        },
      });
    },

    /**
     * Draws what the sections' settings don't: the address bar's example,
     * the switcher choices' pictures and the Launcher's sections.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      this._initExample(lifetime);
      this._drawSwitcherPreviews(lifetime);
      // The panel's side changes in the panel or another window, and the
      // panel may start after the page: coming back is when to read it.
      window.addEventListener("focus", () => this.describePanelSide());
      // The Launcher's sections, which settings sync can move too.
      const drawSections = () =>
        this._drawLauncherSections().catch(err =>
          lazy.SvalLog.error(
            `drawing the Launcher's sections failed: ${lazy.describeError(err)}`
          )
        );
      drawSections();
      for (const name of Object.values(lazy.LAUNCHER_PREFS)) {
        lifetime.pref(name, drawSections);
      }
    },

    /**
     * An example page's address as the address bar shows it, which follows
     * the choice and the example's width.
     *
     * @param {SvalScope} lifetime
     */
    _initExample(lifetime) {
      const example = document.getElementById("sval-urlbar-example");
      const [exampleHost, exampleTail] = example.children;
      let exampleChunks = [];
      const fitExample = () =>
        lazy.fitAddress(
          { label: example, tail: exampleTail, key: null },
          exampleChunks
        );
      new ResizeObserver(fitExample).observe(example);
      const showDisplay = () => {
        const mode = Services.prefs.getStringPref(lazy.DISPLAY_PREF, "domain");
        const uri = Services.io.newURI(EXAMPLE_ADDRESS);
        exampleHost.textContent = lazy.displayDomain(uri);
        exampleChunks =
          mode === "domain"
            ? []
            : lazy.tailChunks(lazy.addressTail(uri, EXAMPLE_ADDRESS, mode));
        fitExample();
      };
      showDisplay();
      lifetime.pref(lazy.DISPLAY_PREF, showDisplay);
    },

    /**
     * Draws each switcher choice's preview, and steps it every
     * {@link PREVIEW_STEP_MS}: the menu opening over its button, the strip
     * sliding from one Workspace to the next in each way it shows names, and
     * the wheel sliding the strip or stepping along it. Under reduced motion
     * each shows one still step.
     *
     * @param {SvalScope} lifetime
     */
    _drawSwitcherPreviews(lifetime) {
      const draws = this._previews.map(box => this._buildSwitcherPreview(box));
      const still = window.matchMedia("(prefers-reduced-motion: reduce)");
      let step = 1;
      let timer = null;
      const draw = () => {
        for (const drawOne of draws) {
          drawOne(step);
        }
      };
      const follow = () => {
        window.clearInterval(timer);
        timer = null;
        step = 1;
        draw();
        if (!still.matches) {
          timer = window.setInterval(() => {
            step++;
            draw();
          }, PREVIEW_STEP_MS);
        }
      };
      still.addEventListener("change", follow);
      lifetime.add(() => window.clearInterval(timer));
      follow();
    },

    /**
     * Builds one preview's picture and returns what draws it at a step.
     *
     * @param {Element} box A `.sval-pick-preview`, whose `data-preview` is
     *   the value of its choice.
     * @returns {function(number): void}
     */
    _buildSwitcherPreview(box) {
      const kind = box.dataset.preview;
      const make = (className, parent) => {
        const el = ui._el("span", { className });
        parent.append(el);
        return el;
      };
      const paint = (el, color) => {
        if (color) {
          el.style.backgroundColor = color;
        }
      };
      if (kind === "menu") {
        const current = 2;
        const button = make("sval-pv-button", box);
        paint(make("sval-pv-square", button), PREVIEW_COLORS[current]);
        make("sval-pv-text", button);
        const popup = make("sval-pv-popup", box);
        PREVIEW_COLORS.slice(0, PREVIEW.rows).forEach((color, i) => {
          const row = make("sval-pv-row", popup);
          row.toggleAttribute("data-current", i === current);
          paint(make("sval-pv-square", row), color);
          make("sval-pv-text", row);
        });
        return step => popup.toggleAttribute("data-open", step % 3 !== 0);
      }
      const names = { current: "current", none: "none" }[kind] ?? "all";
      const strip = make("sval-pv-strip", box);
      // Where names sit: under each tile, in an item the width of one beside
      // its tile.
      const below = kind === "below";
      strip.toggleAttribute("data-below", below);
      const tiles = PREVIEW_COLORS.map(color => {
        const tile = make("sval-pv-tile", strip);
        paint(make("sval-pv-square", tile), color);
        make("sval-pv-text", tile);
        return tile;
      });
      const dots = make("sval-pv-dots", box);
      const marks = PREVIEW_COLORS.map(() => make("sval-pv-dot", dots));
      const wheel =
        kind === "slide" || kind === "switch"
          ? make("sval-pv-wheel", make("sval-pv-mouse", box))
          : null;
      const plan = {
        strip: step => ({ current: step % 7 }),
        all: step => ({ current: (step + 2) % 7 }),
        current: step => ({ current: (step + 4) % 7 }),
        none: step => ({ current: (step + 1) % 7 }),
        below: step => ({ current: (step + 3) % 7 }),
        beside: step => ({ current: (step + 5) % 7 }),
        slide: step => ({
          current: 2,
          offset: [0, -36, -72, 0][step % 4],
          turning: step % 4 === 1 || step % 4 === 2,
        }),
        switch: step => ({
          current: [2, 3, 4, 5, 4, 3][step % 6],
          turning: step % 2 === 1,
        }),
      }[kind];
      return step => {
        const { current, offset = 0, turning = false } = plan(step);
        let x = 0;
        let place = null;
        tiles.forEach((tile, i) => {
          const named =
            names === "all" || (names === "current" && i === current);
          let width = named ? PREVIEW.named : PREVIEW.icon;
          if (below) {
            width = PREVIEW.below;
          }
          tile.style.width = `${width}px`;
          tile.toggleAttribute("data-named", named);
          tile.toggleAttribute("data-current", i === current);
          if (i === current) {
            place = { x, w: width };
          }
          x += width + PREVIEW.gap;
        });
        const total = x - PREVIEW.gap;
        const translate =
          total <= PREVIEW.width
            ? (PREVIEW.width - total) / 2
            : lazy.stripTranslate({
                width: PREVIEW.width,
                total,
                first: parseFloat(tiles[0].style.width) / 2,
                last: total - parseFloat(tiles.at(-1).style.width) / 2,
                items: { start: 0, end: total },
                ...place,
                offset,
              });
        strip.style.transform = `translateX(${translate}px)`;
        dots.hidden = total <= PREVIEW.width;
        marks.forEach((mark, i) =>
          mark.toggleAttribute("data-current", i === current)
        );
        wheel?.toggleAttribute("data-turning", turning);
      };
    },

    /** Draws the panel's side again from the panel. */
    describePanelSide() {
      window.Preferences.getSetting(SIDE)?.onChange();
    },

    /**
     * Moves the panel in every window through the panel's `placePanel`,
     * which first run applies its own answer through.
     *
     * @param {string} side `left` or `right`.
     */
    async choosePanelSide(side) {
      const panel = profilePanel();
      if (!panel) {
        this.describePanelSide();
        return;
      }
      this._moving = true;
      this.describePanelSide();
      let said = "";
      try {
        await panel.placePanel(side);
      } catch (err) {
        lazy.SvalLog.warn(
          `the panel was not moved: ${lazy.SvalLog.errorName(err)}`
        );
        said = "Couldn't move the Workspace panel.";
      }
      this._moving = false;
      ui._say(this._sideStatus, said);
      this.describePanelSide();
    },

    /**
     * Draws the Launcher's sections (launcher spec §5): those
     * `browser.sval.launcher.order` lists, in its order, each with its limit,
     * buttons that move it among them and one that hides it; then those it
     * leaves out, which the address bar does not show, each with a button
     * that shows it, last. Each control writes its pref, whose observer draws
     * the list again, keeping the focus on the control it was on.
     */
    async _drawLauncherSections() {
      window.MozXULElement.insertFTLIfNeeded("sval/launcher.ftl");
      const list = document.getElementById("sval-launcher-sections");
      const shown = lazy.launcherOrder();
      const left = Object.keys(lazy.SECTION_LIMIT_PREFS).filter(
        key => !shown.includes(key)
      );
      // A section's name is its heading in the address bar.
      const [headings, none] = await Promise.all([
        document.l10n.formatMessages(
          [...shown, ...left].map(key => ({ id: `launcher-section-${key}` }))
        ),
        document.l10n.formatValue("launcher-settings-none"),
      ]);
      const names = new Map(
        [...shown, ...left].map((key, i) => [
          key,
          headings[i]?.attributes?.find(a => a.name === "label")?.value ?? "",
        ])
      );
      const writeOrder = next =>
        Services.prefs.setCharPref(lazy.LAUNCHER_PREFS.order, next.join(","));
      const button = (key, role, l10nId, write) => {
        const el = ui._el("sval-button", {
          size: "small",
          slot: "end",
          dataset: { key, role, svalKey: `${key}-${role}` },
        });
        document.l10n.setAttributes(el, l10nId, { section: names.get(key) });
        el.addEventListener("click", write);
        return el;
      };
      const rowFor = (key, ...end) =>
        ui._el(
          "sval-row",
          { className: "sval-launcher-section", dataset: { section: key } },
          ui._el("span", { className: "sval-lead" }, names.get(key)),
          ...end
        );
      const listed = shown.map((key, i) => {
        const value = lazy.launcherLimit(lazy.SECTION_LIMIT_PREFS[key]);
        const limit = ui._el("sval-select", {
          slot: "end",
          dataset: { key, role: "limit", svalKey: `${key}-limit` },
        });
        limit.options = Array.from(
          { length: Math.max(10, value) + 1 },
          (_, n) => [String(n), n === 0 ? none : String(n)]
        );
        limit.value = String(value);
        document.l10n.setAttributes(limit, "launcher-settings-rows", {
          section: names.get(key),
        });
        limit.addEventListener("change", () =>
          Services.prefs.setIntPref(
            lazy.SECTION_LIMIT_PREFS[key],
            Number(limit.value)
          )
        );
        const move = (role, l10nId, by) => {
          const el = button(key, role, l10nId, () => {
            const next = [...shown];
            [next[i], next[i + by]] = [next[i + by], next[i]];
            writeOrder(next);
          });
          el.disabled = !shown[i + by];
          return el;
        };
        return rowFor(
          key,
          limit,
          move("up", "launcher-settings-move-up", -1),
          move("down", "launcher-settings-move-down", 1),
          button(key, "hide", "launcher-settings-hide", () =>
            writeOrder(shown.filter(k => k !== key))
          )
        );
      });
      const hidden = left.map(key => {
        const note = ui._el("span", { className: "sval-note", slot: "end" });
        document.l10n.setAttributes(note, "launcher-settings-not-shown");
        const row = rowFor(
          key,
          note,
          button(key, "show", "launcher-settings-show", () =>
            writeOrder([...shown, key])
          )
        );
        row.toggleAttribute("data-not-shown", true);
        return row;
      });
      // A control a move takes away, or turns off, leaves the keyboard on
      // its section's first control.
      const focused = document.activeElement?.closest?.("[data-key]");
      const fallback = focused
        ? ["limit", "show"].map(role => `${focused.dataset.key}-${role}`)
        : null;
      ui._keepFocus(
        list,
        () => list.replaceChildren(...listed, ...hidden),
        fallback
      );
    },
  };

  window.SvalAppearanceSettings = SvalAppearanceSettings;
}
