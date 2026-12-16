/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

const { SvalColor, testing } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);

const SCHEMES = ["dark", "light"];

/**
 * A CSS colour `SvalColor.css` wrote, back in gamma sRGB.
 *
 * @param {string} value
 * @returns {number[]}
 */
function rgbOf(value) {
  return value
    .match(/[\d.]+/g)
    .slice(0, 3)
    .map(v => Number(v) / 255);
}

// What a window material shows over a black wallpaper and a white one, as
// measured on macOS 26 for `hud`, by the material's appearance.
const MATERIAL_ENDS = {
  dark: [18 / 255, 171.5 / 255],
  light: [113 / 255, 246 / 255],
};

/**
 * The header's button pill as it shows: the look's wash over the window's
 * colour, and on a see-through window over that colour at the share its
 * transparency leaves, over each end of what the material shows. In gamma
 * sRGB, as CSS composites.
 *
 * @param {object} look `SvalColor.windowLook`'s answer.
 * @param {number[]} solidTint The window's colour, solid.
 * @returns {number[][]}
 */
function pillsOf(look, solidTint) {
  const { rgb, alpha } = look.cluster;
  const t = look.transparency;
  const ends = t
    ? MATERIAL_ENDS[look.side === "light" ? "dark" : "light"]
    : [0];
  return ends.map(g =>
    solidTint
      .map(v => (1 - t) * v + t * g)
      .map((v, i) => (1 - alpha) * v + alpha * rgb[i])
  );
}

/**
 * Every ink of a window look against the surface it is drawn on, at that
 * surface's worst backdrop: the failures, as text.
 *
 * @param {object} look `SvalColor.windowLook`'s answer.
 * @param {boolean} more
 * @param {number[]} solidTint The window's colour, solid.
 * @returns {string[]}
 */
function failuresOf(look, more, solidTint) {
  const R = SvalColor.requirements(more);
  const { window, field, secondary, popup, selected, selectedHover } =
    look.surfaces;
  const checks = [
    ["title", look.strong, window, R.body],
    ["selected row", look.strong, selected, R.body],
    ["hovered selected row", look.strong, selectedHover, R.body],
    ["on switch on the window", look.switchOn, window, R.line],
    ["on switch on a popup", look.switchOn, popup, R.line],
    ["body", look.body, window, R.body],
    ["muted", look.muted, window, R.muted],
    ["line", look.line, window, R.line],
    ["address bar", look.fieldInk, field, R.body],
    ["address bar muted", look.fieldMuted, field, R.muted],
    ["button", look.secondaryInk, secondary, R.body],
    // A header toggle that is on fills with the strong ink, and is told from
    // off by that fill against its button pill alone.
    ...pillsOf(look, solidTint).map(pill => [
      "on toggle against its pill",
      look.strong,
      pill,
      R.line,
    ]),
  ];
  const out = [];
  for (const [name, ink, surface, req] of checks) {
    if (!testing.meets(ink, surface, req)) {
      const { w, lc } = SvalColor.contrast(ink, surface);
      out.push(`${name} ${w.toFixed(2)}:1 Lc ${lc.toFixed(1)}`);
    }
  }
  return out;
}

/**
 * @param {string|object} color
 * @param {string} scheme
 * @param {boolean} more
 * @returns {number[]} the colour a solid window of `color` shows.
 */
function solidOf(color, scheme, more) {
  return SvalColor.windowLook({ color }, { scheme, more }).tint;
}

/**
 * The transparencies a window is checked at: solid, part way, and the most
 * its colour allows.
 *
 * @param {string|object} color
 * @param {string} scheme
 * @param {boolean} more
 * @returns {number[]}
 */
function transparenciesOf(color, scheme, more) {
  const max = SvalColor.maxTransparency(color, scheme, more);
  return [...new Set([0, max / 2, max])];
}

/**
 * Every preset's window, in both appearances, with and without more
 * contrast, on each material and solid, and as see-through as it may be:
 * each text meets its target at the surface's worst backdrop.
 */
add_task(function every_preset_meets_its_targets() {
  for (const more of [false, true]) {
    for (const scheme of SCHEMES) {
      for (const color of SvalColor.PRESETS) {
        for (const seeThrough of [null, "hud", "acrylic", "blur"]) {
          for (const transparency of transparenciesOf(color, scheme, more)) {
            const look = SvalColor.windowLook(
              { color, transparency },
              { scheme, more, seeThrough }
            );
            Assert.deepEqual(
              failuresOf(look, more, solidOf(color, scheme, more)),
              [],
              `${color} in ${scheme}${more ? ", more contrast" : ""} on ${seeThrough} at ${Math.round(look.transparency * 100)}%`
            );
          }
        }
      }
    }
  }
});

/**
 * The distance between two colours in OKLab.
 *
 * @param {number[]} a Gamma sRGB.
 * @param {number[]} b
 * @returns {number}
 */
function deltaE(a, b) {
  const lab = rgb => {
    const [L, C, h] = SvalColor.toOklch(rgb);
    return [
      L,
      C * Math.cos((h * Math.PI) / 180),
      C * Math.sin((h * Math.PI) / 180),
    ];
  };
  const [p, q] = [lab(a), lab(b)];
  return Math.hypot(p[0] - q[0], p[1] - q[1], p[2] - q[2]);
}

/**
 * Each preset's window in each appearance is told apart from the next one
 * the picker shows beside it, with and without more contrast, and a light
 * window takes dark text.
 */
add_task(function neighbouring_presets_are_distinct() {
  for (const more of [false, true]) {
    for (const scheme of SCHEMES) {
      const tints = SvalColor.PRESETS.map(color => [
        color,
        SvalColor.windowTint(color, scheme, more),
      ]);
      for (let i = 0; i + 1 < tints.length; i++) {
        const [a, ta] = tints[i];
        const [b, tb] = tints[i + 1];
        Assert.greaterOrEqual(
          deltaE(ta, tb),
          0.04,
          `${a} and ${b} in ${scheme}${more ? ", more contrast" : ""}`
        );
      }
      if (scheme === "light") {
        for (const [color, tint] of tints.filter(([c]) => c !== "black")) {
          Assert.ok(
            !SvalColor.isDarkSurface(tint, more),
            `${color}'s light window takes dark text`
          );
        }
      }
    }
  }
});

/**
 * Each preset's version for its own appearance is the preset. The other is
 * a custom colour that looks as the preset does in that appearance, and
 * stays so in both. White is the lightest neutral that takes dark text.
 */
