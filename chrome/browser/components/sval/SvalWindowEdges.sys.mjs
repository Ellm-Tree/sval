/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The window's margin as the place to resize it from, on macOS.
 *
 * AppKit resizes a window from a band along its frame, most of it past the
 * frame, so the edge a person sees takes a press along a sliver. The chrome's
 * colour between the window's edge and the page, the window's margin
 * (`--sval-window-margin`, `sval-header.css`), takes it instead: a press
 * anywhere in it resizes the window from that edge, and a press near a
 * corner resizes it both ways. Along the top edge the header's row moves the
 * window as a titlebar does, so there only the corners resize.
 *
 * Gecko has no call that hands a press to AppKit's own resize, so the drag
 * sizes the window itself (`nsIBaseWindow.setPositionAndSize`), as the
 * pointer moves.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";

const HTML_NS = "http://www.w3.org/1999/xhtml";

/** The box the edges stand in, over the whole window. */
export const EDGES_ID = "sval-window-edges";

/**
 * Each part of the margin a press resizes from, and which way its drag moves
 * the window's left or right edge (`x`) and its top or bottom one (`y`): -1
 * the left or top, 1 the right or bottom. A corner has two parts, one along
 * each edge, and stands over the edges' parts.
 */
const PARTS = [
  { edge: "left", x: -1, y: 0 },
  { edge: "right", x: 1, y: 0 },
  { edge: "bottom", x: 0, y: 1 },
  { edge: "top-left", x: -1, y: -1 },
  { edge: "top-right", x: 1, y: -1 },
  { edge: "bottom-left", x: -1, y: 1, along: "bottom" },
  { edge: "bottom-left", x: -1, y: 1, along: "side" },
  { edge: "bottom-right", x: 1, y: 1, along: "bottom" },
  { edge: "bottom-right", x: 1, y: 1, along: "side" },
];

/**
 * Which way a part's drag resizes the window, by its `data-edge`.
 *
 * @param {string} edge
 * @returns {{x: number, y: number}}
 */
export function directionOf(edge) {
  const { x, y } = PARTS.find(part => part.edge === edge);
  return { x, y };
}

export const SvalWindowEdges = {
  /**
   * Gives a browser window, a Peek's included, its edges.
   *
   * @param {Window} win
   */
  mount(win) {
    if (AppConstants.platform !== "macosx") {
      return;
    }
    const doc = win.document;
    const box = doc.createElementNS(HTML_NS, "div");
    box.id = EDGES_ID;
    // A target for the pointer alone: the system's own window commands
    // resize the window from the keyboard.
    box.setAttribute("aria-hidden", "true");
    for (const { edge, x, y, along } of PARTS) {
      const part = doc.createElementNS(HTML_NS, "div");
      part.className = "sval-window-edge";
      part.dataset.edge = edge;
      if (along) {
        part.dataset.along = along;
      }
      part.addEventListener("pointerdown", event =>
        startResize(win, event, x, y)
      );
      box.append(part);
    }
    doc.body.append(box);
  },

  /**
   * Makes `el`, which stands in the margin along the window's left or right
   * edge, resize the window as that edge of the margin does: the hidden
   * panel's strip (`SvalPanelReveal`), which stands over it.
   *
   * @param {Window} win
   * @param {Element} el
   */
  resizesFromSide(win, el) {
    if (AppConstants.platform !== "macosx") {
      return;
    }
    el.addEventListener("pointerdown", event => {
      const rect = el.getBoundingClientRect();
      const x = rect.left + rect.width / 2 < win.innerWidth / 2 ? -1 : 1;
      startResize(win, event, x, 0);
    });
  },
};

/**
 * Resizes `win` as the pointer pressed in `event` moves, until it lets go:
 * by `x` and `y` as in {@link PARTS}, the opposite edges staying put.
 *
 * @param {Window} win
 * @param {PointerEvent} event
 * @param {number} x
 * @param {number} y
 */
function startResize(win, event, x, y) {
  if (event.button !== 0) {
    return;
  }
  // The press takes no focus and starts no selection.
  event.preventDefault();
  const part = event.currentTarget;
  part.setPointerCapture(event.pointerId);
  const base = win.docShell.treeOwner.QueryInterface(Ci.nsIBaseWindow);
  const [left, top, width, height] = [{}, {}, {}, {}];
  base.getPositionAndSize(left, top, width, height);
  const start = {
    left: left.value,
    top: top.value,
    width: width.value,
    height: height.value,
  };
  // The window's own position and size are in device pixels, the pointer's
  // in CSS pixels.
  const scale = win.devicePixelRatio;
  const root = win.getComputedStyle(win.document.documentElement);
  const chrome = {
    width: (win.outerWidth - win.innerWidth) * scale,
    height: (win.outerHeight - win.innerHeight) * scale,
  };
  const least = {
    width: (parseFloat(root.minWidth) || 0) * scale + chrome.width,
    height: (parseFloat(root.minHeight) || 0) * scale + chrome.height,
  };
  const from = { x: event.screenX, y: event.screenY };

  const onMove = move => {
    const w = Math.max(
      least.width,
      start.width + x * Math.round((move.screenX - from.x) * scale)
    );
    const h = Math.max(
      least.height,
      start.height + y * Math.round((move.screenY - from.y) * scale)
    );
    base.setPositionAndSize(
      x < 0 ? start.left + start.width - w : start.left,
      y < 0 ? start.top + start.height - h : start.top,
      w,
      h,
      Ci.nsIBaseWindow.eRepaint
    );
  };
  const end = new win.AbortController();
  part.addEventListener("pointermove", onMove, { signal: end.signal });
  part.addEventListener("lostpointercapture", () => end.abort(), {
    signal: end.signal,
  });
}
