/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What a tool of a PDF's toolbar is set to: the popover its button opens. The
 * viewer keeps every value (`SvalPdfChild`), and this shows and changes them.
 *
 * A press on the page closes the popover and leaves the tool on, to draw or
 * highlight with. Escape and a press on the tool's button turn the tool off.
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalPopover } from "moz-src:///browser/components/sval/SvalPopover.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const pdfText = textFrom("sval/pdf.ftl");

const SVG_NS = "http://www.w3.org/2000/svg";

/**
 * Each tool's rows for the viewer's inputs, in their order, and the kind of
 * input each is. The page's process says only what an input is set to: one
 * that chose the kind could have the window make a file picker.
 */
const FIELDS = {
  highlight: { "highlight-thickness": "range" },
  text: { "text-color": "color", "text-size": "range" },
  draw: {
    "draw-color": "color",
    "draw-thickness": "range",
    "draw-opacity": "range",
  },
  comment: {},
  signature: {},
  image: {},
};

/**
 * @param {string} color What the page's process gave as a color.
 * @returns {string} It, or no color where it is something else.
 */
function colorOf(color) {
  return InspectorUtils.isValidCSSColor(color) ? color : "transparent";
}

/** The popovers of one tab's PDF tools. */
export class SvalPdfTool {
  #doc;
  #send;
  #buttonOf;
  #turnOff;
  #tool = null;
  /**
   * Whether the tool is still to be turned off: turning it off twice would
   * turn it on again.
   */
  #on = false;
  #drawn = "";
  #panel = null;
  /** @type {Map<string, object>} Each tool's popover, once opened. */
  #popovers = new Map();

  /**
   * @param {Document} doc
   * @param {object} options
   * @param {(name: string, data: object) => void} options.send Tells the
   *   viewer.
   * @param {(id: string) => Element} options.buttonOf The button a tool's
   *   popover opens from.
   * @param {(id: string) => void} options.turnOff
   */
  constructor(doc, { send, buttonOf, turnOff }) {
    this.#doc = doc;
    this.#send = send;
    this.#buttonOf = buttonOf;
    this.#turnOff = turnOff;
  }

  remove() {
    for (const { popup } of this.#popovers.values()) {
      popup.remove();
    }
  }