add_task(function each_preset_has_a_version_for_each_appearance() {
  for (const more of [false, true]) {
    for (const scheme of SCHEMES) {
      const other = scheme === "dark" ? "light" : "dark";
      for (const name of SvalColor.PRESETS) {
        Assert.equal(
          SvalColor.presetVersion(name, scheme, scheme, more),
          name,
          `${name}'s ${scheme} version in ${scheme} is the preset`
        );
        if (name === "black") {
          continue;
        }
        const version = SvalColor.presetVersion(name, other, scheme, more);

        const shown = SvalColor.windowTint(version, scheme, more);
        Assert.less(
          deltaE(shown, SvalColor.windowTint(name, other, more)),
          0.02,
          `${name}'s ${other} version in ${scheme} looks as ${name} does in ${other}`
        );
        Assert.deepEqual(
          SvalColor.windowTint(version, other, more),
          shown,
          "and stays so"
        );
      }
      const white = SvalColor.presetVersion("white", "light", scheme, more);
      const tint = SvalColor.windowTint(white, scheme, more);
      Assert.equal(white.c, 0, "White is neutral");
      Assert.equal(
        white.l,
        SvalColor.allowedLs(white.h, 0, more).at(-1),
        "and as light as the text allows"
      );
      Assert.ok(!SvalColor.isDarkSurface(tint, more), "taking dark text");
      Assert.greaterOrEqual(
        deltaE(tint, SvalColor.windowTint("gray", "light", more)),
        0.04,
        "apart from Gray's light window beside it"
      );
    }
  }
});

/**
 * A sweep of custom colours over the hue circle, the chroma the picker
 * offers and the lightnesses it allows, picked in either appearance and
 * shown in both: every text meets its target, solid and see-through.
 */
add_task(function custom_colours_meet_their_targets() {
  const failed = [];
  let checked = 0;
  for (const more of [false, true]) {
    for (let h = 0; h < 360; h += 30) {
      for (const c of [0, 0.06, 0.12, 0.25]) {
        const Ls = SvalColor.allowedLs(h, c, more);
        const picks = [Ls[0], Ls[Math.floor(Ls.length / 2)], Ls.at(-1)];
        for (const l of picks) {
          for (const mode of SCHEMES) {
            const color = { h, c, l, mode };
            for (const scheme of SCHEMES) {
              for (const transparency of transparenciesOf(
                color,
                scheme,
                more
              )) {
                checked++;
                const look = SvalColor.windowLook(
                  { color, transparency },
                  { scheme, more, seeThrough: "hud" }
                );
                const failures = failuresOf(
                  look,
                  more,
                  solidOf(color, scheme, more)
                );
                if (failures.length) {
                  failed.push(
                    `${JSON.stringify(color)} in ${scheme} at ${transparency.toFixed(2)}: ${failures.join(", ")}`
                  );
                }
              }
            }
          }
        }
      }
    }
  }
  Assert.greater(checked, 1000, `the sweep checked ${checked} windows`);
  Assert.deepEqual(failed.slice(0, 10), [], "no custom colour misses");
});

/**
 * The picker's Shade offers only lightnesses body text meets its target on,
 * and splits them by the side the text takes.
 */
add_task(function the_shades_hold_only_colours_that_pass() {
  const R = SvalColor.requirements(false);
  for (let h = 0; h < 360; h += 45) {
    const { all, pale, deep } = SvalColor.bands(h, 0.12, false);
    Assert.equal(pale.length + deep.length, all.length);
    for (const L of all) {
      Assert.ok(
        testing.anySide(SvalColor.oklch(L, 0.12, h), R.body),
        `L ${L} at hue ${h} takes readable text`
      );
    }
    for (const L of deep) {
      Assert.ok(
        SvalColor.isDarkSurface(SvalColor.oklch(L, 0.12, h), false),
        "a deep colour takes light text"
      );
    }
  }
});

/**
 * Every colour can go to the same transparency: its layer keeps a share of
 * the colour over the material.
 */
add_task(function every_colour_reaches_the_same_transparency() {
  for (const color of [
    ...SvalColor.PRESETS,
    { h: 45, c: 0.18, l: 0.6, mode: "light" },
  ]) {
    for (const scheme of ["dark", "light"]) {
      Assert.equal(
        SvalColor.windowLook(
          { color, transparency: 1 },
          { scheme, seeThrough: "hud" }
        ).transparency,
        0.65,
        `${JSON.stringify(color)} in ${scheme} stops at 65%`
      );
    }
  }
});

/**
 * A group's block lets through half of what its window does, so a
 * see-through window's groups are tinted glass too, and a solid window's
 * are solid.
 */
add_task(function a_groups_block_takes_the_windows_share() {
  const share = transparency =>
    SvalColor.windowProperties(
      SvalColor.windowLook(
        { color: "purple", transparency },
        { scheme: "dark", seeThrough: "hud" }
      )
    )["--sval-tint-alpha"];
  Assert.equal(share(0), "1", "a solid window's blocks are solid");
  Assert.equal(share(0.4), "0.8", "a see-through window's blocks half as much");
});

/**
 * A window is see-through only where it can be, and wears its colour at the
 * share it keeps, whole at no transparency.
 */
add_task(function transparency_is_clamped_and_native() {
  const solid = SvalColor.windowLook(
    { color: "blue", transparency: 0.5 },
    { scheme: "dark", seeThrough: null }
  );
  Assert.equal(
    solid.transparency,
    0,
    "a window that cannot see through is solid"
  );
  Assert.equal(solid.accent, null, "and wears no colour of its own");

  const whole = SvalColor.windowLook(
    { color: "blue", transparency: 0 },
    { scheme: "dark", seeThrough: "hud" }
  );
  Assert.equal(
    whole.accent,
    SvalColor.css(whole.tint),
    "a window that can see through, at none, wears its colour whole"
  );

  const clear = SvalColor.windowLook(
    { color: "blue", transparency: 1 },
    { scheme: "dark", seeThrough: "hud" }
  );
  Assert.equal(
    clear.accent,
    SvalColor.css(whole.tint, 0.35),
    "in the colour itself, at the share it keeps"
  );
});

/**
 * Linux offers a see-through window only where the compositor blurs what is
 * behind it, and the window paints the material the compositor lacks under
 * its colour: over a black and a white wallpaper it shows what `hud` shows.
 */
add_task(function a_blurred_window_paints_hud_over_the_blur() {
  const matches = mica => query =>
    query === "(-moz-windows-mica)" ? mica : false;
  Assert.equal(SvalColor.seeThroughMaterial("linux", matches(true)), "blur");
  Assert.equal(SvalColor.seeThroughMaterial("linux", matches(false)), null);

  for (const scheme of SCHEMES) {
    const look = transparency =>
      SvalColor.windowLook(
        { color: "blue", transparency },
        { scheme, seeThrough: "blur" }
      );
    const whole = look(0);
    Assert.equal(
      whole.accent,
      SvalColor.css(whole.tint),
      `${scheme}: at none the window wears its colour whole`
    );
    const t = 0.5;
    const accent = look(t).accent;
    const alpha = Number(accent.match(/\/ ([\d.]+)/)[1]);
    const rgb = rgbOf(accent);
    // hud's measures over black and white wallpapers, in the material's
    // appearance (`SvalColor.sys.mjs`, MATERIAL_MID).
    const [black, white] =
      whole.side === "light" ? [18 / 255, 171.5 / 255] : [113 / 255, 246 / 255];
    for (const [name, wallpaper, shows] of [
      ["black", 0, black],
      ["white", 1, white],
    ]) {
      rgb.forEach((v, i) => {
        const seen = v * alpha + wallpaper * (1 - alpha);
        const want = whole.tint[i] * (1 - t) + shows * t;
        Assert.less(
          Math.abs(seen - want),
          1.5 / 255,
          `${scheme}, over ${name}: channel ${i} shows hud under the colour`
        );
      });
    }
  }
});

