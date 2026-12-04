/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * A group's colour in the Edit dialog shows on the group's rows in the
 * Workspace panel while the dialog is open: on each frame of a drag, across
 * the whole block for a gradient, through a redraw of the panel, and only
 * on that group. Cancel and Escape put the stored look back, and Save keeps
 * the new one without showing the old in between.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

const { endHue } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColorPicker.sys.mjs"
);

/**
 * The fixture with its groups coloured as `colors` says.
 *
 * @param {{groupA?: string, groupB?: string}} colors
 * @returns {Promise<object>} what `withFreshPanel` gives.
 */
function coloredPanel(colors) {
  return withFreshPanel({
    before: async ({ engine, ids }) => {
      for (const [key, color] of Object.entries(colors)) {
        await engine.mutate({
          kind: "setAppearance",
          id: ids[key],
          color,
          emoji: null,
          now: Date.now(),
        });
      }
    },
  });
}

/**
 * Opens the Edit dialog for node `id`, as Edit… does.
 *
 * @param {string} id
 * @returns {Promise<{doc: Document, closed: Promise}>}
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
 * @param {string} id A row's node id.
 * @returns {{fill: string, text: string, color: ?string, gradient: ?string}}
 *   how the row is drawn: its fill, its text, and the colour and gradient it
 *   is marked with.
 */
function lookOf(id) {
  const row = SvalPanel._rowElementFor(id);
  const style = getComputedStyle(row);
  return {
    fill: `${style.backgroundColor} ${style.backgroundImage}`,
    text: getComputedStyle(row.querySelector(".sval-row-name")).color,
    color: row.getAttribute("data-sval-color"),
    gradient: row.getAttribute("data-sval-gradient"),
  };
}

/**
 * @param {string[]} ids
 * @returns {object[]} each row's {@link lookOf}.
 */
function looksOf(ids) {
  return ids.map(lookOf);
}

/**
 * @param {object} engine
 * @param {string} id
 * @returns {Promise<*>} the node's colour as the document holds it.
 */
async function storedColor(engine, id) {
  return (await engine.tree()).nodes[id].appearance?.color ?? null;
}

/**
 * A drag on the wheel shows on each of the group's rows before Save, and
 * leaves the other group's rows and the document alone. An End added makes
 * one gradient across the group's whole block, and Cancel puts back the
 * look the rows had.
 */
add_task(async function a_drag_shows_on_the_groups_rows_alone() {
  const { engine, ids } = await coloredPanel({
    groupA: "yellow",
    groupB: "green",
  });
  const own = [ids.groupA, ids.tab1, ids.tab2, ids.tab3];
  const other = [ids.groupB, ids.tab4];
  const before = looksOf([...own, ...other]);
  const header = SvalPanel._rowElementFor(ids.groupA);

  const { doc, closed } = await openEdit(ids.groupA);
  const view = doc.defaultView;
  clickSwatch(doc, "custom");
  const wheel = doc.querySelector(".sval-cp-wheel");
  const R = wheel.getBoundingClientRect().width / 2;
  const at = (deg, out) => [
    R + out * R * Math.cos((deg * Math.PI) / 180),
    R - out * R * Math.sin((deg * Math.PI) / 180),
  ];
  AccessibilityUtils.setEnv({ actionCountRule: false });
  EventUtils.synthesizeMouse(
    wheel,
    ...at(60, 0.5),
    { type: "mousedown" },
    view
  );
  const pressed = lookOf(ids.tab2).fill;
  EventUtils.synthesizeMouse(
    wheel,
    ...at(240, 0.9),
    { type: "mousemove" },
    view
  );
  await within(
    TestUtils.waitForCondition(
      () => lookOf(ids.tab2).fill !== pressed,
      "the move drawn on the group's rows"
    ),
    10_000,
    "the move drawn on the group's rows"
  );
  const dragged = looksOf(own);
  own.forEach((id, index) => {
    Assert.notEqual(
      dragged[index].fill,
      before[index].fill,
      "each of the group's rows wears the colour during the drag"
    );
  });
  Assert.deepEqual(
    looksOf(other),
    before.slice(own.length),
    "the other group's rows stay as they were"
  );
  Assert.equal(
    SvalPanel._rowElementFor(ids.groupA),
    header,
    "the group's row is painted where it is"
  );
  EventUtils.synthesizeMouse(wheel, ...at(240, 0.9), { type: "mouseup" }, view);
  AccessibilityUtils.resetEnv();
  Assert.equal(
    await storedColor(engine, ids.groupA),
    "yellow",
    "and nothing is written before Save"
  );

  const draw = endHue.next;
  atTaskEnd(() => (endHue.next = draw));
  endHue.next = () => 0.5;
  doc.querySelector(".sval-cp-add-end").click();
  const top = SvalPanel._rowElementFor(ids.groupA).getBoundingClientRect().top;
  const bottom = SvalPanel._rowElementFor(ids.tab3).getBoundingClientRect()
    .bottom;
  for (const id of own) {
    const row = SvalPanel._rowElementFor(id);
    Assert.equal(
      row.getAttribute("data-sval-gradient"),
      ids.groupA,
      "each row draws the group's gradient"
    );
    Assert.ok(
      getComputedStyle(row).backgroundImage.includes("gradient"),
      "as its fill"
    );
    const height = parseFloat(row.style.getPropertyValue("--sval-gradient-h"));
    const offset = parseFloat(row.style.getPropertyValue("--sval-gradient-y"));
    Assert.less(
      Math.abs(height - (bottom - top)),
      2,
      `sized to the whole block: ${height}`
    );
    Assert.less(
      Math.abs(offset - (row.getBoundingClientRect().top - top)),
      2,
      `and moved up by the row's place in it: ${offset}`
    );
  }

  doc.querySelector(".sval-nw-cancel").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.deepEqual(
    looksOf([...own, ...other]),
    before,
    "Cancel puts the stored look back"
  );
  Assert.ok(
    !document.documentElement.hasAttribute("data-sval-color-preview"),
    "and the window no longer previews"
  );
  Assert.equal(await storedColor(engine, ids.groupA), "yellow");
});

