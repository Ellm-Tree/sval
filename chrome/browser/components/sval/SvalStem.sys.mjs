/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The stem (messages spec §9.4): a popover joined to the button it grows
 * from, the button's face, a stem from it, 12px concave fillets where the
 * stem meets the content and the content's rounded box traced as one SVG
 * path, filled in the popover's fill and stroked once in its edge. Every
 * popover that grows from its button draws through this module, from any
 * side of the button, and `sval-stem.css` holds every rule that draws it.
 *
 * A popup grows a stem while it carries `sval-stem-host`:
 * - `sval-stem-side`: the side of its button it grows from, `top`,
 *   `bottom`, `left` or `right` (`bottom` where it names none);
 * - `sval-stem-hang`: it reaches 32px past its button on each side and
 *   stands inside the window by its shadow's reach, as the header's panels
 *   do; without it, it is at least as wide as its button and keeps the place
 *   Gecko gives it, as the Workspace panel's menus do;
 * - `sval-stem-off`: it opens with no stem this time.
 * The popup's fill covers the face, and the popup draws the face again over
 * it ({@link showFace}). One whose window shows the system's backdrop, as a
 * see-through window's do, gives the backdrop the same shape
 * ({@link shapeWindow}).
 * It grows out of its button as it opens ({@link growOut}) and back into it as
 * it is dismissed ({@link shrink}), unless motion is reduced.
 * A popover whose button stands inside an element whose `sval-stem-beside`
 * names a width, while that element is no wider, opens beside the button,
 * on the side facing the window's middle, in place of its own.
 * The button it grows from is the toolbarbutton around its anchor, as
 * `panel.js` marks `[open]`, or the anchor itself. Its face, chosen as the
 * popover opens ({@link faceOf}), is the pill the button stands alone in,
 * whether the button draws it or a box around it does; else the button's
 * circle. The button carries `sval-stem` and the face `sval-stem-anchor`,
 * each naming the side, while the stem is drawn, and the face is then one
 * surface in the popover's fill (`sval-stem.css`).
 *
 * An element in a window's own document draws the same shape around itself
 * through {@link SvalStem.drawIn}, from a face it gives.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PanelMultiView:
    "moz-src:///browser/components/customizableui/PanelMultiView.sys.mjs",
});

const STEM_CSS = "chrome://browser/content/sval/sval-stem.css";
const SVG_NS = "http://www.w3.org/2000/svg";

/** The concave fillets' radius where the stem meets the content (§9.4). */
export const STEM_FILLET = 12;

/** The edge's width (`sval-stem.css`). */
const STEM_EDGE = 1;

/**
 * Each side a popover can grow from, and how the shape turns to face it.
 * The shape is worked out as if the content hung below the face, in lengths
 * along the face (`u`) and away from it (`v`); `map` turns those into the
 * frame's `x` and `y`, and `unmap` turns them back. A `mirrored` turn
 * reverses the path's direction, so each arc's sweep flag flips with it.
 */
const SIDES = {
  bottom: { map: (u, v) => [u, v], unmap: (x, y) => [x, y], mirrored: false },
  top: { map: (u, v) => [u, -v], unmap: (x, y) => [x, -y], mirrored: true },
  right: { map: (u, v) => [v, u], unmap: (x, y) => [y, x], mirrored: true },
  left: { map: (u, v) => [-v, u], unmap: (x, y) => [y, -x], mirrored: false },
};

/**
 * How far past its box each shadow of `--sval-stem-box-shadow` is kept
 * where the shape is cut from it, past its reach
 * (`--sval-stem-shadow-reach`).
 */
const SHADOW_ROOM = 24;

/** The custom properties a placed stem sets on its popup. */
const STEM_PROPERTIES = [
  "--sval-fillet-left",
  "--sval-fillet-right",
  "--sval-corner-left",
  "--sval-corner-right",
  "--sval-stem-drop",
  "--sval-stem-wide-start",
  "--sval-stem-wide-end",
  "--sval-stem-face-h",
  "--sval-stem-w",
  "--sval-stem-room",
  "--sval-stem-top-trim",
  "--sval-stem-body-left",
  "--sval-stem-body-top",
  "--sval-stem-body-width",
  "--sval-stem-body-height",
  "--sval-stem-body-radius",
  "--sval-stem-tab-left",
  "--sval-stem-tab-top",
  "--sval-stem-tab-width",
  "--sval-stem-tab-height",
  "--sval-stem-tab-radius",
  "--sval-stem-body-cut",
  "--sval-stem-tab-cut",
  "--sval-stem-face-left",
  "--sval-stem-face-top",
  "--sval-stem-face-width",
  "--sval-stem-face-height",
  "--sval-stem-face-image",
  "--sval-stem-grow-clip",
  "--sval-stem-grow-fade",
];

/**
 * Whether a popover grows out of its button and goes back into it, which it
 * does on macOS alone. On Linux GTK's surface, Gecko's and the blur each
 * change on every frame, and a large popover on a high resolution laptop
 * screen misses every second one. On Windows its frame rate is unmeasured.
 */
const MOVES = AppConstants.platform === "macosx";

/**
 * A permission prompt stays put. `PopupNotifications` ignores a press on its
 * buttons for a moment after it shows (`security.notification_enable_delay`),
 * so a page can't have a press land on a button nobody has seen, and a prompt
 * that grew would spend that time with its buttons covered.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 * @returns {boolean} Whether `popup` moves as it opens and closes.
 */
function moves(popup, win) {
  return (
    MOVES &&
    popup.id !== "notification-popup" &&
    !win.matchMedia("(prefers-reduced-motion: reduce)").matches
  );
}

/** How long a popover takes to grow out of its button, in ms. */
const GROW_MS = 260;

/** The most one frame grows it by, in ms. */
const GROW_STEP_MS = 20;

/** Slow to leave the button and slow to land, as the address bar's list. */
const GROW_EASING = "cubic-bezier(0.45, 0, 0.15, 1)";

/**
 * @param {Element} el
 * @returns {string} The side `el` grows from: a key of {@link SIDES}.
 */
function sideOf(el) {
  const side = el.getAttribute("sval-stem-side");
  return Object.hasOwn(SIDES, side) ? side : "bottom";
}

/**
 * Turns a rect through one of {@link SIDES}' maps.
 *
 * @param {{left: number, top: number, right: number, bottom: number}} rect
 * @param {function(number, number): number[]} turn `map` or `unmap`.
 * @returns {{left: number, top: number, right: number, bottom: number}}
 */
function turnRect(rect, turn) {
  const [a, b] = turn(rect.left, rect.top);
  const [c, d] = turn(rect.right, rect.bottom);
  return {
    left: Math.min(a, c),
    top: Math.min(b, d),
    right: Math.max(a, c),
    bottom: Math.max(b, d),
  };
}

/** Each corner's name and the way it points, as the shape has them. */
const CORNERS = { tl: [-1, -1], tr: [1, -1], br: [1, 1], bl: [-1, 1] };

/**
 * @param {number[]} way A corner's way, turned by a side's `map`.
 * @returns {string} The corner of the frame it points to.
 */
function cornerAt([x, y]) {
  return `${y < 0 ? "t" : "b"}${x < 0 ? "l" : "r"}`;
}

/**
 * @param {{tl: number, tr: number, br: number, bl: number}} radii In the
 *   frame.
 * @param {object} side One of {@link SIDES}.
 * @returns {{tl: number, tr: number, br: number, bl: number}} The same
 *   radii, at the corners the shape has them.
 */
function radiiToShape(radii, side) {
  const out = {};
  for (const [name, way] of Object.entries(CORNERS)) {
    out[name] = radii[cornerAt(side.map(...way))];
  }
  return out;
}

/**
 * @param {{tl: number, tr: number, br: number, bl: number}} radii As the
 *   shape has them.
 * @param {object} side One of {@link SIDES}.
 * @returns {{tl: number, tr: number, br: number, bl: number}} The same
 *   radii, at the frame's corners.
 */
function radiiFromShape(radii, side) {
  const out = {};
  for (const [name, way] of Object.entries(CORNERS)) {
    out[cornerAt(side.map(...way))] = radii[name];
  }
  return out;
}

/**
 * The corner radii `el` is drawn with: CSS scales all four down by one
 * factor where two on a side add up to more than the side
 * (CSS Backgrounds 3 §5.5), as a pill's 999px radius is.
 *
 * @param {Element} el
 * @param {{width: number, height: number}} rect `el`'s border box.
 * @returns {{tl: number, tr: number, br: number, bl: number}}
 */
function cornerRadii(el, rect) {
  const style = el.documentGlobal.getComputedStyle(el);
  const [tl, tr, br, bl] = [
    style.borderTopLeftRadius,
    style.borderTopRightRadius,
    style.borderBottomRightRadius,
    style.borderBottomLeftRadius,
  ].map(value => parseFloat(value) || 0);
  const fit = (length, a, b) => (a + b > length ? length / (a + b) : 1);
  const scale = Math.min(
    fit(rect.width, tl, tr),
    fit(rect.width, bl, br),
    fit(rect.height, tl, bl),
    fit(rect.height, tr, br)
  );
  return { tl: tl * scale, tr: tr * scale, br: br * scale, bl: bl * scale };
}

/**
 * The SVG path of the joined shape, clockwise from the face's top left as
 * the shape has it, grown outward by `grow`: the face's far corners and
 * sides, the stem, its concave fillets and the body's rounded box. Grown by
 * half the edge's width, the path is where the edge's stroke runs, so the
 * edge lies outside the shape, as a box's border does. The shape is given as
 * if the body hung below the face, and `side` turns each point to where it
 * is drawn.
 *
 * @param {object} shape
 * @param {{left: number, top: number, right: number, bottom: number}} shape.face
 * @param {{tl: number, tr: number}} shape.faceRadii
 * @param {{left: number, right: number}} shape.stem Within the face.
 * @param {{left: number, top: number, right: number, bottom: number}} shape.body
 * @param {{tl: number, tr: number, br: number, bl: number}} shape.radii The body's.
 * @param {{left: number, right: number}} shape.fillets
 * @param {number} grow
 * @param {object} side One of {@link SIDES}.
 * @returns {string}
 */
