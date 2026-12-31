/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Dragging rows in the Workspace panel's tree: what a drop at the pointer
 * would do, the marks that show it, and the write when it lands.
 *
 * The visual language follows Atlassian's drag-and-drop design guidelines,
 * NN/g's article on drag and drop, and Firefox's own tab strip: the dragged
 * row stays in place, dimmed; a line with a dot at its start marks a drop
 * between rows, indented to the depth the node will land at; a solid
 * outline marks a group the node will join. A tab's or split's middle fades
 * the row under its two drops, New group and the split, side by side, the
 * one under the pointer filled. Every route ends in the same move or merge
 * a key or the menu uses, which the panel hands over (`PanelView`).
 *
 * A page dragged from History lands between rows or in a group as a tab
 * dragged in from another window does, and opens there as a new tab
 * (`SvalTabDragOut.openDroppedPage`). History says so in this process as
 * its drag starts ({@link SvalPanelDrag.pageDragStarted}), so no drag from
 * a page can pass for one. A pin dragged from the pins row lands the same
 * way, and is unpinned there (`SvalPinsRow.unpin`): the pins row says so as
 * its drag starts ({@link SvalPanelDrag.pinDragStarted}).
 *
 * The panel makes one of these for its window, and it listens on the tree
 * the panel builds.
 */

import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  NODE_DRAG_TYPE,
  SPLIT_MAX_PANES,
  descendantTabCount,
  dragKind,
  dropIntent,
  dropTarget,
  dropTargets,
  feedItemCopy,
  joinSplitOps,
  mergeSplitsOps,
  mergeTarget,
  reorderPaneTarget,
  splitPanes,
  splitTogetherOps,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import {
  GROUP,
  SPLIT,
  TAB,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import {
  SvalTabDragOut,
  openDroppedPage,
  tabSubject,
} from "moz-src:///browser/components/sval/SvalTabDragOut.sys.mjs";

const text = textFrom("sval/panel.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
});

const XHTML = "http://www.w3.org/1999/xhtml";

/**
 * The node a page dragged in stands for until its tab is filed: a tab in
 * the window's Workspace, outside every group.
 */
const PAGE_PROBE = "sval-dragged-page";

/**
 * Below this width of a row's drop target the row has no split zone: its
 * middle makes a group, and splitting goes through the menu (panel-drag
 * handoff). Its mark is then the New group half alone, across the target.
 */
const SPLIT_ZONE_MIN_ROW_PX = 120;

/**
 * The message for what a drop zone's mark says, drawn on the row and spoken
 * through the panel's live region while the pointer is in it.
 */
const DROP_LABELS = {
  newGroup: "panel-drop-new-group",
  split: "panel-drop-create-split",
  join: "panel-drop-join-split",
  merge: "panel-drop-merge-splits",
  full: "panel-drop-split-full",
};

/**
 * How close to the tree's top or bottom edge a drag scrolls it, and by how
 * much each `dragover`, which Gecko keeps firing while the pointer rests.
 */
const AUTOSCROLL_EDGE_PX = 24;
const AUTOSCROLL_STEP_PX = 8;

/**
 * What a drag reads of its panel, and asks of it.
 *
 * @typedef {object} PanelView
 * @property {object} nodes The document's `nodes` map as the panel draws it.
 * @property {object[]} rows The rows drawn.
 * @property {object|null} els The panel's elements: `tree`, `dropLine`,
 *   `dropMark`, `dropBar` and `dropAnnounce`.
 * @property {object} workspace The window's `SvalWindowWorkspace`.
 * @property {object} selection The window's `SvalPanelSelection`.
 * @property {object|null} engine The window's engine.
 * @property {object|null} observer The window's `SvalTabObserver`.
 * @property {(id: string) => object|null} rowFor A drawn row.
 * @property {(id: string) => Element|null} rowElementFor A drawn row's element.
 * @property {(target: EventTarget, y: number) => Element|null} rowElementAt
 *   The row an event over the tree is on, a card's margin included.
 * @property {(what: string, action: Function) => Promise} guard Runs a
 *   command, as a key's or a menu's runs.
 * @property {(plan: object) => Promise<boolean>} merge Makes a new group.
 * @property {(move: object, options: object) => Promise<boolean>} applyMove
 *   Writes a move.
 * @property {(id: string, kind: string) => void} flashRow Flashes a row.
 * @property {(id: string) => void} focusRow Focuses a row.
 * @property {(id: string, err: Error) => void} logRefusal Logs a write the
 *   engine refused.
 * @property {() => Promise<void>} refresh Reads the tree again and redraws.
 * @property {() => void} pinsDragEnded Tells the pins row a drag is over.
 * @property {(guid: string, place: object) => Promise<void>} unpin Unpins a
 *   pin, its page filed at `place` (`SvalPinsRow.unpinGuid`).
 */

/** One window's drags in its Workspace panel's tree. */
export class SvalPanelDrag {
  #window;

  /** @type {PanelView} */
  #view;

