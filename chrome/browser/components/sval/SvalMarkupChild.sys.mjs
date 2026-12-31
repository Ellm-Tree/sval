/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Markup's side in the page (markup spec §3, §4, §5): it finds each
 * note's anchor, draws the highlights, markers and the one open card, and
 * runs the mode in which a person makes them. `SvalMarkupParent` reads and
 * writes them.
 *
 * Everything is drawn in the document's anonymous content, which the page's
 * scripts can't reach, and highlights are the text's rectangles, as the find
 * bar's Highlight All draws them (`FinderHighlighter`). Every event bound for
 * what Markup draws, and every pointer and key event while the mode is on,
 * is taken at the window root, as the element picker takes them
 * (`SvalElementPickerChild`), so the page never sees a key typed in a card
 * or a click on a marker.
 *
 * A note being made is a draft, drawn and held here alone until it is
 * saved: Enter or the card's Save saves it, and Esc lets it go.
 */

import {
  describeElement,
  describeRange,
  findElement,
  findQuote,
  fragmentNamesElement,
  labelOf,
} from "moz-src:///browser/components/sval/SvalMarkupAnchors.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { setTimeout } from "resource://gre/modules/Timer.sys.mjs";
import { AWAY_LABELS } from "moz-src:///browser/components/sval/SvalMarkupRecord.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import { whenOf } from "moz-src:///browser/components/sval/SvalMarkupWhen.sys.mjs";
import { unpack } from "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs";
import {
  SvalDepthSlider,
  SvalElementPointing,
  h,
} from "moz-src:///browser/components/sval/SvalElementPointing.sys.mjs";
import {
  nameOf,
  selectorFor,
  stops as stopsOf,
} from "moz-src:///browser/components/sval/SvalElementCandidates.sys.mjs";

const STYLESHEETS = [
  "chrome://browser/content/sval/sval-element-picker.css",
  "chrome://browser/content/sval/sval-markup.css",
];

// Taken at the window root when bound for markup, and every one while the
// mode is on.
const TAKEN = [
  "click",
  "dblclick",
  "auxclick",
  "contextmenu",
  "mousedown",
  "mouseup",
  "mousemove",
  "pointerdown",
  "pointerup",
  "pointermove",
  "pointerover",
  "pointerout",
  "mouseover",
  "mouseout",
  "touchstart",
  "touchmove",
  "touchend",
  "keydown",
  "keypress",
  "keyup",
  "input",
  "beforeinput",
  "change",
  "paste",
  "copy",
  "cut",
  "focusin",
  "focusout",
];
// Heard, never taken.
const WATCHED = ["scroll", "resize", "pagehide"];
// Gecko asserts when a `pointerdown` is cancelled (`WidgetEventImpl.cpp`, as
// the element picker notes), so it is stopped and left uncancelled.
const NOT_CANCELLED = new Set([
  "pointerdown",
  "contextmenu",
  "focusin",
  "focusout",
]);
// What a card's fields and controls do with an event themselves.
const OWN_DEFAULTS = new Set([
  "mousedown",
  "mouseup",
  "keydown",
  "keypress",
  "keyup",
  "input",
  "beforeinput",
  "change",
  "paste",
  "copy",
  "cut",
]);

// How far the pointer moves before a press is a drag across text.
const DRAG_SLOP = 4;
// The card's tail, which points at its anchor while the card sits beside
// it (Floating UI's `FloatingArrow` proportions): its length out of the card,
// and its least distance from the card's rounded corners.
const TAIL = 6;
const TAIL_PADDING = 18;
// The room between a card and its anchor: the tail and a little air.
const CARD_GAP = TAIL + 4;
// How far from its anchor the tail alone ties a card to it. Farther, a curve
// runs on from the tail's tip.
const TAIL_REACH = 48;
const EDGE = 8;
// A card's width, and the height it is placed with before it is drawn.
const CARD_WIDTH = 300;
const CARD_HEIGHT = 180;
// A marker's tab, which grows out of the page area's edge: its width, its
// height, and the step between page notes' tabs, stacked from the top inset.
const MARKER_WIDTH = 30;
const MARKER_HEIGHT = 34;
const PAGE_TOP = 8;
const MARKER_GAP = 4;
const PAGE_STEP = MARKER_HEIGHT + MARKER_GAP;
const text = textFrom("sval/markup.ftl");

/**
 * @returns {object} What the element tool's outline says, in the element
 *   picker's words.
 */
const pointingCopy = () => ({
  title: text("markup-pointing-title"),
  choose: text("markup-pointing-choose"),
  verb: text("markup-pointing-verb"),
  icon: "markup",
});

const DRAFT = "draft";

// How long a to-do just done takes to fade off the page.
const FADE_MS = 600;

// The Text tool's cursor over every part of the page. The selector stays in
// the page's own tree, so the cards and markers, in a tree of their own
// (`insertAnonymousContent`), keep theirs.
const CURSOR_SHEET = `data:text/css;charset=utf-8,${encodeURIComponent(
  "html, html *, html *::before, html *::after { cursor: text !important; }"
)}`;

/** The mode's tools: select text, pick an element, or note the page. */
const TOOLS = new Set(["text", "element", "page"]);

/** Markup in one web page's top document. */
export class SvalMarkupChild extends JSWindowActorChild {
  /** The markup the parent last sent. */
  #markup = [];
  /** id -> `{ range?, element?, page?, lost }`, as each was last found. */
  #anchors = new Map();
  /** A page note's id -> its marker's box, which its card points at. */
  #pageBoxes = new Map();
  /** Whether notes show outside the mode (the Markup tab's eye). */
  #shown = true;
  /** Whether every note shows open, as a bubble (the Markup tab's Open All). */
  #allOpen = false;
  /** The curves that tie open notes' bubbles to their anchors. */
  #bubbleLines = [];
  /** Whether done to-dos show (the sidebar's Completed To-dos switch). */
  #showDone = false;
  /** id -> each note's to-do state as last drawn, to see one become done. */
  #todoStates = new Map();

  /** The notes the parent was last told are hidden on the page now. */
  #hiddenSent = "";
  /** Ids of to-dos just done, fading off the page. */
  #fading = new Set();
  /** The colours of the Workspace the tab is in, for the card. */
  #colors = null;
  /** Whether the mode is on, and its tool: "text" or "element". */
  #mode = false;
  #tool = "text";
  /** The one card open: a note's id, {@link DRAFT}, or null. */
  #openId = null;
  /**
   * The note being made: `{ range }` for text, `{ stops, index }` for an
   * element, `{ page: true }` for a note on the page, with `offset` once it
   * is dragged. Null when none is.
   */
  #draft = null;
  /** The open card's choice of kind before it is saved: "todo" or "comment". */
  #kind = "todo";
  /** The card being dragged: `{ x, y, left, top }` at the press. */
  #dragging = null;
  /** A press in the mode: `{ x, y, caret, clicks }`, or null. */
  #press = null;
  #focusField = false;

  #content = null;
  #root = null;
  #layers = {};
  #card = null;
  /** The open card's element slider, and the stops it was laid out for. */
  #depth = null;
  #depthStops = null;
  /** Whether the pointer is moving the element slider's thumb. */
  #sliding = false;
  /** Whether the Text tool's cursor sheet is loaded in the page. */
  #cursorSheet = false;
  #pointing = null;
  #listening = false;
  #redrawQueued = false;
  #mutations = null;
  /** The text directives' ranges as the last link's notes found them. */
  #directiveRanges = [];

  /** What Markup draws in the page, for tests: the anonymous content's root. */
  get drawn() {
    return this.#content?.root ?? null;
  }

  handleEvent(event) {
    switch (event.type) {
      case "DOMContentLoaded":
        if (event.target === this.document) {
          this.#hello();
        }
        return;
      case "pagehide":
        if (event.target === this.document) {
          this.#teardown();
        }
        return;
      case "scroll":
      case "resize":
        this.#queueRedraw();
        return;
      // A click or a choice can open a menu by a checkbox's state alone,
      // which changes no attribute.
      case "click":
      case "change":
        this.#queueRedraw();
        break;
      // Over and out reach the page as its root for what Markup draws, so
      // a tab's tip follows the pointer's moves.
      case "mousemove":
      case "mouseout":
        this.#followTip(event);
        break;
    }
    this.#take(event);
  }

  receiveMessage(msg) {
    switch (msg.name) {
      case "Markup:Show":
        this.#markup = msg.data.markup ?? [];
        this.#shown = msg.data.shown !== false;
        this.#allOpen = !!msg.data.open;
        this.#showDone = !!msg.data.showDone;
        this.#fadeDone(msg.data.markup ?? []);
        this.#colors = msg.data.colors ?? null;
        if (
          this.#openId &&
          this.#openId !== DRAFT &&
          !this.#find(this.#openId)
        ) {
          this.#openId = null;
        }
        this.#placeAll();
        return null;
      case "Markup:Mode":
        this.#setMode(!!msg.data.on, msg.data.tool);
        return null;
      case "Markup:Reveal":
        this.#reveal(msg.data.id, !!msg.data.byUser);
        return null;
      case "Markup:Dismiss":
        this.#dismiss();
        return null;
      case "Markup:Close":
        if (this.#openId) {
          this.#close();
        }
        return null;
      case "Markup:Unpack":
        return this.#unpack(msg.data.data, !!msg.data.sameDocument);
      case "Markup:Directives":
        return this.#directives(msg.data.ids);
    }
    return null;
  }

