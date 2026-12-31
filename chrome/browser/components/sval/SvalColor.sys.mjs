/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Every Workspace and group colour Sval draws, and the text on it (decision
 * 0057). A colour is a preset's name, or a custom one: `{h, c, l, mode}` for
 * a Workspace, an OKLCH hue, chroma and lightness and the appearance it was
 * picked in. A group's custom colour is `{h, c, l}`, a block of its own
 * lightness, the same in both appearances, which may carry `to: {h, c, l}`,
 * a second colour the block runs to on a diagonal, from its top at the
 * inline start to its bottom at the inline end. A
 * group's `{h, c}` has no lightness of its own: its window sets it. This
 * module is the one place any of them becomes a colour on screen.
 *
 * Text is solved, never chosen: each ink is the colour nearest its surface,
 * in the surface's hue, that meets APCA-W3 0.0.98G-4g and WCAG 2 at once,
 * against the darkest and lightest the surface can be. Under the window's
 * `prefers-contrast: more` the targets rise.
 *
 * Pure: no Gecko service is reached, so the maths runs in any JS engine.
 * The file imports nothing, because the iPhone app evaluates it as a script.
 * A colour's name alone reads Sval's text, through {@link nameText}, when a
 * caller in Gecko asks for one.
 */

const DEG = Math.PI / 180;

/** The presets, in the order the pickers show them. */
export const PRESETS = Object.freeze([
  "red",
  "orange",
  "yellow",
  "green",
  "cyan",
  "blue",
  "purple",
  "pink",
  "gray",
  "black",
]);

/** The message that names each preset where the name stands alone. */
const PRESET_NAMES = Object.freeze({
  red: "color-name-red",
  orange: "color-name-orange",
  yellow: "color-name-yellow",
  green: "color-name-green",
  cyan: "color-name-cyan",
  blue: "color-name-blue",
  purple: "color-name-purple",
  pink: "color-name-pink",
  gray: "color-name-gray",
  black: "color-name-black",
});

/** The message that names each preset inside a sentence. */
const PRESET_NAMES_IN_SENTENCE = Object.freeze({
  red: "color-in-sentence-red",
  orange: "color-in-sentence-orange",
  yellow: "color-in-sentence-yellow",
  green: "color-in-sentence-green",
  cyan: "color-in-sentence-cyan",
  blue: "color-in-sentence-blue",
  purple: "color-in-sentence-purple",
  pink: "color-in-sentence-pink",
  gray: "color-in-sentence-gray",
  black: "color-in-sentence-black",
});

/**
 * @param {string} id A message of `sval/common.ftl`.
 * @returns {string} The message, in Sval's language. `SvalText` is read
 *   here, when a name is asked for, so that the file imports nothing.
 */
function nameText(id) {
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  return textFrom("sval/common.ftl")(id);
}

/**
 * How each preset is named to a person, because spec §10.5 forbids an action
 * reachable by sight alone. Each name is read when it is asked for.
 */
export const PRESET_LABELS = Object.freeze(
  Object.defineProperties(
    {},
    Object.fromEntries(
      Object.entries(PRESET_NAMES).map(([name, id]) => [
        name,
        { enumerable: true, get: () => nameText(id) },
      ])
    )
  )
);

/** The most chroma the pickers offer. */
export const CHROMA_MAX = 0.25;

// ------------------------------------------------------------ colour maths

function oklchToLin(L, C, h) {
  const a = C * Math.cos(h * DEG);
  const b = C * Math.sin(h * DEG);
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ];
}

const inGamut = v => v.every(x => x >= -1e-4 && x <= 1 + 1e-4);

function gam(x) {
  x = Math.min(1, Math.max(0, x));
  return x <= 0.0031308 ? 12.92 * x : 1.055 * x ** (1 / 2.4) - 0.055;
}

const lin = x => (x <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4);

/**
 * The most chroma sRGB holds at lightness `L` and hue `h`.
 *
 * @param {number} L
 * @param {number} h
 * @returns {number}
 */
