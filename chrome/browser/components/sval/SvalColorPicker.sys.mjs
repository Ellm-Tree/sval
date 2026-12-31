/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The colour section a Workspace or group is coloured with:
 * the presets, a custom colour, and a Workspace's transparency. The
 * Workspace dialog (`workspace-form.js`) and first run's Workspace step draw
 * it; its look is `sval-color-picker.css`, in the colours its host gives it.
 *
 * A Workspace's presets are two rows: each preset's dark version, then its
 * light one (`SvalColor.presetVersion`). A custom colour is picked on a
 * wheel, hue round it and intensity out from its centre, painted at the
 * chosen shade. Shade runs over every lightness `SvalColor` lets body text
 * meet its target on, dark to light, so every colour the wheel and Shade
 * reach passes, and the text changes side where Shade crosses from the deep
 * colours to the pale ones. A group's presets are one row, and its custom
 * colour is picked on the same wheel and Shade, as a block of its own
 * lightness. It may run to a second colour: the Gradient row's Start and
 * End segments, over Shade beside the wheel, say which of the two the
 * wheel and Shade edit. On a desktop whose theme Sval takes, a Workspace's
 * section has a switch for whether its window starts from the theme's
 * background, and the colour picked is then the one the window runs to.
 * A live sample of the group's block on its window stands above the
 * swatches for every colour, drawn by the panel's own rows
 * (`SvalPanel.applyAccent`), since the dialog keeps the window's look.
 *
 * Pure DOM: the host's document makes the elements, so the picker draws in a
 * dialog's page and in the browser window alike.
 */

import { SvalColor } from "moz-src:///browser/components/sval/SvalColor.sys.mjs";
import { windowColor } from "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/panel.ftl");

const HTML_NS = "http://www.w3.org/1999/xhtml";

// The wheel's canvas, in pixels, at twice the size CSS draws it
// (`sval-color-picker.css`), so it stays sharp on a high-density screen.
const WHEEL = 300;

// The wheel is painted from lightnesses worked out on a grid of this many
// hue steps and chroma steps, and blended between them.
const GRID_H = 48;
const GRID_C = 10;

// The wheel's pixels are blended from colours worked out on a grid of this
// many hue steps and chroma steps.
const FINE_H = 120;
const FINE_C = 30;

let wheelPixelTable = null;

/**
 * Where each of the wheel's pixels falls on the fine grid, worked out once:
 * its byte offset in the image and the grid cell it blends from, and its
 * place in that cell.
 *
 * @returns {{at: Int32Array, weights: Float32Array, count: number}}
 */
function wheelPixels() {
  if (wheelPixelTable) {
    return wheelPixelTable;
  }
  const at = new Int32Array(WHEEL * WHEEL * 2);
  const weights = new Float32Array(WHEEL * WHEEL * 2);
  const R = WHEEL / 2;
  let count = 0;
  for (let y = 0; y < WHEEL; y++) {
    for (let x = 0; x < WHEEL; x++) {
      const dx = x + 0.5 - R;
      const dy = R - (y + 0.5);
      const r = Math.hypot(dx, dy) / R;
      if (r > 1) {
        continue;
      }
      const h = ((Math.atan2(dy, dx) * 180) / Math.PI + 360) % 360;
      const fa = (h / 360) * FINE_H;
      const fb = r * FINE_C;
      const a0 = Math.min(FINE_H - 1, Math.floor(fa));
      const b0 = Math.min(FINE_C - 1, Math.floor(fb));
      at[2 * count] = (y * WHEEL + x) * 4;
      at[2 * count + 1] = a0 * (FINE_C + 1) + b0;
      weights[2 * count] = fa - a0;
      weights[2 * count + 1] = fb - b0;
      count++;
    }
  }
  wheelPixelTable = { at, weights, count };
  return wheelPixelTable;
}

// A slider thumb's centre travels this far in from each end of its track.
const THUMB_INSET = 9;

const clamp = (v, lo = 0, hi = 1) => Math.min(hi, Math.max(lo, v));

/**
 * The lightnesses of one side of a Workspace colour's shades, or the other
 * side's where it has none.
 *
 * @param {number} h
 * @param {number} c
 * @param {"pale"|"deep"} band
 * @param {boolean} more
 * @returns {number[]}
 */
function bandList(h, c, band, more) {
  const b = SvalColor.bands(h, c, more);
  return b[band].length ? b[band] : b[band === "pale" ? "deep" : "pale"];
}

/**
 * The lightness a shade gives hue `h` and chroma `c`. A shade is a band and
 * a place in it, `frac` 0 its lightest and 1 its darkest, so moving on the
 * wheel keeps the place and the text's side wherever the colour allows.
 *
 * @param {number} h
 * @param {number} c
 * @param {{band: string, frac: number}} shade
 * @param {boolean} more
 * @returns {number|undefined}
 */
function lightnessOf(h, c, { band, frac }, more) {
  const Ls = bandList(h, c, band, more);
  return Ls[Math.round((1 - frac) * (Ls.length - 1))];
}

/**
 * Every shade of hue `h` and chroma `c`, darkest first.
 *
 * @param {number} h
 * @param {number} c
 * @param {boolean} more
 * @returns {Array<{band: string, frac: number, l: number}>}
 */
function shadesOf(h, c, more) {
  const b = SvalColor.bands(h, c, more);
  const place = (band, Ls) =>
    Ls.map((l, i) => ({
      band,
      l,
      frac: Ls.length > 1 ? 1 - i / (Ls.length - 1) : 0,
    }));
  return [...place("deep", b.deep), ...place("pale", b.pale)];
}

// A drag on the ring snaps to each multiple of `SNAP_EVERY` degrees from
// `SNAP_WITHIN` degrees either side of it.
const SNAP_EVERY = 45;
const SNAP_WITHIN = 4;

/**
 * Where an added end colour's hue falls in the arc it may take: `next()`
 * gives a number in [0, 1). A test replaces `next` to fix the hue.
 */
export const endHue = {
  next: () => Math.random(),
};

/**
 * Timings of each drag on the wheel or a slider, for comparing how fast
 * machines draw the picker: what each step costs in the picker, the dialog
 * and the window, and how often the window draws a frame. Off unless
 * `browser.sval.colorPicker.timing` is set. Each drag's summary goes to the
 * Browser Console and to `sval-picker-timing.txt` in the profile. They hold
 * times and counts only.
 */