/**
 * A frosted card's fill laid over a scrim adds the colour the accent alone
 * adds, at every transparency, so a dialog carries its window's colour. It
 * leaves the backdrop the share the accent leaves it, or less where a fill
 * that thin could not add the colour. Sval's dark scrim hides more of the
 * backdrop than the accent does at the most transparency.
 */
add_task(function a_fill_over_a_scrim_adds_the_accents_colour() {
  const scrims = [
    { rgb: [3 / 255, 5 / 255, 26 / 255], alpha: 0.62 },
    { rgb: [6 / 255, 10 / 255, 46 / 255], alpha: 0.32 },
    { rgb: [0.5, 0.5, 0.5], alpha: 0.2 },
  ];
  const most = SvalColor.maxTransparency();
  for (const scrim of scrims) {
    for (const scheme of SCHEMES) {
      for (const color of ["green", "blue", "yellow"]) {
        for (const transparency of [0.25, 0.5, 0.6, most]) {
          const look = SvalColor.windowLook(
            { color, transparency },
            { scheme, seeThrough: "blur" }
          );
          Assert.equal(look.accentParts.length, 1, "one colour, one accent");
          const [accent] = look.accentParts;
          const fill = SvalColor.fillOver(accent, scrim);
          const alpha = Number(fill.match(/\/ ([\d.]+)/)?.[1] ?? 1);
          const what = `${color} at ${transparency}, ${scheme}, over ${JSON.stringify(scrim)}`;
          const shows = (1 - alpha) * (1 - scrim.alpha);
          const share = 1 - accent.alpha;
          const rgb = rgbOf(fill);
          Assert.less(
            shows - share,
            0.002,
            `${what}: the backdrop shows no more than the accent's share`
          );
          if (share - shows > 0.002) {
            Assert.greater(
              Math.max(...rgb),
              0.99,
              `${what}: and less only where the colour needs all the fill`
            );
          }
          rgb.forEach((v, i) => {
            const under = scrim.rgb[i] * scrim.alpha * (1 - alpha);
            const seen = v * alpha + under;
            const want = Math.max(accent.rgb[i] * accent.alpha, under);
            Assert.less(
              Math.abs(seen - want),
              1.5 / 255,
              `${what}: channel ${i} adds the accent's colour`
            );
          });
        }
      }
    }
  }
  Assert.equal(
    SvalColor.fillOver(
      { rgb: [0, 0, 0], alpha: 0.2 },
      { rgb: [0, 0, 0], alpha: 0.5 }
    ),
    SvalColor.css([0, 0, 0], 0),
    "a scrim that hides more than a black accent leaves a clear fill"
  );
});

/**
 * No colour is Sval's own window: drawn by Sval's own styles while solid,
 * and as Sval's own colour, like any other, while see-through. Custom starts
 * from it as it looks.
 */
add_task(function no_colour_is_svals_own_colour() {
  for (const scheme of SCHEMES) {
    for (const seeThrough of [null, "hud", "acrylic", "blur"]) {
      Assert.equal(
        SvalColor.windowLook(
          { color: null, transparency: seeThrough ? 0 : 0.4 },
          { scheme, seeThrough }
        ),
        null,
        `${scheme}, ${seeThrough}: a solid window with no colour is Sval's own`
      );
    }
    const own = SvalColor.windowTint(null, scheme, false);
    const look = SvalColor.windowLook(
      { color: null, transparency: 0.4 },
      { scheme, seeThrough: "acrylic" }
    );
    Assert.equal(
      look.accent,
      SvalColor.css(own, 0.6),
      `${scheme}: a see-through window with no colour wears Sval's own`
    );
    Assert.equal(
      look.side,
      SvalColor.isDarkSurface(own, false) ? "light" : "dark",
      `${scheme}: with text on the side Sval's own colour gives`
    );
    const custom = SvalColor.windowTint(
      SvalColor.customFrom(null, scheme, false),
      scheme,
      false
    );
    Assert.ok(
      custom.every((v, i) => Math.abs(v - own[i]) < 2 / 255),
      `${scheme}: Custom starts from Sval's own colour as it looks`
    );
  }
});

/**
 * Every colour's home page is the night sky under a wash of the colour the
 * window shows, as strong as the page's light text allows: a dark colour
 * washes strongly, a light one weakly. The text, solved on the sky's
 * lightest stop under the wash at its strongest, meets its targets, with
 * and without more contrast.
 */
add_task(function the_home_page_wears_a_wash_of_the_colour() {
  const sky = [0x13 / 255, 0x32 / 255, 0x8f / 255];
  const alphaOf = value => Number(value.match(/\/ ([\d.]+)\)/)?.[1] ?? 1);
  for (const scheme of SCHEMES) {
    for (const more of [false, true]) {
      const R = SvalColor.requirements(more);
      const looks = {
        yellow: SvalColor.windowLook({ color: "yellow" }, { scheme, more }),
        blue: SvalColor.windowLook({ color: "blue" }, { scheme, more }),
        black: SvalColor.windowLook({ color: "black" }, { scheme, more }),
        "light custom": SvalColor.windowLook(
          { color: { h: 95, c: 0.07, l: 0.92, mode: scheme } },
          { scheme, more }
        ),
        "dark custom": SvalColor.windowLook(
          { color: { h: 150, c: 0.07, l: 0.3, mode: scheme } },
          { scheme, more }
        ),
        "no colour, see-through": SvalColor.windowLook(
          { color: null, transparency: 0.5 },
          { scheme, more, seeThrough: "acrylic" }
        ),
      };
      for (const [name, look] of Object.entries(looks)) {
        const what = `${scheme}${more ? ", more" : ""}, ${name}`;
        const { home } = look;
        Assert.equal(
          rgbOf(home.wash).join(),
          rgbOf(SvalColor.css(look.tint)).join(),
          `${what}: the wash is the colour the window shows`
        );
        Assert.equal(alphaOf(home.wash), home.alpha, `${what}: its strength`);
        const tint = rgbOf(SvalColor.css(look.tint));
        const under = sky.map(
          (v, i) =>
            Math.round(((1 - home.alpha) * v + home.alpha * tint[i]) * 255) /
            255
        );
        Assert.ok(
          testing.meets(rgbOf(home.body), under, R.body),
          `${what}: the page's text reads where the wash is strongest`
        );
        Assert.ok(
          testing.meets(rgbOf(home.muted), under, R.muted),
          `${what}: and its quieter text`
        );
        const [glowL, , glowH] = SvalColor.toOklch(rgbOf(home.glow));
        const [, tintC, tintH] = SvalColor.toOklch(tint);
        Assert.greaterOrEqual(
          glowL,
          0.6,
          `${what}: the mark's glow is light enough to show on the sky`
        );
        if (tintC > 0.03) {
          Assert.less(
            Math.abs(((glowH - tintH + 540) % 360) - 180),
            12,
            `${what}: in the colour's hue`
          );
        }
      }
      Assert.less(
        looks["light custom"].home.alpha,
        looks["dark custom"].home.alpha,
        `${scheme}: a light colour washes the sky more weakly than a dark one`
      );
    }
  }
});

