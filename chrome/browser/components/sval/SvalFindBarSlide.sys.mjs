/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Find in Page's bar opening and closing: the page slides down off the bar,
 * which fades in where it stands, and back up over it.
 *
 * Every frame is a transform or an opacity, which the compositor runs
 * without the main thread. The page keeps its full height throughout, so it
 * is laid out once: at the end of opening and at the start of closing. A
 * page resized as the bar grew would lay itself out at each step.
 *
 * While the bar slides it carries `sval-sliding`, which lays the page's box
 * over the bar (`sval-find-bar.css`), and a closed bar stays in the layout
 * until the slide ends.
 */

const DURATION_MS = 180;
/** `--sval-ease` (`sval-header.css`). */
const EASING = "cubic-bezier(0.22, 0.8, 0.24, 1)";

/**
 * Per bar, how to end the slide under way, and how far open it stands.
 *
 * @type {WeakMap<Element, {end: Function, openness: Function}>}
 */
const slides = new WeakMap();

/**
 * Slides `findBar` whenever it opens or closes.
 *
 * @param {Element} findBar A tab's find bar, in its `.browserContainer`.
 */
export function slideFindBar(findBar) {
  for (const type of ["findbaropen", "findbarclose"]) {
    findBar.addEventListener(type, () => slide(findBar));
  }
}

/**
 * Slides the bar to the state it was just given, from where it stands.
 *
 * @param {Element} findBar
 */
function slide(findBar) {
  const win = findBar.documentGlobal;
  const shown = !findBar.hidden;
  const running = slides.get(findBar);
  const from = running?.openness() ?? (shown ? 0 : 1);
  running?.end();

  const container = findBar.parentElement;
  const page = container?.querySelector(":scope > .browserStack > browser");
  if (
    !page?.docShellIsActive ||
    findBar.hasAttribute("noanim") ||
    win.matchMedia("(prefers-reduced-motion: reduce)").matches ||
    // A letterboxed page must not learn whether the user prefers reduced
    // motion, which the time of its resize would tell it.
    container.closest(".letterboxing") ||
    // Zero-G's room above the page (`SvalZeroGRoom`) would cover the bar.
    container.hasAttribute("sval-zero-g-room")
  ) {
    return;
  }

  findBar.setAttribute("sval-sliding", "true");
  const height = findBar.getBoundingClientRect().height;
  const panel = container.parentElement;
  panel.style.setProperty("--sval-find-slide-h", `${height}px`);
  const to = shown ? 1 : 0;
  const animate = (element, property, value, pseudoElement) =>
    element.animate(
      { [property]: [value(from), value(to)] },
      {
        duration: DURATION_MS,
        easing: EASING,
        fill: "forwards",
        pseudoElement,
      }
    );
  // The element whose `::after` draws the page's edge: the container in a
  // Quick Peek's card (`sval-quick-peek.css`), else the tab's panel.
  const framed = panel.classList.contains("sval-quick-peek-panel")
    ? container
    : panel;
  const moving = animate(page, "translate", open => `0 ${open * height}px`);
  const animations = [
    moving,
    animate(
      framed,
      "translate",
      open => `0 ${(open - 1) * height}px`,
      "::after"
    ),
    animate(findBar, "opacity", open => open),
  ];

  const end = () => {
    slides.delete(findBar);
    findBar.removeAttribute("sval-sliding");
    panel.style.removeProperty("--sval-find-slide-h");
    for (const animation of animations) {
      animation.cancel();
    }
  };
  slides.set(findBar, {
    end,
    openness: () => parseFloat(win.getComputedStyle(findBar).opacity),
  });
  moving.addEventListener("finish", end);
}
