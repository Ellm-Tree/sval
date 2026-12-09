/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Workspace panel's page turn: how a window moves from one workspace to
 * the next (spec §10.7). What the panel draws of one workspace, its pins,
 * the header and its tab list, is a page. A switch slides the page left out
 * of the panel and the next one in after it, the way the switcher's order
 * runs between them, and passes the window's colour from the one to the
 * other as they slide. A trackpad swipe moves the page with its fingers,
 * with the next workspace's page beside it, and a switch it makes slides on
 * from where the fingers let go (`SvalPanelSwitcher`).
 *
 * A view transition would draw this from snapshots, but Gecko paints none
 * of its snapshots in the browser window's own document. So the page left
 * is kept as a copy, and a swipe's next page is drawn ahead, each inert and
 * hidden from assistive technology. Pages move by transform alone, which
 * the compositor runs, and the panel clips them while a switch lasts
 * (`sval-panel.css`, `data-sval-switching`). Each page keeps its own
 * layout, so a workspace with more or fewer pins moves nothing up or down.
 *
 * The panel makes one of these for its window.
 */

import { SvalColor } from "moz-src:///browser/components/sval/SvalColor.sys.mjs";

const HTML_NS = "http://www.w3.org/1999/xhtml";

/**
 * How long a switch no swipe started holds both pages where its slide
 * starts, in ms: two frames, the first of which draws the new page
 * ({@link SvalPanelSlide#slide}).
 */
const FIRST_FRAME_MS = 33;

/**
 * What the slide reads of its panel, and asks of it.
 *
 * @typedef {object} SlideHost
 * @property {object} els The panel's elements: `root`, `page` and `tree`
 *   among them.
 * @property {() => ?object} look The window's own look
 *   (`SvalColor.windowLook`), or null for an untinted window.
 * @property {(id: string) => ?object} lookOf The look workspace `id` wears.
 * @property {(id: string) => Element[]} drawPage Workspace `id`'s page as
 *   the panel would draw it, detached: its pins where it has any, the header
 *   and its tab list.
 * @property {(id: ?string) => void} wear Has the window wear workspace
 *   `id`'s look for a moment, or its own again for null.
 * @property {(id: string) => boolean} forward Whether workspace `id` lies
 *   toward the end of the switcher's list from the one the window shows.
 */

/** One window's page turn. */
export class SvalPanelSlide {
  #window;

  /** @type {SlideHost} */
  #host;

  /**
   * A swipe's drag, and once its fingers let go into a switch, its slide:
   * `{ id, offset, page, share, worn, release }`. The workspace it would
   * go to, how far its fingers have moved the page, signed as a
   * `translateX`, that workspace's page beside it, how much of the panel
   * the page has crossed, whether the window wears that workspace's look,
   * and the let-go slide's clock and animations ({@link release}).
   */
  #swipe = null;

  /** The slide a switch starts once the panel draws where it goes. */
  #pending = null;

  /** A let-go page's way back, until it is back. */
  #springing = null;

  /**
   * The root's mix of the window's colour and the colour of the workspace
   * it goes to: `{ id, share }`, how far it has gone ({@link #blendTo}).
   */
  #blend = null;

  /**
   * @param {Window} win The panel's chrome window.
   * @param {SlideHost} host
   */
  constructor(win, host) {
    this.#window = win;
    this.#host = host;
  }

  /**
   * A switch's length and curve, as `sval-panel.css` sets them for the
   * slide, the window's colour and the strip.
   *
   * @returns {{duration: number, easing: string}}
   */
  timing() {
    const style = this.#window.getComputedStyle(this.#root);
    return {
      duration: parseFloat(style.getPropertyValue("--sval-switch-duration")),
      easing: style.getPropertyValue("--ease-switch").trim(),
    };
  }

  /**
   * Whether the page is moving on its own: a switch's slide, a let-go
   * swipe's, or a let-go page's way back. A swipe that starts then would
   * draw a page over the one moving, so it moves nothing
   * (`SvalPanelSwitcher`).
   *
   * @returns {boolean}
   */
  get settling() {
    return (
      this.#root.matches(":is([data-sval-switching], [data-sval-swiping])") ||
      !!this.#springing
    );
  }