/**
 * A see-through window's colour is the one it shows: its own colour mixed
 * with the material's middle at the share the transparency leaves, the
 * material in the appearance its text side gives. Where its text could not
 * meet its target on that mix, the colour moves only as far as the target
 * needs, in lightness away from the text. Its text
 * keeps its side at every transparency and meets its targets on that
 * colour, and at none the window is its colour itself.
 */
add_task(function a_see_through_window_shows_its_colour_over_the_material() {
  const colors = [
    ...SvalColor.PRESETS,
    { h: 290, c: 0.12, l: 0.36, mode: "dark" },
    { h: 45, c: 0.18, l: 0.6, mode: "light" },
    { h: 200, c: 0.07, l: 0.9, mode: "light" },
  ];
  let mixes = 0;
  for (const more of [false, true]) {
    const R = SvalColor.requirements(more);
    for (const scheme of SCHEMES) {
      for (const color of colors) {
        const what = `${JSON.stringify(color)} in ${scheme}${more ? ", more contrast" : ""}`;
        const look = transparency =>
          SvalColor.windowLook(
            { color, transparency },
            { scheme, more, seeThrough: "hud" }
          );
        const solid = look(0);
        const own = rgbOf(
          SvalColor.css(SvalColor.windowTint(color, scheme, more))
        );
        Assert.deepEqual(
          rgbOf(SvalColor.css(solid.tint)),
          own,
          `${what}: at none the window shows its colour`
        );
        const mid =
          testing.materialMid.hud[solid.side === "light" ? "dark" : "light"];
        const ink = solid.side === "light" ? [1, 1, 1] : [0, 0, 0];
        for (const t of [0.3, 0.65]) {
          const seen = look(t);
          Assert.equal(seen.side, solid.side, `${what} at ${t}: same side`);
          Assert.equal(
            seen.accent,
            SvalColor.css(own, 1 - t),
            `${what} at ${t}: the window wears its own colour`
          );
          const mix = own.map(v => (1 - t) * v + t * mid);
          if (testing.meets(ink, rgbOf(SvalColor.css(mix)), R.body)) {
            mixes++;
            seen.tint.forEach((v, i) =>
              Assert.less(
                Math.abs(v - mix[i]),
                0.6 / 255,
                `${what} at ${t}: channel ${i} is the mix`
              )
            );
          } else {
            const away = solid.side === "light" ? -1 : 1;
            const [L, C, h] = SvalColor.toOklch(seen.tint);
            Assert.greater(
              (L - SvalColor.toOklch(mix)[0]) * away,
              0,
              `${what} at ${t}: moved off the mix away from the text`
            );
            Assert.ok(
              !testing.meets(
                ink,
                SvalColor.oklch(L - away * 0.01, C, h),
                R.body
              ),
              `${what} at ${t}: only as far as the target needs`
            );
          }
          for (const [name, text, req] of [
            ["title", seen.strong, R.body],
            ["body", seen.body, R.body],
            ["muted", seen.muted, R.muted],
            ["line", seen.line, R.line],
          ]) {
            Assert.ok(
              testing.meets(text, seen.tint, req),
              `${what} at ${t}: ${name} meets its target on what shows`
            );
          }
        }
      }
    }
  }
  Assert.greater(mixes, 10, `${mixes} windows show the plain mix`);
});

/**
 * A custom colour that suits the appearance it was picked in has a
 * counterpart in the other with its hue; one picked against its appearance
 * is the same in both.
 */
add_task(function a_custom_colour_has_its_counterpart() {
  const deep = { h: 290, c: 0.12, l: 0.36, mode: "dark" };
  const inDark = SvalColor.windowTint(deep, "dark", false);
  const inLight = SvalColor.windowTint(deep, "light", false);
  Assert.ok(SvalColor.isDarkSurface(inDark, false), "deep in dark");
  Assert.ok(!SvalColor.isDarkSurface(inLight, false), "pale in light");
  Assert.less(
    Math.abs(SvalColor.toOklch(inLight)[2] - 290),
    10,
    "with the same hue"
  );

  const vivid = { h: 45, c: 0.18, l: 0.5, mode: "light" };
  Assert.deepEqual(
    SvalColor.windowTint(vivid, "dark", false),
    SvalColor.windowTint(vivid, "light", false),
    "a colour picked against its appearance is the same in both"
  );
});

/**
 * A group's text and muted text on its block meet their targets on every
 * window, solid and see-through, in both appearances and with more
 * contrast, from the block at rest
 * through a hovered row to a selected one: the block stops stepping where
 * they would not.
 */
add_task(function a_groups_text_meets_its_target_on_its_block() {
  const failed = [];
  for (const more of [false, true]) {
    const R = SvalColor.requirements(more);
    for (const scheme of SCHEMES) {
      const windows = [
        SvalColor.untintedSurface(scheme),
        ...[
          ...SvalColor.PRESETS,
          { h: 290, c: 0.12, l: 0.36, mode: "dark" },
        ].flatMap(color =>
          [0, 0.3, 0.65].map(
            transparency =>
              SvalColor.windowLook(
                { color, transparency },
                { scheme, more, seeThrough: "hud" }
              ).block
          )
        ),
      ];
      const groups = [...SvalColor.PRESETS];
      for (let h = 0; h < 360; h += 60) {
        groups.push({ h, c: 0.1 }, { h, c: 0.25 });
      }
      for (const on of windows) {
        const steps = [0, 0.5, 1];
        for (const color of groups) {
          const ink = SvalColor.groupInk(color, on, more);
          const text = rgbOf(ink.text);
          const muted = rgbOf(ink.muted);
          for (const step of steps) {
            const block = SvalColor.groupBlock(color, on, step, {
              more,
              selected: step === steps.at(-1),
            });
            if (!testing.meets(text, block, R.body)) {
              failed.push(`text: ${JSON.stringify({ color, on, step, more })}`);
            }
            if (!testing.meets(muted, block, R.muted)) {
              failed.push(
                `muted: ${JSON.stringify({ color, on, step, more })}`
              );
            }
          }
        }
      }
    }
  }
  Assert.deepEqual(failed.slice(0, 10), [], "every group's text reads");
});

