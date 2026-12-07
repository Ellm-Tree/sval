/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Workspace panel and Firefox's sidebar sliding in and out beside the
 * page (`sval-header.css`, panel slide).
 *
 * Every frame of a slide is a transform, which the compositor runs without
 * the main thread: a clip or a size that changed each frame would have the
 * page redrawn each frame. The page is laid out at its new width once, part
 * of the way through, since a page lays itself out again at each resize and
 * one that does so in steps shows each step.
 *
 * A page is drawn from its left edge. A box on its left moves the page along
 * with it (`push`). Beside a box on its right the page stands still, and the
 * content area's right edge moves with the box (`edge`), so nothing of the
 * page is ever under the box. Either way the page's viewport stretches and
 * shrinks on its right, where a fill and a cover in the page's own color
 * stand in for the page while it is at one width and shown at another
 * (`viewport`).
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
});

/**
 * How far through a slide, as a share of its length, the page takes its new
 * width: early enough that it has painted at that width by the time the
 * slide ends.
 */
const RESIZE_SHARE = 0.35;

/** How long a slide waits for the page's color, in ms. */
const COLOR_WAIT_MS = 50;

/** How long the fill waits for the page to paint at its new size, in ms. */
const REPAINT_WAIT_MS = 300;

const FILL_ID = "sval-viewport-fill";

const HTML_NS = "http://www.w3.org/1999/xhtml";

/**
 * Per element, the signal of the slide under way, aborted when the slide
 * ends or a later one reverses it.
 *
 * @type {WeakMap<Element, AbortController>}
 */
const slideEnds = new WeakMap();

/**
 * Per element, where a slide still waiting for the page's color is sending
 * it: true for shown.
 *
 * @type {WeakMap<Element, boolean>}
 */
const waiting = new WeakMap();

/** The last color each page was seen to show along its right edge. */
const pageColors = new WeakMap();

/**
 * The field each page's root was last seen to paint over its viewport
 * (`fieldOf`, `SvalPageCanvasChild`), for the pages that paint one.
 */
const pageFields = new WeakMap();

/** The home page's starfield, and its own size, which it covers the page at. */
const STARFIELD =
  "chrome://browser/content/sval/home/starfield-stars-only-1920x1080.svg";
const STARS_W = 1920;
const STARS_H = 1080;

/** Per tab box, the viewport state the latest change set. */
const viewportRuns = new WeakMap();

/**
 * Whether `el` moves when it slides: false where motion is reduced, which
 * `sval-header.css` answers by giving it no transition.
 *
 * @param {Element} el
 * @returns {boolean}
 */
export function slides(el) {
  return !!parseFloat(
    el.documentGlobal.getComputedStyle(el).transitionDuration
  );
}

/**
 * Slides the panel or the sidebar in or out beside the page, as Firefox's
 * own sidebar does (`SidebarController._animateSidebarContainer`). The box
 * is lifted out of the layout for the slide and put back once it is shown.
 * Its width is measured as it goes, because a person may have resized it. A
 * slide started mid-slide reverses it from where box and page stand.
 *
 * @param {Element} el `#sval-panel-container` or `#sidebar-box`.
 * @param {boolean} shown Whether it ends shown.
 * @param {Function} [onHidden] Called once it has slid out.
 */
export function slide(el, shown, onHidden) {
  // A box waiting to slide has not changed state yet, so a caller toggling it
  // asks for the same slide again: a second press, which takes the first
  // back.
  const pending = waiting.get(el);
  waiting.delete(el);
  slideEnds.get(el)?.abort();
  if (pending === shown) {
    return;
  }
  const end = new AbortController();
  slideEnds.set(el, end);
  // A slide that uncovers the page's color asks the page for it first: a
  // slide out, and a box on the page's right sliding in, whose edge the
  // color follows. A slide reversed mid-way has the color already.
  const reversing = el.hasAttribute("sval-sliding");
  if ((shown && !onRight(el)) || reversing || !slides(el)) {
    run(el, shown, onHidden, end);
    return;
  }
  waiting.set(el, shown);
  askPageColor(el).then(() => {
    if (!end.signal.aborted) {
      waiting.delete(el);
      run(el, shown, onHidden, end);
    }
  });
}

/**
 * Slides in a box that has just appeared in the layout, from where a slide
 * out would have left it.
 *
 * @param {Element} el
 */
