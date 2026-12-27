/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The toolbar above a tab's PDF. It stands over the page as Find in Page's
 * bar does, in the window's own colour, with the page's rounded frame
 * starting under it (`sval-pdf-bar.css`). It holds no state of its own: it
 * shows what the viewer last said, and sends each press to it (`SvalPdf`).
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { shortcutText } from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";
import { SvalMenu } from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { SvalPdfTool } from "moz-src:///browser/components/sval/SvalPdfTool.sys.mjs";
import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";

const FTL = "sval/pdf.ftl";
const SHEET = "chrome://browser/content/sval/sval-pdf-bar.css";

/** The tools that mark the PDF up, in the bar's order. */
const TOOLS = ["comment", "signature", "highlight", "text", "draw", "image"];

/**
 * The button the keyboard goes to from one that has nothing more to do, as
 * Previous page on the first page: a disabled button loses the focus.
 */
const PARTNERS = {
  previous: "next",
  next: "previous",
  "zoom-in": "zoom-out",
  "zoom-out": "zoom-in",
};

/** What each control changes that a screen reader is told of. */
const SAID = {
  previous: "page",
  next: "page",
  first: "page",
  last: "page",
  "zoom-in": "zoom",
  "zoom-out": "zoom",
};

/** The zoom menu's sizes, as the viewer names them. */
const FITS = ["auto", "page-actual", "page-fit", "page-width"];
const PERCENTS = [50, 75, 100, 125, 150, 200, 300, 400];

/** The menu's choices of which one is on. */
const CHOICES = [
  ["select-text", "hand"],
  ["scroll-vertical", "scroll-horizontal", "scroll-wrapped", "scroll-page"],
  ["spread-none", "spread-odd", "spread-even"],
];

/** The window's own keys for what a menu item does. */
const WINDOW_KEYS = { print: "printKb", save: "key_savePage" };

const MAC = AppConstants.platform === "macosx";

/** The keys the viewer itself takes (`onKeyDown` in `viewer.mjs`). */
const VIEWER_KEYS = {
  present: { key: "P", modifiers: "accel,alt" },
  first: MAC
    ? { keycode: "VK_UP", modifiers: "accel" }
    : { keycode: "VK_HOME" },
  last: MAC
    ? { keycode: "VK_DOWN", modifiers: "accel" }
    : { keycode: "VK_END" },
  "rotate-right": { key: "R" },
  "rotate-left": { key: "R", modifiers: "shift" },
  "select-text": { key: "S" },
  hand: { key: "H" },
};

/**
 * @param {string} id A menu item's id.
 * @returns {object} What shows its key (`SvalMenu`).
 */
function keyOf(id) {
  if (WINDOW_KEYS[id]) {
    return { key: { id: WINDOW_KEYS[id] } };
  }
  const key = VIEWER_KEYS[id];
  return key ? { key, acceltext: shortcutText(key) } : {};
}

/** @type {WeakSet<Window>} The windows that have the bar's sheet. */
const dressed = new WeakSet();

/** One tab's PDF toolbar. */
export class SvalPdfBar {
  #browser;
  #doc;
  #send;
  #state = null;
  #buttons = new Map();
  #tool;
  #focusTool = false;
  /** What the user just changed here: "page", "zoom" or nothing. */
  #changing = null;

  /** @type {Element} */
  element;

