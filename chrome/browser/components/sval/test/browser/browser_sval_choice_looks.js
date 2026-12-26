/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * `sval-choice` draws its three looks from its own sheets: no rule of
 * Firefox's page sheets reaches an option's box or radio, in any state.
 * Its colours are the colour roles (`sval-roles.css`) in light and dark,
 * so a Workspace's colours reach it, and an unchosen option draws no fill
 * of its own, so a see-through window shows through it. Under forced
 * colours it draws in the system's colours. Settings is the page with the
 * most Firefox sheets, so the tasks build the choices there.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const PROPS = [
  "color",
  "background-color",
  "background-image",
  "border-top-color",
  "border-top-width",
  "border-top-style",
  "border-top-left-radius",
  "opacity",
  "width",
  "height",
  "min-height",
  "padding-top",
  "padding-left",
  "margin-top",
  "margin-left",
  "font-size",
  "font-weight",
  "font-family",
  "line-height",
  "box-shadow",
  "outline-color",
  "outline-style",
  "outline-width",
  "cursor",
  "appearance",
  "accent-color",
];

const LOOKS = ["segments", "cards", "list"];

/**
 * A choice in each look, its first option chosen, in a Sval pane of `ui`'s
 * page.
 *
 * @param {object} ui
 * @returns {Promise<Element[]>}
 */
async function samples(ui) {
  await ui.view.show("sync");
  const doc = ui.page.document;
  const box = doc.createElement("div");
  // A choice fades between its colours; read without the fade, a scheme's
  // colour is the one it ends on.
  box.style.setProperty("--sval-dur", "0s");
  const choices = LOOKS.map(look => {
    const choice = doc.createElement("sval-choice");
    choice.setAttribute("look", look);
    choice.setAttribute("aria-label", look);
    choice.setAttribute("value", "a");
    for (const value of ["a", "b"]) {
      const option = doc.createElement("sval-choice-option");
      option.value = value;
      option.textContent = `Option ${value}`;
      if (look === "cards") {
        const note = doc.createElement("span");
        note.slot = "description";
        note.textContent = "What it does";
        option.append(note);
      }
      choice.append(option);
    }
    return choice;
  });
  box.append(...choices);
  ui.view.paneElement("sync").querySelector(".sval-card").append(box);
  atTaskEnd(() => box.remove());
  for (const choice of choices) {
    await choiceDrawn(choice);
  }
  return choices;
}

/**
 * The parts of `option` whose look is under test.
 *
 * @param {Element} option
 * @returns {Element[]}
 */
function partsOf(option) {
  return [
    ...["option", "radio", "label", "description"].map(id =>
      option.shadowRoot.getElementById(id)
    ),
    option,
  ];
}

/**
 * The computed look of each of `option`'s parts in `state`.
 *
 * @param {Element} option
 * @param {string[]|"disabled"} state
 * @returns {Promise<object[]>}
 */
async function lookIn(option, state) {
  const radio = choiceRadio(option);
  const box = option.shadowRoot.getElementById("option");
  if (state === "disabled") {
    option.disabled = true;
    await fieldDrawn(option);
  } else {
    for (const s of state) {
      InspectorUtils.addPseudoClassLock(s === ":hover" ? box : radio, s);
    }
  }
  const looks = partsOf(option).map(part => {
    const cs = part.documentGlobal.getComputedStyle(part);
    return Object.fromEntries(PROPS.map(p => [p, cs.getPropertyValue(p)]));
  });
  if (state === "disabled") {
    option.disabled = false;
    await fieldDrawn(option);
  } else {
    for (const s of state) {
      InspectorUtils.removePseudoClassLock(s === ":hover" ? box : radio, s);
    }
  }
  return looks;
}

add_task(async function no_firefox_sheet_reaches_the_options() {
  const ui = await openSettings();
  const choices = await samples(ui);
  const doc = ui.page.document;
  const sheets = InspectorUtils.getAllStyleSheets(doc, true).filter(s =>
    /\/(in-content\/common|global)(-shared)?\.css$/.test(s.href ?? "")
  );
  Assert.ok(
    sheets.some(s => s.href.endsWith("in-content/common.css")),
    "the page has Firefox's in-content sheet"
  );
  const states = [[], [":hover"], [":focus-visible"], "disabled"];
  const options = choices.flatMap(choice => choice.options);
  const withSheets = new Map();
  for (const option of options) {
    const looks = [];
    for (const s of states) {
      looks.push(await lookIn(option, s));
    }
    withSheets.set(option, looks);
  }
  for (const s of sheets) {
    s.disabled = true;
  }
  atTaskEnd(() => sheets.forEach(s => (s.disabled = false)));
  for (const option of options) {
    for (const [i, s] of states.entries()) {
      const without = await lookIn(option, s);
      // An option's box and words are as wide as the page lays its group
      // out; the radio's width is its own.
      const differs = without.flatMap((part, n) =>
        PROPS.filter(
          p =>
            !(n !== 1 && p === "width") &&
            part[p] !== withSheets.get(option)[i][n][p]
        ).map(
          p =>
            `part ${n} ${p}: ${withSheets.get(option)[i][n][p]} with, ${part[p]} without`
        )
      );
      Assert.deepEqual(
        differs,
        [],
        `${option.look} ${option.value} looks the same in ${s === "disabled" ? s : s.join("") || "rest"} without Firefox's sheets`
      );
    }
  }
});

