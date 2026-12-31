/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * A Workspace's and a group's colour in the Edit dialog: the
 * window this Workspace shows wears each choice while the dialog is open,
 * Cancel and Escape put its colour back, and Save keeps the choice in one
 * write. A custom colour and a transparency are stored as the engine keeps
 * them, the window's text reads on what is chosen, and a group's dialog
 * keeps the window's look and shows the group's block in a sample. A
 * Workspace's presets come dark and light, and a custom colour is picked on
 * a wheel and a Shade.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

const { SvalColor } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);
const { endHue } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColorPicker.sys.mjs"
);

/**
 * @param {object} engine
 * @param {string} id
 * @returns {Promise<object>} the node's appearance as the document holds it.
 */
async function storedAppearance(engine, id) {
  return (await engine.tree()).nodes[id].appearance ?? {};
}

/**
 * Opens the Edit dialog for node `id`, as Edit… does.
 *
 * @param {string} id
 * @returns {Promise<{doc: Document, closed: Promise}>} the dialog's
 *   document, its colours drawn, and the edit's end.
 */
async function openEdit(id) {
  const closed = SvalPanel.edit({ id });
  const doc = await dialogDocument(".sval-nw-swatch");
  return { doc, closed };
}

/**
 * @param {Document} doc
 * @param {string} token A preset, "" for no colour, or "custom".
 */
function clickSwatch(doc, token) {
  AccessibilityUtils.setEnv({ nonNegativeTabIndexRule: false });
  doc.querySelector(`.sval-nw-swatch[data-token="${token}"]`).click();
  AccessibilityUtils.resetEnv();
}

/**
 * @param {Document} doc
 * @param {string} label
 * @returns {Element} the colour section's slider of that name.
 */
function sliderNamed(doc, label) {
  return [...doc.querySelectorAll(".sval-cp-slider")].find(
    each => each.getAttribute("aria-label") === label
  );
}

/**
 * @param {Window} win
 * @returns {{scheme: string, more: boolean}} the appearance `win` draws in.
 */
function appearanceOf(win) {
  return {
    scheme: win.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light",
    more: win.matchMedia("(prefers-contrast: more)").matches,
  };
}

/**
 * Counts the appearance writes the panel makes from now on.
 *
 * @returns {{count: number}}
 */
function countAppearanceWrites() {
  const counter = { count: 0 };
  const engine = SvalPanel.engine;
  const mutate = engine.mutate;
  engine.mutate = function (op, ...rest) {
    // Edit's Save writes the look in one batch with the rest.
    for (const each of op?.kind === "batch" ? op.ops : [op]) {
      if (each?.kind === "setAppearance") {
        counter.count++;
      }
    }
    return mutate.call(this, op, ...rest);
  };
  registerCleanupFunction(() => {
    engine.mutate = mutate;
  });
  return counter;
}

/**
 * The contrast of `fg` on `bg`, both as a document paints them.
 *
 * @param {string} fg
 * @param {string} bg
 * @returns {{w: number, lc: number}}
 */
function paintedContrast(fg, bg) {
  const rgb = value => {
    const { r, g, b } = InspectorUtils.colorToRGBA(value);
    return [r / 255, g / 255, b / 255];
  };
  return SvalColor.contrast(rgb(fg), rgb(bg));
}

/** @returns {Promise<object>} the panel with a green Workspace. */
function greenWorkspace() {
  return withFreshPanel({
    before: ({ engine, ids }) =>
      engine.mutate({
        kind: "setAppearance",
        id: ids.workspace,
        color: "green",
        emoji: null,
        now: Date.now(),
      }),
  });
}

/**
 * @param {number} share A transparency, 0..1.
 * @returns {string} What the Transparency slider says for it.
 */
function transparencyText(share) {
  return fluentText("sval/panel.ftl", "panel-color-transparency-value", {
    args: { percent: Math.round(share * 100) },
  });
}