  /**
   * The drag in progress from this window's tree, or null. `id` is the node
   * being dragged, and `carried`, when it is one of a selection, every node
   * the drag moves; `over`, `intent` and `plan` are what a drop now would
   * do, from `dropIntent` and `dropTarget`, `dropTargets` or
   * `mergeTarget`.
   *
   * A tab row dragged in from another window's tree is held here too while
   * it is over this one, with `from` naming that window
   * (`#arriving`). A drag from anywhere else leaves this null,
   * which is how it is refused.
   */
  #drag = null;

  /**
   * The drag of one tab from this tree, followed off it onto the page and
   * out of the window (`SvalTabDragOut`), or null.
   */
  #out = null;

  /**
   * A merge waiting on its name prompt, so both rows keep their outline while
   * the user decides.
   */
  #merge = null;

  /**
   * @param {Window} win The panel's chrome window.
   * @param {PanelView} view
   */
  constructor(win, view) {
    this.#window = win;
    this.#view = view;
  }

  /**
   * Listens for drags on the panel's tree.
   *
   * @param {Element} tree
   */
  listen(tree) {
    tree.addEventListener("dragstart", event => this.#onStart(event));
    tree.addEventListener("dragover", event => this.#onOver(event));
    tree.addEventListener("dragleave", event => this.#onLeave(event));
    tree.addEventListener("drop", event => this.#onDrop(event));
  }

  /** The node a drag from this window's tree carries, if any. */
  get id() {
    return this.#drag?.from ? undefined : this.#drag?.id;
  }

  /**
   * Keeps the rows of a merge outlined while it waits on its name prompt.
   *
   * @param {object|null} plan The merge, or null once it is decided.
   */
  holdMerge(plan) {
    this.#merge = plan;
    this.paint();
  }

  /**
   * Starts a drag. A split's tile carries that one page: out of the split, or
   * along it to another place among its pages. The rest of the split's row,
   * its icon first, carries the whole split. A selected row carries every
   * selected row (spec §10.5).
   *
   * @param {DragEvent} event `dragstart` on a row or a tile.
   */
  #onStart(event) {
    const element = event.target.closest?.(
      '.sval-split-pane[draggable="true"], .sval-row[draggable="true"]'
    );
    const row = element ? this.#view.rowFor(element.dataset.nodeId) : null;
    if (!row) {
      return;
    }
    const id = row.panes ? row.split : row.id;
    const several = this.#view.selection.around(row);
    const kind = dragKind(this.#view.nodes, id);
    // A tab or a split's page alone also goes to the page or out of the
    // window, and shows itself as `SvalTabDragOut`'s card.
    this.#out?.end();
    this.#out =
      !several && (kind === "tab" || kind === "page")
        ? SvalTabDragOut.start(this.#window, tabSubject(this.#window, id))
        : null;
    if (this.#out) {
      const { image, x, y } = this.#out.dragImage;
      event.dataTransfer.setDragImage(image, x, y);
      // The card lands itself: macOS would first slide a refused drag's
      // image back to where it started (`nsDragSession::InvokeDragSessionImpl`).
      event.dataTransfer.mozShowFailAnimation = false;
      // Windows draws its no-drop cursor wherever no window takes the
      // drag, which is where the drag opens a Peek; "default" keeps the
      // arrow (`nsNativeDragSource::GiveFeedback`), as a Firefox tab's drag
      // does.
      event.dataTransfer.mozCursor = "default";
    } else {
      const image = this.#imageFor(row, element);
      if (image) {
        event.dataTransfer.setDragImage(image, 12, image.offsetHeight / 2);
        this.#window.requestAnimationFrame(() => image.remove());
      }
    }
    event.dataTransfer.setData(NODE_DRAG_TYPE, id);
    event.dataTransfer.effectAllowed = "move";
    // On the row itself rather than the tree: a sync can redraw the tree
    // mid-drag, and `dragend` is dispatched to the element the drag began on,
    // which by then is no longer inside it.
    element.addEventListener("dragend", ev => this.end(ev), { once: true });
    this.#drag = {
      id,
      row: row.id,
      rows: several ?? [row.id],
      carried: several ? this.#view.selection.roots(several) : null,
      dimmed: false,
      over: null,
      intent: null,
    };
    // Dimmed on the next frame, because the drag image is taken from the row
    // after this handler returns and a dimmed row would make a dimmed image.
    const drag = this.#drag;
    this.#window.requestAnimationFrame(() => {
      if (this.#drag === drag) {
        drag.dimmed = true;
        this.paint();
      }
    });
  }

  /**
   * The tab row this window's drag carries, for another window's tree to
   * take: one tab, outside every split and selection. Null for any other
   * drag, which no other window takes.
   *
   * @returns {string|null} its node id.
   */
  draggedTab() {
    const drag = this.#drag;
    if (!drag || drag.from || drag.carried) {
      return null;
    }
    return dragKind(this.#view.nodes, drag.id) === "tab" ? drag.id : null;
  }

  /**
   * The drag state for a tab row dragged over this tree from another
   * window's (`draggedTab`), or null for a drag no window here started.
   * It lands as a dragged selection of one does ({@link
   * SvalPanelModel.dropIntent}): beside a row or into a group.
   *
   * @param {DragEvent} event A `dragover` carrying {@link NODE_DRAG_TYPE}.
   * @returns {object|null}
   */
  #arriving(event) {
    const id = event.dataTransfer.mozGetDataAt(NODE_DRAG_TYPE, 0);
    if (!id || !this.#view.nodes[id]) {
      return null;
    }
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      if (win !== this.#window && win.SvalPanel?.drag.draggedTab() === id) {
        return {
          id,
          from: win,
          row: null,
          rows: [],
          carried: [id],
          dimmed: false,
          over: null,
          intent: null,
        };
      }
    }
    return null;
  }

  /**
   * The image a drag shows, for the two drags whose image is not the row
   * they start on: a page leaving its split looks like the tab row it
   * becomes, and a group shows its header alone with how many tabs it holds.
   * Built off screen, because a drag image is a snapshot of a laid-out node.
   *
   * @param {object} row The row or pane dragged.
   * @param {Element} element What the drag started on.
   * @returns {Element|null} the node to snapshot, or null for the row itself.
   */
  #imageFor(row, element) {
    const pane = row.kind === TAB && row.split && !row.panes;
    if (!pane && row.kind !== GROUP) {
      return null;
    }
    const image = element.cloneNode(true);
    image.removeAttribute("id");
    image.classList.add("sval-drag-image");
    if (pane) {
      image.classList.add("sval-row");
      image.dataset.kind = "tab";
    } else {
      const count = descendantTabCount(this.#view.nodes, row.id);
      const note = this.#window.document.createElement("span");
      note.className = "sval-drag-count";
      note.textContent = text("panel-drag-tab-count", { count });
      image.append(note);
    }
    this.#view.els.tree.append(image);
    return image;
  }

  /**
   * Works out what a drop at the pointer would do, and draws it.
   *
   * Calling `preventDefault` is what allows a drop at all, so a place the
   * node cannot go simply does not call it: the platform then shows its own
   * no-drop cursor and no drop event fires.
   *
   * @param {DragEvent} event `dragover` on the tree.
   */
  #onOver(event) {
    const types = event.dataTransfer?.types ?? [];
    if (types.includes(NODE_DRAG_TYPE)) {
      this.#drag ??= this.#arriving(event);
    } else if (this.#page) {
      this.#drag ??= this.#pageArriving();
    } else {
      return;
    }
    const drag = this.#drag;
    if (!drag) {
      return;
    }
    this.#autoScroll(event);
    const element =
      event.target.closest?.(".sval-row") ??
      this.#view.rowElementAt(event.target, event.clientY);
    const over = element ? this.#view.rowFor(element.dataset.nodeId) : null;
    let intent = null;
    let halves = null;
    if (over) {
      const at = this.#pointerOn(element, over, event);
      intent = dropIntent(this.#nodes, drag.id, over, at, drag.carried);
      halves = this.#halves(drag.id, over, at, intent);
    } else {
      // The empty space under the last row is the end of the workspace. The
      // tree's own padding above the first row is not: nothing is drawn
      // there that a drop could be beside.
      const last = this.#view.rowElementFor(this.#view.rows.at(-1)?.id);
      if (
        event.target === this.#view.els.tree &&
        (!last || event.clientY > last.getBoundingClientRect().bottom)
      ) {
        intent = { kind: "end" };
      }
    }
    const plan = intent
      ? this.#plan(drag.id, over, intent, drag.carried)
      : null;
    drag.over = over?.id ?? null;
    drag.intent = plan || intent?.kind === "refused" || halves ? intent : null;
    drag.halves = halves;
    drag.plan = plan;
    this.paint();
    if (plan) {
      event.preventDefault();
      event.dataTransfer.dropEffect =
        drag.page && !drag.page.pin ? "copy" : "move";
    }
  }

  /**
   * The nodes a drop is worked out over: the tree's, and the page a page's
   * drag stands for.
   *
   * @returns {object}
   */
  get #nodes() {
    const nodes = this.#view.nodes;
    if (!this.#drag?.page) {
      return nodes;
    }
    return {
      ...nodes,
      [PAGE_PROBE]: {
        kind: TAB,
        placement: { parent: this.#view.workspace.id },
      },
    };
  }

  /**
   * The page History is dragging over this window, `{ url, title, icon,
   * entry }`, or the pin the pins row is dragging, `{ pin }` with its guid,
   * from its `dragstart` to its `dragend`, or null.
   */
  #page = null;

  /**
   * History starts dragging `page` over this window.
   *
   * @param {object} page As {@link openDroppedPage} takes it.
   */
  pageDragStarted(page) {
    this.#page = page;
  }

  /**
   * The pins row starts dragging the pin `guid`, which a drop on the tree
   * unpins.
   *
   * @param {string} guid
   */
  pinDragStarted(guid) {
    this.#page = { pin: guid };
  }

  /**
   * The drag state for a page dragged from History, which lands as a tab
   * dragged in from another window does (`#arriving`).
   *
   * @returns {object|null}
   */
  #pageArriving() {
    if (!this.#view.observer) {
      return null;
    }
    return {
      id: PAGE_PROBE,
      page: this.#page,
      row: null,
      rows: [],
      carried: [PAGE_PROBE],
      dimmed: false,
      over: null,
      intent: null,
    };
  }

