/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The edge a box beside the page is resized by: the Workspace panel's and the
 * sidebar's. A drag or the arrow keys move it, and a double-click or Enter
 * puts back the box's default width. It is the ARIA window splitter (WAI-ARIA
 * APG, "Window Splitter"), with Home and End taking the box to its narrowest
 * and widest. A box here has no collapsed state, so Enter restores its
 * default instead of collapsing it. The box's stylesheet `min-width` and
 * `max-width` bound it, and the width kept is the one it ends up drawn at.
 */

/**
 * @param {Element} box The box the edge resizes.
 * @param {object} options
 * @param {string} options.className The edge's class, which its box's
 *   stylesheet places by.
 * @param {string} options.label What the edge is called, as
 *   assistive technology reads it.
 * @param {(width: number|null) => void} options.keep Records the width
 *   the box is drawn at, or null for its default, and draws it.
 * @param {(width: number, growing: boolean|null) => number} [options.snap]
 *   The width the box takes for `width`, `growing` saying which way a key
 *   moved it, or null for a drag.
 * @returns {Element} the edge.
 */
export function buildEdge(box, { className, label, keep, snap = w => w }) {
  const doc = box.ownerDocument;
  const win = doc.defaultView;
  const edge = doc.createElementNS("http://www.w3.org/1999/xhtml", "div");
  edge.className = className;
  edge.setAttribute("role", "separator");
  edge.setAttribute("aria-orientation", "vertical");
  edge.setAttribute("aria-label", label);
  edge.tabIndex = 0;

  // Which way along x widens the box: towards the page, wherever the box
  // sits and whichever way the window's text runs.
  const widening = () => {
    const own = box.getBoundingClientRect();
    const at = edge.getBoundingClientRect();
    return at.left + at.width / 2 > own.left + own.width / 2 ? 1 : -1;
  };
  const width = () => box.getBoundingClientRect().width;
  // Measured when it is read, so the box's layout is never forced only to
  // keep this current.
  const sayWidth = () =>
    edge.setAttribute("aria-valuenow", String(Math.round(width())));
  // The range the value is read against: the stylesheet's bounds, which
  // Home and End go to. The maximum is a share of the window, so it follows
  // the window's size.
  const sayBounds = () => {
    const style = win.getComputedStyle(box);
    edge.setAttribute("aria-valuemin", String(parseFloat(style.minWidth)));
    edge.setAttribute(
      "aria-valuemax",
      String(Math.round(parseFloat(style.maxWidth)))
    );
  };
  const onResize = () => {
    if (edge.isConnected) {
      sayBounds();
    } else {
      win.removeEventListener("resize", onResize);
    }
  };
  sayBounds();
  win.addEventListener("resize", onResize);
  edge.addEventListener("focus", sayBounds);
  edge.addEventListener("focus", sayWidth);
  const kept = () => {
    keep(Math.round(width()));
    sayWidth();
  };
  const reset = () => {
    keep(null);
    sayWidth();
  };

  let drag = null;
  edge.addEventListener("pointerdown", event => {
    if (event.button !== 0) {
      return;
    }
    event.preventDefault();
    edge.setPointerCapture(event.pointerId);
    drag = { x: event.clientX, width: width(), sign: widening(), moved: false };
    box.toggleAttribute("sval-resizing", true);
  });
  edge.addEventListener("pointermove", event => {
    if (drag && event.clientX !== drag.x) {
      drag.moved = true;
      const to = drag.width + drag.sign * (event.clientX - drag.x);
      box.style.width = `${snap(Math.max(0, to), null)}px`;
    }
  });
  // A press that never moved keeps no width: the box stays on the default,
  // or on the width it was given for a wider window.
  const end = () => {
    if (drag) {
      const { moved } = drag;
      drag = null;
      box.removeAttribute("sval-resizing");
      if (moved) {
        kept();
      }
    }
  };
  edge.addEventListener("pointerup", end);
  edge.addEventListener("lostpointercapture", end);
  edge.addEventListener("dblclick", reset);
  edge.addEventListener("keydown", event => {
    if (event.altKey || event.ctrlKey || event.metaKey) {
      return;
    }
    const step = { ArrowLeft: -1, ArrowRight: 1 }[event.key];
    if (step) {
      const by = (event.shiftKey ? 64 : 16) * step * widening();
      box.style.width = `${snap(width() + by, by > 0)}px`;
      kept();
    } else if (event.key === "Home" || event.key === "End") {
      // The stylesheet's bounds clamp a width past them to the bound.
      box.style.width = event.key === "Home" ? "0px" : `${win.innerWidth}px`;
      kept();
    } else if (event.key === "Enter") {
      reset();
    } else {
      return;
    }
    event.preventDefault();
  });
  return edge;
}