add_setup(async function the_window_is_ready() {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

/**
 * Each choice shows on the window at once, and Escape puts back the colour
 * the dialog opened with, writing nothing.
 */
add_task(async function escape_puts_the_colour_back() {
  const { engine, ids } = await greenWorkspace();
  Assert.equal(SvalPanel.windowColor, "green", "the window starts green");
  const writes = countAppearanceWrites();

  const { doc, closed } = await openEdit(ids.workspace);
  const dialog = document.getElementById("window-modal-dialog");
  Assert.equal(
    getComputedStyle(dialog, "::backdrop").backgroundColor,
    "rgba(0, 0, 0, 0)",
    "the window behind the dialog is unscrimmed before any colour is tried"
  );
  clickSwatch(doc, "blue");
  Assert.equal(SvalPanel.windowColor, "blue", "the window wears blue at once");
  Assert.equal(
    (await storedAppearance(engine, ids.workspace)).color,
    "green",
    "while nothing is written yet"
  );

  doc.querySelector(".sval-nw-name").focus();
  EventUtils.synthesizeKey("KEY_Escape", {}, doc.defaultView);
  await within(closed, 10_000, "the dialog closing");
  Assert.equal(SvalPanel.windowColor, "green", "Escape puts green back");
  Assert.equal(writes.count, 0, "and writes nothing");
  Assert.ok(
    !document.documentElement.hasAttribute("data-sval-no-scrim"),
    "and the window no longer previews"
  );
});

/**
 * Cancel puts the colour back as well.
 */
add_task(async function cancel_puts_the_colour_back() {
  const { ids } = await greenWorkspace();
  const { doc, closed } = await openEdit(ids.workspace);
  clickSwatch(doc, "purple");
  Assert.equal(SvalPanel.windowColor, "purple", "the window wears purple");
  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.equal(SvalPanel.windowColor, "green", "Cancel puts green back");
});

/**
 * A custom colour made in the dialog is kept on Save, in one write, as the
 * engine stores it, and the window's text reads on it.
 */
add_task(async function a_custom_colour_is_kept_in_one_write() {
  const { engine, ids } = await withFreshPanel();
  const writes = countAppearanceWrites();
  const { doc, closed } = await openEdit(ids.workspace);

  clickSwatch(doc, "red");
  clickSwatch(doc, "custom");
  const wheel = doc.querySelector(".sval-cp-wheel");
  Assert.ok(
    BrowserTestUtils.isVisible(wheel),
    "a custom colour opens its wheel"
  );
  wheel.focus();
  for (let i = 0; i < 20; i++) {
    EventUtils.synthesizeKey(
      "KEY_ArrowRight",
      { shiftKey: true },
      doc.defaultView
    );
  }
  const chosen = SvalPanel.windowColor;
  Assert.equal(typeof chosen, "object", "the window wears the custom colour");

  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.equal(
    writes.count,
    1,
    "Save writes once, however many changes led to it"
  );
  const stored = (await storedAppearance(engine, ids.workspace)).color;
  Assert.deepEqual(
    SvalColor.colorOf(stored, "workspace"),
    stored,
    "as a Workspace's custom colour this build draws"
  );
  Assert.ok(SvalColor.sameColor(stored, chosen), "the one the window wore");
  Assert.ok(SvalColor.sameColor(SvalPanel.windowColor, stored), "and wears");

  const root = getComputedStyle(document.documentElement);
  // A tinted window's toolbar is clear over the colour the window shows,
  // which its text is solved on (`--sval-tint`).
  const { w, lc } = paintedContrast(
    root.getPropertyValue("--toolbar-text-color"),
    root.getPropertyValue("--sval-tint")
  );
  Assert.greaterOrEqual(
    w,
    4.5,
    `the toolbar's text reads at ${w.toFixed(2)}:1`
  );
  Assert.greaterOrEqual(Math.abs(lc), 75, `and at Lc ${lc.toFixed(1)}`);
});

/**
 * Where the window cannot show through, the dialog offers no Transparency,
 * and a colour changed there keeps the transparency the Workspace holds for
 * the devices that can.
 */
async function transparencyIsHiddenAndKept() {
  const { engine, ids } = await withFreshPanel({
    before: ({ engine: e, ids: i }) =>
      e.mutate({
        kind: "setAppearance",
        id: i.workspace,
        color: "blue",
        emoji: null,
        transparency: 0.5,
        now: Date.now(),
      }),
  });
  const { doc, closed } = await openEdit(ids.workspace);
  const row = sliderNamed(doc, "Transparency").closest(".sval-cp-row");
  Assert.ok(
    !row.hidden && row.inert && row.hasAttribute("data-off"),
    "the window can't show through, so Transparency stays, turned off"
  );
  clickSwatch(doc, "green");
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  const stored = await storedAppearance(engine, ids.workspace);
  Assert.equal(stored.color, "green", "the colour is written");
  Assert.equal(
    stored.transparency,
    0.5,
    "with the transparency the Workspace held"
  );
  Assert.ok(
    !document.documentElement.hasAttribute("data-sval-see-through"),
    "and the window stays solid"
  );
}

/**
 * Transparency goes as far as the colour allows, shows on the window while
 * the dialog is open, and is stored with it. On macOS and Windows the window
 * shows the system's material through, unless the system reduces
 * transparency; elsewhere the dialog does not offer it.
 */
add_task(async function transparency_is_kept_and_shown_where_it_can_be() {
  const seeThrough = SvalColor.seeThroughMaterial(
    AppConstants.platform,
    query => matchMedia(query).matches
  );
  if (!seeThrough) {
    await transparencyIsHiddenAndKept();
    return;
  }
  const { engine, ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.workspace);
  const root = document.documentElement;
  const rootAlpha = () =>
    InspectorUtils.colorToRGBA(getComputedStyle(root).backgroundColor).a;
  const transparency = sliderNamed(doc, "Transparency");
  Assert.equal(
    transparency.getAttribute("aria-valuetext"),
    transparencyText(SvalColor.DEFAULT_TRANSPARENCY),
    "a Workspace that holds no transparency opens at Sval's default"
  );
  Assert.less(rootAlpha(), 1, "and its window shows through");
  clickSwatch(doc, "blue");
  transparency.focus();
  EventUtils.synthesizeKey("KEY_Home", {}, doc.defaultView);
  Assert.equal(
    rootAlpha(),
    1,
    "at no transparency the window's one background is whole"
  );
  EventUtils.synthesizeKey("KEY_End", {}, doc.defaultView);
  Assert.less(
    rootAlpha(),
    1,
    "the window shows through while the dialog is open"
  );
  Assert.equal(
    root.hasAttribute("windowsmica"),
    seeThrough === "acrylic" || seeThrough === "blur",
    "on Windows and Linux the window asks for the system's backdrop behind it"
  );
  // The header eases its colour, so it is read as the colour it is given.
  Assert.equal(
    getComputedStyle(document.getElementById("navigator-toolbox"))
      .getPropertyValue("--toolbox-background-color")
      .trim(),
    "transparent",
    "the toolbox is clear over the window's background"
  );
  for (const id of ["sval-panel-container", "browser"]) {
    Assert.equal(
      getComputedStyle(document.getElementById(id)).backgroundColor,
      "rgba(0, 0, 0, 0)",
      `#${id} is clear over the window's background`
    );
  }
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");

  const scheme = matchMedia("(prefers-color-scheme: dark)").matches
    ? "dark"
    : "light";
  Assert.equal(
    (await storedAppearance(engine, ids.workspace)).transparency,
    SvalColor.round(SvalColor.maxTransparency("blue", scheme, false), 2),
    "the transparency is written"
  );
  Assert.less(rootAlpha(), 1, "and the window keeps showing through");
});

/**
 * Sval Default is Sval's own colour at Sval's default transparency. Where the
 * window can show what is behind it, moving Transparency off that picks
 * Custom color, Sval's own colour at the new transparency. Choosing Sval
 * Default again puts the default transparency back, and saving it leaves the
 * Workspace holding neither.
 */
add_task(async function sval_default_is_sval_own_window() {
  const seeThrough = SvalColor.seeThroughMaterial(
    AppConstants.platform,
    query => matchMedia(query).matches
  );
  const { engine, ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.workspace);
  const row = sliderNamed(doc, "Transparency").closest(".sval-cp-row");
  if (!seeThrough) {
    Assert.ok(
      row.hasAttribute("data-off"),
      "the window can't show through, so Transparency is turned off"
    );
    doc.querySelector(".sval-nw-cancel").click();
    await within(closed, 10_000, "the dialog closing");
    return;
  }
  Assert.ok(!row.hidden, "Sval Default offers Transparency");
  const chosenSlot = () =>
    doc.querySelector(".sval-nw-swatch[aria-checked='true']").dataset.slot;
  Assert.equal(chosenSlot(), "", "a Workspace with no colour is Sval Default");
  const root = document.documentElement;
  const transparency = sliderNamed(doc, "Transparency");
  transparency.focus();
  EventUtils.synthesizeKey("KEY_End", {}, doc.defaultView);
  Assert.equal(
    chosenSlot(),
    "",
    "Sval Default stays chosen at another transparency"
  );
  Assert.equal(SvalPanel.windowColor ?? null, null, "in Sval's own colour");
  Assert.ok(
    root.hasAttribute("data-sval-see-through"),
    "the window shows through"
  );
  Assert.ok(
    root.hasAttribute("data-sval-translucent"),
    "and its menus show through with it"
  );
  Assert.less(
    InspectorUtils.colorToRGBA(getComputedStyle(root).backgroundColor).a,
    1,
    "its background lets what is behind it through"
  );
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  let stored = await storedAppearance(engine, ids.workspace);
  Assert.equal(
    stored.transparency,
    SvalColor.round(SvalColor.maxTransparency(), 2),
    "the transparency is written"
  );
  Assert.ok(
    root.hasAttribute("data-sval-see-through"),
    "and the window keeps showing through"
  );

  const again = await openEdit(ids.workspace);
  Assert.equal(
    again.doc.querySelector(".sval-nw-swatch[aria-checked='true']").dataset
      .slot,
    "",
    "it opens on Sval Default"
  );
  Assert.equal(
    sliderNamed(again.doc, "Transparency").getAttribute("aria-valuetext"),
    transparencyText(SvalColor.maxTransparency()),
    "at the transparency it was given"
  );
  clickSwatch(again.doc, "blue");
  Assert.equal(
    sliderNamed(again.doc, "Transparency").getAttribute("aria-valuetext"),
    transparencyText(SvalColor.maxTransparency()),
    "a preset keeps the transparency"
  );
  again.doc.querySelector(".sval-nw-cancel").click();
  await within(again.closed, 10_000, "the dialog closing");
  stored = await storedAppearance(engine, ids.workspace);
  Assert.equal(stored.color ?? null, null, "the Workspace holds no colour");
});

/**
 * A system that reduces transparency gets the solid window, and the dialog
 * hides Transparency and keeps the stored value, on every platform.
 */
add_task(async function reduced_transparency_hides_it_and_keeps_it() {
  await SpecialPowers.pushPrefEnv({
    set: [["ui.prefersReducedTransparency", 1]],
  });
  await TestUtils.waitForCondition(
    () => matchMedia("(prefers-reduced-transparency: reduce)").matches,
    "the system reduces transparency"
  );
  await transparencyIsHiddenAndKept();
  await SpecialPowers.popPrefEnv();
});

/**
 * A group's dialog looks like the window's other dialogs whatever colour is
 * chosen, and shows a sample of the group's rows above the swatches for
 * every colour, no colour included, drawn as the panel draws them. It fits
 * its width, and shows a wheel of every hue, whose intensity the arrow keys
 * move and which picks Custom color when turned, with Shade beside it and
 * no Transparency.
 */
add_task(async function a_groups_dialog_shows_its_block_in_a_sample() {
  const { engine, ids } = await withFreshPanel();
  const workspace = await openEdit(ids.workspace);
  const cardOf = doc =>
    doc.defaultView.getComputedStyle(doc.querySelector("sval-dialog"));
  const windows = cardOf(workspace.doc).backgroundColor;
  workspace.doc.querySelector(".sval-nw-cancel").click();
  await within(workspace.closed, 10_000, "the Workspace's dialog closing");

  const { doc, closed } = await openEdit(ids.groupA);
  const view = doc.defaultView;
  const card = () => cardOf(doc).backgroundColor;
  Assert.equal(card(), windows, "the card is the window's dialog");
  Assert.equal(
    doc.querySelectorAll(".sval-nw-swatch").length,
    SvalColor.PRESETS.length + 2,
    "a group's presets are one row"
  );
  const sample = doc.querySelector(".sval-cp-sample");
  const header = sample.querySelector(".sval-row");
  Assert.ok(BrowserTestUtils.isVisible(sample), "a sample shows");
  Assert.ok(
    sample.compareDocumentPosition(doc.querySelector(".sval-nw-colors")) &
      Node.DOCUMENT_POSITION_FOLLOWING,
    "above the swatches"
  );
  Assert.ok(!header.hasAttribute("data-sval-fill"), "with no colour, no block");
  clickSwatch(doc, "orange");
  Assert.ok(header.hasAttribute("data-sval-fill"), "a preset draws its block");
  Assert.equal(card(), windows, "and the card stays the window's");
  const orange = view.getComputedStyle(header).backgroundColor;

  const wheel = doc.querySelector(".sval-cp-wheel");
  Assert.ok(
    !BrowserTestUtils.isVisible(wheel),
    "with a preset chosen, the wheel waits for Custom"
  );
  const chosenSlot = () =>
    doc.querySelector(".sval-nw-swatch[aria-checked='true']").dataset.slot;
  clickSwatch(doc, "custom");
  Assert.ok(BrowserTestUtils.isVisible(wheel), "Custom shows the wheel");
  Assert.equal(card(), windows, "the card stays the window's for it too");
  clickSwatch(doc, "orange");
  Assert.equal(chosenSlot(), "orange", "a preset picks itself again");
  Assert.ok(!BrowserTestUtils.isVisible(wheel), "and hides the wheel");
  clickSwatch(doc, "custom");
  // The frame grows to the card a moment after it does.
  await TestUtils.waitForCondition(
    () => doc.documentElement.scrollWidth <= doc.documentElement.clientWidth,
    "the dialog fits its width"
  );
  const canvas = wheel.querySelector("canvas");
  const context = canvas.getContext("2d");
  const R = canvas.width / 2;
  const hues = [0, 90, 180, 270].map(deg => {
    const a = (deg * Math.PI) / 180;
    const [r, g, b] = context.getImageData(
      Math.floor(R + 0.8 * R * Math.cos(a)),
      Math.floor(R - 0.8 * R * Math.sin(a)),
      1,
      1
    ).data;
    return SvalColor.toOklch([r / 255, g / 255, b / 255])[2];
  });
  Assert.greater(
    Math.max(...hues) - Math.min(...hues),
    180,
    `the wheel holds every hue: ${hues.map(Math.round).join(", ")}`
  );
  Assert.ok(
    BrowserTestUtils.isVisible(sliderNamed(doc, "Shade")),
    "a group has a Shade"
  );
  const fill = () => view.getComputedStyle(header).backgroundColor;
  wheel.focus();
  for (let i = 0; i < 10; i++) {
    EventUtils.synthesizeKey("KEY_ArrowDown", { shiftKey: true }, view);
  }
  Assert.equal(
    wheel.getAttribute("aria-valuenow"),
    "0",
    "down to no intensity"
  );
  const grey = fill();
  for (let i = 0; i < 10; i++) {
    EventUtils.synthesizeKey("KEY_ArrowUp", { shiftKey: true }, view);
  }
  Assert.equal(
    wheel.getAttribute("aria-valuenow"),
    "100",
    "and up to its most"
  );
  Assert.notEqual(fill(), grey, "and the sample follows it");
  Assert.ok(!sliderNamed(doc, "Transparency"), "a group has no transparency");

  clickSwatch(doc, "orange");
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  await SvalPanel.refresh();
  Assert.equal(
    (await storedAppearance(engine, ids.groupA)).color,
    "orange",
    "Save keeps the preset"
  );
  const rgba = color => {
    const { r, g, b, a } = InspectorUtils.colorToRGBA(color);
    return [r, g, b, a * 255];
  };
  const row = getComputedStyle(SvalPanel._rowElementFor(ids.groupA));
  Assert.lessOrEqual(
    apart(rgba(row.backgroundColor), rgba(orange)),
    1,
    `and the group's row is the sample's: ${row.backgroundColor}, ${orange}`
  );
});

/**
 * A coloured group's quieter text, such as an unloaded tab's name, is the
 * muted ink solved on its block, and reads on the block as the row draws it.
 */
add_task(async function a_groups_muted_text_reads_on_its_block() {
  const { engine, ids } = await withFreshPanel();
  for (const color of ["yellow", { h: 150, c: 0.2 }]) {
    await engine.mutate({
      kind: "setAppearance",
      id: ids.groupA,
      color,
      emoji: null,
      now: Date.now(),
    });
    await SvalPanel.refresh();
    const row = SvalPanel._rowElementFor(ids.groupA);
    const style = getComputedStyle(row);
    const muted = style.getPropertyValue("--sval-accent-muted").trim();
    Assert.ok(muted, `${JSON.stringify(color)} has its muted ink`);
    Assert.equal(
      style.getPropertyValue("--text-color-deemphasized").trim(),
      muted,
      "which is the row's quieter text"
    );
    const { w, lc } = paintedContrast(muted, style.backgroundColor);
    Assert.greaterOrEqual(w, 4.5, `it reads at ${w.toFixed(2)}:1`);
    Assert.greaterOrEqual(Math.abs(lc), 60, `and at Lc ${lc.toFixed(1)}`);
  }
});

/**
 * A Workspace's presets come in two rows. The version that suits the
 * appearance is the preset itself; the other is a custom colour that stays
 * as its swatch shows it, in both appearances. White takes Black's place in
 * the light row.
 */
add_task(async function each_preset_comes_dark_and_light() {
  const { engine, ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.workspace);
  const { scheme, more } = appearanceOf(doc.defaultView);
  const other = scheme === "dark" ? "light" : "dark";
  const bySlot = slot => doc.querySelector(`[data-slot="${slot}"]`);

  Assert.equal(
    doc.querySelectorAll(
      '.sval-nw-swatch[data-row="2"]:not([data-slot="custom"])'
    ).length,
    SvalColor.PRESETS.length,
    "the light row holds a swatch under each preset"
  );
  Assert.ok(bySlot("light:white"), "White among them");
  Assert.ok(!bySlot("light:black"), "in Black's place");

  clickSwatch(doc, "pink");
  Assert.equal(
    bySlot(`${scheme}:pink`).getAttribute("aria-checked"),
    "true",
    "the version that suits the appearance is the preset"
  );
  Assert.equal(SvalPanel.windowColor, "pink", "which the window wears");

  AccessibilityUtils.setEnv({ nonNegativeTabIndexRule: false });
  bySlot(`${other}:pink`).click();
  AccessibilityUtils.resetEnv();
  const chosen = SvalPanel.windowColor;
  Assert.equal(typeof chosen, "object", "the other version is custom");
  Assert.deepEqual(
    chosen,
    SvalColor.presetVersion("pink", other, scheme, more),
    "pink's window in the other appearance"
  );
  Assert.equal(
    bySlot(`${other}:pink`).getAttribute("aria-checked"),
    "true",
    "and its swatch is the one chosen"
  );
  Assert.ok(
    doc.querySelector(".sval-cp-custom").hidden,
    "the wheel waits for Custom"
  );
  Assert.deepEqual(
    SvalColor.windowTint(chosen, "dark", more),
    SvalColor.windowTint(chosen, "light", more),
    "it stays as shown in both appearances"
  );

  AccessibilityUtils.setEnv({ nonNegativeTabIndexRule: false });
  bySlot("light:white").click();
  AccessibilityUtils.resetEnv();
  const white = SvalPanel.windowColor;
  Assert.equal(white.c, 0, "White is neutral");
  Assert.equal(
    white.l,
    SvalColor.allowedLs(white.h, 0, more).at(-1),
    "at the lightest the text allows"
  );
  Assert.ok(
    !SvalColor.isDarkSurface(SvalColor.windowTint(white, scheme, more), more),
    "and takes dark text"
  );

  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.deepEqual(
    (await storedAppearance(engine, ids.workspace)).color,
    white,
    "Save keeps White"
  );
});

/**
 * The wheel picks the hue and intensity under the pointer at the Workspace
 * colour's shade, and its arrow keys move them. Shade runs over every
 * lightness the text allows, dark to light: crossing the gap turns the text
 * over by itself, and nothing in the dialog moves while the colour changes.
 */
add_task(async function the_wheel_and_shade_pick_a_colour() {
  const { ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.workspace);
  const win = doc.defaultView;
  const { scheme, more } = appearanceOf(win);
  clickSwatch(doc, "blue");
  clickSwatch(doc, "custom");
  const wheel = doc.querySelector(".sval-cp-wheel");
  const shade = sliderNamed(doc, "Shade");
  const box = wheel.getBoundingClientRect();
  // Where the parts sit in the card, which focus may scroll.
  const card = doc.querySelector(".sval-nw");
  const layout = () => {
    const top = card.getBoundingClientRect().top;
    return [
      wheel.getBoundingClientRect().top - top,
      shade.getBoundingClientRect().top - top,
      card.getBoundingClientRect().width,
      card.getBoundingClientRect().height,
    ];
  };
  const start = layout();
  const stays = what => {
    Assert.deepEqual(layout(), start, `nothing moves ${what}`);
  };
  const takesLightText = () =>
    SvalColor.isDarkSurface(
      SvalColor.windowTint(SvalPanel.windowColor, scheme, more),
      more
    );

  // Up and to the right of the centre, half way out: hue 45, half intensity.
  const R = box.width / 2;
  const at = (deg, out) => [
    R + out * R * Math.cos((deg * Math.PI) / 180),
    R - out * R * Math.sin((deg * Math.PI) / 180),
  ];
  const [x1, y1] = at(45, 0.5);
  // A slider has no accessible action: the keyboard is its accessible way
  // in (tested below), and the pointer drag is checked here.
  AccessibilityUtils.setEnv({ actionCountRule: false });
  EventUtils.synthesizeMouse(wheel, x1, y1, { type: "mousedown" }, win);
  let color = SvalPanel.windowColor;
  Assert.less(Math.abs(color.h - 45), 3, `a press picks its hue: ${color.h}`);
  Assert.less(
    Math.abs(color.c - SvalColor.CHROMA_MAX / 2),
    0.01,
    `and its intensity: ${color.c}`
  );
  const side = takesLightText();
  const [x2, y2] = at(200, 0.9);
  EventUtils.synthesizeMouse(wheel, x2, y2, { type: "mousemove" }, win);
  // A move is drawn on the next frame (`SvalColorPicker._drag`).
  await within(
    TestUtils.waitForCondition(
      () => SvalPanel.windowColor !== color,
      "the move drawn"
    ),
    10_000,
    "the move drawn"
  );
  color = SvalPanel.windowColor;
  Assert.less(Math.abs(color.h - 200), 3, `a drag follows it: ${color.h}`);
  Assert.equal(takesLightText(), side, "at the same shade");
  Assert.ok(
    SvalColor.allowedLs(color.h, color.c, more).includes(color.l),
    "at a lightness the text allows"
  );
  stays("during a drag");
  EventUtils.synthesizeMouse(wheel, x2, y2, { type: "mouseup" }, win);
  AccessibilityUtils.resetEnv();

  wheel.focus();
  EventUtils.synthesizeKey("KEY_ArrowLeft", {}, win);
  Assert.less(
    Math.abs(SvalPanel.windowColor.h - color.h - 5),
    0.2,
    "Left turns the hue"
  );
  EventUtils.synthesizeKey("KEY_ArrowUp", {}, win);
  Assert.greater(SvalPanel.windowColor.c, color.c, "and Up adds intensity");

  shade.focus();
  EventUtils.synthesizeKey("KEY_Home", {}, win);
  Assert.ok(takesLightText(), "Shade starts dark, under light text");
  Assert.equal(shade.dataset.side, "deep");
  const { h, c } = SvalPanel.windowColor;
  const allowed = SvalColor.allowedLs(h, c, more);
  Assert.equal(SvalPanel.windowColor.l, allowed[0], "at the darkest allowed");
  let flips = 0;
  let before = takesLightText();
  for (let i = 1; i < allowed.length; i++) {
    EventUtils.synthesizeKey("KEY_ArrowRight", {}, win);
    Assert.equal(SvalPanel.windowColor.l, allowed[i], "one shade at a time");
    if (takesLightText() !== before) {
      flips++;
      before = takesLightText();
    }
  }
  Assert.equal(flips, 1, "the text turns over once, at the gap");
  Assert.ok(!takesLightText(), "and Shade ends light, under dark text");
  Assert.equal(shade.dataset.side, "pale");
  stays("as Shade crosses the gap");

  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * Custom opens on the colour on show, a preset or its version for the other
 * appearance, so the person tweaks what they see. With no colour chosen it
 * opens on Sval's own window colour, whatever custom colour came before.
 */
add_task(async function custom_starts_from_the_colour_on_show() {
  const { ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.workspace);
  const { scheme, more } = appearanceOf(doc.defaultView);
  const shown = () => SvalColor.windowTint(SvalPanel.windowColor, scheme, more);
  const near = (a, b) => a.every((v, i) => Math.abs(v - b[i]) < 2 / 255);

  const ownColor = SvalColor.customFrom(null, scheme, more);
  clickSwatch(doc, "custom");
  Assert.ok(
    SvalColor.sameColor(SvalPanel.windowColor, ownColor),
    "with no colour chosen, Custom opens on Sval's own colour"
  );

  for (const row of ["1", "2"]) {
    const swatch = doc.querySelector(
      `.sval-nw-swatch[data-row="${row}"][data-col="3"]`
    );
    clickSwatch(doc, swatch.dataset.token);
    const before = shown();
    clickSwatch(doc, "custom");
    Assert.equal(
      doc.querySelector(".sval-nw-swatch[aria-checked='true']").dataset.slot,
      "custom",
      `Custom is chosen after row ${row}'s preset`
    );
    Assert.equal(typeof SvalPanel.windowColor, "object", "as a custom colour");
    Assert.ok(near(shown(), before), "that looks as the preset did");
  }

  clickSwatch(doc, "");
  clickSwatch(doc, "custom");
  Assert.ok(
    SvalColor.sameColor(SvalPanel.windowColor, ownColor),
    "after Sval Default, Custom opens on Sval's own colour again"
  );

  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * A Workspace's wheel and Shade show only while Custom color is chosen, set
 * to the colour on show when it is, and Transparency shows for every
 * colour. Custom color sits under Sval Default.
 */
add_task(async function the_custom_controls_wait_for_custom_color() {
  const { ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.workspace);
  const { scheme, more } = appearanceOf(doc.defaultView);
  const custom = doc.querySelector('.sval-nw-swatch[data-slot="custom"]');
  const own = doc.querySelector('.sval-nw-swatch[data-slot=""]');
  Assert.deepEqual(
    [custom.dataset.row, custom.dataset.col],
    ["2", "0"],
    "Custom color sits under Sval Default"
  );
  sameLength(
    custom.getBoundingClientRect().left,
    own.getBoundingClientRect().left,
    "in its column"
  );
  const chosenSlot = () =>
    doc.querySelector(".sval-nw-swatch[aria-checked='true']").dataset.slot;
  const wheel = doc.querySelector(".sval-cp-wheel");
  clickSwatch(doc, "blue");
  Assert.ok(!BrowserTestUtils.isVisible(wheel), "a preset shows no wheel");
  Assert.ok(
    !BrowserTestUtils.isVisible(sliderNamed(doc, "Shade")),
    "and no Shade"
  );

  clickSwatch(doc, "custom");
  Assert.equal(chosenSlot(), "custom");
  Assert.ok(BrowserTestUtils.isVisible(wheel), "Custom shows the wheel");
  Assert.ok(
    BrowserTestUtils.isVisible(sliderNamed(doc, "Shade")),
    "and Shade with it"
  );
  const blue = SvalColor.customFrom("blue", scheme, more);
  Assert.equal(
    wheel.getAttribute("aria-valuenow"),
    String(Math.round((blue.c / SvalColor.CHROMA_MAX) * 100)),
    "set to the preset that was on show"
  );

  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * What the home page in `tab` was last handed: the colour it names and the
 * frame colour it meets.
 *
 * @param {Element} tab
 * @returns {Promise<{tint: ?string, edge: string}>}
 */
function homeLookOf(tab) {
  return SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    const root = content.document.documentElement;
    return {
      tint: root.getAttribute("data-sval-tint"),
      edge: root.style.getPropertyValue("--g-tint").trim(),
    };
  });
}

/**
 * The home page follows every colour the window shows: each choice in the
 * Edit dialog while it is open, and the colour saved, through a preset, a
 * light custom colour, another preset and a dark custom colour.
 */
add_task(async function the_home_page_follows_each_colour() {
  const { ids } = await withFreshPanel();
  const tab = await openPage("about:home");
  const rgba = value => InspectorUtils.colorToRGBA(value);
  const followed = async what => {
    const want = {
      tint: SvalColor.colorKey(SvalPanel.windowColor),
      edge: rgba(
        getComputedStyle(document.documentElement)
          .getPropertyValue("--sval-tint")
          .trim()
      ),
    };
    let seen;
    await within(
      TestUtils.waitForCondition(async () => {
        seen = await homeLookOf(tab);
        return seen.tint === want.tint;
      }, what),
      10_000,
      what
    );
    Assert.deepEqual(rgba(seen.edge), want.edge, `${what}: its frame colour`);
  };
  const choose = async (what, pick) => {
    const { doc, closed } = await openEdit(ids.workspace);
    pick(doc);
    await followed(`${what}, while the dialog is open`);
    doc.querySelector(".sval-nw-create").click();
    await within(closed, 10_000, "the dialog closing");
    await followed(`${what}, saved`);
  };
  const shadeTo = (doc, key) => {
    clickSwatch(doc, "custom");
    sliderNamed(doc, "Shade").focus();
    EventUtils.synthesizeKey(key, {}, doc.defaultView);
  };
  await choose("a preset", doc => clickSwatch(doc, "blue"));
  await choose("a light custom colour", doc => shadeTo(doc, "KEY_End"));
  await choose("another preset", doc => clickSwatch(doc, "purple"));
  await choose("a dark custom colour", doc => shadeTo(doc, "KEY_Home"));
  BrowserTestUtils.removeTab(tab);
});

/**
 * @param {Element} el
 * @returns {string} The colour `el` fills with.
 */
function fillOf(el) {
  return getComputedStyle(el).backgroundColor;
}

/**
 * @param {string} color A computed CSS colour.
 * @returns {number} Its OKLCH lightness.
 */
function lightnessOf(color) {
  const { r, g, b } = InspectorUtils.colorToRGBA(color);
  return SvalColor.toOklch([r / 255, g / 255, b / 255])[0];
}

/**
 * A selected tab in a coloured group reads apart from the group's other
 * rows on an untinted window and on a coloured one, where the block at rest
 * already sits as deep as its text allows, and the stylesheet draws each
 * row's block as `SvalColor.groupBlock` does.
 */
add_task(async function a_selected_tab_stands_out_in_its_coloured_group() {
  const { engine, ids } = await withFreshPanel();
  const view = window;
  const { more } = appearanceOf(view);
  const look = async (id, color) => {
    await engine.mutate({
      kind: "setAppearance",
      id,
      color,
      emoji: null,
      now: Date.now(),
    });
    await SvalPanel.refresh();
  };
  await look(ids.groupA, "red");
  await viewTab(ids.tab2);
  for (const windowColor of [null, "yellow"]) {
    await look(ids.workspace, windowColor);
    const on = SvalPanel.windowBlockSurface();
    const rest = fillOf(SvalPanel._rowElementFor(ids.tab1));
    const selected = fillOf(SvalPanel._rowElementFor(ids.tab2));
    const drawn = SvalColor.groupBlock("red", on, 0, { more });
    const drawnSelected = SvalColor.groupBlock("red", on, 1, {
      more,
      selected: true,
    });
    const what = windowColor ?? "an untinted window";
    Assert.less(
      Math.abs(lightnessOf(rest) - SvalColor.toOklch(drawn)[0]),
      0.01,
      `on ${what}, a tab at rest wears the block at rest`
    );
    Assert.less(
      Math.abs(lightnessOf(selected) - SvalColor.toOklch(drawnSelected)[0]),
      0.01,
      `on ${what}, the selected tab wears the selected block`
    );
    Assert.greaterOrEqual(
      Math.abs(lightnessOf(selected) - lightnessOf(rest)),
      0.06,
      `on ${what}, the selected tab reads apart from the rest`
    );
  }
  await look(ids.workspace, null);
});

/**
 * A group's custom colour has a lightness of its own: Custom starts from
 * the lightness the group's block shows, and Shade runs over every
 * lightness its text allows, the text turning over once. The End well adds
 * a second colour the wheel then edits, and its remove control takes it
 * away. The sample shows the block and the name as typed, Save keeps both
 * colours, and the group's rows wear them, the text reading on both ends.
 */
add_task(async function a_groups_shade_and_wells_pick_its_colours() {
  const { engine, ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.groupA);
  const view = doc.defaultView;
  const { more } = appearanceOf(view);
  clickSwatch(doc, "yellow");
  clickSwatch(doc, "custom");
  const start = doc.querySelector('.sval-cp-well[data-well="start"]');
  const end = doc.querySelector('.sval-cp-well[data-well="end"]');
  const startFill = () => fillOf(start.querySelector(".sval-cp-well-fill"));
  const endFill = () => fillOf(end.querySelector(".sval-cp-well-fill"));
  const block = SvalColor.groupBlock(
    "yellow",
    SvalPanel.windowBlockSurface(),
    0,
    { more }
  );
  Assert.less(
    Math.abs(lightnessOf(startFill()) - SvalColor.toOklch(block)[0]),
    0.01,
    "Custom starts at the lightness of the block"
  );

  const sample = doc.querySelector(".sval-cp-sample .sval-row");
  const ink = () =>
    lightnessOf(
      view.getComputedStyle(sample.querySelector(".sval-row-name")).color
    );
  const shade = sliderNamed(doc, "Shade");
  Assert.ok(BrowserTestUtils.isVisible(shade), "a group has a Shade");
  shade.focus();
  EventUtils.synthesizeKey("KEY_Home", {}, view);
  Assert.equal(shade.getAttribute("aria-valuenow"), "0", "at the darkest");
  let flips = 0;
  let light = ink() > 0.5;
  Assert.ok(light, "the darkest shade has light text");
  for (
    let i = 0;
    i < 400 && shade.getAttribute("aria-valuenow") !== "100";
    i++
  ) {
    EventUtils.synthesizeKey("KEY_ArrowRight", {}, view);
    if (ink() > 0.5 !== light) {
      flips++;
      light = !light;
    }
  }
  Assert.equal(shade.getAttribute("aria-valuenow"), "100", "to the lightest");
  Assert.equal(flips, 1, "the text turns over once");
  Assert.ok(!light, "to dark text");

  const add = doc.querySelector(".sval-cp-add-end");
  const remove = doc.querySelector(".sval-cp-remove-end");
  const wells = doc.querySelector(".sval-cp-well-group");
  const label = doc.getElementById(wells.getAttribute("aria-labelledby"));
  Assert.ok(BrowserTestUtils.isVisible(label), "the wells are labelled");
  Assert.ok(
    label.compareDocumentPosition(start) & Node.DOCUMENT_POSITION_FOLLOWING,
    "before them"
  );
  Assert.equal(start.getAttribute("aria-checked"), "true", "Start is edited");
  Assert.ok(!BrowserTestUtils.isVisible(end), "with no end colour");
  Assert.ok(!BrowserTestUtils.isVisible(remove), "and nothing to remove");
  const wheel = doc.querySelector(".sval-cp-wheel");
  const box = el => el.getBoundingClientRect();
  const round = box(wheel);
  const segments = box(doc.querySelector(".sval-cp-segments"));
  const shadeBox = box(shade);
  Assert.greaterOrEqual(
    segments.left,
    round.right,
    "Gradient is beside the wheel"
  );
  sameLength(segments.left, box(label).left, "under its label");
  sameLength(box(label).left, box(shade.parentElement).left, "as Shade's is");
  Assert.lessOrEqual(segments.bottom, shadeBox.top, "over Shade");
  sameLength(segments.width, shadeBox.width, "as wide");
  const column = box(label.closest(".sval-cp-side"));
  sameLength(
    column.top + column.height / 2,
    round.top + round.height / 2,
    "the column is centred on the wheel"
  );
  sameLength(
    box(doc.querySelector(".sval-cp-custom")).bottom,
    round.bottom,
    "and nothing sits under the wheel"
  );
  const hueOf = () =>
    Number(/hue (\d+)/.exec(wheel.getAttribute("aria-valuetext"))[1]);
  const startHue = hueOf();
  const draw = endHue.next;
  atTaskEnd(() => (endHue.next = draw));
  endHue.next = () => 0.5;
  add.click();
  Assert.ok(BrowserTestUtils.isVisible(end), "Add end color adds End");
  Assert.ok(!BrowserTestUtils.isVisible(add), "and goes");
  Assert.notEqual(endFill(), startFill(), "End is a colour of its own");
  const apartBy = Math.abs(((hueOf() - startHue + 540) % 360) - 180);
  Assert.greaterOrEqual(apartBy, 60, `round the wheel from Start: ${apartBy}`);
  Assert.less(Math.abs(apartBy - 180), 2, "where the draw puts it");
  Assert.less(
    Math.abs(lightnessOf(endFill()) - lightnessOf(startFill())),
    0.005,
    "at Start's lightness"
  );
  Assert.equal(end.getAttribute("aria-checked"), "true", "and is edited");
  const alphaOf = el =>
    InspectorUtils.colorToRGBA(view.getComputedStyle(el).backgroundColor).a;
  Assert.notEqual(alphaOf(end), 0, "a filled segment");
  Assert.equal(alphaOf(start), 0, "beside a clear one");
  const x = box(remove);
  const endBox = box(end);
  Assert.greaterOrEqual(x.left, endBox.left, "the remove button sits in End");
  Assert.lessOrEqual(x.right, endBox.right + 1, "inside it");
  Assert.less(endBox.right - x.right, 8, "at its end");
  const first = startFill();
  wheel.focus();
  for (let i = 0; i < 12; i++) {
    EventUtils.synthesizeKey("KEY_ArrowLeft", { shiftKey: true }, view);
  }
  Assert.equal(startFill(), first, "the wheel leaves Start alone");
  Assert.notEqual(endFill(), first, "and turns End");
  Assert.ok(
    view.getComputedStyle(sample).backgroundImage.includes("gradient"),
    "the sample runs from one to the other"
  );
  end.focus();
  EventUtils.synthesizeKey("KEY_ArrowLeft", {}, view);
  Assert.equal(doc.activeElement, start, "the arrow keys move between wells");
  Assert.equal(start.getAttribute("aria-checked"), "true", "and choose one");

  remove.click();
  Assert.ok(!BrowserTestUtils.isVisible(end), "Remove end color takes it");
  Assert.equal(
    view.getComputedStyle(sample).backgroundImage,
    "none",
    "and the sample is one colour"
  );
  add.click();
  wheel.focus();
  for (let i = 0; i < 4; i++) {
    EventUtils.synthesizeKey("KEY_ArrowLeft", { shiftKey: true }, view);
  }

  const name = doc.querySelector(".sval-nw-name");
  name.focus();
  name.select();
  EventUtils.sendString("Sunny", view);
  Assert.equal(
    sample.querySelector(".sval-row-name").textContent,
    "Sunny",
    "the sample carries the name as typed"
  );

  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  await SvalPanel.refresh();
  const { color } = await storedAppearance(engine, ids.groupA);
  Assert.ok(
    color.l !== undefined && color.to?.l !== undefined,
    `Save keeps both colours with their lightness: ${JSON.stringify(color)}`
  );
  Assert.notEqual(color.to.h, color.h, "two colours");
  const row = SvalPanel._rowElementFor(ids.groupA);
  Assert.ok(
    getComputedStyle(row).backgroundImage.includes("gradient"),
    "the group's rows wear them"
  );
  if (!row.hasAttribute("data-sval-backed")) {
    const text = getComputedStyle(row.querySelector(".sval-row-name")).color;
    for (const each of [color, color.to]) {
      const fill = SvalColor.css(SvalColor.oklch(each.l, each.c, each.h));
      const { w } = paintedContrast(text, fill);
      Assert.greaterOrEqual(w, 4.5, `the text reads on each end: ${w}`);
    }
  }
});

/**
 * An End added to a grey Start, which looks the same at every hue, takes a
 * colour of its own at Start's lightness.
 */
add_task(async function a_grey_start_gives_its_end_a_colour() {
  const { ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.groupA);
  const view = doc.defaultView;
  clickSwatch(doc, "custom");
  const wheel = doc.querySelector(".sval-cp-wheel");
  wheel.focus();
  for (let i = 0; i < 20; i++) {
    EventUtils.synthesizeKey("KEY_ArrowDown", { shiftKey: true }, view);
  }
  Assert.equal(wheel.getAttribute("aria-valuenow"), "0", "a grey Start");
  const well = which =>
    doc.querySelector(`.sval-cp-well[data-well="${which}"] .sval-cp-well-fill`);
  const oklchOf = el => {
    const { r, g, b } = InspectorUtils.colorToRGBA(fillOf(el));
    return SvalColor.toOklch([r / 255, g / 255, b / 255]);
  };
  const draw = endHue.next;
  atTaskEnd(() => (endHue.next = draw));
  endHue.next = () => 0.25;
  doc.querySelector(".sval-cp-add-end").click();
  const [startL] = oklchOf(well("start"));
  const [l, c, h] = oklchOf(well("end"));
  Assert.less(Math.abs(l - startL), 0.005, "End keeps Start's lightness");
  Assert.less(
    Math.abs(c - Math.min(0.12, SvalColor.maxChroma(l, h))),
    0.01,
    `and takes a colour: ${c}`
  );
  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * A block no one ink reads on puts its rows' text on a solid backing that
 * the text reads on, and a block that reads shows none.
 */
add_task(async function a_block_no_ink_reads_on_backs_its_text() {
  const { engine, ids } = await withFreshPanel();
  const paint = color =>
    engine.mutate({
      kind: "setAppearance",
      id: ids.groupA,
      color,
      emoji: null,
      now: Date.now(),
    });
  await paint({ h: 95, c: 0.17, l: 0.92 });
  await SvalPanel.refresh();
  let row = SvalPanel._rowElementFor(ids.groupA);
  Assert.ok(!row.hasAttribute("data-sval-backed"), "a yellow that reads");
  Assert.equal(
    getComputedStyle(row.querySelector(".sval-row-name")).backgroundColor,
    "rgba(0, 0, 0, 0)",
    "has no backing"
  );
  await paint({ h: 350, c: 0.2, l: 0.9, to: { h: 130, c: 0.2, l: 0.3 } });
  await SvalPanel.refresh();
  row = SvalPanel._rowElementFor(ids.groupA);
  Assert.ok(row.hasAttribute("data-sval-backed"), "pink to dark green");
  for (const id of [ids.groupA, ids.tab2]) {
    const name = SvalPanel._rowElementFor(id).querySelector(".sval-row-name");
    const style = getComputedStyle(name);
    const { w, lc } = paintedContrast(style.color, style.backgroundColor);
    Assert.greaterOrEqual(w, 4.5, `its text reads on its backing: ${w}`);
    Assert.greaterOrEqual(Math.abs(lc), 60, `at Lc ${lc}`);
  }
});

/**
 * @param {number} x
 * @param {number} y
 * @returns {number[]} The window's colour at CSS pixel (`x`, `y`), 0..255.
 */
function pixelAt(x, y) {
  const canvas = document.createElementNS(
    "http://www.w3.org/1999/xhtml",
    "canvas"
  );
  canvas.width = 1;
  canvas.height = 1;
  const context = canvas.getContext("2d");
  context.drawWindow(window, Math.floor(x), Math.floor(y), 1, 1, "white");
  return [...context.getImageData(0, 0, 1, 1).data.slice(0, 3)];
}

/**
 * @param {number[]} a
 * @param {number[]} b
 * @returns {number} The most one channel of `a` and `b` differ by.
 */
function apart(a, b) {
  return Math.max(...a.map((v, i) => Math.abs(v - b[i])));
}

/**
 * A two-colour group draws one gradient across its whole block, corner to
 * corner: where one row meets the next, the row above and the row below
 * show the same colour, and the block's first corner and its last differ.
 */
add_task(async function a_gradient_runs_across_the_whole_block() {
  const { engine, ids } = await withFreshPanel();
  await engine.mutate({
    kind: "setAppearance",
    id: ids.groupA,
    color: { h: 350, c: 0.15, l: 0.8, to: { h: 150, c: 0.15, l: 0.85 } },
    emoji: null,
    now: Date.now(),
  });
  await SvalPanel.refresh();
  // The first tab is the one shown, whose row is lighter.
  const [header, two, three] = [ids.groupA, ids.tab2, ids.tab3].map(id =>
    SvalPanel._rowElementFor(id).getBoundingClientRect()
  );
  const x = header.right - 4;
  const up = pixelAt(x, two.bottom - 1);
  const down = pixelAt(x, three.top);
  Assert.lessOrEqual(
    apart(up, down),
    8,
    `the rows meet in one colour: ${up} and ${down}`
  );
  const first = pixelAt(header.left + 16, header.top + 4);
  const last = pixelAt(three.right - 16, three.bottom - 4);
  Assert.greater(apart(first, last), 40, `corner to corner: ${first}, ${last}`);
});

/**
 * In a small window the group's dialog, sample and wells included, stays
 * inside the window, and what does not fit scrolls.
 */
add_task(async function a_groups_dialog_stays_inside_a_small_window() {
  const { ids } = await withFreshPanel();
  const { outerWidth, outerHeight } = window;
  atTaskEnd(async () => {
    const back = BrowserTestUtils.waitForEvent(window, "resize");
    window.resizeTo(outerWidth, outerHeight);
    await within(back, 10_000, "the window growing back");
  });
  const resized = BrowserTestUtils.waitForEvent(window, "resize");
  window.resizeTo(900, 420);
  await within(resized, 10_000, "the window shrinking");
  const { doc, closed } = await openEdit(ids.groupA);
  clickSwatch(doc, "custom");
  doc.querySelector(".sval-cp-add-end").click();
  const box = doc.defaultView.frameElement.closest(".dialogBox");
  const rect = () => box.getBoundingClientRect();
  await TestUtils.waitForCondition(() => {
    const r = rect();
    return r.bottom <= window.innerHeight + 1 && r.top >= -1;
  }, "the dialog lies inside the window");
  Assert.lessOrEqual(rect().right, window.innerWidth + 1, "inside its width");
  Assert.greaterOrEqual(rect().left, -1, "on both sides");
  const page = doc.scrollingElement;
  Assert.greater(page.scrollHeight, page.clientHeight, "what does not fit");
  page.scrollTop = page.scrollHeight;
  const cancel = doc.querySelector(".sval-nw-cancel");
  const scrolls =
    cancel.getBoundingClientRect().bottom <= page.clientHeight + 1;
  Assert.ok(scrolls, "scrolls into the frame");
  cancel.click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * With scrollbars that take room, a dialog that scrolls widens by its
 * scrollbar and never scrolls sideways.
 */
add_task(async function a_scrolling_dialog_never_scrolls_sideways() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.useOverlayScrollbars", 0]] });
  const { ids } = await withFreshPanel();
  const { outerWidth, outerHeight } = window;
  atTaskEnd(async () => {
    const back = BrowserTestUtils.waitForEvent(window, "resize");
    window.resizeTo(outerWidth, outerHeight);
    await within(back, 10_000, "the window growing back");
  });
  const resized = BrowserTestUtils.waitForEvent(window, "resize");
  window.resizeTo(900, 420);
  await within(resized, 10_000, "the window shrinking");
  const { doc, closed } = await openEdit(ids.groupA);
  clickSwatch(doc, "custom");
  const page = doc.scrollingElement;
  await TestUtils.waitForCondition(
    () => page.scrollHeight > page.clientHeight,
    "the dialog scrolls"
  );
  await TestUtils.waitForCondition(
    () => page.scrollWidth <= page.clientWidth,
    "nothing runs past the frame's side"
  );
  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * A Workspace's custom colour takes an end as a group's does: Gradient
 * stands over Shade beside the wheel, with Transparency where it was, and
 * an added end takes a hue round the wheel from the start's in the
 * start's band. The window wears the fade at once, its text keeps one
 * side however End's Shade moves, and Save keeps the end, which Remove
 * takes away.
 */
add_task(async function a_workspaces_colour_runs_to_an_end() {
  const { engine, ids } = await withFreshPanel();
  const next = endHue.next;
  endHue.next = () => 0.5;
  atTaskEnd(() => {
    endHue.next = next;
  });
  const { doc, closed } = await openEdit(ids.workspace);
  const view = doc.defaultView;
  const { scheme, more } = appearanceOf(view);
  clickSwatch(doc, "custom");
  const root = document.documentElement;
  const wells = doc.querySelector(".sval-cp-well-group");
  const label = doc.getElementById(wells.getAttribute("aria-labelledby"));
  const shade = sliderNamed(doc, "Shade");
  const box = el => el.getBoundingClientRect();
  const wheel = box(doc.querySelector(".sval-cp-wheel"));
  const segments = box(doc.querySelector(".sval-cp-segments"));
  Assert.ok(BrowserTestUtils.isVisible(label), "Gradient is labelled");
  Assert.greaterOrEqual(segments.left, wheel.right, "beside the wheel");
  Assert.lessOrEqual(segments.bottom, box(shade).top, "over Shade");
  sameLength(segments.width, box(shade).width, "as wide");
  const transparency = sliderNamed(doc, "Transparency");
  if (BrowserTestUtils.isVisible(transparency)) {
    Assert.greaterOrEqual(
      box(transparency).top,
      box(shade).bottom,
      "Transparency stays under Shade"
    );
  }
  Assert.ok(!root.hasAttribute("data-sval-fade"), "one colour, no fade");

  doc.querySelector(".sval-cp-add-end").click();
  const color = SvalPanel.windowColor;
  Assert.ok(color.to, "the window wears a colour with an end");
  const end = doc.querySelector('.sval-cp-well[data-well="end"]');
  Assert.equal(end.getAttribute("aria-checked"), "true", "End is edited");
  const gap = Math.abs(((color.to.h - color.h + 540) % 360) - 180);
  Assert.greaterOrEqual(gap, 59.9, "at a hue round the wheel from Start's");
  Assert.equal(
    SvalColor.bandOf(color.to, more),
    SvalColor.bandOf(color, more),
    "in the start's band"
  );
  await TestUtils.waitForCondition(
    () => root.hasAttribute("data-sval-fade"),
    "the window fades"
  );
  Assert.ok(
    getComputedStyle(root).backgroundImage.includes("linear-gradient"),
    "the root wears the gradient across the window"
  );
  const side = root.getAttribute("data-sval-ink");
  shade.focus();
  for (const key of ["KEY_Home", "KEY_End"]) {
    EventUtils.synthesizeKey(key, {}, view);
    const now = SvalPanel.windowColor;
    Assert.equal(
      SvalColor.bandOf(now.to, more),
      SvalColor.bandOf(now, more),
      `${key}: End's Shade stays in the start's band`
    );
    Assert.equal(
      root.getAttribute("data-sval-ink"),
      side,
      `${key}: the window's text keeps its side`
    );
  }
  Assert.equal(SvalPanel.windowColor.mode, scheme, "picked in this appearance");

  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  const stored = (await storedAppearance(engine, ids.workspace)).color;
  Assert.ok(stored.to, "Save keeps the end");
  Assert.deepEqual(
    SvalColor.colorOf(stored, "workspace"),
    stored,
    "as a colour this build draws"
  );

  const again = await openEdit(ids.workspace);
  again.doc.querySelector(".sval-cp-remove-end").click();
  Assert.ok(!SvalPanel.windowColor.to, "Remove takes the end away");
  await TestUtils.waitForCondition(
    () => !root.hasAttribute("data-sval-fade"),
    "the window wears one colour"
  );
  again.doc.querySelector(".sval-nw-create").click();
  await within(again.closed, 10_000, "the dialog closing");
  Assert.ok(
    !(await storedAppearance(engine, ids.workspace)).color.to,
    "and Save stores it without"
  );
});

/** @returns {Promise<object>} the panel with a Workspace that fades. */
function fadingWorkspace() {
  return withFreshPanel({
    before: ({ engine, ids }) =>
      engine.mutate({
        kind: "setAppearance",
        id: ids.workspace,
        color: {
          h: 262,
          c: 0.12,
          l: 0.3,
          mode: "dark",
          to: { h: 82, c: 0.062, l: 0.3 },
        },
        emoji: null,
        now: Date.now(),
      }),
  });
}

/**
 * A fading Workspace's window draws one gradient across the whole of it,
 * from the top of the toolbar's start to the bottom of the window's end,
 * and its dialogs wear the gradient too.
 */
add_task(async function a_fading_window_and_its_dialog_wear_the_fade() {
  const { ids } = await fadingWorkspace();
  const root = document.documentElement;
  await TestUtils.waitForCondition(
    () => root.hasAttribute("data-sval-fade"),
    "the window fades"
  );
  const toolbox = document
    .getElementById("navigator-toolbox")
    .getBoundingClientRect();
  const first = pixelAt(toolbox.left + 4, toolbox.top + 4);
  const last = pixelAt(window.innerWidth - 4, window.innerHeight - 4);
  Assert.greater(apart(first, last), 30, `corner to corner: ${first}, ${last}`);
  const { doc, closed } = await openEdit(ids.workspace);
  const frame = doc.defaultView.frameElement.closest(".dialogBox");
  const painted = [
    doc.defaultView.getComputedStyle(doc.body).backgroundImage,
    frame.style.backgroundImage,
  ];
  Assert.ok(
    painted.some(image => image.includes("in oklab")),
    `the dialog wears the gradient: ${painted}`
  );
  // The ring turns the window's gradient as it turns.
  clickSwatch(doc, "custom");
  const ring = doc.querySelector(".sval-cp-ring");
  Assert.ok(BrowserTestUtils.isVisible(ring), "a fading colour has the ring");
  ring.focus();
  EventUtils.synthesizeKey("KEY_ArrowUp", {}, doc.defaultView);
  const { a } = SvalPanel.windowColor;
  Assert.equal(String(a), ring.getAttribute("aria-valuenow"), "it turns");
  Assert.ok(
    root.style
      .getPropertyValue("--sval-tint-image")
      .includes(`${(a + 180) % 360}deg`),
    "and so does the window"
  );

  // A drag lays only the turned gradient while it goes on, and its end
  // paints in full: the two show the same window and card.
  const win = doc.defaultView;
  const box = ring.getBoundingClientRect();
  const point = deg => [
    box.width / 2 + 66 * Math.sin((deg * Math.PI) / 180),
    box.height / 2 - 66 * Math.cos((deg * Math.PI) / 180),
  ];
  const shown = () => ({
    window: getComputedStyle(root).backgroundImage,
    windowColor: getComputedStyle(root).backgroundColor,
    card: win.getComputedStyle(doc.body).backgroundImage,
    box: getComputedStyle(frame).backgroundImage,
    ink: getComputedStyle(root).getPropertyValue("--toolbar-text-color"),
    // The card's own colours, which the ring's track is drawn in.
    track: win.getComputedStyle(ring, "::before").borderTopColor,
    cardText: win.getComputedStyle(doc.body).color,
  });
  const before = shown().track;
  AccessibilityUtils.setEnv({ actionCountRule: false });
  EventUtils.synthesizeMouse(ring, ...point(10), { type: "mousedown" }, win);
  EventUtils.synthesizeMouse(ring, ...point(120), { type: "mousemove" }, win);
  await within(
    TestUtils.waitForCondition(
      () => SvalPanel.windowColor.a === 120,
      "the drag drawn"
    ),
    10_000,
    "the drag drawn"
  );
  const during = shown();
  Assert.ok(during.window.includes("300deg"), "the window turns as it goes");
  Assert.equal(during.track, before, "the ring keeps its track as it turns");
  EventUtils.synthesizeMouse(ring, ...point(120), { type: "mouseup" }, win);
  AccessibilityUtils.resetEnv();
  Assert.equal(SvalPanel.windowColor.a, 120, "the drag ends where it was");
  Assert.equal(
    root.style.getPropertyValue("background-image"),
    "",
    "its end paints in full"
  );
  Assert.deepEqual(shown(), during, "the same as the drag showed");

  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * In a small window a Workspace's dialog, Gradient included, stays inside
 * the window, and what does not fit scrolls.
 */
add_task(async function a_workspaces_dialog_stays_inside_a_small_window() {
  const { ids } = await withFreshPanel();
  const { outerWidth, outerHeight } = window;
  atTaskEnd(async () => {
    const back = BrowserTestUtils.waitForEvent(window, "resize");
    window.resizeTo(outerWidth, outerHeight);
    await within(back, 10_000, "the window growing back");
  });
  const resized = BrowserTestUtils.waitForEvent(window, "resize");
  window.resizeTo(900, 420);
  await within(resized, 10_000, "the window shrinking");
  const { doc, closed } = await openEdit(ids.workspace);
  clickSwatch(doc, "custom");
  doc.querySelector(".sval-cp-add-end").click();
  const box = doc.defaultView.frameElement.closest(".dialogBox");
  const rect = () => box.getBoundingClientRect();
  await TestUtils.waitForCondition(() => {
    const r = rect();
    return r.bottom <= window.innerHeight + 1 && r.top >= -1;
  }, "the dialog lies inside the window");
  Assert.lessOrEqual(rect().right, window.innerWidth + 1, "inside its width");
  Assert.greaterOrEqual(rect().left, -1, "on both sides");
  const page = doc.scrollingElement;
  page.scrollTop = page.scrollHeight;
  const cancel = doc.querySelector(".sval-nw-cancel");
  Assert.lessOrEqual(
    cancel.getBoundingClientRect().bottom,
    page.clientHeight + 1,
    "its last control scrolls into the frame"
  );
  cancel.click();
  await within(closed, 10_000, "the dialog closing");
});

/**
 * While the colour has an end, a ring round the wheel turns the gradient:
 * its knob is where the gradient starts, a drag turns it with the pointer,
 * the arrow keys turn it by 15° and with Shift by 1°, and the group's
 * block and the window follow as it turns. The wheel shrinks inside the
 * ring, so the two keep the wheel's room, and Save keeps the angle.
 */
add_task(async function the_ring_turns_the_gradient() {
  const { engine, ids } = await withFreshPanel();
  const { doc, closed } = await openEdit(ids.groupA);
  const win = doc.defaultView;
  clickSwatch(doc, "custom");
  const ring = doc.querySelector(".sval-cp-ring");
  const wheel = doc.querySelector(".sval-cp-wheel");
  const dial = doc.querySelector(".sval-cp-dial");
  const size = el => el.getBoundingClientRect();
  const room = size(dial);
  Assert.ok(!BrowserTestUtils.isVisible(ring), "no ring without an end");
  sameLength(size(wheel).width, room.width, "the wheel fills");

  doc.querySelector(".sval-cp-add-end").click();
  // The custom controls grew the card, and the frame follows it a frame
  // later (`SvalDialogBox`'s `track`), moving the ring on the screen.
  await TestUtils.waitForCondition(
    () => doc.documentElement.scrollHeight <= doc.documentElement.clientHeight,
    "the dialog fits the custom controls"
  );
  Assert.ok(BrowserTestUtils.isVisible(ring), "an end brings the ring");
  Assert.less(size(wheel).width, room.width - 20, "the wheel shrinks in it");
  sameLength(size(dial).width, room.width, "in the same room");
  sameLength(size(dial).height, room.height, "both ways");

  // The group's block in the sample, which a group's edit tries each
  // colour on.
  const sample = doc.querySelector(".sval-cp-sample .sval-row");
  const fill = () => sample.style.getPropertyValue("--sval-accent-fill");
  ring.focus();
  const start = Number(ring.getAttribute("aria-valuenow"));
  EventUtils.synthesizeKey("KEY_ArrowRight", {}, win);
  let a = (start + 15) % 360;
  Assert.equal(ring.getAttribute("aria-valuenow"), String(a), "Right: 15°");
  Assert.ok(
    fill().includes(`${(a + 180) % 360}deg`),
    "the group's block turns with it"
  );
  EventUtils.synthesizeKey("KEY_ArrowLeft", { shiftKey: true }, win);
  a = (a + 359) % 360;
  Assert.equal(ring.getAttribute("aria-valuenow"), String(a), "Shift: 1°");

  // A slider has no accessible action: the keyboard is its accessible way
  // in, and the pointer drag is checked here.
  AccessibilityUtils.setEnv({ actionCountRule: false });
  const box = size(ring);
  EventUtils.synthesizeMouse(
    ring,
    box.width - 4,
    box.height / 2,
    { type: "mousedown" },
    win
  );
  Assert.equal(ring.getAttribute("aria-valuenow"), "90", "a press turns it");
  const knob = ring.querySelector(".sval-cp-ring-knob");
  // The knob's turn, from its transform's matrix.
  const turn = () => {
    const [cos, sin] = win
      .getComputedStyle(knob)
      .transform.match(/-?[\d.e-]+/g)
      .map(Number);
    return Math.round(((Math.atan2(sin, cos) * 180) / Math.PI + 360) % 360);
  };
  Assert.equal(turn(), 270, "its arrow points from 90° to the centre");
  const pressAt = deg =>
    EventUtils.synthesizeMouse(
      ring,
      box.width / 2 + 66 * Math.sin((deg * Math.PI) / 180),
      box.height / 2 - 66 * Math.cos((deg * Math.PI) / 180),
      { type: "mousedown" },
      win
    );
  pressAt(42);
  Assert.equal(ring.getAttribute("aria-valuenow"), "45", "near 45° snaps");
  Assert.equal(turn(), 225, "and the arrow turns with the knob");
  EventUtils.synthesizeMouse(ring, 0, 0, { type: "mouseup" }, win);
  pressAt(37);
  Assert.equal(ring.getAttribute("aria-valuenow"), "37", "further off stays");
  EventUtils.synthesizeMouse(ring, 0, 0, { type: "mouseup" }, win);
  pressAt(0);
  EventUtils.synthesizeMouse(ring, 0, 0, { type: "mouseup" }, win);
  EventUtils.synthesizeMouse(
    ring,
    box.width - 4,
    box.height / 2,
    { type: "mousedown" },
    win
  );
  EventUtils.synthesizeMouse(
    ring,
    box.width / 2,
    box.height + 40,
    { type: "mousemove" },
    win
  );
  await within(
    TestUtils.waitForCondition(
      () => ring.getAttribute("aria-valuenow") === "180",
      "the drag drawn"
    ),
    10_000,
    "the drag drawn"
  );
  Assert.ok(fill().includes("0deg"), "live, wherever the pointer goes");
  EventUtils.synthesizeMouse(
    ring,
    box.width / 2,
    box.height + 40,
    { type: "mouseup" },
    win
  );
  AccessibilityUtils.resetEnv();
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  const stored = (await storedAppearance(engine, ids.groupA)).color;
  Assert.equal(stored.a, 180, "Save keeps the angle");

  const again = await openEdit(ids.groupA);
  again.doc.querySelector(".sval-cp-remove-end").click();
  again.doc.querySelector(".sval-nw-create").click();
  await within(again.closed, 10_000, "the dialog closing");
  const plain = (await storedAppearance(engine, ids.groupA)).color;
  Assert.ok(!("a" in plain), "removing the end drops the angle");
});