  /**
   * Opens a page dropped on the tree as a new tab
   * (`SvalTabDragOut.openDroppedPage`), shows it, and once the window's tab
   * observer has filed it, moves it where it was dropped.
   *
   * @param {Promise<?object>} opened The tab, as it opens.
   * @param {object[]} moves `#plan`'s, for {@link PAGE_PROBE}.
   */
  async #openPage(opened, moves) {
    const tab = await opened;
    if (tab) {
      lazy.SvalTabBrowser.of(this.#window).selectedTab = tab;
    }
    const observer = this.#view.observer;
    await observer.settled();
    const id = tab && !tab.closing ? observer.nodeIdFor(tab) : null;
    if (!id) {
      return;
    }
    await this.#view.applyMove(
      moves.map(move => ({ ...move, id })),
      { flash: true }
    );
  }

  /**
   * The part of `element` a drop on it is aimed at, in client px: the row
   * past the indent of the groups it is in. A row spans the card of the
   * innermost coloured group it is in, or the panel's width outside one,
   * under every indent, so the drop marks and the middle's two zones are
   * drawn and measured on this box alone, which keeps a half under the
   * pointer exactly where the pointer picks it.
   *
   * The indent ends where the row's padding, less one gap, says: the
   * column of the parent's twisty, which its rail runs down.
   *
   * @param {Element} element A row.
   * @returns {object} `{ left, right, top, bottom }`.
   */
  #targetRect(element) {
    const style = this.#window.getComputedStyle(element);
    const indent = Math.max(
      0,
      parseFloat(style.paddingInlineStart) - parseFloat(style.columnGap)
    );
    const rect = element.getBoundingClientRect();
    const box = {
      left: rect.left,
      right: rect.right,
      top: rect.top,
      bottom: rect.bottom,
    };
    if (style.direction === "rtl") {
      box.right -= indent;
    } else {
      box.left += indent;
    }
    return box;
  }

  /**
   * Where the pointer is on `element`, as {@link SvalPanelModel.dropIntent}
   * asks: from the drop target's inline start (`#targetRect`) and
   * the row's top, the target's width and the row's height, and, on a
   * split's row, the gap between tiles it is nearest: the first tile whose
   * centre is past it, across the tray, or down it when the tiles stack.
   *
   * @param {Element} element The row under the pointer.
   * @param {object} over Its row.
   * @param {DragEvent} event
   * @returns {object} `{ x, y, w, h, slot, narrow }`.
   */
  #pointerOn(element, over, event) {
    const rect = element.getBoundingClientRect();
    const target = this.#targetRect(element);
    const width = target.right - target.left;
    const rtl = this.#window.getComputedStyle(element).direction === "rtl";
    let slot = null;
    if (over.panes) {
      const tiles = [...element.querySelectorAll(".sval-split-pane")].map(
        tile => tile.getBoundingClientRect()
      );
      const stacked = tiles.length > 1 && tiles[1].top >= tiles[0].bottom;
      const before = tile => {
        if (stacked) {
          return event.clientY < tile.top + tile.height / 2;
        }
        const centre = tile.left + tile.width / 2;
        return rtl ? event.clientX > centre : event.clientX < centre;
      };
      const past = tiles.findIndex(before);
      slot = past < 0 ? tiles.length : past;
    }
    return {
      x: rtl ? target.right - event.clientX : event.clientX - target.left,
      y: event.clientY - rect.top,
      w: width,
      h: rect.height,
      slot,
      narrow: width < SPLIT_ZONE_MIN_ROW_PX,
    };
  }

  /**
   * Both drops of a tab's or split's middle, for its mark: New group in the
   * inline-start half and the split in the inline-end half, each asked of
   * `dropIntent` and `#plan` at its own half, so the mark shows what
   * either half would write wherever in the middle the pointer is.
   *
   * @param {string} id The dragged node.
   * @param {object} over The row under the pointer.
   * @param {object} at `#pointerOn`'s answer.
   * @param {object} intent `dropIntent`'s answer at the pointer.
   * @returns {object|null} `{ active, group, split, splits }`: the half
   *   under the pointer ("group" or "split"), whether New group writes, the
   *   split half's kind (split, join, merge, full, or null with no split
   *   zone) and whether it writes. Null outside a middle, or when neither
   *   half writes anything.
   */
  #halves(id, over, at, intent) {
    const middle = ["newGroup", "split", "join", "merge"];
    if (!middle.includes(intent.kind) && !intent.full) {
      return null;
    }
    const nodes = this.#nodes;
    const groupIntent = dropIntent(nodes, id, over, { ...at, x: 0 });
    const group = !!this.#plan(id, over, groupIntent);
    let split = null;
    let splits = false;
    if (!at.narrow) {
      const splitIntent = dropIntent(nodes, id, over, { ...at, x: at.w - 1 });
      split = splitIntent.full ? "full" : splitIntent.kind;
      splits = !!this.#plan(id, over, splitIntent);
    }
    if (!group && !splits) {
      return null;
    }
    return {
      active: intent.kind === "newGroup" ? "group" : "split",
      group,
      split,
      splits,
    };
  }

  /**
   * What a drop of `id` with `intent` writes, before it is let go: the same
   * targets a key or a menu entry writes, so a drop is never a second
   * implementation of one. Null for a drop that writes nothing it could.
   *
   * @param {string} id The dragged node.
   * @param {object|null} over The row under the pointer.
   * @param {object} intent {@link SvalPanelModel.dropIntent}'s answer.
   * @param {string[]|null} [carried] A dragged selection's nodes.
   * @returns {object|null} `{ noop }`, `{ move }`, `{ merge }` or `{ ops }`.
   */
  #plan(id, over, intent, carried = null) {
    const nodes = this.#nodes;
    const overId = over?.split ?? over?.id ?? null;
    // A Satellite Feed's item is never moved, merged or split: dragged out
    // of its feed, it opens an ordinary tab where it lands (feeds spec §1.3).
    if (
      !carried &&
      nodes[id]?.kind === TAB &&
      nodes[nodes[id].placement?.parent]?.source
    ) {
      if (intent.kind === "noop") {
        return { noop: true };
      }
      const copy = feedItemCopy(
        nodes,
        id,
        overId,
        intent.kind,
        this.#view.workspace.id,
        this.#window.crypto.randomUUID()
      );
      return copy && { ops: [copy], flash: [copy.id] };
    }
    if (carried && intent.kind !== "noop" && intent.kind !== "refused") {
      const moves = dropTargets(
        nodes,
        carried,
        overId,
        intent.kind,
        this.#view.workspace.id
      );
      return moves && { move: moves };
    }
    switch (intent.kind) {
      case "noop":
        return { noop: true };
      case "newGroup": {
        const merge = mergeTarget(nodes, id, overId);
        return merge && { merge };
      }
      case "split": {
        const ops = splitTogetherOps(nodes, overId, id, () =>
          this.#window.crypto.randomUUID()
        );
        return ops && { ops, flash: [overId, id] };
      }
      case "join": {
        const ops = joinSplitOps(nodes, overId, id);
        return ops && { ops, flash: [id] };
      }
      case "merge": {
        const ops = mergeSplitsOps(nodes, overId, id);
        return ops && { ops, flash: [overId] };
      }
      case "reorder": {
        const move = reorderPaneTarget(nodes, id, intent.slot);
        return move && { move };
      }
      case "refused":
        return null;
      default: {
        const move = dropTarget(
          nodes,
          id,
          overId,
          intent.kind,
          this.#view.workspace.id
        );
        return move && { move };
      }
    }
  }

  /**
   * Scrolls the tree while a drag rests near its top or bottom edge, so a
   * long workspace can be dragged across without letting go.
   *
   * @param {DragEvent} event
   */
  #autoScroll(event) {
    const tree = this.#view.els.tree;
    const rect = tree.getBoundingClientRect();
    const edge = Math.min(AUTOSCROLL_EDGE_PX, rect.height / 4);
    if (event.clientY < rect.top + edge) {
      tree.scrollTop -= AUTOSCROLL_STEP_PX;
    } else if (event.clientY > rect.bottom - edge) {
      tree.scrollTop += AUTOSCROLL_STEP_PX;
    }
  }

  /**
   * Clears the drop marks once the pointer has left the tree. A `dragleave`
   * also fires moving from one row to the next, and `relatedTarget` is what
   * tells the two apart.
   *
   * @param {DragEvent} event `dragleave` on the tree.
   */
  #onLeave(event) {
    const drag = this.#drag;
    if (!drag || this.#view.els.tree.contains(event.relatedTarget)) {
      return;
    }
    drag.over = null;
    drag.intent = null;
    drag.plan = null;
    // No `dragend` reaches this window for a drag another one started, or
    // for a page's from History.
    if (drag.from || drag.page) {
      this.#drag = null;
    }
    this.paint();
  }

  /** @param {DragEvent} event `drop` on the tree. */
  #onDrop(event) {
    const drag = this.#drag;
    const types = event.dataTransfer?.types ?? [];
    if (!drag?.plan || (!drag.page && !types.includes(NODE_DRAG_TYPE))) {
      return;
    }
    event.preventDefault();
    const { plan, id } = drag;
    if (drag.page?.pin) {
      // The pin's tile can leave the row before its `dragend`.
      this.#page = null;
      this.#drag = null;
      this.paint();
      if (plan.move) {
        const [{ newParent, before, after }] = plan.move;
        this.#view.guard("unpin", () =>
          this.#view.unpin(drag.page.pin, { newParent, before, after })
        );
      }
      return;
    }
    if (drag.page) {
      this.#drag = null;
      this.paint();
      if (plan.move) {
        // The drop's data is read while it is dispatched.
        const opened = openDroppedPage(this.#window, drag.page, event);
        this.#view.guard("drop", () => this.#openPage(opened, plan.move));
      }
      return;
    }
    const into = drag.intent?.kind === "into" ? drag.over : null;
    this.end();
    if (drag.from && plan.move) {
      this.#view.guard("adopt", () => this.#adopt(drag.from, plan.move[0]));
    } else if (plan.merge) {
      this.#view.guard("merge", () => this.#view.merge(plan.merge));
    } else if (plan.ops) {
      this.#view.guard("drop", () => this.#write(id, plan));
    } else if (plan.move) {
      this.#view.guard("move", async () => {
        const moved = await this.#view.applyMove(plan.move, { flash: !into });
        if (moved && into) {
          this.#view.flashRow(into, "sval-row-landed-into");
        }
      });
    }
  }

  /**
   * Moves the tab dropped from window `from` into this window at `move`
   * (`SvalTabs`' `adoptTab`).
   *
   * @param {Window} from The window the drag started in.
   * @param {object} move `{ id, newParent, before, after }`.
   * @returns {Promise<void>}
   */
  async #adopt(from, move) {
    const tab = from.SvalPanel?.observer?.tabFor(move.id);
    if (tab && this.#view.observer) {
      await this.#view.observer.adoptTab(tab, move);
    }
  }

  /**
   * Writes a drop that combines into a split, as one batch, then flashes
   * what arrived: both tiles of a new split, the joined tile, a merge's
   * incoming tiles.
   *
   * @param {string} id The dropped node.
   * @param {object} plan `#plan`'s `{ ops, flash }`.
   */
  async #write(id, plan) {
    try {
      await this.#view.engine.mutate({
        kind: "batch",
        ops: plan.ops,
        now: SvalClock.now(),
      });
    } catch (err) {
      this.#view.logRefusal(id, err);
      await this.#view.refresh();
      return;
    }
    await this.#view.refresh();
    const tiles = new Set();
    for (const flashed of plan.flash) {
      if (this.#view.nodes[flashed]?.kind === SPLIT) {
        for (const run of splitPanes(this.#view.nodes, flashed)) {
          run.forEach(tab => tiles.add(tab));
        }
      } else {
        tiles.add(flashed);
      }
    }
    for (const tile of tiles) {
      this.#view.flashRow(tile, "sval-row-landed-split");
    }
    this.#view.focusRow(id);
  }

  /**
   * Ends a drag, dropped or not. Escape, a drop outside the tree and a drop
   * the tree refused all arrive here through `dragend`, with nothing written
   * to the tree here: a tab's drag that ended outside every window goes to a
   * Peek (`SvalTabDragOut.end`).
   *
   * @param {DragEvent} [event] The `dragend`.
   */
  end(event) {
    this.#out?.end(event);
    this.#out = null;
    const drag = this.#drag;
    if (!drag) {
      return;
    }
    this.#drag = null;
    this.paint();
    this.#view.pinsDragEnded();
    if (!drag.from) {
      for (const win of Services.wm.getEnumerator("navigator:browser")) {
        win.SvalPanel?.drag.endedIn(this.#window);
      }
    }
  }

  /**
   * Ends the drag this tree holds from window `from`, once that window's
   * drag has ended, which can happen over this tree: the drag's `dragend`
   * goes to the element it started on, in `from`.
   *
   * @param {Window} from
   */
  endedIn(from) {
    if (this.#drag?.from === from) {
      this.end();
    }
  }

  /**
   * Ends a page's drag from History, or a pin's from the pins row, which its
   * own `dragend` ends.
   */
  pageDragEnded() {
    this.#page = null;
    if (this.#drag?.page) {
      this.#drag = null;
      this.paint();
    }
  }

  /**
   * Draws the drag in progress, or a merge waiting on its name, onto the
   * rows: the dragged row and everything it carries dimmed, then the mark
   * of what a drop would do: a line for a place in the list, an outline on
   * a collapsed group it goes into, a middle's two halves over the row, and
   * a bar between tiles for a page reordered in its split.
   *
   * Redrawn wholesale from `#drag` each time, and from `render`, which
   * replaces every row, so no rule here depends on what was drawn before.
   */
  paint() {
    const tree = this.#view.els?.tree;
    if (!tree) {
      return;
    }
    for (const element of tree.querySelectorAll(
      ".sval-row-dragging, .sval-drop-into, .sval-drop-merge"
    )) {
      element.classList.remove(
        "sval-row-dragging",
        "sval-drop-into",
        "sval-drop-merge"
      );
    }
    for (const outline of tree.querySelectorAll(".sval-drop-outline")) {
      outline.remove();
    }
    const { dropLine, dropMark, dropBar } = this.#view.els;
    dropLine.hidden = true;
    dropMark.hidden = true;
    dropBar.hidden = true;
    let said = "";

    const merge = this.#merge;
    if (merge) {
      for (const id of merge.members ?? [merge.id, merge.target]) {
        this.#outline(this.#view.rowElementFor(id), "sval-drop-merge");
      }
      this.#say(said);
      return;
    }

    const drag = this.#drag;
    for (const dragged of drag?.dimmed ? drag.rows : []) {
      // A pane is dimmed on its own.
      this.#view.rowElementFor(dragged)?.classList.add("sval-row-dragging");
      const start = this.#view.rows.findIndex(row => row.id === dragged);
      for (let i = start; start >= 0 && i < this.#view.rows.length; i++) {
        if (
          i > start &&
          this.#view.rows[i].depth <= this.#view.rows[start].depth
        ) {
          break;
        }
        this.#view
          .rowElementFor(this.#view.rows[i].id)
          ?.classList.add("sval-row-dragging");
      }
    }
    const kind = drag?.intent?.kind;
    const overElement = this.#view.rowElementFor(drag?.over);
    const overRow = this.#view.rowFor(drag?.over);
    switch (kind) {
      case "into":
        this.#outline(overElement, "sval-drop-into");
        break;
      case "newGroup":
      case "split":
      case "join":
      case "merge":
      case "refused":
        if (drag.halves) {
          said = this.#showMark(overElement, drag.halves);
        }
        break;
      case "reorder":
        this.#showBar(overElement, drag.intent.slot);
        break;
      case "end": {
        const last = this.#view.rowElementFor(this.#view.rows.at(-1)?.id);
        this.#showLine(last ? this.#inTree(last).bottom : 0, 0);
        break;
      }
      case "before":
      case "after":
      case "firstChild": {
        if (!overElement || !overRow) {
          break;
        }
        this.#showLine(
          this.#gapAt(overElement, kind),
          overRow.depth + (kind === "firstChild" ? 1 : 0)
        );
        break;
      }
      default:
        break;
    }
    this.#say(said);
  }

  /**
   * Marks `element` with `state` and outlines its drop target
   * (`#targetRect`): a span in the row, under its content and
   * over its coloured cards, so the outline is drawn on the target alone
   * and the row's text stays on top.
   *
   * @param {Element|null} element The row.
   * @param {string} state `sval-drop-into` for a group the drop goes into,
   *   or `sval-drop-merge` for a row of a new group waiting on its name.
   */
  #outline(element, state) {
    if (!element) {
      return;
    }
    element.classList.add(state);
    const row = element.getBoundingClientRect();
    const target = this.#targetRect(element);
    const outline = this.#window.document.createElementNS(XHTML, "span");
    outline.className = "sval-drop-outline";
    outline.setAttribute("aria-hidden", "true");
    this.#ink(outline, element);
    outline.style.left = `${target.left - row.left}px`;
    outline.style.top = `${target.top - row.top}px`;
    outline.style.width = `${target.right - target.left}px`;
    outline.style.height = `${target.bottom - target.top}px`;
    element.append(outline);
  }

  /**
   * Draws a middle drop's mark over `element`: a cover in the panel's
   * colour that fades the row, and on it the two halves, New group and the
   * split, the one under the pointer filled. A half that would write
   * nothing is drawn faint. The mark covers the row's drop target
   * (`#targetRect`), whose halves are the zones `#pointerOn`
   * measures.
   *
   * @param {Element|null} element The row.
   * @param {object} halves `#halves`'s answer.
   * @returns {string} what the half under the pointer says, when its drop
   *   writes or a full split is why it can't; else empty.
   */
  #showMark(element, halves) {
    if (!element) {
      return "";
    }
    const mark = this.#view.els.dropMark;
    const [groupHalf, splitHalf] = mark.children;
    const groupLabel = text(DROP_LABELS.newGroup);
    const splitLabel = halves.split
      ? text(DROP_LABELS[halves.split], { count: SPLIT_MAX_PANES })
      : "";
    groupHalf.querySelector(".sval-drop-label").textContent = groupLabel;
    splitHalf.querySelector(".sval-drop-label").textContent = splitLabel;
    splitHalf.hidden = !halves.split;
    groupHalf.dataset.kind = "newGroup";
    splitHalf.dataset.kind = halves.split ?? "";
    groupHalf.toggleAttribute("data-active", halves.active === "group");
    splitHalf.toggleAttribute("data-active", halves.active === "split");
    groupHalf.toggleAttribute("data-faint", !halves.group);
    splitHalf.toggleAttribute("data-faint", !halves.splits);
    const onGroup = halves.active === "group";
    mark.dataset.kind = onGroup ? "newGroup" : halves.split;
    this.#ink(mark, element);
    const tree = this.#view.els.tree;
    const origin = tree.getBoundingClientRect();
    const target = this.#targetRect(element);
    mark.style.top = `${target.top - origin.top + tree.scrollTop}px`;
    mark.style.left = `${target.left - origin.left}px`;
    mark.style.width = `${target.right - target.left}px`;
    mark.style.height = `${target.bottom - target.top}px`;
    mark.hidden = false;
    const writes = onGroup ? halves.group : halves.splits;
    if (writes || (!onGroup && halves.split === "full")) {
      return onGroup ? groupLabel : splitLabel;
    }
    return "";
  }

  /**
   * Draws the bar in the gap `slot` of a split's tray, where an Alt-dragged
   * page would land.
   *
   * @param {Element|null} element The split's row.
   * @param {number} slot 0 to the number of tiles.
   */
  #showBar(element, slot) {
    const tiles = [...(element?.querySelectorAll(".sval-split-pane") ?? [])];
    if (!tiles.length) {
      return;
    }
    const treeRect = this.#view.els.tree.getBoundingClientRect();
    const scroll = this.#view.els.tree.scrollTop;
    const first = tiles[0].getBoundingClientRect();
    const stacked =
      tiles.length > 1 && tiles[1].getBoundingClientRect().top >= first.bottom;
    const before = tiles[slot - 1]?.getBoundingClientRect();
    const after = tiles[slot]?.getBoundingClientRect();
    const bar = this.#view.els.dropBar;
    this.#ink(bar, element);
    bar.dataset.stacked = String(stacked);
    // The gap's middle, or just past the end tile for the tray's two ends.
    const gap = (end, start) => {
      if (before && after) {
        return (before[end] + after[start]) / 2;
      }
      return before ? before[end] + 1 : after[start] - 1;
    };
    if (stacked) {
      const y = gap("bottom", "top");
      bar.style.top = `${y - treeRect.top + scroll}px`;
      bar.style.left = `${first.left - treeRect.left - 2}px`;
      bar.style.width = `${first.width + 4}px`;
      bar.style.height = "";
    } else {
      const x = gap("right", "left");
      bar.style.left = `${x - treeRect.left}px`;
      bar.style.top = `${first.top - treeRect.top + scroll - 2}px`;
      bar.style.height = `${first.height + 4}px`;
      bar.style.width = "";
    }
    bar.hidden = false;
  }

  /**
   * Where `element` stands in the tree's scrolled content, which the drop
   * marks are placed in: a row in a group's box is measured from the tree,
   * whatever box it is drawn in.
   *
   * @param {Element} element A row.
   * @returns {{top: number, bottom: number}}
   */
  #inTree(element) {
    const tree = this.#view.els.tree;
    const rect = element.getBoundingClientRect();
    const at = tree.getBoundingClientRect().top - tree.scrollTop;
    return { top: rect.top - at, bottom: rect.bottom - at };
  }

  /**
   * The height a drop beside `element` lands at: the middle of the gap
   * between the two items it lands between, so either item's edge gives the
   * same line. After a group's last item it is that item's bottom edge,
   * inside the group.
   *
   * @param {Element} element The row the pointer is over.
   * @param {string} kind `before`, `after` or `firstChild`.
   * @returns {number} In the tree's own coordinates.
   */
  #gapAt(element, kind) {
    const item = row =>
      row.matches(".sval-group > .sval-row:first-child")
        ? row.parentElement
        : row;
    // A row fading out has no node id.
    const beside = (from, step) => {
      let each = from[step];
      while (each && !each.matches("[data-node-id], [data-group-id]")) {
        each = each[step];
      }
      return each;
    };
    const topOf = each =>
      this.#inTree(each.matches(".sval-group") ? each.firstElementChild : each)
        .top;
    // A card's box paints the gap around the card, so the card ends where its
    // outline does.
    const bottomOf = each => {
      if (each.matches("[data-sval-card]")) {
        const { paddingBottom } = this.#window.getComputedStyle(each);
        return this.#inTree(each).bottom - parseFloat(paddingBottom);
      }
      if (each.matches(".sval-group:not([data-sval-block])")) {
        const inner = [...each.children].findLast(child =>
          child.matches("[data-node-id], [data-group-id]")
        );
        return inner ? bottomOf(inner) : this.#inTree(each).bottom;
      }
      return this.#inTree(each).bottom;
    };
    // An open group's own row is what its first child lands under.
    const near = kind === "firstChild" ? element : item(element);
    const [above, below] =
      kind === "before"
        ? [beside(near, "previousElementSibling"), near]
        : [near, beside(near, "nextElementSibling")];
    if (!above) {
      return topOf(below);
    }
    if (!below) {
      return bottomOf(above);
    }
    return (bottomOf(above) + topOf(below)) / 2;
  }

  /**
   * Draws `mark` in the colour of the row it is for: the innermost coloured
   * group's ink inside one, and the accent elsewhere.
   *
   * @param {Element} mark The drop mark, outline or bar.
   * @param {Element} element The row.
   */
  #ink(mark, element) {
    let ink = "";
    if (element.hasAttribute("data-sval-fill")) {
      ink = this.#window
        .getComputedStyle(element)
        .getPropertyValue("--sval-ink");
    }
    ink = ink.trim();
    if (ink) {
      mark.style.setProperty("--sval-drop-c", ink);
    } else {
      mark.style.removeProperty("--sval-drop-c");
    }
  }

  /**
   * Says what a drop would do through the live region, once per change.
   *
   * @param {string} said
   */
  #say(said) {
    const region = this.#view.els.dropAnnounce;
    if (region.textContent !== said) {
      region.textContent = said;
    }
  }

  /**
   * @param {number} y Where the line goes, in the tree's own coordinates.
   * @param {number} depth The depth the node will land at, which is what the
   *   line is indented to.
   */
  #showLine(y, depth) {
    const line = this.#view.els.dropLine;
    line.style.top = `${y}px`;
    line.style.setProperty("--sval-drop-depth", String(depth));
    line.hidden = false;
  }
}