export const pickerTiming = {
  /** The drag being timed, or null. */
  _drag: null,

  /**
   * Starts timing a drag, when timing is on.
   *
   * @param {string} what The control dragged.
   * @param {Window} win The picker's window, whose frames are counted.
   */
  start(what, win) {
    if (!Services.prefs.getBoolPref("browser.sval.colorPicker.timing", false)) {
      return;
    }
    const drag = {
      what,
      began: ChromeUtils.now(),
      events: 0,
      stages: {},
      frames: [],
    };
    this._drag = drag;
    let last = ChromeUtils.now();
    const tick = () => {
      if (this._drag !== drag) {
        return;
      }
      const now = ChromeUtils.now();
      drag.frames.push(now - last);
      last = now;
      win.requestAnimationFrame(tick);
    };
    win.requestAnimationFrame(tick);
  },

  /** Counts a pointer event the drag received. */
  event() {
    if (this._drag) {
      this._drag.events++;
    }
  },

  /**
   * Runs `fn`, adding its time to `stage` while a drag is timed.
   *
   * @param {string} stage
   * @param {Function} fn
   * @returns {*} what `fn` returns.
   */
  time(stage, fn) {
    const drag = this._drag;
    if (!drag) {
      return fn();
    }
    const t0 = ChromeUtils.now();
    try {
      return fn();
    } finally {
      (drag.stages[stage] ??= []).push(ChromeUtils.now() - t0);
    }
  },

  /**
   * Times the style and layout `doc` has pending, as `stage`, while a drag
   * is timed. Reading a box makes Gecko do now what the next frame would.
   *
   * @param {string} stage
   * @param {Document} doc
   */
  flush(stage, doc) {
    if (this._drag) {
      this.time(stage, () => doc.documentElement.getBoundingClientRect());
    }
  },

  /** Ends the drag and reports it. */
  end() {
    const drag = this._drag;
    if (!drag) {
      return;
    }
    this._drag = null;
    const sum = list => list.reduce((a, b) => a + b, 0);
    const stat = list =>
      list.length
        ? `n=${list.length} avg=${(sum(list) / list.length).toFixed(1)} max=${Math.max(...list).toFixed(1)}`
        : "n=0";
    const lines = [
      `${new Date().toISOString()} ${drag.what} drag, ${Services.appinfo.OS}: ` +
        `${(ChromeUtils.now() - drag.began).toFixed(0)} ms, ${drag.events} pointer events`,
      ...Object.entries(drag.stages).map(
        ([stage, list]) => `  ${stage} ms: ${stat(list)}`
      ),
      `  frame interval ms: ${stat(drag.frames.slice(1))}`,
    ];
    const report = lines.join("\n");
    Services.console.logStringMessage(`Sval picker timing\n${report}`);
    IOUtils.writeUTF8(
      PathUtils.join(PathUtils.profileDir, "sval-picker-timing.txt"),
      report + "\n",
      { mode: "append" }
    ).catch(() => {});
  },
};

/**
 * One colour section, bound to the element it fills.
 */
export class SvalColorPicker {
  /**
   * @param {Element} root An empty element the picker fills.
   * @param {object} options
   * @param {"workspace"|"group"} options.kind
   * @param {string|object|null} [options.color] A filtered colour.
   * @param {number} [options.transparency] A Workspace's, as stored.
   * @param {Function} options.context Answers `{scheme, more, on,
   *   seeThrough}`: the appearance and contrast the colours are drawn for,
   *   for a group the window its block sits on (`SvalColor.groupBlock`), and
   *   the material a window shows what is behind it through, or null
   *   (`SvalColor.seeThroughMaterial`).
   * @param {Function} [options.whySolid] Answers what keeps a Workspace's
   *   window solid (`SvalTransparency.whySolid`), said under Transparency.
   * @param {Function} [options.onOpenSettings] Opens Settings where
   *   transparency is turned off there. No link without it.
   * @param {string} [options.labelId] The id the section's label takes.
   * @param {Function} [options.onChange] Called with `{color, transparency,
   *   done}` on each change; `done` is false while a drag goes on.
   * @param {object} [options.preview] For a group, what draws the sample of
   *   its block: `paint(row, color)` gives a row its accent as the panel's
   *   rows take it, `name()` is the group's name as the sample shows it,
   *   `tab` a tab's, and `window` `{alpha, on}` the window the block is
   *   drawn for: the share of its colour a block lets through, and its
   *   block surface (`SvalPanel.blockWindow`). No sample without it.
   * @param {number[]} [options.desktop] For a Workspace on a desktop whose
   *   theme Sval takes, the theme's background (`SvalDesktopTheme`): the
   *   section then has a switch for whether the window starts from it.
   * @param {{own: true}|{a: number}|null} [options.desktopStart] The
   *   Workspace's desktop start on this device
   *   (`SvalLocalSettings.desktopStart`).
   */
  constructor(
    root,
    {
      kind,
      color = null,
      transparency = 0,
      context,
      labelId = "sval-nw-color-label",
      onChange = () => {},
      preview = null,
      desktop = null,
      desktopStart = null,
      whySolid = () => null,
      onOpenSettings = null,
    }
  ) {
    this._root = root;
    this._doc = root.ownerDocument;
    this._kind = kind;
    this._context = context;
    this._onChange = onChange;
    this._whySolid = whySolid;
    this._onOpenSettings = onOpenSettings;
    this._preview = kind === "group" ? preview : null;
    /** The desktop theme's background a Workspace's window may start from. */
    this._desktop = kind === "workspace" ? desktop : null;
    /**
     * @type {{own: true}|{a: number}|null} How the window takes the desktop
     *   theme, as a save keeps it on this device.
     */
    this.desktopStart = desktopStart;
    /** Which of the colour's two ends the wheel and Shade edit. */
    this._well = "start";
    /** @type {string|object|null} The chosen colour. */
    this.color = color;
    /** The colour the "+" swatch holds, kept while a preset is chosen. */
    this._custom = color && typeof color === "object" ? { ...color } : null;
    if (kind === "group") {
      this._custom = this._groupCustomFrom(color);
    }
    /** The swatch last chosen, while the colour is still its colour. */
    this._slot = null;
    /** The custom colour's shade, and the custom colour it belongs to. */
    this._shade = null;
    /** @type {number} The chosen transparency, as the person set it. */
    this.transparency = kind === "workspace" ? transparency || 0 : 0;
    /** The transparency the colour arrived with, kept where it can't draw. */
    this._heldTransparency = this.transparency;
    this._wheelKey = "";
    this._editable();
    this._build(labelId);
    this.refresh();
  }

  /**
   * @param {string} tag
   * @param {object} [attrs]
   * @param {...(Node|string)} children
   * @returns {Element}
   */
  _el(tag, attrs = {}, ...children) {
    const el = this._doc.createElementNS(HTML_NS, tag);
    for (const [name, value] of Object.entries(attrs)) {
      if (value !== null && value !== undefined) {
        el.setAttribute(name, value);
      }
    }
    el.append(...children);
    return el;
  }

  /**
   * The swatches, in order: `slot` names what each picks, `row` and `col`
   * its place in the grid.
   *
   * @returns {Array<{slot: string, label: string, row: number, col: number}>}
   */
  _slots() {
    const { PRESETS, PRESET_LABELS } = SvalColor;
    if (this._kind === "group") {
      return [
        { slot: "", label: text("panel-color-default") },
        ...PRESETS.map(name => ({ slot: name, label: PRESET_LABELS[name] })),
        { slot: "custom", label: text("panel-color-custom") },
      ].map((each, col) => ({ ...each, row: 1, col }));
    }
    return [
      { slot: "", label: text("panel-color-default"), row: 1, col: 0 },
      ...PRESETS.map((name, i) => ({
        slot: `dark:${name}`,
        label: text("panel-color-preset-dark", { color: PRESET_LABELS[name] }),
        row: 1,
        col: i + 1,
      })),
      // Under Sval Default, so the two that start from no preset stand
      // together.
      { slot: "custom", label: text("panel-color-custom"), row: 2, col: 0 },
      ...PRESETS.map((name, i) =>
        name === "black"
          ? {
              slot: "light:white",
              label: text("panel-color-white"),
              row: 2,
              col: i + 1,
            }
          : {
              slot: `light:${name}`,
              label: text("panel-color-preset-light", {
                color: PRESET_LABELS[name],
              }),
              row: 2,
              col: i + 1,
            }
      ),
    ];
  }