export function slideIn(el) {
  lift(el);
  // Placed out without a transition, and drawn there once, so the slide in
  // starts from outside.
  el.style.transition = "none";
  el.setAttribute("sval-collapsed", "true");
  el.getBoundingClientRect();
  el.style.removeProperty("transition");
  slide(el, true);
}

/**
 * Puts `el` back in the layout where it stands, with the page beside it, for
 * a box hidden without a slide.
 *
 * @param {Element} el
 */
export function settle(el) {
  waiting.delete(el);
  slideEnds.get(el)?.abort();
  el.removeAttribute("sval-sliding");
  viewport(el, null);
  pin(el, false);
  el.removeAttribute("sval-overlay");
  el.removeAttribute("sval-collapsed");
  push(el, 0, true);
  edge(el, 0, true);
}

/**
 * The slide {@link slide} starts.
 *
 * @param {Element} el
 * @param {boolean} shown
 * @param {Function} [onHidden]
 * @param {AbortController} end
 */
function run(el, shown, onHidden, end) {
  const doc = el.ownerDocument;
  const win = el.documentGlobal;
  const box = doc.getElementById("tabbrowser-tabbox");
  const right = onRight(el);
  // Whether the page has taken its new width before the slide ends.
  let sized = false;
  const resize = () => {
    sized = true;
    if (el.hasAttribute("sval-collapsed")) {
      viewport(el, "rest");
      pin(el, false);
    } else {
      pin(el, true, box.getBoundingClientRect().width - slideRoom(el));
    }
    paintField(el);
  };
  // Mid-slide, a page widening under a cover in its own color that moves
  // with it, over its old scrollbar and the room it has not painted yet.
  const resizeEarly = () => {
    if (!el.hasAttribute("sval-collapsed")) {
      resize();
      return;
    }
    sized = true;
    const panels = doc
      .getElementById("tabbrowser-tabpanels")
      .getBoundingClientRect();
    // The frame's right edge stands the window's margin or the gap beside a
    // box in from the tab panels' (`sval-header.css`, page frame).
    const frame = pageBrowser(doc)
      ?.closest(".browserSidebarContainer")
      ?.getBoundingClientRect();
    const scrollbar = Math.max(
      1,
      parseFloat(
        doc
          .getElementById("browser")
          .style.getPropertyValue("--sval-page-scrollbar-w")
      ) || 0
    );
    box.style.setProperty(
      "--sval-cover-left",
      `${(frame?.right ?? panels.right) - panels.left - scrollbar}px`
    );
    viewport(el, "cover");
    pin(el, false);
    paintField(el);
  };
  const settled = () => {
    end.abort();
    el.removeAttribute("sval-sliding");
    if (el.hasAttribute("sval-collapsed")) {
      if (!sized) {
        resize();
      }
      edge(el, 0, true);
      onHidden?.();
    } else {
      viewport(el, null);
      pin(el, false);
      el.removeAttribute("sval-overlay");
      push(el, 0, true);
      edge(el, 0, true);
    }
  };

  // Where the page stands now, as this box's share of its offset.
  const share = pushed(el);
  measureScrollbar(el);
  // Drawn once before the slide moves it, so it moves with the rest.
  fillOf(box)?.getBoundingClientRect();
  el.setAttribute("sval-sliding", "true");
  if (!el.hasAttribute("sval-overlay")) {
    pin(el, true);
    lift(el);
    if (right) {
      edge(el, slideRoom(el), true);
    } else {
      push(el, share + slidePush(el), true);
    }
    // The lifted box is drawn in place once, so the slide starts there.
    el.getBoundingClientRect();
  }
  viewport(el, shown ? "shrink" : "grow");
  paintField(el);
  if (shown) {
    pin(el, false);
    el.removeAttribute("sval-collapsed");
  } else {
    el.setAttribute("sval-collapsed", "true");
  }
  if (right) {
    edge(el, shown ? slideRoom(el) : 0);
  } else {
    push(el, shown ? slidePush(el) : 0);
  }

  // A box already where it is sent starts no transition, and so ends none:
  // a slide reversed before a style flush leaves its style as it was, and a
  // panel slid in over the page (`SvalPanelReveal`) is shown where it stands
  // while the page alone moves. Asking for the animations flushes style
  // first.
  const moving = (target, name) =>
    !!target?.getAnimations().some(a => a.transitionProperty === name);
  // The tab panels stand for the page: everything the tab box holds moves
  // together (`sval-header.css`, panel slide).
  const page = doc.getElementById("tabbrowser-tabpanels");
  let [mover, property] = [null, null];
  if (moving(el, "transform")) {
    [mover, property] = [el, "transform"];
  } else if (moving(page, "translate")) {
    [mover, property] = [page, "translate"];
  }
  if (!slides(el) || !mover) {
    settled();
    return;
  }
  const onEnd = event => {
    if (event.target === mover && event.propertyName === property) {
      settled();
    }
  };
  mover.addEventListener("transitionend", onEnd, { signal: end.signal });
  // A move can be cancelled rather than end: the page's where `push` puts it
  // in place at once for the other box, and the box's where it is slid in
  // over the page at once (`SvalPanelReveal`). A move replaced by a later
  // one, as a reversed slide replaces it, is cancelled too, while the later
  // one still runs.
  mover.addEventListener(
    "transitioncancel",
    event => {
      if (!moving(mover, property)) {
        onEnd(event);
      }
    },
    { signal: end.signal }
  );

  // A page moving right as a box on its left slides in keeps its width to
  // the end: narrowed sooner, its right edge would stand short of the
  // window's and open a gap there until it arrives. Every other page takes
  // its new width part of the way through, where it stands still or its
  // right edge is out of sight.
  if (right || !shown) {
    const duration =
      parseFloat(win.getComputedStyle(el).transitionDuration) * 1000;
    const early = win.setTimeout(() => {
      if (!sized) {
        resizeEarly();
      }
    }, duration * RESIZE_SHARE);
    end.signal.addEventListener("abort", () => win.clearTimeout(early));
  }
}