  /**
   * The notes a link carries, unpacked and checked here, in the page's
   * sandboxed process (markup spec §7.3), or null. A link's notes show
   * exactly when Gecko applied its text directives (§7.2), which it finds
   * as the page parses and again once it has loaded.
   *
   * @param {string} data The link's `sval=`.
   * @param {boolean} sameDocument Whether the link took the page to a place
   *   within itself.
   * @returns {Promise<?Array>}
   */
  async #unpack(data, sameDocument) {
    if (!sameDocument && !this.#ranges().length) {
      await this.#loaded();
    }
    // A link within the page counts only when its own navigation applied
    // directives the page did not already have: a page that sets its own
    // address, by `pushState` or its hash, applies none.
    const now = this.#ranges();
    const fresh =
      now.length && (!sameDocument || !sameRanges(now, this.#directiveRanges));
    this.#directiveRanges = now;
    if (!fresh) {
      return null;
    }
    try {
      const packed = await unpack(data);
      // Markup draws the link's notes, so the browser's own highlights of
      // the link's text would only show the same words again.
      try {
        this.document.fragmentDirective.removeAllTextDirectives();
      } catch {}
      this.#directiveRanges = [];
      return packed;
    } catch (err) {
      SvalLog.warn(`markup: a link's notes refused: ${SvalLog.errorName(err)}`);
      return null;
    }
  }

  /**
   * The text directives a share of the notes `ids` carries, in page order
   * (markup spec §7.1): one for each text note the page shows, as Gecko
   * writes them for Copy Link to Highlight, so a browser without Sval
   * highlights them too. A share with no text note carries one for the
   * text before its first pin, or the page's first text, which Sval needs
   * to see the link applied (§7.2).
   *
   * @param {string[]} ids
   * @returns {Promise<string[]>}
   */
  async #directives(ids) {
    const wanted = new Set(ids);
    const directive = this.document.fragmentDirective;
    const out = [];
    let pin = null;
    for (const note of this.#markup) {
      const anchor = wanted.has(note.id) ? this.#anchors.get(note.id) : null;
      if (anchor?.range) {
        const made = await directive.createTextDirectiveForRanges([
          anchor.range,
        ]);
        if (made) {
          out.push(made);
        }
      } else if (anchor?.element) {
        pin ??= anchor.element;
      }
    }
    if (!out.length) {
      const range = textNear(this.document, pin);
      const made = range
        ? await directive.createTextDirectiveForRanges([range])
        : null;
      if (made) {
        out.push(made);
      }
    }
    return out;
  }

