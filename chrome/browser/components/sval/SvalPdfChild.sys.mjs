/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Reads and works the PDF viewer's own toolbar for the bar in the window
 * (`SvalPdf`).
 */

/** Where the toolbar shows: "window" or, in a web page's frame, "page". */
const TOOLBAR_ATTR = "data-sval-toolbar";

/** Each tool of the bar, and the viewer's button for it. */
const TOOLS = {
  comment: "editorCommentButton",
  signature: "editorSignatureButton",
  highlight: "editorHighlightButton",
  text: "editorFreeTextButton",
  draw: "editorInkButton",
  image: "editorStampButton",
};

/** Each other button and menu item of the bar, and the viewer's for it. */
const CONTROLS = {
  sidebar: "viewsManagerToggleButton",
  previous: "previous",
  next: "next",
  "zoom-out": "zoomOutButton",
  "zoom-in": "zoomInButton",
  print: "printButton",
  save: "downloadButton",
  present: "presentationMode",
  first: "firstPage",
  last: "lastPage",
  "rotate-right": "pageRotateCw",
  "rotate-left": "pageRotateCcw",
  "select-text": "cursorSelectTool",
  hand: "cursorHandTool",
  "scroll-page": "scrollPage",
  "scroll-vertical": "scrollVertical",
  "scroll-horizontal": "scrollHorizontal",
  "scroll-wrapped": "scrollWrapped",
  "spread-none": "spreadNone",
  "spread-odd": "spreadOdd",
  "spread-even": "spreadEven",
  properties: "documentProperties",
};

/** Each value a tool is set to, and the viewer's input for it. */
const FIELDS = {
  highlight: { "highlight-thickness": "editorFreeHighlightThickness" },
  text: {
    "text-color": "editorFreeTextColor",
    "text-size": "editorFreeTextFontSize",
  },
  draw: {
    "draw-color": "editorInkColor",
    "draw-thickness": "editorInkThickness",
    "draw-opacity": "editorInkOpacity",
  },
};

/** Each button of a tool's settings that there is one of. */
const ACTIONS = {
  "signature-new": "editorSignatureAddSignature",
  "image-new": "editorStampAddImage",
};

/**
 * What the viewer says on its event bus when a value of its toolbar changes
 * that changes no attribute: the page number, the count, the zoom and what
 * a tool is set to.
 */
const VIEWER_EVENTS = [
  "pagesinit",
  "pagesloaded",
  "pagechanging",
  "pagesedited",
  "scalechanging",
  "annotationeditorparamschanged",
];

/** The PDF page's side of its toolbar in the window. */
export class SvalPdfChild extends JSWindowActorChild {
  #queued = false;

  /** @type {Map<string, Element>} The buttons the window was last told of. */
  #keyed = new Map();
  /** @type {WeakMap<Element, string>} */
  #keys = new WeakMap();
  #lastKey = 0;

