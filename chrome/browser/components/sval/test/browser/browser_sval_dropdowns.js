/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Every dropdown's open list wears a Sval menu's look (`sval-menu.css`):
 * the same padding, corner, rows and hover as a menu `SvalMenu` builds,
 * its chosen row marked by a check, see-through in a see-through window
 * and solid with Sval's drawn shadow in an opaque one, and inside the
 * window. An HTML `<select>`'s list is `#ContentSelectDropdown` in the top
 * window (`SelectParent`): `sval-select` and `moz-select` in Settings, its
 * site page and Sites' defaults, a Sval dialog's, and a web page's. A XUL
 * menulist's list is drawn in its own document, as Firefox's own panes in
 * Settings draw theirs.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { SvalMenu } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenu.sys.mjs"
);

/** The look a list shares with a Sval menu: each property, by part. */
const LOOK = {
  content: [
    "padding-top",
    "padding-left",
    "border-top-left-radius",
    "border-top-width",
  ],
  item: [
    "padding-top",
    "padding-bottom",
    "border-top-left-radius",
    "font-family",
    "font-size",
  ],
};

/**
 * @param {Element} popup
 * @returns {Element} The part of `popup` that draws its surface.
 */
const contentOf = popup => popup.shadowRoot.querySelector('[part~="content"]');

/**
 * @param {Element} el
 * @param {string[]} props
 * @param {string} [pseudo]
 * @returns {object}
 */
function looksOf(el, props, pseudo) {
  const cs = el.documentGlobal.getComputedStyle(el, pseudo);
  return Object.fromEntries(props.map(p => [p, cs.getPropertyValue(p)]));
}

/**
 * Opens a Sval menu of one item in `doc` and reads its look, active and at
 * rest, as the reference a dropdown's list matches.
 *
 * @param {Document} doc
 * @param {Element} button Where it opens from.
 * @returns {Promise<object>}
 */
async function menuLook(doc, button) {
  const handle = SvalMenu.create(doc, {
    items: [{ id: "one", label: "One" }],
  });
  atTaskEnd(() => handle.popup.remove());
  await openMenu(handle, () => handle.openFrom(button));
  const item = handle.popup.querySelector("menuitem");
  const look = {
    content: looksOf(contentOf(handle.popup), LOOK.content),
    item: looksOf(item, LOOK.item),
  };
  item.setAttribute("_moz-menuactive", "true");
  look.hover = looksOf(item, ["background-color", "color"]);
  item.removeAttribute("_moz-menuactive");
  const hidden = BrowserTestUtils.waitForPopupEvent(handle.popup, "hidden");
  handle.close();
  await within(hidden, 10_000, "the reference menu hiding");
  return look;
}

/**
 * How far a length may stand from a Sval menu's, in CSS px. A list's rows
 * take their em lengths from the platform's list font, which a menu's may
 * differ from by a pixel or two, and each length rounds to device pixels,
 * which a display's scale sets. So the tolerance is a couple of px, and
 * never less than one device pixel and one px more.
 *
 * @param {Window} win The window the lengths are drawn in.
 * @returns {number}
 */
const toleranceIn = win => Math.max(2, 1 / win.devicePixelRatio + 1);

/**
 * Checks `actual` against a Sval menu's `reference` for what would show as
 * Firefox's look: the same face and colours, a corner rounded where the
 * menu's is, and lengths near the menu's, with padding never gone.
 *
 * @param {object} actual Values by property, from {@link looksOf}.
 * @param {object} reference The menu's, by the same properties.
 * @param {string} what
 */
function checkLook(actual, reference, what) {
  for (const [prop, want] of Object.entries(reference)) {
    const got = actual[prop];
    if (!/^-?[\d.]+px$/.test(want)) {
      Assert.equal(got, want, `${what}: ${prop}`);
      continue;
    }
    const [g, w] = [parseFloat(got), parseFloat(want)];
    if (prop.startsWith("padding")) {
      Assert.greater(g, 0, `${what}: ${prop} is kept`);
    }
    if (prop.endsWith("radius")) {
      Assert.equal(g > 0, w > 0, `${what}: ${prop} rounds as the menu's`);
    }
    Assert.lessOrEqual(
      Math.abs(g - w),
      toleranceIn(window),
      `${what}: ${prop} ${got} is near the menu's ${want}`
    );
  }
}

/**
 * Checks an open dropdown list against a Sval menu's look, its chosen row,
 * and that it sits inside its window.
 *
 * @param {Element} popup The open list's `menupopup`.
 * @param {object} reference From {@link menuLook}.
 * @param {string} what
 */
