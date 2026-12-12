/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Every glyph on the toolbar draws whole: in the row, in » and in the
 * Workspace panel, no button's image box or any box around it cuts into the
 * SVG it draws, its strokes included.
 */

/* import-globals-from sval_header_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_header_helpers.js",
  this
);

const ARTICLE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_reader_article.html";
const PINS_PREF = "browser.sval.toolbar.pins";
const ICONS =
  ":is(#sval-toolbar, #sval-toolbar-records, #sval-overflow-list) :is(.toolbarbutton-icon, .urlbar-icon)";

/** @type {Map<string, Promise<?{x: number, y: number, w: number, h: number, box: number[]}>>} */
const drawn = new Map();

/**
 * Where an SVG's strokes and fills reach, in its viewBox's units, from a
 * copy laid out in the window.
 *
 * @param {string} url
 * @returns {Promise<?{x: number, y: number, w: number, h: number, box: number[]}>}
 *   The reach and the viewBox, or null for an image that is no SVG.
 */
function reachOf(url) {
  if (!drawn.has(url)) {
    drawn.set(
      url,
      (async () => {
        if (!url.endsWith(".svg")) {
          return null;
        }
        const text = await (await fetch(url)).text();
        const parsed = new DOMParser().parseFromString(text, "image/svg+xml");
        const svg = document.importNode(parsed.documentElement, true);
        const box = svg
          .getAttribute("viewBox")
          .split(/[\s,]+/)
          .map(Number);
        svg.setAttribute("width", box[2]);
        svg.setAttribute("height", box[3]);
        svg.style.cssText =
          "position: fixed; left: 0; top: 0; visibility: hidden";
        document.documentElement.append(svg);
        let reach = null;
        for (const shape of svg.querySelectorAll(
          "path, circle, rect, line, polyline, polygon, ellipse"
        )) {
          const b = shape.getBBox();
          const stroke =
            getComputedStyle(shape).stroke === "none"
              ? 0
              : parseFloat(getComputedStyle(shape).strokeWidth) / 2;
          const r = {
            left: b.x - stroke,
            top: b.y - stroke,
            right: b.x + b.width + stroke,
            bottom: b.y + b.height + stroke,
          };
          reach = reach
            ? {
                left: Math.min(reach.left, r.left),
                top: Math.min(reach.top, r.top),
                right: Math.max(reach.right, r.right),
                bottom: Math.max(reach.bottom, r.bottom),
              }
            : r;
        }
        svg.remove();
        return reach && { ...reach, box };
      })()
    );
  }
  return drawn.get(url);
}

/**
 * The corners of `glyph`'s reach as `img` draws it, in the window.
 *
 * @param {Element} img
 * @param {object} reach
 * @returns {number[][]}
 */
function cornersOf(img, reach) {
  const style = getComputedStyle(img);
  const rect = img.getBoundingClientRect();
  const left =
    rect.left +
    parseFloat(style.borderLeftWidth) +
    parseFloat(style.paddingLeft);
  const top =
    rect.top + parseFloat(style.borderTopWidth) + parseFloat(style.paddingTop);
  const width =
    rect.right -
    parseFloat(style.borderRightWidth) -
    parseFloat(style.paddingRight) -
    left;
  const height =
    rect.bottom -
    parseFloat(style.borderBottomWidth) -
    parseFloat(style.paddingBottom) -
    top;
  const [vx, vy, vw, vh] = reach.box;
  // `preserveAspectRatio`'s default: the viewBox whole, centred.
  const scale = Math.min(width / vw, height / vh);
  const ox = left + (width - vw * scale) / 2;
  const oy = top + (height - vh * scale) / 2;
  const x = v => ox + (v - vx) * scale;
  const y = v => oy + (v - vy) * scale;
  return [
    [x(reach.left), y(reach.top)],
    [x(reach.right), y(reach.top)],
    [x(reach.left), y(reach.bottom)],
    [x(reach.right), y(reach.bottom)],
  ];
}

/**
 * The box `el` clips what it draws to, with its corners' radius, or null
 * where it draws past its edges.
 *
 * @param {Element} el
 * @returns {?{left: number, top: number, right: number, bottom: number, r: number}}
 */