/**
 * The colour a role resolves to at `el`.
 *
 * @param {Element} el
 * @param {string} name A role's name without `--sval-`.
 * @returns {object}
 */
function role(el, name) {
  const value = el.documentGlobal
    .getComputedStyle(el)
    .getPropertyValue(`--sval-${name}`)
    .trim();
  Assert.ok(value, `the role --sval-${name} is set`);
  return InspectorUtils.colorToRGBA(value);
}

const rgba = color => InspectorUtils.colorToRGBA(color);

/**
 * `el`'s computed style.
 *
 * @param {Element} el
 * @returns {CSSStyleDeclaration}
 */
const cs = el => el.documentGlobal.getComputedStyle(el);

/**
 * The box an option draws: a card is the option itself, and a segment or a
 * row its label.
 *
 * @param {Element} option
 * @returns {Element}
 */
const boxOf = option =>
  option.look === "cards" ? option : option.shadowRoot.getElementById("option");

/**
 * @param {Element} el An option or a part of one.
 * @returns {string} The look it is drawn in.
 */
const lookOf = el => el.look ?? el.getRootNode().host.look;

/**
 * Checks each look's colours against the roles it reads.
 *
 * @param {Element[]} choices As `samples` makes them.
 * @param {string} scheme
 */
function assertRoles(choices, scheme) {
  const [segments, cards, list] = choices;
  const [segOn, segOff] = segments.options;
  const [cardOn, cardOff] = cards.options;
  const [listOn, listOff] = list.options;
  for (const [el, prop, name] of [
    [boxOf(segOn), "backgroundColor", "ink"],
    [boxOf(segOn), "color", "inverse"],
    [boxOf(segOff), "color", "ink"],
    [boxOf(cardOff), "borderTopColor", "border"],
    [boxOf(cardOff), "color", "ink"],
    [choiceRadio(cardOn), "borderTopColor", "accent"],
    [choiceRadio(listOn), "borderTopColor", "accent"],
    [choiceRadio(listOff), "borderTopColor", "ink-muted"],
    [cardOff.shadowRoot.getElementById("description"), "color", "ink-muted"],
  ]) {
    Assert.deepEqual(
      rgba(cs(el)[prop]),
      role(el, name),
      `${scheme}: ${lookOf(el)} draws its ${prop} from --sval-${name}`
    );
  }
  const accent = role(cardOn, "accent");
  const fill = rgba(cs(boxOf(cardOn)).backgroundColor);
  Assert.deepEqual(
    [fill.r, fill.g, fill.b],
    [accent.r, accent.g, accent.b],
    `${scheme}: a chosen card is tinted with --sval-accent`
  );
  Assert.less(fill.a, 0.2, "and lets the page show through");
  for (const el of [segOff, cardOff, listOn, listOff].map(boxOf)) {
    Assert.equal(
      rgba(cs(el).backgroundColor).a,
      0,
      `${scheme}: an unchosen ${lookOf(el)} option has no fill`
    );
  }
  Assert.ok(
    cs(fieldInner(segments)).boxShadow.includes("inset"),
    `${scheme}: the segments' track is a line`
  );
  Assert.equal(
    rgba(cs(fieldInner(segments)).backgroundColor).a,
    0,
    "with no fill of its own"
  );
}

/**
 * The colour `el` is painted on: each background from it out to the first
 * opaque one, a shadow root's parts over their host, composited.
 *
 * @param {Element} el
 * @returns {{r: number, g: number, b: number}}
 */
