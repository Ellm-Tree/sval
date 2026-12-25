/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Fits a page in a browser window's modal box (`SubDialog`'s `.dialogBox`)
 * to the card it draws, and gives the page the window's palette. Sval's own
 * dialogs call {@link fitFrame} from `sval-dialog` (`elements/`); Firefox's
 * dialogs, which `SvalPageStyle.styleDialog` dresses in Sval's design, from
 * `sval-dialog-frame.js`.
 *
 * The page is a document of its own, so the window's private and agent
 * attributes are copied onto its root, and a tinted window's colour is
 * solved here for an opaque card (`SvalColor`), where `sval-dialog.css`
 * picks its palette from them as `sval-header.css` does for the window.
 * `SubDialog` clones the box for each dialog and removes it when the dialog
 * closes, so nothing set on it outlives the page.
 *
 * Over a window that shows what is behind it, a card is frosted: the box
 * blurs the dimmed window under it and wears the colour the window's root
 * wears where only a blur lies behind it, the `blur` material's
 * (`SvalColor.windowLook`), solved over the scrim so the card shows as much
 * of what lies behind it as the window does, and the card's text is solved
 * on what that shows. A critical card stays solid, and so does a card in a
 * tab's dialog stack, which opens over the tab's page: WebRender draws no
 * backdrop for chrome over a remote `<browser>`, so a blur there would show
 * the page sharp through a translucent card.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  SvalPreferences: "moz-src:///browser/components/sval/SvalPreferences.sys.mjs",
});

const THEME_ATTRIBUTES = ["data-sval-agent", "privatebrowsingmode"];

/**
 * Whether the page `frame`'s box covers is Settings: the tab its box
 * belongs to, or the selected tab under a box of the window's own.
 * Settings keeps Sval's own colour in every Workspace, and so does a
 * dialog over it.
 *
 * @param {Element} frame A dialog's frame.
 * @returns {boolean}
 */
function overSettings(frame) {
  const win = frame.documentGlobal;
  const inBrowserWindow =
    win.document.documentElement.getAttribute("windowtype") ===
    "navigator:browser";
  const browser =
    frame
      .closest(".browserSidebarContainer")
      ?.querySelector("browser:not(.dialogFrame)") ??
    (inBrowserWindow ? lazy.SvalTabBrowser.of(win).selectedBrowser : null);
  const spec = browser?.currentURI?.spec;
  return !!spec && lazy.SvalPreferences.isPreferencesURL(spec);
}

/** How far a frosted box blurs what lies under it, in CSS pixels. */
export const FROST_BLUR = 24;

/**
 * What each page's window showed as the page opened: its colour and
 * transparency, the material it can see through, if any
 * (`SvalColor.windowLook`), whether the page's card frosts over that
 * window, and whether it shows frosted now, which a look at no
 * transparency does not. No colour is Sval's own, see-through like any
 * other.
 *
 * @type {WeakMap<Document, {color: string|object|null,
 *   transparency: number, seeThrough: string|null, frosted: boolean,
 *   frostShown: boolean, sheet: ?CSSStyleSheet}>}
 */
const windows = new WeakMap();

function stateOf(doc) {
  let state = windows.get(doc);
  if (!state) {
    state = {
      color: null,
      transparency: 0,
      seeThrough: null,
      frosted: false,
      frostShown: false,
      sheet: null,
    };
    windows.set(doc, state);
  }
  return state;
}

/**
 * Whether the page `doc` shows its card frosted: a `sval-dialog` that is
 * neither critical nor `solid`, over a window that shows what is behind it
 * now, painted in a look with some transparency. Reduced transparency
 * leaves a window nothing to see through (`SvalColor.seeThroughMaterial`),
 * and a window at no transparency is opaque.
 *
 * @param {Document} doc
 * @returns {boolean}
 */
export function isFrosted(doc) {
  return stateOf(doc).frostShown;
}