function clipOf(el) {
  const style = getComputedStyle(el);
  if (style.overflowX === "visible" && style.overflowY === "visible") {
    return null;
  }
  const rect = el.getBoundingClientRect();
  // A radius past half the box is drawn as half of it.
  const outer = Math.min(
    parseFloat(style.borderTopLeftRadius) || 0,
    rect.width / 2,
    rect.height / 2
  );
  const border = parseFloat(style.borderTopWidth);
  const padding = parseFloat(style.paddingTop);
  // An image clips to its content box unless its clip margin says otherwise;
  // any other box clips to its padding box (css-overflow-4).
  const content =
    el.localName === "image" && /content-box/.test(style.overflowClipMargin);
  const inset = border + (content ? padding : 0);
  return {
    left: rect.left + inset,
    top: rect.top + inset,
    right: rect.right - inset,
    bottom: rect.bottom - inset,
    r: Math.max(0, outer - inset),
  };
}

/**
 * @param {{left: number, top: number, right: number, bottom: number, r: number}} clip
 * @param {number[]} point
 * @returns {boolean} Whether `point` lies inside `clip`'s rounded box.
 */
function inside(clip, [px, py]) {
  const slack = 0.01;
  if (
    px < clip.left - slack ||
    px > clip.right + slack ||
    py < clip.top - slack ||
    py > clip.bottom + slack
  ) {
    return false;
  }
  const cx = Math.min(Math.max(px, clip.left + clip.r), clip.right - clip.r);
  const cy = Math.min(Math.max(py, clip.top + clip.r), clip.bottom - clip.r);
  return Math.hypot(px - cx, py - cy) <= clip.r + slack;
}

/**
 * Checks every glyph shown on the toolbar draws whole.
 *
 * @param {string} where
 * @returns {Promise<number>} How many glyphs were checked.
 */
async function checkGlyphs(where) {
  let checked = 0;
  for (const img of document.querySelectorAll(ICONS)) {
    if (!img.checkVisibility({ visibilityProperty: true })) {
      continue;
    }
    const url = /url\("(.*)"\)/.exec(getComputedStyle(img).listStyleImage)?.[1];
    const reach = url && (await reachOf(url));
    if (!reach) {
      continue;
    }
    const name = `${where}: ${img.parentNode.id || img.parentNode.className}`;
    const corners = cornersOf(img, reach);
    for (
      let el = img;
      el && el !== document.documentElement;
      el = el.parentElement
    ) {
      const clip = clipOf(el);
      if (clip && !corners.every(point => inside(clip, point))) {
        Assert.ok(
          false,
          `${name}: ${el === img ? "its image" : el.id || el.className} cuts its glyph`
        );
      }
    }
    checked++;
  }
  return checked;
}

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    set: [[PINS_PREF, JSON.stringify(["javascript", "snip"])]],
  });
});

add_task(async function every_glyph_draws_whole_in_the_row() {
  const tab = await openPage(ARTICLE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await TestUtils.waitForCondition(
    () => document.getElementById("reader-mode-button").checkVisibility(),
    "the reader button on an article"
  );
  await toolbarFitted(window);
  Assert.greater(await checkGlyphs("row"), 8, "the row's glyphs checked");
});

add_task(async function every_glyph_draws_whole_in_overflow() {
  const tab = await openPage(ARTICLE);
  const width = window.outerWidth;
  atTaskEnd(async () => {
    // The window stands still at its old size until the window manager
    // applies a resize, so the wait reads the size itself.
    window.resizeTo(width, window.outerHeight);
    await TestUtils.waitForCondition(
      () => lengthsMatch(window.outerWidth, width),
      "the window widening back"
    );
    await windowStill(window);
    await toolbarFitted(window);
    BrowserTestUtils.removeTab(tab);
  });
  await TestUtils.waitForCondition(
    () => document.getElementById("reader-mode-button").checkVisibility(),
    "the reader button on an article"
  );
  await resizeWindow(window, 560, window.outerHeight);
  await toolbarFitted(window);
  Assert.ok(
    hasLeft(window, "reader-mode-button"),
    "Reader View has left for »"
  );
  await openOverflow(window);
  Assert.greater(await checkGlyphs("»"), 3, "»'s glyphs checked");
});

add_task(async function every_glyph_draws_whole_in_the_panel() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.toolbar.inPanel", true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const tab = await openPage(ARTICLE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await toolbarFitted(window);
  Assert.greater(await checkGlyphs("panel"), 8, "the panel's glyphs checked");
});