function stemPath({ face, faceRadii, stem, body, radii, fillets }, grow, side) {
  const o = grow;
  const n = value => Math.round(value * 1000) / 1000;
  const at = (x, y) => side.map(x, y).map(n).join(" ");
  const d = [];
  const line = (x, y) => d.push(`L${at(x, y)}`);
  const arc = (r, sweep, x, y) =>
    d.push(
      `A${n(r)} ${n(r)} 0 0 ${side.mirrored ? 1 - sweep : sweep} ${at(x, y)}`
    );
  // A square corner, grown, is its corner point: the stroke's miter join
  // keeps it square.
  const convex = (r, x, y, cornerX, cornerY) => {
    if (r > 0) {
      arc(r + o, 1, x, y);
    } else {
      line(cornerX, cornerY);
      line(x, y);
    }
  };
  // Where the body's near corner is narrower than the growth, its grown arc
  // starts or ends inside the stem's grown side, so the path meets the arc
  // where the side crosses it.
  const meet = (cx, r, x) =>
    body.top + r - Math.sqrt(Math.max(0, (r + o) ** 2 - (x - cx) ** 2));
  const apart = 1 / 60;

  d.push(`M${at(face.left - o, face.top + faceRadii.tl)}`);
  convex(
    faceRadii.tl,
    face.left + faceRadii.tl,
    face.top - o,
    face.left - o,
    face.top - o
  );
  line(face.right - faceRadii.tr, face.top - o);
  convex(
    faceRadii.tr,
    face.right + o,
    face.top + faceRadii.tr,
    face.right + o,
    face.top - o
  );
  if (face.right - stem.right > apart) {
    line(face.right + o, face.bottom + o);
    line(stem.right + o, face.bottom + o);
  }
  if (body.right - stem.right > apart) {
    const cx = body.right - radii.tr;
    if (fillets.right) {
      line(stem.right + o, body.top - fillets.right);
      arc(fillets.right - o, 0, stem.right + fillets.right, body.top - o);
      line(cx, body.top - o);
      convex(
        radii.tr,
        body.right + o,
        body.top + radii.tr,
        body.right + o,
        body.top - o
      );
    } else if (radii.tr > 0 && cx < stem.right + o) {
      line(stem.right + o, meet(cx, radii.tr, stem.right + o));
      arc(radii.tr + o, 1, body.right + o, body.top + radii.tr);
    } else {
      line(stem.right + o, body.top - o);
      line(cx, body.top - o);
      convex(
        radii.tr,
        body.right + o,
        body.top + radii.tr,
        body.right + o,
        body.top - o
      );
    }
  }
  line(body.right + o, body.bottom - radii.br);
  convex(
    radii.br,
    body.right - radii.br,
    body.bottom + o,
    body.right + o,
    body.bottom + o
  );
  line(body.left + radii.bl, body.bottom + o);
  convex(
    radii.bl,
    body.left - o,
    body.bottom - radii.bl,
    body.left - o,
    body.bottom + o
  );
  if (stem.left - body.left > apart) {
    const cx = body.left + radii.tl;
    line(body.left - o, body.top + radii.tl);
    if (fillets.left) {
      convex(radii.tl, cx, body.top - o, body.left - o, body.top - o);
      line(stem.left - fillets.left, body.top - o);
      arc(fillets.left - o, 0, stem.left - o, body.top - fillets.left);
    } else if (radii.tl > 0 && cx > stem.left - o) {
      arc(radii.tl + o, 1, stem.left - o, meet(cx, radii.tl, stem.left - o));
    } else {
      convex(radii.tl, cx, body.top - o, body.left - o, body.top - o);
      line(stem.left - o, body.top - o);
    }
  }
  if (stem.left - face.left > apart) {
    line(stem.left - o, face.bottom + o);
    line(face.left - o, face.bottom + o);
  }
  d.push("Z");
  return d.join("");
}

/**
 * Lays out the stem between `face` and `content`, given in one frame, as the
 * shape has them: a content side that comes within `snap` of the face's is
 * put on it, so the edge runs along both in one straight line; the stem
 * runs within the content's near edge; and each end of the stem gets a
 * fillet where there is room for one and a square corner where there is
 * none, so the content's side runs into the stem.
 *
 * @param {object} rects
 * @param {{left: number, top: number, right: number, bottom: number}} rects.face
 * @param {{left: number, top: number, right: number, bottom: number}} rects.content
 * @param {object} side One of {@link SIDES}.
 * @param {number} snap
 * @returns {?object} Null where the content stands on another side of the
 *   face, or not across from it.
 */
function layOut({ face, content }, side, snap) {
  if (!onSide({ face, content }, side)) {
    return null;
  }
  const faceShape = turnRect(face, side.unmap);
  const body = turnRect(content, side.unmap);
  // A content edge that reaches into the face is put on the face's edge.
  body.top = Math.max(body.top, faceShape.bottom);
  for (const end of ["left", "right"]) {
    if (Math.abs(body[end] - faceShape[end]) < snap) {
      body[end] = faceShape[end];
    }
  }
  const stem = {
    left: Math.max(faceShape.left, body.left),
    right: Math.min(faceShape.right, body.right),
  };
  if (stem.right <= stem.left) {
    return null;
  }
  const rooms = { left: stem.left - body.left, right: body.right - stem.right };
  const fillets = {
    left: rooms.left >= STEM_FILLET ? STEM_FILLET : 0,
    right: rooms.right >= STEM_FILLET ? STEM_FILLET : 0,
  };
  return { face: faceShape, body, stem, rooms, fillets };
}

/**
 * Whether `content` stands on `side` of `face`. A content edge that reaches
 * into the face still does, short of where the stem's margins put it by
 * however its window was rounded or moved; one past the face's middle
 * stands on another side, where Gecko flipped it.
 *
 * @param {object} rects
 * @param {{left: number, top: number, right: number, bottom: number}} rects.face
 * @param {{left: number, top: number, right: number, bottom: number}} rects.content
 * @param {object} side One of {@link SIDES}.
 * @returns {boolean}
 */
function onSide({ face, content }, side) {
  const faceShape = turnRect(face, side.unmap);
  return (
    turnRect(content, side.unmap).top >= (faceShape.top + faceShape.bottom) / 2
  );
}

/**
 * Traces what {@link layOut} laid out, back in its frame.
 *
 * @param {object} layout
 * @param {object} side One of {@link SIDES}.
 * @param {{tl: number, tr: number, br: number, bl: number}} faceRadii In the
 *   frame.
 * @param {{tl: number, tr: number, br: number, bl: number}} contentRadii In
 *   the frame.
 * @returns {{edge: string, edgeFrom: Function, tab: object, tabRadii: object, body: object}}
 *   The outline's path, the same path from a box's top left, the face and
 *   stem's box and its corners, and the content's box as the shape draws it.
 */
function trace(layout, side, faceRadii, contentRadii) {
  const { face, body, stem, fillets } = layout;
  const shape = {
    face,
    faceRadii: radiiToShape(faceRadii, side),
    stem,
    body,
    radii: radiiToShape(contentRadii, side),
    fillets,
  };
  return {
    edge: stemPath(shape, STEM_EDGE / 2, side),
    edgeFrom: ({ left, top }) =>
      stemPath(shape, STEM_EDGE / 2, {
        ...side,
        map: (u, v) => {
          const [x, y] = side.map(u, v);
          return [x - left, y - top];
        },
      }),
    tab: turnRect(
      { left: face.left, right: face.right, top: face.top, bottom: body.top },
      side.map
    ),
    tabRadii: radiiFromShape(
      { tl: shape.faceRadii.tl, tr: shape.faceRadii.tr, br: 0, bl: 0 },
      side
    ),
    body: turnRect(body, side.map),
  };
}

/**
 * The shape {@link layOut} laid out, part grown: the neck runs out of
 * the face first, round at its tip, and the body swells from that tip. Each
 * fillet and corner is as round as the room it has at that moment lets it
 * be, so the outline has no step in it, and at 1 it is the layout as given.
 *
 * @param {object} layout From {@link layOut}.
 * @param {object} side One of {@link SIDES}.
 * @param {{tl: number, tr: number, br: number, bl: number}} contentRadii In
 *   the frame.
 * @param {number} grown From 0, all of it in the face, to 1.
 * @returns {{layout: object, contentRadii: object}}
 */
function growLayout(layout, side, contentRadii, grown) {
  if (grown >= 1) {
    return { layout, contentRadii };
  }
  const { face, body, stem, rooms, fillets } = layout;
  const radii = radiiToShape(contentRadii, side);
  const between = (from, to, share) => from + (to - from) * share;
  // The neck runs out at its own width until the body under it is as tall as
  // its corners need; the body widens from there. A body wider than it is
  // tall starts to widen slowly, or it would be a sliver across the neck's
  // foot, and a tall one at once, or it would be a long tongue.
  const reach = body.bottom - face.bottom;
  const neck = Math.min(
    0.35,
    (body.top - face.bottom + 2 * Math.max(radii.bl, radii.br)) / reach
  );
  const spread = Math.max(0, (grown - neck) / (1 - neck));
  const tall = Math.min(
    1,
    Math.max(
      0,
      (body.bottom - body.top) / Math.max(1, rooms.left + rooms.right) - 0.5
    )
  );
  const widened = between(
    spread * spread * (3 - 2 * spread),
    1 - (1 - spread) ** 2,
    tall
  );
  const bottom = face.bottom + reach * grown;
  const grownBody = {
    left: between(stem.left, body.left, widened),
    right: between(stem.right, body.right, widened),
    top: spread ? Math.min(body.top, bottom) : face.bottom,
    bottom,
  };
  const { top } = grownBody;
  const width = grownBody.right - grownBody.left;
  const height = grownBody.bottom - grownBody.top;
  const grownRooms = {
    left: stem.left - grownBody.left,
    right: grownBody.right - stem.right,
  };
  const grownFillets = {};
  const grownRadii = {};
  for (const [end, near, far] of [
    ["left", "tl", "bl"],
    ["right", "tr", "br"],
  ]) {
    const room = grownRooms[end];
    const share = fillets[end]
      ? fillets[end] / Math.min(rooms[end], fillets[end] + radii[near])
      : 0;
    const fillet = Math.min(fillets[end], top - face.bottom, room * share);
    // An arc narrower than the edge has no inside to stroke.
    grownFillets[end] = fillet > STEM_EDGE ? fillet : 0;
    const tip = (stem.right - stem.left) / 2;
    grownRadii[far] = Math.min(
      between(tip, radii[far], Math.min(1, spread * 3)),
      width / 2,
      height
    );
    grownRadii[near] = Math.max(
      0,
      Math.min(radii[near], room - grownFillets[end], height - grownRadii[far])
    );
  }
  return {
    layout: {
      ...layout,
      body: grownBody,
      rooms: grownRooms,
      fillets: grownFillets,
    },
    contentRadii: radiiFromShape(grownRadii, side),
  };
}

