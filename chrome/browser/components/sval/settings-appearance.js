/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings' sections for how Sval looks and lists: Appearance's Workspace
 * panel, Address bar and toolbar and Address bar buttons, all drawn by
 * `sval-settings-section`, and Search and Launcher's Launcher sections
 * (launcher spec §5), a list this script draws.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const { prefSetting, profilePanel } = window.SvalSettingsHelpers;
  const ui = window.SvalSettingsUI;

  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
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
    setToolbarPlace: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
    toolbarPlace: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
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

  /** How long each step of a switcher choice's preview shows as it moves. */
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

  /**
   * Firefox's prefs for whether the Launcher suggests from a section's
   * source at all, which also decide autofill and the rows listed before
   * anything is typed. A section's switch writes them with its place in
   * the Launcher's order, so a source turned off is suggested nowhere.
   */
  const LAUNCHER_SOURCE_PREFS = {
    tabs: ["browser.urlbar.suggest.openpage"],
    favorites: ["browser.urlbar.suggest.bookmark"],
    commands: [],
    history: ["browser.urlbar.suggest.history"],
    suggestions: [
      "browser.search.suggest.enabled",
      "browser.urlbar.suggest.searches",
    ],
  };
  /** Whether private windows show search suggestions too. */
  const LAUNCHER_PRIVATE_PREF = "browser.search.suggest.enabled.private";

  /** The setting of the panel's side, which the panel keeps. */
  const SIDE = "svalPanelPlacement";
  /** The site controls' buttons the Pinned card offers, with their words. */
  const ADDRESS_PINS = [
    {
      key: "javascript",
      label: "JavaScript",
      description:
        "Turns JavaScript on or off for the site you're on, then reloads the tab.",
    },
    {
      key: "remove",
      label: "Remove from this site",
      description:
        "Removes part of a site every time you visit, as a rule in My filters.",
    },
    {
      key: "snip",
      label: "Snip",
      description: "Removes part of the open page until you reload.",
    },
    {
      key: "markup",
      label: "Markup",
      description:
        "Add to-dos, comments, and highlights to the page and share them.",
    },
    {
      key: "colorshift",
      label: "Colorshift",
      description: "Changes how the site you're on looks for you.",
    },
    {
      key: "clean-address",
      label: "Copy Clean Address",
      description:
        "Copies the page's address without the tracking codes sites add to links.",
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
    return htmlElement(
      document,
      "span",
      {
        slot: "preview",
        className: "sval-pick-preview",
        dataset,
        attrs: { "aria-hidden": "true" },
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

    /** The Workspace panel section's status line, under the panel's side. */
    _sideStatus: null,

    register() {
      const { Preferences, SettingGroupManager, SvalSettingsPage } = window;

      prefSetting("svalPinsLines", lazy.PINS_LINES_PREF, {
        type: "int",
        get: lines => String(lines),
        set: lines => Number(lines),
      });
      Preferences.addSetting({
        id: "svalToolbarPlace",
        get: () => lazy.toolbarPlace(),
        set: where => lazy.setToolbarPlace(where),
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
        htmlElement(document, "span", { className }, ...children);

      SettingGroupManager.registerGroups({
        // The Workspace panel: its side, the hidden panel's edge, and how
        // many rows of pins it shows (pins spec §4). Each choice applies as
        // it is made.
        svalPanel: {
          headingLevel: 2,
          icon: "panel",
          controlAttrs: {
            label: "Workspace panel",
            description:
              "The Workspace panel is where your tabs and groups are kept.",
            searchkeywords: "panel side left right edge pins rows lines",
          },
          items: [
            {
              id: SIDE,
              control: "sval-choice",
              controlAttrs: {
                name: "sval-side",
                look: "segments",
                label: "Side of the window",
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
              id: "svalPanelReveal",
              controlAttrs: {
                id: "sval-panel-reveal",
                label: "Show the hidden Workspace panel at the window's edge",
                description:
                  "Hold the pointer at the edge of the window to bring the Workspace panel back.",
              },
            },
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
        // The Workspace switcher at the panel's top.
        svalSwitcherCard: {
          headingLevel: 2,
          icon: "columns",
          controlAttrs: {
            label: "Workspace switcher",
            description:
              "The switcher sits at the top of the Workspace panel and takes you from one Workspace to another.",
            searchkeywords: "switcher strip menu names scroll workspaces",
          },
          items: [
            {
              id: "svalSwitcher",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-switcher",
                look: "cards",
                class: "sval-pick-cards",
                label: "Show your Workspaces as",
              },
              options: [
                cardOption(
                  "menu",
                  "Menu",
                  "A button that names the Workspace you're in and opens the list of your Workspaces.",
                  pictureOf.get("menu")
                ),
                {
                  ...cardOption(
                    "strip",
                    "Strip",
                    "A row of all your Workspaces.",
                    pictureOf.get("strip")
                  ),
                  // The strip's own choices, under the choice of it.
                  items: [
                    {
                      id: "svalStripNames",
                      control: "sval-choice",
                      controlAttrs: {
                        name: "sval-strip-names",
                        look: "cards",
                        class: "sval-pick-cards",
                        label: "Workspace names in the strip",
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
                        label: "Where a Workspace's name sits",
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
                        label:
                          "Scrolling over the strip with a mouse or trackpad",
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
              ],
            },
          ],
        },
        // Where the address bar and the toolbar's buttons sit.
        svalAddressBar: {
          headingLevel: 2,
          icon: "tabs",
          controlAttrs: {
            label: "Address bar and toolbar",
            searchkeywords: "address toolbar zero-g floating full screen",
          },
          items: [
            {
              id: "svalToolbarPlace",
              control: "sval-choice",
              controlAttrs: {
                name: "sval-toolbar",
                look: "cards",
                class: "sval-pick-cards",
                label: "Where the address bar and toolbar sit",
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
          ],
        },
        // How the address bar shows where you are. Whether a results page
        // shows its search words there is Firefox's own setting, from the
        // search engine's config, which `settings-sections.mjs` registers
        // after this script registers.
        svalAddressDisplay: {
          headingLevel: 2,
          icon: "address-bar",
          controlAttrs: {
            label: "Addresses in the address bar",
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
                  label: "How much of a page's address to show",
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
              ...SettingGroupManager.get("svalAddressBarSearchTerms").items.map(
                item => ({
                  ...item,
                  l10nId: undefined,
                  controlAttrs: {
                    ...item.controlAttrs,
                    label:
                      "On a search results page, show your search words in place of the address",
                  },
                })
              ),
            ]);
          },
        },
        // The site controls' pinnable buttons (`SvalSiteControls`): the
        // same pref as the site menu's pin buttons.
        svalAddressPins: {
          headingLevel: 2,
          icon: "pin",
          controlAttrs: {
            label: "Address bar buttons",
            description:
              "Choose the buttons that sit in the address bar on every site. You can also pin a button from the Site settings menu.",
            searchkeywords:
              "pin toolbar buttons javascript snip remove markup colorshift clean address",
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
      for (const name of [
        ...Object.values(lazy.LAUNCHER_PREFS),
        ...Object.values(LAUNCHER_SOURCE_PREFS).flat(),
        LAUNCHER_PRIVATE_PREF,
      ]) {
        lifetime.pref(name, drawSections);
      }
      document
        .getElementById("sval-launcher-sections")
        .addEventListener("reorder", event => this._moveLauncherSection(event));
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
     * Draws each switcher choice's preview, still. The one chosen, and the one
     * whose choice the pointer is over or the keyboard is on, step every
     * {@link PREVIEW_STEP_MS} while they are on the screen: the menu opening
     * over its button, the strip sliding from one Workspace to the next in
     * each way it shows names, and the wheel sliding the strip or stepping
     * along it. Under reduced motion none steps.
     *
     * @param {SvalScope} lifetime
     */
    _drawSwitcherPreviews(lifetime) {
      const still = window.matchMedia("(prefers-reduced-motion: reduce)");
      const previews = this._previews.map(box => {
        const drawOne = this._buildSwitcherPreview(box);
        // The menu rests on its last open step, so it moves at once.
        const rest = box.dataset.preview === "menu" ? 2 : 1;
        drawOne(rest);
        return { box, drawOne, rest, step: rest, timer: null, seen: false };
      });
      const stop = shown => {
        window.clearInterval(shown.timer);
        shown.timer = null;
      };
      // Where each last went, since a page asked as either leaves can still
      // answer with where it was.
      let pointed = null;
      let focused = null;
      const follow = () => {
        for (const shown of previews) {
          const { box, drawOne } = shown;
          const option = box.closest("sval-choice-option");
          const moves =
            !still.matches &&
            shown.seen &&
            !!option &&
            (option.group?.value === option.value ||
              option === pointed ||
              option === focused);
          if (moves === (shown.timer !== null)) {
            continue;
          }
          if (moves) {
            drawOne(++shown.step);
            shown.timer = window.setInterval(
              () => drawOne(++shown.step),
              PREVIEW_STEP_MS
            );
          } else {
            stop(shown);
            shown.step = shown.rest;
            drawOne(shown.rest);
          }
        }
      };
      const optionOf = node =>
        Element.isInstance(node) ? node.closest("sval-choice-option") : null;
      const listen = (type, take) =>
        document.addEventListener(type, event => {
          take(event);
          follow();
        });
      listen("pointerover", e => (pointed = optionOf(e.target)));
      listen("pointerout", e => (pointed = optionOf(e.relatedTarget)));
      listen("focusin", e => {
        const option = optionOf(e.target);
        focused = option?.radio?.matches(":focus-visible") ? option : null;
      });
      listen("focusout", () => (focused = null));
      still.addEventListener("change", follow);
      document.addEventListener("input", follow);
      // Another window or device can change a choice too: coming back is when
      // to read it.
      window.addEventListener("focus", follow);
      const seen = new IntersectionObserver(entries => {
        for (const { target, isIntersecting } of entries) {
          previews.find(({ box }) => box === target).seen = isIntersecting;
        }
        follow();
      });
      previews.forEach(({ box }) => seen.observe(box));
      lifetime.add(() => {
        seen.disconnect();
        previews.forEach(stop);
      });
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
        const el = htmlElement(document, "span", { className });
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
      const turn = (this._launcherDraw = (this._launcherDraw ?? 0) + 1);
      const list = document.getElementById("sval-launcher-sections");
      const shown = lazy.launcherOrder();
      const left = Object.keys(lazy.SECTION_LIMIT_PREFS).filter(
        key => !shown.includes(key)
      );
      const keys = [...shown, ...left];
      // A section's name is its heading in the Launcher.
      const attributeOf = (message, name) =>
        message?.attributes?.find(a => a.name === name)?.value ?? "";
      const [headings, [suggestionsNote, commandsNote, privately]] =
        await Promise.all([
          document.l10n.formatMessages(
            keys.map(key => ({ id: `launcher-section-${key}` }))
          ),
          document.l10n.formatValues([
            { id: "launcher-settings-suggestions-note" },
            { id: "launcher-settings-commands-note" },
            { id: "launcher-settings-private" },
          ]),
        ]);
      const names = new Map(
        keys.map((key, i) => [key, attributeOf(headings[i], "label")])
      );
      // Read before the rows are drawn: a control Fluent names after it is
      // drawn has no name for a screen reader until then, and each redraw
      // makes the controls again.
      const limitLabels = await document.l10n.formatMessages(
        keys.map(key => ({
          id: "launcher-settings-rows",
          args: { section: names.get(key) },
        }))
      );
      // A draw that started later has the newer order and switches.
      if (turn !== this._launcherDraw) {
        return;
      }
      const notes = { suggestions: suggestionsNote, commands: commandsNote };
      const limitOf = key => lazy.launcherLimit(lazy.SECTION_LIMIT_PREFS[key]);
      const sourced = key =>
        LAUNCHER_SOURCE_PREFS[key].every(pref =>
          Services.prefs.getBoolPref(pref, true)
        );
      const on = key => shown.includes(key) && sourced(key) && limitOf(key) > 0;
      const toggleOf = (key, checked, label, write) => {
        const toggle = htmlElement(document, "sval-switch", {
          checked,
          slot: "end",
          dataset: { key, role: "show", svalKey: `${key}-show` },
          attrs: { "aria-label": label },
        });
        toggle.addEventListener("change", () => write(toggle.checked));
        return toggle;
      };
      const rows = keys.flatMap(key => {
        const name = names.get(key);
        const listed = on(key);
        const limit = htmlElement(document, "sval-select", {
          slot: "end",
          hidden: !listed,
          dataset: { key, role: "limit", svalKey: `${key}-limit` },
          attrs: {
            "aria-label": attributeOf(
              limitLabels[keys.indexOf(key)],
              "aria-label"
            ),
          },
        });
        limit.options = Array.from(
          { length: Math.max(10, limitOf(key)) },
          (_, n) => [String(n + 1), String(n + 1)]
        );
        limit.value = String(limitOf(key));
        limit.addEventListener("change", () =>
          Services.prefs.setIntPref(
            lazy.SECTION_LIMIT_PREFS[key],
            Number(limit.value)
          )
        );
        const toggle = toggleOf(key, listed, name, show => {
          for (const pref of LAUNCHER_SOURCE_PREFS[key]) {
            Services.prefs.setBoolPref(pref, show);
          }
          if (show && !limitOf(key)) {
            Services.prefs.clearUserPref(lazy.SECTION_LIMIT_PREFS[key]);
          }
          if (show !== shown.includes(key)) {
            Services.prefs.setCharPref(
              lazy.LAUNCHER_PREFS.order,
              (show ? [...shown, key] : shown.filter(k => k !== key)).join(",")
            );
          }
        });
        const row = htmlElement(
          document,
          "sval-row",
          {
            className: "sval-launcher-section",
            label: name,
            // A section the Launcher leaves out has no place in its order.
            fixed: !shown.includes(key),
            dataset: { section: key },
          },
          htmlElement(
            document,
            "div",
            { className: "sval-launcher-words" },
            htmlElement(document, "span", { className: "sval-lead" }, name),
            notes[key] &&
              htmlElement(
                document,
                "span",
                { className: "sval-note" },
                notes[key]
              )
          ),
          limit,
          toggle
        );
        if (key !== "suggestions" || !listed) {
          return [row];
        }
        return [
          row,
          htmlElement(
            document,
            "sval-row",
            {
              className: "sval-launcher-section",
              level: 2,
              fixed: true,
              dataset: { section: "suggestions-private" },
            },
            htmlElement(
              document,
              "span",
              { className: "sval-lead" },
              privately
            ),
            toggleOf(
              "suggestions-private",
              Services.prefs.getBoolPref(LAUNCHER_PRIVATE_PREF, false),
              privately,
              show => Services.prefs.setBoolPref(LAUNCHER_PRIVATE_PREF, show)
            )
          ),
        ];
      });
      // A control a redraw takes away leaves the keyboard on its section's
      // switch.
      const focused = document.activeElement?.closest?.("[data-key]");
      ui._keepFocus(
        list,
        () => list.replaceChildren(...rows),
        focused ? [`${focused.dataset.key}-show`] : null
      );
    },

    /**
     * Writes the Launcher's order after a drag or a key moved a section.
     *
     * @param {CustomEvent} event The list's `reorder`.
     */
    _moveLauncherSection(event) {
      const { draggedIndex, insertAt } = event.detail;
      const next = lazy.launcherOrder();
      const [moved] = next.splice(draggedIndex, 1);
      if (!moved) {
        return;
      }
      next.splice(insertAt, 0, moved);
      Services.prefs.setCharPref(lazy.LAUNCHER_PREFS.order, next.join(","));
    },
  };

  window.SvalAppearanceSettings = SvalAppearanceSettings;
}
