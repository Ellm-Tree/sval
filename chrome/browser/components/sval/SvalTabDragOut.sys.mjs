/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A tab dragged out of the Workspace panel (`SvalPanelDrag`), or a page out
 * of History (`history-panel.mjs`): onto the page, where it makes a Split,
 * or out of every window, where it opens in a Peek. Both drags are one
 * drag here, with one card, one set of drop zones and one motion; what
 * differs is the subject, a tab ({@link tabSubject}) or a page that is no
 * tab yet ({@link pageSubject}), and how each opens.
 *
 * - **One card.** The drag's image is a drag popup (`<panel type="drag">`,
 *   `nsBaseDragSession::DrawDrag`), which Gecko keeps at the pointer on
 *   every platform, outside the window too (`nsBaseDragSession::DragMoved`),
 *   and lets change during the drag. Over the panel it looks like the row
 *   it left, or a pin over the pins row. Off the panel it pops open into a
 *   card: its title, then the page below it. The popup reaches only a
 *   little above the pointer, since macOS keeps a window below the menu
 *   bar, and a popup held there stops following the pointer. The popup
 *   takes no pointer events, so the drag's events reach what is under it.
 * - **Where the pointer is** comes from each `dragover`'s screen point and
 *   the window's own geometry, whatever element the event went to.
 * - **The page.** A layer covers the pages on screen while the drag lasts,
 *   so no page takes the drop. Near an edge of a page on screen, the pages
 *   give up room there, laid out again at their new size, and an empty pane
 *   marks the drop. The drop flies the card into that pane and writes
 *   `SvalPanel.splitBeside`, the Alt-click's split at the place it was
 *   dropped. A drop the Alt-click would refuse is refused here: the tab on
 *   screen, or a split with no room.
 * - **Out of every window.** A drag let go outside every Sval window opens
 *   in a Peek at the pointer, whatever is under it: a tab leaves its
 *   Workspace (`unfile`) and moves into the Peek (`SvalPeek.openTab`), and
 *   a page opens there. The card grows into the Peek's window as it opens,
 *   in a popup opened as the pointer left the window where the platform
 *   says where it left, so the growing starts at the drop. On Wayland the
 *   compositor places the Peek, and no card grows. A page the window
 *   showed stays drawn there until the Peek shows, then fades to the
 *   window's next tab.
 * - **Anywhere else** the card shrinks back into the row it left.
 *
 * Motion is transforms and opacity alone, which the compositor runs at the
 * display's rate while the main thread works. Under
 * `prefers-reduced-motion` nothing moves.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { keptPreview } from "moz-src:///browser/components/sval/SvalTabSwitcher.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  altClickSplitOps: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  isPane: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  TAB: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  splitPanes: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
});

const HTML_NS = "http://www.w3.org/1999/xhtml";
const STYLESHEET = "chrome://browser/content/sval/sval-tab-drag.css";

/** The card's size in CSS pixels: a title strip above a picture. */
export const CARD = Object.freeze({ width: 260, picture: 146, title: 36 });

/** The room around the card in its popup, for its shadow and its pop. */
const MARGIN = 24;

/**
 * How far into the row the pointer holds it, from its start. The row sits
 * beside the pointer so the row under the pointer, and the drop line's
 * start, stay in sight; a group's drag image is held the same way
 * (`SvalPanelDrag`).
 */
const ROW_GRIP = 12;

/**
 * Where the pointer holds the card, in its popup: on its title strip, in
 * the middle. The card grows down from its title, so the title stays at
 * the pointer in every look. The popup reaches far enough past the pointer
 * to hold the row's look too, the widest row starting `ROW_GRIP` before it.
 */
const GRIP = Object.freeze({
  x: MARGIN + CARD.width - ROW_GRIP,
  y: MARGIN + CARD.title / 2,
});

/** The gap between a split's panes and around them (`sval-header.css`). */
const PANE_GAP = 6;

/** How long the card takes to land in a pane, a Peek or its row, in ms. */
const LAND_MS = 240;

/** How long a landed card and what it covers take to fade, in ms. */
const FADE_MS = 140;

/** The longest a landed card waits for the window it landed in to show. */
const SHOW_WAIT_MS = 700;

const EASE_OUT = "cubic-bezier(0.2, 0.9, 0.3, 1)";

/**
 * Whether a `dragleave` says where the pointer left the window. Only macOS
 * does: Windows dispatches it at a point `nsNativeDragTarget::DragLeave`
 * never sets, and GTK at the leave task's empty point
 * (`nsDragSession::RunScheduledTask`).
 */
const LEAVE_POINT_KNOWN = AppConstants.platform == "macosx";

/**
 * Whether Sval draws on Wayland, where a window knows neither the pointer
 * outside it nor its own place on screen, so a drag's end point and
 * `screenX` say nothing of where it was let go, and a popup can't be placed
 * outside its window.
 *
 * @returns {boolean}
 */
function onWayland() {
  return AppConstants.platform == "linux" && Services.appinfo.isWayland;
}

/** The windows the stylesheet is loaded in. */
const styled = new WeakSet();