/**
 * @param {{tl: number, tr: number, br: number, bl: number}} r Corner radii.
 * @returns {string} The radii as a `border-radius` value.
 */
function cornersValue(r) {
  return [r.tl, r.tr, r.br, r.bl].map(v => `${v}px`).join(" ");
}

// ------------------------------------------------------------ popups

/**
 * The button a popup grows from, while it is a stem host.
 *
 * @param {Element} popup
 * @returns {Element|null}
 */
function buttonOf(popup) {
  const anchor = popup.anchorNode;
  if (
    !anchor ||
    !popup.hasAttribute("sval-stem-host") ||
    popup.hasAttribute("sval-stem-off")
  ) {
    return null;
  }
  return anchor.closest("toolbarbutton") ?? anchor;
}

/**
 * @param {Element} el
 * @returns {boolean} Whether `el` is drawn as a whole pill: every corner
 *   rounded to half its height or more, as each stylesheet draws a pill.
 */
function isPill(el) {
  const { height } = el.getBoundingClientRect();
  if (!height) {
    return false;
  }
  const style = el.documentGlobal.getComputedStyle(el);
  return [
    style.borderTopLeftRadius,
    style.borderTopRightRadius,
    style.borderBottomRightRadius,
    style.borderBottomLeftRadius,
  ].every(radius => parseFloat(radius) >= height / 2);
}

/**
 * @param {Element} el
 * @param {Element} button
 * @returns {boolean} Whether nothing shows in `el` beside `button`.
 */
function holdsOnly(el, button) {
  return [...el.children].every(
    child =>
      child.contains(button) ||
      !child.checkVisibility() ||
      !child.getBoundingClientRect().width
  );
}

/**
 * The part of `button` its popover's stem grows from, read from what is
 * drawn as the popover opens: the pill the button stands alone in, the
 * button's own or a box's around it; else
 * the button's circle, its child marked `sval-stem-face`, its icon or
 * badge stack, or the whole of any other button.
 *
 * @param {Element} button
 * @returns {Element}
 */
function faceOf(button) {
  for (let el = button; el; el = el.parentElement) {
    if (el !== button && !holdsOnly(el, button)) {
      break;
    }
    if (isPill(el)) {
      return el;
    }
  }
  return (
    button.querySelector(
      ":scope > :is([sval-stem-face], .toolbarbutton-icon, .toolbarbutton-badge-stack)"
    ) ?? button
  );
}

/**
 * The SVG in `popup`'s shadow tree that draws its joined shape, made the
 * first time it is asked for and kept, hidden while no stem is placed. Its
 * first path draws the fill, its second the edge.
 *
 * @param {Element} popup
 * @returns {SVGSVGElement|null} Null where the popup has no content part yet.
 */
function outlineOf(popup) {
  const shadow = popup.shadowRoot;
  if (!shadow?.querySelector('[part~="content"]')) {
    return null;
  }
  let svg = shadow.querySelector('[part~="sval-stem-outline"]');
  if (!svg) {
    const doc = popup.ownerDocument;
    svg = doc.createElementNS(SVG_NS, "svg");
    svg.setAttribute("part", "sval-stem-outline");
    svg.setAttribute("aria-hidden", "true");
    for (const part of ["sval-stem-fill", "sval-stem-edge"]) {
      const path = doc.createElementNS(SVG_NS, "path");
      path.setAttribute("part", part);
      svg.append(path);
    }
    shadow.append(svg);
  }
  return svg;
}

/**
 * Gives `popup`'s window its whole backdrop back.
 *
 * @param {Element} popup
 */
function clearShape(popup) {
  if (popup._svalStemShapeKey !== null) {
    popup._svalStemShapeKey = null;
    popup.setWindowShape();
  }
}

/**
 * Draws `popup` as itself while it keeps its button and the stem's room.
 *
 * @param {Element} popup
 */
function unplace(popup) {
  if (popup._svalStemClock) {
    stopGrowing(popup);
  }
  popup._svalStemDraw = null;
  for (const path of popup.shadowRoot?.querySelectorAll(
    '[part~="sval-stem-outline"] > path'
  ) ?? []) {
    path.removeAttribute("d");
  }
  popup._svalStemFace?.removeAttribute("sval-stem-anchor");
  popup._svalStemFace?.removeAttribute("sval-stem-content-corners");
  popup.setAttribute("sval-stem", "");
  popup.removeAttribute("sval-stem-pending");
  clearShape(popup);
  showFace(popup, null);
}

function detach(popup) {
  stopGrowing(popup);
  popup._svalStemDraw = null;
  popup._svalStemOffSide = 0;
  showFace(popup, null);
  const button = popup._svalStemButton;
  popup._svalStemButton = null;
  popup._svalStemFace?.removeAttribute("sval-stem-anchor");
  popup._svalStemFace?.removeAttribute("sval-stem-content-corners");
  popup._svalStemFace = null;
  popup._svalStemMargins = null;
  popup._svalStemTab = null;
  popup._svalStemObserver?.disconnect();
  popup._svalStemObserver = null;
  for (const side of ["left", "right", "top", "bottom"]) {
    popup.style.removeProperty(`margin-${side}`);
  }
  for (const path of popup.shadowRoot?.querySelectorAll(
    '[part~="sval-stem-outline"] > path'
  ) ?? []) {
    path.removeAttribute("d");
  }
  button?.removeAttribute("sval-stem");
  popup.removeAttribute("sval-stem");
  popup.removeAttribute("sval-stem-pending");
  clearShape(popup);
  popup._svalStemSettling = false;
  for (const name of STEM_PROPERTIES) {
    popup.style.removeProperty(name);
  }
}

/**
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 * @returns {number} How far the popover's shadow reaches past its content
 *   (`--sval-stem-shadow-reach`, `sval-stem.css`).
 */
function shadowReach(popup, win) {
  return (
    parseFloat(
      win.getComputedStyle(popup).getPropertyValue("--sval-stem-shadow-reach")
    ) || 0
  );
}

/**
 * @param {Window} win
 * @param {{above: number, below: number}} margin A popup's window past its
 *   content above and below it.
 * @returns {{top: number, bottom: number}} Where the popup's content may
 *   stand on the screen with its whole window on the screen's available
 *   height.
 */
function screenRoom(win, margin) {
  return {
    top: win.screen.availTop + margin.above,
    bottom: win.screen.availTop + win.screen.availHeight - margin.below,
  };
}

/**
 * @returns {number} The least room between a popup and its window's edge,
 *   which Gecko holds every popup to (`nsMenuPopupFrame::GetConstraintRect`).
 */
function windowInset() {
  return Services.prefs.getIntPref("ui.popup.window_inset", 0);
}

/**
 * @param {Element} popup
 * @param {Window} win
 * @returns {number} How far inside its window's edges `popup`'s content
 *   stands: past its shadow's reach, and never nearer than
 *   {@link windowInset}.
 */
function edgeInset(popup, win) {
  return Math.max(windowInset(), shadowReach(popup, win));
}

/**
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 * @returns {number} How much wider than its content box `popup`'s rows are,
 *   by what its scrollers hold past their width (`sval-stem.css`). Gecko
 *   narrows a popup that reaches past its window's edge
 *   (`nsMenuPopupFrame::GetConstraintRect`), keeping its start, so its
 *   content ends short of where its rows would take it.
 */
function cutAcross(popup, win) {
  let cut = 0;
  for (const child of popup.children) {
    const { overflowX } = win.getComputedStyle(child);
    if (overflowX === "auto" || overflowX === "scroll") {
      cut = Math.max(cut, child.scrollWidth - child.clientWidth);
    }
  }
  return cut;
}

/**
 * Moves `popup` along its button's edge until its content stands
 * {@link edgeInset} inside `win`'s sides, so its shadow fades out within the
 * window and does not end at its edge: across for a popover above or below
 * its button, up and down for one beside it. The content never stands
 * further in than its button's own side, which the stem joins: a button
 * nearer the edge than that takes the content's side in line with its own.
 * Gecko keeps a chrome popup on the screen alone
 * (`nsMenuPopupFrame::GetConstraintRect`), widened by its input region
 * margin, so a popover that reaches past its button runs off a window that
 * stops short of the screen's edge. Gecko adds a popup's left and top
 * margins to its place and takes its right and bottom margins away
 * whichever side it is aligned by
 * (`nsMenuPopupFrame::AdjustPositionForAnchorAlign`), so moving both of an
 * axis by one length moves the popup by that length. A popover longer than
 * the window keeps its start edge in. A popover Gecko narrowed at the
 * window's edge is moved in by what it lost ({@link cutAcross}), and Gecko
 * gives it its whole width where it then stands.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 * @param {{left: number, right: number, top: number, bottom: number}} content
 *   The popup's content on the screen.
 * @param {{left: number, right: number, top: number, bottom: number}} face
 *   The button on the screen.
 * @param {boolean} vertical Whether it moves up and down.
 * @param {{above: number, below: number}} around The popup's window past its
 *   content above and below it.
 * @returns {boolean} Whether the popup moved.
 */
