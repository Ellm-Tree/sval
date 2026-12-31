/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The fields a workspace or group is made and edited with: a name, an emoji
 * and a colour. The workspace and group dialog (`new-workspace.js`) and first
 * run's Workspace step (`first-run.js`) draw the same fields, so a first
 * Workspace is named as every later one is. Their look is `new-workspace.css`
 * on `sval-dialog.css`'s field classes.
 *
 * The form only collects what was typed and chosen. What counts as a name, a
 * colour or an emoji is `SvalPanelModel`'s, applied by the caller. A classic
 * script in a chrome document, so the modules come through `ChromeUtils`.
 */

"use strict";

const SvalWorkspaceForm = (() => {
  const { SvalColorPicker } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalColorPicker.sys.mjs"
  );
  const { TRANSPARENCY_PREF, whySolid, windowMaterial } =
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalTransparency.sys.mjs"
    );

  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const text = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  ).textFrom("sval/panel.ftl");

  return class {
    /**
     * The fields' markup, in the order the dialog lays them out: the name
     * beside the emoji button, then the colours.
     *
     * @param {Document} doc
     * @returns {Element[]}
     */
    static fields(doc) {
      return [
        htmlElement(
          doc,
          "div",
          { attrs: { class: "sval-nw-row" } },
          htmlElement(
            doc,
            "div",
            { attrs: { class: "sval-dialog-field sval-nw-name-field" } },
            htmlElement(
              doc,
              "label",
              { attrs: { class: "sval-dialog-label", for: "sval-nw-name" } },
              text("panel-name-field")
            ),
            htmlElement(doc, "sval-field", {
              attrs: {
                class: "sval-dialog-input sval-nw-name",
                id: "sval-nw-name",
                autocomplete: "off",
              },
            })
          ),
          htmlElement(
            doc,
            "div",
            { attrs: { class: "sval-dialog-field" } },
            htmlElement(
              doc,
              "span",
              {
                attrs: {
                  class: "sval-dialog-label",
                  id: "sval-nw-emoji-label",
                },
              },
              text("panel-form-emoji")
            ),
            htmlElement(
              doc,
              "sval-button",
              {
                attrs: {
                  class: "sval-nw-emoji",
                  "aria-labelledby": "sval-nw-emoji-label sval-nw-emoji-value",
                },
              },
              htmlElement(doc, "span", {
                attrs: {
                  class: "sval-nw-emoji-value",
                  id: "sval-nw-emoji-value",
                },
              })
            )
          )
        ),
        // Filled by the colour section (`SvalColorPicker`).
        htmlElement(doc, "div", {
          attrs: { class: "sval-dialog-field sval-nw-color" },
        }),
      ];
    }

    /**
     * Binds the fields {@link fields} drew inside `root`.
     *
     * @param {Element} root What holds the fields.
     * @param {object} options
     * @param {boolean} [options.tintsWindow] Whether the colour is a
     *   workspace's, which tints its window: each swatch is then filled with
     *   the window's colour, and otherwise with a group's block.
     * @param {object} [options.blockSurface] The window a group's block sits
     *   on (`SvalColor.groupBlock`); Sval's untinted one when absent.
     * @param {string} [options.name] What the fields start with.
     * @param {string|object|null} [options.color]
     * @param {number} [options.transparency] A Workspace's.
     * @param {string} [options.emoji]
     * @param {Function} [options.onChange] Called with the field that changed,
     *   `name`, `color` or `emoji`, and for `color` whether the change is
     *   done (false while a drag goes on).
     * @param {Function} [options.onPickEmoji] Called when the emoji button is
     *   pressed.
     * @param {Function} [options.onOpenSettings] Called when the link to
     *   Settings beside a Transparency turned off there is followed; no link
     *   without it.
     * @param {object} [options.panel] For a group, the `SvalPanel` of the
     *   window it is in, whose rows draw the colour section's sample of the
     *   group's block; no sample without it.
     * @param {number[]} [options.desktop] The desktop theme's background a
     *   Workspace's window may start from (`SvalColorPicker`).
     * @param {object} [options.desktopStart] The Workspace's desktop start
     *   on this device (`SvalLocalSettings.desktopStart`).
     * @param {Window} [options.appearance] The window whose light or dark
     *   appearance the colours are drawn for, where the page's own scheme
     *   is fixed; the page's window when absent.
     */
    constructor(
      root,
      {
        tintsWindow = false,
        blockSurface = null,
        name = "",
        color = null,
        transparency = 0,
        emoji = "",
        onChange = () => {},
        onPickEmoji = () => {},
        onOpenSettings = null,
        panel = null,
        desktop = null,
        desktopStart = null,
        appearance = null,
      } = {}
    ) {
      this._onChange = onChange;
      this._doc = root.ownerDocument;
      this.els = {
        name: root.querySelector(".sval-nw-name"),
        emoji: root.querySelector(".sval-nw-emoji"),
        emojiValue: root.querySelector(".sval-nw-emoji-value"),
      };
      this.els.name.value = name;
      /** @type {string} The chosen emoji, or "". */
      this._emoji = emoji;
      const win = this._doc.defaultView;
      const schemed = appearance ?? win;
      this.picker = new SvalColorPicker(root.querySelector(".sval-nw-color"), {
        kind: tintsWindow ? "workspace" : "group",
        color,
        transparency,
        context: () => ({
          scheme: schemed.matchMedia("(prefers-color-scheme: dark)").matches
            ? "dark"
            : "light",
          more: win.matchMedia("(prefers-contrast: more)").matches,
          on: blockSurface,
          seeThrough: windowMaterial(win),
        }),
        whySolid: () => whySolid(win),
        onOpenSettings,
        onChange: ({ done }) => this._onChange("color", done),
        desktop,
        desktopStart,
        preview:
          panel && !tintsWindow
            ? {
                paint: (row, tint) => panel.applyAccent(row, tint),
                name: () =>
                  this.name.trim() ||
                  panel._untitled(panel._modules.SvalTree.GROUP),
                tab: panel.tabPlaceholder(null),
                window: panel.blockWindow(),
              }
            : null,
      });
      this.els.colors = root.querySelector(".sval-nw-colors");
      // The swatches and the wheel are drawn for the appearance, so they
      // follow it. `schemed` can outlive the page, so its listener goes
      // with the page.
      const gone = new win.AbortController();
      for (const [from, query] of [
        [schemed, "(prefers-color-scheme: dark)"],
        [win, "(prefers-contrast: more)"],
        [win, "(prefers-reduced-transparency: reduce)"],
      ]) {
        from
          .matchMedia(query)
          .addEventListener("change", () => this.picker.refresh(), {
            signal: gone.signal,
          });
      }
      // Settings can be open in another window while this dialog is.
      const onTransparency = () => this.picker.refresh();
      Services.prefs.addObserver(TRANSPARENCY_PREF, onTransparency);
      win.addEventListener(
        "unload",
        () => {
          gone.abort();
          Services.prefs.removeObserver(TRANSPARENCY_PREF, onTransparency);
        },
        { once: true }
      );
      this._syncEmoji();

      this.els.name.addEventListener("input", () => {
        this.showNameError("");
        this.picker.refreshSample();
        this._onChange("name");
      });
      this.els.emoji.addEventListener("click", () => onPickEmoji());
    }

    /** @returns {string} what the name field holds. */
    get name() {
      return this.els.name.value;
    }

    /** @returns {string|object|null} the chosen colour. */
    get color() {
      return this.picker.color;
    }

    /**
     * @returns {string|object|null} the colour the window is drawn in with
     *   the choice made (`SvalColorPicker.windowColor`).
     */
    get windowColor() {
      return this.picker.windowColor;
    }

    /** @returns {object|null} how the window takes the desktop's theme. */
    get desktopStart() {
      return this.picker.desktopStart;
    }

    /** @returns {number} the chosen transparency, as a save stores it. */
    get transparency() {
      return this.picker.chosenTransparency;
    }

    /** @returns {string} the chosen emoji, or "". */
    get emoji() {
      return this._emoji;
    }

    /** @param {string} value An emoji, or "" for none. */
    set emoji(value) {
      this._emoji = value;
      this._syncEmoji();
      this._onChange("emoji");
    }

    _syncEmoji() {
      this.els.emojiValue.textContent =
        this._emoji || text("panel-form-emoji-add");
      this.els.emojiValue.toggleAttribute("data-empty", !this._emoji);
    }

    /**
     * Shows why the fields cannot be taken on the name field, or clears it.
     *
     * @param {string} error "" for none.
     */
    showNameError(error) {
      this.els.name.error = error;
    }

    /**
     * Refuses a blank name, saying so under the field and putting focus
     * there.
     *
     * @returns {boolean} whether the name is one the caller can take.
     */
    checkName() {
      if (this.els.name.value.trim()) {
        return true;
      }
      this.showNameError(text("panel-form-name-empty"));
      this.els.name.focus();
      return false;
    }
  };
})();