  #dismiss() {
    if (this.#on) {
      this.#on = false;
      this.#turnOff(this.#tool);
    }
  }

  /**
   * @param {string} tool
   * @returns {object} Its popover (`SvalPopover.create`).
   */
  #popoverOf(tool) {
    let popover = this.#popovers.get(tool);
    if (popover) {
      return popover;
    }
    const win = this.#doc.defaultView;
    // Heard at the window, ahead of the popup manager, which closes the
    // popover on the key and stops it (`nsXULPopupManager::KeyDown`).
    const onKey = event => {
      if (event.key === "Escape") {
        this.#dismiss();
      }
    };
    popover = SvalPopover.create(this.#doc, {
      className: "panel-no-padding",
      stem: { hang: true },
      // The press that closes it is the first of what is drawn on the page,
      // and the page keeps the focus.
      attributes: { consumeoutsideclicks: "false", noautofocus: "true" },
      onShown: () => win.addEventListener("keydown", onKey, true),
      onHidden: () => win.removeEventListener("keydown", onKey, true),
    });
    const { popup } = popover;
    popup.append(
      htmlElement(this.#doc, "div", {
        className: "sval-pdf-options",
        dataset: { tool },
      })
    );
    this.#doc.l10n.setAttributes(popup, `sval-pdf-popover-${tool}`);
    // On macOS the popover's window covers its button and takes the press on
    // it (`SvalStem`), which elsewhere reaches the button.
    popup.addEventListener("mousedown", event => {
      if (event.target !== popup || event.button !== 0) {
        return;
      }
      const box = this.#buttonOf(tool).getBoundingClientRect();
      const x = event.screenX - win.mozInnerScreenX;
      const y = event.screenY - win.mozInnerScreenY;
      if (x >= box.left && x < box.right && y >= box.top && y < box.bottom) {
        this.#dismiss();
      }
    });
    this.#popovers.set(tool, popover);
    return popover;
  }

  /**
   * @param {?object} options The tool that is on and what it is set to, as
   *   `SvalPdfChild` read them, or null while none is.
   * @param {boolean} focus Whether a tool just turned on takes the keyboard
   *   into its popover.
   */
  update(options, focus) {
    const tool = Object.hasOwn(FIELDS, options?.id) ? options.id : null;
    const opening = tool !== this.#tool;
    if (opening) {
      this.#popovers.get(this.#tool)?.close();
      this.#tool = tool;
      this.#on = !!tool;
      this.#drawn = "";
      this.#panel =
        tool && this.#popoverOf(tool).popup.querySelector(".sval-pdf-options");
    }
    if (!tool) {
      return;
    }
    this.#draw(options);
    if (opening) {
      this.#popoverOf(tool).openFrom(
        this.#buttonOf(tool),
        "bottomright topright",
        { focus }
      );
    }
  }

  #draw(options) {
    const tool = options.id;
    // The rows are drawn again only when there are others to draw, so a
    // slider keeps the pointer that drags it.
    const { fields, ...lists } = options;
    const names = Object.keys(FIELDS[tool]).filter(name => fields[name]);
    const drawn = JSON.stringify([lists, names]);
    if (drawn !== this.#drawn) {
      this.#drawn = drawn;
      const focused = this.#doc.activeElement?.dataset?.key;
      this.#panel.replaceChildren(...this.#rows(options));
      if (focused) {
        this.#panel
          .querySelector(`[data-key="${CSS.escape(focused)}"]`)
          ?.focus();
      }
    }
    for (const name of names) {
      const field = fields[name];
      const input = this.#panel.querySelector(`[data-field="${name}"]`);
      input.disabled = field.disabled;
      if (input.value !== field.value && !input.matches(":active")) {
        input.value = field.value;
      }
      if (name === "draw-opacity") {
        input.ariaValueText = pdfText("sval-pdf-option-draw-opacity-value", {
          percent: Math.round(field.value * 100),
        });
      }
    }
  }

  #rows(options) {
    const fields = Object.entries(FIELDS[options.id])
      .filter(([name]) => options.fields[name])
      .map(([name, type]) => this.#field(name, type, options.fields[name]));
    switch (options.id) {
      case "comment":
        return this.#comments(options.comments);
      case "signature":
        return [
          ...options.signatures.map(signature => this.#signature(signature)),
          this.#action("signature-new"),
        ];
      case "image":
        return [this.#action("image-new")];
      case "highlight":
        return [
          this.#colors(options.colors),
          ...fields,
          this.#showAll(options.showAll),
        ];
      default:
        return fields;
    }
  }

  #text(l10n, className = "") {
    return htmlElement(this.#doc, "span", {
      className,
      attrs: { "data-l10n-id": l10n },
    });
  }

  #button(className, key, onClick) {
    const button = htmlElement(this.#doc, "button", {
      className,
      dataset: { key },
      attrs: { type: "button" },
    });
    button.addEventListener("click", onClick);
    return button;
  }

  #click(key) {
    this.#send("Click", { key });
  }

  /**
   * Puts something in the page, which the popover gives the room to.
   *
   * @param {string} key What the viewer's button is pressed by.
   */
  #place(key) {
    this.#click(key);
    this.#popovers.get(this.#tool).close();
  }

  #field(name, type, { min, max, step, alpha }) {
    const input = htmlElement(this.#doc, "input", {
      className: `sval-pdf-${type}`,
      dataset: { field: name, key: name },
      attrs: { type },
    });
    if (type === "range") {
      Object.assign(input, { min, max, step });
    } else if (alpha) {
      input.setAttribute("alpha", "");
    }
    input.addEventListener("input", () =>
      this.#send("Set", { name, value: input.value })
    );
    return htmlElement(
      this.#doc,
      "label",
      { className: "sval-pdf-option" },
      this.#text(`sval-pdf-option-${name}`),
      input
    );
  }

  /**
   * @param {string} key One of `SvalPdfChild`'s actions.
   * @returns {Element} A row that starts it, such as adding an image.
   */
  #action(key) {
    const row = this.#button("sval-pdf-row", key, () => this.#place(key));
    row.append(this.#text(`sval-pdf-option-${key}`));
    return row;
  }

  #colors(colors) {
    const row = htmlElement(this.#doc, "div", {
      className: "sval-pdf-swatches",
      attrs: {
        role: "group",
        "data-l10n-id": "sval-pdf-option-highlight-color",
      },
    });
    for (const { key, name, color, on } of colors) {
      const swatch = this.#button("sval-pdf-swatch", key, () =>
        this.#click(key)
      );
      swatch.setAttribute("aria-pressed", on);
      swatch.style.setProperty("--swatch", colorOf(color));
      this.#doc.l10n.setAttributes(swatch, `sval-pdf-color-${name}`);
      row.append(swatch);
    }
    return row;
  }

  #showAll({ key, on }) {
    const toggle = htmlElement(this.#doc, "sval-switch", { dataset: { key } });
    toggle.checked = on;
    toggle.addEventListener("change", () => this.#click(key));
    return htmlElement(
      this.#doc,
      "label",
      { className: "sval-pdf-option" },
      this.#text("sval-pdf-option-show-highlights"),
      toggle
    );
  }

  #signature({ key, removeKey, description, viewBox, path, filled }) {
    const doc = this.#doc;
    const svg = doc.createElementNS(SVG_NS, "svg");
    svg.setAttribute("viewBox", viewBox);
    svg.setAttribute("aria-hidden", "true");
    svg.toggleAttribute("data-filled", filled);
    const line = doc.createElementNS(SVG_NS, "path");
    line.setAttribute("d", path);
    svg.append(line);
    const add = this.#button("sval-pdf-row", key, () => this.#place(key));
    add.append(svg, htmlElement(doc, "span", {}, description));
    const remove = this.#button("sval-pdf-button", removeKey, () =>
      this.#click(removeKey)
    );
    remove.dataset.control = "remove";
    doc.l10n.setAttributes(remove, "sval-pdf-option-signature-remove", {
      description,
    });
    return htmlElement(
      doc,
      "div",
      { className: "sval-pdf-signature" },
      add,
      remove
    );
  }

  #comments(comments) {
    if (!comments.length) {
      return [this.#text("sval-pdf-option-no-comments", "sval-pdf-none")];
    }
    return comments.map(({ key, date, text, color, on }) => {
      const row = this.#button("sval-pdf-comment", key, () => this.#click(key));
      row.setAttribute("aria-pressed", on);
      row.style.setProperty("--swatch", colorOf(color));
      row.append(
        htmlElement(this.#doc, "span", { className: "sval-pdf-date" }, date),
        htmlElement(
          this.#doc,
          "span",
          { className: "sval-pdf-words", attrs: { dir: "auto" } },
          text
        )
      );
      return row;
    });
  }
}