  /**
   * Moves the page with a swipe's fingers, `offset` pixels off its place,
   * and draws workspace `id`'s page beside it, coming in from the side the
   * swipe would bring it from. The window's colour moves toward `id`'s by
   * the share of the panel the page has crossed (`SvalColor.blendedRoot`),
   * with the fingers.
   *
   * Past halfway the window wears `id`'s look: its bars, its fields, its
   * text and the backing a see-through window shows through, which then
   * show at full pan as they do once the window shows `id`. Each is
   * inherited by every element, so they change once, where the root's own
   * colour is half way between the two, rather than with every move.
   *
   * @param {?string} id The workspace the swipe would go to, or null for
   *   none.
   * @param {number} offset How far the page stands off its place, in CSS
   *   pixels, signed as a `translateX`.
   */
  drag(id, offset) {
    this.#root.setAttribute("data-sval-swiping", "");
    if (this.#swipe?.id !== id) {
      this.#dropSwipe();
    }
    for (const part of this.#parts()) {
      part.style.transform = `translateX(${offset}px)`;
    }
    if (this.#swipe?.id !== id) {
      this.#swipe = id
        ? {
            id,
            offset,
            page: this.#pageOf(this.#host.drawPage(id)),
            share: 0,
            worn: false,
            release: null,
          }
        : null;
    }
    const swipe = this.#swipe;
    if (!swipe) {
      return;
    }
    swipe.offset = offset;
    const width = this.#width;
    swipe.page.style.transform = `translateX(${(offset < 0 ? width : -width) + offset}px)`;
    swipe.share = Math.min(1, Math.abs(offset) / width);
    const blend = this.#blendTo(id);
    if (blend) {
      blend.share = swipe.share;
      this.#root.style.setProperty(
        "--sval-switch-mix",
        `${swipe.share * 100}%`
      );
    }
    const wear = swipe.share >= 0.5;
    if (wear !== swipe.worn) {
      swipe.worn = wear;
      this.#host.wear(wear ? id : null);
    }
  }

  /**
   * Puts a swipe's page back where it rests, and away what {@link drag}
   * drew, as its fingers let go short of a switch: sliding back over a
   * switch's time and curve, or at once where motion is reduced.
   *
   * @param {boolean} animate
   */
  letGo(animate) {
    const moved = this.#parts().map(part => {
      const from = part.style.transform;
      part.style.removeProperty("transform");
      return [part, from];
    });
    this.#root.removeAttribute("data-sval-swiping");
    const swipe = this.#swipe;
    this.#swipe = null;
    if (swipe?.worn) {
      this.#host.wear(null);
    }
    if (!animate) {
      swipe?.page.remove();
      this.#endBlend();
      return;
    }
    const timing = this.timing();
    const animations = moved
      .filter(([, from]) => from)
      .map(([part, from]) =>
        part.animate([{ transform: from }, { transform: "none" }], timing)
      );
    const blend = this.#blend;
    if (swipe) {
      const width = this.#width;
      animations.push(
        swipe.page.animate(
          [
            { transform: swipe.page.style.transform },
            { transform: `translateX(${swipe.offset < 0 ? width : -width}px)` },
          ],
          { ...timing, fill: "forwards" }
        )
      );
      if (blend) {
        animations.push(
          this.#root.animate(
            [
              { "--sval-switch-mix": `${blend.share * 100}%` },
              { "--sval-switch-mix": "0%" },
            ],
            { ...timing, fill: "forwards" }
          )
        );
      }
    }
    const springing = Promise.allSettled(animations.map(a => a.finished));
    this.#springing = springing;
    springing.then(() => {
      if (this.#springing === springing) {
        this.#springing = null;
      }
      swipe?.page.remove();
      if (blend && this.#blend === blend) {
        this.#endBlend();
      }
    });
  }

  /**
   * Slides the pages on from where a swipe's fingers let go into a switch
   * to workspace `id`, the moment they do: the page out, the swipe's page
   * of `id` in, and the window's colour on to `id`'s. The switch draws
   * `id`'s page some frames later, and a slide that waited for it would
   * stand still in between. Every animation runs on the let-go's clock,
   * which the switch's slide keeps ({@link leave}), so the page it draws
   * takes the one drawn ahead's place where that has got to.
   *
   * @param {string} id The workspace the swipe goes to.
   */
  release(id) {
    const swipe = this.#swipe;
    if (swipe?.id !== id) {
      return;
    }
    const width = this.#width;
    const release = {
      across: swipe.offset < 0 ? width : -width,
      offset: swipe.offset,
      startTime: this.#window.document.timeline.currentTime,
      timing: this.timing(),
      animations: [],
      mix: null,
    };
    for (const part of this.#parts()) {
      release.animations.push(this.#slideOut(part, release));
      part.style.removeProperty("transform");
    }
    const coming = swipe.page.animate(
      [
        { transform: `translateX(${release.across + release.offset}px)` },
        { transform: "none" },
      ],
      { ...release.timing, fill: "forwards" }
    );
    coming.startTime = release.startTime;
    release.animations.push(coming);
    if (this.#blend?.id === id) {
      release.mix = this.#root.animate(
        [
          { "--sval-switch-mix": `${this.#blend.share * 100}%` },
          { "--sval-switch-mix": "100%" },
        ],
        { ...release.timing, fill: "forwards" }
      );
      release.mix.startTime = release.startTime;
    }
    swipe.release = release;
  }

  /**
   * Readies the slide of a switch to workspace `id`, from the panel as it
   * still shows the workspace being left (`SvalWindowWorkspace`): the page
   * left is kept as a copy. `play` starts the slide where nothing has
   * started it yet, and gives what settles once it ends and what stops it;
   * `end` puts away what this set up, played or not.
   *
   * The slide starts in the frame that first draws workspace `id`
   * ({@link drawn}), which carries its rows, its pins and its colour. That
   * draw comes as the hand-over selects one of its tabs, and the hand-over
   * can go on after it, restoring the rest. A slide started only once the
   * switch had finished would leave the two pages drawn over each other
   * until then.
   *
   * @param {string} id The workspace switched to.
   * @param {{step: number}} [swipe] The swipe that made the switch, where
   *   one did: one that wraps round the list still turns the way the
   *   fingers went.
   * @returns {{play: () => {finished: Promise<void>, cancel: () => void},
   *   end: () => void}}
   */
  leave(id, swipe) {
    const dragged = this.#swipe?.id === id ? this.#swipe : null;
    const release = dragged?.release ?? null;
    let forward = swipe ? swipe.step > 0 : this.#host.forward(id);
    if (this.#window.document.dir === "rtl") {
      forward = !forward;
    }
    const across = release?.across ?? (forward ? this.#width : -this.#width);
    const offset = release?.offset ?? 0;

    const copy = this.#pageOf(
      [...this.#host.els.page.children].map(part => part.cloneNode(true))
    );
    copy.style.transform = `translateX(${offset}px)`;
    // A copy has no scroll position of its own.
    copy.querySelector(".sval-tree").scrollTop = this.#host.els.tree.scrollTop;
    const copySlide = release ? this.#slideOut(copy, release) : null;
    const blend = this.#blendTo(id);

    let playing = null;
    const start = () => {
      if (!playing) {
        this.#pending = null;
        playing = release
          ? this.#land(dragged, copySlide)
          : this.#slide(copy, across, blend);
      }
      return playing;
    };
    this.#pending = { id, start };
    return {
      play: start,
      end: () => {
        if (this.#pending?.start === start) {
          this.#pending = null;
        }
        copy.remove();
        // A switch that never drew the workspace, as one to a workspace
        // another window shows, leaves the window where it was.
        if (release && this.#swipe === dragged) {
          this.#dropSwipe();
        }
        this.#endBlend();
      },
    };
  }

  /**
   * Starts the slide a switch readied ({@link leave}) as the panel draws
   * workspace `id`.
   *
   * @param {?string} id The workspace the panel has drawn.
   */
  drawn(id) {
    if (this.#pending?.id === id) {
      this.#pending.start();
    }
  }

  /**
   * Puts away what a swipe left once the switch it made has run: its page,
   * the look it wore and its mark, where the switch drew nothing to take
   * their place.
   */
  done() {
    this.#dropSwipe();
    this.#root.removeAttribute("data-sval-swiping");
  }

  get #root() {
    return this.#window.document.documentElement;
  }

  /** The panel's width, which a page crosses. */
  get #width() {
    return this.#host.els.root.offsetWidth || 1;
  }

  /**
   * What moves of the panel's own page: the page itself
   * (`SvalPanel._els.page`), which holds its pins, the header and its tab
   * list. The tab list scrolls, and is never moved itself.
   *
   * @returns {Element[]}
   */
  #parts() {
    return [this.#host.els.page];
  }

  /**
   * Lays `parts` out as a page over the panel's own, in its place and laid
   * out as it is, inert and hidden from assistive technology: the copy a
   * switch slides out, or the page a swipe would go to.
   *
   * @param {Element[]} parts The page's parts, top to bottom.
   * @returns {Element} the page, in the panel.
   */
  #pageOf(parts) {
    const { page: own, root } = this.#host.els;
    const page = this.#window.document.createElementNS(HTML_NS, "div");
    page.className = "sval-page sval-page-leaving";
    page.setAttribute("aria-hidden", "true");
    page.inert = true;
    for (const part of parts) {
      for (const named of [part, ...part.querySelectorAll("[id]")]) {
        named.removeAttribute("id");
      }
      part.removeAttribute("role");
      page.append(part);
    }
    Object.assign(page.style, {
      top: `${own.offsetTop}px`,
      width: `${own.offsetWidth}px`,
      height: `${own.offsetHeight}px`,
    });
    root.append(page);
    return page;
  }

  /**
   * The slide of a switch no swipe started: the copy of the page left out
   * and the page drawn in, `across` pixels apart, with the colour.
   *
   * Both pages stand where the slide starts while the frame that first
   * draws the new one paints, a delay of {@link FIRST_FRAME_MS}. That frame
   * draws a whole page anew, and a slide already under way would be most
   * of a tenth of a second along by the time it shows, which the eye reads
   * as a jump. The delay is the animations' own, so the slide ends however
   * seldom a hidden window draws.
   *
   * @param {Element} copy
   * @param {number} across
   * @param {?{share: number}} blend
   * @returns {{finished: Promise<void>, cancel: () => void}}
   */
  #slide(copy, across, blend) {
    this.#dropSwipe();
    const parts = this.#parts();
    const timing = {
      ...this.timing(),
      delay: FIRST_FRAME_MS,
      fill: "both",
    };
    const animations = [
      copy.animate(
        [{ transform: "none" }, { transform: `translateX(${-across}px)` }],
        timing
      ),
      ...parts.map(part =>
        part.animate(
          [{ transform: `translateX(${across}px)` }, { transform: "none" }],
          { ...timing, fill: "backwards" }
        )
      ),
    ];
    if (blend) {
      animations.push(
        this.#root.animate(
          [
            { "--sval-switch-mix": `${blend.share * 100}%` },
            { "--sval-switch-mix": "100%" },
          ],
          timing
        )
      );
    }
    // An animation draws nothing until it is ready, a frame on, so the
    // pages stand where it starts them until then.
    for (const part of parts) {
      part.style.transform = `translateX(${across}px)`;
    }
    Promise.allSettled(animations.map(a => a.ready)).then(() => {
      for (const part of parts) {
        part.style.removeProperty("transform");
      }
    });
    return {
      finished: Promise.allSettled(animations.map(a => a.finished)).then(
        () => {}
      ),
      cancel: () => animations.forEach(animation => animation.cancel()),
    };
  }

  /**
   * Lands a let-go swipe's slide once the switch has drawn the workspace it
   * goes to: the page drawn comes in on the let-go's clock, where the page
   * drawn ahead has got to, and takes its place ({@link release}).
   *
   * @param {object} swipe The let-go swipe ({@link #swipe}).
   * @param {Animation} copySlide The copy of the page left, sliding out.
   * @returns {{finished: Promise<void>, cancel: () => void}}
   */
  #land(swipe, copySlide) {
    const { release } = swipe;
    release.animations.forEach(animation => animation.cancel());
    // The switch has drawn the workspace's own look, which the swipe wore.
    swipe.page.remove();
    if (this.#swipe === swipe) {
      this.#swipe = null;
    }
    const animations = [copySlide];
    for (const part of this.#parts()) {
      const animation = part.animate(
        [
          { transform: `translateX(${release.across + release.offset}px)` },
          { transform: "none" },
        ],
        release.timing
      );
      animation.startTime = release.startTime;
      animations.push(animation);
    }
    if (release.mix) {
      animations.push(release.mix);
    }
    return {
      finished: Promise.allSettled(animations.map(a => a.finished)).then(
        () => {}
      ),
      cancel: () => animations.forEach(animation => animation.cancel()),
    };
  }

  /**
   * Slides `el` out of the panel on a let-go swipe's clock.
   *
   * @param {Element} el A part of the page, or the copy of it.
   * @param {object} release The let-go slide ({@link release}).
   * @returns {Animation}
   */
  #slideOut(el, release) {
    const animation = el.animate(
      [
        { transform: `translateX(${release.offset}px)` },
        { transform: `translateX(${-release.across}px)` },
      ],
      { ...release.timing, fill: "forwards" }
    );
    animation.startTime = release.startTime;
    return animation;
  }

  /**
   * Puts a swipe's drag away at once: its page, the look it wore and the
   * colour it mixed in, and the page back in its place.
   */
  #dropSwipe() {
    const swipe = this.#swipe;
    if (!swipe) {
      return;
    }
    this.#swipe = null;
    // A let-go slide that no switch landed holds the page off the panel.
    swipe.release?.animations.forEach(animation => animation.cancel());
    swipe.release?.mix?.cancel();
    for (const part of this.#parts()) {
      part.style.removeProperty("transform");
    }
    if (swipe.worn) {
      this.#host.wear(null);
    }
    if (this.#blend?.id === swipe.id) {
      this.#endBlend();
    }
    swipe.page.remove();
  }

  /**
   * Has the root paint the mix of the window's colour and workspace `id`'s
   * (`SvalColor.blendedRoot`), at the share `--sval-switch-mix` says, which
   * starts where the last blend toward `id` left it. Null, and nothing
   * painted, where either window is untinted.
   *
   * @param {string} id The workspace the window is going to.
   * @returns {?{id: string, share: number}}
   */
  #blendTo(id) {
    if (this.#blend?.id === id) {
      return this.#blend;
    }
    this.#endBlend();
    const paint = SvalColor.blendedRoot(
      this.#host.look(),
      this.#host.lookOf(id),
      "var(--sval-switch-mix)"
    );
    if (!paint) {
      return null;
    }
    const root = this.#root;
    root.style.setProperty("--sval-blend-image", paint.image);
    root.style.setProperty("--sval-blend-color", paint.color);
    root.style.setProperty("--sval-switch-mix", "0%");
    root.setAttribute("data-sval-blend", "");
    this.#blend = { id, share: 0 };
    return this.#blend;
  }

  /** Hands the root back its own paint ({@link #blendTo}). */
  #endBlend() {
    if (!this.#blend) {
      return;
    }
    this.#blend = null;
    const root = this.#root;
    root.removeAttribute("data-sval-blend");
    for (const name of [
      "--sval-blend-image",
      "--sval-blend-color",
      "--sval-switch-mix",
    ]) {
      root.style.removeProperty(name);
    }
    for (const animation of root.getAnimations()) {
      if (animation.effect.getKeyframes()[0]?.["--sval-switch-mix"]) {
        animation.cancel();
      }
    }
  }
}