/**
 * Opens a page dragged from History and dropped in `win` as a new tab, out
 * of sight, in the window's jar. A page of this device's history loads as a
 * link dropped on Firefox's tab strip does, with the principal of the drag's
 * source (`Services.droppedLinkHandler`), which refuses a `javascript:` or
 * `data:` address. An archived tab's page loads as the Archive opens an entry's
 * (`SvalArchive.openWith`), and is marked restored.
 *
 * Called from the `drop` itself, whose data the drop handler reads.
 *
 * @param {Window} win
 * @param {{url: string, entry: ?object}} page
 * @param {DragEvent} event The `drop`.
 * @returns {Promise<?object>} the tab, or null for none.
 */
export function openDroppedPage(win, page, event) {
  const userContextId = lazy.SvalTabBrowser.of(win).defaultUserContextId;
  const open = (url, triggeringPrincipal, policyContainer = null) =>
    lazy.SvalTabBrowser.of(win).addTab(url, {
      triggeringPrincipal,
      policyContainer,
      userContextId,
    });
  if (page.entry) {
    let tab = null;
    return lazy.SvalArchive.instance
      .openWith(page.entry.id, userContextId, (url, principal) => {
        tab = open(url, principal);
      })
      .then(() => tab);
  }
  const handler = Services.droppedLinkHandler;
  try {
    handler.validateURIsForDrop(event, [page.url], true);
  } catch {
    return Promise.resolve(null);
  }
  return Promise.resolve(
    open(
      page.url,
      handler.getTriggeringPrincipal(event),
      handler.getPolicyContainer(event)
    )
  );
}

/**
 * What a drag carries: a tab of the Workspace panel ({@link tabSubject}) or
 * a page of History ({@link pageSubject}).
 *
 * @typedef {object} DragSubject
 * @property {string} label The card's title.
 * @property {?string} icon The card's icon.
 * @property {?object} tab The window's tab, whose page the card pictures
 *   and covers as it leaves, or null for a page that is no tab.
 * @property {() => ?DOMRect} rowRect Where the row it left stands, in the
 *   window's client pixels.
 * @property {(nodes: object) => {nodes: object, id: string}} probe The
 *   nodes and node a split is asked of (`altClickSplitOps`).
 * @property {(viewed: string, at: number, event: DragEvent) =>
 *   Promise<boolean>} openBeside Writes the Split, from the `drop`.
 * @property {() => boolean} canPeek Whether a Peek can take it now.
 * @property {() => boolean} canPin Whether the pins row takes it.
 * @property {(place: object) => Promise<?Window>} openInPeek Opens it in a
 *   Peek at `place` (`SvalPeek.dropPlace`).
 */

/**
 * A tab of `win`'s Workspace panel, or null for one the window holds no
 * Firefox tab for.
 *
 * @param {Window} win
 * @param {string} id The tab's node id.
 * @returns {?DragSubject}
 */
export function tabSubject(win, id) {
  const panel = win.SvalPanel;
  const tab = panel?.observer?.tabFor(id);
  if (!tab || tab.closing) {
    return null;
  }
  return {
    label: tab.label ?? "",
    icon: tab.image || null,
    tab,
    rowRect: () => panel._rowElementFor?.(id)?.getBoundingClientRect() ?? null,
    probe: nodes => ({ nodes, id }),
    openBeside: (viewed, at) => panel.splitBeside(viewed, id, { at }),
    canPeek: () =>
      !!panel.observer && !tab.closing && tab.documentGlobal === win,
    canPin: () => !!panel.pins?.canPin(id),
    async openInPeek(where) {
      const { observer } = panel;
      // A window keeps a tab to show: the Workspace's last tab leaving
      // opens a new one first, as a Workspace with no tab does.
      const others = lazy.SvalTabBrowser.of(win).visibleTabs.filter(
        t => t !== tab
      );
      if (!others.length) {
        observer.openUnfiledTab();
      }
      if (!(await observer.unfile(tab)) || tab.closing || win.closed) {
        return null;
      }
      return lazy.SvalPeek.openTab(tab, win, where);
    },
  };
}

/**
 * A page of History dragged over `win`, which opens as a new tab where it
 * is dropped ({@link openDroppedPage}), or null where the tree cannot
 * split, as in a private window.
 *
 * @param {Window} win
 * @param {{url: string, title: string, icon: ?string, entry: ?object,
 *   row: Element}} page `entry` is an archived tab's, as
 *   `SvalArchive.entries` lists it, and `row` the History row it left.
 * @returns {?DragSubject}
 */
export function pageSubject(win, page) {
  const panel = win.SvalPanel;
  if (!panel?.observer || !panel.selection?.selectedId()) {
    return null;
  }
  return {
    label: page.title,
    icon: page.icon || null,
    tab: null,
    rowRect() {
      // The row is in History's page, which the sidebar's browser frames.
      const frame = page.row?.documentGlobal?.browsingContext?.embedderElement;
      if (!page.row?.isConnected || !frame) {
        return null;
      }
      const at = frame.getBoundingClientRect();
      const row = page.row.getBoundingClientRect();
      return new win.DOMRect(
        at.left + row.left,
        at.top + row.top,
        row.width,
        row.height
      );
    },
    // A page has no node until its tab is filed, so the split is probed
    // with a tab that stands where a new one is filed: in no split.
    probe: nodes => ({
      nodes: {
        ...nodes,
        [PAGE_PROBE]: { kind: lazy.TAB, placement: { parent: null } },
      },
      id: PAGE_PROBE,
    }),
    async openBeside(viewed, at, event) {
      const tab = await openDroppedPage(win, page, event);
      const { observer } = panel;
      await observer?.settled();
      const id = tab && !tab.closing ? observer?.nodeIdFor(tab) : null;
      return !!id && panel.splitBeside(viewed, id, { at });
    },
    canPeek: () => true,
    // The pins row takes only the panel's own drags.
    canPin: () => false,
    async openInPeek(where) {
      if (page.entry) {
        return (
          await lazy.SvalArchive.instance.restoreToPeek(page.entry.id, {
            place: where,
          })
        ).peek;
      }
      return lazy.SvalPeek.open(Services.io.newURI(page.url), {
        place: where,
      });
    },
  };
}