/**
 * The colours a fill `SvalColor.ownBlock` wrote shows: its colour, or a
 * gradient's two ends and the OKLab middle between them, in gamma sRGB.
 *
 * @param {string} fill
 * @returns {number[][]}
 */
function shownBy(fill) {
  const stops = fill.match(/rgb\([^)]*\)/g).map(rgbOf);
  if (stops.length < 2) {
    return stops;
  }
  const lab = rgb => {
    const [L, C, h] = SvalColor.toOklch(rgb);
    return [
      L,
      C * Math.cos((h * Math.PI) / 180),
      C * Math.sin((h * Math.PI) / 180),
    ];
  };
  const [a, b] = stops.map(lab);
  const [L, A, B] = a.map((v, i) => (v + b[i]) / 2);
  const mid = SvalColor.oklch(
    L,
    Math.hypot(A, B),
    ((Math.atan2(B, A) * 180) / Math.PI + 360) % 360
  );
  return [...stops, mid];
}

/**
 * A group colour of its own lightness, and one running to a second colour,
 * pass the filter whole; a damaged lightness or end colour reads as no
 * colour, and a group's hue and chroma alone stay as they were.
 */
add_task(function a_groups_own_lightness_and_end_colour_pass_the_filter() {
  const { colorOf } = SvalColor;
  Assert.deepEqual(colorOf({ h: 40, c: 0.1 }, "group"), { h: 40, c: 0.1 });
  Assert.deepEqual(colorOf({ h: 40, c: 0.1, l: 0.8, x: 1 }, "group"), {
    h: 40,
    c: 0.1,
    l: 0.8,
  });
  Assert.deepEqual(
    colorOf({ h: 40, c: 0.1, l: 0.8, to: { h: 200, c: 0.2, l: 0.3 } }, "group"),
    { h: 40, c: 0.1, l: 0.8, to: { h: 200, c: 0.2, l: 0.3 } }
  );
  Assert.equal(colorOf({ h: 40, c: 0.1, l: 1.5 }, "group"), null);
  Assert.equal(
    colorOf({ h: 40, c: 0.1, l: 0.5, to: { h: 40, c: 0.1 } }, "group"),
    null
  );
  Assert.equal(colorOf({ h: 40, c: 0.1, l: 0.5, to: "red" }, "group"), null);
  Assert.ok(
    !SvalColor.sameColor(
      { h: 40, c: 0.1, l: 0.8 },
      { h: 40, c: 0.1, l: 0.8, to: { h: 40, c: 0.1, l: 0.2 } }
    ),
    "a second colour makes another choice"
  );
  Assert.notEqual(
    SvalColor.colorKey({ h: 40, c: 0.1, l: 0.8 }),
    SvalColor.colorKey({ h: 40, c: 0.1, l: 0.8, to: { h: 40, c: 0.1, l: 0.2 } })
  );
  Assert.ok(SvalColor.hasOwnLightness({ h: 40, c: 0.1, l: 0.8 }));
  Assert.ok(!SvalColor.hasOwnLightness({ h: 40, c: 0.1 }));
  Assert.ok(
    !SvalColor.hasOwnLightness({ h: 40, c: 0.1, l: 0.8, mode: "dark" })
  );
});

/**
 * A block of its own lightness is drawn the same in both appearances, and
 * its chip is that block, never a Workspace's window.
 */
add_task(function a_block_of_its_own_lightness_is_the_same_on_every_window() {
  const color = { h: 95, c: 0.18, l: 0.9 };
  for (const more of [false, true]) {
    const face = SvalColor.css(SvalColor.ownBlock(color, more).face);
    const chips = SCHEMES.map(
      scheme => SvalColor.chipOf(color, { scheme, more }).fill
    );
    Assert.deepEqual(chips, [face, face], "the chip is the block");
  }
});

/**
 * A group's block of its own lightness, a colour or a gradient, reads: its
 * text meets the body target and its muted text the muted one over both
 * ends and the middle at rest, hovered and selected, and its marks meet
 * the lines' target. Where no ink does, its text sits on a backing that
 * meets them instead.
 */
add_task(function a_block_of_its_own_lightness_reads_or_is_backed() {
  const failed = [];
  const colors = [];
  for (let h = 0; h < 360; h += 45) {
    for (const c of [0, 0.08, 0.2]) {
      const Ls = SvalColor.allowedLs(h, c, false);
      for (let i = 0; i < Ls.length; i += 12) {
        colors.push({ h, c, l: Ls[i] });
      }
    }
  }
  const singles = colors.length;
  for (let i = 0; i < singles; i += 5) {
    colors.push({ ...colors[i], to: { ...colors[(i * 7 + 3) % singles] } });
  }
  colors.push({ h: 350, c: 0.2, l: 0.72, to: { h: 130, c: 0.2, l: 0.85 } });
  for (const more of [false, true]) {
    const R = SvalColor.requirements(more);
    for (const color of colors) {
      const block = SvalColor.ownBlock(color, more);
      const text = rgbOf(block.text);
      const muted = rgbOf(block.muted);
      const mark = rgbOf(block.mark);
      const under = block.backed
        ? [rgbOf(block.backing)]
        : [block.rest, block.hover, block.selected].flatMap(shownBy);
      for (const surface of under) {
        const where = JSON.stringify({ color, more, surface });
        if (!testing.meets(text, surface, R.body)) {
          failed.push(`text: ${where}`);
        }
        if (!testing.meets(muted, surface, R.muted)) {
          failed.push(`muted: ${where}`);
        }
        if (!testing.meets(mark, surface, R.line)) {
          failed.push(`mark: ${where}`);
        }
      }
      if (!color.to && !more && block.backed) {
        failed.push(`backed: ${JSON.stringify(color)}`);
      }
    }
  }
  Assert.deepEqual(failed.slice(0, 10), [], "every block's text reads");
});

/**
 * A gradient no one ink reads on is backed, and so is a lightness the
 * raised targets rule out, while the same lightness at Sval's own targets
 * is not.
 */
add_task(function a_block_no_ink_reads_on_is_backed() {
  const wild = { h: 100, c: 0.2, l: 0.95, to: { h: 300, c: 0.2, l: 0.25 } };
  for (const more of [false, true]) {
    const block = SvalColor.ownBlock(wild, more);
    Assert.ok(block.backed, `a light-to-dark gradient is backed, more ${more}`);
    Assert.ok(block.backing, "with a backing");
  }
  const h = 262;
  const c = 0.1;
  const normal = SvalColor.allowedLs(h, c, false);
  const raised = new Set(SvalColor.allowedLs(h, c, true));
  const l = normal.find(L => !raised.has(L));
  Assert.notStrictEqual(
    l,
    undefined,
    "a lightness only Sval's own targets allow"
  );
  Assert.ok(!SvalColor.ownBlock({ h, c, l }, false).backed);
  Assert.ok(SvalColor.ownBlock({ h, c, l }, true).backed);
});