function keepInWindow(popup, win, content, face, vertical, around) {
  const [start, end, margin, marginEnd] = vertical
    ? ["top", "bottom", "marginTop", "marginBottom"]
    : ["left", "right", "marginLeft", "marginRight"];
  const origin = vertical ? win.mozInnerScreenY : win.mozInnerScreenX;
  const size = vertical ? win.innerHeight : win.innerWidth;
  const reach = edgeInset(popup, win);
  let low = origin + reach;
  let high = origin + size - reach;
  if (vertical) {
    // macOS keeps a popup's window below the menu bar, at the screen's
    // available top, moving the window without its frame, which would
    // part the stem from its button: the whole window stands on the
    // screen's available height.
    const screen = screenRoom(win, around);
    low = Math.max(low, screen.top);
    high = Math.min(high, screen.bottom);
  }
  low = Math.min(low, face[start]);
  high = Math.max(high, face[end]);
  // A content side short of a fillet's room from its button's side
  // (`layOut`) would step out from the stem: it stands on the button's.
  if (face[start] - low < STEM_FILLET) {
    low = face[start];
  }
  if (high - face[end] < STEM_FILLET) {
    high = face[end];
  }
  const dpr = win.devicePixelRatio;
  // Gecko places a popup on whole device pixels (`nsMenuPopupFrame::GetRects`).
  const slack = 0.5 / dpr;
  // Gecko narrows only a popup that meets the window's edge; a scroller
  // elsewhere overflows for its own reasons.
  const reachEnd =
    content[end] +
    (!vertical && content[end] >= high - slack ? cutAcross(popup, win) : 0);
  let by = 0;
  if (reachEnd > high + slack) {
    by = -Math.ceil((reachEnd - high) * dpr) / dpr;
  }
  if (content[start] + by < low - slack) {
    by = Math.ceil((low - content[start]) * dpr) / dpr;
  }
  const margins = popup._svalStemMargins?.[margin];
  // A shift that moved the content the other way, as the » panel's does on
  // Linux, would only push it further on each pass and part it from its
  // button: the popover goes back to where Gecko put it and stays there.
  if (
    margins?.lastBy &&
    Math.sign(content[end] - margins.lastEnd) === -Math.sign(margins.lastBy)
  ) {
    margins.held = true;
    margins.lastBy = 0;
    if (margins.by) {
      margins.by = 0;
      popup.style[margin] = `${margins.start}px`;
      popup.style[marginEnd] = `${margins.end}px`;
      return true;
    }
    return false;
  }
  if (!by || margins?.held) {
    if (margins) {
      margins.lastBy = 0;
    }
    return false;
  }
  popup._svalStemMargins ??= {};
  if (!popup._svalStemMargins[margin]) {
    const style = win.getComputedStyle(popup);
    popup._svalStemMargins[margin] = {
      start: parseFloat(style[margin]),
      end: parseFloat(style[marginEnd]),
      by: 0,
    };
  }
  const shift = popup._svalStemMargins[margin];
  shift.by += by;
  shift.lastBy = by;
  shift.lastEnd = content[end];
  popup.style[margin] = `${shift.start + shift.by}px`;
  popup.style[marginEnd] = `${shift.end - shift.by}px`;
  return true;
}

/**
 * Bounds the height of `popup`'s content to the room between its edge on
 * the far side from its button and {@link edgeInset} inside `win`'s foot, or
 * top for a popover over its button, or to the window's height less that
 * inset at each end for one beside its button, and its content scrolls
 * within that (`sval-stem.css`). Gecko keeps a chrome popup on the screen
 * alone (`nsMenuPopupFrame::GetConstraintRect`), so a popover runs past a
 * window that stops short of the screen's edge. The bound is set at
 * `popupshowing` from where the content starts at the nearest, a fillet
 * past the pill, so the content is bounded in its first layout; placing
 * the stem sets it again from where the content stands.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 * @param {{top: number, bottom: number}} content The popup's content on the
 *   screen: its top under its button, its bottom over it.
 * @param {{above: number, below: number}} [margin] The popup's window past
 *   its content above and below it, where it is known.
 */
function keepInRoom(popup, win, content, margin = { above: 0, below: 0 }) {
  const side = sideOf(popup);
  // The bound replaces `popup.css`'s, which keeps the content within a
  // popup Gecko has shrunk to the screen, so the screen's edge bounds it too.
  const reach = edgeInset(popup, win);
  let top = Math.max(win.mozInnerScreenY, win.screen.availTop) + reach;
  let bottom =
    Math.min(
      win.mozInnerScreenY + win.innerHeight,
      win.screen.availTop + win.screen.availHeight
    ) - reach;
  if (side === "left" || side === "right") {
    // Its whole window on the screen ({@link keepInWindow}).
    const screen = screenRoom(win, margin);
    top = Math.max(top, screen.top);
    bottom = Math.min(bottom, screen.bottom);
  }
  const room = {
    bottom: bottom - content.top,
    top: content.bottom - top,
    // Beside its button, it moves along the button's edge to stand in the
    // window ({@link keepInWindow}): the window's whole height is its room.
    left: bottom - top,
    right: bottom - top,
  }[side];
  const value = `${Math.max(0, Math.floor(room))}px`;
  if (popup.style.getPropertyValue("--sval-stem-room") !== value) {
    popup.style.setProperty("--sval-stem-room", value);
  }
}

/** How far apart, in CSS pixels, a window shape's ring samples its outline. */
const SHAPE_STEP = 2;

/**
 * Samples a closed path that {@link stemPath} traced, of straight lines and
 * circular arcs alone, by its own geometry: each line by its ends, each arc
 * every {@link SHAPE_STEP} along it. Arc endpoints follow the SVG
 * implementation notes (SVG 1.1 §F.6.5), a radius too short for its chord
 * grown to fit it as SVG grows it.
 *
 * @param {string} d
 * @returns {number[]} Points along it, [x0, y0, x1, y1, ...].
 */
function ringOf(d) {
  const ring = [];
  let x = 0;
  let y = 0;
  for (const [, command, args] of d.matchAll(/([MLAZ])([^MLAZ]*)/g)) {
    const n = args.trim()
      ? args
          .trim()
          .split(/[\s,]+/)
          .map(Number)
      : [];
    if (command === "M" || command === "L") {
      [x, y] = n;
      ring.push(x, y);
      continue;
    }
    if (command !== "A") {
      continue;
    }
    const [radius, , , large, sweep, x2, y2] = n;
    const hx = (x - x2) / 2;
    const hy = (y - y2) / 2;
    const half = hx * hx + hy * hy;
    if (!half) {
      continue;
    }
    const r = Math.max(radius, Math.sqrt(half));
    const reach =
      (large === sweep ? -1 : 1) *
      Math.sqrt(Math.max(0, (r * r - half) / half));
    const cx = reach * hy + (x + x2) / 2;
    const cy = -reach * hx + (y + y2) / 2;
    const from = Math.atan2(y - cy, x - cx);
    let turn = Math.atan2(y2 - cy, x2 - cx) - from;
    if (sweep && turn < 0) {
      turn += 2 * Math.PI;
    } else if (!sweep && turn > 0) {
      turn -= 2 * Math.PI;
    }
    const steps = Math.max(1, Math.ceil((Math.abs(turn) * r) / SHAPE_STEP));
    for (let i = 1; i <= steps; i++) {
      const angle = from + (turn * i) / steps;
      ring.push(cx + r * Math.cos(angle), cy + r * Math.sin(angle));
    }
    [x, y] = [x2, y2];
  }
  return ring;
}

/**
 * Gives a popover whose window shows the system's backdrop
 * (`sval-popover.css`, `sval-menu.css`) a backdrop in the stem's shape, so
 * the backdrop fills the face and the stem as it fills the body
 * (`XULPopupElement.setWindowShape`): the outline as a ring, and the face,
 * the neck from the face to the body and the body as the parts a backdrop
 * of rounded boxes joins. The face is in the shape because the backdrop
 * draws its rim along every free edge of its parts, and the main window
 * draws the face in a material of its own; with the face in, face, neck
 * and body are one surface. A part has one radius for its four corners, so
 * the face is two parts: the face at its far corners' radius, and its half
 * on the stem's side square. The backdrop is clipped to the ring, so the
 * parts may reach past it. A popover drawn solid has no shape.
 *
 * @param {Element} popup
 * @param {boolean} glass Whether its window shows the system's backdrop.
 * @param {object} traced From {@link trace}.
 * @param {object} layout From {@link layOut}.
 * @param {object} side One of {@link SIDES}.
 * @param {{tl: number, tr: number, br: number, bl: number}} faceRadii
 * @param {{tl: number, tr: number, br: number, bl: number}} contentRadii
 */
function shapeWindow(
  popup,
  glass,
  traced,
  layout,
  side,
  faceRadii,
  contentRadii
) {
  if (!glass) {
    clearShape(popup);
    return;
  }
  const box = rect => ({
    x: rect.left,
    y: rect.top,
    width: rect.right - rect.left,
    height: rect.bottom - rect.top,
  });
  const { face } = layout;
  const far = radiiToShape(faceRadii, side);
  const radius = Math.min(
    Math.max(far.tl, far.tr),
    (face.right - face.left) / 2,
    (face.bottom - face.top) / 2
  );
  const neck = turnRect(
    {
      left: layout.stem.left,
      right: layout.stem.right,
      top: face.bottom,
      bottom: layout.body.top + STEM_FILLET,
    },
    side.map
  );
  const parts = [
    { ...box(traced.body), radius: Math.max(...Object.values(contentRadii)) },
    { ...box(neck), radius: 0 },
    { ...box(turnRect(face, side.map)), radius },
  ];
  if (radius > 0) {
    parts.push({
      ...box(turnRect({ ...face, top: face.top + radius }, side.map)),
      radius: 0,
    });
  }
  // The backdrop joins its parts in a curve of its own, which falls short
  // of the outline's fillets, and is clipped to the outline. A band across
  // the joint, as wide as the fillets reach, leaves the clip something to
  // cut the fillets from.
  const { fillets } = layout;
  if (fillets.left || fillets.right) {
    parts.push({
      ...box(
        turnRect(
          {
            left: layout.stem.left - fillets.left,
            right: layout.stem.right + fillets.right,
            top: layout.body.top - STEM_FILLET,
            bottom: layout.body.top + STEM_FILLET,
          },
          side.map
        )
      ),
      radius: 0,
    });
  }
  // Where the stem has too little room for a fillet beside it, or its
  // fillet reaches into the body's rounded corner, the outline takes that
  // corner square, cut short or joined to the fillet, and the body's part,
  // rounded, falls short of it. A square over that corner leaves the clip
  // the corner to cut.
  const { body, rooms } = layout;
  const round = parts[0].radius;
  for (const [end, from] of [
    ["left", body.left],
    ["right", body.right - round],
  ]) {
    if (round > 0 && (!fillets[end] || rooms[end] - fillets[end] < round)) {
      parts.push({
        ...box(
          turnRect(
            {
              left: from,
              right: from + round,
              top: body.top,
              bottom: body.top + round,
            },
            side.map
          )
        ),
        radius: 0,
      });
    }
  }
  // macOS lays the backdrop's views out once, for the window's size as the
  // shape arrives (`SvalShapedBackdropView`), and a popup's window takes
  // its frame's size only at a later paint
  // (`nsMenuPopupFrame::SchedulePendingWidgetMoveResize`): until the two
  // agree, the shape is given again on the next frame. The popover is placed
  // again on every frame while it settles and on every resize, and each
  // shape given rebuilds those views, so a shape is given once for each
  // size of the window.
  const windowRect = popup.getOuterScreenRect();
  const frame = popup.getBoundingClientRect();
  const key = `${windowRect.width}x${windowRect.height} ${traced.edge} ${JSON.stringify(parts)}`;
  if (popup._svalStemShapeKey !== key) {
    popup._svalStemShapeKey = key;
    popup._svalStemShapeFrames = 0;
    popup.setWindowShape({ rings: [ringOf(traced.edge)], parts });
  }
  const sized =
    Math.abs(windowRect.width - frame.width) <= 1 &&
    Math.abs(windowRect.height - frame.height) <= 1;
  // A window that never took its frame's size would hold the wait open
  // while the popover shows: it ends with the popover's own settling
  // ({@link SETTLE_FRAMES}).
  if (
    !sized &&
    !popup._svalStemShapeAgain &&
    popup._svalStemShapeFrames++ < SETTLE_FRAMES
  ) {
    popup._svalStemShapeAgain = true;
    popup.documentGlobal.requestAnimationFrame(() => {
      popup._svalStemShapeAgain = false;
      if (popup._svalStemButton) {
        place(popup, true);
      }
    });
  }
}