  _build(labelId) {
    const el = (...args) => this._el(...args);
    this._labelId = labelId;
    this._root.classList.add("sval-cp");
    this._root.dataset.kind = this._kind;
    // The section is a well with no visible heading or colour name: the
    // well is a group named Color, and each swatch keeps its own name, so a
    // screen reader still hears both (feeds spec §4).
    this._root.setAttribute("role", "group");
    this._root.setAttribute("aria-label", text("panel-color-label"));
    this._swatches = el("div", {
      class: "sval-nw-colors",
      role: "radiogroup",
      "aria-label": text("panel-color-label"),
      id: labelId,
    });
    for (const { slot, label, row, col } of this._slots()) {
      const swatch = el("button", {
        class: "sval-nw-swatch",
        type: "button",
        role: "radio",
        "aria-checked": "false",
        "aria-label": label,
        title: label,
        "data-slot": slot,
        "data-token": slot,
        "data-row": row,
        "data-col": col,
      });
      // Set through the CSSOM: a dialog's page forbids style attributes
      // (its Content-Security-Policy).
      swatch.style.gridArea = `${row} / ${col + 1}`;
      this._swatches.append(swatch);
    }
    this._swatches.addEventListener("click", event => {
      const swatch = event.target.closest?.(".sval-nw-swatch");
      if (swatch) {
        this._chooseSwatch(swatch);
      }
    });
    this._swatches.addEventListener("keydown", event =>
      this._onSwatchKey(event)
    );

    this._customBlock = el("div", { class: "sval-cp-custom" });
    this._canvas = el("canvas", {
      class: "sval-cp-wheel-paint",
      width: WHEEL,
      height: WHEEL,
    });
    this._knob = el("span", { class: "sval-cp-knob", "aria-hidden": "true" });
    this._wheel = el(
      "div",
      {
        class: "sval-cp-wheel",
        role: "slider",
        tabindex: "0",
        "aria-label": text("panel-color-wheel-label"),
        "aria-valuemin": "0",
        "aria-valuemax": "100",
      },
      this._canvas,
      this._knob
    );
    this._drag(this._wheel, (event, done) => this._wheelAt(event, done));
    this._wheel.addEventListener("keydown", event => this._onWheelKey(event));
    // The ring round the wheel, while the colour has an end: its knob is
    // where the gradient starts, and dragging it round turns the gradient.
    // The knob's arrow points the way the gradient runs, at the centre.
    this._ringKnob = el("span", {
      class: "sval-cp-ring-knob",
      "aria-hidden": "true",
    });
    // A tick at each angle a drag snaps to.
    const ticks = Array.from({ length: 360 / SNAP_EVERY }, (_, i) => {
      const tick = el("span", {
        class: "sval-cp-ring-tick",
        "aria-hidden": "true",
      });
      tick.style.setProperty("--sval-cp-tick", String(i * SNAP_EVERY));
      return tick;
    });
    this._ring = el(
      "div",
      {
        class: "sval-cp-ring",
        role: "slider",
        tabindex: "0",
        "aria-label": text("panel-color-angle-label"),
        "aria-valuemin": "0",
        "aria-valuemax": "359",
      },
      ...ticks,
      this._ringKnob
    );
    this._drag(this._ring, (event, done) => this._ringAt(event, done));
    this._ring.addEventListener("keydown", event => this._onRingKey(event));
    this._dial = el("div", { class: "sval-cp-dial" }, this._ring, this._wheel);
    // Shade, and a Workspace's Transparency, stand to the wheel's right.
    this._side = el("div", { class: "sval-cp-side" });
    this._shadeRow = this._slider(text("panel-color-shade"), {
      set: (x, done) => this._setShade(x, done),
      get: () => this._shadeAt().index / Math.max(1, this._shadeAt().count - 1),
      step: () => 1 / Math.max(1, this._shadeAt().count - 1),
    });
    if (this._kind === "group") {
      // Gradient, then Shade, in the column beside the wheel.
      this._sample = this._buildSample();
      this._side.append(this._buildWells(), this._shadeRow.row);
      this._customBlock.append(
        el("div", { class: "sval-cp-pick" }, this._dial, this._side)
      );
    } else {
      // Gradient over Shade, as a group's, with Transparency under them.
      this._gradientRow = this._buildWells();
      this._side.append(this._gradientRow, this._shadeRow.row);
      this._customBlock.append(this._dial, this._side);
    }

    this._transparencyRow = null;
    this._solidNote = null;
    if (this._kind === "workspace") {
      this._transparencyRow = this._slider(text("panel-color-transparency"), {
        set: (x, done) => this._setTransparency(x, done),
        get: () => {
          const max = this._max();
          return max ? clamp(this.transparency / max) : 0;
        },
        step: () => 0.05,
      });
      this._solidNote = this._buildSolidNote();
    }
    // A group's sample stands above the swatches, for every colour. The
    // custom controls follow the swatches while Custom is chosen, and a
    // Workspace's Transparency is a row of its own under them, for any
    // colour.
    // On a desktop with a theme, whether the window starts from it: the
    // swatches and the wheel then pick the colour it runs to.
    this._desktopSwitch = null;
    if (this._desktop) {
      this._desktopSwitch = el("sval-switch", {
        class: "sval-cp-desktop",
        label: text("panel-color-desktop-theme"),
      });
      this._desktopSwitch.addEventListener("change", () =>
        this._setFromDesktop(this._desktopSwitch.checked)
      );
    }
    this._root.append(
      ...(this._sample ? [this._sample.frame] : []),
      this._swatches,
      ...(this._desktopSwitch ? [this._desktopSwitch] : []),
      this._customBlock,
      ...(this._transparencyRow
        ? [this._transparencyRow.row, this._solidNote.note]
        : [])
    );
  }

  /**
   * The line under a Transparency that is turned off, saying why, with a
   * link to Settings where the switch is Sval's.
   *
   * @returns {{note: Element, text: Element, link: Element}}
   */
  _buildSolidNote() {
    const said = this._el("span", {});
    const link = this._el(
      "sval-link",
      { href: "#" },
      text("panel-color-change-in-settings")
    );
    link.addEventListener("click", event => {
      event.preventDefault();
      this._onOpenSettings();
    });
    const note = this._el("p", { class: "sval-cp-solid" }, said, " ", link);
    return { note, text: said, link };
  }

  /**
   * Whether the window starts from the desktop theme's background.
   *
   * @returns {boolean}
   */
  _fromDesktop() {
    return !!this._desktop && !this.desktopStart?.own && !this.color?.to;
  }

  /**
   * The colour the Workspace's window is drawn in with the choice made:
   * from the desktop theme's background to the chosen colour while the
   * window starts from it (`SvalDesktopTheme.windowColor`).
   *
   * @type {string|object|null}
   */
  get windowColor() {
    return this._desktop
      ? windowColor(this.color, this.desktopStart, {
          background: this._desktop,
        })
      : this.color;
  }

  /**
   * Starts the window from the desktop theme's background, or from the
   * chosen colour alone. A window that starts from the theme runs to one
   * colour, so a gradient of the Workspace's own keeps its start.
   *
   * @param {boolean} on
   */
  _setFromDesktop(on) {
    if (on) {
      this.desktopStart = null;
      const startOf = ({ h, c, l, mode }) => ({ h, c, l, mode });
      if (this._custom?.to) {
        this._custom = startOf(this._custom);
      }
      if (this.color?.to) {
        this.color = this._custom;
        this._slot = "custom";
      }
    } else {
      this.desktopStart = { own: true };
    }
    this._well = "start";
    this._shade = null;
    this._changed(true);
  }