  /**
   * Resolves once the page has loaded and Gecko has made its last try at
   * the address's directives, which it makes after the load event
   * (`nsDocumentViewer::LoadComplete`), in the same task.
   *
   * @returns {Promise<void>}
   */
  #loaded() {
    if (this.document.readyState === "complete") {
      return Promise.resolve();
    }
    return new Promise(resolve =>
      this.contentWindow.addEventListener(
        "load",
        () => Services.tm.dispatchToMainThread(resolve),
        { once: true }
      )
    );
  }

  /** @returns {Range[]} The ranges Gecko applied the address's directives to. */
  #ranges() {
    return this.document.fragmentDirective?.getTextDirectiveRanges?.() ?? [];
  }

  didDestroy() {
    this.#teardown();
  }

  /**
   * Sends `name` to the parent. A frame or a load the page queued can run
   * once this actor has begun to go with its window, which no attribute
   * shows: the actor stops sending before its window global closes
   * (`JSActorManager::JSActorWillDestroy`), and the send throws
   * `InvalidStateError` (`JSWindowActorChild::SendRawMessage`). The parent
   * goes with the window, so there is no one to tell.
   *
   * @param {string} name
   * @param {object} data
   */
  #send(name, data) {
    try {
      this.sendAsyncMessage(name, data);
    } catch (err) {
      if (err.name !== "InvalidStateError") {
        throw err;
      }
    }
  }

  // ------------------------------------------------------------ the page

  #hello() {
    // The page's own directives, as it loaded with them: a link within the
    // page later counts only with directives these don't hold.
    this.#directiveRanges = this.#ranges();
    this.#loaded().then(() => {
      this.#directiveRanges = this.#ranges();
    });
    this.#send("Markup:Hello", {
      fragmentNamesElement: fragmentNamesElement(this.document),
    });
  }

  /** Finds every note's anchor, tells the parent, and draws. */
  #placeAll() {
    const doc = this.document;
    this.#anchors.clear();
    const order = [];
    const lost = [];
    const located = [];
    for (const note of this.#markup) {
      const selector = note.record?.target?.selector;
      if (!selector) {
        this.#anchors.set(note.id, { id: note.id, page: true, lost: false });
        order.push(note.id);
        continue;
      }
      const range = findQuote(doc, selector);
      const element = range ? null : findElement(doc, selector);
      if (!range && !element) {
        this.#anchors.set(note.id, { id: note.id, lost: true });
        lost.push(note.id);
        continue;
      }
      this.#anchors.set(note.id, { id: note.id, range, element, lost: false });
      located.push({ id: note.id, node: range?.startContainer ?? element });
    }
    // Page notes first, then the rest in the page's order.
    located.sort((a, b) => {
      if (a.node === b.node) {
        return 0;
      }
      const following =
        a.node.compareDocumentPosition(b.node) &
        a.node.DOCUMENT_POSITION_FOLLOWING;
      return following ? -1 : 1;
    });
    order.push(...located.map(l => l.id));
    this.#send("Markup:Placed", { order, lost });
    this.#syncListening();
    this.#redraw();
  }

  get #needed() {
    return this.#mode || (this.#shown && !!this.#markup.length);
  }

  #syncListening() {
    const root = this.docShell?.chromeEventHandler;
    if (!root) {
      return;
    }
    if (this.#needed && !this.#listening) {
      this.#listening = true;
      for (const type of [...TAKEN, ...WATCHED]) {
        root.addEventListener(type, this, true);
      }
      this.#mutations = new this.contentWindow.MutationObserver(() =>
        this.#queueRedraw()
      );
      // A page shows and hides a menu over a note's element by its
      // attributes as often as by its nodes.
      this.#mutations.observe(this.document, {
        childList: true,
        subtree: true,
        characterData: true,
        attributeFilter: ["class", "hidden", "open", "aria-expanded"],
      });
    } else if (!this.#needed && this.#listening) {
      this.#stopListening();
    }
  }

  #stopListening() {
    const root = this.docShell?.chromeEventHandler;
    if (root) {
      for (const type of [...TAKEN, ...WATCHED]) {
        root.removeEventListener(type, this, true);
      }
    }
    this.#mutations?.disconnect();
    this.#mutations = null;
    this.#listening = false;
  }

  #teardown() {
    this.#stopListening();
    // The document takes its sheets with it.
    this.#cursorSheet = false;
    if (this.#content) {
      try {
        this.document.removeAnonymousContent(this.#content);
      } catch {}
    }
    this.#content = null;
    this.#root = null;
    this.#card = null;
    this.#pointing = null;
  }

  // ------------------------------------------------------------- drawing

  #ensureLayers() {
    if (this.#root) {
      return;
    }
    const doc = this.document;
    this.#content = doc.insertAnonymousContent();
    this.#root = h(doc, "div", { class: "markup" });
    // In painting order. The element tool's outline, the element picker's
    // own (`overlay`), goes under the cards, so it never covers the one open.
    for (const name of [
      "highlights",
      "lines",
      "markers",
      "preview",
      "pointing",
      "bubbles",
      "cards",
      "tips",
    ]) {
      this.#layers[name] = h(doc, "div", {
        class: name === "pointing" ? "overlay pointing" : `layer ${name}`,
      });
      this.#root.append(this.#layers[name]);
    }
    this.#content.root.append(
      ...STYLESHEETS.map(href => h(doc, "link", { rel: "stylesheet", href })),
      this.#root
    );
  }

  #queueRedraw() {
    if (this.#redrawQueued || !this.contentWindow) {
      return;
    }
    this.#redrawQueued = true;
    this.contentWindow.requestAnimationFrame(() => {
      this.#redrawQueued = false;
      this.#redraw();
    });
  }

  #redraw() {
    if (!this.#needed) {
      if (this.#root) {
        for (const layer of Object.values(this.#layers)) {
          if (layer !== this.#layers.pointing) {
            layer.replaceChildren();
          }
        }
        this.#card = null;
      }
      return;
    }
    this.#ensureLayers();
    const doc = this.document;
    const win = this.contentWindow;
    this.#root.toggleAttribute("mode", this.#mode);
    this.#root.dataset.tool = this.#tool;
    for (const [name, value] of Object.entries(this.#colors ?? {})) {
      if (value) {
        this.#root.style.setProperty(`--ws-${name}`, value);
      }
    }
    const highlights = [];
    const markers = [];
    // Markers go on the side away from the scrollbar: the left of a
    // left-to-right page, the right of a right-to-left one.
    const rtl = win.getComputedStyle(doc.documentElement).direction === "rtl";
    const width = doc.documentElement.clientWidth;
    const markerX = rtl ? width - MARKER_WIDTH : 0;
    this.#pageBoxes.clear();
    let pageNotes = 0;
    // A page note has no place in the page, so its marker stacks at the
    // top of the markers' edge, and its card points at the marker.
    const stack = note => {
      const y = PAGE_TOP + MARKER_HEIGHT / 2 + pageNotes++ * PAGE_STEP;
      markers.push(this.#marker(note, markerX, y, rtl));
      this.#pageBoxes.set(
        note.id,
        new win.DOMRect(
          markerX,
          y - MARKER_HEIGHT / 2,
          MARKER_WIDTH,
          MARKER_HEIGHT
        )
      );
    };
    const detached = [];
    // The sidebar marks a note whose anchor is hidden now, every such note
    // whether drawn or not, and is told only when the set changes.
    const hidden = [];
    for (const note of this.#markup) {
      const anchor = this.#anchors.get(note.id);
      if (!anchor) {
        continue;
      }
      // A note whose anchor is gone, or takes no space now, as one in a
      // closed menu, stacks after the page notes, so every note shows
      // somewhere; it goes back beside its anchor once that shows again.
      const box = this.#ownBox(anchor);
      if (!anchor.page && !anchor.lost && !box) {
        hidden.push(note.id);
      }
      // Hidden notes stay hidden in the mode too, but for the one open.
      if (!this.#drawn(note)) {
        continue;
      }
      if (anchor.page) {
        stack(note);
        continue;
      }
      if (!box) {
        detached.push(note);
        continue;
      }
      highlights.push(...this.#marks(anchor, box, note));
      markers.push(this.#marker(note, markerX, box.top, rtl));
    }
    detached.forEach(stack);
    if (hidden.join() !== this.#hiddenSent) {
      this.#hiddenSent = hidden.join();
      this.#send("Markup:Hidden", { hidden });
    }
    if (this.#draft) {
      const anchor = this.#draftAnchor();
      highlights.push(...this.#marks(anchor, this.#boxOf(anchor), null));
    }
    this.#layers.highlights.replaceChildren(...highlights);
    // Tabs at one height stack down, each under the one before.
    let free = -Infinity;
    markers.sort((a, b) => parseFloat(a.style.top) - parseFloat(b.style.top));
    for (const marker of markers) {
      const y = Math.max(parseFloat(marker.style.top), free);
      marker.style.top = `${y}px`;
      free = y + MARKER_HEIGHT + MARKER_GAP;
    }
    this.#layers.markers.replaceChildren(...markers);
    // A tip names a tab drawn before; the new ones carry no hover.
    this.#layers.tips.replaceChildren();
    this.#drawBubbles();
    this.#drawCard();
  }

  /**
   * Whether a note shows on the page: notes show unless the eye hides them,
   * and a done to-do only with Completed To-dos on, or while it fades; the
   * note whose card is open always does.
   *
   * @param {object} note
   * @returns {boolean}
   */
  #drawn(note) {
    if (this.#openId === note.id) {
      return true;
    }
    if (!this.#shown) {
      return false;
    }
    return (
      note.todo !== "done" ||
      note.unreviewed ||
      this.#showDone ||
      this.#fading.has(note.id)
    );
  }

  /**
   * Fades off the page each to-do that has just been done, then lets it go.
   *
   * @param {object[]} markup What the parent sent.
   */
  #fadeDone(markup) {
    // A to-do done but not yet reviewed is still on the page, so it fades
    // once the user has seen it, as one checked off before their eyes does.
    const onPage = note =>
      note.todo === "done" && note.unreviewed ? "open" : note.todo;
    for (const note of markup) {
      if (
        onPage(note) === "done" &&
        this.#todoStates.get(note.id) === "open" &&
        !this.#showDone
      ) {
        this.#fading.add(note.id);
        setTimeout(() => {
          this.#fading.delete(note.id);
          this.#queueRedraw();
        }, FADE_MS);
      } else if (onPage(note) !== "done") {
        // Reopened, or back waiting for review, before its fade ended.
        this.#fading.delete(note.id);
      }
    }
    this.#todoStates = new Map(markup.map(note => [note.id, onPage(note)]));
  }

  #marks(anchor, box, note) {
    const attrs = {
      "data-id": note?.id ?? DRAFT,
      "data-todo": note?.todo ?? null,
      "data-fading": note && this.#fading.has(note.id) ? "" : null,
      "data-open": String(this.#openId === (note?.id ?? DRAFT)),
    };
    if (anchor.range) {
      return [...anchor.range.getClientRects()]
        .filter(r => r.width && r.height)
        .map(r => this.#box("highlight", r, attrs));
    }
    if (anchor.element && box && !covered(anchor.element, box)) {
      return [this.#box("pinned", box, attrs)];
    }
    return [];
  }

  #draftAnchor() {
    const draft = this.#draft;
    if (draft.page) {
      return { page: true };
    }
    if (draft.range) {
      return { range: draft.range };
    }
    return { element: draft.stops[draft.index] };
  }

  #boxOf(anchor) {
    if (!anchor) {
      return null;
    }
    return this.#ownBox(anchor) ?? this.#pageBoxes.get(anchor.id) ?? null;
  }

  /**
   * @param {?object} anchor
   * @returns {?DOMRect} The box of the text or element the anchor is on,
   *   or null when the page no longer has it or it takes no space now.
   */
  #ownBox(anchor) {
    if (!anchor || anchor.page || anchor.lost) {
      return null;
    }
    const rect = anchor.range
      ? anchor.range.getBoundingClientRect()
      : anchor.element?.getBoundingClientRect();
    return rect && (rect.width || rect.height) ? rect : null;
  }

  /**
   * What a detached note's card says of its anchor: that the page lost it,
   * or what it is pinned to and that it is hidden now.
   *
   * @param {object} note
   * @param {?object} anchor
   * @returns {?{why: string, text: string}} Null for a note beside its
   *   anchor, and for a page note.
   */
  #detachedLine(note, anchor) {
    if (!this.#detached(anchor)) {
      return null;
    }
    if (anchor.lost) {
      return { why: "lost", text: text(AWAY_LABELS.lost) };
    }
    const target = note.record?.target ?? {};
    const quote = target.selector?.find(
      s => s.type === "TextQuoteSelector"
    )?.exact;
    let line = text(AWAY_LABELS.hidden);
    if (target["sval:label"]) {
      line = text("markup-pinned-hidden", { what: target["sval:label"] });
    } else if (quote) {
      line = text("markup-pinned-quote-hidden", { quote: clip(quote) });
    }
    return { why: "hidden", text: line };
  }

  /**
   * @param {?object} anchor
   * @returns {boolean} Whether a note pinned in the page shows with the
   *   page notes instead (`#redraw`).
   */
  #detached(anchor) {
    return !!anchor && !anchor.page && !this.#ownBox(anchor);
  }

  #box(kind, rect, attrs = {}) {
    const el = h(this.document, "div", { class: kind, ...attrs });
    el.style.left = `${rect.left}px`;
    el.style.top = `${rect.top}px`;
    el.style.width = `${rect.width}px`;
    el.style.height = `${rect.height}px`;
    return el;
  }

  #marker(note, x, y, rtl) {
    const marker = h(this.document, "button", {
      class: "marker",
      "data-side": rtl ? "end" : "start",
      "data-id": note.id,
      "data-fading": this.#fading.has(note.id) ? "" : null,
      "data-page": String(!note.record?.target?.selector),
      "data-own": String(note.own),
      "data-shared": note.record?.["sval:shared"] ? "" : null,
      "data-todo": note.todo ?? null,
      "data-kind": kindOf(note),
      "aria-label": text(
        note.todo ? "markup-kind-todo" : "markup-kind-comment"
      ),
    });
    marker.style.left = `${x}px`;
    marker.style.top = `${y}px`;
    return marker;
  }

  // -------------------------------------------------------------- the card

  /** The note the open card is for, or null for a draft or none. */
  get #openNote() {
    return this.#openId && this.#openId !== DRAFT
      ? this.#find(this.#openId)
      : null;
  }

  /**
   * @param {string} id
   * @param {boolean} [byUser] Whether the user opened it, which is how a
   *   to-do someone else checked off is seen and may leave the page.
   */
  #open(id, byUser = false) {
    if (byUser && this.#find(id)?.unreviewed) {
      this.#send("Markup:Reviewed", { id });
    }
    if (this.#openId !== id) {
      this.#draft = null;
      this.#openId = id;
      const note = this.#find(id);
      this.#kind = note?.todo || !note ? "todo" : "comment";
      if (note && !note.todo && note.record?.body) {
        this.#kind = "comment";
      }
      this.#focusField = !!note?.own;
      this.#card?.remove();
      this.#card = null;
    }
    this.#redraw();
  }

  #close() {
    this.#openId = null;
    this.#draft = null;
    this.#pointing?.pointTo(null);
    this.#card?.remove();
    this.#card = null;
    this.#redraw();
  }

  #startDraft(draft) {
    this.#card?.remove();
    this.#card = null;
    this.#draft = draft;
    this.#openId = DRAFT;
    this.#kind = "todo";
    this.#focusField = true;
    this.#syncListening();
    this.#redraw();
  }

  #drawCard() {
    const note = this.#openNote;
    const draft = this.#openId === DRAFT ? this.#draft : null;
    let anchor = null;
    if (draft) {
      anchor = this.#draftAnchor();
    } else if (note) {
      anchor = this.#anchors.get(note.id);
    }
    if ((!note && !draft) || !anchor) {
      this.#card?.remove();
      this.#card = null;
      this.#layers.lines.replaceChildren(...this.#bubbleLines);
      return;
    }
    if (!this.#card) {
      this.#card = this.#buildCard();
      this.#layers.cards.append(this.#card);
    }
    this.#fillCard(this.#card, note, draft);
    const box = this.#boxOf(anchor);
    if (!this.#dragging) {
      // A detached note's card points at its marker in the stack: the
      // offset it was dragged to is from its anchor, which is not there.
      const offset = draft ? draft.offset : note.offset;
      const at = this.#detached(anchor)
        ? this.#place(box, null)
        : this.#place(this.#placedBy(anchor), offset);
      this.#card.style.left = `${at.x}px`;
      this.#card.style.top = `${at.y}px`;
    }
    this.#drawLine(box);
    if (this.#focusField) {
      this.#focusField = false;
      const field = this.#card.querySelector(".field");
      if (!field.hidden) {
        field.focus();
      }
    }
  }

  /**
   * The box a card is placed by: its anchor's, but for an element draft the
   * element first clicked, so widening the draft with the slider moves the
   * tail and leaves the card, and the slider under the pointer, where they
   * are.
   *
   * @param {?object} anchor
   * @returns {?DOMRect}
   */
  #placedBy(anchor) {
    const first = this.#openId === DRAFT ? this.#draft?.stops?.[0] : null;
    return first ? this.#boxOf({ element: first }) : this.#boxOf(anchor);
  }

  /**
   * The open card's place as an offset from `box`.
   *
   * @param {?DOMRect} box
   * @returns {?{x: number, y: number}}
   */
  #offsetFrom(box) {
    if (!box || !this.#card) {
      return null;
    }
    return {
      x: this.#card.offsetLeft - box.left,
      y: this.#card.offsetTop - box.top,
    };
  }

  /**
   * Where the card goes: at the offset from its anchor the person dragged it
   * to, else beside the anchor, never over it: to its right, else its left,
   * else below it, else above it. Always inside the page area. Beside it,
   * the card sits so its tail, near its corner, meets the anchor's middle.
   *
   * @param {?DOMRect} box
   * @param {?object} offset
   * @param {?Element} [el] What is placed: the card, or an open note's
   *   bubble.
   */
  #place(box, offset, el = this.#card) {
    const doc = this.document;
    const vw = doc.documentElement.clientWidth;
    const vh = this.contentWindow.innerHeight;
    const w = el?.offsetWidth || CARD_WIDTH;
    const hgt = el?.offsetHeight || CARD_HEIGHT;
    const clampX = x => Math.min(Math.max(x, EDGE), vw - w - EDGE);
    const clampY = y => Math.min(Math.max(y, EDGE), vh - hgt - EDGE);
    if (!box) {
      return { x: clampX(vw - w - EDGE), y: EDGE };
    }
    if (offset) {
      return { x: clampX(box.left + offset.x), y: clampY(box.top + offset.y) };
    }
    const y = clampY(box.top + box.height / 2 - TAIL_PADDING - TAIL);
    const x = clampX(box.left + box.width / 2 - TAIL_PADDING - TAIL);
    if (box.right + CARD_GAP + w <= vw - EDGE) {
      return { x: box.right + CARD_GAP, y };
    }
    if (box.left - CARD_GAP - w >= MARKER_WIDTH + EDGE) {
      return { x: box.left - CARD_GAP - w, y };
    }
    if (box.bottom + CARD_GAP + hgt <= vh - EDGE) {
      return { x, y: box.bottom + CARD_GAP };
    }
    return { x, y: clampY(box.top - CARD_GAP - hgt) };
  }

  /**
   * Ties the card to its anchor, with every open note's bubble's ties.
   *
   * @param {?DOMRect} box
   */
  #drawLine(box) {
    const tie = this.#card ? this.#tie(this.#card, box) : null;
    this.#layers.lines.replaceChildren(
      ...this.#bubbleLines,
      ...(tie ? [tie] : [])
    );
  }

  /**
   * What ties `el`, the card or a bubble, to its anchor: a tail on its edge
   * that points at it, and past {@link TAIL_REACH} a curve from the tail's
   * tip to a dot on the anchor, returned to draw. Neither while `el` covers
   * its anchor whole.
   *
   * @param {Element} el
   * @param {?DOMRect} box
   * @returns {?SVGElement} the curve, when there is one.
   */
  #tie(el, box) {
    const tail = el.querySelector(".tail");
    if (tail) {
      tail.hidden = true;
    }
    if (!box || !tail) {
      return null;
    }
    const tie = tieOf(el.getBoundingClientRect(), box);
    if (!tie) {
      return null;
    }
    tail.hidden = false;
    tail.dataset.side = tie.side;
    tail.style.setProperty("--along", `${tie.along}px`);
    if (tie.gap <= TAIL_REACH) {
      return null;
    }
    const { tip, to, horizontal } = tie;
    // Each end leaves its edge square to it.
    const bend = horizontal ? (to.x - tip.x) / 2 : (to.y - tip.y) / 2;
    const path = horizontal
      ? `M${tip.x},${tip.y} C${tip.x + bend},${tip.y} ${to.x - bend},${to.y} ${to.x},${to.y}`
      : `M${tip.x},${tip.y} C${tip.x},${tip.y + bend} ${to.x},${to.y - bend} ${to.x},${to.y}`;
    const ns = "http://www.w3.org/2000/svg";
    const doc = this.document;
    const svg = doc.createElementNS(ns, "svg");
    svg.setAttribute("class", "line");
    for (const kind of ["halo", "stroke"]) {
      const curve = doc.createElementNS(ns, "path");
      curve.setAttribute("class", kind);
      curve.setAttribute("d", path);
      svg.append(curve);
    }
    const dot = doc.createElementNS(ns, "circle");
    dot.setAttribute("cx", to.x);
    dot.setAttribute("cy", to.y);
    dot.setAttribute("r", 3.5);
    svg.append(dot);
    return svg;
  }

  /**
   * With every note open, each with text shows as a bubble where its card
   * would sit, but the one whose card is open. A bubble opens its card.
   */
  #drawBubbles() {
    const layer = this.#layers.bubbles;
    this.#bubbleLines = [];
    if (!this.#allOpen || !this.#shown) {
      layer.replaceChildren();
      return;
    }
    const doc = this.document;
    const bubbles = [];
    for (const note of this.#markup) {
      const anchor = this.#anchors.get(note.id);
      const said = note.record?.body?.value;
      if (!said || !anchor || note.id === this.#openId || !this.#drawn(note)) {
        continue;
      }
      const box = this.#boxOf(anchor);
      if (!box && !anchor.page) {
        continue;
      }
      const bubble = h(
        doc,
        "div",
        {
          class: "bubble",
          role: "button",
          tabindex: "0",
          "data-id": note.id,
          "data-fading": this.#fading.has(note.id) ? "" : null,
          "data-todo": note.todo ?? null,
          "aria-label": text(
            note.todo ? "markup-kind-todo" : "markup-kind-comment"
          ),
        },
        h(doc, "div", { class: "tail", hidden: "" }),
        h(
          doc,
          "span",
          { class: "bubble-head" },
          h(doc, "span", { class: "who" }, ...authorOf(doc, note, "")),
          stamp(h(doc, "time", { class: "when" }), note.record?.created)
        ),
        h(doc, "span", { class: "said" }, said)
      );
      // A detached note's bubble points at its marker in the stack: the
      // offset it was dragged to is from its anchor, which is not there.
      const offset = this.#detached(anchor) ? null : note.offset;
      bubbles.push({ bubble, box, offset });
    }
    layer.replaceChildren(...bubbles.map(b => b.bubble));
    // Top to bottom, each bubble not dragged anywhere moves down past any
    // it would cover.
    const placed = [];
    const gap = 6;
    for (const { bubble, box, offset } of bubbles) {
      const at = this.#place(box, offset, bubble);
      const w = bubble.offsetWidth;
      const hgt = bubble.offsetHeight;
      for (const other of offset ? [] : placed.toSorted((a, b) => a.y - b.y)) {
        if (
          at.x < other.x + other.w &&
          at.x + w > other.x &&
          at.y < other.y + other.h + gap &&
          at.y + hgt + gap > other.y
        ) {
          at.y = other.y + other.h + gap;
        }
      }
      placed.push({ x: at.x, y: at.y, w, h: hgt });
      bubble.style.left = `${at.x}px`;
      bubble.style.top = `${at.y}px`;
      const tie = this.#tie(bubble, box);
      if (tie) {
        this.#bubbleLines.push(tie);
      }
    }
  }

  #buildCard() {
    const doc = this.document;
    this.#depth = new SvalDepthSlider(doc, text("markup-depth-label"));
    this.#depthStops = null;
    const glyph = name => h(doc, "span", { class: `glyph ${name}` });
    const option = (kind, label) =>
      h(
        doc,
        "button",
        {
          class: "segment",
          role: "radio",
          "data-kind": kind,
          "data-action": "kind",
        },
        glyph(kind),
        label
      );
    return h(
      doc,
      "div",
      {
        class: "note-card",
        role: "dialog",
        "aria-label": text("markup-card-label"),
      },
      h(doc, "div", { class: "tail", hidden: "" }),
      h(
        doc,
        "div",
        { class: "head" },
        h(
          doc,
          "div",
          {
            class: "segmented",
            role: "radiogroup",
            "aria-label": text("markup-kind-label"),
          },
          option("todo", text("markup-kind-todo")),
          option("comment", text("markup-kind-comment"))
        ),
        h(doc, "span", { class: "author" }),
        h(doc, "button", {
          class: "circle delete",
          "data-action": "delete",
          "aria-label": text("markup-delete"),
          title: text("markup-delete"),
        }),
        h(doc, "button", {
          class: "circle close",
          "data-action": "close",
          "aria-label": text("markup-close"),
          title: text("markup-close-tooltip"),
        })
      ),
      this.#depth.element,
      h(doc, "p", { class: "detached", hidden: "" }),
      h(
        doc,
        "div",
        { class: "body" },
        h(doc, "button", {
          class: "circle state",
          "data-action": "toggle-done",
        }),
        h(doc, "textarea", {
          class: "field",
          rows: 3,
          "aria-label": text("markup-field-label"),
        }),
        h(doc, "p", { class: "text" })
      ),
      h(
        doc,
        "div",
        { class: "edit-row" },
        h(doc, "time", { class: "when" }),
        h(
          doc,
          "button",
          {
            class: "pill save",
            "data-action": "save",
            title: text("markup-save-tooltip"),
          },
          text("markup-save")
        )
      ),
      h(doc, "div", { class: "thread" }),
      h(
        doc,
        "div",
        { class: "foot" },
        h(doc, "input", {
          class: "reply-field",
          type: "text",
          placeholder: text("markup-reply"),
          "aria-label": text("markup-reply"),
        }),
        h(doc, "button", {
          class: "circle send",
          "data-action": "send",
          "aria-label": text("markup-send-reply"),
          title: text("markup-send-reply-tooltip"),
        })
      )
    );
  }

  #fillCard(card, note, draft) {
    const doc = this.document;
    // A note from the link the user hasn't kept is only shown: it takes
    // no reply and no to-do's state until it is kept (markup spec §7.2).
    const fromLink = !draft && !!note.fromLink;
    const own = draft ? true : !!note.own && !fromLink;
    const saved = note?.record ?? null;
    const words = saved?.body?.value ?? "";
    card.dataset.own = String(own);
    card.toggleAttribute("data-shared", !!saved?.["sval:shared"]);
    card.toggleAttribute("draft", !!draft);
    const line = card.querySelector(".detached");
    const why = draft
      ? null
      : this.#detachedLine(note, this.#anchors.get(note.id));
    line.hidden = !why;
    line.dataset.why = why?.why ?? "";
    line.textContent = why?.text ?? "";
    for (const segment of card.querySelectorAll(".segment")) {
      segment.setAttribute(
        "aria-checked",
        String(segment.dataset.kind === this.#kind)
      );
    }
    card.querySelector(".segmented").hidden = !own;
    card
      .querySelector(".author")
      .replaceChildren(...(own ? [] : authorOf(doc, note, "")));
    this.#fillDepth(note, draft);
    // The box is the to-do's: a note the person turns into a comment loses
    // it as soon as they choose Comment.
    const state = card.querySelector(".state");
    state.hidden = !note?.todo || fromLink || (own && this.#kind !== "todo");
    const done = note?.todo === "done";
    state.setAttribute("aria-pressed", String(done));
    const stateLabel = text(done ? "markup-reopen" : "markup-mark-done");
    state.setAttribute("aria-label", stateLabel);
    state.setAttribute("title", stateLabel);
    const field = card.querySelector(".field");
    field.hidden = !own;
    field.placeholder =
      this.#kind === "todo"
        ? text("markup-placeholder-todo")
        : text("markup-placeholder-comment");
    if (field.dataset.for !== (note?.id ?? DRAFT)) {
      field.dataset.for = note?.id ?? DRAFT;
      field.value = words;
    }
    const shown = card.querySelector(".text");
    shown.hidden = own;
    shown.textContent = words;
    stamp(card.querySelector(".when"), saved?.created);
    card.querySelector(".save").hidden = !own;
    this.#syncSave();
    card.querySelector(".thread").replaceChildren(
      ...(note?.replies ?? []).map(reply => {
        const status = reply.record?.["sval:status"];
        const change = { done: "markup-marked-done", open: "markup-reopened" }[
          status
        ];
        const said = reply.record?.body?.value || (change ? text(change) : "");
        return h(
          doc,
          "div",
          { class: "reply", "data-status": status ?? null },
          h(
            doc,
            "div",
            { class: "reply-head" },
            h(
              doc,
              "span",
              { class: "who" },
              ...authorOf(doc, reply, text("markup-you"))
            ),
            stamp(h(doc, "time", { class: "when" }), reply.record?.created),
            fromLink || reply.fromLink
              ? ""
              : h(doc, "button", {
                  class: "circle delete",
                  "data-action": "delete-reply",
                  "data-reply": reply.id,
                  "aria-label": text("markup-delete-reply"),
                  title: text("markup-delete-reply"),
                })
          ),
          h(doc, "p", { class: "said" }, said)
        );
      })
    );
    // A reply answers something said, so a saved note takes one.
    card.querySelector(".foot").hidden = !words || fromLink;
    this.#syncSend();
  }

  /**
   * What an element note is pinned to: its name and selector, and while it
   * is a draft with parents to widen to, the element picker's slider.
   *
   * @param {?object} note
   * @param {?object} draft
   */
  #fillDepth(note, draft) {
    const depth = this.#depth;
    const pinned =
      draft?.stops?.[draft.index] ??
      (note ? this.#anchors.get(note.id)?.element : null);
    depth.element.hidden = !pinned;
    if (!pinned) {
      return;
    }
    const sliding = (draft?.stops?.length ?? 0) > 1;
    depth.slider.hidden = !sliding;
    depth.element.querySelector(".ends").hidden = !sliding;
    if (draft?.stops && this.#depthStops !== draft.stops) {
      this.#depthStops = draft.stops;
      depth.setStops(draft.stops.length);
    }
    const saved = note?.record?.target?.selector?.find(
      s => s.type === "CssSelector"
    )?.value;
    depth.show(
      draft?.index ?? 0,
      nameOf(pinned),
      saved ?? selectorFor(pinned),
      pinned.localName
    );
  }

  /**
   * Widens or narrows the draft to stop `index`, clamped.
   *
   * @param {number} index
   */
  #setStop(index) {
    const stops = this.#draft?.stops;
    if (!stops) {
      return;
    }
    this.#draft.index = Math.min(Math.max(index, 0), stops.length - 1);
    this.#redraw();
  }

  /** Save is for a change: a new note, or an edit to a saved one. */
  #syncSave() {
    const card = this.#card;
    if (!card) {
      return;
    }
    const note = this.#openNote;
    const save = card.querySelector(".save");
    const typed = card.querySelector(".field").value.trim();
    const changed =
      !note ||
      typed !== (note.record?.body?.value ?? "") ||
      (this.#kind === "todo" && !!typed) !== !!note.todo;
    save.disabled = !changed;
  }

  #syncSend() {
    const card = this.#card;
    if (card) {
      card.querySelector(".send").disabled = !card
        .querySelector(".reply-field")
        .value.trim();
    }
  }

  #sendReply() {
    const field = this.#card?.querySelector(".reply-field");
    const typed = field?.value.trim();
    if (!typed || !this.#openNote) {
      return;
    }
    this.#send("Markup:Reply", { to: this.#openId, text: typed });
    field.value = "";
    this.#syncSend();
  }

  /** Esc: closes the open card, and with none open leaves the mode. */
  #dismiss() {
    if (this.#openId) {
      this.#close();
    } else if (this.#mode) {
      this.#send("Markup:Escape", {});
    }
  }

  /**
   * Scrolls to a note and opens its card.
   *
   * @param {string} id
   * @param {boolean} byUser Whether the user chose it, as in the sidebar,
   *   rather than an agent's change showing itself (`showChange`).
   */
  #reveal(id, byUser) {
    const anchor = this.#anchors.get(id);
    const target =
      anchor?.range?.startContainer?.parentElement ?? anchor?.element;
    target?.scrollIntoView({ block: "center" });
    this.#open(id, byUser);
  }

  /** Saves the open card: a draft is added, a note's changes written. */
  async #save() {
    const card = this.#card;
    if (!card) {
      return;
    }
    const typed = card.querySelector(".field").value.trim();
    const todo = this.#kind === "todo" && !!typed;
    if (this.#openId === DRAFT && this.#draft) {
      const draft = this.#draft;
      let selector = null;
      let label = null;
      if (draft.range) {
        selector = describeRange(draft.range);
      } else if (draft.stops) {
        const el = draft.stops[draft.index];
        selector = describeElement(el);
        label = labelOf(el);
      }
      if (!draft.page && !selector) {
        this.#close();
        return;
      }
      // A dragged card keeps its place, now from the element the note is
      // pinned to.
      const offset = draft.offset
        ? this.#offsetFrom(this.#boxOf(this.#draftAnchor()))
        : null;
      this.#close();
      await this.sendQuery("Markup:Add", {
        selector,
        label,
        text: typed,
        todo,
        offset,
      });
      return;
    }
    const note = this.#openNote;
    if (note?.own) {
      const id = note.id;
      this.#close();
      if (typed !== (note.record?.body?.value ?? "")) {
        await this.sendQuery("Markup:SetText", { id, text: typed });
      }
      if (todo !== !!note.todo) {
        await this.sendQuery("Markup:SetTodo", { id, todo });
      }
      return;
    }
    this.#close();
  }

  // -------------------------------------------------------------- events

  /**
   * The markup element `event` is bound for, or null.
   *
   * @param {Event} event
   */
  #ours(event) {
    const root = this.#root && this.#content?.root;
    // A press in a card's field lands in the field's own editor, a tree of
    // its own inside the field, so the climb goes up the flattened tree.
    for (
      let node = event.originalTarget;
      root && node;
      node = node.flattenedTreeParentNode
    ) {
      if (node.nodeType === 1 && node.getRootNode() === root) {
        return node;
      }
    }
    return null;
  }

  #take(event) {
    if (!event.isTrusted) {
      return;
    }
    const ours = this.#ours(event);
    if (!ours && !this.#mode && !this.#dragging) {
      // Outside the mode a card opens from its highlight, and Esc closes it.
      if (event.type === "keydown" && event.key === "Escape" && this.#openId) {
        event.stopPropagation();
        event.preventDefault();
        this.#close();
      }
      return;
    }
    event.stopPropagation();
    const ownDefault =
      OWN_DEFAULTS.has(event.type) && !!ours?.closest?.(".field, .reply-field");
    // A shortcut is the browser's, as ⌘F is: the page never sees it, and
    // Sval still acts on it, which a cancelled key would keep from it.
    const shortcut =
      event.type.startsWith("key") && (event.metaKey || event.ctrlKey);
    if (!NOT_CANCELLED.has(event.type) && !ownDefault && !shortcut) {
      event.preventDefault();
    }
    // A drag ends with its button, wherever the button was let go: a move
    // with no button held means its release never reached the page.
    if (
      (this.#dragging || this.#sliding) &&
      (event.type === "mousemove" || event.type === "pointermove") &&
      !event.buttons
    ) {
      this.#dragging = null;
      this.#sliding = false;
    }
    if (this.#dragging) {
      this.#drag(event);
      return;
    }
    if (this.#sliding) {
      if (event.type === "pointermove") {
        this.#setStop(this.#depth.indexAt(event.clientX) ?? 0);
      } else if (event.type === "pointerup") {
        this.#sliding = false;
      }
      return;
    }
    if (ours) {
      // Over a card or a marker the element tool points at nothing.
      if (event.type === "mousemove") {
        this.#pointing?.pointTo(null);
      }
      this.#onOurs(event, ours);
    } else if (this.#mode) {
      this.#onPage(event);
    }
  }

  #onOurs(event, el) {
    switch (event.type) {
      case "pointerdown":
        if (el.closest(".slider") && this.#draft?.stops) {
          this.#sliding = true;
          this.#depth.slider.focus();
          this.#setStop(this.#depth.indexAt(event.clientX) ?? 0);
        } else if (
          el.closest(".note-card .head") &&
          !el.closest("button") &&
          this.#card
        ) {
          this.#dragging = {
            x: event.clientX,
            y: event.clientY,
            left: this.#card.offsetLeft,
            top: this.#card.offsetTop,
          };
        }
        return;
      case "click": {
        const id = el.closest("[data-id]")?.dataset.id;
        if (
          el.closest(".highlight, .pinned, .marker, .bubble") &&
          id &&
          id !== DRAFT
        ) {
          if (this.#openId === id && !this.#mode) {
            this.#close();
          } else {
            this.#open(id, true);
          }
          return;
        }
        const action = el.closest("button")?.dataset.action;
        if (action) {
          this.#act(action, el.closest("button"));
        }
        return;
      }
      case "input":
        if (el.matches(".field")) {
          this.#syncSave();
        } else if (el.matches(".reply-field")) {
          this.#syncSend();
        }
        return;
      case "keydown":
        if (event.key === "Escape") {
          event.preventDefault();
          this.#close();
          return;
        }
        if (
          (event.key === "Enter" || event.key === " ") &&
          el.closest(".bubble")
        ) {
          event.preventDefault();
          this.#open(el.closest(".bubble").dataset.id, true);
          return;
        }
        if (el.closest(".slider") && this.#draft?.stops) {
          const step = {
            ArrowLeft: -1,
            ArrowDown: -1,
            ArrowRight: 1,
            ArrowUp: 1,
          }[event.key];
          if (step) {
            this.#setStop(this.#draft.index + step);
          } else if (event.key === "Home" || event.key === "End") {
            this.#setStop(event.key === "Home" ? 0 : this.#draft.stops.length);
          }
          return;
        }
        if (event.key !== "Enter" || event.shiftKey || event.isComposing) {
          return;
        }
        if (el.matches(".field")) {
          event.preventDefault();
          this.#save();
        } else if (el.matches(".reply-field")) {
          event.preventDefault();
          this.#sendReply();
        }
    }
  }

  #act(action, button) {
    const note = this.#openNote;
    switch (action) {
      case "kind":
        this.#kind = button.dataset.kind;
        this.#redraw();
        this.#card?.querySelector(".field")?.focus();
        return;
      case "save":
        this.#save();
        return;
      case "send":
        this.#sendReply();
        return;
      case "close":
        this.#close();
        return;
      case "delete-reply":
        this.#send("Markup:Remove", { id: button.dataset.reply });
        return;
      case "delete":
        if (note) {
          this.#send("Markup:Remove", { id: note.id });
        }
        this.#close();
        return;
      case "toggle-done":
        if (note) {
          this.#send("Markup:Reply", {
            to: note.id,
            status: note.todo === "done" ? "open" : "done",
          });
        }
    }
  }

  /**
   * Moves the card with the pointer, and saves where it was let go.
   *
   * @param {Event} event
   */
  #drag(event) {
    const drag = this.#dragging;
    const card = this.#card;
    if (!card) {
      this.#dragging = null;
      return;
    }
    switch (event.type) {
      case "pointermove": {
        card.style.left = `${drag.left + event.clientX - drag.x}px`;
        card.style.top = `${drag.top + event.clientY - drag.y}px`;
        const anchor =
          this.#openId === DRAFT
            ? this.#draftAnchor()
            : this.#anchors.get(this.#openId);
        this.#drawLine(this.#boxOf(anchor));
        return;
      }
      case "pointerup": {
        const anchor =
          this.#openId === DRAFT
            ? this.#draftAnchor()
            : this.#anchors.get(this.#openId);
        const box = this.#detached(anchor) ? null : this.#placedBy(anchor);
        if (box) {
          const offset = {
            x: card.offsetLeft - box.left,
            y: card.offsetTop - box.top,
          };
          if (this.#openId === DRAFT) {
            this.#draft.offset = offset;
          } else {
            this.#send("Markup:Move", {
              id: this.#openId,
              offset,
            });
          }
        }
        return;
      }
      case "click":
        // The click after the drag ends it, so it reaches nothing.
        this.#dragging = null;
    }
  }

  /**
   * Shows the tip of the tab under the pointer, and takes it away once the
   * pointer leaves the tab or the page.
   *
   * @param {MouseEvent} event
   */
  #followTip(event) {
    const shown = this.#layers.tips?.firstChild;
    // Gecko sends a `mouseout` from the page's element as the pointer comes
    // onto a tab, before or after the `mousemove` that reached it, so a
    // `mouseout` takes the tip away only once the pointer is off its tab.
    const marker =
      event.type === "mousemove"
        ? this.#ours(event)?.closest?.(".marker")
        : this.#markerAt(shown?.dataset.for, event.clientX, event.clientY);
    if (marker && shown?.dataset.for !== marker.dataset.id) {
      this.#showTip(marker);
    } else if (!marker && shown) {
      this.#layers.tips.replaceChildren();
    }
  }

  /**
   * Shows beside a tab what its note says, who wrote it and when, in the
   * card's colours, where a browser's own tooltip would show the text
   * alone.
   *
   * @param {Element} marker
   */
  #showTip(marker) {
    const note = this.#find(marker.dataset.id);
    if (!note) {
      return;
    }
    const doc = this.document;
    const when = whenOf(note.record?.created);
    const nickname = note.record?.creator?.nickname;
    let by = text("markup-by-someone-else");
    if (note.own) {
      by = text("markup-by-you");
    } else if (nickname != null) {
      by = text("markup-by-name", { name: nickname });
    }
    const tip = h(
      doc,
      "div",
      { class: "tip", role: "tooltip", "data-for": note.id },
      h(doc, "p", { class: "said" }, saidOf(note)),
      h(doc, "p", { class: "by" }, by),
      stamp(h(doc, "time", { class: "when" }), note.record?.created)
    );
    if (when) {
      tip.lastChild.textContent = when.full;
    }
    this.#layers.tips.replaceChildren(tip);
    const box = marker.getBoundingClientRect();
    const end = marker.dataset.side === "end";
    tip.style.top = `${box.top + box.height / 2}px`;
    tip.style.left = `${end ? box.left - 8 - tip.offsetWidth : box.right + 8}px`;
  }

  #find(id) {
    return this.#markup.find(c => c.id === id) ?? null;
  }

  /**
   * @param {?string} id A note's id.
   * @param {number} x
   * @param {number} y A point in the page's viewport.
   * @returns {?Element} the note's tab, if it lies under the point.
   */
  #markerAt(id, x, y) {
    const marker = id
      ? [...(this.#layers.markers?.children ?? [])].find(
          each => each.dataset.id === id
        )
      : null;
    const box = marker?.getBoundingClientRect();
    return box &&
      x >= box.left &&
      x <= box.right &&
      y >= box.top &&
      y <= box.bottom
      ? marker
      : null;
  }

  // ------------------------------------------------------------ the mode

  #setMode(on, tool) {
    this.#mode = on;
    const chosen = TOOLS.has(tool) && tool !== this.#tool;
    if (TOOLS.has(tool)) {
      this.#tool = tool;
    }
    // Choosing Page note is asking for one.
    if (on && chosen && tool === "page") {
      this.#startDraft({ page: true });
    }
    // A press, a drag of the card or of the slider belongs to the tool it
    // began with, so a change of mode or tool ends it.
    this.#press = null;
    this.#dragging = null;
    this.#sliding = false;
    if (!on) {
      this.#close();
    }
    this.#syncListening();
    this.#redraw();
    this.#syncPointing();
    this.#syncCursor();
  }

  /**
   * The text cursor over the whole page while the Text tool is in use: a
   * user sheet, as the page rules load theirs (`SvalPageRulesChild`), whose
   * important declaration outranks the page's own.
   */
  #syncCursor() {
    const wanted = this.#mode && this.#tool === "text";
    if (wanted === !!this.#cursorSheet) {
      return;
    }
    const { windowUtils } = this.contentWindow ?? {};
    if (!windowUtils) {
      return;
    }
    try {
      if (wanted) {
        windowUtils.loadSheetUsingURIString(
          CURSOR_SHEET,
          windowUtils.USER_SHEET
        );
        this.#cursorSheet = true;
      } else {
        windowUtils.removeSheetUsingURIString(
          CURSOR_SHEET,
          windowUtils.USER_SHEET
        );
        this.#cursorSheet = false;
      }
    } catch (err) {
      SvalLog.warn(
        `markup: the cursor sheet failed: ${SvalLog.errorName(err)}`
      );
    }
  }

  /** The element tool's outline, the element picker's own pointing. */
  #syncPointing() {
    const wanted = this.#mode && this.#tool === "element";
    if (wanted && !this.#pointing && this.#root) {
      this.#pointing = new SvalElementPointing({
        window: this.contentWindow,
        overlay: this.#layers.pointing,
        copy: pointingCopy(),
      });
      this.#pointing.showBar(false);
    }
    if (!wanted && this.#pointing) {
      this.#pointing.pointTo(null);
    }
  }

  #onPage(event) {
    if (this.#tool === "element") {
      this.#onPageElement(event);
      return;
    }
    if (this.#tool === "page") {
      // A click on the page closes the open card, or with none open starts
      // another page note.
      if (event.type === "click" && event.button === 0) {
        if (this.#openId) {
          this.#close();
        } else {
          this.#startDraft({ page: true });
        }
      } else if (event.type === "keydown" && event.key === "Escape") {
        this.#dismiss();
      }
      return;
    }
    switch (event.type) {
      case "mousedown":
        this.#press = {
          x: event.clientX,
          y: event.clientY,
          caret: this.document.caretPositionFromPoint(
            event.clientX,
            event.clientY
          ),
          clicks: event.detail,
        };
        return;
      case "mousemove":
        if (this.#press && event.buttons & 1) {
          this.#preview(this.#rangeTo(event.clientX, event.clientY));
        }
        return;
      case "mouseup": {
        const press = this.#press;
        this.#press = null;
        this.#preview(null);
        if (!press) {
          return;
        }
        const moved =
          Math.abs(event.clientX - press.x) > DRAG_SLOP ||
          Math.abs(event.clientY - press.y) > DRAG_SLOP;
        let range = null;
        if (moved) {
          range = this.#rangeTo(event.clientX, event.clientY, press);
        } else if (press.clicks === 2) {
          range = this.#word(press.caret);
        } else if (press.clicks >= 3) {
          range = this.#block(press.caret);
        }
        if (range && !range.collapsed && describeRange(range)) {
          this.#startDraft({ range });
        } else if (!moved && press.clicks === 1 && this.#openId) {
          this.#close();
        }
        return;
      }
      case "keydown":
        if (event.key === "Escape") {
          this.#dismiss();
        }
    }
  }

  #onPageElement(event) {
    this.#syncPointing();
    switch (event.type) {
      case "mousemove":
        if (this.#openId !== DRAFT) {
          this.#pointing?.pointerMove(event.clientX, event.clientY);
        }
        return;
      case "click": {
        const el = this.#pointing?.elementAt(event.clientX, event.clientY);
        if (el) {
          this.#pointing.pointTo(null);
          this.#startDraft({ stops: stopsOf(el), index: 0 });
        } else if (this.#openId) {
          this.#close();
        }
        return;
      }
      case "keydown":
        if (event.key === "Escape") {
          this.#dismiss();
        }
    }
  }

  #rangeTo(x, y, press = this.#press) {
    const end = this.document.caretPositionFromPoint(x, y);
    const start = press?.caret;
    if (!start?.offsetNode || !end?.offsetNode) {
      return null;
    }
    const range = this.document.createRange();
    range.setStart(start.offsetNode, start.offset);
    range.setEnd(end.offsetNode, end.offset);
    if (range.collapsed) {
      range.setStart(end.offsetNode, end.offset);
      range.setEnd(start.offsetNode, start.offset);
    }
    return range;
  }

  #word(caret) {
    const node = caret?.offsetNode;
    if (node?.nodeType !== node?.TEXT_NODE) {
      return null;
    }
    const segmenter = new Intl.Segmenter(undefined, { granularity: "word" });
    for (const s of segmenter.segment(node.data)) {
      if (
        caret.offset >= s.index &&
        caret.offset <= s.index + s.segment.length
      ) {
        if (!s.isWordLike) {
          return null;
        }
        const range = this.document.createRange();
        range.setStart(node, s.index);
        range.setEnd(node, s.index + s.segment.length);
        return range;
      }
    }
    return null;
  }

  #block(caret) {
    let el = caret?.offsetNode;
    if (el?.nodeType !== 1) {
      el = el?.parentElement;
    }
    const win = this.contentWindow;
    while (el && el !== this.document.body) {
      const display = win.getComputedStyle(el).display;
      if (display !== "inline" && display !== "contents") {
        break;
      }
      el = el.parentElement;
    }
    if (!el || el === this.document.body) {
      return null;
    }
    const range = this.document.createRange();
    range.selectNodeContents(el);
    return range;
  }

  #preview(range) {
    if (!this.#root) {
      return;
    }
    const boxes = [];
    for (const r of range?.getClientRects() ?? []) {
      if (r.width && r.height) {
        boxes.push(this.#box("highlight preview", r));
      }
    }
    this.#layers.preview.replaceChildren(...boxes);
  }
}