/**
 * A selected row's block reads apart from the block at rest, and a hovered
 * row's half as far, for every preset group on every preset window in both
 * appearances: a block at rest often sits on the bound its text sets, so
 * the selected row moves the way that has room.
 */
add_task(function a_selected_rows_block_reads_apart_from_its_group() {
  const failed = [];
  for (const more of [false, true]) {
    for (const scheme of SCHEMES) {
      const windows = [
        SvalColor.untintedSurface(scheme),
        ...SvalColor.PRESETS.map(
          color => SvalColor.windowLook({ color }, { scheme, more }).block
        ),
      ];
      for (const on of windows) {
        for (const color of SvalColor.PRESETS) {
          const L = (shift, selected = false) =>
            SvalColor.toOklch(
              SvalColor.groupBlock(color, on, shift, { more, selected })
            )[0];
          const rest = L(0);
          if (Math.abs(L(1, true) - rest) < 0.06) {
            failed.push(`selected: ${JSON.stringify({ color, on, more })}`);
          }
          if (Math.abs(L(0.5) - rest) < 0.03) {
            failed.push(`hovered: ${JSON.stringify({ color, on, more })}`);
          }
        }
      }
    }
  }
  Assert.deepEqual(failed.slice(0, 10), [], "every selected row reads apart");
});

/**
 * A preset group nested in a block of its own lightness steps off that
 * block, and its text meets its targets there from rest to selected.
 */
add_task(function a_group_nested_in_a_block_of_its_own_lightness_reads() {
  const failed = [];
  const outers = [
    { h: 95, c: 0.18, l: 0.92 },
    { h: 300, c: 0.15, l: 0.3 },
    { h: 30, c: 0.2, l: 0.7, to: { h: 60, c: 0.2, l: 0.75 } },
  ];
  for (const more of [false, true]) {
    const R = SvalColor.requirements(more);
    for (const outer of outers) {
      for (const level of [1, 2]) {
        const on = SvalColor.ownSurface(outer, more, level);
        const steps = [0, 0.5, 1];
        for (const color of SvalColor.PRESETS) {
          const ink = SvalColor.groupInk(color, on, more);
          for (const step of steps) {
            const block = SvalColor.groupBlock(color, on, step, {
              more,
              selected: step === steps.at(-1),
            });
            if (!testing.meets(rgbOf(ink.text), block, R.body)) {
              failed.push(JSON.stringify({ outer, level, color, step, more }));
            }
          }
        }
      }
    }
  }
  Assert.deepEqual(failed.slice(0, 10), [], "every nested group's text reads");
});

// A Workspace colour that runs to a second one, in each band.
const FADES = [
  { h: 262, c: 0.12, l: 0.3, mode: "dark", to: { h: 82, c: 0.062, l: 0.3 } },
  { h: 150, c: 0.1, l: 0.9, mode: "light", to: { h: 330, c: 0.06, l: 0.86 } },
  { h: 30, c: 0.2, l: 0.45, mode: "dark", to: { h: 200, c: 0.14, l: 0.42 } },
];

/**
 * A Workspace's colour keeps its end only in the shape it is stored in:
 * anything else reads as no colour.
 */
add_task(function a_workspace_colour_keeps_a_valid_end() {
  const start = { h: 262, c: 0.12, l: 0.3, mode: "dark" };
  const to = { h: 82, c: 0.06, l: 0.3 };
  Assert.deepEqual(
    SvalColor.colorOf({ ...start, to }, "workspace"),
    { ...start, to },
    "a valid end is kept"
  );
  Assert.deepEqual(
    SvalColor.colorOf({ ...start, to: { ...to, extra: 1 } }, "workspace"),
    { ...start, to },
    "an end is read for its three numbers"
  );
  for (const bad of [
    null,
    "blue",
    { h: 82, c: 0.06 },
    { h: 360, c: 0.06, l: 0.3 },
    { h: 82, c: 0.5, l: 0.3 },
    { h: 82, c: 0.06, l: 1.2 },
  ]) {
    Assert.equal(
      SvalColor.colorOf({ ...start, to: bad }, "workspace"),
      null,
      `an end of ${JSON.stringify(bad)} reads as no colour`
    );
  }
});

/**
 * The window's inks meet their targets over every colour its fade shows,
 * in both appearances, under more contrast and at any transparency, on
 * the side its start gives.
 */
add_task(function a_fading_windows_inks_meet_their_targets_across_it() {
  for (const color of FADES) {
    for (const scheme of SCHEMES) {
      for (const more of [false, true]) {
        const R = SvalColor.requirements(more);
        for (const [seeThrough, transparency] of [
          [null, 0],
          ["hud", 0.3],
          ["hud", SvalColor.maxTransparency()],
          ["blur", 0.5],
        ]) {
          const what = `${JSON.stringify(color)} ${scheme}${more ? ", more" : ""}, ${seeThrough} ${transparency}`;
          const look = SvalColor.windowLook(
            { color, transparency },
            { scheme, more, seeThrough }
          );
          Assert.ok(look.fade, `${what}: the window fades`);
          Assert.equal(look.stops.length, 5, `${what}: five places along it`);
          for (const [i, stop] of look.stops.entries()) {
            for (const [role, req] of [
              ["body", R.body],
              ["muted", R.muted],
              ["line", R.line],
              ["strong", R.body],
            ]) {
              Assert.ok(
                testing.meets(look[role], stop, req),
                `${what}: ${role} meets its target on stop ${i}`
              );
            }
          }
          const [start] = SvalColor.windowTints(color, scheme, more);
          Assert.equal(
            look.side,
            SvalColor.isDarkSurface(start, more) ? "light" : "dark",
            `${what}: the text keeps the start's side`
          );
          Assert.ok(
            !("backing" in look),
            `${what}: nothing in the window is backed`
          );
          Assert.ok(
            look.fill.startsWith("linear-gradient(in oklab to bottom"),
            `${what}: the window wears the gradient`
          );
          if (seeThrough) {
            Assert.equal(
              look.accentParts.length,
              5,
              `${what}: an accent for each place along it`
            );
          }
        }
      }
    }
  }
});

/**
 * Each end takes its counterpart in the other appearance, and the end
 * stays where the start's ink reads on it.
 */
add_task(function a_fades_ends_keep_one_ink_side_in_both_appearances() {
  for (const color of FADES) {
    for (const scheme of SCHEMES) {
      for (const more of [false, true]) {
        const R = SvalColor.requirements(more);
        const [start, end] = SvalColor.windowTints(color, scheme, more);
        const ink = SvalColor.isDarkSurface(start, more)
          ? [1, 1, 1]
          : [0, 0, 0];
        const what = `${JSON.stringify(color)} ${scheme}${more ? ", more" : ""}`;
        Assert.ok(
          testing.meets(
            ink,
            end.map(v => Math.round(v * 255) / 255),
            R.body
          ),
          `${what}: the start's purest ink reads on the end`
        );
        Assert.deepEqual(
          start,
          SvalColor.windowTint(color, scheme, more),
          `${what}: the start is the window a colour without an end has`
        );
      }
    }
  }
});