/**
 * Gives the page `doc` a Workspace's colour, solved opaque in the page's
 * appearance and contrast, or the window's colour, or none. On a window
 * that can see through, the card is the colour the window shows at
 * `transparency` (`SvalColor.windowLook`), so it matches the window round
 * it. A frosted
 * card's box takes the colour the `blur` material's root wears at that
 * transparency, and its text is solved on what that shows.
 *
 * @param {Document} doc
 * @param {string|object|null} [color] A Workspace colour; the window's
 *   when absent.
 * @param {object} [options]
 * @param {number} [options.transparency] The Workspace's; the window's when
 *   absent.
 * @param {boolean} [options.turning] Whether `color` is the colour painted
 *   last turned to another angle while a drag on the ring goes on
 *   (`SvalColor.turnedOnly`). An angle changes no colour solved for the
 *   card, so only its gradient is laid, on the card's boxes themselves,
 *   which leaves the style of the rest of the page as it is. The drag's end
 *   paints in full, the same gradient included, and takes those away.
 */
export function paintTint(
  doc,
  color = stateOf(doc).color,
  { transparency = stateOf(doc).transparency, turning = false } = {}
) {
  const state = stateOf(doc);
  const win = doc.defaultView;
  const root = doc.documentElement;
  // The solved colours live in a sheet the page adopts. Fluent rewrites the
  // root's `style` attribute of a dialog whose window string sets `.style`,
  // such as Firefox's Exceptions dialog, and would drop them from there.
  // `[data-sval-tint]` ranks the rule above `sval-dialog.css`'s plain
  // `:root` palette, and no other rule sets these properties on a tinted
  // root.
  if (!state.sheet) {
    state.sheet = new win.CSSStyleSheet();
    doc.adoptedStyleSheets = [...doc.adoptedStyleSheets, state.sheet];
  }
  const scheme = win.matchMedia("(prefers-color-scheme: dark)").matches
    ? "dark"
    : "light";
  const more = win.matchMedia("(prefers-contrast: more)").matches;
  const look = lazy.SvalColor.windowLook(
    { color, transparency },
    {
      scheme,
      more,
      seeThrough: state.frosted ? "blur" : state.seeThrough,
    }
  );
  const card = doc.querySelector("sval-dialog");
  const box = win.frameElement?.closest(".dialogBox");
  const cardBoxes = [root, doc.body, card].filter(Boolean);
  if (turning && look?.fade) {
    if (state.frostShown && box) {
      box.style.backgroundImage = frostImage(look, box);
    } else {
      for (const el of cardBoxes) {
        el.style.backgroundImage = look.fill;
      }
    }
    return;
  }
  // The sheet holds every colour the card's text and lines are drawn in,
  // so it is emptied only when it is filled again: a turn keeps it.
  state.sheet.replaceSync("");
  for (const el of cardBoxes) {
    el.style.removeProperty("background-image");
  }
  if (look) {
    const properties = Object.entries(
      lazy.SvalColor.windowProperties(look)
    ).map(([name, value]) => `${name}: ${value};`);
    state.sheet.replaceSync(
      `:root[data-sval-tint] { ${properties.join(" ")} }`
    );
    root.setAttribute("data-sval-tint", "true");
    root.setAttribute("data-sval-ink", look.side);
  } else {
    root.removeAttribute("data-sval-tint");
    root.removeAttribute("data-sval-ink");
  }
  if (!state.frosted || !box) {
    return;
  }
  // A look at no transparency is solid, as the window it previews would be:
  // without a colour there is no look at all, and Sval's own card is drawn
  // by the stylesheet.
  const shown = (look?.transparency ?? 0) > 0;
  state.frostShown = shown;
  root.toggleAttribute("data-sval-frosted", shown);
  card?.toggleAttribute("frosted", shown);
  box.style.backdropFilter = shown ? `blur(${FROST_BLUR}px)` : "none";
  // The fill is solved over the scrim under the box, so the card shows as
  // much of what lies behind it as the window shows of the desktop. The
  // window drops its scrim while the Edit dialog tries a look on it, so the
  // box keeps the scrim under its fill (`--sval-frost-under`,
  // `sval-header.css`).
  box.style.backgroundImage = shown ? frostImage(look, box) : "none";
  box.style.backgroundColor = shown
    ? "var(--sval-frost-under, transparent)"
    : win.getComputedStyle(card ?? root).backgroundColor;
}