function paintedUnder(el) {
  const layers = [];
  for (
    let node = el;
    node;
    node = node.parentElement ?? node.getRootNode().host
  ) {
    const bg = rgba(cs(node).backgroundColor);
    if (bg.a > 0) {
      layers.unshift(bg);
    }
    if (bg.a === 1) {
      break;
    }
  }
  Assert.equal(layers[0]?.a, 1, "something opaque is behind the option");
  return layers.slice(1).reduce(
    (under, top) => ({
      r: top.r * top.a + under.r * (1 - top.a),
      g: top.g * top.a + under.g * (1 - top.a),
      b: top.b * top.a + under.b * (1 - top.a),
    }),
    layers[0]
  );
}

add_task(async function a_hovered_choice_keeps_its_ink_readable() {
  const { contrast } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalColor.sys.mjs"
  );
  const ui = await openSettings();
  const choices = await samples(ui);
  const unit = c => [c.r / 255, c.g / 255, c.b / 255];
  for (const [scheme, dark] of [
    ["light", 0],
    ["dark", 1],
  ]) {
    await SpecialPowers.pushPrefEnv({
      set: [
        ["ui.systemUsesDarkTheme", dark],
        ["layout.css.prefers-color-scheme.content-override", dark ? 0 : 1],
      ],
    });
    await TestUtils.waitForCondition(
      () =>
        ui.page.matchMedia("(prefers-color-scheme: dark)").matches === !!dark,
      `the page in ${scheme}`
    );
    for (const choice of choices) {
      for (const option of choice.options) {
        const box = option.shadowRoot.getElementById("option");
        const label = option.shadowRoot.getElementById("label");
        const before = cs(boxOf(option)).backgroundColor;
        for (const el of [option, box]) {
          InspectorUtils.addPseudoClassLock(el, ":hover");
        }
        const ink = unit(rgba(cs(label).color));
        const fill = unit(paintedUnder(label));
        const hovered = cs(boxOf(option)).backgroundColor;
        for (const el of [option, box]) {
          InspectorUtils.removePseudoClassLock(el, ":hover");
        }
        const { w, lc } = contrast(ink, fill);
        const what = `${scheme}: a hovered ${option.checked ? "chosen" : "unchosen"} option in ${choice.look}`;
        // Body text meets APCA Lc 75 and WCAG 2 4.5:1 on any Workspace colour.
        Assert.greaterOrEqual(w, 4.5, `${what} reads at ${w.toFixed(2)}:1`);
        Assert.greaterOrEqual(lc, 75, `${what} reads at Lc ${lc.toFixed(1)}`);
        if (option.checked) {
          Assert.equal(hovered, before, `${what} keeps its chosen fill`);
        }
      }
    }
    await SpecialPowers.popPrefEnv();
  }
});

add_task(async function light_and_dark_draw_from_the_roles() {
  const ui = await openSettings();
  const choices = await samples(ui);
  for (const [scheme, dark] of [
    ["light", 0],
    ["dark", 1],
  ]) {
    await SpecialPowers.pushPrefEnv({
      set: [
        ["ui.systemUsesDarkTheme", dark],
        ["layout.css.prefers-color-scheme.content-override", dark ? 0 : 1],
      ],
    });
    await TestUtils.waitForCondition(
      () =>
        ui.page.matchMedia("(prefers-color-scheme: dark)").matches === !!dark,
      `the page in ${scheme}`
    );
    assertRoles(choices, scheme);
    await SpecialPowers.popPrefEnv();
  }
});

add_task(async function a_workspace_colour_reaches_every_look() {
  const ui = await openSettings();
  const choices = await samples(ui);
  // A Workspace colours a surface by setting its roles (`SvalTheme`).
  const box = choices[0].parentElement;
  box.style.setProperty("--sval-accent", "rgb(200, 30, 120)");
  box.style.setProperty("--sval-ink", "rgb(10, 80, 40)");
  const [segments, cards, list] = choices;
  Assert.deepEqual(
    rgba(cs(boxOf(segments.options[0])).backgroundColor),
    rgba("rgb(10, 80, 40)"),
    "a chosen segment takes the Workspace's ink"
  );
  Assert.deepEqual(
    rgba(cs(choiceRadio(cards.options[0])).borderTopColor),
    rgba("rgb(200, 30, 120)"),
    "a chosen card's radio takes its accent"
  );
  Assert.deepEqual(
    rgba(cs(choiceRadio(list.options[0])).borderTopColor),
    rgba("rgb(200, 30, 120)"),
    "and a list's radio"
  );
  Assert.deepEqual(
    rgba(cs(boxOf(list.options[1])).color),
    rgba("rgb(10, 80, 40)"),
    "an option's words take its ink"
  );
});