/** The node a dragged page's split is probed with (`#indexAt`). */
const PAGE_PROBE = "sval-dragged-page";

/**
 * The place among the panes on screen a drop at `x` puts the tab: the
 * edge of a pane nearest the pointer, counted from the left.
 *
 * @param {number} x
 * @param {{left: number, right: number}[]} panes The panes on screen, left
 *   to right.
 * @returns {number} 0 for left of every pane, `panes.length` for right.
 */
export function dropIndex(x, panes) {
  const edges = [panes[0].left];
  for (let i = 1; i < panes.length; i++) {
    edges.push((panes[i - 1].right + panes[i].left) / 2);
  }
  edges.push(panes.at(-1).right);
  let best = 0;
  for (let i = 1; i < edges.length; i++) {
    if (Math.abs(x - edges[i]) < Math.abs(x - edges[best])) {
      best = i;
    }
  }
  return best;
}

/**
 * Where the new pane stands once the tab joins: `area` cut into
 * `count + 1` equal columns with {@link PANE_GAP} between them, the new one
 * at `at`. Equal, because a join gives every pane an equal width
 * (`joinSplitOps`) and a new split starts at halves.
 *
 * @param {{left: number, top: number, width: number, height: number}} area
 *   What the panes on screen span.
 * @param {number} count The panes on screen.
 * @param {number} at The new pane's place, counted from the left.
 * @returns {{left: number, top: number, width: number, height: number}}
 */
export function newPanePlace(area, count, at) {
  const width = (area.width - PANE_GAP * count) / (count + 1);
  return {
    left: area.left + at * (width + PANE_GAP),
    top: area.top,
    width,
    height: area.height,
  };
}

/**
 * Whether the screen point `x`, `y` is outside every browser window, which
 * is where a drag that ends opens a Peek.
 *
 * @param {number} x
 * @param {number} y
 * @returns {boolean}
 */
function outsideEveryWindow(x, y) {
  for (const win of Services.wm.getEnumerator("navigator:browser")) {
    if (
      !win.closed &&
      win.windowState !== win.STATE_MINIMIZED &&
      x >= win.screenX &&
      x < win.screenX + win.outerWidth &&
      y >= win.screenY &&
      y < win.screenY + win.outerHeight
    ) {
      return false;
    }
  }
  return true;
}

/**
 * @param {{x: number, y: number}} point
 * @param {{left: number, top: number, width: number, height: number}} rect
 * @returns {boolean}
 */
function inside(point, rect) {
  return (
    !!rect &&
    point.x >= rect.left &&
    point.x < rect.left + rect.width &&
    point.y >= rect.top &&
    point.y < rect.top + rect.height
  );
}

/**
 * @param {Element} element
 * @param {object} rect `{ left, top, width, height }`.
 */
function place(element, rect) {
  element.style.left = `${rect.left}px`;
  element.style.top = `${rect.top}px`;
  element.style.width = `${rect.width}px`;
  element.style.height = `${rect.height}px`;
}

/**
 * Plays a card's flight from `from` to `to`, where it already stands:
 * scaled and moved back to `from`, then let go.
 *
 * @param {Element} card
 * @param {object} from `{ left, top, width, height }`.
 * @param {object} to The same, where `card` is placed.
 * @returns {Promise<void>} once it has landed.
 */
function flyFrom(card, from, to) {
  const dx = from.left - to.left;
  const dy = from.top - to.top;
  const sx = from.width / to.width;
  const sy = from.height / to.height;
  return card
    .animate(
      [
        { transform: `translate(${dx}px, ${dy}px) scale(${sx}, ${sy})` },
        { transform: "none" },
      ],
      { duration: LAND_MS, easing: EASE_OUT }
    )
    .finished.catch(() => {});
}

/**
 * Fades `element` out, then calls `done`.
 *
 * @param {Element} element
 * @param {Function} done
 */
function fadeOut(element, done) {
  element
    .animate([{ opacity: 1 }, { opacity: 0 }], {
      duration: FADE_MS,
      easing: "ease-out",
      fill: "forwards",
    })
    .finished.catch(() => {})
    .then(done);
}

/**
 * Resolves once Peek `peek` is on screen: two frames after Firefox shows
 * its window (`browser-window-before-show`), or after {@link SHOW_WAIT_MS}.
 * Waited on from `win`, since the Peek's first document, with its timers
 * and listeners, gives way to the browser window's.
 *
 * @param {Window} peek
 * @param {Window} win The window the tab left.
 * @returns {Promise<void>}
 */