/**
 * Where a card's tail goes to point at its anchor.
 *
 * A side can take the tail when some of the anchor lies past it and the
 * two share a span along it, clear of the card's corners; of those, the
 * nearest wins, a left or right edge on a tie, so a card laid over a wide
 * anchor points sideways into it. With no such side, the anchor is off past
 * a corner, and the tail goes on the side facing it, as near to it as the
 * corners allow.
 *
 * @param {DOMRect} card
 * @param {DOMRect} box
 * @returns {?{side: string, along: number, gap: number, horizontal: boolean,
 *   tip: {x: number, y: number}, to: {x: number, y: number}}}
 *   `along` from the card's top or left edge; null while the card covers
 *   the anchor whole.
 */
function tieOf(card, box) {
  const sides = {
    left: { past: card.left - box.left, gap: card.left - box.right },
    right: { past: box.right - card.right, gap: box.left - card.right },
    top: { past: card.top - box.top, gap: card.top - box.bottom },
    bottom: { past: box.bottom - card.bottom, gap: box.top - card.bottom },
  };
  const spanOf = side =>
    side === "left" || side === "right"
      ? [
          Math.max(card.top + TAIL_PADDING, box.top),
          Math.min(card.bottom - TAIL_PADDING, box.bottom),
        ]
      : [
          Math.max(card.left + TAIL_PADDING, box.left),
          Math.min(card.right - TAIL_PADDING, box.right),
        ];
  let best = null;
  for (const [side, { past, gap }] of Object.entries(sides)) {
    const [lo, hi] = spanOf(side);
    if (past < TAIL || lo > hi) {
      continue;
    }
    const distance = Math.max(gap, 0);
    const sideways = side === "left" || side === "right";
    if (
      !best ||
      distance < best.distance ||
      (distance === best.distance && sideways && !best.sideways)
    ) {
      best = { side, distance, sideways, at: (lo + hi) / 2 };
    }
  }
  if (!best) {
    let far = null;
    for (const [side, { gap }] of Object.entries(sides)) {
      if (gap > 0 && (!far || gap > sides[far].gap)) {
        far = side;
      }
    }
    if (!far) {
      return null;
    }
    const sideways = far === "left" || far === "right";
    const [lo, hi] = sideways
      ? [card.top + TAIL_PADDING, card.bottom - TAIL_PADDING]
      : [card.left + TAIL_PADDING, card.right - TAIL_PADDING];
    const middle = sideways
      ? box.top + box.height / 2
      : box.left + box.width / 2;
    best = {
      side: far,
      distance: sides[far].gap,
      sideways,
      at: Math.min(Math.max(middle, lo), hi),
    };
  }
  const { side, sideways, at } = best;
  const tip = {
    left: { x: card.left - TAIL, y: at },
    right: { x: card.right + TAIL, y: at },
    top: { x: at, y: card.top - TAIL },
    bottom: { x: at, y: card.bottom + TAIL },
  }[side];
  const to = {
    x: Math.min(Math.max(tip.x, box.left), box.right),
    y: Math.min(Math.max(tip.y, box.top), box.bottom),
  };
  return {
    side,
    along: at - (sideways ? card.top : card.left),
    gap: Math.hypot(to.x - tip.x, to.y - tip.y),
    horizontal: sideways,
    tip,
    to,
  };
}