/**
 * Whether `el` stands on the page's right.
 *
 * @param {Element} el
 * @returns {boolean}
 */
function onRight(el) {
  const own = el.getBoundingClientRect();
  const area = el.ownerDocument
    .getElementById("tabbrowser-tabbox")
    .getBoundingClientRect();
  return own.left + own.width / 2 > area.left + area.width / 2;
}

/**
 * How far the page stands from where the lifted box `el` leaves it while the
 * box is in the layout beside it (`lift`).
 *
 * @param {Element} el
 * @returns {number} CSS pixels.
 */
function slidePush(el) {
  return parseFloat(el.style.getPropertyValue("--sval-slide-push")) || 0;
}

/**
 * How much wider the content area is with the lifted box `el` out of the
 * layout (`lift`).
 *
 * @param {Element} el
 * @returns {number} CSS pixels.
 */
function slideRoom(el) {
  return parseFloat(el.style.getPropertyValue("--sval-slide-room")) || 0;
}

/**
 * Takes `el` out of the layout at the width it has in it, with the gap
 * between it and the page's frame as it stands in the layout
 * (`--sval-slide-gutter`, `sval-header.css`): lifted, it lies over the
 * page's area, and the page takes the width that opens the gap only once it
 * is back in the layout. Measures how far the page's edge beside the box
 * moves when it is lifted, so the page can be held where it stood
 * (`--sval-slide-push`), and how much wider the content area gets
 * (`--sval-slide-room`).
 *
 * @param {Element} el
 */