  /**
   * The sample of a group's block: its header and one tab under it, as the
   * panel's rows draw them for the window the block sits on. Hidden from
   * assistive technology, which reads the chosen colour's name.
   *
   * @returns {{frame: Element, rows: Element[], name: Element}|null}
   */
  _buildSample() {
    if (!this._preview) {
      return null;
    }
    const el = (...args) => this._el(...args);
    const { alpha, on } = this._preview.window;
    const frame = el("div", {
      class: "sval-cp-sample sval-panel",
      "aria-hidden": "true",
    });
    // Set through the CSSOM: a dialog's page forbids style attributes.
    frame.style.setProperty("--sval-tint-alpha", String(alpha));
    frame.style.setProperty("--sval-tint-l", String(on.l));
    frame.style.setProperty("--sval-surface-dark", on.surfaceDark ? "1" : "0");
    frame.style.setProperty("--sval-block-dir", String(on.dir));
    frame.style.colorScheme = on.surfaceDark ? "dark" : "light";
    const name = el("span", { class: "sval-row-name" });
    const header = el(
      "div",
      {
        class: "sval-row",
        "data-kind": "group",
        "aria-expanded": "true",
        "aria-level": "1",
      },
      el("span", { class: "sval-twisty" }),
      el("span", { class: "sval-row-folder" }),
      el("span", { class: "sval-row-feed", hidden: "hidden" }),
      name
    );
    header.style.setProperty("--sval-row-depth", "0");
    const tab = el(
      "div",
      {
        class: "sval-row",
        "data-kind": "tab",
        "data-loaded": "true",
        "aria-level": "2",
        "data-sval-group-end": "",
      },
      el("span", { class: "sval-twisty", hidden: "hidden" }),
      el("img", { class: "sval-row-icon", alt: "" }),
      el("span", { class: "sval-row-name" }, this._preview.tab)
    );
    tab.style.setProperty("--sval-row-depth", "1");
    frame.append(header, tab);
    return { frame, rows: [header, tab], name };
  }

  /**
   * The Gradient row: its label over one segmented control whose Start and
   * End segments say which of the colour's ends the wheel and Shade edit.
   * Before an end colour is added its segment is the control that adds one,
   * and once added the End segment holds the control that removes it. The
   * two segments are a radio group; adding and removing are buttons of
   * their own, so each is reached and named apart.
   *
   * @returns {Element}
   */
  _buildWells() {
    const el = (...args) => this._el(...args);
    const well = (which, label, name) => {
      const button = el(
        "button",
        {
          class: "sval-cp-segment sval-cp-well",
          type: "button",
          role: "radio",
          "aria-checked": "false",
          "aria-label": name,
          "data-well": which,
        },
        el("span", { class: "sval-cp-well-fill", "aria-hidden": "true" }),
        el(
          "span",
          { class: "sval-cp-well-label", "aria-hidden": "true" },
          label
        )
      );
      button.addEventListener("click", () => this._chooseWell(which));
      return button;
    };
    this._wells = {
      start: well(
        "start",
        text("panel-color-start"),
        text("panel-color-start-label")
      ),
      end: well("end", text("panel-color-end"), text("panel-color-end-label")),
    };
    const labelId = `${this._labelId}-gradient`;
    const label = el(
      "span",
      { class: "sval-cp-label", id: labelId },
      text("panel-color-gradient")
    );
    this._wellGroup = el(
      "div",
      {
        class: "sval-cp-well-group",
        role: "radiogroup",
        "aria-labelledby": labelId,
      },
      this._wells.start,
      this._wells.end
    );
    this._wellGroup.addEventListener("keydown", event => {
      const by = { ArrowLeft: -1, ArrowUp: -1, ArrowRight: 1, ArrowDown: 1 }[
        event.key
      ];
      if (!by || !this._custom?.to) {
        return;
      }
      event.preventDefault();
      const next = this._well === "start" ? "end" : "start";
      this._chooseWell(next);
      this._wells[next].focus();
    });
    this._addEnd = el(
      "button",
      {
        class: "sval-cp-segment sval-cp-add-end",
        type: "button",
        "aria-label": text("panel-color-add-end"),
        title: text("panel-color-add-end"),
      },
      el("span", { class: "sval-cp-add-glyph", "aria-hidden": "true" }),
      el(
        "span",
        { class: "sval-cp-well-label", "aria-hidden": "true" },
        text("panel-color-end")
      )
    );
    this._addEnd.addEventListener("click", () => this._setEnd(true));
    this._removeEnd = el("button", {
      class: "sval-cp-remove-end",
      type: "button",
      "aria-label": text("panel-color-remove-end"),
      title: text("panel-color-remove-end"),
    });
    this._removeEnd.addEventListener("click", () => this._setEnd(false));
    return el(
      "div",
      { class: "sval-cp-row sval-cp-gradient" },
      label,
      el(
        "div",
        { class: "sval-cp-segments" },
        this._wellGroup,
        this._addEnd,
        this._removeEnd
      )
    );
  }

  /**
   * A slider row: its label, its track and thumb, and its value.
   *
   * @param {string} label
   * @param {object} how
   * @param {Function} how.set Called with the thumb's place, 0..1, and
   *   whether the change is done.
   * @param {Function} how.get The thumb's place, 0..1.
   * @param {Function} how.step What an arrow key moves it by.
   * @returns {{row: Element, slider: Element, track: Element, thumb: Element,
   *   value: Element}}
   */
  _slider(label, { set, get, step }) {
    const el = (...args) => this._el(...args);
    const name = el("span", { class: "sval-cp-label" }, label);
    const track = el("span", { class: "sval-cp-track" });
    const thumb = el("span", { class: "sval-cp-thumb" });
    const slider = el(
      "div",
      {
        class: "sval-cp-slider",
        role: "slider",
        tabindex: "0",
        "aria-label": label,
        "aria-valuemin": "0",
        "aria-valuemax": "100",
      },
      track,
      thumb
    );
    const value = el("span", { class: "sval-cp-value" });
    const row = el("div", { class: "sval-cp-row" }, name, value, slider);
    this._drag(slider, (event, done) => {
      const r = slider.getBoundingClientRect();
      const px = event.clientX - r.left;
      set(clamp((px - THUMB_INSET) / (r.width - 2 * THUMB_INSET)), done);
    });
    slider.addEventListener("keydown", event => {
      const by = {
        ArrowLeft: -1,
        ArrowDown: -1,
        ArrowRight: 1,
        ArrowUp: 1,
      }[event.key];
      let to;
      if (event.key === "Home") {
        to = 0;
      } else if (event.key === "End") {
        to = 1;
      } else if (by) {
        to = clamp(get() + by * step() * (event.shiftKey ? 5 : 1));
      } else {
        return;
      }
      event.preventDefault();
      set(to, true);
    });
    return { row, slider, track, thumb, value };
  }

  /**
   * Follows a press and drag on `el`, calling `fn` with the press, then with
   * the latest pointer event once a frame while the pointer moves, and on
   * release once more with `done`. A mouse can report moves far faster than
   * the window draws, and each call redraws the window in a new colour.
   *
   * @param {Element} el
   * @param {Function} fn
   */
  _drag(el, fn) {
    const win = this._doc.defaultView;
    let pending = null;
    let frame = 0;
    const flushMove = () => {
      frame = 0;
      const event = pending;
      pending = null;
      if (event && el.hasAttribute("data-dragging")) {
        fn(event, false);
      }
    };
    el.addEventListener("pointerdown", event => {
      if (event.button !== 0) {
        return;
      }
      el.setPointerCapture(event.pointerId);
      el.toggleAttribute("data-dragging", true);
      el.focus({ focusVisible: false });
      pickerTiming.start(el.getAttribute("aria-label"), win);
      pickerTiming.event();
      fn(event, false);
    });
    el.addEventListener("pointermove", event => {
      if (!el.hasPointerCapture(event.pointerId)) {
        return;
      }
      pickerTiming.event();
      pending = event;
      frame ||= win.requestAnimationFrame(flushMove);
    });
    const end = event => {
      if (el.hasAttribute("data-dragging")) {
        if (frame) {
          win.cancelAnimationFrame(frame);
          frame = 0;
        }
        pending = null;
        el.removeAttribute("data-dragging");
        fn(event, true);
        pickerTiming.end();
      }
    };
    el.addEventListener("pointerup", end);
    el.addEventListener("lostpointercapture", end);
  }