/**
 * @param {object} traced From {@link trace}.
 * @param {{left: number, top: number, right: number, bottom: number}} box
 *   One of the two boxes that cast the shape's shadow.
 * @returns {string} The clip that leaves of `box`'s shadow what falls outside
 *   the shape, as a see-through fill would show the rest.
 */
function shadowCut(traced, box) {
  const right = box.right - box.left + SHADOW_ROOM;
  const bottom = box.bottom - box.top + SHADOW_ROOM;
  return `path(evenodd, "M${-SHADOW_ROOM} ${-SHADOW_ROOM}H${right}V${bottom}H${-SHADOW_ROOM}Z${traced.edgeFrom(box)}")`;
}

/**
 * Draws a placed stem, as far grown as its popover is.
 *
 * @param {Element} popup
 * @param {object} placed
 * @param {SVGSVGElement} placed.outline
 * @param {object} placed.layout From {@link layOut}.
 * @param {object} placed.side One of {@link SIDES}.
 * @param {object} placed.faceRadii
 * @param {object} placed.contentRadii
 * @param {boolean} placed.glass
 * @param {object} placed.content The content's rect in the popup's window.
 */
function draw(popup, placed) {
  const { outline, side, faceRadii, glass, content } = placed;
  const grown = popup._svalStemGrown ?? 1;
  const { layout, contentRadii } = growLayout(
    placed.layout,
    side,
    placed.contentRadii,
    grown
  );
  const traced = trace(layout, side, faceRadii, contentRadii);
  for (const path of outline.children) {
    path.setAttribute("d", traced.edge);
  }
  const { body, tab } = traced;
  const px = value => `${value}px`;
  const set = (name, value) => popup.style.setProperty(name, value);
  set("--sval-stem-body-left", px(body.left));
  set("--sval-stem-body-top", px(body.top));
  set("--sval-stem-body-width", px(body.right - body.left));
  set("--sval-stem-body-height", px(body.bottom - body.top));
  set("--sval-stem-body-radius", cornersValue(contentRadii));
  set("--sval-stem-tab-left", px(tab.left));
  set("--sval-stem-tab-top", px(tab.top));
  set("--sval-stem-tab-width", px(tab.right - tab.left));
  set("--sval-stem-tab-height", px(tab.bottom - tab.top));
  set("--sval-stem-tab-radius", cornersValue(traced.tabRadii));
  if (glass) {
    set("--sval-stem-body-cut", shadowCut(traced, body));
    set("--sval-stem-tab-cut", shadowCut(traced, tab));
  }
  popup._svalStemTab = tab;
  if (grown < 1) {
    const insets = [
      body.top - content.top,
      content.right - body.right,
      content.bottom - body.bottom,
      body.left - content.left,
    ];
    set(
      "--sval-stem-grow-clip",
      `inset(${insets.map(px).join(" ")} round ${cornersValue(contentRadii)})`
    );
    const fade = popup._svalStemShrinking ? grown * 2 - 1 : grown * 1.6 - 0.2;
    set("--sval-stem-grow-fade", Math.min(1, Math.max(0, fade)));
  }
  popup.toggleAttribute("sval-stem-growing", grown < 1);
  // The backdrop's parts stay whole and only its outline grows, which the
  // window takes without laying its backdrop out again
  // (`nsCocoaWindow::SetWindowShape`).
  shapeWindow(
    popup,
    glass,
    {
      edge: traced.edge,
      body: turnRect(placed.layout.body, side.map),
    },
    placed.layout,
    side,
    faceRadii,
    placed.contentRadii
  );
}

/**
 * Grows `popup` out of its button, from the frame it first shows on. The
 * window has its full size throughout and only what it draws grows, so
 * nothing is laid out again on the way. A popover placed again meanwhile
 * goes on from where it is, to its new place.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 */
function growOut(popup, win) {
  if (typeof popup._svalStemGrown !== "number" || popup._svalStemClock) {
    return;
  }
  // No keyframes: the animation is the easing. It is stepped by hand, so a
  // long frame, as a popover's first opening has while it is built, holds
  // the growth back where a clock of its own would run on past it.
  const clock = popup.animate(null, {
    duration: GROW_MS,
    easing: GROW_EASING,
    fill: "both",
  });
  clock.pause();
  popup._svalStemClock = clock;
  let elapsed = 0;
  let last = null;
  const step = now => {
    if (popup._svalStemClock !== clock) {
      return;
    }
    elapsed += last === null ? 0 : Math.min(now - last, GROW_STEP_MS);
    last = now;
    if (elapsed >= GROW_MS) {
      stopGrowing(popup);
    } else {
      clock.currentTime = elapsed;
      popup._svalStemGrown = clock.effect.getComputedTiming().progress ?? 0;
      win.requestAnimationFrame(step);
    }
    popup._svalStemDraw?.();
  };
  win.requestAnimationFrame(step);
}

/**
 * Has `popup` drawn whole from here on.
 *
 * @param {Element} popup
 */
function stopGrowing(popup) {
  popup._svalStemClock?.cancel();
  popup._svalStemClock = null;
  popup._svalStemGrown = null;
  popup.removeAttribute("sval-stem-growing");
}

/**
 * `popuphiding`: draws `popup` back into its button, from however far it has
 * grown. Gecko keeps a popup that is dismissed on screen while a CSS
 * transition runs on it and its `animate` is "cancel"
 * (`nsXULPopupManager::FirePopupHidingEvent`), and the transition
 * `sval-stem.css` gives it is the clock here. One closed any other way, by a
 * choice made in it or by code, is hidden as this event returns.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 */
function shrink(popup, win) {
  if (
    popup.getAttribute("sval-stem") !== "placed" ||
    popup.hasAttribute("sval-stem-pending") ||
    !moves(popup, win)
  ) {
    return;
  }
  const from = popup._svalStemGrown ?? 1;
  popup._svalStemClock?.cancel();
  popup._svalStemClock = null;
  popup._svalStemObserver?.disconnect();
  popup._svalStemShrinking = { animate: popup.getAttribute("animate") };
  popup._svalStemGrown = from;
  popup.setAttribute("animate", "cancel");
  popup.setAttribute("sval-stem-shrinking", "");
  const step = () => {
    if (!popup._svalStemShrinking) {
      return;
    }
    // A listener after this one kept it open.
    if (popup.state === "open") {
      stopShrinking(popup);
      popup._svalStemGrown = null;
      place(popup);
      return;
    }
    const clock = popup
      .getAnimations()
      .find(animation => animation.transitionProperty === "opacity");
    const progress = clock?.effect.getComputedTiming().progress;
    if (typeof progress === "number") {
      popup._svalStemGrown = from * (1 - progress);
      popup._svalStemDraw?.();
    }
    win.requestAnimationFrame(step);
  };
  win.requestAnimationFrame(step);
}

/**
 * Ends what {@link shrink} began, once the popup is hidden.
 *
 * @param {Element} popup
 */
function stopShrinking(popup) {
  const was = popup._svalStemShrinking;
  if (!was) {
    return;
  }
  popup._svalStemShrinking = null;
  popup.removeAttribute("sval-stem-shrinking");
  if (was.animate === null) {
    popup.removeAttribute("animate");
  } else {
    popup.setAttribute("animate", was.animate);
  }
}

/** Ids `document.mozSetImageElement` names each popover's face by. */
let faceKeys = 0;

/**
 * Draws the button's face again in `popup`'s window, at `rect`, over the
 * fill that covers it, so the button looks as it does while its popover is
 * open. The button's own box can't show through a gap in the fill instead:
 * a box around it may clip it to a shape of its own, which leaves the corner
 * the stem squares empty. `-moz-element` paints the face
 * element's own rendering, whatever draws its icon, badge or count, and
 * repaints as it changes (`SVGObserverUtils::GetAndObserveBackgroundImage`).
 * The face gives up its fill and edge meanwhile (`sval-stem.css`), so the
 * copy carries the icon alone over the popover's fill.
 *
 * @param {Element} popup
 * @param {?{face: Element, rect: object}} shown The face element, and its
 *   rect in the popup's window; null takes the copy away.
 */