/**
 * Who wrote a note or reply, as its head shows them: the user as `own`,
 * anyone else by their name, an agent with its app's mark before it.
 *
 * @param {Document} doc
 * @param {object} entry A note or reply, with `own`, `record` and `brand`.
 * @param {string} own What the user is called.
 * @returns {Array<Node|string>}
 */
function authorOf(doc, entry, own) {
  if (entry?.own) {
    return [own];
  }
  const name = entry?.record?.creator?.nickname ?? "";
  if (!entry?.brand) {
    // A shared note names the person a link says wrote it, as a person.
    return entry?.record?.["sval:shared"]
      ? [h(doc, "span", { class: "person", "aria-hidden": "true" }), name]
      : [name];
  }
  // Drawn inline, the mark takes the head's text color, which keeps its
  // contrast on every bubble and card.
  const mark = doc.importNode(
    new doc.defaultView.DOMParser().parseFromString(
      entry.brand,
      "image/svg+xml"
    ).documentElement,
    true
  );
  mark.setAttribute("class", "brand");
  mark.setAttribute("aria-hidden", "true");
  return [mark, name];
}

/**
 * @param {Range[]} a
 * @param {Range[]} b
 * @returns {boolean} Whether both hold the same ranges, in order.
 */
function sameRanges(a, b) {
  return (
    a.length === b.length &&
    a.every(
      (range, i) =>
        range.startContainer === b[i].startContainer &&
        range.startOffset === b[i].startOffset &&
        range.endContainer === b[i].endContainer &&
        range.endOffset === b[i].endOffset
    )
  );
}