  // ------------------------------------------------------------ state

  /** @returns {{scheme: string, more: boolean, on: object}} */
  _ctx() {
    return this._context();
  }

  /**
   * What a swatch picks in the present appearance.
   *
   * @param {string} slot
   * @returns {string|object|null}
   */
  _slotColor(slot) {
    if (!slot) {
      return null;
    }
    if (slot === "custom") {
      return this._custom;
    }
    if (this._kind === "group") {
      return slot;
    }
    const { scheme, more } = this._ctx();
    const [side, name] = slot.split(":");
    return SvalColor.presetVersion(name, side, scheme, more);
  }

  /**
   * The swatch that shows as chosen: the one last chosen while the colour is
   * still what it picks, or else the first that picks the colour.
   *
   * @returns {string}
   */
  _chosenSlot() {
    if (!this.color) {
      return "";
    }
    if (
      this._slot !== null &&
      SvalColor.sameColor(this._slotColor(this._slot), this.color)
    ) {
      return this._slot;
    }
    for (const swatch of this._swatches.children) {
      const slot = swatch.dataset.slot;
      if (
        slot &&
        slot !== "custom" &&
        SvalColor.sameColor(this._slotColor(slot), this.color)
      ) {
        return slot;
      }
    }
    return "custom";
  }

  /**
   * The custom colour as editing it starts in this appearance: a Workspace
   * colour picked in the other appearance, or none yet, is taken as the
   * chosen colour looks now. For a group, the one of its colours the wells
   * say the wheel and Shade edit.
   *
   * @returns {object}
   */
  _editable() {
    const { scheme, more } = this._ctx();
    if (this._kind === "workspace" && this._custom?.mode !== scheme) {
      this._custom = SvalColor.customFrom(
        this._custom ?? this.color,
        scheme,
        more
      );
    }
    return this._well === "end" && this._custom.to
      ? this._custom.to
      : this._custom;
  }

  /**
   * Whether the wheel and Shade edit a Workspace's end colour, whose shades
   * are only those in its start's band, so one ink side serves the window
   * (`SvalColor.endInBand`).
   *
   * @returns {boolean}
   */
  _editsWorkspaceEnd() {
    return (
      this._kind === "workspace" && this._well === "end" && !!this._custom?.to
    );
  }

  /**
   * The Workspace custom colour's shade: the one Shade last set, while the
   * colour is the one it set it for, or else the custom colour's own.
   *
   * @returns {{band: string, frac: number}}
   */
  _shadeOf() {
    const edit = this._editable();
    if (this._shade?.of === edit) {
      return this._shade;
    }
    const { more } = this._ctx();
    const b = SvalColor.bands(edit.h, edit.c, more);
    const end = this._editsWorkspaceEnd();
    let band = SvalColor.bandOf(end ? this._custom : edit, more);
    if (!end && !b[band].length) {
      band = band === "deep" ? "pale" : "deep";
    }
    const Ls = b[band];
    const i = SvalColor.nearestIndex(Ls, edit.l);
    this._shade = {
      band,
      frac: Ls.length > 1 ? 1 - i / (Ls.length - 1) : 0,
      of: edit,
    };
    return this._shade;
  }

  /**
   * Where the custom colour's shade sits among its hue's shades.
   *
   * @returns {{index: number, count: number, shades: object[]}}
   */
  _shadeAt() {
    const { more } = this._ctx();
    const edit = this._editable();
    const { band, frac } = this._shadeOf();
    const shades = shadesOf(edit.h, edit.c, more).filter(
      s => !this._editsWorkspaceEnd() || s.band === band
    );
    let index = shades.findIndex(
      s => s.band === band && Math.abs(s.frac - frac) < 1e-9
    );
    if (index < 0) {
      index = SvalColor.nearestIndex(
        shades.map(s => s.l),
        edit.l
      );
    }
    return { index, count: shades.length, shades };
  }

  /**
   * Takes a new custom colour and tells the host.
   *
   * @param {object} custom
   * @param {boolean} done
   * @param {{band: string, frac: number}} [shade] The shade it was made at.
   */
  _setCustom(custom, done, shade) {
    let edited;
    if (this._kind === "group") {
      const end = { h: custom.h, c: custom.c, l: custom.l };
      const { to } = this._custom;
      if (this._well === "end" && to) {
        this._custom = { ...this._custom, to: end };
        edited = this._custom.to;
      } else {
        this._custom = to ? { ...this._custom, ...end } : end;
        edited = this._custom;
      }
    } else {
      const { more } = this._ctx();
      const next = { h: custom.h, c: custom.c, l: custom.l };
      const { to } = this._custom;
      if (this._well === "end" && to) {
        this._custom = { ...this._custom, to: next };
        edited = this._custom.to;
      } else {
        // The end follows its start into the start's band.
        this._custom = to
          ? {
              ...this._custom,
              ...next,
              mode: custom.mode,
              to: SvalColor.endInBand(next, to, more),
            }
          : { ...next, mode: custom.mode };
        edited = this._custom;
      }
    }
    if (shade) {
      this._shade = { band: shade.band, frac: shade.frac, of: edited };
    }
    this.color = this._custom;
    this._slot = "custom";
    this._changed(done);
  }

  _changed(done) {
    pickerTiming.time("picker", () => this.refresh());
    this._onChange({
      color: this.color,
      transparency: this._storedTransparency(),
      done,
    });
  }

  /**
   * @returns {number} the colour's most transparency. No colour is Sval's
   *   own, which can be see-through like any other.
   */
  _max() {
    if (this._kind !== "workspace") {
      return 0;
    }
    return SvalColor.maxTransparency();
  }

  /**
   * The transparency a save stores: what the person set, never past what
   * the colour allows in this appearance. Where the window cannot show
   * through, the row is turned off and the stored value is kept as it was.
   *
   * @returns {number}
   */
  _storedTransparency() {
    if (this._kind !== "workspace") {
      return 0;
    }
    if (!this._ctx().seeThrough) {
      return this._heldTransparency;
    }
    return SvalColor.round(Math.min(this.transparency, this._max()), 2);
  }

  /** @returns {number} what a save stores ({@link _storedTransparency}). */
  get chosenTransparency() {
    return this._storedTransparency();
  }

  // ------------------------------------------------------------ input

  _chooseSwatch(swatch) {
    const slot = swatch.dataset.slot;
    // Custom starts from the colour on show, so the person tweaks what
    // they see. A Workspace with no colour shows Sval's own.
    const workspace = this._kind === "workspace";
    if (workspace && slot === "custom" && this._chosenSlot() !== "custom") {
      const { scheme, more } = this._ctx();
      this._custom = SvalColor.customFrom(this.color, scheme, more);
    }
    const color = this._slotColor(slot);
    if (slot !== "custom") {
      // The wheel, and a Workspace's Shade, move to the swatch's colour, for
      // the person to tweak from there. Transparency is its own value and
      // stays as it is.
      if (workspace) {
        const { scheme, more } = this._ctx();
        this._custom = SvalColor.customFrom(color, scheme, more);
      } else {
        this._custom = this._groupCustomFrom(color, this._custom);
      }
      this._well = "start";
      this._shade = null;
    }
    this._slot = slot;
    const changed = !SvalColor.sameColor(color, this.color);
    this.color = color;
    if (changed) {
      this._changed(true);
    } else {
      this.refresh();
    }
  }