/**
 * An added end takes a group's random hue, in the start's band, and the
 * end a start brings into its band stays on the start's side.
 */
add_task(function a_workspaces_end_stays_in_its_starts_band() {
  for (const more of [false, true]) {
    for (const start of [
      { h: 262, c: 0.12, l: 0.3 },
      { h: 95, c: 0.07, l: 0.92 },
      { h: 0, c: 0.01, l: 0.88 },
      { h: 30, c: 0.2, l: 0.45 },
    ]) {
      const band = SvalColor.bandOf(start, more);
      for (const draw of [0, 0.25, 0.5, 0.9999]) {
        const what = `${JSON.stringify(start)} at ${draw}${more ? ", more" : ""}`;
        const end = SvalColor.workspaceEnd(start, draw, more);
        const hue = SvalColor.gradientEnd(start, draw).h;
        Assert.equal(end.h, hue, `${what}: the group's hue`);
        Assert.equal(
          SvalColor.bandOf(end, more),
          band,
          `${what}: in the start's band`
        );
        Assert.ok(
          SvalColor.allowedLs(end.h, end.c, more).some(
            l => Math.abs(l - end.l) < 0.003
          ) || Math.abs(end.l - start.l) < 1e-9,
          `${what}: at a shade body text reads on`
        );
        if (start.c < 0.04) {
          Assert.greater(end.c, 0.04, `${what}: a grey start's end has colour`);
        }
      }
    }
  }
  const deep = { h: 262, c: 0.12, l: 0.3 };
  const pale = { h: 262, c: 0.05, l: 0.9 };
  Assert.equal(
    SvalColor.bandOf(SvalColor.endInBand(deep, pale, false), false),
    "deep",
    "a pale end follows a deep start"
  );
  Assert.equal(
    SvalColor.bandOf(SvalColor.endInBand(pale, deep, false), false),
    "pale",
    "a deep end follows a pale start"
  );
});

/**
 * What wears the window's colour wears its fade: the window's and popups'
 * gradients, the chips, the swatch and the home page's wash and glow, and
 * a group's block steps from the fade's middle.
 */
add_task(function what_wears_the_window_wears_its_fade() {
  const alphaOf = value => Number(value.match(/\/ ([\d.]+)\)/)?.[1] ?? 1);
  const color = FADES[0];
  for (const scheme of SCHEMES) {
    for (const more of [false, true]) {
      const what = `${scheme}${more ? ", more" : ""}`;
      const R = SvalColor.requirements(more);
      const look = SvalColor.windowLook(
        { color, transparency: 0.3 },
        { scheme, more, seeThrough: "hud" }
      );
      const props = SvalColor.windowProperties(look);
      for (const name of [
        "--sval-tint-image",
        "--sval-tint-popup-image",
        "--sval-tint-accent-image",
      ]) {
        Assert.ok(
          props[name].startsWith("linear-gradient("),
          `${what}: ${name} is the gradient`
        );
      }
      Assert.ok(
        props["--sval-tint-fill"].endsWith(SvalColor.css(look.tint)),
        `${what}: the solid fill stands on the middle colour`
      );
      Assert.equal(
        look.block.l,
        SvalColor.toOklch(look.stops[2])[0],
        `${what}: a group's block steps from the middle`
      );
      const chip = SvalColor.chipOf(color, { scheme, more });
      Assert.ok(chip.image.startsWith("linear-gradient("), `${what}: chip`);
      for (const stop of chip.image.match(/rgb\([^)]*\)/g)) {
        Assert.ok(
          testing.meets(rgbOf(chip.ink), rgbOf(stop), R.body),
          `${what}: the chip's text reads on ${stop}`
        );
      }
      Assert.ok(
        SvalColor.swatchOf(color, "workspace", { scheme, more }).startsWith(
          "linear-gradient("
        ),
        `${what}: the swatch shows the gradient`
      );
      const { home } = look;
      Assert.ok(home.wash.startsWith("linear-gradient("), `${what}: wash`);
      Assert.ok(home.glow.startsWith("linear-gradient("), `${what}: glow`);
      for (const stop of home.wash.match(/rgb\([^)]*\)/g)) {
        Assert.equal(alphaOf(stop), home.alpha, `${what}: wash strength`);
      }
      const one = SvalColor.windowLook({ color: "blue" }, { scheme, more });
      Assert.ok(
        !("--sval-tint-image" in SvalColor.windowProperties(one)),
        `${what}: one colour has no gradient`
      );
    }
  }
});

/**
 * A gradient keeps the angle it starts from only beside its end, as a
 * whole number of degrees, and draws from that side across to the other.
 */
add_task(function a_gradient_keeps_and_draws_its_angle() {
  const block = { h: 350, c: 0.15, l: 0.8, to: { h: 150, c: 0.15, l: 0.85 } };
  const window = { ...FADES[0] };
  for (const [color, kind] of [
    [block, "group"],
    [window, "workspace"],
  ]) {
    for (const a of [0, 90, 359]) {
      Assert.deepEqual(
        SvalColor.colorOf({ ...color, a }, kind),
        { ...color, a },
        `${kind}: ${a}° is kept`
      );
    }
    for (const a of [360, -1, 45.5, "45", null]) {
      Assert.equal(
        SvalColor.colorOf({ ...color, a }, kind),
        null,
        `${kind}: ${JSON.stringify(a)} reads as no colour`
      );
    }
    const start = { ...color };
    delete start.to;
    Assert.equal(
      SvalColor.colorOf({ ...start, a: 90 }, kind),
      null,
      `${kind}: an angle without an end reads as no colour`
    );
    Assert.ok(
      !SvalColor.sameColor(color, { ...color, a: 10 }),
      `${kind}: another angle is another colour`
    );
  }
  const stops = ["rgb(1 2 3)", "rgb(4 5 6)"];
  Assert.equal(
    SvalColor.fadeOf(stops),
    "linear-gradient(in oklab to bottom var(--sval-inline-end, right), rgb(1 2 3), rgb(4 5 6))",
    "no angle runs corner to corner"
  );
  for (const [a, css] of [
    [0, 180],
    [90, 270],
    [200, 20],
    [315, 135],
  ]) {
    Assert.equal(
      SvalColor.fadeOf(stops, a),
      `linear-gradient(in oklab ${css}deg, rgb(1 2 3), rgb(4 5 6))`,
      `starting at ${a}° runs at ${css}deg`
    );
  }
  Assert.ok(
    SvalColor.ownBlock({ ...block, a: 90 }, false).rest.includes("270deg"),
    "a group's block runs at its angle"
  );
  const look = SvalColor.windowLook(
    { color: { ...window, a: 90 }, transparency: 0.3 },
    { scheme: "dark", seeThrough: "hud" }
  );
  for (const fill of [
    look.fill,
    look.accentFill,
    look.popupFill,
    look.home.wash,
  ]) {
    Assert.ok(fill.includes("270deg"), `the window's ${fill.slice(0, 30)} too`);
  }
});