  /**
   * Gives the toolbar to the window where the window takes it. Called by
   * `PdfStreamConverter` as the viewer's page starts, before the parser has
   * made any of it.
   */
  async start() {
    const win = this.contentWindow;
    const doc = this.document;
    const rooted = new Promise(resolve => {
      if (doc.documentElement) {
        resolve();
        return;
      }
      // Gecko tells only the browser's own listeners of the root element
      // (`DOMDocElementInserted`).
      const made = new win.MutationObserver(() => {
        if (doc.documentElement) {
          made.disconnect();
          resolve();
        }
      });
      made.observe(doc, { childList: true });
    });
    const parsed = new Promise(resolve =>
      doc.addEventListener("DOMContentLoaded", resolve, { once: true })
    );
    let inWindow = false;
    if (this.browsingContext === this.browsingContext.top) {
      try {
        inWindow = await this.sendQuery("SvalPdf:Open");
      } catch {
        // The page went away as it was asked.
        return;
      }
    }
    await rooted;
    doc.documentElement.setAttribute(
      TOOLBAR_ATTR,
      inWindow ? "window" : "page"
    );
    win.addEventListener("keydown", event => this.#onKey(event), true);
    if (!inWindow) {
      return;
    }
    await parsed;
    if (!this.contentWindow) {
      return;
    }

    // A page kept for Back takes its bar along, and shows it again.
    win.addEventListener("pagehide", () =>
      this.sendAsyncMessage("SvalPdf:Close")
    );
    win.addEventListener("pageshow", event => {
      if (event.persisted) {
        this.sendQuery("SvalPdf:Open").then(
          () => this.#tell(),
          () => {}
        );
      }
    });

    // It goes with the page.
    const observer = new win.MutationObserver(() => this.#queue());
    observer.observe(this.document.getElementById("toolbarContainer"), {
      subtree: true,
      childList: true,
      characterData: true,
      attributes: true,
      attributeFilter: [
        "class",
        "disabled",
        "hidden",
        "aria-checked",
        "aria-expanded",
        "aria-pressed",
        "aria-selected",
      ],
    });

    const app = Cu.waiveXrays(win).PDFViewerApplication;
    const changed = Cu.exportFunction(() => this.#queue(), win);
    app.initializedPromise.then(
      Cu.exportFunction(() => {
        // The page can go before its viewer is ready.
        if (Cu.isDeadWrapper(app)) {
          return;
        }
        for (const name of VIEWER_EVENTS) {
          app.eventBus.on(name, changed);
        }
        this.#queue();
      }, win)
    );
  }

  /**
   * Escape turns off the tool that is on. A dialog over the page takes the
   * key first, and so does what is being typed or is selected on the page,
   * which the viewer finishes and leaves the tool on for the next one.
   *
   * @param {KeyboardEvent} event
   */
  #onKey(event) {
    const doc = this.document;
    if (
      event.key !== "Escape" ||
      event.isComposing ||
      doc.querySelector(
        "dialog[open], .annotationEditorLayer .selectedEditor"
      ) ||
      doc.activeElement?.closest(".annotationEditorLayer > *")
    ) {
      return;
    }
    const button = Object.values(TOOLS)
      .map(id => doc.getElementById(id))
      .find(el => el?.getAttribute("aria-expanded") === "true");
    this.#press(button, false);
  }

  receiveMessage({ name, data }) {
    const doc = this.document;
    switch (name) {
      case "SvalPdf:Press":
        this.#press(
          doc.getElementById(TOOLS[data.id] ?? CONTROLS[data.id]),
          data.keyboard
        );
        break;
      case "SvalPdf:Click":
        this.#press(
          ACTIONS[data.key]
            ? doc.getElementById(ACTIONS[data.key])
            : this.#keyed.get(data.key),
          false
        );
        break;
      case "SvalPdf:Set": {
        const id = Object.values(FIELDS).find(ids => ids[data.name])[data.name];
        this.#set(doc.getElementById(id), data.value, "input");
        break;
      }
      case "SvalPdf:Page":
        this.#set(doc.getElementById("pageNumber"), data.value);
        break;
      case "SvalPdf:Zoom":
        this.#set(doc.getElementById("scaleSelect"), data.value);
        break;
    }
  }

