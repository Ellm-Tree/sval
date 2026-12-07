/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Answers `SvalSlide` for the page a box slides beside: the color along its
 * right edge, and when it has painted at its new width. Every top-level page
 * has one, web pages and Sval's own alike, since a box slides beside any of
 * them.
 */

/** The relative luminance above which a background reads as light. */
const LIGHT_LUMINANCE = 0.4;

/**
 * A computed color in sRGB. A color the page writes in another space, or
 * with `color-mix()`, computes to that form, such as `color(srgb ...)`, and
 * `SvalSlide` takes only `rgb()` and `rgba()`.
 *
 * @param {string} color A computed color.
 * @returns {?{rgb: string, luminance: number, alpha: number}} It as `rgb()`
 *   or `rgba()`, with its WCAG relative luminance and alpha, or null for a
 *   string that is no color.
 */
function readColor(color) {
  const rgba = InspectorUtils.colorToRGBA(color);
  if (!rgba) {
    return null;
  }
  const [r, g, b] = [rgba.r, rgba.g, rgba.b].map(v =>
    Math.round(Math.min(255, Math.max(0, v)))
  );
  const [lr, lg, lb] = [r, g, b].map(v => {
    const c = v / 255;
    return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return {
    rgb:
      rgba.a < 1
        ? `rgba(${r}, ${g}, ${b}, ${rgba.a})`
        : `rgb(${r}, ${g}, ${b})`,
    luminance: 0.2126 * lr + 0.7152 * lg + 0.0722 * lb,
    alpha: rgba.a,
  };
}

/**
 * Whether a page draws a light background: its root's, or its body's, which
 * a root with none gives the canvas. A page with neither shows the canvas's
 * default, which follows the page's color scheme as its text color does, so
 * dark text there means a light page.
 *
 * @param {Window} window
 * @returns {boolean}
 */
export function drawsLight(window) {
  const { document } = window;
  for (const el of [document.documentElement, document.body]) {
    const color = el && readColor(window.getComputedStyle(el).backgroundColor);
    if (color && color.alpha >= 0.5) {
      return color.luminance > LIGHT_LUMINANCE;
    }
  }
  const text = readColor(
    window.getComputedStyle(document.documentElement).color
  );
  return !text || text.luminance < LIGHT_LUMINANCE;
}

const OVERLAY_SCROLLBAR_PX = 16;

/**
 * The color a page shows along the right edge of its viewport, inside its
 * scrollbar, where it grows and shrinks as a box slides beside it
 * (`SvalSlide`): the background of the topmost element that paints one
 * under a few points down that edge, the most common of them. A page's root
 * may paint one color and the column that reaches the edge another.
 * Elements that show pictures paint no single color and are passed over.
 * Null where none paints one, and the canvas shows its default.
 *
 * @param {Window} window
 * @returns {?string} An `rgb()` or `rgba()` color.
 */
export function edgeColor(window) {
  const { document } = window;
  const inner = document.documentElement?.clientWidth || window.innerWidth;
  // An overlay scrollbar takes no layout width, so `clientWidth` reaches
  // under it, and a point on it hits the root. The widest one Gecko draws
  // is 16px, macOS's (`ScrollbarDrawingCocoa`); Windows 11's is 12px.
  const x = inner - OVERLAY_SCROLLBAR_PX - 3;
  const counts = new Map();
  for (const share of [0.2, 0.4, 0.6, 0.8]) {
    const y = Math.round(window.innerHeight * share);
    let found = null;
    for (const el of document.elementsFromPoint(x, y)) {
      if (
        /^(img|video|canvas|picture|svg|iframe|embed|object)$/i.test(
          el.localName
        )
      ) {
        continue;
      }
      const color = readColor(window.getComputedStyle(el).backgroundColor);
      if (color && color.alpha >= 0.5) {
        found = color.rgb;
        break;
      }
    }
    if (found) {
      counts.set(found, (counts.get(found) ?? 0) + 1);
    }
  }
  let best = null;
  for (const [color, count] of counts) {
    if (!best || count > counts.get(best)) {
      best = color;
    }
  }
  if (best) {
    return best;
  }
  for (const el of [document.documentElement, document.body]) {
    const color = el && readColor(window.getComputedStyle(el).backgroundColor);
    if (color && color.alpha >= 0.5) {
      return color.rgb;
    }
  }
  return null;
}

/** Sval's home page's starfield, which its root draws over its field. */
const STARFIELD =
  "chrome://browser/content/sval/home/starfield-stars-only-1920x1080.svg";

/** A radial gradient sized and placed in shares of its box. */
const RADIAL =
  /^radial-gradient\(([\d.]+)% ([\d.]+)% at ([\d.]+)% ([\d.]+)%, (.+)\)$/;

/** The color spaces a linear gradient may interpolate in. */
const SPACES = new Set(["srgb", "oklab"]);

/**
 * Splits a list at its commas outside parentheses.
 *
 * @param {string} list
 * @returns {string[]}
 */
function splitList(list) {
  const items = [];
  let depth = 0;
  let start = 0;
  for (let i = 0; i < list.length; i++) {
    if (list[i] == "(") {
      depth++;
    } else if (list[i] == ")") {
      depth--;
    } else if (list[i] == "," && !depth) {
      items.push(list.slice(start, i).trim());
      start = i + 1;
    }
  }
  items.push(list.slice(start).trim());
  return items;
}

/**
 * A gradient's color stops, each at a share of its line, placed as CSS
 * places the stops that give no position: the first at the start, the last
 * at the end, and the rest evenly between their neighbors.
 *
 * @param {string[]} items
 * @returns {?Array<[string, number]>} Null for a stop this does not read.
 */
function stopsOf(items) {
  const stops = items.map(item => {
    const parts = /^(.+?)(?: (-?[\d.]+)%)?$/.exec(item);
    const color = parts && readColor(parts[1]);
    return color && [color.rgb, parts[2] === undefined ? null : parts[2] / 100];
  });
  if (stops.length < 2 || stops.includes(null)) {
    return null;
  }
  stops[0][1] ??= 0;
  stops.at(-1)[1] ??= 1;
  for (let i = 1; i < stops.length - 1; i++) {
    if (stops[i][1] === null) {
      let next = i + 1;
      while (stops[next][1] === null) {
        next++;
      }
      const from = stops[i - 1][1];
      stops[i][1] = from + (stops[next][1] - from) / (next - i + 1);
    }
  }
  return stops;
}

/**
 * A gradient as a computed `background-image` or `mask-image` layer gives
 * it, in the forms a page's field and its wash take: a radial gradient sized
 * and placed in shares of its box, or a linear one at an angle or toward a
 * side or corner.
 *
 * @param {string} text
 * @returns {?object} `{kind: "radial", rx, ry, cx, cy, stops}` or
 *   `{kind: "linear", angle, corner, space, stops}`; null for any other.
 */
function gradientOf(text) {
  const radial = RADIAL.exec(text);
  if (radial) {
    const stops = stopsOf(splitList(radial[5]));
    const [rx, ry, cx, cy] = radial.slice(1, 5).map(v => Number(v) / 100);
    return stops && { kind: "radial", rx, ry, cx, cy, stops };
  }
  const linear = /^linear-gradient\((.+)\)$/.exec(text);
  if (!linear) {
    return null;
  }
  const items = splitList(linear[1]);
  let head = items[0];
  let space = "srgb";
  const inSpace = /(?:^| )in ([a-z]+)(?: |$)/.exec(head);
  if (inSpace) {
    space = inSpace[1];
    head = head.replace(inSpace[0], " ").trim();
  }
  if (!SPACES.has(space)) {
    return null;
  }
  // CSS draws a linear gradient toward the bottom unless it says otherwise.
  let angle = 180;
  let corner = null;
  const degrees = /^(-?[\d.]+)deg$/.exec(head);
  if (degrees) {
    angle = Number(degrees[1]);
  } else if (/^to( (left|right|top|bottom))+$/.test(head)) {
    const words = head.split(" ");
    const toward = (more, less) =>
      Number(words.includes(more)) - Number(words.includes(less));
    corner = { x: toward("right", "left"), y: toward("bottom", "top") };
  } else if (head && inSpace) {
    return null;
  }
  // Without a direction or a color space, the first item is a stop.
  const stops = stopsOf(inSpace || degrees || corner ? items.slice(1) : items);
  return stops && { kind: "linear", angle, corner, space, stops };
}

/**
 * The field a page's root paints over its whole viewport, where it paints
 * a radial gradient fixed to it, as Sval's home page does, with what the
 * home page lays over that field: its starfield, at the opacity it shows,
 * and a Workspace's color, a gradient under the masks that shape it. A box
 * sliding beside the page paints the same layers past the page's edge
 * (`SvalSlide`), so the room there reads as more of the page.
 *
 * @param {Window} window
 * @returns {?{field: object, stars: number,
 *   wash: ?{image: object, masks: object[]}}}
 */
export function fieldOf(window) {
  const root = window.document.documentElement;
  if (!root) {
    return null;
  }
  const style = window.getComputedStyle(root);
  const field =
    style.backgroundAttachment == "fixed" && gradientOf(style.backgroundImage);
  if (field?.kind != "radial") {
    return null;
  }
  const over = window.getComputedStyle(root, "::before");
  const under = window.getComputedStyle(root, "::after");
  let wash = null;
  if (under.content != "none" && under.position == "fixed") {
    const image = gradientOf(under.backgroundImage);
    const masks =
      under.maskImage == "none"
        ? []
        : splitList(under.maskImage).map(gradientOf);
    if (image && !masks.includes(null)) {
      wash = { image, masks };
    }
  }
  return {
    field,
    stars: over.backgroundImage.includes(STARFIELD) ? Number(over.opacity) : 0,
    wash,
  };
}

/** Answers `SvalSlide`'s questions about the page (`SvalPageCanvas`). */
export class SvalPageCanvasChild extends JSWindowActorChild {
  receiveMessage(message) {
    const window = this.contentWindow;
    if (message.name == "SvalPageCanvas:Canvas") {
      return window
        ? {
            color: edgeColor(window),
            light: drawsLight(window),
            field: fieldOf(window),
          }
        : null;
    } else if (message.name == "SvalPageCanvas:Repainted") {
      return this.#repainted(window, message.data?.wait ?? 0);
    }
    return undefined;
  }

  /**
   * Settles once the page has painted at a new size: the paint after its
   * next resize, or after `wait` ms if it is not resized. `MozAfterPaint`
   * reaches the window's chrome listeners once the paint has gone to the
   * compositor.
   *
   * @param {?Window} window
   * @param {number} wait
   * @returns {Promise<boolean>} Whether it painted at a new size.
   */
  #repainted(window, wait) {
    if (!window) {
      return Promise.resolve(false);
    }
    return new Promise(resolve => {
      let resized = false;
      const finish = painted => {
        window.removeEventListener("resize", onResize);
        window.removeEventListener("MozAfterPaint", onPaint);
        window.clearTimeout(timer);
        resolve(painted);
      };
      const onResize = () => {
        resized = true;
      };
      const onPaint = () => {
        if (resized) {
          finish(true);
        }
      };
      window.addEventListener("resize", onResize);
      window.addEventListener("MozAfterPaint", onPaint);
      const timer = window.setTimeout(() => finish(false), wait);
    });
  }
}