function showFace(popup, shown) {
  const doc = popup.ownerDocument;
  const key = popup._svalStemFaceKey;
  const was = popup._svalStemFaceShown;
  if (was && was !== shown?.face) {
    was.removeAttribute("sval-stem-copied");
    popup._svalStemFaceShown = null;
  }
  if (!shown) {
    if (was) {
      doc.mozSetImageElement(key, null);
    }
    popup.removeAttribute("sval-stem-copied");
    return;
  }
  const shadow = popup.shadowRoot;
  if (!shadow.querySelector('[part~="sval-stem-face"]')) {
    const copy = doc.createElementNS("http://www.w3.org/1999/xhtml", "div");
    copy.setAttribute("part", "sval-stem-face");
    copy.setAttribute("aria-hidden", "true");
    shadow.append(copy);
  }
  if (!key) {
    popup._svalStemFaceKey = `sval-stem-face-${++faceKeys}`;
  }
  if (popup._svalStemFaceShown !== shown.face) {
    doc.mozSetImageElement(popup._svalStemFaceKey, shown.face);
    popup._svalStemFaceShown = shown.face;
    shown.face.setAttribute("sval-stem-copied", "");
  }
  const { rect } = shown;
  const set = (name, value) => popup.style.setProperty(name, value);
  set("--sval-stem-face-left", `${rect.left}px`);
  set("--sval-stem-face-top", `${rect.top}px`);
  set("--sval-stem-face-width", `${rect.right - rect.left}px`);
  set("--sval-stem-face-height", `${rect.bottom - rect.top}px`);
  set("--sval-stem-face-image", `-moz-element(#${popup._svalStemFaceKey})`);
  popup.setAttribute("sval-stem-copied", "");
}

/**
 * Places the stem once the popup has its place. Each XUL popup is a native
 * window of its own (`nsMenuPopupFrame::CreateWidget`), and the popover's
 * window reaches over its button (`sval-stem.css`), so the popover draws the
 * whole shape: its path is traced from the button's face, measured on the
 * screen, and from the content, measured in the popup. A popup Gecko opens
 * on the other side of its button, where it had no room on its own side,
 * has nothing to grow from, and lets go of it while it stays open: letting
 * go gives it back its own margins, which move it.
 *
 * @param {Element} popup
 * @param {boolean} [traceOnly] Whether only to trace the path again where
 *   the popup stands, without moving it or bounding its content, whose size
 *   would change again within the resize observer's own callback.
 * @returns {boolean} Whether it is open and stands where it is drawn, at
 *   the size it is drawn for, with nothing left to move.
 */
function place(popup, traceOnly = false) {
  const button = popup._svalStemButton;
  if (!button || popup._svalStemShrinking) {
    return false;
  }
  const win = button.documentGlobal;
  const faceEl = popup._svalStemFace;
  const pill = faceEl.getBoundingClientRect();
  const face = {
    left: win.mozInnerScreenX + pill.left,
    right: win.mozInnerScreenX + pill.right,
    top: win.mozInnerScreenY + pill.top,
    bottom: win.mozInnerScreenY + pill.bottom,
  };
  let frame = popup.getBoundingClientRect();
  const atFrame = () => ({
    left: win.mozInnerScreenX + frame.left,
    top: win.mozInnerScreenY + frame.top,
    width: frame.width,
  });
  // A stem host's first `popuppositioned` comes before its window is
  // shown (`nsXULPopupPositionedEvent::Run`), so the stem placed there is in
  // the window's first paint; `popupshown` comes after that paint, and after
  // any opening transition. The frame stands at the place `GetRects` chose,
  // against the main window's root (`nsMenuPopupFrame::PerformMove`), and
  // the window follows it at the next paint
  // (`nsMenuPopupFrame::SchedulePendingWidgetMoveResize`). So the window's
  // rect is empty until the popup is open, and an open popup that moves can
  // fire `popuppositioned` before its window has followed
  // (`XULPopupElement::GetOuterScreenRect` reads the window). Where the two
  // differ by more than a pixel the stem is placed by the frame. macOS can
  // put the window half a point from the frame, and there the stem is
  // placed by the window.
  let box = popup.getOuterScreenRect();
  const framed = atFrame();
  // Whether the popup's window stands where its frame does, at its frame's
  // size: until it does, what shows on the screen is where it stood before,
  // and a window still at an earlier size shows the backdrop shaped for that
  // size ({@link shapeWindow}).
  let settled =
    Math.abs(box.width - frame.width) <= 1 &&
    Math.abs(box.height - frame.height) <= 1;
  if (
    !box.width ||
    Math.abs(box.left - framed.left) > 1 ||
    Math.abs(box.top - framed.top) > 1
  ) {
    box = framed;
    settled = false;
  }
  const part = popup.shadowRoot?.querySelector('[part~="content"]');
  const outline = outlineOf(popup);
  if (!box.width || !part || !outline) {
    return false;
  }
  const contentOf = () => {
    const r = part.getBoundingClientRect();
    return {
      left: box.left + r.left - frame.left,
      right: box.left + r.right - frame.left,
      top: box.top + r.top - frame.top,
      bottom: box.top + r.bottom - frame.top,
      width: r.width,
      height: r.height,
    };
  };
  const sideName = sideOf(popup);
  const side = SIDES[sideName];
  const along = sideName === "top" || sideName === "bottom";
  let content = contentOf();
  const margin = () => ({
    above: content.top - box.top,
    below: box.top + frame.height - content.bottom,
  });
  if (!traceOnly && keepInWindow(popup, win, content, face, !along, margin())) {
    // Reading the frame's rect reflows the popup, which moves its frame
    // (`nsMenuPopupFrame::PerformMove`); its window follows at the next
    // paint, so the stem is placed by the frame.
    settled = false;
    frame = popup.getBoundingClientRect();
    box = atFrame();
    content = contentOf();
  }
  if (!traceOnly) {
    keepInRoom(popup, win, content, margin());
  }
  // In the popup's window, whose top left is the box's. Gecko places the
  // window on whole device pixels (`nsMenuPopupFrame::GetRects`) and the
  // button stands where the layout puts it, so a content side meant to meet
  // the button's flush lands up to a device pixel off it, and the shape
  // puts it on the button's. The content has no fill or edge of its own
  // while the stem is placed (`sval-stem.css`). Gecko also slides a popover
  // that would leave the screen back along its edge
  // (`nsMenuPopupFrame::SlideOrResize`), which can bring a corner under the
  // stem, and the corner rounds no further than the room left.
  const inWindow = rect => ({
    left: rect.left - box.left,
    right: rect.right - box.left,
    top: rect.top - box.top,
    bottom: rect.bottom - box.top,
  });
  const rects = { face: inWindow(face), content: inWindow(content) };
  // Opened on another side, it has nothing to grow from and lets go. A
  // measure taken while the window or the popup still moves can put the
  // content on the wrong side for a frame, so the popover measures again on
  // the next frame, unseen while it opens and as itself once shown, and
  // lets go only once it has stood off its side for as long as a popover
  // settles ({@link SETTLE_FRAMES}).
  if (!onSide(rects, side)) {
    popup._svalStemOffSide = (popup._svalStemOffSide ?? 0) + 1;
    if (popup._svalStemOffSide <= SETTLE_FRAMES) {
      if (!popup.hasAttribute("sval-stem-pending")) {
        unplace(popup);
      }
      if (!popup._svalStemOffSideAgain && !popup._svalStemSettling) {
        popup._svalStemOffSideAgain = true;
        win.requestAnimationFrame(() => {
          popup._svalStemOffSideAgain = false;
          place(popup);
        });
      }
      return false;
    }
    detach(popup);
    return false;
  }
  popup._svalStemOffSide = 0;
  const layout = layOut(rects, side, 1 / win.devicePixelRatio);
  // Not across from its button, which moved: it shows as itself until
  // Gecko moves it after the button (`popuppositioned`) and the stem
  // reaches again.
  if (!layout) {
    unplace(popup);
    return false;
  }
  const px = value => `${value}px`;
  for (const end of ["left", "right"]) {
    popup.style.setProperty(`--sval-fillet-${end}`, px(layout.fillets[end]));
    popup.style.setProperty(
      `--sval-corner-${end}`,
      px(Math.max(0, layout.rooms[end] - layout.fillets[end]))
    );
  }
  // The content's near corners follow the corners just set.
  const contentRadii = cornerRadii(part, content);
  // A face's near corners are square while it is open, which leaves a
  // pill's far corners free to round across its whole height. A face wider
  // than it is tall, such as a pill with words, and a face that spans the
  // content, with no fillet's room past it on either side, round their far
  // corners as the content's head does. A circle keeps its own.
  const { face: faceShape } = layout;
  const roundsAsContent =
    (!layout.fillets.left && !layout.fillets.right) ||
    faceShape.right - faceShape.left > faceShape.bottom - faceShape.top + 1;
  faceEl.toggleAttribute("sval-stem-content-corners", roundsAsContent);
  if (roundsAsContent) {
    // The shape stands the face at its top, so the content's head is its
    // foot in the shape.
    const head = radiiToShape(contentRadii, side);
    faceEl.style.setProperty(
      "--sval-stem-content-radius",
      px(Math.max(head.bl, head.br))
    );
  }
  const faceRadii = cornerRadii(faceEl, pill);
  const glass = win.getComputedStyle(popup).appearance === "auto";
  popup._svalStemDraw = () =>
    draw(popup, {
      outline,
      layout,
      side,
      faceRadii,
      contentRadii,
      glass,
      content: rects.content,
    });
  popup._svalStemDraw();
  showFace(popup, { face: faceEl, rect: rects.face });
  button.setAttribute("sval-stem", sideName);
  faceEl.setAttribute("sval-stem-anchor", sideName);
  popup.setAttribute("sval-stem", "placed");
  if (popup.hasAttribute("sval-stem-pending")) {
    revealOnceSettled(popup, win);
  } else if (popup.state === "open") {
    growOut(popup, win);
  }
  return settled && popup.state === "open";
}

/**
 * The longest a popover stays unseen for its place to settle, in frames: a
 * window follows its frame at the next paint, a popover moved into the
 * window moves once more, and one that fills its rows as it opens is placed
 * again for its new size.
 */
const SETTLE_FRAMES = 12;

/** How many frames running a popover stands still before it shows. */
const STILL_FRAMES = 2;

/**
 * Places `popup` again each frame until it is open, its window stands where
 * its frame does at its frame's size, and nothing has moved or resized it
 * for {@link STILL_FRAMES} frames running, then shows it; past
 * {@link SETTLE_FRAMES} it shows wherever it stands.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 */