  /**
   * @param {Element} browser The tab's browser.
   * @param {Element} container Its `.browserContainer`.
   * @param {(name: string, data: object) => void} send Tells the viewer.
   */
  constructor(browser, container, send) {
    this.#browser = browser;
    this.#doc = browser.ownerDocument;
    this.#send = send;
    const win = browser.documentGlobal;
    win.MozXULElement.insertFTLIfNeeded(FTL);
    if (!dressed.has(win)) {
      dressed.add(win);
      win.windowUtils.loadSheetUsingURIString(
        SHEET,
        win.windowUtils.AUTHOR_SHEET
      );
    }
    this.element = this.#build();
    container.prepend(this.element);
    this.#tool = new SvalPdfTool(this.#doc, {
      send,
      buttonOf: id => {
        const button = this.#buttons.get(id);
        return button.getClientRects().length
          ? button
          : this.element.querySelector('[data-control="more"]');
      },
      turnOff: id => {
        this.#send("Press", { id, keyboard: false });
        this.#buttons.get(id).setAttribute("aria-pressed", "false");
      },
    });
  }

  remove() {
    this.#tool.remove();
    this.element.remove();
  }

  /**
   * @param {?object} state What `SvalPdfChild` read from the viewer.
   */
  update(state) {
    // The page's last word can come after its window has closed.
    if (!state || !this.#doc.defaultView) {
      return;
    }
    const before = this.#state;
    this.#state = state;
    // The viewer has the count of a PDF it is opening before it has a page of
    // it on screen, and is on page 0 until then.
    const ready = state.pages > 0 && Number(state.page) > 0;
    this.element.toggleAttribute("data-ready", ready);
    // First, so a tool's button is under its popover's stem before it lights.
    this.#tool.update(state.tool, this.#focusTool);
    if (state.tool) {
      this.#focusTool = false;
    }
    const focused = this.#doc.activeElement;
    for (const [id, button] of this.#buttons) {
      const { disabled, hidden, on } = state.controls[id];
      button.disabled = disabled || !ready;
      button.hidden = hidden;
      if (button.hasAttribute("aria-pressed")) {
        button.setAttribute("aria-pressed", on);
      }
    }
    const stuck = Object.keys(PARTNERS).find(
      id => this.#buttons.get(id) === focused && focused.disabled
    );
    if (stuck) {
      this.#buttons.get(PARTNERS[stuck]).focus();
    }
    const sidebar = this.#buttons.get("sidebar");
    sidebar.toggleAttribute("data-notice", state.notice);
    this.#doc.l10n.setAttributes(
      sidebar,
      state.notice ? "sval-pdf-sidebar-notice" : "sval-pdf-sidebar"
    );

    const page = this.element.querySelector(".sval-pdf-page");
    if (this.#doc.activeElement !== page) {
      page.value = state.page;
    }
    this.#doc.l10n.setAttributes(
      this.element.querySelector(".sval-pdf-pages"),
      "sval-pdf-pages",
      { count: state.pages }
    );
    const zoom = this.element.querySelector(".sval-pdf-zoom-value");
    if (FITS.includes(state.zoom)) {
      this.#doc.l10n.setAttributes(zoom, `sval-pdf-zoom-${state.zoom}`);
    } else {
      this.#doc.l10n.setAttributes(zoom, "sval-pdf-zoom-percent", {
        percent: this.#percent(),
      });
    }
    this.#announce(before);
  }

  /**
   * Tells a screen reader the page or the zoom the user just changed here,
   * which shows beside the button they are still on.
   *
   * @param {?object} before The state before this one.
   */
  #announce(before) {
    const { page, pages, zoom, percent } = this.#state;
    const { A11yUtils } = this.#doc.defaultView;
    if (this.#changing === "page" && page !== before?.page) {
      A11yUtils.announce({
        id: "sval-pdf-said-page",
        args: { page, count: pages },
      });
    } else if (
      this.#changing === "zoom" &&
      (zoom !== before?.zoom || percent !== before?.percent)
    ) {
      A11yUtils.announce(
        FITS.includes(zoom)
          ? { id: `sval-pdf-zoom-${zoom}` }
          : { id: "sval-pdf-zoom-percent", args: { percent: this.#percent() } }
      );
    } else {
      return;
    }
    this.#changing = null;
  }

  #percent() {
    const { zoom, percent } = this.#state;
    return zoom === "custom" ? percent : Math.round(Number(zoom) * 100);
  }

  #build() {
    const doc = this.#doc;
    const group = (name, ...children) =>
      htmlElement(doc, "div", { className: `sval-pdf-${name}` }, ...children);

    const page = htmlElement(doc, "input", {
      className: "sval-pdf-page",
      attrs: {
        type: "text",
        inputmode: "numeric",
        autocomplete: "off",
        "data-l10n-id": "sval-pdf-page",
      },
    });
    page.addEventListener("focus", () => page.select());
    page.addEventListener("keydown", event => {
      if (event.key === "Enter") {
        this.#changing = "page";
        this.#send("Page", { value: page.value });
        this.#browser.focus();
      } else if (event.key === "Escape") {
        event.preventDefault();
        this.#browser.focus();
      }
    });
    page.addEventListener("blur", () => {
      page.value = this.#state?.page ?? "";
    });

    const zoom = htmlElement(
      doc,
      "button",
      {
        className: "sval-pdf-zoom",
        attrs: { "data-l10n-id": "sval-pdf-zoom", "aria-haspopup": "menu" },
      },
      htmlElement(doc, "span", {
        attrs: { hidden: "", "data-l10n-id": "sval-pdf-zoom-name" },
      }),
      htmlElement(doc, "span", { className: "sval-pdf-zoom-value" })
    );
    zoom.ariaLabelledByElements = [...zoom.children];
    zoom.addEventListener("click", () => this.#openZoom(zoom));

    const more = this.#iconButton("more");
    more.setAttribute("aria-haspopup", "menu");
    more.addEventListener("click", () => this.#openMore(more));

    return htmlElement(
      doc,
      "div",
      {
        className: "sval-pdf-bar",
        attrs: { role: "toolbar", "data-l10n-id": "sval-pdf-bar" },
      },
      group(
        "start",
        this.#control("sidebar", true),
        group("step", this.#control("previous"), this.#control("next")),
        group(
          "place",
          page,
          htmlElement(doc, "span", { className: "sval-pdf-pages" })
        )
      ),
      group(
        "middle",
        this.#control("zoom-out"),
        zoom,
        this.#control("zoom-in")
      ),
      group(
        "end",
        group("tools", ...TOOLS.map(id => this.#control(id, true))),
        group("file", this.#control("print"), this.#control("save")),
        more
      )
    );
  }

  /**
   * @param {string} id
   * @returns {Element}
   */
  #iconButton(id) {
    return htmlElement(this.#doc, "button", {
      className: "sval-pdf-button",
      dataset: { control: id },
      attrs: { "data-l10n-id": `sval-pdf-${id}` },
    });
  }

  /**
   * A button that presses one of the viewer's.
   *
   * @param {string} id
   * @param {boolean} [toggles] Whether it stays pressed while on.
   * @returns {Element}
   */
  #control(id, toggles = false) {
    const button = this.#iconButton(id);
    button.disabled = true;
    if (toggles) {
      button.setAttribute("aria-pressed", "false");
    }
    if (TOOLS.includes(id)) {
      button.setAttribute("aria-haspopup", "dialog");
      button.setAttribute("aria-expanded", "false");
    }
    button.addEventListener("click", event =>
      this.#press(id, event.detail === 0)
    );
    this.#buttons.set(id, button);
    return button;
  }

  /**
   * @param {string} id
   * @param {boolean} keyboard
   */
  #press(id, keyboard) {
    this.#changing = SAID[id] ?? null;
    this.#send("Press", { id, keyboard });
    const tool = TOOLS.includes(id);
    // A key that turns a tool on goes on to what the tool is set to. Text's
    // starts a text box in the page, which takes the typing.
    this.#focusTool =
      tool && keyboard && id !== "text" && !this.#state.controls[id].on;
    if (
      (tool && (!keyboard || id === "text")) ||
      id === "sidebar" ||
      id === "properties"
    ) {
      this.#browser.focus();
    }
  }

  #openZoom(button) {
    const { zoom } = this.#state;
    const choices = [
      ...FITS.map(value => ({
        value,
        l10n: { id: `sval-pdf-zoom-item-${value}` },
      })),
      "separator",
      ...PERCENTS.map(percent => ({
        value: String(percent / 100),
        l10n: { id: "sval-pdf-zoom-item-percent", args: { percent } },
      })),
    ];
    SvalMenu.create(this.#doc, {
      name: "sval-pdf-zoom-menu",
      stem: { hang: true },
      transient: true,
      items: choices.map(choice =>
        choice === "separator"
          ? choice
          : {
              id: choice.value,
              l10n: choice.l10n,
              type: "radio",
              checked: choice.value === zoom,
            }
      ),
      onCommand: value => {
        this.#changing = "zoom";
        this.#send("Zoom", { value });
      },
    }).openFrom(button, "after_start");
  }

  #openMore(button) {
    const { controls } = this.#state;
    const item = (id, more) => ({
      id,
      l10n: { id: `sval-pdf-item-${id}` },
      disabled: controls[id].disabled,
      hidden: controls[id].hidden,
      ...keyOf(id),
      ...more,
    });
    // What a narrow bar has no room for is here instead.
    const left = ids =>
      ids
        .filter(id => !this.#buttons.get(id).getClientRects().length)
        .map(id =>
          TOOLS.includes(id)
            ? item(id, { type: "checkbox", checked: controls[id].on })
            : item(id)
        );
    SvalMenu.create(this.#doc, {
      name: "sval-pdf-menu",
      stem: { hang: true },
      transient: true,
      items: [
        ...left(TOOLS),
        "separator",
        ...left(["print", "save"]),
        "separator",
        item("present"),
        "separator",
        item("first"),
        item("last"),
        "separator",
        item("rotate-right"),
        item("rotate-left"),
        ...CHOICES.flatMap((ids, i) => [
          "separator",
          ...ids.map(id =>
            item(id, {
              type: "radio",
              checked: controls[id].on,
              attributes: { name: `sval-pdf-choice-${i}` },
            })
          ),
        ]),
        "separator",
        item("properties"),
      ],
      onCommand: id => this.#press(id, false),
    }).openFrom(button, "after_end");
  }
}