  /**
   * A group's custom colour that starts from `color`, as its block shows on
   * this window: a colour of its own lightness as it is, and any other at
   * the lightness, hue and chroma its block shows. No colour is the wheel's
   * centre, at the hue the wheel last showed.
   *
   * @param {string|object|null} color
   * @param {{h: number}} [from] The wheel's colour before.
   * @returns {{h: number, c: number, l: number, to?: object}}
   */
  _groupCustomFrom(color, from = null) {
    const { scheme, more, on } = this._ctx();
    return SvalColor.groupCustomFrom(
      color,
      on ?? SvalColor.untintedSurface(scheme),
      more,
      from?.h ?? 262
    );
  }

  /**
   * Makes `which` of the colour's ends the one the wheel and Shade edit.
   *
   * @param {"start"|"end"} which
   */
  _chooseWell(which) {
    if (which === "end" && !this._custom.to) {
      return;
    }
    this._well = which;
    this._shade = null;
    this.refresh();
  }

  /**
   * Adds an end colour ({@link _endFor}) or takes it away; either makes
   * the custom colour the chosen one.
   *
   * @param {boolean} on
   */
  _setEnd(on) {
    // Hue, Intensity and Shade have edited the colour as this appearance
    // shows it.
    this._editable();
    const { h, c, l, mode } = this._custom;
    const start = mode ? { h, c, l, mode } : { h, c, l };
    this._custom = on ? { ...start, to: this._endFor(this._custom) } : start;
    this._well = on ? "end" : "start";
    this._shade = null;
    this.color = this._custom;
    this._slot = "custom";
    this._changed(true);
    (on ? this._wells.end : this._wells.start).focus();
  }

  /**
   * An end colour for `start`, at a hue drawn from `endHue`: a group's
   * (`SvalColor.gradientEnd`), or a Workspace's, in its start's band
   * (`SvalColor.workspaceEnd`).
   *
   * @param {{h: number, c: number, l: number}} start
   * @returns {{h: number, c: number, l: number}}
   */
  _endFor(start) {
    if (this._kind === "workspace") {
      return SvalColor.workspaceEnd(start, endHue.next(), this._ctx().more);
    }
    return SvalColor.gradientEnd(start, endHue.next());
  }

  /**
   * The angle the gradient starts from as the ring shows it: the one the
   * colour holds, or with none the top corner where a line starts, as the
   * gradient is drawn without one (`SvalColor.fadeOf`).
   *
   * @returns {number}
   */
  _angle() {
    const a = this._fromDesktop() ? this.desktopStart?.a : this._custom?.a;
    return a ?? (this._root.matches(":dir(rtl)") ? 45 : 315);
  }

  /**
   * Turns the gradient to start from `a`, in whole degrees clockwise from
   * up.
   *
   * @param {number} a
   * @param {boolean} done
   */
  _setAngle(a, done) {
    a = ((Math.round(a) % 360) + 360) % 360;
    const fromDesktop = this._fromDesktop();
    if (a === (fromDesktop ? this.desktopStart?.a : this._custom.a) && !done) {
      return;
    }
    if (fromDesktop) {
      // The angle is this device's, kept with the start; the colour stays.
      this.desktopStart = { a };
    } else {
      this._custom = { ...this._custom, a };
      this.color = this._custom;
      this._slot = "custom";
    }
    if (done) {
      this._changed(true);
      return;
    }
    // An angle changes no colour the picker shows but the gradient's, so
    // while the drag goes on only the ring, the custom swatch and the
    // sample are drawn again; its end draws the whole picker.
    pickerTiming.time("picker", () => {
      this._drawRing();
      this._drawCustomSwatch(
        this._swatches.querySelector('[data-slot="custom"]')
      );
      this.refreshSample();
    });
    this._onChange({
      color: this.color,
      transparency: this._storedTransparency(),
      done,
    });
  }

  /**
   * Turns the gradient to the pointer's direction from the wheel's centre.
   *
   * @param {PointerEvent} event
   * @param {boolean} done
   */
  _ringAt(event, done) {
    const r = this._ring.getBoundingClientRect();
    const dx = event.clientX - r.left - r.width / 2;
    const dy = event.clientY - r.top - r.height / 2;
    if (!dx && !dy) {
      return;
    }
    const a = (Math.atan2(dx, -dy) * 180) / Math.PI;
    // Near a snap angle, the drag lands on it.
    const snap = Math.round(a / SNAP_EVERY) * SNAP_EVERY;
    this._setAngle(Math.abs(a - snap) <= SNAP_WITHIN ? snap : a, done);
  }

  _onRingKey(event) {
    const by = { ArrowRight: 1, ArrowUp: 1, ArrowLeft: -1, ArrowDown: -1 }[
      event.key
    ];
    if (!by) {
      return;
    }
    event.preventDefault();
    this._setAngle(this._angle() + by * (event.shiftKey ? 1 : 15), true);
  }

  _onSwatchKey(event) {
    const swatches = [...this._swatches.children];
    const at = swatches.indexOf(event.target);
    if (at < 0) {
      return;
    }
    const placeOf = swatch => ({
      row: Number(swatch.dataset.row),
      col: Number(swatch.dataset.col),
    });
    let next;
    switch (event.key) {
      case "ArrowRight":
        next = swatches[(at + 1) % swatches.length];
        break;
      case "ArrowLeft":
        next = swatches[(at - 1 + swatches.length) % swatches.length];
        break;
      case "ArrowDown":
      case "ArrowUp": {
        // To the nearest swatch in the other row, where there is one.
        const { row, col } = placeOf(event.target);
        const others = swatches.filter(s => placeOf(s).row !== row);
        if (!others.length) {
          next =
            swatches[
              (at + (event.key === "ArrowDown" ? 1 : -1) + swatches.length) %
                swatches.length
            ];
          break;
        }
        next = others.reduce((a, b) =>
          Math.abs(placeOf(b).col - col) < Math.abs(placeOf(a).col - col)
            ? b
            : a
        );
        break;
      }
      default:
        return;
    }
    event.preventDefault();
    this._chooseSwatch(next);
    next.focus();
  }

  /**
   * Picks the hue and intensity under the pointer on the wheel.
   *
   * @param {PointerEvent} event
   * @param {boolean} done
   */
  _wheelAt(event, done) {
    const r = this._wheel.getBoundingClientRect();
    const R = r.width / 2;
    const dx = event.clientX - r.left - R;
    const dy = R - (event.clientY - r.top);
    const h = ((Math.atan2(dy, dx) * 180) / Math.PI + 360) % 360;
    const c = clamp(Math.hypot(dx, dy) / R) * SvalColor.CHROMA_MAX;
    this._setHueChroma(h, c, done);
  }

  /**
   * A new hue and chroma for the custom colour, at the shade it has.
   *
   * @param {number} h
   * @param {number} c
   * @param {boolean} done
   */
  _setHueChroma(h, c, done) {
    const { round } = SvalColor;
    h = round(h, 1) % 360;
    c = round(clamp(c, 0, SvalColor.CHROMA_MAX), 3);
    const { scheme, more } = this._ctx();
    const shade = this._shadeOf();
    const l = lightnessOf(h, c, shade, more);
    if (l === undefined) {
      return;
    }
    this._setCustom({ h, c, l, mode: scheme }, done, shade);
  }