/**
 * What a frosted box lays over the scrim under it for `look`: a colour
 * that runs to a second one fills the box with its gradient, each colour
 * solved over the scrim alike; one colour is a gradient of two stops alike,
 * so the fill is always an image over the scrim.
 *
 * @param {object} look `SvalColor.windowLook`'s.
 * @param {Element} box
 * @returns {string}
 */
function frostImage(look, box) {
  const fills = look.accentParts.map(part =>
    lazy.SvalColor.fillOver(part, scrimUnder(box))
  );
  return lazy.SvalColor.fadeOf(
    fills.length > 1 ? fills : [fills[0], fills[0]],
    look.angle
  );
}

/**
 * The scrim a modal box lies on: the window's `--sval-scrim` for a window's
 * dialog, which the box keeps while the window drops it, or the overlay's
 * colour for a tab's.
 *
 * @param {Element} box
 * @returns {{rgb: number[], alpha: number}} Gamma sRGB, 0..1.
 */
function scrimUnder(box) {
  const view = box.documentGlobal;
  const color = box.closest("dialog")
    ? view.getComputedStyle(box).getPropertyValue("--sval-scrim")
    : view.getComputedStyle(box.parentElement).backgroundColor;
  const { r, g, b, a } = view.InspectorUtils.colorToRGBA(
    color || "transparent"
  ) ?? { r: 0, g: 0, b: 0, a: 0 };
  return { rgb: [r / 255, g / 255, b / 255], alpha: a };
}

/**
 * Lets the box draw the card's fill and edge.
 *
 * The box clips its frame to its rounded corners. Were the card to draw its
 * own edge inside that clip, the edge's anti-aliased curve and the clip's
 * would fall on the same pixels, each taking its share of the coverage, and
 * what lies behind the box would show through along the corners. So the box
 * draws the card's fill and edge, with the card's `--sval-dialog-shadow`
 * round it, one rounded shape whose edge has a
 * single curve, and the card takes no room for an edge of its own.
 * `SubDialog` sizes the frame to a page's body (`resizeHorizontally`,
 * `resizeVertically`), so a border on a root that draws the card would
 * overflow the frame by its width and scroll the page both ways. The page
 * the box clips lies over the box's own fill of the same colour.
 *
 * @param {Element} card The element that draws the card.
 */
function shapeDialogBox(card) {
  const win = card.documentGlobal;
  const box = win.frameElement?.closest(".dialogBox");
  if (!box) {
    return;
  }
  // The card's own edge, read without the width an earlier call cleared.
  card.style.removeProperty("border-width");
  const style = win.getComputedStyle(card);
  const width = parseFloat(style.borderTopWidth) || 0;
  const radius = parseFloat(style.borderTopLeftRadius) || 0;
  box.style.border = `${width}px solid ${style.borderTopColor}`;
  // The box's padding edge, where it clips the frame, has the card's radius.
  box.style.borderRadius = `${radius + width}px`;
  box.style.backgroundColor = style.backgroundColor;
  box.style.backgroundClip = "border-box";
  // A frosted box's fill is a fade. Laid out from the padding edge, it
  // repeats into the translucent border, and each edge would show the colour
  // of the side across from it.
  box.style.backgroundOrigin = "border-box";
  box.style.outline = "none";
  box.style.boxShadow =
    style.getPropertyValue("--sval-dialog-shadow").trim() || "none";
  card.style.borderWidth = "0";
}

/**
 * The gap `sval-header.css` keeps between a modal box and the edges of the
 * area it opens over, in CSS pixels: the least the box's top margin clamps
 * to, and the room left under it.
 */
const BOX_GAP = 16;

/**
 * Asks for the card's height whenever it differs from the frame's, up to
 * the room the window has. `SubDialog.resizeVertically` sizes the frame to
 * the page once, at load, and the box keeps that as its `min-height`, so a
 * card that grows or shrinks after that, such as a line that rewraps, would
 * be clipped or leave a band under it. `SubDialog` replaces the page's
 * `resizeBy` with one that moves the frame and the box together. The frame
 * is the smaller of the window's room and the height `SubDialog` keeps in
 * the overlay's `--subdialog-inner-height`, which `resizeBy` moves, so the
 * card is measured against that height: a card that opened taller than the
 * window and then shrinks would otherwise leave the kept height above the
 * card.
 *
 * `SubDialog` caps the frame at the window's height less the box's own
 * edges, which leaves out the gap round the box, and its `resizeBy` grows
 * the box's `min-height` with no cap. So the frame asks for no more than
 * the window holds once the gap above and below the box is taken, the box's
 * `min-height` is set to that frame and its edges, and a card taller than
 * that scrolls inside the frame. The window's own resize asks again.
 *
 * A scrollbar that takes room, as macOS draws with Show scroll bars set to
 * Always, narrows the page by its width. A card as wide as its content would
 * then run past the frame and scroll sideways, so the frame and the box
 * widen by the scrollbar's width while it shows.
 *
 * @param {Element} card
 */