function peekShown(peek, win) {
  const topic = "browser-window-before-show";
  return new Promise(resolve => {
    let done = false;
    const finish = () => {
      if (!done) {
        done = true;
        win.clearTimeout(timer);
        Services.obs.removeObserver(observer, topic);
        resolve();
      }
    };
    const observer = subject => {
      if (subject === peek) {
        peek.requestAnimationFrame(() => peek.requestAnimationFrame(finish));
      }
    };
    Services.obs.addObserver(observer, topic);
    const timer = win.setTimeout(finish, SHOW_WAIT_MS);
  });
}

/** One drag off a list of its window: the Workspace panel's or History's. */
export class SvalTabDragOut {
  #win;
  #panel;

  /** @type {DragSubject} */
  #subject;

  /** The drag popup, the drag's image. */
  #popup;

  /** The page's picture, as a URL, and the tab's icon, once loaded. */
  #picture = null;
  #pictureIsOurs = false;
  #icon = null;

  /** The page's drawing at its size on screen, for a Peek's landing. */
  #drawing = null;

  /** The layer over the pages, and the empty pane that marks a drop. */
  #layer = null;
  #target = null;

  /**
   * The panes on screen, left to right, in the window's pixels, what they
   * span, and whether they were a split when the drag began.
   */
  #panes = [];
  #area = null;
  #wasSplit = false;

  /** The place among the panes the pointer would drop at, or null. */
  #at = null;

  /** The popup a card grows into a Peek in, opened ahead, or null. */
  #grow = null;

  /**
   * Whether the drag last left this window, which every platform reports as
   * a `dragleave` to nowhere. A drag that ends without one never went
   * outside, whatever the `dragend`'s point says.
   */
  #outside = false;

  /** Whether a drop on the page is landing, which keeps the layer. */
  #dropping = false;

  #ended = false;
  #listeners = [];

  /**
   * Starts following a drag of `subject` over `win`, or does nothing for
   * none. Called from `dragstart`, which then takes {@link dragImage} as the
   * drag's image and ends it with {@link end} on its `dragend`.
   *
   * @param {Window} win
   * @param {?DragSubject} subject From {@link tabSubject} or
   *   {@link pageSubject}.
   * @returns {SvalTabDragOut|null}
   */
  static start(win, subject) {
    return subject ? new SvalTabDragOut(win, win.SvalPanel, subject) : null;
  }

  constructor(win, panel, subject) {
    this.#win = win;
    this.#panel = panel;
    this.#subject = subject;
    if (!styled.has(win)) {
      styled.add(win);
      win.windowUtils.loadSheetUsingURIString(
        STYLESHEET,
        win.windowUtils.AUTHOR_SHEET
      );
    }
    this.#picture = subject.tab ? keptPreview(subject.tab) : null;
    this.#icon = subject.icon;
    this.#popup = this.#buildPopup();
    this.#measurePages();
    this.#buildLayer();
    this.#drawPage();
    this.#listen(win, "dragover", event => this.#onOver(event), true);
    this.#listen(win, "drop", event => this.#onDrop(event), true);
    this.#listen(win, "dragleave", event => this.#onLeave(event), true);
    // A drag whose `dragend` never came must not leave the page covered.
    const lost = () => {
      const service = Cc["@mozilla.org/widget/dragservice;1"].getService(
        Ci.nsIDragService
      );
      if (!service.getCurrentSession(win)) {
        this.#cleanUp();
      }
    };
    this.#listen(win, "mousemove", lost, true);
    this.#listen(win, "mousedown", lost, true);
  }