/**
 * Every place a gradient shows lies between its two ends, whatever its
 * angle, so its inks are the same at every angle and meet their targets
 * over it.
 */
add_task(function a_gradients_inks_hold_at_every_angle() {
  const block = { h: 350, c: 0.15, l: 0.8, to: { h: 150, c: 0.15, l: 0.85 } };
  const plain = SvalColor.ownBlock(block, false);
  for (const a of [0, 45, 90, 180, 270, 359]) {
    const turned = SvalColor.ownBlock({ ...block, a }, false);
    for (const role of ["side", "backed", "text", "muted", "mark", "backing"]) {
      Assert.equal(turned[role], plain[role], `${a}°: the block's ${role}`);
    }
    for (const color of FADES) {
      for (const scheme of SCHEMES) {
        const R = SvalColor.requirements(false);
        const look = SvalColor.windowLook(
          { color: { ...color, a }, transparency: 0.3 },
          { scheme, seeThrough: "hud" }
        );
        for (const stop of look.stops) {
          Assert.ok(
            testing.meets(look.body, stop, R.body),
            `${a}° ${scheme}: body text reads on every place along it`
          );
        }
      }
    }
  }
});

/**
 * A window that starts from the desktop's colour shows that colour exactly
 * at its start and runs to the Workspace's own window, which keeps the
 * start's ink side: Tokyo Night's dark background takes light ink, so dark
 * Yellow, a light surface, is drawn deep enough for it.
 */
add_task(function a_desktop_start_runs_to_the_workspace_window() {
  const night = [0x1a / 255, 0x1b / 255, 0x26 / 255];
  const R = SvalColor.requirements(false);
  for (const to of [
    "blue",
    "yellow",
    { h: 150, c: 0.1, l: 0.3, mode: "dark" },
  ]) {
    const what = JSON.stringify(to);
    const [start, end] = SvalColor.windowTints(
      { rgb: night, to },
      "dark",
      false
    );
    Assert.deepEqual(start, night, `${what}: the desktop's colour as it is`);
    Assert.ok(
      testing.meets(
        [1, 1, 1],
        end.map(v => Math.round(v * 255) / 255),
        R.body
      ),
      `${what}: the start's light ink reads on the end`
    );
  }
  const [, blue] = SvalColor.windowTints(
    { rgb: night, to: "blue" },
    "dark",
    false
  );
  Assert.equal(
    SvalColor.css(blue),
    SvalColor.css(SvalColor.windowTint("blue", "dark", false)),
    "a preset that takes the start's ink is drawn as it is alone"
  );
  const [, yellow] = SvalColor.windowTints(
    { rgb: night, to: "yellow" },
    "dark",
    false
  );
  Assert.notEqual(
    SvalColor.css(yellow),
    SvalColor.css(SvalColor.windowTint("yellow", "dark", false)),
    "a preset that takes the other ink moves to the start's side"
  );
  const look = SvalColor.windowLook(
    { color: { rgb: night, to: "blue" } },
    { scheme: "dark" }
  );
  Assert.ok(look.fade, "the window runs from one colour to the other");
});

/** A desktop start's key and sameness follow its end and its angle. */
add_task(function a_desktop_start_is_keyed_by_its_end_and_angle() {
  const night = [0x1a / 255, 0x1b / 255, 0x26 / 255];
  const keys = new Set(
    [
      { rgb: night },
      { rgb: night, to: "blue" },
      { rgb: night, to: "red" },
      { rgb: night, to: "blue", a: 90 },
    ].map(SvalColor.colorKey)
  );
  Assert.equal(keys.size, 4, "each one keyed apart");
  Assert.ok(
    SvalColor.sameColor(
      { rgb: night, to: "blue" },
      { rgb: [...night], to: "blue" }
    ),
    "the same start and end are the same choice"
  );
  Assert.ok(
    !SvalColor.sameColor({ rgb: night, to: "blue" }, "blue"),
    "a start from the desktop differs from the Workspace's colour alone"
  );
  Assert.ok(
    SvalColor.turnedOnly(
      { rgb: night, to: "blue" },
      { rgb: night, to: "blue", a: 90 }
    ),
    "an angle alone turns it"
  );
});

/**
 * An extension's frame is the window's colour exactly, in both appearances,
 * and a text colour of the extension's that would not read on it is
 * replaced by one solved for it.
 */
add_task(function an_extension_frame_is_shown_exactly() {
  const frame = [0x1b / 255, 0x1f / 255, 0x3a / 255];
  const unreadable = [0x20 / 255, 0x24 / 255, 0x44 / 255];
  for (const scheme of SCHEMES) {
    const context = { scheme, more: false };
    const look = SvalColor.windowLook({ color: { rgb: frame } }, context);
    Assert.equal(
      SvalColor.css(look.tint),
      SvalColor.css(frame),
      `${scheme}: the frame unchanged`
    );
    const { look: laid } = SvalColor.extensionLook(
      look,
      {
        frame: { rgb: frame, alpha: 1 },
        tab_background_text: { rgb: unreadable, alpha: 1 },
      },
      context
    );
    Assert.equal(laid.strong, look.strong, `${scheme}: the solved ink stays`);
  }
});

/**
 * A theme that sets only keys laid over the palette leaves a window in its
 * own palette, and a popup colour on the other side from the window's text
 * is left out.
 */
add_task(function a_partial_extension_theme_keeps_the_palette() {
  for (const scheme of SCHEMES) {
    const context = { scheme, more: false };
    const light = [1, 0.95, 0.97];
    const { look, properties } = SvalColor.extensionLook(
      null,
      {
        popup: { rgb: light, alpha: 1 },
        tab_line: { rgb: [0.25, 0.32, 0.71], alpha: 1 },
      },
      context
    );
    Assert.equal(look, null, `${scheme}: the window keeps its palette`);
    Assert.equal(
      "--sval-popup-bg" in properties,
      scheme === "light",
      `${scheme}: a light popup only on a light window`
    );
  }
});

/**
 * A solid window wears its colour on its root, as a see-through one does,
 * so a switch mixes the two colours there and lands on the root's own.
 */
add_task(function a_solid_windows_colour_blends_on_its_root() {
  const look = color =>
    SvalColor.windowLook({ color }, { scheme: "dark", seeThrough: null });
  const from = look("orange");
  const to = look("blue");
  Assert.ok(!from.accent && !from.fade, "the window is solid");
  Assert.deepEqual(
    SvalColor.blendedRoot(from, to, "100%"),
    {
      image: "none",
      color: `color-mix(in oklab, ${from.fill}, ${to.fill} 100%)`,
    },
    "the root mixes one solid colour into the other"
  );
  Assert.equal(
    SvalColor.windowProperties(to)["--sval-tint-fill"],
    to.fill,
    "and ends on the colour the root wears"
  );
});