add_task(async function tokens_change_each_look() {
  const ui = await openSettings();
  const choices = await samples(ui);
  const [segments, cards, list] = choices;
  segments.style.setProperty("--sval-choice-segment-height", "40px");
  segments.style.setProperty("--sval-choice-segment-on-fill", "rgb(1, 2, 3)");
  cards.style.setProperty("--sval-choice-card-radius", "3px");
  cards.style.setProperty("--sval-choice-card-padding", "20px");
  list.style.setProperty("--sval-choice-mark-size", "22px");
  list.style.setProperty("--sval-choice-gap", "17px");
  Assert.equal(cs(boxOf(segments.options[1])).minHeight, "40px");
  Assert.deepEqual(
    rgba(cs(boxOf(segments.options[0])).backgroundColor),
    rgba("rgb(1, 2, 3)"),
    "a segment token sets the chosen fill"
  );
  Assert.equal(cs(boxOf(cards.options[0])).borderTopLeftRadius, "3px");
  Assert.equal(cs(boxOf(cards.options[0])).paddingTop, "20px");
  Assert.equal(cs(choiceRadio(list.options[0])).width, "22px");
  Assert.equal(cs(fieldInner(list)).rowGap, "17px");
});

add_task(async function forced_colours_draw_in_system_colours() {
  const ui = await openSettings();
  const choices = await samples(ui);
  const bc = ui.tab.linkedBrowser.browsingContext;
  bc.forcedColorsOverride = "active";
  atTaskEnd(() => (bc.forcedColorsOverride = "none"));
  await TestUtils.waitForCondition(
    () => ui.page.matchMedia("(forced-colors)").matches,
    "the page in forced colours"
  );
  const doc = ui.page.document;
  const system = value => {
    const probe = doc.createElement("span");
    probe.style.color = value;
    doc.body.append(probe);
    const out = rgba(ui.page.getComputedStyle(probe).color);
    probe.remove();
    return out;
  };
  const [segments, cards, list] = choices;
  for (const [el, prop, colour] of [
    [boxOf(segments.options[0]), "backgroundColor", "Highlight"],
    [boxOf(segments.options[0]), "color", "HighlightText"],
    [boxOf(segments.options[1]), "color", "ButtonText"],
    [boxOf(cards.options[0]), "borderTopColor", "Highlight"],
    [choiceRadio(list.options[0]), "borderTopColor", "Highlight"],
    [choiceRadio(list.options[1]), "borderTopColor", "ButtonText"],
  ]) {
    Assert.deepEqual(
      rgba(cs(el)[prop]),
      system(colour),
      `${lookOf(el)} draws its ${prop} in ${colour}`
    );
  }
});

/**
 * A switcher choice's preview moves while its choice is the one chosen, and
 * otherwise only while the pointer or the keyboard is on it.
 */
add_task(async function a_preview_moves_when_chosen_or_pointed_at() {
  await SpecialPowers.pushPrefEnv({ set: [["ui.prefersReducedMotion", 0]] });
  const ui = await openSvalSettings("appearance");
  await ui.view.show("appearance");
  const doc = ui.page.document;
  const box = kind => doc.querySelector(`[data-preview="${kind}"]`);
  const optionOf = kind => box(kind).closest("sval-choice-option");
  const stripAt = () =>
    [...box("strip").querySelectorAll(".sval-pv-tile")].findIndex(tile =>
      tile.hasAttribute("data-current")
    );
  const menuOpen = () =>
    box("menu").querySelector(".sval-pv-popup").hasAttribute("data-open");
  const rest = stripAt();
  Assert.equal(optionOf("menu").group.value, "menu", "the menu is chosen");
  Assert.ok(menuOpen(), "its preview rests open");

  optionOf("strip").scrollIntoView({ block: "center" });
  await TestUtils.waitForCondition(
    () => !menuOpen(),
    "the chosen one's preview moves once it is on the screen"
  );
  Assert.equal(stripAt(), rest, "and the other stands still");

  EventUtils.synthesizeMouseAtCenter(
    optionOf("strip"),
    { type: "mousemove" },
    ui.page
  );
  await TestUtils.waitForCondition(
    () => stripAt() !== rest,
    "the preview under the pointer moves"
  );
  EventUtils.synthesizeMouseAtCenter(
    doc.getElementById("sval-settings-nav"),
    { type: "mousemove" },
    ui.page
  );
  await TestUtils.waitForCondition(
    () => stripAt() === rest,
    "it goes back to rest as the pointer leaves"
  );

  optionOf("strip").shadowRoot.getElementById("radio").focus({
    focusVisible: true,
  });
  await TestUtils.waitForCondition(
    () => stripAt() !== rest,
    "the preview of the choice the keyboard is on moves"
  );
  await SpecialPowers.popPrefEnv();
});