function lift(el) {
  const doc = el.ownerDocument;
  // Measured where the layout puts them: either may be mid-slide.
  const own = el.getBoundingClientRect();
  const ownLeft = own.left - shifted(el);
  const ownRight = ownLeft + own.width;
  const panels = doc.getElementById("tabbrowser-tabpanels");
  const area = doc.getElementById("tabbrowser-tabbox");
  const page = pageBrowser(doc)
    ?.closest(".browserSidebarContainer")
    ?.getBoundingClientRect();
  let gutter = 0;
  let toward = 1;
  if (page?.width) {
    const pageLeft = page.left - (panels ? shifted(panels) : 0);
    const pageRight = pageLeft + page.width;
    const after = ownLeft >= pageRight;
    gutter = Math.max(0, after ? ownLeft - pageRight : pageLeft - ownRight);
    toward = after ? -1 : 1;
  }
  // The page's frame's edge beside the box, where the layout puts it. The
  // frame keeps the window's margin from the window's edge and a narrower
  // gap from a box beside it (`sval-header.css`, page frame), so its edge
  // moves by more than the tab panels' as the box lifts.
  const frame = pageBrowser(doc)?.closest(".browserSidebarContainer");
  const nearEdge = () => {
    const rect = (frame ?? panels)?.getBoundingClientRect();
    if (!rect) {
      return 0;
    }
    return (
      (toward > 0 ? rect.left : rect.right) - (panels ? shifted(panels) : 0)
    );
  };
  // The content area's width, which a page held at its width (`pin`)
  // leaves alone.
  const areaWidth = () => area?.getBoundingClientRect().width ?? 0;
  const edgeBefore = nearEdge();
  const widthBefore = areaWidth();
  el.style.setProperty("--sval-slide-w", `${own.width}px`);
  el.style.setProperty("--sval-slide-gutter", `${gutter}px`);
  el.setAttribute("sval-overlay", "true");
  const pushBy = edgeBefore - nearEdge();
  const room = areaWidth() - widthBefore;
  el.style.setProperty("--sval-slide-push", `${pushBy}px`);
  el.style.setProperty("--sval-slide-room", `${room}px`);
  // The box slides as far as the page's edge beside it moves, so the page
  // keeps its gap from the box all the way: the page itself beside a box on
  // its left (`push`), the content area's edge beside one on its right
  // (`edge`). The box's last stretch past that, its gutter and the window's
  // margin, stays inside the margin, in the margin's color.
  el.style.setProperty(
    "--sval-slide-reach",
    `${toward > 0 ? Math.abs(pushBy) : room}px`
  );
}

/**
 * Moves the page by `by` from where the layout puts it, for the box `el` on
 * its left. Each box keeps its own share of the page's offset
 * (`--sval-push-<id>`, `sval-header.css`), so the panel and the sidebar can
 * slide at once.
 *
 * @param {Element} el `#sval-panel-container` or `#sidebar-box`.
 * @param {number} by CSS pixels; 0 is where the layout puts it.
 * @param {boolean} [now] Whether it gets there without moving, as the layout
 *   changes under it.
 */
function push(el, by, now = false) {
  const box = el.ownerDocument.getElementById("tabbrowser-tabbox");
  if (!box) {
    return;
  }
  const name = `--sval-push-${el.id}`;
  // A box with no push to undo leaves the page alone, as `edge` does.
  if (!by && !box.style.getPropertyValue(name)) {
    return;
  }
  // What the tab box holds moves (`sval-header.css`, panel slide).
  instantly(now, [...box.children], () => {
    if (by) {
      box.style.setProperty(name, `${by}px`);
    } else {
      box.style.removeProperty(name);
    }
  });
}

/**
 * Moves the content area's right edge in by `by` for the box `el` on the
 * page's right, and what it holds back out by as much, so the page stands
 * still and is cut where the box's edge stands (`sval-header.css`, panel
 * slide). Both are transforms, which the compositor runs in step.
 *
 * @param {Element} el
 * @param {number} by CSS pixels; 0 is where the layout puts the edge.
 * @param {boolean} [now] Whether it gets there without moving.
 */
function edge(el, by, now = false) {
  const box = el.ownerDocument.getElementById("tabbrowser-tabbox");
  if (!box) {
    return;
  }
  const name = `--sval-edge-${el.id}`;
  // A box with no edge to undo leaves the area alone: dropping transitions
  // would cancel the page's own move if it is still running.
  if (by || box.style.getPropertyValue(name)) {
    instantly(now, [box, ...box.children], () => {
      if (by) {
        box.style.setProperty(name, `${by}px`);
        box.setAttribute("sval-edge", "true");
      } else {
        box.style.removeProperty(name);
      }
    });
  }
  // The edge's own rules stay on while it moves back to where the layout
  // puts it, and go once no box has it anywhere else.
  const elsewhere = ["sval-panel-container", "sidebar-box"].some(id =>
    box.style.getPropertyValue(`--sval-edge-${id}`)
  );
  if (now && !elsewhere) {
    box.removeAttribute("sval-edge");
  }
}

/**
 * Runs `change`, with `targets` taking it without a transition when `now`:
 * drawn once without one, so a later change moves from there.
 *
 * @param {boolean} now
 * @param {Element[]} targets
 * @param {Function} change
 */
function instantly(now, targets, change) {
  if (now) {
    for (const target of targets) {
      target.style.transition = "none";
    }
  }
  change();
  if (now) {
    targets[0]?.getBoundingClientRect();
    for (const target of targets) {
      target.style.removeProperty("transition");
    }
  }
}