function checkList(popup, reference, what) {
  checkLook(
    looksOf(contentOf(popup), LOOK.content),
    reference.content,
    `${what}: its surface is a Sval menu's`
  );
  const items = [...popup.querySelectorAll(":scope > menuitem")];
  Assert.greater(items.length, 1, `${what}: lists its options`);
  const row = items.find(item => item.getAttribute("selected") !== "true");
  checkLook(
    looksOf(row, LOOK.item),
    reference.item,
    `${what}: its rows are a Sval menu's`
  );
  row.setAttribute("_moz-menuactive", "true");
  checkLook(
    looksOf(row, ["background-color", "color"]),
    reference.hover,
    `${what}: a row under the pointer lights as a Sval menu's does`
  );
  row.removeAttribute("_moz-menuactive");
  for (const item of items) {
    const chosen = item.getAttribute("selected") === "true";
    Assert.equal(
      looksOf(item, ["visibility"], "::before").visibility,
      chosen ? "visible" : "hidden",
      `${what}: ${chosen ? "the chosen row is" : "a row is not"} checked`
    );
  }
  const win = popup.documentGlobal.browsingContext.topChromeWindow;
  // The popup's window keeps room for the drawn shadow past the list's
  // edge, as its negative margin.
  const rect = popup.getOuterScreenRect();
  const room = -parseFloat(
    popup.documentGlobal.getComputedStyle(popup).marginLeft
  );
  const list = {
    left: rect.left + room,
    top: rect.top + room,
    right: rect.right - room,
    bottom: rect.bottom - room,
  };
  const frame = {
    left: win.mozInnerScreenX,
    top: win.mozInnerScreenY,
    right: win.mozInnerScreenX + win.innerWidth,
    bottom: win.mozInnerScreenY + win.innerHeight,
  };
  Assert.ok(
    list.left >= frame.left - 1 &&
      list.top >= frame.top - 1 &&
      list.right <= frame.right + 1 &&
      list.bottom <= frame.bottom + 1,
    `${what}: the list ${JSON.stringify(list)} is inside its window ${JSON.stringify(frame)}`
  );
}

/**
 * Opens the list of the native select `select` with a click, as a person
 * does, and resolves with the window's select dropdown.
 *
 * @param {Element} select A `<select>`.
 * @returns {Promise<Element>}
 */
async function openSelect(select) {
  select.scrollIntoView({ block: "center" });
  const shown = BrowserTestUtils.waitForSelectPopupShown(window);
  EventUtils.synthesizeMouseAtCenter(select, {}, select.documentGlobal);
  return within(shown, 10_000, "the select's list showing");
}

/** @param {Element} popup An open list. */
async function closeList(popup) {
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  popup.hidePopup();
  await within(hidden, 10_000, "the list hiding");
}

/**
 * Shows the window in a gray Workspace's colour at `transparency`, as the
 * Edit dialog tries a choice on (`previewColor`), so the panel's own
 * redraws keep it, until the task ends.
 *
 * @param {number} transparency 0 for an opaque window.
 * @returns {?string} The colour a see-through window's menus wear, or null
 *   when the window is opaque.
 */
function windowLook(transparency) {
  SvalPanel.previewColor({ color: "gray", transparency });
  atTaskEnd(() => SvalPanel.previewColor(null));
  const root = document.documentElement;
  if (!root.hasAttribute("data-sval-translucent")) {
    return null;
  }
  const probe = document.createElement("span");
  probe.style.color = "var(--sval-tint-accent)";
  root.append(probe);
  const accent = getComputedStyle(probe).color;
  probe.remove();
  return accent;
}

/** Whether the platform lays a backdrop behind a popup. */
const hasBackdrop = () =>
  matchMedia(
    "(-moz-platform: macos) or (-moz-platform: linux) or (-moz-windows-mica-popups)"
  ).matches;

/**
 * Checks a list's see-through or solid surface.
 *
 * @param {Element} popup
 * @param {?string} accent The window's tint, when it is see-through.
 * @param {string} what
 */
function checkSurface(popup, accent, what) {
  const style = popup.documentGlobal.getComputedStyle(popup);
  const content = popup.documentGlobal.getComputedStyle(contentOf(popup));
  if (accent && hasBackdrop()) {
    Assert.equal(
      style.appearance,
      "auto",
      `${what}: the backdrop is asked for`
    );
    Assert.equal(
      content.backgroundColor,
      accent,
      `${what}: it wears the window's colour at its share`
    );
    return;
  }
  Assert.equal(style.appearance, "none", `${what}: solid`);
  Assert.notEqual(content.boxShadow, "none", `${what}: with Sval's shadow`);
  Assert.equal(
    InspectorUtils.colorToRGBA(content.backgroundColor).a,
    1,
    `${what}: on an opaque surface`
  );
}

/**
 * Each select in Settings, opened in turn, solid and see-through.
 *
 * @param {Array<[string, () => Element]>} selects Each one's name and its
 *   native `<select>`.
 */