function revealOnceSettled(popup, win) {
  if (popup._svalStemSettling) {
    return;
  }
  popup._svalStemSettling = true;
  let frames = 0;
  let still = 0;
  const reveal = () => {
    popup._svalStemSettling = false;
    popup.removeAttribute("sval-stem-pending");
    growOut(popup, win);
  };
  const check = () => {
    if (!popup.hasAttribute("sval-stem-pending")) {
      popup._svalStemSettling = false;
      return;
    }
    still = place(popup) ? still + 1 : 0;
    if (still >= STILL_FRAMES || ++frames > SETTLE_FRAMES) {
      reveal();
    } else {
      win.requestAnimationFrame(check);
    }
  };
  win.requestAnimationFrame(check);
}

/** The segments each rounded corner of a backdrop's outline is cut into. */
const CORNER_STEPS = 6;

/**
 * Gives a see-through menu's or popover's window on Linux its content's
 * rounded outline as the shape its backdrop takes
 * (`nsIWidget::SetWindowShape`). KDE and GNOME blur the region a popup's
 * window asks for, a rectangle until it is given a shape; Hyprland blurs
 * where the popup paints. A popup with a stem takes the stem's shape
 * instead ({@link place}).
 *
 * @param {Element} popup
 */
function roundBackdrop(popup) {
  if (
    AppConstants.platform !== "linux" ||
    popup.getAttribute("sval-stem") === "placed" ||
    !popup.ownerDocument.documentElement.hasAttribute(
      "data-sval-translucent"
    ) ||
    !(popup.localName === "menupopup"
      ? !popup.hasAttribute("customoptionstyling")
      : popup.hasAttribute("sval-popover"))
  ) {
    return;
  }
  const content =
    popup.openOrClosedShadowRoot?.querySelector('[part~="content"]');
  if (!content) {
    return;
  }
  const frame = popup.getBoundingClientRect();
  const box = content.getBoundingClientRect();
  const left = box.left - frame.left;
  const top = box.top - frame.top;
  const right = left + box.width;
  const bottom = top + box.height;
  const r = Math.min(
    parseFloat(
      popup.documentGlobal.getComputedStyle(content).borderTopLeftRadius
    ) || 0,
    box.width / 2,
    box.height / 2
  );
  const ring = [];
  for (const [x, y, from] of [
    [right - r, top + r, -90],
    [right - r, bottom - r, 0],
    [left + r, bottom - r, 90],
    [left + r, top + r, 180],
  ]) {
    for (let i = 0; i <= CORNER_STEPS; i++) {
      const angle = ((from + (90 * i) / CORNER_STEPS) * Math.PI) / 180;
      ring.push(x + r * Math.cos(angle), y + r * Math.sin(angle));
    }
  }
  const key = `round ${frame.width}x${frame.height} ${ring.join(",")}`;
  if (popup._svalStemShapeKey !== key) {
    popup._svalStemShapeKey = key;
    popup.setWindowShape({ rings: [ring], parts: [] });
  }
}

/** @param {Event} event `popupshown` or `popuppositioned`. */
function onPlaced(event) {
  const popup = event.target;
  place(popup);
  roundBackdrop(popup);
  // Shown and still unplaced: a popover that draws no stem draws as itself.
  if (
    event.type === "popupshown" &&
    popup.getAttribute("sval-stem") !== "placed"
  ) {
    popup.removeAttribute("sval-stem-pending");
  }
}

/**
 * Turns a popover to open beside its button, inside an ancestor no wider
 * than the width its `sval-stem-beside` names, whatever side the popover
 * names, as from a column of buttons a popover above or below one would
 * cover the next. The width is read as the popover opens, so it is the
 * ancestor's width at that moment. It opens
 * toward the window's middle, wherever the column stands and whatever the
 * text's direction. Gecko takes a new anchoring while the popup is still
 * showing (`nsMenuPopupFrame::MoveToAnchor`).
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 */
function turnBeside(popup, win) {
  const column = popup.anchorNode.closest("[sval-stem-beside]");
  if (
    !column ||
    column.getBoundingClientRect().width >
      parseFloat(column.getAttribute("sval-stem-beside"))
  ) {
    return;
  }
  const { left, right } = popup.anchorNode.getBoundingClientRect();
  const beside = left + right < win.innerWidth ? "right" : "left";
  const named = popup.getAttribute("sval-stem-side");
  if (named === beside) {
    return;
  }
  popup.setAttribute("sval-stem-side", beside);
  popup._svalStemTurned = true;
  popup._svalStemNamed = named;
  // Gecko's `start` and `end` follow the anchor's direction.
  const rtl = win.getComputedStyle(popup.anchorNode).direction === "rtl";
  popup.moveToAnchor(
    popup.anchorNode,
    (beside === "right") !== rtl ? "end_before" : "start_before"
  );
}

/**
 * Turns a popover that would open below its button to open above it, where
 * the window has more room above the button than below, as Gecko flips a
 * popup only against the screen's edge (`nsMenuPopupFrame::SetPopupPosition`)
 * and a button near the window's foot would get a popover squeezed into
 * what is left of the window. Gecko takes a new anchoring while the popup is
 * still showing (`nsMenuPopupFrame::MoveToAnchor`) and keeps it as it opens.
 * The popover keeps the end of its button it lines up with; it is kept in
 * the window afterwards ({@link keepInWindow}). A popover that names its
 * side keeps it.
 *
 * @param {Element} popup
 * @param {Window} win The popup's browser window.
 * @param {DOMRect} face The button's face in the window.
 */
function turnToRoom(popup, win, face) {
  if (
    popup.hasAttribute("sval-stem-side") ||
    !popup.hasAttribute("sval-stem-hang")
  ) {
    return;
  }
  const below = win.innerHeight - face.bottom;
  const above = face.top;
  if (above <= below) {
    return;
  }
  popup.setAttribute("sval-stem-side", "top");
  popup._svalStemTurned = true;
  const end = face.left + face.width / 2 > win.innerWidth / 2;
  popup.moveToAnchor(popup.anchorNode, end ? "before_end" : "before_start");
}

/**
 * `popupshowing`: marks the popover and its button before Gecko positions
 * the popover, so `sval-stem.css` has already made room for the stem. The
 * popover's content is watched for a change of size, which moves its edge:
 * `popuppositioned` comes in a task of its own
 * (`nsXULPopupPositionedEvent::DispatchIfNeeded`), and a resize observer is
 * heard after layout and before the paint, so the path is traced again in
 * the same frame.
 *
 * @param {Event} event
 */
function onShowing(event) {
  const popup = event.target;
  if (event.defaultPrevented) {
    return;
  }
  const button = buttonOf(popup);
  if (button) {
    attach(popup, button);
  }
}

/**
 * Joins `popup` to `button`: picks the face, makes room for the stem and
 * marks both, as the popover opens or when what is drawn around an open
 * one's button changes ({@link SvalStem.refit}).
 *
 * @param {Element} popup
 * @param {Element} button
 */
function attach(popup, button) {
  detach(popup);
  const win = popup.documentGlobal;
  const faceEl = faceOf(button);
  const face = faceEl.getBoundingClientRect();
  // Gecko places the popup beside its anchor, which can sit inside the
  // pill (the downloads button's indicator, or the first child Gecko anchors
  // to for a button marked `delegatesanchor`, `MaybeDelegatedAnchorFrame`),
  // and the stem then starts further out.
  const anchorEl = popup.anchorNode.hasAttribute("delegatesanchor")
    ? (popup.anchorNode.firstElementChild ?? popup.anchorNode)
    : popup.anchorNode;
  const anchor = anchorEl.getBoundingClientRect();
  turnBeside(popup, win);
  turnToRoom(popup, win, face);
  const side = sideOf(popup);
  const across = side === "top" || side === "bottom";
  popup._svalStemButton = button;
  popup._svalStemFace = faceEl;
  const drop = {
    bottom: face.bottom - anchor.bottom,
    top: anchor.top - face.top,
    right: face.right - anchor.right,
    left: anchor.left - face.left,
  }[side];
  popup.style.setProperty("--sval-stem-drop", `${Math.max(0, drop)}px`);
  // Gecko lines the popover up with its anchor, which can be the circle
  // inside the face, so it reaches past the anchor at each end by as much as
  // the face does, and the face's edges and the content's meet as they do
  // for a face that is its own anchor.
  const [start, end] = across
    ? [anchor.left - face.left, face.right - anchor.right]
    : [anchor.top - face.top, face.bottom - anchor.bottom];
  popup.style.setProperty("--sval-stem-wide-start", `${Math.max(0, start)}px`);
  popup.style.setProperty("--sval-stem-wide-end", `${Math.max(0, end)}px`);
  popup.style.setProperty(
    "--sval-stem-face-h",
    `${across ? face.height : face.width}px`
  );
  popup.style.setProperty(
    "--sval-stem-w",
    `${across ? face.width : face.height}px`
  );
  keepInRoom(popup, win, {
    top: win.mozInnerScreenY + face.bottom + STEM_FILLET,
    bottom: win.mozInnerScreenY + face.top - STEM_FILLET,
  });
  popup.setAttribute("sval-stem", "");
  if (across) {
    // Where its button stands within a fillet's room of the window's edge,
    // the content's side stands on the button's ({@link keepInWindow}), so
    // the popover hangs no further on that side from the start. Gecko holds
    // a popup's window inside the window it opens from
    // (`nsMenuPopupFrame::GetConstraintRect`), and a popover placed past
    // that hold would stay held short of the button's side.
    const hang =
      parseFloat(
        win.getComputedStyle(popup).getPropertyValue("--sval-stem-hang")
      ) || 0;
    const reach = edgeInset(popup, win);
    if (hang && face.left - reach < STEM_FILLET) {
      popup.style.setProperty(
        "--sval-stem-wide-start",
        `${Math.max(0, start) - hang}px`
      );
    }
    if (hang && win.innerWidth - reach - face.right < STEM_FILLET) {
      popup.style.setProperty(
        "--sval-stem-wide-end",
        `${Math.max(0, end) - hang}px`
      );
    }
  }
  // Gecko moves it after its button, as it does an arrow panel
  // (`nsMenuPopupFrame::ShouldFollowAnchor`), and each move places the stem
  // again (`popuppositioned`).
  if (!popup.hasAttribute("followanchor")) {
    popup.setAttribute("followanchor", "true");
  }
  // Unseen until placed, so its first paint is where it stays. An open
  // popover that is joined again stays seen while it is placed again.
  if (popup.state !== "open" && moves(popup, win)) {
    popup._svalStemGrown = 0;
  }
  if (outlineOf(popup) && popup.state !== "open") {
    popup.setAttribute("sval-stem-pending", "");
  }
  button.setAttribute("sval-stem", side);
  faceEl.setAttribute("sval-stem-anchor", side);
  if (side === "bottom") {
    // Gecko places a popover under its button its top margin below the
    // anchor, and the margin reaches the shadow's room above the face.
    // macOS keeps a popup's window below the menu bar, at the screen's
    // available top, and moves the window down without moving its frame,
    // so the stem would be drawn that much below the face. The window gives
    // up the room it has no space for and opens where its frame stands.
    const windowTop =
      win.mozInnerScreenY +
      anchor.bottom +
      parseFloat(win.getComputedStyle(popup).marginTop);
    popup.style.setProperty(
      "--sval-stem-top-trim",
      `${Math.max(0, win.screen.availTop - windowTop)}px`
    );
  }
  const part = outlineOf(popup)
    ? popup.shadowRoot.querySelector('[part~="content"]')
    : null;
  // A face that grows or narrows under its open popover, as a pin folder's
  // tile does when the selected pin leaves it, moves no popup and so fires
  // no `popuppositioned`, and the stem is traced again from its new size.
  if (part) {
    popup._svalStemObserver = new win.ResizeObserver(() => place(popup, true));
    popup._svalStemObserver.observe(part);
    popup._svalStemObserver.observe(faceEl);
  }
}