/**
 * Save keeps the colour the rows show, and the old colour does not come
 * back on any draw between the last preview and the dialog's end.
 */
add_task(async function save_keeps_the_previewed_colour() {
  const { engine, ids } = await coloredPanel({ groupA: "yellow" });
  const own = [ids.groupA, ids.tab1, ids.tab2, ids.tab3];
  const { doc, closed } = await openEdit(ids.groupA);
  clickSwatch(doc, "blue");
  const shown = looksOf(own);
  Assert.ok(
    shown.every(look => look.color === "blue"),
    "the group's rows wear blue before Save"
  );

  const drawn = [];
  const note = () =>
    drawn.push(
      SvalPanel._rowElementFor(ids.groupA)?.getAttribute("data-sval-color")
    );
  for (const name of ["render", "previewGroupColor"]) {
    const original = SvalPanel[name];
    SvalPanel[name] = function (...args) {
      const result = original.apply(this, args);
      note();
      return result;
    };
    atTaskEnd(() => (SvalPanel[name] = original));
  }
  doc.querySelector(".sval-nw-create").click();
  await within(closed, 10_000, "the dialog closing");
  Assert.greater(drawn.length, 0, "the panel drew as the dialog ended");
  Assert.deepEqual(
    drawn.filter(color => color !== "blue"),
    [],
    "every draw after Save shows blue"
  );
  Assert.equal(await storedColor(engine, ids.groupA), "blue", "Save keeps it");
  Assert.deepEqual(looksOf(own), shown, "as the rows showed it");
});

/**
 * A colour tried on a group that has none shows on its rows, and a redraw
 * of the panel while the dialog is open keeps it. Escape takes it away.
 */
add_task(async function a_redraw_keeps_the_preview() {
  const { engine, ids } = await withFreshPanel();
  const own = [ids.groupA, ids.tab1, ids.tab2, ids.tab3];
  const other = [ids.groupB, ids.tab4];
  const before = looksOf([...own, ...other]);
  const { doc, closed } = await openEdit(ids.groupA);
  clickSwatch(doc, "purple");
  Assert.ok(
    looksOf(own).every(look => look.color === "purple"),
    "the group's rows wear purple"
  );

  await engine.mutate({
    kind: "rename",
    id: ids.tab2,
    name: "Second",
    now: Date.now(),
  });
  await SvalPanel.refresh();
  Assert.equal(
    SvalPanel._rowElementFor(ids.tab2).querySelector(".sval-row-name")
      .textContent,
    "Second",
    "the panel drew the document's change"
  );
  Assert.ok(
    looksOf(own).every(look => look.color === "purple"),
    "and kept purple on the group's rows"
  );
  Assert.deepEqual(looksOf(other), before.slice(own.length), "and on no other");

  doc.querySelector(".sval-nw-name").focus();
  EventUtils.synthesizeKey("KEY_Escape", {}, doc.defaultView);
  await within(closed, 10_000, "the dialog closing");
  Assert.deepEqual(
    looksOf([...own, ...other]),
    before,
    "Escape puts the stored look back"
  );
  Assert.equal(
    await storedColor(engine, ids.groupA),
    null,
    "and writes nothing"
  );
});