/**
 * Holds what the tab box holds at a width of its own against its left edge,
 * where a page is drawn from, while `el` is lifted out of the layout; or
 * lets it take the tab box's width (`sval-header.css`, panel slide).
 *
 * @param {Element} el `#sval-panel-container` or `#sidebar-box`.
 * @param {boolean} held
 * @param {number} [width] CSS pixels; the width the tab box has by default.
 */
function pin(el, held, width) {
  const box = el.ownerDocument.getElementById("tabbrowser-tabbox");
  if (!box) {
    return;
  }
  if (!held) {
    box.removeAttribute("sval-pinned");
    box.style.removeProperty("--sval-pinned-w");
    return;
  }
  const full = box.getBoundingClientRect().width;
  box.style.setProperty("--sval-pinned-w", `${width ?? full}px`);
  box.setAttribute("sval-pinned", "true");
}

/**
 * Gives the page's rounded viewport its right edge for the slide of the
 * lifted box `el` (`sval-header.css`, panel slide). Growing, a fill in the
 * page's own color stands still against that edge under the page, which
 * uncovers it as it moves, so the viewport stretches with the page in it.
 * Shrinking, the page is cut off at that edge as it moves past it. At rest
 * after growing, the fill stands over the room the page has just taken until
 * the page has painted there at its new size; a page widened mid-slide has a
 * cover that moves with it instead.
 *
 * @param {Element} el `#sval-panel-container` or `#sidebar-box`.
 * @param {?("grow"|"shrink"|"rest"|"cover")} how Null once the slide is
 *   over.
 */
function viewport(el, how) {
  const doc = el.ownerDocument;
  const box = doc.getElementById("tabbrowser-tabbox");
  if (!box) {
    return;
  }
  const runId = (viewportRuns.get(box) ?? 0) + 1;
  viewportRuns.set(box, runId);
  if (!how) {
    box.removeAttribute("sval-viewport");
    box.removeAttribute("sval-viewport-edge");
    box.removeAttribute("sval-field");
    return;
  }
  if (how == "grow" || how == "shrink") {
    // Beside a box on its right, the viewport's edge moves with the box
    // (`edge`).
    box.toggleAttribute("sval-viewport-edge", onRight(el));
  }
  box.setAttribute("sval-viewport", how);
  if (how == "rest" || how == "cover") {
    const actor = pageActor(pageBrowser(doc));
    const painted = actor
      ? actor
          .sendQuery("SvalPageCanvas:Repainted", { wait: REPAINT_WAIT_MS })
          .catch(() => {})
      : Promise.resolve();
    painted.then(() => {
      if (viewportRuns.get(box) == runId) {
        box.removeAttribute("sval-viewport");
        box.removeAttribute("sval-viewport-edge");
        box.removeAttribute("sval-field");
      }
    });
    return;
  }
  box.style.setProperty("--sval-viewport-fill-w", `${slideRoom(el)}px`);
}

/**
 * The tab box's fill (`viewport`), made the first time it is asked for. It
 * stays in the tab box, drawn and unseen between slides, so a slide's move
 * of it runs as a transition: an element that starts being drawn mid-change
 * starts none.
 *
 * @param {?Element} box `#tabbrowser-tabbox`.
 * @returns {?Element}
 */
function fillOf(box) {
  if (!box) {
    return null;
  }
  let fill = box.ownerDocument.getElementById(FILL_ID);
  if (!fill) {
    fill = box.ownerDocument.createElementNS(HTML_NS, "div");
    fill.id = FILL_ID;
    fill.setAttribute("aria-hidden", "true");
  }
  // First, so the tab panels paint over it.
  if (box.firstChild !== fill) {
    box.prepend(fill);
  }
  return fill;
}

/**
 * The selected tab's browser, or null where the window has no tabs.
 *
 * @param {Document} doc
 * @returns {?Element}
 */
function pageBrowser(doc) {
  const win = doc.defaultView;
  return lazy.SvalTabs.hasTabStrip(win)
    ? lazy.SvalTabs.selectedBrowser(win)
    : null;
}

/**
 * The selected page's actor, or null where the page has gone.
 *
 * @param {?Element} browser
 * @returns {?JSWindowActorParent}
 */
function pageActor(browser) {
  try {
    return (
      browser?.browsingContext?.currentWindowGlobal?.getActor(
        "SvalPageCanvas"
      ) ?? null
    );
  } catch {
    return null;
  }
}