export function maxChroma(L, h) {
  let lo = 0;
  let hi = 0.4;
  for (let i = 0; i < 18; i++) {
    const mid = (lo + hi) / 2;
    if (inGamut(oklchToLin(L, mid, h))) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

/**
 * An OKLCH colour in gamma sRGB, each channel 0..1, gamut-mapped by chroma
 * reduction as CSS Color 4 maps it.
 *
 * @param {number} L
 * @param {number} C
 * @param {number} h
 * @returns {number[]}
 */
export function oklch(L, C, h) {
  L = Math.min(1, Math.max(0, L));
  if (!inGamut(oklchToLin(L, C, h))) {
    C = maxChroma(L, h);
  }
  return oklchToLin(L, C, h).map(gam);
}

/**
 * @param {number[]} rgb Gamma sRGB, 0..1.
 * @returns {number[]} `[L, C, h]`.
 */
export function toOklch(rgb) {
  const [r, g, b] = rgb.map(lin);
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s;
  const A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
  const B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
  return [L, Math.hypot(A, B), (Math.atan2(B, A) / DEG + 360) % 360];
}

const hexToRgb = hex =>
  [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);

/**
 * @param {number[]} rgb Gamma sRGB, 0..1.
 * @param {number} [alpha]
 * @returns {string} a CSS colour.
 */
export function css(rgb, alpha = 1) {
  const [r, g, b] = rgb.map(v => Math.round(Math.min(1, Math.max(0, v)) * 255));
  return alpha >= 1
    ? `rgb(${r} ${g} ${b})`
    : `rgb(${r} ${g} ${b} / ${+alpha.toFixed(3)})`;
}

const lum = rgb => {
  const [r, g, b] = rgb.map(lin);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
};

const ratio = (a, b) => (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);

// APCA-W3 0.0.98G-4g: its own screen luminance (a plain 2.4 power), a soft
// clamp for near-black, and an exponent pair for each polarity, which is how
// it rates light text on dark apart from dark text on light.
function apcaY(rgb) {
  const [r, g, b] = rgb.map(v => Math.max(0, v) ** 2.4);
  const y = 0.2126729 * r + 0.7151522 * g + 0.072175 * b;
  return y < 0.022 ? y + (0.022 - y) ** 1.414 : y;
}

function apcaLc(txt, bg) {
  if (Math.abs(bg - txt) < 0.0005) {
    return 0;
  }
  if (bg > txt) {
    const s = (bg ** 0.56 - txt ** 0.57) * 1.14;
    return s < 0.1 ? 0 : (s - 0.027) * 100;
  }
  const s = (bg ** 0.65 - txt ** 0.62) * 1.14;
  return s > -0.1 ? 0 : -(s + 0.027) * 100;
}

/**
 * A surface as the solver sees it: its luminance span under each method,
 * from the darkest it can be to the lightest.
 *
 * @param {number[]} dark The surface at its darkest, gamma sRGB.
 * @param {number[]} light The surface at its lightest.
 * @returns {{w: number[], a: number[]}}
 */
function span(dark, light) {
  return { w: [lum(dark), lum(light)], a: [apcaY(dark), apcaY(light)] };
}

const solid = rgb => span(rgb, rgb);

// Both methods' contrast rises as the backdrop moves away from the ink, so an
// ink's worst backdrop is the end of the span nearest it.
function worstW(y, [lo, hi]) {
  if (y >= hi) {
    return ratio(y, hi);
  }
  return y <= lo ? ratio(y, lo) : 1;
}

function worstA(y, [lo, hi]) {
  if (y >= hi) {
    return apcaLc(y, hi);
  }
  return y <= lo ? apcaLc(y, lo) : 0;
}

function scoreOf(ink, S) {
  return { w: worstW(lum(ink), S.w), lc: worstA(apcaY(ink), S.a) };
}

/**
 * The lowest contrast `ink` has on surface `S` at its worst, as a WCAG 2
 * ratio and an APCA Lc.
 *
 * @param {number[]} ink
 * @param {number[]|{w: number[], a: number[]}} surface A colour or a span.
 * @returns {{w: number, lc: number}}
 */
export function contrast(ink, surface) {
  return scoreOf(ink, Array.isArray(surface) ? solid(surface) : surface);
}

function meets(ink, S, req) {
  const s = scoreOf(ink, S);
  return s.w >= req.w - 1e-6 && (!req.lc || s.lc >= req.lc - 1e-6);
}

const WHITE = [1, 1, 1];
const BLACK = [0, 0, 0];
const MIDNIGHT = hexToRgb("#060a2e");
// `--sval-palette-blue` (`sval-tokens.css`), the fill of what is on.
const ACTION = hexToRgb("#1f6bff");
// The most of its wash a button pill lays over a light window and over a
// dark one ({@link rolesOf}).
const CLUSTER_WASH = { light: 0.5, dark: 0.1 };

// The ink side for a surface: the side whose purest ink meets req, and when
// both or neither do, the one APCA rates higher; and whether either meets it.
function sides(S, req) {
  const okLight = meets(WHITE, S, req);
  const okDark = meets(BLACK, S, req);
  let side;
  if (okLight !== okDark) {
    side = okLight ? "light" : "dark";
  } else {
    side = scoreOf(WHITE, S).lc >= scoreOf(BLACK, S).lc ? "light" : "dark";
  }
  return { side, any: okLight || okDark };
}

const sideFor = (S, req) => sides(S, req).side;

const anySide = (S, req) => meets(WHITE, S, req) || meets(BLACK, S, req);

// A colour as CSS draws it: 8 bits a channel.
const quantize = rgb =>
  rgb.map(v => Math.round(Math.min(1, Math.max(0, v)) * 255) / 255);

// The ink of hue h and chroma c nearest the surface that still meets req,
// checked as CSS will draw it.
function solveInk(h, c, S, req, side) {
  const at = L => quantize(oklch(L, c, h));
  const ok = L => meets(at(L), S, req);
  let lo = 0;
  let hi = 1;
  if (side === "light") {
    if (!ok(1)) {
      return WHITE;
    }
    for (let i = 0; i < 22; i++) {
      const m = (lo + hi) / 2;
      if (ok(m)) {
        hi = m;
      } else {
        lo = m;
      }
    }
    return at(hi);
  }
  if (!ok(0)) {
    return BLACK;
  }
  for (let i = 0; i < 22; i++) {
    const m = (lo + hi) / 2;
    if (ok(m)) {
      lo = m;
    } else {
      hi = m;
    }
  }
  return at(lo);
}

/**
 * Sval's targets: body text, muted text and lines, each a
 * WCAG 2 ratio and an APCA Lc, raised when the system asks for more contrast.
 *
 * @param {boolean} more
 * @returns {{body: {w: number, lc: number}, muted: {w: number, lc: number}, line: {w: number, lc: number}}}
 */
export function requirements(more) {
  return more
    ? {
        body: { w: 7, lc: 90 },
        muted: { w: 4.5, lc: 75 },
        line: { w: 3, lc: 45 },
      }
    : {
        body: { w: 4.5, lc: 75 },
        muted: { w: 4.5, lc: 60 },
        line: { w: 3, lc: 30 },
      };
}

// ------------------------------------------------------------ the presets

// A light-appearance window: the most colour, up to cap, that dark text
// still reads on at three Lc above the target, so the text can keep a trace
// of the hue. At that lightness sRGB holds little chroma for red, blue and
// purple, so the cap binds only yellow, green and cyan.
function paleOf(h, cap, more) {
  const body = requirements(more).body;
  const req = { w: body.w, lc: body.lc + 3 };
  let best = null;
  for (let L = 0.8; L <= 0.97; L += 0.005) {
    const c = Math.min(cap, maxChroma(L, h) * 0.92);
    if (
      meets(BLACK, solid(oklch(L, c, h)), req) &&
      (!best || c > best.c + 1e-4)
    ) {
      best = { L, c };
    }
  }
  return best ? oklch(best.L, best.c, h) : oklch(0.94, 0, h);
}

/**
 * Each preset's window in the dark appearance, then in the light one. Gray
 * and black keep their own light colours: gray has no hue to show, and
 * black's light window is a dark one. Red, orange and pink keep their own
 * too, set apart from each other, where `paleOf` would make them nearly
 * alike. The others are worked out from the dark colour's hue (`paleOf`).
 *
 * `lightMore` is the light window under more contrast, where a light window
 * must be so pale that sRGB holds little chroma for red, blue, purple and
 * pink. Those neighbours are set apart by lightness as well as hue, so each
 * light preset stays at least 0.04 in OKLab from the next. A preset without
 * one moves its light window's lightness as little as the targets need.
 *
 * The rest are each preset's group block (`sval-panel.css`, tree): `h` its
 * hue, `bh` its block's hue on a dark surface, `bc` its block's chroma, `bd`
 * and `bdd` a nudge to its block's lightness step on a light and a dark
 * surface, `bdir` -1 for a block that steps darker than any window, so black
 * stays apart from gray. `base` and `invert` are its ink on a light and a
 * dark surface, under the names Firefox's tab groups give them.
 */
const PRESET_TABLE = {
  red: {
    dark: "#610e11",
    light: "#fbc3bb",
    h: 25,
    bc: 0.14,
    bd: -0.03,
    base: "#a9131f",
    invert: "#ff7e77",
  },
  orange: {
    dark: "#934302",
    light: "#fcc493",
    lightMore: "#ffe1ba",
    h: 55,
    bc: 0.1,
    bd: 0.025,
    base: "#974c00",
    invert: "#ffb481",
  },
  yellow: {
    dark: "#f4db37",
    h: 98,
    bh: 90,
    bc: 0.1,
    bd: 0.06,
    base: "#695b03",
    invert: "#ffe566",
    cap: 0.13,
  },
  green: {
    dark: "#225c13",
    h: 140,
    bc: 0.09,
    bd: 0.01,
    base: "#006e30",
    invert: "#83e499",
  },
  cyan: {
    dark: "#005a6a",
    h: 215,
    bc: 0.09,
    bd: 0.015,
    base: "#056774",
    invert: "#6ae1f5",
  },
  blue: {
    dark: "#17356d",
    lightMore: "#e7f1ff",
    h: 262,
    bc: 0.1,
    bd: 0,
    base: "#0a4ac5",
    invert: "#a5c5fe",
  },
  purple: {
    dark: "#432262",
    lightMore: "#ebe0ff",
    h: 305,
    bc: 0.11,
    bd: 0,
    base: "#7328ae",
    invert: "#d1a9ff",
  },
  pink: {
    dark: "#5c1d3f",
    light: "#fbbedc",
    lightMore: "#ffe9f4",
    h: 350,
    bc: 0.095,
    bd: 0.02,
    base: "#a4216e",
    invert: "#ffa9d2",
  },
  gray: {
    dark: "#31363c",
    light: "#e2e5e9",
    h: 255,
    bc: 0.012,
    bd: 0,
    base: "#535c66",
    invert: "#b5bfcb",
  },
  black: {
    dark: "#090a0c",
    light: "#2c2e31",
    h: 265,
    bc: 0.006,
    bd: -0.1,
    bdd: 0,
    bdir: -1,
    base: "#1c1f25",
    invert: "#d4d7e0",
  },
};

const PRESET_TINTS = {};
for (const name of PRESETS) {
  const p = PRESET_TABLE[name];
  const dark = hexToRgb(p.dark);
  PRESET_TINTS[name] = {
    dark,
    light: p.light
      ? hexToRgb(p.light)
      : paleOf(toOklch(dark)[2], p.cap ?? 0.1, false),
    lightMore: p.lightMore ? hexToRgb(p.lightMore) : null,
  };
}

// ------------------------------------------------------------ the shapes

const isNumberIn = (v, lo, hi) =>
  typeof v === "number" && Number.isFinite(v) && v >= lo && v <= hi;

/**
 * Whether `value` is a preset's name.
 *
 * @param {*} value
 * @returns {boolean}
 */
export function isPreset(value) {
  return typeof value === "string" && PRESETS.includes(value);
}

/**
 * `value` if this build can draw it as a colour of `kind`, or null. Anything
 * else, such as a shape a later build adds or a damaged value, reads as no
 * colour. Nothing is written back: a write sends the stored value as the
 * document holds it.
 *
 * @param {*} value What the document holds in `appearance.color`.
 * @param {"workspace"|"group"} kind
 * @returns {string|object|null}
 */
export function colorOf(value, kind) {
  if (isPreset(value)) {
    return value;
  }
  if (!value || typeof value !== "object") {
    return null;
  }
  const { h, c, l, mode } = value;
  if (!isNumberIn(h, 0, 360) || h === 360 || !isNumberIn(c, 0, 0.4)) {
    return null;
  }
  if (kind === "group") {
    return groupColorOf(value);
  }
  if (!isNumberIn(l, 0, 1) || (mode !== "dark" && mode !== "light")) {
    return null;
  }
  if (value.to === undefined) {
    return value.a === undefined ? { h, c, l, mode } : null;
  }
  const to = lchOf(value.to);
  return to ? withAngle({ h, c, l, mode, to }, value.a) : null;
}

/**
 * `color` with the angle its gradient starts from, when `a` is one: a
 * whole number of degrees, 0 to 359, clockwise from up. No angle is the
 * gradient from the top of the inline start to the bottom of the inline
 * end ({@link fadeOf}).
 *
 * @param {object} color A colour with an end.
 * @param {*} a
 * @returns {object|null} null when `a` is there and is no angle.
 */
function withAngle(color, a) {
  if (a === undefined) {
    return color;
  }
  return Number.isInteger(a) && a >= 0 && a <= 359 ? { ...color, a } : null;
}

/**
 * `v` as one `{h, c, l}` colour, or null when it is not one.
 *
 * @param {*} v
 * @returns {{h: number, c: number, l: number}|null}
 */
function lchOf(v) {
  return v &&
    typeof v === "object" &&
    isNumberIn(v.h, 0, 360) &&
    v.h !== 360 &&
    isNumberIn(v.c, 0, 0.4) &&
    isNumberIn(v.l, 0, 1)
    ? { h: v.h, c: v.c, l: v.l }
    : null;
}

/**
 * A group's custom colour as this build draws it, or null: `{h, c}`, or
 * `{h, c, l}` with a `to` of the same shape when it has one.
 *
 * @param {object} value With a valid `h` and `c`.
 * @returns {object|null}
 */
function groupColorOf(value) {
  const { l, to, a } = value;
  if (l === undefined) {
    return to === undefined && a === undefined
      ? { h: value.h, c: value.c }
      : null;
  }
  const start = lchOf(value);
  if (!start) {
    return null;
  }
  if (to === undefined) {
    return a === undefined ? start : null;
  }
  const last = lchOf(to);
  return last ? withAngle({ ...start, to: last }, a) : null;
}

/**
 * Whether `color` is a group's colour with a lightness of its own
 * ({@link colorOf}), which is drawn as itself on any window.
 *
 * @param {*} color A filtered group colour.
 * @returns {boolean}
 */
export function hasOwnLightness(color) {
  return (
    !!color &&
    typeof color === "object" &&
    typeof color.l === "number" &&
    color.mode === undefined
  );
}

/**
 * How a colour is named to a person: a preset's name, or "Custom color".
 *
 * @param {string|object} color A filtered colour.
 * @returns {string}
 */
export function colorName(color) {
  return isPreset(color) ? PRESET_LABELS[color] : nameText("color-name-custom");
}

/**
 * {@link colorName} as it reads inside a sentence, such as a row's
 * description.
 *
 * @param {string|object} color A filtered colour.
 * @returns {string}
 */
export function colorNameInSentence(color) {
  return nameText(
    isPreset(color)
      ? PRESET_NAMES_IN_SENTENCE[color]
      : "color-in-sentence-custom"
  );
}

/**
 * The preset of `among` whose group block lies nearest group colour
 * `color` in OKLab's hue and chroma plane. A gradient goes by the colour it
 * starts from. Lightness is left out, since a group's `{h, c}` has none of
 * its own.
 *
 * @param {string|object} color A filtered group colour.
 * @param {string[]} among Preset names.
 * @returns {string}
 */
export function nearestPreset(color, among) {
  if (among.includes(color)) {
    return color;
  }
  const plane = ({ h, c }) => [c * Math.cos(h * DEG), c * Math.sin(h * DEG)];
  const blockOf = name => ({
    h: PRESET_TABLE[name].h,
    c: PRESET_TABLE[name].bc,
  });
  const [a, b] = plane(isPreset(color) ? blockOf(color) : color);
  let nearest = among[0];
  let least = Infinity;
  for (const name of among) {
    const [pa, pb] = plane(blockOf(name));
    const distance = (a - pa) ** 2 + (b - pb) ** 2;
    if (distance < least) {
      least = distance;
      nearest = name;
    }
  }
  return nearest;
}

/**
 * Whether two stored colours are the same choice.
 *
 * @param {*} a
 * @param {*} b
 * @returns {boolean}
 */
export function sameColor(a, b) {
  if (a === b) {
    return true;
  }
  if (!a || !b || typeof a !== "object" || typeof b !== "object") {
    return false;
  }
  if (a.rgb || b.rgb) {
    return colorKey(a) === colorKey(b);
  }
  const same = (x, y) =>
    x === y || (!!x && !!y && x.h === y.h && x.c === y.c && x.l === y.l);
  return same(a, b) && a.mode === b.mode && same(a.to, b.to) && a.a === b.a;
}

/**
 * Whether two stored colours are one gradient, turned to the same angle or
 * to different ones: what an angle alone changes is where the gradients
 * are laid, never a colour solved for them.
 *
 * @param {*} a
 * @param {*} b
 * @returns {boolean}
 */
export function turnedOnly(a, b) {
  return (
    !!a?.to &&
    !!b?.to &&
    sameColor({ ...a, a: undefined }, { ...b, a: undefined })
  );
}

/**
 * A stable string for a stored colour, for caches and for telling one
 * window's look from another.
 *
 * @param {*} color
 * @returns {string}
 */
export function colorKey(color) {
  if (!color) {
    return "";
  }
  if (typeof color === "string") {
    return color;
  }
  if (color.rgb) {
    const key = `rgb:${color.rgb.join(",")}`;
    return color.to ? `${key}>${colorKey(color.to)}@${color.a ?? ""}` : key;
  }
  const key = [color.h, color.c, color.l, color.mode].join("|");
  return color.to
    ? `${key}>${[color.to.h, color.to.c, color.to.l].join("|")}@${color.a ?? ""}`
    : key;
}

// ------------------------------------------------------------ lightness

const L_STEPS = Array.from(
  { length: 191 },
  (_, i) => +(0.03 + i * 0.005).toFixed(3)
);

const okAt = (L, h, c, more) =>
  anySide(solid(oklch(L, c, h)), requirements(more).body);

/**
 * The lightnesses of hue `h` and chroma `c` on which light or dark body text
 * meets its target, in steps of 0.005: the picker's Shade offers only these.
 *
 * @param {number} h
 * @param {number} c
 * @param {boolean} more
 * @returns {number[]}
 */
export function allowedLs(h, c, more) {
  return bands(h, c, more).all;
}

/**
 * The lightness nearest `L` that body text meets its target on.
 *
 * @param {number} L
 * @param {number} h
 * @param {number} c
 * @param {boolean} more
 * @returns {number}
 */
export function clampL(L, h, c, more) {
  if (okAt(L, h, c, more)) {
    return L;
  }
  for (let d = 0.005; d <= 1; d += 0.005) {
    if (L - d >= 0 && okAt(L - d, h, c, more)) {
      return L - d;
    }
    if (L + d <= 1 && okAt(L + d, h, c, more)) {
      return L + d;
    }
  }
  return L;
}

/**
 * Whether `rgb` is a dark surface: one that takes light text.
 *
 * @param {number[]} rgb
 * @param {boolean} more
 * @returns {boolean}
 */
export function isDarkSurface(rgb, more) {
  return sideFor(solid(rgb), requirements(more).body) === "light";
}

const bandsCache = new Map();

/**
 * The picker's shades at hue `h` and chroma `c`: every allowed lightness, and
 * those split into the pale ones, which take dark text, and the deep ones,
 * which take light text.
 *
 * @param {number} h
 * @param {number} c
 * @param {boolean} more
 * @returns {{all: number[], pale: number[], deep: number[]}}
 */
export function bands(h, c, more) {
  const key = `${h.toFixed(1)}|${c.toFixed(3)}|${more}`;
  let b = bandsCache.get(key);
  if (!b) {
    const req = requirements(more).body;
    b = { all: [], pale: [], deep: [] };
    for (const L of L_STEPS) {
      const { side, any } = sides(solid(oklch(L, c, h)), req);
      if (any) {
        b.all.push(L);
        (side === "light" ? b.deep : b.pale).push(L);
      }
    }
    bandsCache.set(key, b);
  }
  return b;
}

/**
 * A choice of the Workspace picker's two rows of presets: a preset's dark
 * version, its light version, or White, the light row's slot under Black.
 * The version that suits `scheme` is the preset itself, which follows the
 * appearance. The other is a custom colour that stays as the swatch shows
 * it: the preset's window in that appearance, at the nearest lightness body
 * text meets its target on. White is the lightest neutral that does.
 *
 * @param {string} name A preset, or "white".
 * @param {"dark"|"light"} side The row.
 * @param {"dark"|"light"} scheme
 * @param {boolean} more
 * @returns {string|{h: number, c: number, l: number, mode: string}}
 */
export function presetVersion(name, side, scheme, more) {
  if (name === "white") {
    return { h: 0, c: 0, l: allowedLs(0, 0, more).at(-1), mode: scheme };
  }
  // Black's light window is a dark one, so its dark version is the preset
  // in either appearance.
  if (side === scheme || name === "black") {
    return name;
  }
  const [L, C, H] = toOklch(windowTint(name, side, more));
  const h = round(H, 1) % 360;
  const c = round(C, 3);
  const Ls = allowedLs(h, c, more);
  const l = Ls[nearestIndex(Ls, L)];
  // Picked against the appearance its surface suits, so it has no
  // counterpart: yellow's dark window takes dark text.
  const mode = isDarkSurface(oklch(l, c, h), more) ? "light" : "dark";
  return { h, c, l, mode };
}

/**
 * The index of the value in `list` nearest `v`.
 *
 * @param {number[]} list
 * @param {number} v
 * @returns {number}
 */
export function nearestIndex(list, v) {
  let best = 0;
  list.forEach((x, i) => {
    if (Math.abs(x - v) < Math.abs(list[best] - v)) {
      best = i;
    }
  });
  return best;
}

// ------------------------------------------------------------ the window

// Sval's own window, with no colour: `--sval-palette-ink-850` and
// `--sval-palette-frame-light` (`sval-tokens.css`).
const UNTINTED = { dark: hexToRgb("#0a1140"), light: hexToRgb("#eef2fc") };

/**
 * A Workspace colour's window in one appearance, opaque.
 *
 * A preset passes as it is, except under more contrast, where its lightness
 * moves as little as that needs. A custom colour that suits the appearance it
 * was picked in (a dark surface in dark, a light one in light) has a
 * counterpart in the other with its hue: deep in dark, and in light the most
 * colourful light surface dark text reads on. One picked against its
 * appearance stays the same in both. No colour is Sval's own window: its
 * navy in dark and its blue white in light (`sval-tokens.css`).
 *
 * An extension's colour, `{rgb}` (`SvalExtensionTheme`), and the desktop
 * theme's (`SvalDesktopTheme`) are shown exactly in both appearances: the
 * extension or the desktop chose it for the window as it stands.
 *
 * @param {string|object|null} color A preset, a Workspace's custom colour,
 *   an extension's or the desktop's `{rgb}`, or null for none.
 * @param {"dark"|"light"} scheme
 * @param {boolean} more
 * @returns {number[]} gamma sRGB.
 */
export function windowTint(color, scheme, more) {
  if (!color) {
    return UNTINTED[scheme];
  }
  if (color.rgb) {
    return color.rgb;
  }
  if (isPreset(color)) {
    const tints = PRESET_TINTS[color];
    const rgb =
      (more && scheme === "light" && tints.lightMore) || tints[scheme];
    if (anySide(solid(rgb), requirements(more).body)) {
      return rgb;
    }
    const [L, C, h] = toOklch(rgb);
    return oklch(clampL(L, h, C, more), C, h);
  }
  const { h, c, l, mode } = color;
  const picked = oklch(clampL(l, h, c, more), c, h);
  if (scheme === mode) {
    return picked;
  }
  const suits = (mode === "dark") === isDarkSurface(picked, more);
  if (!suits) {
    return picked;
  }
  if (scheme === "light") {
    return paleOf(h, Math.min(c, 0.1), more);
  }
  const c2 = Math.min(c / 0.45, 0.14);
  return oklch(clampL(0.3, h, c2, more), c2, h);
}

/**
 * A Workspace colour's window in one appearance, opaque, as its stops: the
 * window's colour, or its start and its end for a colour that runs to a
 * second one (`to`). The end takes its counterpart as the start does
 * ({@link windowTint}), and then the nearest lightness on which the start's
 * ink meets the body target, so one ink side serves the whole window.
 *
 * A window that starts from the desktop's colour is `{rgb, to}`: the
 * desktop's colour as it is, running to a Workspace colour, a preset or a
 * custom one of a single colour, which takes its window as it would alone.
 *
 * @param {string|object|null} color
 * @param {"dark"|"light"} scheme
 * @param {boolean} more
 * @returns {number[][]} gamma sRGB.
 */
export function windowTints(color, scheme, more) {
  const start = windowTint(color, scheme, more);
  if (!color?.to) {
    return [start];
  }
  const side = sideFor(solid(quantize(start)), requirements(more).body);
  const end = windowTint(
    color.rgb ? color.to : { ...color.to, mode: color.mode },
    scheme,
    more
  );
  const [L, C, h] = toOklch(end);
  return [start, oklch(lightnessOnSide(L, h, C, more, side), C, h)];
}

/**
 * The lightness nearest `L`, of hue `h` and chroma `c`, on which ink of
 * `side` meets the body target as CSS draws the colour.
 *
 * @param {number} L
 * @param {number} h
 * @param {number} c
 * @param {boolean} more
 * @param {"light"|"dark"} side
 * @returns {number}
 */
function lightnessOnSide(L, h, c, more, side) {
  const req = requirements(more).body;
  const ink = side === "light" ? WHITE : BLACK;
  const ok = l => meets(ink, solid(quantize(oklch(l, c, h))), req);
  for (let d = 0; d <= 1; d += 0.005) {
    for (const l of [L - d, L + d]) {
      if (l >= 0 && l <= 1 && ok(l)) {
        return l;
      }
    }
  }
  return side === "light" ? 0 : 1;
}

/**
 * The band of the Workspace picker's shades a colour lies in: the deep
 * ones, which take light text, or the pale ones, which take dark text
 * ({@link bands}).
 *
 * @param {{h: number, c: number, l: number}} color
 * @param {boolean} more
 * @returns {"deep"|"pale"}
 */
export function bandOf({ h, c, l }, more) {
  return isDarkSurface(oklch(l, c, h), more) ? "deep" : "pale";
}

/**
 * The end colour a Workspace's gradient takes when it is added to
 * `start`: the hue a group's would take ({@link gradientEnd}), at the
 * lightness nearest the start's in the start's band, so the window keeps
 * one ink side. Where no lightness in that band serves the hue and chroma,
 * the chroma comes down until one does.
 *
 * @param {{h: number, c: number, l: number}} start
 * @param {number} draw In [0, 1).
 * @param {boolean} more
 * @returns {{h: number, c: number, l: number}}
 */
export function workspaceEnd(start, draw, more) {
  const { h, c } = gradientEnd(start, draw);
  return endInBand(start, { h, c, l: start.l }, more);
}

/**
 * `end` as a Workspace's gradient keeps it beside `start`: as it is where
 * it lies in the start's band, and otherwise at the nearest lightness in
 * that band, its chroma brought down where none at its own serves.
 *
 * @param {{h: number, c: number, l: number}} start
 * @param {{h: number, c: number, l: number}} end
 * @param {boolean} more
 * @returns {{h: number, c: number, l: number}}
 */
export function endInBand(start, end, more) {
  const band = bandOf(start, more);
  const req = requirements(more).body;
  for (let c = end.c; c >= 0; c = round(c - 0.005, 3)) {
    if (
      bandOf({ ...end, c }, more) === band &&
      anySide(solid(oklch(end.l, c, end.h)), req)
    ) {
      return { h: end.h, c, l: end.l };
    }
    const Ls = bands(end.h, c, more)[band];
    if (Ls.length) {
      return { h: end.h, c, l: Ls[nearestIndex(Ls, end.l)] };
    }
  }
  return { h: end.h, c: 0, l: start.l };
}

/**
 * The address bar's pill on a window of `tint`: a step deeper on a dark
 * window, a step paler on a light one.
 *
 * @param {number[]} tint
 * @param {"light"|"dark"} side The window's ink side.
 * @returns {number[]}
 */
function pillOf(tint, side) {
  const [L, C, h] = toOklch(tint);
  return side === "light"
    ? oklch(L - 0.11, C * 0.7, h)
    : oklch(Math.min(1, L + 0.05), C * 0.5, h);
}

/**
 * How transparent a Workspace's window can be, 0..1. The colour's layer
 * keeps at least 35% over the material, so a window always carries its
 * colour; text is solved on the colour the window shows over the
 * material's middle ({@link apparentOf}), and what is behind the window is
 * not measured.
 *
 * @returns {number}
 */
export function maxTransparency() {
  return MAX_TRANSPARENCY;
}

const MAX_TRANSPARENCY = 0.65;

/**
 * Sval's default window: a Workspace that holds no transparency of its own
 * is this see-through. A transparency the user chose, 0
 * included, is kept as chosen.
 */
export const DEFAULT_TRANSPARENCY = 0.25;

/**
 * A Workspace's transparency as its window shows it.
 *
 * @param {number|null|undefined} stored As the appearance group holds it
 *   (`SvalTree.appearanceOf`), null for none.
 * @returns {number}
 */
export function transparencyOf(stored) {
  return stored ?? DEFAULT_TRANSPARENCY;
}

// What each window material shows on average, gamma sRGB, a neutral grey in
// each appearance of the material. `hud` was measured on macOS 26 in Sval's
// window with a clear root: over black and over white wallpapers the dark
// material shows 18 and 171.5 of 255 and the light one 113 and 246, rising
// in step with the wallpaper between, and a colour layered over it mixes
// with it in gamma sRGB. Each is the middle of its range.
//
// PROVISIONAL: `acrylic`, Windows' DWMSBT_TRANSIENTWINDOW backdrop, is not
// measured. It carries `hud`'s values.
//
// `blur` is the compositor's blur alone, with no material of its own, and
// Sval paints `hud` over it ({@link BLUR_LAYER}), so it has `hud`'s middle.
// The ends of what each window material shows, over a black wallpaper and
// a white one, as measured for `hud` (above); `acrylic` and `blur` carry
// `hud`'s.
const MATERIAL_RANGE = {
  dark: [18 / 255, 171.5 / 255],
  light: [113 / 255, 246 / 255],
};

const MATERIAL_MID = {
  hud: { dark: 94.75 / 255, light: 179.5 / 255 },
  acrylic: { dark: 94.75 / 255, light: 179.5 / 255 },
  blur: { dark: 94.75 / 255, light: 179.5 / 255 },
};

/**
 * The grey layer, and its alpha, that shows a wallpaper of black as `black`
 * and of white as `white` (gamma sRGB, of 255) and every one between in
 * step, as `hud` does.
 *
 * @param {number} black
 * @param {number} white
 * @returns {{grey: number, alpha: number}}
 */
function layerShowing(black, white) {
  const alpha = 1 - (white - black) / 255;
  return { grey: black / 255 / alpha, alpha };
}

// What Sval paints under a `blur` window's colour in each appearance of the
// material: `hud` as measured.
const BLUR_LAYER = {
  dark: layerShowing(18, 171.5),
  light: layerShowing(113, 246),
};

/**
 * The colour a see-through window's root wears: its colour at the share
 * `1 - t`, and on `blur` over the layer that stands in for a material
 * ({@link BLUR_LAYER}), as the one colour the two give together, as its
 * `rgb` and `alpha`.
 *
 * @param {number[]} tint
 * @param {number} t
 * @param {"light"|"dark"} side The window's ink side.
 * @param {"hud"|"acrylic"|"blur"} material
 * @returns {{rgb: number[], alpha: number}}
 */
function accentOf(tint, t, side, material) {
  if (material !== "blur") {
    return { rgb: tint, alpha: 1 - t };
  }
  const { grey, alpha } = BLUR_LAYER[side === "light" ? "dark" : "light"];
  const under = alpha * t;
  const whole = 1 - t + under;
  return {
    rgb: tint.map(v => (v * (1 - t) + grey * under) / whole),
    alpha: whole,
  };
}

/**
 * The fill that, laid over `under`, adds the colour `accent` alone adds
 * over the same backdrop, and lets through the share of the backdrop the
 * accent does. A frosted card's backdrop lies under a dialog's scrim, which
 * the window it matches has not got. The colour comes first: where the
 * scrim hides so much that a fill that thin could not add the accent's
 * colour even at a channel's full strength, the fill is as much thicker as
 * the colour needs, and less of the backdrop shows. A channel the scrim
 * alone adds more of than the accent is clamped at none.
 *
 * @param {{rgb: number[], alpha: number}} accent A look's `accentParts`.
 * @param {{rgb: number[], alpha: number}} under Gamma sRGB, 0..1.
 * @returns {string}
 */
export function fillOver(accent, under) {
  const share = 1 - accent.alpha;
  const adds = accent.rgb.map(v => accent.alpha * v);
  const scrim = under.rgb.map(v => under.alpha * v);
  const alpha = Math.max(
    0,
    1 - share / (1 - under.alpha),
    ...adds.map((v, i) => (v - scrim[i]) / (1 - scrim[i]))
  );
  if (alpha === 0) {
    return css([0, 0, 0], 0);
  }
  const rgb = adds.map((v, i) => (v - (1 - alpha) * scrim[i]) / alpha);
  return css(rgb, alpha);
}

/**
 * The material a window shows through on `platform` (`AppConstants.platform`),
 * or null for a window that draws its colour solid: the HUD window material
 * on macOS (`nsCocoaWindow::SetTransparencyMode`), and on Windows the Acrylic
 * backdrop where Gecko can lay one, which `-moz-windows-mica` reports
 * (`nsWindow::UpdateMicaBackdrop`, `WinUtils::MicaEnabled`). Never while the
 * system reduces transparency. On Linux, the compositor's blur where it
 * offers one, which `-moz-windows-mica` reports there too
 * (`nsLookAndFeel::NativeGetInt`, `nsWindow::SetMicaBackdrop`).
 *
 * @param {string} platform
 * @param {Function} matches Whether the window matches a media query.
 *   `prefers-reduced-transparency` is Windows' Transparency effects setting
 *   there.
 * @returns {"hud"|"acrylic"|"blur"|null}
 */
export function seeThroughMaterial(platform, matches) {
  if (matches("(prefers-reduced-transparency: reduce)")) {
    return null;
  }
  switch (platform) {
    case "macosx":
      return "hud";
    case "win":
      return matches("(-moz-windows-mica)") ? "acrylic" : null;
    case "linux":
      return matches("(-moz-windows-mica)") ? "blur" : null;
    default:
      return null;
  }
}

/**
 * The colour a see-through window shows: its colour at the share `1 - t`
 * over the material's middle, in the material's appearance, which is the
 * one the window's text side gives: the root's color-scheme reaches the
 * window (`nsCocoaWindow::SetTransparencyMode`, `nsWindow::SetColorScheme`).
 * Where that side's purest ink would miss the body target on the mix, the
 * mix moves in OKLCH lightness, away from the ink, as far as the target
 * needs, so the text keeps its side and its target.
 *
 * @param {number[]} tint
 * @param {number} t
 * @param {"light"|"dark"} side The window's ink side.
 * @param {boolean} more
 * @param {"hud"|"acrylic"|"blur"} material
 * @returns {number[]}
 */
function apparentOf(tint, t, side, more, material) {
  const mid = MATERIAL_MID[material][side === "light" ? "dark" : "light"];
  const mixed = quantize(tint.map(v => (1 - t) * v + t * mid));
  const req = requirements(more).body;
  const ink = side === "light" ? WHITE : BLACK;
  const ok = rgb => meets(ink, solid(rgb), req);
  if (ok(mixed)) {
    return mixed;
  }
  const [L, C, h] = toOklch(mixed);
  const at = l => quantize(oklch(l, C, h));
  // The lightness where the ink starts to meet the target lies between the
  // mix and the end of the range away from the ink.
  let fail = L;
  let pass = side === "light" ? 0 : 1;
  for (let i = 0; i < 22; i++) {
    const m = (fail + pass) / 2;
    if (ok(at(m))) {
      pass = m;
    } else {
      fail = m;
    }
  }
  return at(pass);
}

/**
 * The header's button pills (`sval-header.css`): a wash over the window, of
 * the strong ink on a dark window and of white on a light one. A toggle
 * that is on fills with the strong ink (`--sval-on-bg`) and is told from
 * off by that fill alone (WCAG 1.4.11), so the wash eases off from its most
 * until the fill stands apart from the pill. A see-through window shows its
 * colour over what the material shows, so the pill is measured over each
 * end of the material's range ({@link MATERIAL_RANGE}).
 *
 * @param {number[][]} tints The window's colours, solid: one, or the
 *   places along its gradient.
 * @param {number[]} strong
 * @param {boolean} dark Whether the window takes light ink.
 * @param {{w: number, lc: number}} req
 * @param {number} [t] The window's transparency.
 * @returns {{rgb: number[], alpha: number}}
 */
function clusterOf(tints, strong, dark, req, t = 0) {
  const rgb = dark ? strong : WHITE;
  const roots = (t ? MATERIAL_RANGE[dark ? "dark" : "light"] : [0]).flatMap(g =>
    tints.map(tint => tint.map(v => (1 - t) * v + t * g))
  );
  const apart = a =>
    roots.every(root =>
      meets(
        strong,
        solid(quantize(root.map((v, i) => (1 - a) * v + a * rgb[i]))),
        req
      )
    );
  let alpha = dark ? CLUSTER_WASH.dark : CLUSTER_WASH.light;
  while (alpha > 0 && !apart(alpha)) {
    alpha = round(alpha - 0.01, 2);
  }
  return { rgb, alpha: Math.max(0, alpha) };
}

/**
 * Every colour drawn on a surface of `tint`: Design's card set, the window's and the address bar's
 * inks, and what a group's block is measured from. The ink takes `side`
 * when given, else the side the surface gives.
 *
 * - `strong`: titles and the toolbar's text and icons.
 * - `body`, `muted`, `line`: text, quieter text, and field borders and rings.
 * - `field` and `fieldInk`: the address bar and the dialog's fields.
 * - `secondary` and `secondaryInk`: the dialog's secondary buttons.
 * - `focus`: a focus ring, 3:1 on the surface.
 * - `cluster`: the header's button pills, a wash `{rgb, alpha}` over the
 *   surface.
 *
 * A surface that runs from one colour to another is `shown`, the places
 * along it: every ink is solved over all of them, and what is drawn as one
 * solid colour on it, such as a pill or a selected row, steps from `tint`,
 * its middle.
 *
 * @param {number[]} tint
 * @param {boolean} more
 * @param {"light"|"dark"} [side]
 * @param {number[][]} [shown] Every colour the surface shows.
 * @returns {object}
 */
function rolesOf(tint, more, side, shown = [tint]) {
  const R = requirements(more);
  const [L, C, h] = toOklch(tint);
  const S = spanOfAll(shown);
  side ??= sideFor(S, R.body);
  const dark = side === "light";
  // Quantized as the page paints it, so its ink meets its target on the
  // colour drawn.
  const field = quantize(pillOf(tint, side));
  const FS = solid(field);
  // The button steps away from the card, lighter on a dark card and darker
  // on a light one, and eases back toward the card until its text reads.
  const away = dark ? 0.12 : -0.1;
  let secondary = oklch(L + away, C, h);
  for (let f = 0.9; f > 0 && !anySide(solid(secondary), R.body); f -= 0.1) {
    secondary = oklch(L + away * f, C, h);
  }
  const SS = solid(secondary);
  let strong = dark ? WHITE : MIDNIGHT;
  if (!meets(strong, S, R.body)) {
    strong = dark ? WHITE : BLACK;
  }
  // The selected row steps as `sval-panel.css` steps an untinted window's,
  // a further fifth while hovered, and eases back toward the window until
  // the window's strong ink reads on it. A window whose ink only just reads
  // on it steps away from the ink instead, so the row still stands out.
  const selectedAt = scale => {
    const step = (dark ? 0.17 : -0.12) * scale;
    for (let i = 10; i >= -10; i--) {
      const fill = quantize(oklch(L + (step * i) / 10, C + 0.02, h));
      if (i && meets(strong, solid(fill), R.body)) {
        return fill;
      }
    }
    return tint;
  };
  const selected = selectedAt(1);
  const selectedHover = selectedAt(1.2);
  // An on switch is told from an off one by its fill alone (WCAG 1.4.11):
  // Sval's blue, moved off the window and its popups' surface
  // (`sval-tokens.css`) until it stands apart from both.
  const popup = spanOfAll(
    shown.map(rgb => {
      const [pL, pC, ph] = toOklch(rgb);
      return quantize(oklch(pL + (dark ? 0.04 : -0.04), pC, ph));
    })
  );
  const [aL, aC, ah] = toOklch(ACTION);
  const apart = rgb => meets(rgb, S, R.line) && meets(rgb, popup, R.line);
  let switchOn = ACTION;
  for (let i = 1; i <= 100 && !apart(switchOn); i++) {
    switchOn = quantize(oklch(aL + (dark ? i : -i) / 100, aC, ah));
  }
  const cluster = clusterOf(shown, strong, dark, R.line);
  const tc = Math.min(C, 0.02);
  const mc = Math.min(C, 0.05);
  const fieldSide = sideFor(FS, R.body);
  const focusRgb = hexToRgb(dark ? "#5cf2ff" : "#1f6bff");
  return {
    tint,
    side,
    lch: [L, C, h],
    strong,
    body: solveInk(h, tc, S, R.body, side),
    muted: solveInk(h, mc, S, R.muted, side),
    line: solveInk(h, Math.min(C, 0.06), S, R.line, side),
    field,
    fieldInk: solveInk(h, tc, FS, R.body, fieldSide),
    fieldMuted: solveInk(h, mc, FS, R.muted, fieldSide),
    secondary,
    secondaryInk: solveInk(h, tc, SS, R.body, sideFor(SS, R.body)),
    selected,
    selectedHover,
    switchOn,
    cluster,
    focus: scoreOf(focusRgb, S).w >= 3 ? focusRgb : strong,
    surfaces: {
      window: S,
      field: FS,
      secondary: SS,
      popup,
      selected: solid(selected),
      selectedHover: solid(selectedHover),
    },
  };
}

const lookCache = new Map();

/**
 * A Workspace's window in one appearance.
 *
 * @param {object} appearance
 * @param {string|object|null} appearance.color A filtered colour
 *   ({@link colorOf}), or null for none.
 * @param {number} [appearance.transparency] As stored, 0..1.
 * @param {object} context
 * @param {"dark"|"light"} context.scheme The system appearance.
 * @param {boolean} [context.more] Whether the window asks for more contrast.
 * @param {"hud"|"acrylic"|"blur"|null} [context.seeThrough] The material the
 *   window shows what is behind it through ({@link seeThroughMaterial}), or
 *   null for a window that cannot.
 * @returns {object|null} null for no colour on a window that is not
 *   see-through. Otherwise the roles of
 *   `rolesOf` solved on the colours the window shows: `stops`, one colour,
 *   or for a colour with an end the places along its gradient
 *   ({@link gradientSamples}), and `tint`, the middle one. With them
 *   `fade` (whether the window runs from one colour to another), `fill`
 *   (the window's colour, or its gradient, as a CSS background),
 *   `transparency` (clamped to the colour's most), `accent` (the colour the
 *   root wears on a window that can see through, {@link accentOf}, at the
 *   middle stop, or null for one that cannot), `accentFill` (what the root
 *   wears, the gradient of every stop's accent for a fade), `accentParts`
 *   (each stop's accent as `rgb` and `alpha`, for {@link fillOver}),
 *   `material` (`context.seeThrough`), `block` (what a group's block steps
 *   from), `home` (the home page's wash, {@link homeWashOf}), `colors`
 *   (each gradient's colours) and `angle` (the one its gradients start
 *   from, or none).
 */
export function windowLook(
  { color, transparency = 0 },
  { scheme, more = false, seeThrough = null }
) {
  const max = maxTransparency();
  const t = seeThrough ? Math.min(Math.max(0, transparency || 0), max) : 0;
  // With no colour the window is Sval's own (`sval-header.css`) until it is
  // see-through, when it is Sval's own colour like any other's.
  if (!color && !t) {
    return null;
  }
  const key = `${colorKey(color)}|${scheme}|${more}|${seeThrough}|${t.toFixed(4)}`;
  let look = lookCache.get(key);
  if (look) {
    return look;
  }
  // Every place along a gradient lies between its two ends at any angle,
  // so the angle changes no colour the window solves: a turned gradient is
  // the same look with its gradients laid at the angle.
  if (color?.a !== undefined) {
    const plain = { ...color };
    delete plain.a;
    const base = windowLook(
      { color: plain, transparency },
      { scheme, more, seeThrough }
    );
    look = { ...base, ...turnedFills(base.colors, color.a), angle: color.a };
    look.home = { ...base.home, ...look.home };
    lookCache.set(key, look);
    return look;
  }
  const tints = windowTints(color, scheme, more).map(quantize);
  // The text keeps the side the solid start gives at every transparency,
  // and is solved on every colour the window shows, which popups and the
  // window's opaque parts wear so they match it.
  const side = sideFor(solid(tints[0]), requirements(more).body);
  const solids = gradientSamples(tints);
  const stops = t
    ? solids.map(rgb => apparentOf(rgb, t, side, more, seeThrough))
    : solids;
  const middle = stops[stops.length >> 1];
  const roles = rolesOf(middle, more, side, stops);
  const [L] = roles.lch;
  const surfaceDark = side === "light";
  // A window that can see through wears its colour at the share the
  // transparency leaves, whole at none.
  const accentParts = seeThrough
    ? solids.map(rgb => accentOf(rgb, t, side, seeThrough))
    : null;
  const accentCss = accentParts?.map(({ rgb, alpha }) => css(rgb, alpha));
  const home = homeWashOf(stops, more);
  // The CSS colours of each gradient the window lays, which an angle turns
  // ({@link turnedFills}). A popup stands off the window by the surface
  // step on the side its text sets (`--sval-surface`, `sval-tokens.css`),
  // each colour of a fade alike.
  const colors = {
    fill: stops.map(rgb => css(rgb)),
    accent: accentCss ?? null,
    popup: stops.map(rgb => {
      const [pL, pC, ph] = toOklch(rgb);
      return css(oklch(pL + (surfaceDark ? 0.04 : -0.04), pC, ph));
    }),
    wash: home.washColors,
    glow: home.glowColors,
  };
  const fills = turnedFills(colors);
  look = {
    ...roles,
    stops,
    colors,
    fade: stops.length > 1,
    fill: fills.fill,
    cluster: t
      ? clusterOf(solids, roles.strong, surfaceDark, requirements(more).line, t)
      : roles.cluster,
    transparency: t,
    maxTransparency: max,
    accent: accentCss ? accentCss[accentCss.length >> 1] : null,
    accentFill: fills.accentFill,
    accentParts,
    popupFill: fills.popupFill,
    material: seeThrough,
    // A group's block steps from the lightness the window shows, so it
    // stands off what is round it.
    block: {
      l: L,
      surfaceDark,
      // A dark window too light for its blocks to step lighter under light
      // text steps them darker.
      dir: surfaceDark && L > 0.42 ? -1 : 1,
    },
    home: { ...home, ...fills.home },
  };
  lookCache.set(key, look);
  return look;
}

/**
 * A window look's gradients laid at angle `a` ({@link fadeOf}): the
 * window's, a see-through window's, its popups' and the home page's wash
 * and glow.
 *
 * @param {object} colors A look's `colors`.
 * @param {number} [a]
 * @returns {{fill: string, accentFill: string|null, popupFill: string,
 *   home: {wash: string, glow: string}}}
 */
function turnedFills(colors, a) {
  return {
    fill: fadeOf(colors.fill, a),
    accentFill: colors.accent ? fadeOf(colors.accent, a) : null,
    popupFill: fadeOf(colors.popup, a),
    // The home page lays its wash and glow as images under masks, so one
    // colour is a gradient of two stops alike.
    home: { wash: imageOf(colors.wash, a), glow: imageOf(colors.glow, a) },
  };
}

// The home page's night sky (`home.css`, `--grad-night`): the lightest of
// its stops, where light text reads least.
const NIGHT_SKY = hexToRgb("#13328f");

// The most of a Workspace's colour the home page's wash lays over its sky,
// where the wash is strongest.
const HOME_WASH_MAX = 0.8;

// The least OKLCH lightness the glow round the home page's mark takes, so a
// dark colour still glows against the night sky.
const HOME_GLOW_L = 0.62;

/**
 * The home page's wash: the colours the window shows, laid over the stock
 * night sky (`home.css`), at the strength light text still meets its body
 * target over the sky's lightest stop under every one of them, and the
 * text solved on those, light in the middle colour's hue. A light colour
 * gets a weaker wash than a dark one.
 *
 * @param {number[][]} stops The colours the window shows (`windowLook`).
 * @param {boolean} more
 * @returns {{alpha: number, washColors: string[], glowColors: string[],
 *   body: string, muted: string}} `washColors` the colours at that
 *   strength, which the page lays over its sky in the shape of a glow on
 *   the horizon, and `glowColors` the colours the mark glows in, each lifted
 *   as far as a glow needs to show on the sky; `windowLook` lays each as
 *   its `wash` and `glow` ({@link turnedFills}).
 */
function homeWashOf(stops, more) {
  const R = requirements(more);
  const under = share =>
    stops.map(tint =>
      quantize(NIGHT_SKY.map((v, i) => (1 - share) * v + share * tint[i]))
    );
  let alpha = HOME_WASH_MAX;
  while (alpha > 0 && !meets(WHITE, spanOfAll(under(alpha)), R.body)) {
    alpha = round(alpha - 0.02, 2);
  }
  alpha = Math.max(0, alpha);
  const S = spanOfAll(under(alpha));
  const [, C, h] = toOklch(stops[stops.length >> 1]);
  return {
    alpha,
    washColors: stops.map(tint => css(tint, alpha)),
    glowColors: stops.map(tint => {
      const [L, C2, h2] = toOklch(tint);
      return css(oklch(Math.max(L, HOME_GLOW_L), C2, h2));
    }),
    body: css(solveInk(h, Math.min(C, 0.02), S, R.body, "light")),
    muted: css(solveInk(h, Math.min(C, 0.05), S, R.muted, "light")),
  };
}

/**
 * Every colour drawn on an opaque surface of `rgb`, as a window look
 * ({@link windowLook}) gives them: a group's dialog wears its block so.
 *
 * @param {number[]} rgb
 * @param {boolean} more
 * @returns {object}
 */
export function surfaceLook(rgb, more) {
  const roles = rolesOf(quantize(rgb), more);
  return {
    ...roles,
    transparency: 0,
    accent: null,
    block: { l: roles.lch[0], surfaceDark: roles.side === "light", dir: 1 },
  };
}

// ------------------------------------------------------------ extensions

/**
 * The theme keys of an extension's colours (`SvalExtensionTheme`) that
 * change the window's look itself. Any other key lays a property over the
 * window's own palette, so a window with none of these keeps the look its
 * Workspace gives it.
 */
export const EXTENSION_LOOK_KEYS = Object.freeze([
  "frame",
  "tab_background_text",
  "toolbar",
  "toolbar_text",
  "icons",
  "toolbar_field",
  "toolbar_field_text",
  "toolbar_field_border_focus",
  "tab_selected",
  "tab_text",
]);

// WCAG 2's 3:1 for what is not text (1.4.11): an icon, an edge, a ring.
const NON_TEXT = { w: 3, lc: 0 };

// `fill` laid at its alpha over the opaque `under`, as CSS draws it.
const laidOver = (under, { rgb, alpha }) =>
  quantize(under.map((v, i) => (1 - alpha) * v + alpha * rgb[i]));

/**
 * A window look with an extension's colours laid over it. The extension's
 * own `frame` is the look's colour already (`{rgb}`, {@link windowTint}).
 * Each other key replaces the role it names, and a text or icon colour is
 * used only where it reads on the surface it lands on, at Sval's targets;
 * elsewhere the role keeps the colour solved for that surface. A surface an
 * extension sets has its text solved on it again. A key the window has no
 * role for is left out.
 *
 * Without a look of its own, a window keeps its palette unless the
 * extension sets a key in {@link EXTENSION_LOOK_KEYS}, which gives it the
 * look of Sval's own colour to lay that key over. Its other keys are
 * checked against that look, which is drawn in the colours the palette
 * shows.
 *
 * @param {object|null} look {@link windowLook}'s answer for the window, or
 *   null for a window in its own palette.
 * @param {{[key: string]: {rgb: number[], alpha: number}}} colors By the
 *   theme's manifest key, gamma sRGB.
 * @param {{scheme: "dark"|"light", more?: boolean}} context As
 *   {@link windowLook} takes it.
 * @returns {{look: object|null, properties: {[name: string]: string}}} The
 *   look to draw, null for the palette, and the custom properties laid over
 *   whichever is drawn. A look carries those properties as `extra`, which
 *   {@link windowProperties} writes with its own.
 */
export function extensionLook(look, colors, context) {
  const R = requirements(context.more ?? false);
  const has = key => !!colors[key];
  const rgbOf = key => colors[key]?.rgb;
  const own =
    look ??
    windowLook(
      { color: { rgb: UNTINTED[context.scheme] } },
      { ...context, seeThrough: null }
    );
  const base = { ...own, surfaces: { ...own.surfaces } };
  const extra = {};
  const S = base.surfaces.window;
  const reads = (key, surfaces, req) =>
    has(key) && [surfaces].flat().every(on => meets(rgbOf(key), on, req));
  const solvedOn = (surface, req) => {
    const [, C, h] = base.lch;
    return solveInk(h, Math.min(C, 0.02), surface, req, sideFor(surface, req));
  };
  const inkFor = (key, surface, req, fallback) =>
    reads(key, surface, req) ? rgbOf(key) : fallback;

  if (reads("tab_background_text", S, R.body)) {
    base.strong = rgbOf("tab_background_text");
  }
  // A colour of the toolbar's that sits on the window unseen leaves the
  // clusters the wash solved for them, so they still stand apart.
  if (has("toolbar") && meets(rgbOf("toolbar"), S, R.line)) {
    base.cluster = { rgb: rgbOf("toolbar"), alpha: 1 };
  }
  const cluster = spanOfAll(base.stops.map(rgb => laidOver(rgb, base.cluster)));
  if (reads("toolbar_text", cluster, R.body)) {
    extra["--sval-cluster-ink"] = css(rgbOf("toolbar_text"));
  } else if (
    (base.cluster !== own.cluster || base.strong !== own.strong) &&
    !meets(base.strong, cluster, R.body)
  ) {
    extra["--sval-cluster-ink"] = css(solvedOn(cluster, R.body));
  }

  if (has("toolbar_field")) {
    base.field = rgbOf("toolbar_field");
    base.surfaces.field = solid(base.field);
    base.fieldInk = solvedOn(base.surfaces.field, R.body);
    base.fieldMuted = solvedOn(base.surfaces.field, R.muted);
  }
  const FS = base.surfaces.field;
  base.fieldInk = inkFor("toolbar_field_text", FS, R.body, base.fieldInk);

  if (reads("icons", [S, cluster, FS], NON_TEXT)) {
    extra["--sval-control-fill"] = css(rgbOf("icons"));
  }
  if (reads("toolbar_field_border_focus", S, NON_TEXT)) {
    base.focus = rgbOf("toolbar_field_border_focus");
  }

  const selected = rgbOf("tab_selected");
  if (selected && css(selected) !== css(base.tint)) {
    // Hovered, it steps a little further from the window, as Sval's own
    // selected row does.
    const [L, C, h] = toOklch(selected);
    base.selected = selected;
    base.selectedHover = quantize(
      oklch(L + (L >= base.lch[0] ? 0.03 : -0.03), C, h)
    );
    base.surfaces.selected = solid(base.selected);
    base.surfaces.selectedHover = solid(base.selectedHover);
  }
  const rows = [base.surfaces.selected, base.surfaces.selectedHover];
  if (reads("tab_text", rows, R.body)) {
    base.selectedInk = rgbOf("tab_text");
  } else if (
    (base.selected !== own.selected || base.strong !== own.strong) &&
    !rows.every(on => meets(base.strong, on, R.body))
  ) {
    base.selectedInk = solvedOn(
      spanOfAll([base.selected, base.selectedHover]),
      R.body
    );
  }

  if (reads("tab_line", S, NON_TEXT)) {
    extra["--sval-accent"] = css(rgbOf("tab_line"));
  }
  if (reads("toolbar_field_border", S, NON_TEXT)) {
    extra["--sval-pill-border"] = css(rgbOf("toolbar_field_border"));
  }
  for (const [key, name] of [
    ["button_background_hover", "--sval-wash"],
    ["button_background_active", "--sval-wash-strong"],
  ]) {
    // A wash that lands on the selected row's colour would hide which row
    // is selected.
    if (
      has(key) &&
      css(laidOver(base.tint, colors[key])) !== css(base.selected)
    ) {
      extra[name] = css(rgbOf(key), colors[key].alpha);
    }
  }

  // What floats is opaque (`sval-header.css`), so a popup takes the colour
  // whole. What a popup holds, the Launcher's rows and the system's own
  // controls among it, takes the scheme of the window's text, so a popup
  // whose text would sit on the other side keeps the window's popup colour.
  const popup =
    has("popup") && sideFor(solid(rgbOf("popup")), R.body) === base.side
      ? rgbOf("popup")
      : null;
  if (popup) {
    base.surfaces.popup = solid(popup);
    extra["--sval-popup-bg"] = css(popup);
    extra["--panel-background-color"] = css(popup);
    extra["--sval-popup-image"] = "none";
  }
  const P = base.surfaces.popup;
  const popupInk = inkFor(
    "popup_text",
    P,
    R.body,
    meets(base.strong, P, R.body) ? base.strong : solvedOn(P, R.body)
  );
  if (popup || has("popup_text") || base.strong !== own.strong) {
    extra["--panel-text-color"] = css(popupInk);
  }
  if (has("popup_border")) {
    extra["--panel-border-color"] = css(
      rgbOf("popup_border"),
      colors.popup_border.alpha
    );
  }
  // The address bar's text while it has the focus in its pill. Typed into
  // the Launcher, it is the Launcher's own, solved for the card.
  if (reads("toolbar_field_text_focus", FS, R.body)) {
    extra["--toolbar-field-text-color-focus"] = css(
      rgbOf("toolbar_field_text_focus")
    );
  }
  for (const [key, inkKey, name] of [
    ["popup_highlight", "popup_highlight_text", "--sval-popup-highlight"],
    [
      "toolbar_field_highlight",
      "toolbar_field_highlight_text",
      "--sval-field-highlight",
    ],
  ]) {
    if (!has(key)) {
      continue;
    }
    const H = solid(rgbOf(key));
    extra[name] = css(rgbOf(key));
    extra[`${name}-ink`] = css(inkFor(inkKey, H, R.body, solvedOn(H, R.body)));
  }
  if (reads("icons_attention", [S, P], NON_TEXT)) {
    extra["--sval-dl-accent"] = css(rgbOf("icons_attention"));
  }

  const changes = !!look || EXTENSION_LOOK_KEYS.some(has);
  return {
    look: changes ? { ...base, extra } : null,
    properties: extra,
  };
}

/**
 * A window look as the custom properties its document draws with
 * (`sval-panel.css`, window tint; `sval-header.css`; `sval-dialog.css`).
 *
 * @param {object} look {@link windowLook}'s answer.
 * @returns {{[name: string]: string}}
 */
export function windowProperties(look) {
  const k = 1 - look.transparency;
  // A fade's middle colour stands under its gradient, so the box it fills
  // is opaque wherever the gradient is (`nsLayoutUtils::GetFrameTransparency`
  // reads only the background colour).
  const under = (fill, rgb, alpha = 1) =>
    look.fade ? `${fill} ${alpha >= 1 ? css(rgb) : "transparent"}` : fill;
  const accent = look.accentParts?.[look.accentParts.length >> 1];
  return {
    "--sval-tint": css(look.tint),
    "--sval-tint-fill": under(look.fill, look.tint),
    ...(look.accent
      ? {
          "--sval-tint-accent": look.accent,
          "--sval-tint-accent-fill": under(
            look.accentFill,
            accent.rgb,
            accent.alpha
          ),
        }
      : {}),
    // A fade's gradients alone, laid over the colour of a surface that
    // stands for the window: its own, a popup's a step off it, and a
    // see-through popup's at the window's share.
    ...(look.fade
      ? {
          "--sval-tint-image": look.fill,
          "--sval-tint-popup-image": look.popupFill,
          ...(look.accent
            ? { "--sval-tint-accent-image": look.accentFill }
            : {}),
        }
      : {}),
    "--sval-tint-strong": css(look.strong),
    "--sval-tint-body": css(look.body),
    "--sval-tint-muted": css(look.muted),
    "--sval-tint-line": css(look.line),
    "--sval-tint-field": css(look.field, k),
    "--sval-tint-field-ink": css(look.fieldInk),
    "--sval-tint-field-muted": css(look.fieldMuted),
    "--sval-tint-secondary": css(look.secondary, k),
    "--sval-tint-secondary-ink": css(look.secondaryInk),
    "--sval-tint-focus": css(look.focus),
    "--sval-tint-selected": css(look.selected),
    "--sval-tint-selected-hover": css(look.selectedHover),
    "--sval-tint-switch-on": css(look.switchOn),
    "--sval-tint-cluster": css(look.cluster.rgb, look.cluster.alpha),
    "--sval-tint-l": String(+look.block.l.toFixed(4)),
    // A group's block lets through half of what the window does, so it reads
    // as tinted glass and keeps its colour; its text is solved on the solid
    // block.
    "--sval-tint-alpha": String(+(1 - look.transparency / 2).toFixed(4)),
    "--sval-surface-dark": look.block.surfaceDark ? "1" : "0",
    "--sval-block-dir": String(look.block.dir),
    ...(look.selectedInk
      ? { "--sval-tint-selected-ink": css(look.selectedInk) }
      : {}),
    ...look.extra,
  };
}

// ------------------------------------------------------------ groups

/**
 * A group colour's block and ink members (`sval-panel.css`, tree): a
 * preset's own, or for a custom `{h, c}` its hue, with `c` as the block's
 * chroma and its ink solved to 4.5:1 on Sval's light and dark windows.
 *
 * @param {string|object} color A preset or a group's custom colour.
 * @returns {{h: number, bh: number, bc: number, bd: number, bdd: number,
 *   bdir: number, base: string, invert: string}}
 */
export function groupMembers(color) {
  if (isPreset(color)) {
    const p = PRESET_TABLE[color];
    return {
      h: p.h,
      bh: p.bh ?? p.h,
      bc: p.bc,
      bd: p.bd,
      bdd: p.bdd ?? p.bd,
      bdir: p.bdir ?? 0,
      base: p.base,
      invert: p.invert,
    };
  }
  const { h, c } = color;
  const R = requirements(false);
  const inkC = Math.min(0.2, c * 1.5);
  return {
    h,
    bh: h,
    bc: c,
    bd: 0,
    bdd: 0,
    bdir: 0,
    base: css(solveInk(h, inkC, solid(hexToRgb("#eef2fc")), R.muted, "dark")),
    invert: css(
      solveInk(h, inkC, solid(hexToRgb("#0a1140")), R.muted, "light")
    ),
  };
}

// How far inside the edge of {@link groupBounds} a block stops.
const BOUND_MARGIN = 0.004;

// How a selected row deepens its block's chroma (`sval-panel.css`, tree).
const SELECTED_CHROMA = 1.3;

/**
 * The side a group's text is on in a window: the window's own, so a block
 * reads as part of the panel it sits in.
 *
 * @param {{surfaceDark: boolean}} on
 * @returns {"light"|"dark"}
 */
const blockSide = on => (on.surfaceDark ? "light" : "dark");

const boundsCache = new Map();

/**
 * How far a group's block may go on window `on`: the lightnesses on which
 * the purest ink of the window's side still meets the body target, at the
 * block's chroma at rest and selected. The block steps off its window as
 * `sval-panel.css`'s formula says, and stops at these, so its text always
 * reads.
 *
 * @param {string|object} color
 * @param {{l: number, surfaceDark: boolean, dir: number}} on
 * @param {boolean} more
 * @returns {{min: number, max: number}}
 */
export function groupBounds(color, on, more) {
  const key = `${colorKey(color)}|${on.surfaceDark}|${more}`;
  let bounds = boundsCache.get(key);
  if (bounds) {
    return bounds;
  }
  const m = groupMembers(color);
  const sd = on.surfaceDark ? 1 : 0;
  const c = m.bc * (0.85 + 0.15 * sd);
  const h = m.h + sd * (m.bh - m.h);
  const req = requirements(more).body;
  const light = blockSide(on) === "light";
  const ink = light ? WHITE : BLACK;
  const caps = groupChromaCaps(color);
  const ok = L =>
    [c, c * SELECTED_CHROMA].every(chroma =>
      meets(
        ink,
        solid(
          quantize(
            oklch(L, Math.min(chroma, caps.up * (1 - L), caps.down * L), h)
          )
        ),
        req
      )
    );
  // Light ink reads on everything below its bound, dark ink on everything
  // above it.
  let lo = 0;
  let hi = 1;
  for (let i = 0; i < 22; i++) {
    const mid = (lo + hi) / 2;
    if (ok(mid) === light) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  // A step inside the edge, so the colour as CSS rounds it still reads.
  bounds = light
    ? { min: 0.04, max: lo - BOUND_MARGIN }
    : { min: hi + BOUND_MARGIN, max: 1 };
  boundsCache.set(key, bounds);
  return bounds;
}

const capsCache = new Map();

/**
 * The chroma a group's block may take at lightness L, as two lines through
 * black and white that stay inside sRGB at the group's hues: at most
 * `down * L` and `up * (1 - L)`. Gecko clips a colour outside sRGB channel
 * by channel (`StyleAbsoluteColor::ToColor`), which drags a light block's
 * lightness back down, so the block never leaves sRGB and is drawn at the
 * lightness it asks for.
 *
 * @param {string|object} color
 * @returns {{up: number, down: number}}
 */
export function groupChromaCaps(color) {
  const key = colorKey(color);
  let caps = capsCache.get(key);
  if (caps) {
    return caps;
  }
  const m = groupMembers(color);
  caps = { up: Infinity, down: Infinity };
  for (const h of new Set([m.h, m.bh])) {
    // The lightness of the hue's most chroma splits the two lines' ranges.
    let cusp = 0.5;
    let most = 0;
    for (let L = 0.01; L < 1; L += 0.01) {
      const c = maxChroma(L, h);
      if (c > most) {
        most = c;
        cusp = L;
      }
    }
    for (let L = 0.005; L < 1; L += 0.005) {
      const c = maxChroma(L, h);
      if (L >= cusp) {
        caps.up = Math.min(caps.up, c / (1 - L));
      }
      if (L <= cusp) {
        caps.down = Math.min(caps.down, c / L);
      }
    }
  }
  caps = { up: round(caps.up, 3), down: round(caps.down, 3) };
  capsCache.set(key, caps);
  return caps;
}

// How far a selected row's block moves off the block at rest, and how
// near the window a moved block may come (`sval-panel.css`, tree).
const SELECTED_MOVE = 0.07;
const WINDOW_GAP = 0.04;

/**
 * A group's block as the panel draws it, on a window of lightness `l` and
 * side `surfaceDark` stepping `dir`: `sval-panel.css`'s `--sval-block`
 * formula, stopped at {@link groupBounds}, for a picker's swatch, for the
 * text solved on it and for tests. A hovered or selected row moves the
 * block at rest the way that stays inside the bounds and clear of the
 * window, as the stylesheet says.
 *
 * @param {string|object} color
 * @param {{l: number, surfaceDark: boolean, dir: number}} on
 * @param {number} [shift] 0 at rest, 0.5 hovered, 1 selected.
 * @param {object} [options]
 * @param {boolean} [options.more]
 * @param {boolean} [options.selected] With the selected row's chroma.
 * @returns {number[]}
 */
export function groupBlock(
  color,
  on,
  shift = 0,
  { more = false, selected = false } = {}
) {
  const m = groupMembers(color);
  const sd = on.surfaceDark ? 1 : 0;
  const kdir = m.bdir + (1 + m.bdir) * on.dir;
  const { min, max } = groupBounds(color, on, more);
  const lo = Math.max(min, 0.04);
  const clamp = L => Math.min(max, Math.max(lo, L));
  const step =
    (1 - sd) * (-0.075 + 0.6 * m.bd) +
    sd *
      kdir *
      (0.085 +
        m.bdd +
        Math.max(0, -m.bdir) * Math.max(0, -on.dir) * (-m.bd - m.bdd));
  const rest = clamp(on.l + step);
  const d = Math.sign(step) || 1;
  const fits = L => L >= lo && L <= max && Math.abs(L - on.l) >= WINDOW_GAP;
  let way = max - rest >= rest - lo ? 1 : -1;
  if (fits(rest + d * SELECTED_MOVE)) {
    way = d;
  } else if (fits(rest - d * SELECTED_MOVE)) {
    way = -d;
  }
  const L = clamp(rest + way * shift * SELECTED_MOVE);
  const caps = groupChromaCaps(color);
  const c = Math.min(
    m.bc * (0.85 + 0.15 * sd) * (selected ? SELECTED_CHROMA : 1),
    caps.up * (1 - L),
    caps.down * L
  );
  return oklch(L, c, m.h + sd * (m.bh - m.h));
}

const groupInkCache = new Map();

/**
 * The text drawn on a group's block, on the window's side, solved over the
 * steps the block takes on window `on`, from rest to a selected row
 * (`sval-panel.css`, tree, `--sval-shift`): `text` meets the
 * body target, `muted` the muted one.
 *
 * @param {string|object} color
 * @param {{l: number, surfaceDark: boolean, dir: number}} on
 * @param {boolean} more
 * @returns {{text: string, muted: string}}
 */
export function groupInk(color, on, more) {
  if (hasOwnLightness(color)) {
    const { text, muted } = ownBlock(color, more);
    return { text, muted };
  }
  const key = `${colorKey(color)}|${on.l}|${on.surfaceDark}|${on.dir}|${more}`;
  let ink = groupInkCache.get(key);
  if (ink) {
    return ink;
  }
  const R = requirements(more);
  const steps = [
    groupBlock(color, on, 0, { more }),
    groupBlock(color, on, 0.5, { more }),
    groupBlock(color, on, 1, { more, selected: true }),
  ].sort((a, b) => lum(a) - lum(b));
  // WCAG and APCA weigh the channels apart, so the steps' darkest and
  // lightest under one need not be those under the other.
  const ws = steps.map(lum);
  const as = steps.map(apcaY);
  const S = {
    w: [Math.min(...ws), Math.max(...ws)],
    a: [Math.min(...as), Math.max(...as)],
  };
  const [, C, h] = toOklch(steps[0]);
  const side = blockSide(on);
  ink = {
    text: css(solveInk(h, Math.min(C, 0.02), S, R.body, side)),
    muted: css(solveInk(h, Math.min(C, 0.05), S, R.muted, side)),
  };
  groupInkCache.set(key, ink);
  return ink;
}

// How far a block of its own lightness steps away from its text while
// hovered and while its row is selected (`sval-panel.css`, tree).
const OWN_STEP = { hover: 0.03, selected: 0.065 };

/**
 * A colour in OKLab.
 *
 * @param {number[]} rgb Gamma sRGB.
 * @returns {number[]} `[L, a, b]`.
 */
function oklabOf(rgb) {
  const [L, C, h] = toOklch(rgb);
  return [L, C * Math.cos(h * DEG), C * Math.sin(h * DEG)];
}

/**
 * What a gradient between `stops` shows, interpolated in OKLab as
 * `linear-gradient(in oklab, ...)` draws it, at five places along it, as
 * CSS draws each.
 *
 * @param {number[][]} stops One colour, or the two ends.
 * @returns {number[][]}
 */
function gradientSamples(stops) {
  if (stops.length < 2) {
    return stops;
  }
  const [a, b] = stops.map(oklabOf);
  return [0, 0.25, 0.5, 0.75, 1].map(t => {
    const [L, A, B] = a.map((v, i) => v + (b[i] - v) * t);
    return quantize(
      oklchToLin(L, Math.hypot(A, B), (Math.atan2(B, A) / DEG + 360) % 360).map(
        gam
      )
    );
  });
}

/**
 * The span of every colour in `list`, for the solver.
 *
 * @param {number[][]} list
 * @returns {{w: number[], a: number[]}}
 */
function spanOfAll(list) {
  const ws = list.map(lum);
  const as = list.map(apcaY);
  return {
    w: [Math.min(...ws), Math.max(...ws)],
    a: [Math.min(...as), Math.max(...as)],
  };
}

/**
 * A group colour of its own lightness as a CSS background: the colour, or
 * the gradient from its start to its `to` ({@link fadeOf}).
 *
 * @param {number[][]} stops
 * @param {number} [a] The angle the gradient starts from.
 * @returns {string}
 */
function ownFill(stops, a) {
  return fadeOf(
    stops.map(s => css(s)),
    a
  );
}

/**
 * CSS colours as one CSS background: the colour, or the gradient through
 * them. With no angle it runs from the top of the inline start to the
 * bottom of the inline end (`--sval-inline-end`, which a right-to-left
 * document sets to `left`). With one it starts on the side the angle
 * points to from the box's centre, clockwise from up, and runs straight
 * across to the opposite side. A group's block and a Workspace's window
 * run the same way.
 *
 * @param {string[]} colors
 * @param {number} [a] The angle the gradient starts from.
 * @returns {string}
 */
export function fadeOf(colors, a) {
  if (colors.length < 2) {
    return colors[0];
  }
  const way =
    a === undefined
      ? "to bottom var(--sval-inline-end, right)"
      : `${(a + 180) % 360}deg`;
  return `linear-gradient(in oklab ${way}, ${colors.join(", ")})`;
}

/**
 * What a look paints on the window's root, which alone carries a tinted
 * window's colour (`sval-panel.css`, window tint), as {@link
 * windowProperties} lays it there. `colors` are its gradient's, or its one
 * colour; `color` is the root's colour, under the gradient where there is
 * one. Null for an untinted window.
 *
 * @param {?object} look {@link windowLook}'s answer.
 * @returns {?{colors: string[], angle: (number|undefined), color: string}}
 */
function rootPaintOf(look) {
  if (look?.accent) {
    if (!look.fade) {
      return { colors: [look.accent], angle: undefined, color: look.accent };
    }
    const mid = look.accentParts[look.accentParts.length >> 1];
    return {
      colors: look.colors.accent,
      angle: look.angle,
      color: mid.alpha >= 1 ? css(mid.rgb) : "transparent",
    };
  }
  if (look?.fade) {
    return {
      colors: look.colors.fill,
      angle: look.angle,
      color: css(look.tint),
    };
  }
  if (look) {
    return { colors: [look.fill], angle: undefined, color: look.fill };
  }
  return null;
}

/**
 * The root's paint part way from one look to another, as `share` says,
 * which at either end is the paint the look itself lays
 * ({@link rootPaintOf}). One colour passes to another as a mix of the two,
 * and a gradient to one at the same angle as a mix of the colours at the
 * same places along each. Otherwise each look's paint is laid, one going
 * as the other comes. `share` is a CSS percentage, as a `var()` an
 * animation moves. Null where either window is untinted.
 *
 * @param {?object} from {@link windowLook}'s answer for the window left.
 * @param {?object} to The same for the window gone to.
 * @param {string} share How far from `from` to `to`, as CSS.
 * @returns {?{image: string, color: string}}
 */
export function blendedRoot(from, to, share) {
  const a = rootPaintOf(from);
  const b = rootPaintOf(to);
  if (!a || !b) {
    return null;
  }
  const mix = (x, y, at) => `color-mix(in oklab, ${x}, ${y} ${at})`;
  const color = mix(a.color, b.color, share);
  const aFades = a.colors.length > 1;
  const bFades = b.colors.length > 1;
  if (!aFades && !bFades) {
    return { image: "none", color };
  }
  if (aFades && bFades && a.angle === b.angle) {
    const at = (colors, t) => {
      const place = t * (colors.length - 1);
      const i = Math.floor(place);
      const f = place - i;
      if (f < 1e-6 || i + 1 >= colors.length) {
        return colors[Math.min(i, colors.length - 1)];
      }
      return mix(colors[i], colors[i + 1], `${round(f * 100, 2)}%`);
    };
    const count = Math.max(a.colors.length, b.colors.length);
    const stops = [];
    for (let i = 0; i < count; i++) {
      const t = i / (count - 1);
      stops.push(mix(at(a.colors, t), at(b.colors, t), share));
    }
    return { image: fadeOf(stops, a.angle), color };
  }
  // A layer that fades out by `going`: each colour mixed toward clear.
  const faded = (paint, going) =>
    fadeOf(
      paint.colors.map(c => mix(c, "transparent", going)),
      paint.angle
    );
  const layers = [];
  if (bFades) {
    layers.push(faded(b, `calc(100% - ${share})`));
  }
  if (aFades) {
    layers.push(faded(a, share));
  }
  return { image: layers.join(", "), color };
}

/**
 * {@link fadeOf}'s gradient, with one colour as two stops alike, so it is
 * an image whatever the colour.
 *
 * @param {string[]} colors
 * @param {number} [a]
 * @returns {string}
 */
function imageOf(colors, a) {
  return fadeOf(colors.length < 2 ? [colors[0], colors[0]] : colors, a);
}

/**
 * The colour of hue `h` and chroma `c` nearest lightness `L` on which light
 * or dark text meets `req`, as CSS draws it: rounding to 8 bits a channel
 * can tip a colour at the edge of the target off it.
 *
 * @param {number} L
 * @param {number} h
 * @param {number} c
 * @param {{w: number, lc: number}} req
 * @returns {number[]}
 */
function readableNear(L, h, c, req) {
  const at = l => quantize(oklch(l, c, h));
  for (let d = 0; d <= 1; d += 0.005) {
    for (const l of [L - d, L + d]) {
      if (l >= 0 && l <= 1 && anySide(solid(at(l)), req)) {
        return at(l);
      }
    }
  }
  return at(L);
}

const ownCache = new Map();

/**
 * A group's block of its own lightness ({@link hasOwnLightness}), drawn the
 * same on every window, and the text on it.
 *
 * Hover and a selected row step its lightness away from its text, and a
 * selected row deepens its chroma, as a preset's block does; a step that
 * would leave 0..1 goes toward the text instead. Its text takes the side
 * whose purest ink meets the body target over everything the block shows:
 * each end, the gradient between, at rest, hovered and selected. Where
 * neither side does, the block is `backed`: its text and the marks drawn in
 * it sit on a solid backing, the start colour at the nearest lightness body
 * text meets its target on, with the text solved there.
 *
 * @param {{h: number, c: number, l: number, to?: object}} color
 * @param {boolean} more
 * @returns {{side: string, backed: boolean, rest: string, hover: string,
 *   selected: string, text: string, muted: string, mark: string,
 *   backing: string|null, face: number[], l: number}} The fills as CSS
 *   backgrounds; `mark` the rail's and folder's ink; `face` the one colour
 *   that stands for the block where only one can, such as a dialog's card;
 *   `l` the lightness a group nested in it steps from; `states` each
 *   fill's colours, which an angle lays.
 */
export function ownBlock(color, more) {
  const key = `${colorKey(color)}|${more}`;
  let block = ownCache.get(key);
  if (block) {
    return block;
  }
  // The angle changes no colour the block shows ({@link windowLook}), so
  // a turned block is the block with its fills laid at the angle.
  if (color.a !== undefined) {
    const plain = { ...color };
    delete plain.a;
    const base = ownBlock(plain, more);
    block = {
      ...base,
      rest: ownFill(base.states.rest, color.a),
      hover: ownFill(base.states.hover, color.a),
      selected: ownFill(base.states.selected, color.a),
    };
    ownCache.set(key, block);
    return block;
  }
  const R = requirements(more);
  const ends = color.to ? [color, color.to] : [color];
  const shown = (side, step, scale) =>
    ends.map(({ h, c, l }) => {
      const away = side === "dark" ? 1 : -1;
      let L = l + away * step;
      if (L < 0 || L > 1) {
        L = l - away * step;
      }
      return quantize(oklch(L, c * scale, h));
    });
  const tried = ["dark", "light"].map(side => {
    const states = {
      rest: shown(side, 0, 1),
      hover: shown(side, OWN_STEP.hover, 1),
      selected: shown(side, OWN_STEP.selected, SELECTED_CHROMA),
    };
    const S = spanOfAll(Object.values(states).flatMap(gradientSamples));
    const ink = side === "light" ? WHITE : BLACK;
    return { side, states, S, ok: meets(ink, S, R.body) };
  });
  const [dark, light] = tried;
  let pick;
  if (dark.ok !== light.ok) {
    pick = dark.ok ? dark : light;
  } else {
    pick =
      scoreOf(WHITE, light.S).lc >= scoreOf(BLACK, dark.S).lc ? light : dark;
  }
  const { h, c } = color;
  const markC = Math.min(0.2, c * 1.5);
  let backing = null;
  let S = pick.S;
  let side = pick.side;
  if (!pick.ok) {
    backing = readableNear(color.l, h, c, R.body);
    S = solid(backing);
    side = sideFor(S, R.body);
  }
  const restLs = pick.states.rest.map(rgb => toOklch(rgb)[0]);
  block = {
    side: pick.side,
    backed: !pick.ok,
    states: pick.states,
    rest: ownFill(pick.states.rest),
    hover: ownFill(pick.states.hover),
    selected: ownFill(pick.states.selected),
    text: css(solveInk(h, Math.min(c, 0.02), S, R.body, side)),
    muted: css(solveInk(h, Math.min(c, 0.05), S, R.muted, side)),
    mark: css(solveInk(h, markC, S, R.line, side)),
    backing: backing && css(backing),
    face: backing ?? pick.states.rest[0],
    l: restLs.reduce((a, b) => a + b, 0) / restLs.length,
  };
  ownCache.set(key, block);
  return block;
}

/**
 * The window a group nested `level` cards deep in a block of its own
 * lightness sits on, as {@link groupBlock} takes one: the block's lightness
 * and its text's side, a plain step further for each card between.
 *
 * @param {object} color A group colour of its own lightness.
 * @param {boolean} more
 * @param {number} [level] 1 for a card drawn on the block itself.
 * @returns {{l: number, surfaceDark: boolean, dir: number}}
 */
export function ownSurface(color, more, level = 1) {
  const { l, side } = ownBlock(color, more);
  const surfaceDark = side === "light";
  // A dark window too light for its blocks to step lighter under light
  // text steps them darker, as `windowLook` sets it.
  const dir = surfaceDark && l > 0.42 ? -1 : 1;
  const step = surfaceDark ? dir * 0.085 : -0.075;
  return {
    l: round(Math.min(1, Math.max(0, l + (level - 1) * step)), 4),
    surfaceDark,
    dir,
  };
}

/**
 * A group's custom colour that starts from `color`, as its block shows on
 * window `on`: a colour of its own lightness as it is, and any other at
 * the lightness, hue and chroma its block shows. No colour starts from a
 * grey at hue `hue`.
 *
 * @param {string|object|null} color A filtered group colour.
 * @param {{l: number, surfaceDark: boolean, dir: number}} on
 * @param {boolean} more
 * @param {number} [hue]
 * @returns {{h: number, c: number, l: number, to?: object}}
 */
export function groupCustomFrom(color, on, more, hue = 262) {
  if (hasOwnLightness(color)) {
    const { h, c, l, to, a } = color;
    if (!to) {
      return { h, c, l };
    }
    return a === undefined
      ? { h, c, l, to: { ...to } }
      : { h, c, l, to: { ...to }, a };
  }
  const from = (color && typeof color === "object" ? color.h : null) ?? hue;
  const block = groupBlock(color ?? { h: from, c: 0 }, on, 0, { more });
  const [L, C, H] = toOklch(block);
  return {
    h: round((C < 0.004 ? from : H) % 360, 1) % 360,
    c: round(Math.min(C, CHROMA_MAX), 3),
    l: round(L, 3),
  };
}

// How far round the wheel from Start's hue an added End's hue starts, in
// degrees either way, so the two ends read as two colours.
const END_HUE_GAP = 60;

// A Start this close to grey shows the same at every hue, so an added End
// takes `END_CHROMA` to differ from it.
const GREY_CHROMA = 0.04;
const END_CHROMA = 0.12;

/**
 * The end colour a group's gradient takes when it is added to `start`: a
 * hue at least `END_HUE_GAP` degrees round the wheel from its own, at its
 * lightness, and at its chroma, or `END_CHROMA` for a grey, or the most
 * the sRGB gamut holds at that hue and lightness when that is less.
 *
 * @param {{h: number, c: number, l: number}} start
 * @param {number} draw In [0, 1): where in the arc it may take the hue
 *   falls.
 * @returns {{h: number, c: number, l: number}}
 */
export function gradientEnd({ h, c, l }, draw) {
  const arc = 360 - 2 * END_HUE_GAP;
  const hue = round((h + END_HUE_GAP + draw * arc) % 360, 1) % 360;
  const chroma = c < GREY_CHROMA ? END_CHROMA : c;
  return { h: hue, c: round(Math.min(chroma, maxChroma(l, hue)), 3), l };
}

/**
 * What an untinted window's group blocks step from, in each appearance:
 * Sval's navy and the light window's blue white (`sval-panel.css`).
 *
 * @param {"dark"|"light"} scheme
 * @returns {{l: number, surfaceDark: boolean, dir: number}}
 */
export function untintedSurface(scheme) {
  return scheme === "dark"
    ? { l: 0.215, surfaceDark: true, dir: 1 }
    : { l: 0.962, surfaceDark: false, dir: 1 };
}

/**
 * A group colour as the custom properties `SvalPanel.applyAccent` sets,
 * under `prefix`.
 *
 * @param {string|object} color
 * @param {string} prefix
 * @returns {{[name: string]: string}}
 */
export function groupProperties(color, prefix) {
  const m = groupMembers(color);
  const caps = groupChromaCaps(color);
  return {
    [prefix]: m.base,
    [`${prefix}-invert`]: m.invert,
    [`${prefix}-h`]: String(m.h),
    [`${prefix}-bh`]: String(m.bh),
    [`${prefix}-bc`]: String(m.bc),
    [`${prefix}-bd`]: String(m.bd),
    [`${prefix}-bdd`]: String(m.bdd),
    [`${prefix}-bdir`]: String(m.bdir),
    [`${prefix}-cup`]: String(caps.up),
    [`${prefix}-cdown`]: String(caps.down),
  };
}

/**
 * A group's {@link groupBounds} on window `on`, as the custom properties
 * `SvalPanel.applyAccent` sets under `prefix`.
 *
 * @param {string|object} color
 * @param {{l: number, surfaceDark: boolean, dir: number}} on
 * @param {boolean} more
 * @param {string} prefix
 * @returns {{[name: string]: string}}
 */
export function groupBoundProperties(color, on, more, prefix) {
  const { min, max } = groupBounds(color, on, more);
  return {
    [`${prefix}-lmin`]: String(round(min, 4)),
    [`${prefix}-lmax`]: String(round(max, 4)),
  };
}

const chipCache = new Map();

/**
 * A colour as a chip or swatch that stands for its Workspace or group, such
 * as the Launcher's and Ctrl+Tab's: the fill a Workspace's window has, a
 * group's block of its own lightness as one colour, its start or its
 * backing ({@link ownBlock}'s `face`), or for a
 * group's custom hue and chroma a fill as deep or pale as the presets'
 * windows, with the text solved on it. A Workspace whose colour runs to a
 * second one has its window's gradient, with the text solved over all of
 * it.
 *
 * @param {string|object} color A filtered Workspace or group colour.
 * @param {object} context
 * @param {"dark"|"light"} context.scheme
 * @param {boolean} [context.more]
 * @returns {{fill: string, image: string|null, ink: string}} `fill` and
 *   `ink` CSS colours, `fill` a gradient's middle, and `image` the
 *   gradient, or null for one colour.
 */
export function chipOf(color, { scheme, more = false }) {
  const key = `${colorKey(color)}|${color?.h ?? ""}|${color?.c ?? ""}|${scheme}|${more}`;
  let chip = chipCache.get(key);
  if (chip) {
    return chip;
  }
  let shown;
  if (hasOwnLightness(color)) {
    shown = [ownBlock(color, more).face];
  } else if (isPreset(color) || "l" in color) {
    shown = gradientSamples(windowTints(color, scheme, more).map(quantize));
  } else {
    const L = scheme === "dark" ? 0.34 : 0.92;
    shown = [oklch(clampL(L, color.h, color.c, more), color.c, color.h)];
  }
  const fill = shown[shown.length >> 1];
  const R = requirements(more);
  const S = spanOfAll(shown);
  const [, C, h] = toOklch(fill);
  chip = {
    fill: css(fill),
    image:
      shown.length > 1
        ? fadeOf(
            shown.map(rgb => css(rgb)),
            color.a
          )
        : null,
    ink: css(
      solveInk(
        h,
        Math.min(C, 0.05),
        S,
        R.body,
        sideFor(solid(shown[0]), R.body)
      )
    ),
  };
  chipCache.set(key, chip);
  return chip;
}

/**
 * A colour as a mark on any surface, such as a dot or a tile beside a name:
 * its ink on a light surface and on a dark one, picked by the element's
 * `color-scheme`.
 *
 * @param {string|object} color A filtered Workspace or group colour.
 * @returns {string} a CSS colour.
 */
export function markOf(color) {
  const { base, invert } = groupMembers(color);
  return `light-dark(${base}, ${invert})`;
}

/**
 * The colour a choice shows as a dot or swatch: a Workspace's window, or a
 * group's block on the window given, a gradient for a group whose colour
 * runs to a second one.
 *
 * @param {string|object} color
 * @param {"workspace"|"group"} kind
 * @param {object} context
 * @param {"dark"|"light"} context.scheme
 * @param {boolean} [context.more]
 * @param {{l: number, surfaceDark: boolean, dir: number}} [context.on] The
 *   window a group's block sits on; the untinted one when absent.
 * @returns {string} a CSS colour, or a CSS gradient.
 */
export function swatchOf(color, kind, { scheme, more = false, on }) {
  if (kind === "workspace") {
    const tints = windowTints(color, scheme, more).map(quantize);
    return fadeOf(
      gradientSamples(tints).map(rgb => css(rgb)),
      color?.a
    );
  }
  if (hasOwnLightness(color)) {
    return ownBlock(color, more).rest;
  }
  return css(groupBlock(color, on ?? untintedSurface(scheme), 0, { more }));
}

/**
 * A custom colour as it looks in `scheme`, to start editing from: a preset
 * or a custom colour picked in the other appearance is taken as it looks
 * now, and no colour as Sval's own window looks. A colour's end comes
 * along as its window shows it ({@link windowTints}).
 *
 * @param {string|object|null} color
 * @param {"dark"|"light"} scheme
 * @param {boolean} more
 * @returns {{h: number, c: number, l: number, mode: string, to?: object}}
 */
export function customFrom(color, scheme, more) {
  if (color && typeof color === "object" && color.mode === scheme) {
    return color.to ? { ...color, to: { ...color.to } } : { ...color };
  }
  const [start, end] = windowTints(color, scheme, more);
  const lch = (rgb, from) => {
    const [L, C, h] = toOklch(rgb);
    const hue = C < 0.004 && from ? from.h : h;
    return { h: round(hue % 360, 1) % 360, c: round(C, 3), l: round(L, 3) };
  };
  const object = color && typeof color === "object" ? color : null;
  const custom = { ...lch(start, object), mode: scheme };
  if (!end) {
    return custom;
  }
  const faded = { ...custom, to: lch(end, object.to) };
  return object.a === undefined ? faded : { ...faded, a: object.a };
}

/**
 * @param {number} v
 * @param {number} digits
 * @returns {number}
 */
export function round(v, digits) {
  const f = 10 ** digits;
  return Math.round(v * f) / f;
}

/** For tests: the targets' check, over a span or a solid colour. */
export const testing = {
  meets: (ink, surface, req) =>
    meets(ink, Array.isArray(surface) ? solid(surface) : surface, req),
  anySide: (surface, req) =>
    anySide(Array.isArray(surface) ? solid(surface) : surface, req),
  materialMid: MATERIAL_MID,
  pillOf,
  presetTints: PRESET_TINTS,
};

/** The module as one object, for `ChromeUtils.defineESModuleGetters`. */
export const SvalColor = Object.freeze({
  PRESETS,
  PRESET_LABELS,
  CHROMA_MAX,
  allowedLs,
  bands,
  chipOf,
  clampL,
  colorKey,
  colorName,
  colorNameInSentence,
  colorOf,
  contrast,
  css,
  customFrom,
  fillOver,
  gradientEnd,
  groupBlock,
  groupBoundProperties,
  groupBounds,
  groupCustomFrom,
  groupInk,
  groupMembers,
  groupChromaCaps,
  groupProperties,
  hasOwnLightness,
  isDarkSurface,
  isPreset,
  markOf,
  maxChroma,
  maxTransparency,
  DEFAULT_TRANSPARENCY,
  transparencyOf,
  seeThroughMaterial,
  nearestIndex,
  nearestPreset,
  oklch,
  ownBlock,
  ownSurface,
  presetVersion,
  requirements,
  round,
  sameColor,
  surfaceLook,
  swatchOf,
  toOklch,
  untintedSurface,
  windowLook,
  extensionLook,
  EXTENSION_LOOK_KEYS,
  windowProperties,
  blendedRoot,
  windowTint,
  windowTints,
  bandOf,
  turnedOnly,
  workspaceEnd,
  endInBand,
  fadeOf,
});