  /**
   * Clicks one of the viewer's buttons, as the user's own click: full screen
   * and file pickers open only for one.
   *
   * @param {?Element} button
   * @param {boolean} keyboard Whether a key pressed the bar's button. The
   *   viewer reads a click's `detail` for it, and starts a new text box or
   *   opens a list with the focus in it.
   */
  #press(button, keyboard) {
    if (!button?.isConnected || button.disabled) {
      return;
    }
    const win = this.contentWindow;
    const input = win.windowUtils.setHandlingUserInput(true);
    try {
      this.document.notifyUserGestureActivation();
      button.dispatchEvent(
        new win.MouseEvent("click", {
          bubbles: true,
          cancelable: true,
          view: win,
          detail: keyboard ? 0 : 1,
        })
      );
    } finally {
      input.destruct();
    }
  }

  #set(field, value, type = "change") {
    field.value = value;
    field.dispatchEvent(new this.contentWindow.Event(type));
    // The viewer puts its own value back for one it can't use.
    this.#queue();
  }

  /** Tells the window once for all that changes in one turn. */
  #queue() {
    if (this.#queued) {
      return;
    }
    this.#queued = true;
    Promise.resolve().then(() => {
      this.#queued = false;
      this.#tell();
    });
  }

  /**
   * @param {Element} button One of a list the viewer makes and changes.
   * @returns {string} What the window presses it by, its own as long as it
   *   is there.
   */
  #keyOf(button) {
    let key = this.#keys.get(button);
    if (!key) {
      key = `item-${++this.#lastKey}`;
      this.#keys.set(button, key);
    }
    this.#keyed.set(key, button);
    return key;
  }

  /**
   * @param {string} id The tool that is on.
   * @returns {object} What it is set to, and the lists it offers.
   */
  #options(id) {
    const doc = this.document;
    const all = selector => [...doc.querySelectorAll(selector)];
    const options = { id, fields: {} };
    for (const [name, inputId] of Object.entries(FIELDS[id] ?? {})) {
      // The viewer drops the opacity where the color holds it.
      const input = doc.getElementById(inputId);
      if (input) {
        const { value, min, max, step, disabled } = input;
        const alpha = input.hasAttribute("alpha");
        options.fields[name] = {
          value,
          min,
          max,
          step,
          disabled,
          alpha,
        };
      }
    }
    this.#keyed.clear();
    switch (id) {
      case "highlight": {
        const showAll = doc.getElementById("editorHighlightShowAll");
        options.colors = all("#editorHighlightColorPicker [data-color]").map(
          button => ({
            key: this.#keyOf(button),
            name: button
              .getAttribute("data-l10n-id")
              .replace("pdfjs-editor-colorpicker-", ""),
            color: button.getAttribute("data-color"),
            on: button.getAttribute("aria-selected") === "true",
          })
        );
        options.showAll = {
          key: this.#keyOf(showAll),
          on: showAll.getAttribute("aria-pressed") === "true",
        };
        break;
      }
      case "signature":
        options.signatures = all(".toolbarAddSignatureButtonContainer").map(
          row => {
            const path = row.querySelector("path");
            return {
              key: this.#keyOf(row.querySelector(".toolbarAddSignatureButton")),
              removeKey: this.#keyOf(row.querySelector(".deleteButton")),
              description: row.querySelector("span").textContent,
              viewBox: row.querySelector("svg").getAttribute("viewBox"),
              path: path.getAttribute("d"),
              filled: path.classList.contains("contours"),
            };
          }
        );
        break;
      case "comment":
        options.comments = all(
          "#editorCommentsSidebarList > .sidebarComment:not(.noComments)"
        ).map(row => ({
          key: this.#keyOf(row),
          date: row.querySelector("time").textContent,
          text: row.querySelector(".sidebarCommentText").textContent,
          color: row.style.backgroundColor,
          on: row.classList.contains("selected"),
        }));
        break;
    }
    return options;
  }

  #tell() {
    if (!this.contentWindow) {
      return;
    }
    const get = id => this.document.getElementById(id);
    const page = get("pageNumber");
    const zoom = get("scaleSelect");
    const custom = get("customScaleOption").getAttribute("data-l10n-args");
    const controls = {};
    for (const [name, id] of Object.entries({ ...TOOLS, ...CONTROLS })) {
      const button = get(id);
      controls[name] = {
        disabled: button.disabled,
        hidden:
          button.classList.contains("hidden") || !!button.closest("[hidden]"),
        on:
          button.classList.contains("toggled") ||
          button.getAttribute("aria-expanded") === "true",
      };
    }
    const tool = Object.keys(TOOLS).find(id => controls[id].on);
    this.sendAsyncMessage("SvalPdf:State", {
      tool: tool ? this.#options(tool) : null,
      page: page.value,
      pages: Number(page.max) || 0,
      zoom: zoom.value,
      percent: Math.round(JSON.parse(custom).scale),
      notice: get(CONTROLS.sidebar).classList.contains(
        "pdfSidebarNotification"
      ),
      controls,
    });
  }
}