/**
 * Asks the page what color it shows along its right edge and writes it for
 * the fill and the cover (`--sval-viewport-bg`), waiting at most
 * {@link COLOR_WAIT_MS}: a page too busy to answer keeps the color it last
 * showed, or the default canvas.
 *
 * @param {Element} el
 * @returns {Promise<void>}
 */
function askPageColor(el) {
  const doc = el.ownerDocument;
  const box = doc.getElementById("tabbrowser-tabbox");
  if (!box) {
    return Promise.resolve();
  }
  const browser = pageBrowser(doc);
  const paint = color => box.style.setProperty("--sval-viewport-bg", color);
  paint(pageColors.get(browser) ?? defaultCanvas(true));
  const actor = pageActor(browser);
  if (!actor) {
    return Promise.resolve();
  }
  const asked = actor.sendQuery("SvalPageCanvas:Canvas").then(
    answer => {
      if (answer) {
        const color = pageColor(answer.color) ?? defaultCanvas(!!answer.light);
        pageColors.set(browser, color);
        pageFields.set(browser, pageField(answer.field));
        paint(color);
      }
    },
    () => {}
  );
  return Promise.race([
    asked,
    new Promise(resolve => doc.defaultView.setTimeout(resolve, COLOR_WAIT_MS)),
  ]);
}

/**
 * A color the page's process reported, if it is a plain computed color. The
 * answer comes from a process that runs the page's script and goes into the
 * chrome's style, where anything more, such as a `url()`, would have the
 * chrome load what the page names.
 *
 * @param {*} color
 * @returns {?string}
 */
function pageColor(color) {
  return typeof color == "string" &&
    /^rgba?\(\s*[\d.]+\s*,\s*[\d.]+\s*,\s*[\d.]+\s*(,\s*[\d.]+\s*)?\)$/.test(
      color
    )
    ? color
    : null;
}

/**
 * A gradient the page's process described (`gradientOf`,
 * `SvalPageCanvasChild`), if every part of it is a plain number, a plain
 * computed color or a known word: it goes into the chrome's style, as a
 * color does (`pageColor`).
 *
 * @param {*} g
 * @returns {?object}
 */
function pageGradient(g) {
  const number = v => typeof v == "number" && Number.isFinite(v);
  const share = v => number(v) && v >= -10 && v <= 10;
  const unit = v => v === -1 || v === 0 || v === 1;
  if (
    !g ||
    !Array.isArray(g.stops) ||
    g.stops.length < 2 ||
    g.stops.length > 8 ||
    !g.stops.every(
      stop => Array.isArray(stop) && pageColor(stop[0]) && share(stop[1])
    )
  ) {
    return null;
  }
  const stops = g.stops.map(([color, at]) => [color, at]);
  if (g.kind == "radial") {
    return ["rx", "ry", "cx", "cy"].every(k => share(g[k]))
      ? { kind: "radial", rx: g.rx, ry: g.ry, cx: g.cx, cy: g.cy, stops }
      : null;
  }
  if (
    g.kind == "linear" &&
    number(g.angle) &&
    ["srgb", "oklab"].includes(g.space) &&
    (g.corner === null || (unit(g.corner?.x) && unit(g.corner?.y)))
  ) {
    return {
      kind: "linear",
      angle: g.angle,
      corner: g.corner && { x: g.corner.x, y: g.corner.y },
      space: g.space,
      stops,
    };
  }
  return null;
}

/**
 * The field the page's process reported (`fieldOf`, `SvalPageCanvasChild`),
 * if each of its parts passes {@link pageGradient}.
 *
 * @param {*} found
 * @returns {?{field: object, stars: number,
 *   wash: ?{image: object, masks: object[]}}}
 */
function pageField(found) {
  const field = pageGradient(found?.field);
  if (field?.kind != "radial") {
    return null;
  }
  const stars = typeof found.stars == "number" ? found.stars : 0;
  let wash = null;
  if (found.wash && Array.isArray(found.wash.masks)) {
    const image = pageGradient(found.wash.image);
    const masks = found.wash.masks.slice(0, 4).map(pageGradient);
    if (image && !masks.includes(null)) {
      wash = { image, masks };
    }
  }
  return { field, stars: Math.min(1, Math.max(0, stars)), wash };
}

/**
 * A color the page reported, its alpha scaled by `k`.
 *
 * @param {string} color `rgb()` or `rgba()` ({@link pageColor}).
 * @param {number} k
 * @returns {string}
 */