async function checkSelects(selects) {
  for (const [what, select] of selects) {
    for (const transparency of [0, 0.4]) {
      const accent = windowLook(transparency);
      // A Sval menu in the same window, solid or see-through as the list
      // is: off macOS a see-through menu takes a square corner
      // (`sval-menu.css`).
      const reference = await menuLook(
        document,
        document.getElementById("reload-button")
      );
      const popup = await openSelect(select());
      Assert.equal(
        popup.parentElement.id,
        "ContentSelectDropdown",
        `${what}: its list is the window's select dropdown`
      );
      checkList(popup, reference, what);
      checkSurface(popup, accent, `${what}${accent ? ", see-through" : ""}`);
      await closeList(popup);
    }
  }
}

add_task(async function the_default_engines_list_is_a_sval_menu() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const page = ui.page;
  await showPane(page, "search");
  // Its options carry the engines' icons, so `moz-select` opens a
  // `panel-list` of its own in place of a native select's list.
  const engine = await TestUtils.waitForCondition(
    () =>
      page.document.querySelector(
        'setting-pane[data-category="paneSearch"] moz-select#defaultEngineNormal'
      ),
    "the default search engine's moz-select"
  );
  await within(engine.updateComplete, 5_000, "the moz-select drawing");
  Assert.ok(engine.usePanelList, "it lists the engines in a panel-list");
  // A panel-list draws on the page's opaque surface, so it matches a solid
  // Sval menu.
  windowLook(0);
  const reference = await menuLook(document, gURLBar.inputField);
  const list = engine.shadowRoot.querySelector("panel-list");
  const trigger = engine.shadowRoot.querySelector(".panel-trigger");
  trigger.scrollIntoView({ block: "center" });
  const shown = BrowserTestUtils.waitForEvent(list, "shown");
  EventUtils.synthesizeMouseAtCenter(trigger, {}, page);
  await within(shown, 10_000, "the engines' list showing");
  const cs = el => page.getComputedStyle(el);
  checkLook(
    {
      "border-top-left-radius": cs(list).borderTopLeftRadius,
      "padding-top": cs(list).paddingTop,
    },
    {
      "border-top-left-radius": reference.content["border-top-left-radius"],
      "padding-top": reference.content["padding-top"],
    },
    "its surface is a Sval menu's"
  );
  const items = [...list.querySelectorAll("panel-item")];
  Assert.greater(items.length, 1, "it lists the engines");
  const buttonOf = item => item.shadowRoot.querySelector('[part~="button"]');
  const other = items.find(item => !item.hasAttribute("selected"));
  checkLook(
    {
      "border-top-left-radius": cs(other).borderTopLeftRadius,
      "padding-top": cs(buttonOf(other)).paddingTop,
    },
    {
      "border-top-left-radius": reference.item["border-top-left-radius"],
      "padding-top": reference.item["padding-top"],
    },
    "a row is a Sval menu row"
  );
  Assert.equal(cs(other).overflow, "clip", "and clips its fill to its corner");
  Assert.equal(
    InspectorUtils.colorToRGBA(cs(other).backgroundColor).a,
    0,
    "a row draws no band of its own"
  );
  InspectorUtils.addPseudoClassLock(buttonOf(other), ":hover");
  Assert.equal(
    cs(buttonOf(other)).backgroundColor,
    reference.hover["background-color"],
    "a row under the pointer lights as a Sval menu's does"
  );
  InspectorUtils.removePseudoClassLock(buttonOf(other), ":hover");
  const chosen = items.find(item => item.hasAttribute("selected"));
  Assert.equal(
    InspectorUtils.colorToRGBA(cs(chosen).backgroundColor).a,
    0,
    "the chosen row is no flat band"
  );
  Assert.equal(
    page.getComputedStyle(chosen, "::after").content,
    '"✓"',
    "and is checked"
  );
  const box = list.getBoundingClientRect();
  Assert.ok(
    box.left >= 0 &&
      box.top >= 0 &&
      box.right <= page.innerWidth &&
      box.bottom <= page.innerHeight,
    "the list is inside the page, so inside the window"
  );
  const hidden = BrowserTestUtils.waitForEvent(list, "hidden");
  EventUtils.synthesizeKey("KEY_Escape", {}, page);
  await within(hidden, 10_000, "the list hiding");
});

add_task(async function settings_selects_open_a_sval_menu() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const doc = ui.page.document;
  const lines = doc.getElementById("sval-pins-lines");
  // The pane that holds it, with any Advanced around it open.
  const category = lines.closest("[data-category]").dataset.category;
  const name = category.replace(/^pane/, "");
  await showPane(ui.page, name[0].toLowerCase() + name.slice(1));
  ui.settings._openAdvanced(lines);
  await fieldDrawn(lines);
  Assert.ok(lines.checkVisibility(), "the pins' select shows");
  await checkSelects([
    ["Appearance's pins lines, a sval-select", () => fieldInner(lines)],
  ]);
});