/**
 * @param {string} words
 * @returns {string} `words` cut to a few for a line on a card.
 */
function clip(words) {
  const flat = String(words).replace(/\s+/g, " ").trim();
  return flat.length > 40 ? `${flat.slice(0, 39)}…` : flat;
}

/**
 * @param {object} note
 * @returns {string} What a note's tip says it is: its words, else the text
 *   it highlights, else what it is pinned to.
 */
function saidOf(note) {
  const record = note.record ?? {};
  if (record.body?.value) {
    return record.body.value;
  }
  const quote = record.target?.selector?.find(
    s => s.type === "TextQuoteSelector"
  )?.exact;
  if (quote) {
    return text("markup-quote", { quote });
  }
  if (record.target?.["sval:label"]) {
    return record.target["sval:label"];
  }
  return record.target?.selector
    ? text("markup-part-of-page")
    : text("markup-note-on-page");
}

/**
 * @param {object} note
 * @returns {string} What a note is, for its tab's glyph: `todo`, `done`,
 *   `comment`, `highlight` or `page`.
 */
function kindOf(note) {
  if (!note.record?.target?.selector) {
    return "page";
  }
  if (note.todo) {
    return note.todo === "done" ? "done" : "todo";
  }
  return note.record?.body?.value ? "comment" : "highlight";
}