function scaleAlpha(color, k) {
  const [r, g, b, a = 1] = color.match(/[\d.]+/g).map(Number);
  return `rgba(${r}, ${g}, ${b}, ${a * k})`;
}

/**
 * A gradient the page draws over its viewport `page`, written for a box at
 * `layer` so it paints there what the page's would past the page's edges.
 *
 * @param {object} g {@link pageGradient}'s.
 * @param {DOMRect} page The page's viewport.
 * @param {{x: number, y: number, width: number, height: number}} layer
 * @param {number} [alpha] What the gradient's colors' alpha is scaled by.
 * @returns {string}
 */
function gradientFor(g, page, layer, alpha = 1) {
  const { width: w, height: h } = page;
  const color = c => (alpha == 1 ? c : scaleAlpha(c, alpha));
  if (g.kind == "radial") {
    const stops = g.stops
      .map(([c, at]) => `${color(c)} ${at * 100}%`)
      .join(", ");
    return (
      `radial-gradient(${g.rx * w}px ${g.ry * h}px at ` +
      `${page.x + g.cx * w - layer.x}px ${page.y + g.cy * h - layer.y}px, ` +
      `${stops})`
    );
  }
  // A gradient toward a corner runs at the angle the page's own shape
  // gives it.
  const deg = g.corner
    ? (Math.atan2(g.corner.x * h, -g.corner.y * w) * 180) / Math.PI
    : g.angle;
  const rad = (deg * Math.PI) / 180;
  const [dx, dy] = [Math.sin(rad), -Math.cos(rad)];
  const length = box => Math.abs(box.width * dx) + Math.abs(box.height * dy);
  // Each stop, from its place on the page's line, to its place on the
  // layer's: the two lines run the same way through their boxes' centers.
  const shift =
    (layer.x + layer.width / 2 - (page.x + w / 2)) * dx +
    (layer.y + layer.height / 2 - (page.y + h / 2)) * dy;
  const stops = g.stops
    .map(
      ([c, at]) =>
        `${color(c)} ${(at - 0.5) * length(page) - shift + length(layer) / 2}px`
    )
    .join(", ");
  return `linear-gradient(in ${g.space} ${deg}deg, ${stops})`;
}

/**
 * Paints the page's field in the fill and the cover (`viewport`), with the
 * starfield and a Workspace's color the home page lays over it, as they
 * would stand past the page's right edge at the width the page has now, so
 * the room beside the page reads as more of it. Measured where the layout
 * puts each of them: the fill moves with the page beside a box on its right,
 * and the cover with it always.
 *
 * @param {Element} el
 */