  _onWheelKey(event) {
    const edit = this._editable();
    const by = event.shiftKey ? 3 : 1;
    const moves = {
      ArrowLeft: [5 * by, 0],
      ArrowRight: [-5 * by, 0],
      ArrowUp: [0, 0.01 * by],
      ArrowDown: [0, -0.01 * by],
    }[event.key];
    if (!moves) {
      return;
    }
    event.preventDefault();
    this._setHueChroma(
      (edit.h + moves[0] + 360) % 360,
      edit.c + moves[1],
      true
    );
  }

  _setShade(x, done) {
    const { shades } = this._shadeAt();
    const edit = this._editable();
    const { band, frac, l } =
      shades[Math.round(clamp(x) * (shades.length - 1))];
    this._setCustom(
      { h: edit.h, c: edit.c, l, mode: this._ctx().scheme },
      done,
      { band, frac }
    );
  }

  _setTransparency(x, done) {
    // Transparency is its own value, so a preset stays chosen at any.
    this.transparency = SvalColor.round(x * this._max(), 2);
    this._changed(done);
  }

  // ------------------------------------------------------------ drawing

  /**
   * Draws the picker for the chosen colour in the context's appearance;
   * call again when the appearance changes.
   */
  refresh() {
    const ctx = this._ctx();
    const { scheme, more } = ctx;
    const chosen = this._chosenSlot();
    const fillOf = color =>
      SvalColor.swatchOf(color, this._kind, { scheme, more, on: ctx.on });
    for (const swatch of this._swatches.children) {
      const slot = swatch.dataset.slot;
      const checked = slot === chosen;
      swatch.setAttribute("aria-checked", String(checked));
      swatch.setAttribute("tabindex", checked ? "0" : "-1");
      if (slot === "custom") {
        this._drawCustomSwatch(swatch);
      } else if (slot) {
        const color = this._slotColor(slot);
        // The preset itself is its own token, and a version that stays as
        // shown is its swatch's.
        swatch.dataset.token = typeof color === "string" ? color : slot;
        swatch.setAttribute("data-color", swatch.dataset.token);
        swatch.style.setProperty("--sval-nw-fill", fillOf(color));
      }
    }
    // The wheel, Gradient and Shade show only while Custom is chosen.
    this._customBlock.hidden = chosen !== "custom";
    this._drawWheel();
    if (this._transparencyRow) {
      this._drawTransparency();
    }
    if (this._desktopSwitch) {
      this._desktopSwitch.checked = this._fromDesktop();
    }
    this._drawWells();
    this._drawRing();
    if (this._kind === "group") {
      this.refreshSample();
    }
  }

  /** Draws the Start and End wells for the custom colour. */
  _drawWells() {
    const { to } = this._custom ?? {};
    const fill = end => SvalColor.css(this._swatchRgb(end));
    for (const which of ["start", "end"]) {
      const well = this._wells[which];
      const end = which === "start" ? this._custom : to;
      well.hidden = !end;
      const checked = !!end && this._well === which;
      well.setAttribute("aria-checked", String(checked));
      well.setAttribute("tabindex", checked ? "0" : "-1");
      if (end) {
        well.style.setProperty("--sval-cp-well-fill", fill(end));
      }
    }
    this._addEnd.hidden = !!to;
    this._removeEnd.hidden = !to;
    // From the desktop's theme the window has one colour of its own.
    if (this._gradientRow) {
      this._gradientRow.hidden = this._fromDesktop();
    }
  }

  /**
   * Draws the ring while the window runs from one colour to another, the
   * colour's own end or the chosen colour from the desktop theme's
   * background, its knob where the gradient starts, in the start's colour.
   * Without an end the wheel takes the ring's room.
   */
  _drawRing() {
    const fromDesktop = this._fromDesktop() && !!this.color;
    const ended = fromDesktop || !!this._custom?.to;
    this._ring.hidden = !ended;
    this._dial.toggleAttribute("data-ring", ended);
    if (!ended) {
      return;
    }
    const a = this._angle();
    const turn = (a * Math.PI) / 180;
    // The knob runs along the middle of the ring (`--sval-cp-ring`).
    const r = "(50% - var(--sval-cp-ring) / 2)";
    this._ringKnob.style.left = `calc(50% + ${r} * ${Math.sin(turn).toFixed(4)})`;
    this._ringKnob.style.top = `calc(50% - ${r} * ${Math.cos(turn).toFixed(4)})`;
    this._ringKnob.style.setProperty("--sval-cp-angle", String(a));
    this._ringKnob.style.background = SvalColor.css(
      fromDesktop ? this._desktop : this._swatchRgb(this._custom)
    );
    this._ring.setAttribute("aria-valuenow", String(a));
    this._ring.setAttribute("aria-valuetext", `${a}°`);
  }

  /**
   * Draws the sample of the group's block in the chosen colour, with the
   * group's name as it stands; the host calls it again when the name
   * changes.
   */
  /**
   * Draws the sample's group as a Satellite Feed of `service`, with the
   * service's glyph where a group shows its folder, or as a group with
   * null, as the row will be drawn once it is made.
   *
   * @param {?string} service
   */
  sampleFeed(service) {
    if (!this._sample) {
      return;
    }
    const [header] = this._sample.rows;
    if (service) {
      header.setAttribute("data-feed", service);
    } else {
      header.removeAttribute("data-feed");
    }
    header.querySelector(".sval-row-folder").hidden = !!service;
    header.querySelector(".sval-row-feed").hidden = !service;
  }

  refreshSample() {
    if (!this._sample) {
      return;
    }
    const [header, tab] = this._sample.rows;
    this._sample.name.textContent = this._preview.name();
    for (const row of this._sample.rows) {
      this._preview.paint(row, this.color);
    }
    if (this.color) {
      header.setAttribute("data-sval-fill", "own");
      tab.setAttribute("data-sval-fill", "inherited");
    } else {
      header.removeAttribute("data-sval-fill");
      tab.removeAttribute("data-sval-fill");
    }
  }

  /** @param {Element} swatch The "+" swatch. */
  _drawCustomSwatch(swatch) {
    const { more } = this._ctx();
    swatch.textContent = "";
    const glyph = this._doc.createElementNS(HTML_NS, "span");
    glyph.className = "sval-cp-glyph";
    if (this._custom) {
      const group = this._kind === "group";
      const fill = group
        ? SvalColor.ownBlock(this._custom, more).face
        : this._swatchRgb(this._custom);
      swatch.setAttribute("data-color", "custom");
      swatch.style.setProperty(
        "--sval-nw-fill",
        group
          ? SvalColor.ownBlock(this._custom, more).rest
          : SvalColor.swatchOf(this._custom, "workspace", this._ctx())
      );
      swatch.style.setProperty(
        "--sval-cp-glyph",
        SvalColor.isDarkSurface(fill, more) ? "#ffffff" : "#060a2e"
      );
      swatch.setAttribute("aria-label", text("panel-color-custom"));
      swatch.setAttribute("title", text("panel-color-custom"));
      glyph.dataset.glyph = "pencil";
    } else {
      swatch.removeAttribute("data-color");
      swatch.style.removeProperty("--sval-nw-fill");
      swatch.setAttribute("aria-label", text("panel-color-custom"));
      swatch.setAttribute("title", text("panel-color-custom"));
      glyph.dataset.glyph = "plus";
    }
    swatch.append(glyph);
  }