function track(card) {
  const win = card.documentGlobal;
  const frame = win.frameElement;
  const outer = frame.documentGlobal;
  const box = frame.closest(".dialogBox");
  const overlay = frame.closest(".dialogOverlay");
  let widened = 0;
  const fit = () => {
    const kept =
      parseFloat(overlay?.style.getPropertyValue("--subdialog-inner-height")) ||
      win.innerHeight;
    // The box's borders and the frame's margins, as `SubDialog` counts them.
    const edges =
      2 * parseFloat(outer.getComputedStyle(box).borderTopWidth) +
      2 * parseFloat(outer.getComputedStyle(frame).marginTop);
    const room = Math.floor(outer.innerHeight - 2 * BOX_GAP - edges);
    const height = Math.min(
      Math.ceil(card.getBoundingClientRect().height),
      room
    );
    const delta = height - kept;
    if (delta) {
      win.resizeBy(0, delta);
    }
    box.style.minHeight = `${height + edges}px`;
    const bar = win.innerWidth - card.ownerDocument.documentElement.clientWidth;
    if (bar !== widened) {
      const grow = bar - widened;
      widened = bar;
      frame.style.width = `${frame.getBoundingClientRect().width + grow}px`;
      box.style.minWidth = `${box.getBoundingClientRect().width + grow}px`;
    }
  };
  const observer = new win.ResizeObserver(fit);
  observer.observe(card);
  // The page's root narrows as a scrollbar appears, where the card does not.
  observer.observe(card.ownerDocument.documentElement);
  const stop = new win.AbortController();
  outer.addEventListener("resize", fit, { signal: stop.signal });
  win.addEventListener("unload", () => stop.abort(), { once: true });
}

/**
 * Measures one of Firefox's dialogs again whenever it holds more than its
 * box was sized for. `SubDialog` measures the page when the page's load
 * event reaches the box's frame, where its capturing listener hears it
 * before the page's own load listeners run, and so before they fill the
 * page or set `document.mozSubdialogReady` for a step that does. A dialog
 * that fills itself then, or later from an asynchronous lookup, would push
 * its buttons below the box, or its controls past the box's side, as the
 * Fonts dialog's lists widen once they hold the system's fonts. The page is
 * measured again once its load listeners and that step have run, and
 * whenever one of the dialog's parts grows past the height `SubDialog`
 * keeps (`--subdialog-inner-height`), and the frame widens whenever the
 * dialog's content reaches past it (`widen`).
 * Measuring moves focus to the dialog's default
 * (`SubDialogManager._onDialogOpen`), so the focus the user had is put back.
 * Called before the page's load event, after the page's scripts have added
 * their load listeners, so this one runs after theirs.
 *
 * @param {Document} doc
 */
export function fitPageOnGrowth(doc) {
  const win = doc.defaultView;
  const overlay = win.frameElement?.closest(".dialogOverlay");
  if (!overlay) {
    return;
  }
  const fit = dialog => {
    const kept = parseFloat(
      overlay.style.getPropertyValue("--subdialog-inner-height")
    );
    const page = doc.body || doc.documentElement;
    const focused = doc.activeElement;
    if (kept && page.scrollHeight > kept) {
      win.resizeDialog?.();
    }
    widen(win, dialog);
    if (focused && focused !== doc.documentElement && focused !== doc.body) {
      focused.focus();
    }
  };
  win.addEventListener(
    "load",
    async () => {
      await doc.mozSubdialogReady;
      const dialog = doc.querySelector("dialog") ?? doc.documentElement;
      fit(dialog);
      // A control that widens, as a list does once it holds its choices,
      // changes no part's size: the part keeps the frame's width and the
      // control runs past it. So every element is watched.
      const observer = new win.ResizeObserver(() => fit(dialog));
      for (const el of [...dialog.children, ...dialog.querySelectorAll("*")]) {
        observer.observe(el);
      }
    },
    { once: true }
  );
}