/**
 * Whether the page draws something else over part of `element`, as an open
 * menu does: the outline is drawn above the page, so it would show over
 * what covers the element. A point off the screen covers nothing.
 *
 * @param {Element} element
 * @param {DOMRect} box Its box.
 * @returns {boolean}
 */
function covered(element, box) {
  const doc = element.ownerDocument;
  const inset = 4;
  const points = [
    [(box.left + box.right) / 2, (box.top + box.bottom) / 2],
    [box.left + inset, box.top + inset],
    [box.right - inset, box.top + inset],
    [box.left + inset, box.bottom - inset],
    [box.right - inset, box.bottom - inset],
  ];
  return points.some(([x, y]) => {
    // Markup's own layer, drawn over the page, hits as the root.
    const top = doc.elementFromPoint(x, y);
    return (
      !!top &&
      top !== element &&
      top !== doc.documentElement &&
      !element.contains(top) &&
      layered(top, element)
    );
  });
}

/**
 * Whether `node` sits in a layer of its own over `element`: it or a parent
 * of it that is not also a parent of `element` is positioned, as a menu or
 * a popup is. A float beside the element, as a page's infobox is, lies over
 * the element's box but not over its content, and is no such layer.
 *
 * @param {Element} node
 * @param {Element} element
 * @returns {boolean}
 */