/** Each modifier key's flag in a synthesized event's `modifiers`. */
const MODIFIER_FLAGS = [
  ["altKey", "MODIFIER_ALT"],
  ["ctrlKey", "MODIFIER_CONTROL"],
  ["metaKey", "MODIFIER_META"],
  ["shiftKey", "MODIFIER_SHIFT"],
];

/**
 * `mousedown` or `contextmenu`: a press on a popover that is still growing
 * ends the growth, and one on content not yet uncovered, which the clip
 * keeps it from reaching, is sent again for that content to get. A person
 * who knows where a row will be presses there before it shows.
 *
 * @param {MouseEvent} event
 */
function onEarlyPress(event) {
  const popup = event.target.closest?.("panel, menupopup");
  if (
    typeof popup?._svalStemGrown !== "number" ||
    popup._svalStemShrinking ||
    !popup._svalStemDraw
  ) {
    return;
  }
  stopGrowing(popup);
  popup._svalStemDraw();
  if (event.target !== popup) {
    return;
  }
  const win = popup.documentGlobal;
  const under = popup.shadowRoot
    ?.querySelector('[part~="content"]')
    ?.getBoundingClientRect();
  const { clientX: x, clientY: y } = event;
  if (
    !under ||
    x < under.left ||
    x >= under.right ||
    y < under.top ||
    y >= under.bottom
  ) {
    return;
  }
  event.preventDefault();
  event.stopImmediatePropagation();
  let modifiers = 0;
  for (const [key, flag] of MODIFIER_FLAGS) {
    if (event[key]) {
      modifiers |= win.windowUtils[flag];
    }
  }
  win.synthesizeMouseEvent(
    event.type,
    x,
    y,
    {
      button: event.button,
      buttons: event.buttons,
      clickCount: event.detail,
      inputSource: event.mozInputSource,
      modifiers,
    },
    { isDOMEventSynthesized: false }
  );
}

/**
 * `mousedown`: a press on a popover's window outside what it draws, its
 * content, its stem and the face it wraps, closes the popover, as a press
 * outside its window does.
 *
 * The window reaches past the content on every side by its shadow margin,
 * and over the button and its neighbours (`sval-stem.css`). Windows and GTK
 * let a press in the shadow margin through to the window below
 * (`nsWindow::SetInputRegion`), where Gecko rolls the popover up
 * (`nsXULPopupManager::Rollup`). macOS ignores the margin
 * (`nsCocoaWindow::SetInputRegion`), so there the press reaches the popover
 * itself and nothing rolls it up. A press on the button closes the popover
 * and never reaches the button, so it does not open it again. A `noautohide`
 * popover, which a press outside leaves open, closes only on the button.
 *
 * A press on one of the popover's own elements is on its content, wherever
 * it says it was: `nsXULElement::Click`, which accessibility's press action
 * calls, sends a press at the screen's corner. Only a press on the popover
 * itself, its margin and stem, is placed by where it was.
 *
 * @param {MouseEvent} event
 */
function onPress(event) {
  if (event.button !== 0) {
    return;
  }
  const popup = event.target.closest?.("panel, menupopup");
  const button = popup?._svalStemButton;
  if (!button || popup.state !== "open" || event.target !== popup) {
    return;
  }
  const win = button.documentGlobal;
  const hits = (rect, left, top) =>
    event.screenX >= left + rect.left &&
    event.screenX < left + rect.right &&
    event.screenY >= top + rect.top &&
    event.screenY < top + rect.bottom;
  const onButton = hits(
    button.getBoundingClientRect(),
    win.mozInnerScreenX,
    win.mozInnerScreenY
  );
  if (!onButton) {
    if (popup.hasAttribute("noautohide")) {
      return;
    }
    const box = popup.getOuterScreenRect();
    const frame = popup.getBoundingClientRect();
    const content = popup.shadowRoot
      ?.querySelector('[part~="content"]')
      ?.getBoundingClientRect();
    if (!content || hits(content, box.left - frame.left, box.top - frame.top)) {
      return;
    }
    const tab = popup._svalStemTab;
    if (tab && hits(tab, box.left, box.top)) {
      return;
    }
  }
  lazy.PanelMultiView.hidePopup(popup);
}

// ------------------------------------------------- in-document hosts

/**
 * @param {Element} host
 * @returns {SVGSVGElement} The outline {@link SvalStem.drawIn} draws in
 *   `host`, made the first time and kept as its first child.
 */
function documentOutlineOf(host) {
  let svg = host.querySelector(":scope > .sval-stem-outline");
  if (!svg) {
    const doc = host.ownerDocument;
    svg = doc.createElementNS(SVG_NS, "svg");
    svg.setAttribute("class", "sval-stem-outline");
    svg.setAttribute("aria-hidden", "true");
    svg.append(doc.createElementNS(SVG_NS, "path"));
    host.prepend(svg);
  }
  return svg;
}

export const SvalStem = {
  /**
   * `browser-window-before-initial-xul-layout`: the stem's stylesheet, as an
   * additional author sheet, and the listeners that grow each stem host's
   * stem. `popupshowing` is heard as it bubbles, once the popup's own
   * listeners have had their chance to cancel it or to mark it a host. The
   * rest are captured, so the stem is in place before any listener on the
   * popup sees it shown.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    win.windowUtils.loadSheetUsingURIString(
      STEM_CSS,
      win.windowUtils.AUTHOR_SHEET
    );
    win.addEventListener("popupshowing", onShowing);
    for (const type of ["mousedown", "contextmenu"]) {
      win.addEventListener(type, onEarlyPress, true);
    }
    win.addEventListener("mousedown", onPress, true);
    for (const type of ["popupshown", "popuppositioned"]) {
      win.addEventListener(type, onPlaced, true);
    }
    win.addEventListener(
      "popuphiding",
      event => {
        if (event.target._svalStemButton && !event.defaultPrevented) {
          shrink(event.target, win);
        }
      },
      true
    );
    win.addEventListener(
      "popuphidden",
      event => {
        const popup = event.target;
        stopShrinking(popup);
        if (popup._svalStemButton) {
          detach(popup);
        }
        // The turn was for this opening; the next asks the room again, from
        // the side the popover names.
        if (popup._svalStemTurned) {
          popup._svalStemTurned = false;
          if (popup._svalStemNamed) {
            popup.setAttribute("sval-stem-side", popup._svalStemNamed);
          } else {
            popup.removeAttribute("sval-stem-side");
          }
          popup._svalStemNamed = null;
        }
      },
      true
    );
  },

  /**
   * Joins an open popover to its button again where the face it grows from
   * is no longer the one {@link faceOf} reads, as when a button is added
   * beside its button and the pill the button stood alone in takes it in.
   *
   * @param {Element} popup
   */
  refit(popup) {
    const button = popup._svalStemButton;
    if (
      !button ||
      popup.state !== "open" ||
      faceOf(button) === popup._svalStemFace
    ) {
      return;
    }
    attach(popup, button);
    place(popup);
  },

  /**
   * Draws the stem's shape around `host`, an element in a window's own
   * document, from `face` to `content`: one path, filled in the popover's
   * fill and stroked in its edge, under `host`'s children, while `content`
   * gives up its own fill (`sval-stem.css`). The face is drawn in full,
   * since nothing of the window shows through it. Where `content` is not
   * beyond the face's `side`, or not across from it, nothing is drawn.
   *
   * @param {Element} host Positioned; the shape is drawn in its frame.
   * @param {object} shape
   * @param {{left: number, top: number, right: number, bottom: number}} shape.face
   *   In the window's viewport.
   * @param {{tl: number, tr: number, br: number, bl: number}} shape.faceRadii
   * @param {Element} shape.content
   * @param {string} shape.side A key of {@link SIDES}.
   */
  drawIn(host, { face, faceRadii, content, side: sideName }) {
    const side = SIDES[sideName];
    const path = documentOutlineOf(host).firstElementChild;
    const frame = host.getBoundingClientRect();
    const box = content.getBoundingClientRect();
    const inHost = rect => ({
      left: rect.left - frame.left,
      right: rect.right - frame.left,
      top: rect.top - frame.top,
      bottom: rect.bottom - frame.top,
    });
    const layout = layOut(
      { face: inHost(face), content: inHost(box) },
      side,
      0.5
    );
    content.toggleAttribute("sval-stem-content", !!layout);
    if (!layout) {
      host.removeAttribute("sval-stem");
      path.removeAttribute("d");
      return;
    }
    const traced = trace(layout, side, faceRadii, cornerRadii(content, box));
    path.setAttribute("d", traced.edge);
    host.setAttribute("sval-stem", "placed");
  },
};