  #listen(target, type, handler, capture = false) {
    target.addEventListener(type, handler, capture);
    this.#listeners.push(() =>
      target.removeEventListener(type, handler, capture)
    );
  }

  get #still() {
    return this.#win.matchMedia("(prefers-reduced-motion: reduce)").matches;
  }

  /**
   * The drag's image and where the pointer holds it, for `setDragImage`.
   *
   * @returns {{image: Element, x: number, y: number}}
   */
  get dragImage() {
    return { image: this.#popup, x: GRIP.x, y: GRIP.y };
  }

  /**
   * The pointer of drag event `event`, in the window's client pixels. From
   * its screen point, because the event may have gone to a popup.
   *
   * @param {DragEvent} event
   * @returns {{x: number, y: number}}
   */
  #pointer(event) {
    return {
      x: event.screenX - this.#win.mozInnerScreenX,
      y: event.screenY - this.#win.mozInnerScreenY,
    };
  }

  // ------------------------------------------------------------ the card

  /**
   * A card of the tab, in the look `look` names: "row", "card", "pane" or
   * "window".
   *
   * @param {string} look
   * @returns {Element}
   */
  #buildCard(look) {
    const doc = this.#win.document;
    const card = doc.createElementNS(HTML_NS, "div");
    card.className = "sval-drag-card";
    card.dataset.look = look;
    const bar = doc.createElementNS(HTML_NS, "div");
    bar.className = "sval-drag-card-bar";
    const picture = doc.createElementNS(HTML_NS, "div");
    picture.className = "sval-drag-card-picture";
    const title = doc.createElementNS(HTML_NS, "div");
    title.className = "sval-drag-card-title";
    const icon = doc.createElementNS(HTML_NS, "img");
    icon.alt = "";
    const label = doc.createElementNS(HTML_NS, "span");
    label.textContent = this.#subject.label;
    title.append(icon, label);
    card.append(bar, picture, title);
    this.#fillCard(card);
    return card;
  }

  /**
   * Puts the picture and icon, once loaded, into `card`.
   *
   * @param {Element} card
   */
  #fillCard(card) {
    const picture = card.querySelector(".sval-drag-card-picture");
    picture.style.backgroundImage = this.#picture
      ? `url("${this.#picture}")`
      : "";
    const icon = card.querySelector(".sval-drag-card-title > img");
    icon.hidden = !this.#icon;
    if (this.#icon) {
      icon.src = this.#icon;
    }
  }

  /** The drag popup, holding the card, in the row's look to start. */
  #buildPopup() {
    const doc = this.#win.document;
    const popup = doc.createXULElement("panel");
    popup.setAttribute("type", "drag");
    popup.setAttribute("noautohide", "true");
    // Held at the pointer everywhere: a popup is otherwise kept on screen
    // and flipped away from its edges (`nsMenuPopupFrame::SetPopupPosition`).
    popup.setAttribute("flip", "none");
    popup.className = "sval-drag-popup";
    popup.style.setProperty("--sval-drag-margin", `${MARGIN}px`);
    popup.style.setProperty("--sval-drag-width", `${2 * GRIP.x}px`);
    popup.style.setProperty("--sval-drag-row-grip", `${ROW_GRIP}px`);
    const width = this.#subject.rowRect()?.width;
    if (width) {
      popup.style.setProperty(
        "--sval-drag-row-width",
        `${Math.min(width, CARD.width)}px`
      );
    }
    popup.append(this.#buildCard("row"));
    (doc.getElementById("mainPopupSet") ?? doc.documentElement).append(popup);
    return popup;
  }

  /**
   * Draws the tab's page at its size on screen, for the card's picture and
   * for a Peek's landing.
   */
  async #drawPage() {
    const win = this.#win;
    const browser = this.#subject.tab?.linkedBrowser;
    const global = browser?.browsingContext?.currentWindowGlobal;
    const rect = browser?.getBoundingClientRect();
    if (!global || !rect?.width || !rect.height) {
      return;
    }
    let bitmap;
    try {
      bitmap = await global.drawSnapshot(null, win.devicePixelRatio, "white");
    } catch (err) {
      lazy.SvalLog.debug(
        `a dragged tab's page was not drawn: ${lazy.describeError(err)}`
      );
      return;
    }
    if (this.#ended && !this.#grow) {
      bitmap.close();
      return;
    }
    const canvas = win.document.createElementNS(HTML_NS, "canvas");
    canvas.width = bitmap.width;
    canvas.height = bitmap.height;
    canvas.getContext("bitmaprenderer").transferFromImageBitmap(bitmap);
    this.#drawing = canvas;
    canvas.toBlob(blob => {
      if (!blob || this.#ended) {
        return;
      }
      this.#picture = win.URL.createObjectURL(blob);
      this.#pictureIsOurs = true;
      this.#fillCard(this.#popup.firstElementChild);
    });
  }

  /**
   * Shows the card as a pin over the pins row that takes it, in the row's
   * look elsewhere over the Workspace panel, and as a card everywhere else.
   *
   * @param {"pin"|"row"|"card"} look
   */
  #setLook(look) {
    const card = this.#popup.firstElementChild;
    if (card.dataset.look !== look) {
      card.dataset.look = look;
    }
  }

  // ------------------------------------------------------------ the pointer

  /** @param {DragEvent} event `dragover` anywhere in the window. */
  #onOver(event) {
    if (this.#ended || this.#dropping) {
      return;
    }
    const win = this.#win;
    const at = this.#pointer(event);
    // A window drawn with a shadow margin, as GTK draws one on Wayland, gets
    // drag events across that margin. A `dragover` there is past the page's
    // edge, and once the pointer leaves the window Gecko sends its leave to
    // the element under that last `dragover`. The page's edge is measured in
    // the window's own view, where every `dragover` here has its place.
    if (
      !inside(
        { x: event.clientX, y: event.clientY },
        {
          left: 0,
          top: 0,
          width: win.innerWidth,
          height: win.innerHeight,
        }
      )
    ) {
      return;
    }
    this.#outside = false;
    const panel = this.#panel._els?.container?.getBoundingClientRect();
    let look = inside(at, panel) ? "row" : "card";
    if (event.target?.closest?.(".sval-pins") && this.#subject.canPin()) {
      look = "pin";
    }
    this.#setLook(look);
    const index = this.#indexAt(at);
    if (index !== null) {
      event.preventDefault();
      event.dataTransfer.dropEffect = "move";
    }
    if (index !== this.#at) {
      this.#at = index;
      this.#showRoom(index);
    }
  }

  /**
   * A `dragleave` to nowhere outside the window is the pointer leaving it,
   * which opens the popup a Peek's card would grow in.
   *
   * @param {DragEvent} event
   */
  #onLeave(event) {
    if (this.#ended || this.#dropping || event.relatedTarget) {
      return;
    }
    const win = this.#win;
    if (
      LEAVE_POINT_KNOWN &&
      inside(this.#pointer(event), {
        left: 0,
        top: 0,
        width: win.innerWidth,
        height: win.innerHeight,
      })
    ) {
      return;
    }
    this.#outside = true;
    this.#setLook("card");
    this.#at = null;
    this.#showRoom(null);
    if (LEAVE_POINT_KNOWN && !this.#still) {
      this.#openGrow(event.screenX, event.screenY);
    }
  }

  /** @param {DragEvent} event `drop` anywhere in the window. */
  #onDrop(event) {
    if (this.#ended || this.#dropping) {
      return;
    }
    const at = this.#pointer(event);
    const index = this.#indexAt(at);
    if (index === null) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    this.#dropOnPage(at, index, event);
  }

  // ------------------------------------------------------------ the page

  /** Measures the panes on screen, in the window's pixels. */
  #measurePages() {
    const panel = this.#panel;
    const nodes = panel._nodes;
    const viewed = panel.selection.selectedId();
    let ids = viewed ? [viewed] : [];
    if (viewed && lazy.isPane(nodes, viewed)) {
      const split = nodes[viewed].placement.parent;
      ids =
        lazy.splitPanes(nodes, split).find(run => run.includes(viewed)) ?? ids;
    }
    this.#panes = ids
      .map(id => panel.observer?.tabFor(id)?.linkedBrowser)
      .filter(Boolean)
      .map(browser =>
        (
          browser.closest(".split-view-panel, .browserSidebarContainer") ??
          browser
        ).getBoundingClientRect()
      )
      .filter(rect => rect.width && rect.height)
      .sort((a, b) => a.left - b.left);
    if (!this.#panes.length) {
      return;
    }
    const left = this.#panes[0].left;
    this.#area = {
      left,
      top: this.#panes[0].top,
      width: this.#panes.at(-1).right - left,
      height: this.#panes[0].height,
    };
    this.#wasSplit = this.#panes.length > 1;
  }

  /** Covers the pages on screen, so none takes the drop. */
  #buildLayer() {
    if (!this.#area) {
      return;
    }
    const doc = this.#win.document;
    const layer = doc.createElementNS(HTML_NS, "div");
    layer.className = "sval-page-drop";
    layer.setAttribute("aria-hidden", "true");
    place(layer, this.#area);
    const target = doc.createElementNS(HTML_NS, "div");
    target.className = "sval-page-drop-target";
    target.hidden = true;
    layer.append(target);
    this.#target = target;
    this.#layer = layer;
    doc.documentElement.append(layer);
  }

  /**
   * The place among the panes a drop at `at` puts the tab, or null where a
   * drop there would write nothing.
   *
   * @param {{x: number, y: number}} at
   * @returns {number|null}
   */
  #indexAt(at) {
    if (!inside(at, this.#area)) {
      return null;
    }
    const index = dropIndex(at.x, this.#panes);
    const panel = this.#panel;
    const { nodes, id } = this.#subject.probe(panel._nodes);
    const ops = lazy.altClickSplitOps(
      nodes,
      panel.selection.selectedId(),
      id,
      () => "probe",
      { at: index }
    );
    return ops ? index : null;
  }

  /**
   * Where the new pane stands, in the layer's pixels.
   *
   * @param {number} index
   * @returns {object}
   */
  #slot(index) {
    const area = this.#area;
    return newPanePlace(
      { left: 0, top: 0, width: area.width, height: area.height },
      this.#panes.length,
      index
    );
  }

  /**
   * Lays the pages on screen out again with room for the new pane at
   * `index`, and marks that room, or gives the room back for null.
   *
   * @param {number|null} index
   */
  #showRoom(index) {
    const panels = lazy.SvalTabBrowser.of(this.#win).tabpanels;
    const target = this.#target;
    if (index === null) {
      panels.removeAttribute("sval-drop-room");
      panels.removeAttribute("sval-drop-at");
      panels.removeAttribute("sval-drop-split");
      panels.style.removeProperty("--sval-drop-room");
      if (target) {
        target.hidden = true;
      }
      return;
    }
    const slot = this.#slot(index);
    const count = this.#panes.length;
    let side = "between";
    if (index === 0) {
      side = "left";
    } else if (index === count) {
      side = "right";
    }
    panels.style.setProperty("--sval-drop-room", `${slot.width + PANE_GAP}px`);
    panels.setAttribute("sval-drop-room", side);
    panels.setAttribute("sval-drop-at", String(index));
    panels.toggleAttribute("sval-drop-split", this.#wasSplit);
    target.dataset.side = side;
    place(target, slot);
    target.hidden = false;
  }

  /**
   * Flies the card from the pointer into the empty pane, writes the Split,
   * and lets the window show it.
   *
   * @param {{x: number, y: number}} at
   * @param {number} index
   * @param {DragEvent} event The `drop`.
   */
  async #dropOnPage(at, index, event) {
    this.#dropping = true;
    const win = this.#win;
    const slot = this.#slot(index);
    const card = this.#buildCard("pane");
    card.classList.add("sval-drag-card-flying");
    place(card, slot);
    this.#layer.append(card);
    const landed = this.#still
      ? Promise.resolve()
      : flyFrom(card, this.#cardAt(at, this.#area), slot);
    const shown = new Promise(resolve => {
      const done = () => {
        win.clearTimeout(timer);
        lazy.SvalTabBrowser.of(win).tabContainer.removeEventListener(
          "TabSplitViewActivate",
          done
        );
        resolve();
      };
      const timer = win.setTimeout(done, SHOW_WAIT_MS);
      lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
        "TabSplitViewActivate",
        done
      );
    });
    const viewed = this.#panel.selection.selectedId();
    const written = this.#subject
      .openBeside(viewed, index, event)
      .catch(err => {
        lazy.SvalLog.warn(
          `a tab dropped on the page made no split: ${lazy.describeError(err)}`
        );
        return false;
      });
    await landed;
    if (await written) {
      await shown;
    }
    // The Split lays its panes out itself from here.
    this.#showRoom(null);
    this.#layer.toggleAttribute("data-fading", true);
    win.setTimeout(
      () => {
        this.#dropping = false;
        this.#cleanUp();
      },
      this.#still ? 0 : FADE_MS
    );
  }

  /**
   * The card held at `at`, in the pixels of a box whose top left is at
   * `origin`.
   *
   * @param {{x: number, y: number}} at
   * @param {{left: number, top: number}} origin
   * @returns {object} `{ left, top, width, height }`.
   */
  #cardAt(at, origin) {
    return {
      left: at.x - origin.left - CARD.width / 2,
      top: at.y - origin.top - (GRIP.y - MARGIN),
      width: CARD.width,
      height: CARD.picture + CARD.title,
    };
  }

  // ------------------------------------------------------------ the end

  /**
   * The drag has ended. Let go outside every window, it opens in a Peek at
   * the pointer, whatever is under it: another app's window may take the
   * drag's data, and it means nothing there. Taken by the pins row, the
   * card flies into the pin it made. Anywhere else but the page, it goes
   * back into the row it left.
   *
   * @param {DragEvent} [event] The `dragend`, when it came.
   */
  end(event) {
    if (this.#ended) {
      return;
    }
    const dt = event?.dataTransfer;
    let peek = false;
    if (event && !this.#dropping) {
      const { screenX: x, screenY: y } = event;
      // On Wayland, a drop another window took, Sval's or another app's,
      // reports the effect it took.
      peek =
        this.#outside &&
        !!dt &&
        !dt.mozUserCancelled &&
        (onWayland() ? dt.dropEffect == "none" : outsideEveryWindow(x, y));
      const pinned = peek ? null : this.#panel.pins?.takeDropped();
      if (peek) {
        this.#openPeek(x, y);
      } else if (pinned) {
        this.#toPin(this.#pointer(event), pinned);
      } else {
        this.#backToRow(this.#pointer(event));
      }
    }
    if (!peek) {
      this.#closeGrow();
    }
    this.#cleanUp();
  }

  #cleanUp() {
    if (this.#dropping) {
      return;
    }
    this.#ended = true;
    for (const remove of this.#listeners.splice(0)) {
      remove();
    }
    this.#layer?.remove();
    this.#showRoom(null);
    this.#popup?.remove();
    if (this.#pictureIsOurs) {
      const url = this.#picture;
      this.#win.setTimeout(
        () => this.#win.URL.revokeObjectURL(url),
        LAND_MS + SHOW_WAIT_MS + FADE_MS
      );
      this.#pictureIsOurs = false;
    }
  }

  /**
   * Flies the pin the card shows from the pointer into the pin it made,
   * once the pins row draws it.
   *
   * @param {{x: number, y: number}} at
   * @param {Promise<?Element>} pinned The new pin's tile, or null for none.
   */
  async #toPin(at, pinned) {
    const win = this.#win;
    if (this.#still || !this.#popup.firstElementChild) {
      return;
    }
    const from = this.#popup.firstElementChild.getBoundingClientRect();
    const tile = await pinned;
    const rect = tile?.isConnected ? tile.getBoundingClientRect() : null;
    if (!rect?.width || win.closed) {
      return;
    }
    const doc = win.document;
    const box = doc.createElementNS(HTML_NS, "div");
    box.className = "sval-drag-landing";
    const card = this.#buildCard("pin");
    card.classList.add("sval-drag-card-flying");
    place(card, rect);
    box.append(card);
    doc.documentElement.append(box);
    const start = {
      left: at.x - from.width / 2,
      top: at.y - from.height / 2,
      width: from.width,
      height: from.height,
    };
    flyFrom(card, start, rect).then(() => fadeOut(card, () => box.remove()));
  }

  /**
   * Shrinks the card from the pointer back into the row it left, laid out
   * again once the tree has drawn what the drag wrote.
   *
   * @param {{x: number, y: number}} at
   */
  #backToRow(at) {
    const win = this.#win;
    if (this.#still || !this.#popup.firstElementChild) {
      return;
    }
    const wasCard = this.#popup.firstElementChild.dataset.look === "card";
    win.requestAnimationFrame(() => {
      const rect = this.#subject.rowRect();
      if (!rect?.width) {
        return;
      }
      const doc = win.document;
      const box = doc.createElementNS(HTML_NS, "div");
      box.className = "sval-drag-landing";
      const card = this.#buildCard("row");
      card.classList.add("sval-drag-card-flying");
      place(card, rect);
      box.append(card);
      doc.documentElement.append(box);
      const from = wasCard
        ? this.#cardAt(at, { left: 0, top: 0 })
        : {
            left: at.x - ROW_GRIP,
            top: at.y - rect.height / 2,
            width: rect.width,
            height: rect.height,
          };
      flyFrom(card, from, rect).then(() => fadeOut(card, () => box.remove()));
    });
  }

  /**
   * Opens the popup a card grows into a Peek in, over the screen under
   * `x`, `y`, while the pointer is outside the window, so the growing
   * starts as soon as the tab is let go.
   *
   * @param {number} x
   * @param {number} y
   */
  #openGrow(x, y) {
    const area = lazy.SvalPeek.screenArea(this.#win, x, y);
    if (this.#grow) {
      if (inside({ x, y }, this.#grow.area)) {
        return;
      }
      this.#closeGrow();
    }
    const doc = this.#win.document;
    const popup = doc.createXULElement("panel");
    popup.setAttribute("noautohide", "true");
    popup.setAttribute("flip", "none");
    popup.setAttribute("level", "top");
    popup.className = "sval-drag-popup sval-peek-grow";
    popup.style.width = `${area.width}px`;
    popup.style.height = `${area.height}px`;
    (doc.getElementById("mainPopupSet") ?? doc.documentElement).append(popup);
    const shown = new Promise(resolve =>
      popup.addEventListener("popupshown", resolve, { once: true })
    );
    popup.openPopupAtScreen(area.left, area.top, false);
    this.#grow = { popup, area, shown };
  }

  #closeGrow() {
    const grow = this.#grow;
    this.#grow = null;
    if (grow) {
      grow.popup.hidePopup();
      grow.popup.remove();
    }
  }

  /**
   * Covers the page the tab showed, in this window, with its drawing, so
   * the window's next tab fades in under it once the Peek shows. A page that
   * is no tab covers nothing.
   *
   * @returns {Element|null} the cover.
   */
  #coverPage() {
    const { tab } = this.#subject;
    const frame = tab?.linkedBrowser?.closest(
      ".split-view-panel, .browserSidebarContainer"
    );
    const rect = frame?.getBoundingClientRect();
    if (!this.#drawing || !tab.selected || !rect?.width) {
      return null;
    }
    const doc = this.#win.document;
    const box = doc.createElementNS(HTML_NS, "div");
    box.className = "sval-drag-landing";
    const cover = doc.createElementNS(HTML_NS, "div");
    cover.className = "sval-page-cover";
    place(cover, rect);
    const browserRect = tab.linkedBrowser.getBoundingClientRect();
    this.#drawing.style.marginTop = `${browserRect.top - rect.top}px`;
    cover.append(this.#drawing);
    box.append(cover);
    doc.documentElement.append(box);
    return box;
  }

  /**
   * Grows the card into the window a Peek opens as, and opens the drag's
   * subject in that Peek ({@link DragSubject}'s `openInPeek`).
   *
   * @param {number} x The pointer, in screen pixels.
   * @param {number} y
   */
  async #openPeek(x, y) {
    const win = this.#win;
    const subject = this.#subject;
    if (!subject.canPeek()) {
      this.#closeGrow();
      return;
    }
    // Another app can take the front while the drag hovers over its window,
    // and a window Sval opens then stays behind that app's: Gecko shows a
    // new window with `makeKeyAndOrderFront:` alone (`nsCocoaWindow::Show`),
    // which activates no app. The drop is the user's own act in Sval, so
    // Sval asks to be the active app again before the Peek opens.
    if (AppConstants.platform == "macosx" && !Services.focus.activeWindow) {
      Cc["@mozilla.org/widget/macdocksupport;1"]
        .getService(Ci.nsIMacDockSupport)
        .activateApplication(true);
    }
    const wayland = onWayland();
    const peekPlace = wayland ? null : lazy.SvalPeek.dropPlace(win, x, y);
    const landed = wayland ? null : this.#growInto(peekPlace, x, y);
    const cover = this.#still ? null : this.#coverPage();
    const done = () => {
      this.#closeGrow();
      cover?.remove();
    };
    try {
      const peek = await subject.openInPeek(peekPlace);
      if (!peek || win.closed) {
        done();
        return;
      }
      await Promise.all([landed, peekShown(peek, win)]);
      const card = this.#grow?.popup.firstElementChild;
      if (card) {
        fadeOut(card, done);
        if (cover) {
          fadeOut(cover, () => {});
        }
      } else {
        done();
      }
    } catch (err) {
      done();
      lazy.SvalLog.warn(
        `a drag out did not open in a Peek: ${lazy.describeError(err)}`
      );
    }
  }

  /**
   * Grows a card from the pointer at `x`, `y` into `to`, the window a Peek
   * opens as: its header, then its page.
   *
   * @param {object} to `{ left, top, width, height }` in screen pixels.
   * @param {number} x
   * @param {number} y
   * @returns {Promise<void>} once it has landed.
   */
  async #growInto(to, x, y) {
    if (this.#still) {
      return;
    }
    if (!this.#grow || !inside({ x, y }, this.#grow.area)) {
      this.#openGrow(x, y);
    }
    const { popup, area, shown } = this.#grow;
    const local = rect => ({
      ...rect,
      left: rect.left - area.left,
      top: rect.top - area.top,
    });
    const card = this.#buildCard("window");
    card.classList.add("sval-drag-card-flying");
    card.style.setProperty("--sval-drag-bar", `${this.#peekHeader()}px`);
    place(card, local(to));
    popup.append(card);
    await shown;
    await flyFrom(card, local(this.#cardAt({ x, y }, area)), local(to));
  }

  /**
   * The height of a Peek's header above its page: an open Peek's, or this
   * window's toolbar's.
   *
   * @returns {number}
   */
  #peekHeader() {
    const measure = win =>
      win
        ? lazy.SvalTabBrowser.of(win).selectedBrowser.getBoundingClientRect()
            .top
        : 0;
    return (
      measure(lazy.SvalPeek.windows().find(peek => !peek.closed)) ||
      measure(this.#win)
    );
  }
}