  /**
   * A custom colour as its knob shows it: a Workspace's window, or one of a
   * group's colours as itself.
   *
   * @param {object} color
   * @returns {number[]}
   */
  _swatchRgb(color) {
    const { scheme, more } = this._ctx();
    if (this._kind !== "workspace") {
      return SvalColor.oklch(color.l, color.c, color.h);
    }
    // A Workspace's end is shown as its window shows it, on its start's
    // side.
    return color === this._custom?.to
      ? SvalColor.windowTints(this._custom, scheme, more)[1]
      : SvalColor.windowTint(color, scheme, more);
  }

  _drawWheel() {
    const { more } = this._ctx();
    const edit = this._editable();
    const shade = this._shadeOf();
    const key = [shade.band, shade.frac, more].join("|");
    if (key !== this._wheelKey) {
      this._wheelKey = key;
      pickerTiming.time("wheel paint", () => this._paintWheel(shade));
    }
    const fill = this._swatchRgb(edit);
    const a = (edit.h * Math.PI) / 180;
    const r = (edit.c / SvalColor.CHROMA_MAX) * 50;
    this._knob.style.left = `${50 + r * Math.cos(a)}%`;
    this._knob.style.top = `${50 - r * Math.sin(a)}%`;
    this._knob.style.background = SvalColor.css(fill);
    const intensity = Math.round((edit.c / SvalColor.CHROMA_MAX) * 100);
    this._wheel.setAttribute("aria-valuenow", String(intensity));
    this._wheel.setAttribute(
      "aria-valuetext",
      text("panel-color-wheel-value", {
        hue: Math.round(edit.h),
        intensity,
      })
    );
    const { index, shades } = this._shadeAt();
    const [L] = SvalColor.toOklch(fill);
    const deep = SvalColor.isDarkSurface(fill, more);
    const value = text(
      deep ? "panel-color-shade-dark" : "panel-color-shade-light",
      { percent: Math.round(L * 100) }
    );
    // Stops spaced along the track so each sits under the thumb's centre
    // at its own shade.
    const n = Math.min(24, shades.length);
    const stops = Array.from({ length: n }, (_, i) => {
      const at = n > 1 ? i / (n - 1) : 0;
      const s = shades[Math.round(at * (shades.length - 1))];
      return `${SvalColor.css(SvalColor.oklch(s.l, edit.c, edit.h))} calc(${THUMB_INSET}px + (100% - ${2 * THUMB_INSET}px) * ${at.toFixed(4)})`;
    });
    this._paintSlider(
      this._shadeRow,
      index / Math.max(1, shades.length - 1),
      `linear-gradient(90deg, ${stops.join(", ")})`,
      value
    );
    this._shadeRow.slider.dataset.side = deep ? "deep" : "pale";
  }

  /**
   * Paints the wheel: each hue and chroma as the colour it would give at
   * `shade`. The colours are worked out on a fine grid and blended between
   * its points for each pixel, so a Shade drag repaints the wheel within a
   * frame.
   *
   * @param {{band: string, frac: number}} shade
   */
  _paintWheel(shade) {
    const { more } = this._ctx();
    const CMAX = SvalColor.CHROMA_MAX;
    // Each coarse grid point's lightness.
    const grid = [];
    for (let i = 0; i <= GRID_H; i++) {
      const row = [];
      for (let j = 0; j <= GRID_C; j++) {
        const h = SvalColor.round((i * 360) / GRID_H, 1) % 360;
        const c = SvalColor.round((j * CMAX) / GRID_C, 3);
        row.push([lightnessOf(h, c, shade, more) ?? 0]);
      }
      grid.push(row);
    }
    const coarse = (fi, fj, k) => {
      const i0 = Math.min(GRID_H - 1, Math.floor(fi));
      const j0 = Math.min(GRID_C - 1, Math.floor(fj));
      const ti = fi - i0;
      const tj = fj - j0;
      return (
        (grid[i0][j0][k] * (1 - tj) + grid[i0][j0 + 1][k] * tj) * (1 - ti) +
        (grid[i0 + 1][j0][k] * (1 - tj) + grid[i0 + 1][j0 + 1][k] * tj) * ti
      );
    };
    // The fine grid's colours, gamma sRGB 0..255.
    const fine = new Float32Array((FINE_H + 1) * (FINE_C + 1) * 3);
    for (let a = 0; a <= FINE_H; a++) {
      const h = (a * 360) / FINE_H;
      const fi = (a * GRID_H) / FINE_H;
      for (let b = 0; b <= FINE_C; b++) {
        const r = b / FINE_C;
        const fj = r * GRID_C;
        const rgb = SvalColor.oklch(coarse(fi, fj, 0), r * CMAX, h % 360);
        const q = (a * (FINE_C + 1) + b) * 3;
        fine[q] = rgb[0] * 255;
        fine[q + 1] = rgb[1] * 255;
        fine[q + 2] = rgb[2] * 255;
      }
    }
    const g = this._canvas.getContext("2d");
    const img = g.createImageData(WHEEL, WHEEL);
    const { at, weights, count } = wheelPixels();
    const W = FINE_C + 1;
    for (let n = 0; n < count; n++) {
      const a = at[2 * n + 1];
      const ti = weights[2 * n];
      const tj = weights[2 * n + 1];
      const q00 = a * 3;
      const q01 = q00 + 3;
      const q10 = q00 + W * 3;
      const q11 = q10 + 3;
      const p = at[2 * n];
      for (let k = 0; k < 3; k++) {
        img.data[p + k] =
          (fine[q00 + k] * (1 - tj) + fine[q01 + k] * tj) * (1 - ti) +
          (fine[q10 + k] * (1 - tj) + fine[q11 + k] * tj) * ti;
      }
      img.data[p + 3] = 255;
    }
    g.putImageData(img, 0, 0);
  }

  _drawTransparency() {
    const row = this._transparencyRow;
    // Only a window that can show what is behind it takes transparency.
    // Elsewhere the row keeps its place, turned off, so the dialog looks
    // the same wherever it opens.
    const off = !this._ctx().seeThrough;
    row.row.inert = off;
    row.row.toggleAttribute("data-off", off);
    const why = off ? this._whySolid() : null;
    const { note, text: words, link } = this._solidNote;
    note.hidden = !why;
    words.textContent = why?.text ?? "";
    link.hidden = !why?.inSettings || !this._onOpenSettings;
    const { scheme, more } = this._ctx();
    const max = this._max();
    const t = this._storedTransparency();
    const tint = SvalColor.css(SvalColor.windowTint(this.color, scheme, more));
    const clear = SvalColor.css(
      SvalColor.windowTint(this.color, scheme, more),
      1 - max
    );
    this._paintSlider(
      row,
      t / max,
      `linear-gradient(90deg, ${tint}, ${clear}), var(--sval-cp-checker)`,
      `${Math.round(t * 100)}%`
    );
  }

  /**
   * @param {object} slider From {@link _slider}.
   * @param {number} at The thumb's place, 0..1.
   * @param {string} track The track's background.
   * @param {string} value What the value reads.
   */
  _paintSlider(slider, at, track, value) {
    slider.track.style.background = track;
    slider.thumb.style.left = `calc(${THUMB_INSET}px + (100% - ${2 * THUMB_INSET}px) * ${clamp(at).toFixed(4)})`;
    slider.value.textContent = value;
    slider.slider.setAttribute("aria-valuenow", String(Math.round(at * 100)));
    slider.slider.setAttribute(
      "aria-valuetext",
      value || `${Math.round(at * 100)}%`
    );
  }
}