function paintField(el) {
  const doc = el.ownerDocument;
  const box = doc.getElementById("tabbrowser-tabbox");
  const panels = doc.getElementById("tabbrowser-tabpanels");
  const browser = pageBrowser(doc);
  const found = browser && pageFields.get(browser);
  if (!box || !panels) {
    return;
  }
  const layout = (node, to, kind = "border") =>
    node
      .getBoxQuads({ relativeTo: to, box: kind, ignoreTransforms: true })[0]
      ?.getBounds();
  const fill = fillOf(box);
  const inBox = found && layout(browser, box);
  const inPanels = found && layout(browser, panels);
  const fillAt = found && layout(fill, box, "padding");
  if (!inBox || !inPanels || !fillAt) {
    box.removeAttribute("sval-field");
    return;
  }
  // The cover's padding box, inside its top border (`sval-header.css`).
  const style = doc.defaultView.getComputedStyle(fill);
  const coverX =
    parseFloat(box.style.getPropertyValue("--sval-cover-left")) || 0;
  const coverY = parseFloat(style.top) + parseFloat(style.borderTopWidth);
  const coverAt = {
    x: coverX,
    y: coverY,
    width: Math.max(0, panels.clientWidth - 7 - coverX),
    height: fillAt.height,
  };
  const { field, stars, wash } = found;
  const scale = Math.max(inBox.width / STARS_W, inBox.height / STARS_H);
  const starsW = STARS_W * scale;
  const starsH = STARS_H * scale;
  const starsAt = (page, layer) =>
    `${page.x + (inBox.width - starsW) / 2 - layer.x}px ` +
    `${page.y + (inBox.height - starsH) / 2 - layer.y}px`;
  // The starfield at its opacity: the field once under it, and again over
  // it at the share the stars let through.
  const layers = (page, layer) => {
    const own = gradientFor(field, page, layer);
    if (!stars) {
      return { image: own, size: "auto", position: "0 0", repeat: "no-repeat" };
    }
    return {
      image: `${gradientFor(field, page, layer, 1 - stars)}, url("${STARFIELD}"), ${own}`,
      size: `auto, ${starsW}px ${starsH}px, auto`,
      position: `0 0, ${starsAt(page, layer)}, 0 0`,
      repeat: "no-repeat, repeat, no-repeat",
    };
  };
  const set = (name, value) => box.style.setProperty(name, value);
  // The fill's layers reach a page's width past it on each side
  // (`sval-header.css`).
  const reach = inBox.width;
  set("--sval-field-reach", `${reach}px`);
  const fillLayer = {
    x: fillAt.x - reach,
    y: fillAt.y,
    width: fillAt.width + 2 * reach,
    height: fillAt.height,
  };
  for (const [name, page, layer] of [
    ["fill", inBox, fillLayer],
    ["cover", inPanels, coverAt],
  ]) {
    const { image, size, position, repeat } = layers(page, layer);
    set(`--sval-field-${name}`, image);
    set(`--sval-field-${name}-size`, size);
    set(`--sval-field-${name}-position`, position);
    set(`--sval-field-${name}-repeat`, repeat);
    set(
      `--sval-wash-${name}`,
      wash ? gradientFor(wash.image, page, layer) : "none"
    );
    set(
      `--sval-wash-${name}-mask`,
      wash?.masks.length
        ? wash.masks.map(m => gradientFor(m, page, layer)).join(", ")
        : "none"
    );
  }
  box.setAttribute("sval-field", "true");
  // Drawn once where the page stands now, so the fill's layers move with
  // the page from there (`sval-header.css`).
  fill.getBoundingClientRect();
}

/**
 * The canvas a page paints where it paints no background of its own: Gecko's
 * default page colors, light or dark.
 *
 * @param {boolean} light
 * @returns {string}
 */
function defaultCanvas(light) {
  return Services.prefs.getStringPref(
    light
      ? "browser.display.background_color"
      : "browser.display.background_color.dark",
    light ? "#FFFFFF" : "#1C1B22"
  );
}

/**
 * Writes the width of a page's vertical scrollbar where it takes room
 * (`--sval-page-scrollbar-w`, `sval-header.css`, panel slide): a scroller in
 * the chrome is drawn with the same scrollbars, and overlay scrollbars take
 * none.
 *
 * @param {Element} el
 */
function measureScrollbar(el) {
  const doc = el.ownerDocument;
  const browser = doc.getElementById("browser");
  if (!browser) {
    return;
  }
  const probe = doc.createElementNS(HTML_NS, "div");
  probe.style.cssText =
    "position:absolute;visibility:hidden;width:100px;height:50px;overflow-y:scroll;scrollbar-width:auto";
  browser.append(probe);
  const width = probe.offsetWidth - probe.clientWidth;
  probe.remove();
  browser.style.setProperty("--sval-page-scrollbar-w", `${width}px`);
}

/**
 * How far `el`'s transform or `translate` moves it sideways as drawn now,
 * mid-transition included.
 *
 * @param {Element} el
 * @returns {number} CSS pixels.
 */
function shifted(el) {
  const style = el.documentGlobal.getComputedStyle(el);
  const translate =
    style.translate === "none" ? 0 : parseFloat(style.translate);
  const matrix = new el.documentGlobal.DOMMatrixReadOnly(
    style.transform === "none" ? undefined : style.transform
  );
  return (translate || 0) + matrix.m41;
}

/**
 * This box's share of the page's offset as the page is drawn now: the whole
 * offset less the other box's share, which `push` holds.
 *
 * @param {Element} el `#sval-panel-container` or `#sidebar-box`.
 * @returns {number} CSS pixels.
 */
function pushed(el) {
  const doc = el.ownerDocument;
  const box = doc.getElementById("tabbrowser-tabbox");
  const panels = doc.getElementById("tabbrowser-tabpanels");
  if (!box || !panels) {
    return 0;
  }
  const other =
    el.id === "sidebar-box" ? "sval-panel-container" : "sidebar-box";
  return (
    shifted(panels) -
    (parseFloat(box.style.getPropertyValue(`--sval-push-${other}`)) || 0)
  );
}