/**
 * The controls whose width is their own, which a dialog measured before
 * they filled can leave running past its frame. A tree or a box takes the
 * frame's width and widens with it, so it never counts.
 */
const OWN_WIDTH = "menulist, button, input, select, textarea, checkbox, radio";

/**
 * Widens the frame of one of Firefox's dialogs, and its box, while a
 * control (`OWN_WIDTH`) reaches past the frame, by as much as the control
 * and the dialog's padding need. `SubDialog.resizeHorizontally` sizes the
 * frame to the page's `scrollWidth` once, at load, and `resizeBy`, which
 * `SubDialog` replaces, moves only the height.
 *
 * @param {Window} win The dialog's window.
 * @param {Element} dialog
 */
function widen(win, dialog) {
  let right = 0;
  for (const el of dialog.querySelectorAll(OWN_WIDTH)) {
    right = Math.max(right, el.getBoundingClientRect().right);
  }
  const padding =
    parseFloat(win.getComputedStyle(dialog).paddingInlineEnd) || 0;
  const delta = Math.ceil(right + padding - win.innerWidth);
  if (delta <= 0) {
    return;
  }
  const frame = win.frameElement;
  const box = frame.closest(".dialogBox");
  frame.style.width = `${frame.getBoundingClientRect().width + delta}px`;
  if (box) {
    const least =
      parseFloat(box.documentGlobal.getComputedStyle(box).minWidth) || 0;
    box.style.minWidth = `${Math.max(least, box.getBoundingClientRect().width) + delta}px`;
  }
}

/**
 * Fits the box `doc` is shown in to the card the page draws: a
 * `sval-dialog`, or for Firefox's dialogs the root (`pages/dialog.css`).
 * Does nothing for a page outside a modal box.
 *
 * @param {Document} doc
 * @returns {boolean} Whether the page is in a modal box.
 */
export function fitFrame(doc) {
  const frame = doc.defaultView.frameElement;
  const box = frame?.closest(".dialogBox");
  if (!box) {
    return false;
  }
  const browserRoot = frame.ownerDocument.documentElement;
  const root = doc.documentElement;
  for (const name of THEME_ATTRIBUTES) {
    const value = browserRoot.getAttribute(name);
    if (value === null) {
      root.removeAttribute(name);
    } else {
      root.setAttribute(name, value);
    }
  }
  const panel = frame.documentGlobal.SvalPanel;
  const state = stateOf(doc);
  const settings = overSettings(frame);
  root.toggleAttribute("data-sval-settings", settings);
  // A page drawn in colours of its own, as first run is, takes none of the
  // window's: they would reach only the parts it shares with dialogs, such
  // as their buttons and fields.
  const tinted =
    !settings &&
    !root.hasAttribute("data-sval-own-colors") &&
    browserRoot.hasAttribute("data-sval-tint");
  state.color = tinted ? (panel?.windowColor ?? null) : null;
  state.transparency = tinted ? (panel?.windowLook?.transparency ?? 0) : 0;
  // Whether the window can see through, whatever it shows now, so a
  // Workspace's dialog previews a transparency on a window that is solid.
  state.seeThrough = panel?.seeThrough() ?? null;
  const card = doc.querySelector("sval-dialog");
  state.frosted =
    !!card &&
    card.tone !== "critical" &&
    !card.hasAttribute("solid") &&
    !frame.closest(".tab-dialog-box") &&
    !!state.seeThrough &&
    browserRoot.hasAttribute("data-sval-see-through") &&
    state.transparency > 0;
  paintTint(doc);
  // The box takes the card's edge, and an opaque card's fill.
  shapeDialogBox(card ?? root);
  if (state.frosted) {
    // A frosted card is clear, so the box takes the window's fill and blur
    // again.
    paintTint(doc);
  }
  if (card) {
    track(card);
  }
  return true;
}