function layered(node, element) {
  const win = element.documentGlobal;
  for (let at = node; at && !at.contains(element); at = at.parentElement) {
    if (win.getComputedStyle(at).position !== "static") {
      return true;
    }
  }
  return false;
}

/**
 * A few words of the page's text for a link to point at: the last words
 * before `before`, or the page's first words with none before it.
 *
 * @param {Document} doc
 * @param {?Element} before
 * @returns {?Range}
 */
function textNear(doc, before) {
  const win = doc.defaultView;
  const walker = doc.createTreeWalker(
    doc.body ?? doc,
    win.NodeFilter.SHOW_TEXT
  );
  let chosen = null;
  for (let node = walker.nextNode(); node; node = walker.nextNode()) {
    if (
      before &&
      !(
        before.compareDocumentPosition(node) &
        win.Node.DOCUMENT_POSITION_PRECEDING
      )
    ) {
      break;
    }
    if (node.data.trim() && node.parentElement?.checkVisibility()) {
      chosen = node;
      if (!before) {
        break;
      }
    }
  }
  if (!chosen) {
    return null;
  }
  // Four words, where the text's own spacing keeps them together, else
  // all of it.
  const words = chosen.data.trim().split(/\s+/);
  let piece = (before ? words.slice(-4) : words.slice(0, 4)).join(" ");
  let at = before ? chosen.data.lastIndexOf(piece) : chosen.data.indexOf(piece);
  if (at < 0) {
    piece = chosen.data.trim();
    at = chosen.data.indexOf(piece);
  }
  const range = doc.createRange();
  range.setStart(chosen, at);
  range.setEnd(chosen, at + piece.length);
  return range;
}

/**
 * Writes when a record was made into `el`, with the full date and time as
 * its title.
 *
 * @param {Element} el
 * @param {?string} iso
 * @returns {Element} el
 */
function stamp(el, iso) {
  const when = whenOf(iso);
  el.textContent = when?.text ?? "";
  for (const [name, value] of [
    ["datetime", when?.iso],
    ["title", when?.full],
  ]) {
    if (value) {
      el.setAttribute(name, value);
    } else {
      el.removeAttribute(name);
    }
  }
  return el;
}