add_task(async function sites_selects_open_a_sval_menu() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await showPane(ui.page, "svalSites");
  const camera = await TestUtils.waitForCondition(
    () =>
      ui.page.document.querySelector(
        "sval-permission-default#svalSiteDefault-camera sval-select"
      ),
    "Sites' camera default"
  );
  await fieldDrawn(camera);
  await checkSelects([["Sites' camera default", () => fieldInner(camera)]]);
});

add_task(async function a_site_pages_select_opens_a_sval_menu() {
  const { SvalSiteProtections, SITE_BRANCH } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
  SvalSiteProtections.setMedia("sval-dropdowns-test.com", "block");
  atTaskEnd(() => clearPrefBranches(SITE_BRANCH));
  await panelWithFolder(null);
  const ui = await openSettings();
  await showPane(ui.page, "svalSites");
  ui.page.SvalSettings.showSite("sval-dropdowns-test.com");
  const media = await TestUtils.waitForCondition(
    () =>
      ui.page.document
        .querySelector('[data-sval-key="site-media"]')
        ?.checkVisibility() &&
      ui.page.document.querySelector('[data-sval-key="site-media"]'),
    "the site page's video and audio choice"
  );
  await fieldDrawn(media);
  await checkSelects([
    ["the site page's video and audio choice", () => fieldInner(media)],
  ]);
});

add_task(async function a_dialogs_select_opens_a_sval_menu() {
  const { askNewContainer } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalNewWorkspace.sys.mjs"
  );
  // A Workspace's edit, which offers its own choice for archiving idle tabs.
  const done = askNewContainer(window, {
    title: "Edit Workspace",
    submitLabel: "Save",
    name: "Work",
    autoArchive: {
      choices: [
        { value: "default", label: "As set for every Workspace" },
        { value: "never", label: "Never" },
        { value: "day", label: "After a day" },
      ],
      value: "never",
    },
  });
  const doc = await TestUtils.waitForCondition(() => {
    const d = gDialogBox.isOpen
      ? gDialogBox.dialog?._frame.contentDocument
      : null;
    const select = d?.querySelector("#sval-nw-archive-choice");
    return select?.checkVisibility() ? d : null;
  }, "the Workspace dialog with its archive choice");
  await dialogShown(gDialogBox.dialog, "the Workspace dialog's load");
  // A dialog left up stays over the window into the next task, so it goes
  // however this task ends.
  atTaskEnd(async () => {
    if (gDialogBox.isOpen) {
      doc.querySelector(".sval-nw-cancel").click();
    }
    await within(done, 10_000, "the dialog closing");
  });
  const select = doc.querySelector("#sval-nw-archive-choice");
  await fieldDrawn(select);
  await checkSelects([
    ["the Workspace dialog's archive choice", () => fieldInner(select)],
  ]);
});

add_task(async function a_web_pages_select_opens_a_sval_menu() {
  const url =
    "data:text/html,<select><option>One</option><option selected>Two</option><option>Three</option></select>";
  windowLook(0);
  await BrowserTestUtils.withNewTab(url, async browser => {
    const reference = await menuLook(
      document,
      document.getElementById("reload-button")
    );
    const shown = BrowserTestUtils.waitForSelectPopupShown(window);
    await BrowserTestUtils.synthesizeMouseAtCenter("select", {}, browser);
    const popup = await within(shown, 10_000, "the page's select list");
    checkList(popup, reference, "a web page's select");
    checkSurface(popup, null, "a web page's select");
    await closeList(popup);
  });
});

add_task(async function a_menulist_in_settings_opens_a_sval_menu() {
  const ui = await openSettings();
  await showPane(ui.page, "svalSync");
  const doc = ui.page.document;
  // A XUL menulist, as Firefox's own panes keep, drawn in the page.
  const list = doc.createXULElement("menulist");
  list.setAttribute("aria-label", "Probe");
  const popup = doc.createXULElement("menupopup");
  for (const [value, label] of [
    ["a", "One"],
    ["b", "Two"],
    ["c", "Three"],
  ]) {
    const item = doc.createXULElement("menuitem");
    item.setAttribute("value", value);
    item.setAttribute("label", label);
    popup.append(item);
  }
  list.append(popup);
  paneOf(ui.page, "svalSync").querySelector(".sval-card").prepend(list);
  atTaskEnd(() => list.remove());
  list.value = "b";
  const reference = await menuLook(doc, list);
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  list.scrollIntoView({ block: "center" });
  EventUtils.synthesizeMouseAtCenter(list, {}, ui.page);
  await within(shown, 10_000, "the menulist's list showing");
  checkList(popup, reference, "a Settings menulist");
  checkSurface(popup, null, "a Settings menulist");
  await closeList(popup);
});
