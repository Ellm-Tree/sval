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
 * window (`SelectParent`): a Sval dialog's `sval-select`, and a web page's,
 * whose rows read at the page's size, zoom included, in a menu's typeface.
 * A XUL menulist's list is drawn in its own document, as Firefox's own
 * panes in Settings draw theirs, and so is the list of every `sval-select`
 * in Settings, its site page and Sites' defaults among them: Settings keeps
 * its own colour in every Workspace, so its lists are drawn on its own
 * surface, never in the window's colour.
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
  await clickOn(select, "the select");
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
  matchMedia("(-moz-platform: macos) or (-moz-platform: linux)").matches;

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
  if (AppConstants.platform == "macosx") {
    // macOS opens a list over its button, and the list keeps the system's
    // shadow, with no room for a drawn one to move it off (`sval-menu.css`).
    Assert.equal(content.boxShadow, "none", `${what}: the system's shadow`);
  } else {
    Assert.notEqual(content.boxShadow, "none", `${what}: Sval's shadow`);
  }
  Assert.equal(
    InspectorUtils.colorToRGBA(content.backgroundColor).a,
    1,
    `${what}: on an opaque surface`
  );
}

/**
 * Each native select, opened in turn, solid and see-through.
 *
 * @param {Array<[string, () => Element]>} selects Each one's name and its
 *   native `<select>`.
 */
async function checkSelects(selects) {
  for (const [what, select] of selects) {
    for (const transparency of [0, 0.4]) {
      const accent = windowLook(transparency);
      // A Sval menu in the same window, solid or see-through as the list
      // is, whose corner and shadow the platform's see-through menus share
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

/**
 * Each of Settings' selects, opened in turn in an opaque window and in a
 * see-through one. Its list is a Sval menu of the page's own, on the page's
 * opaque surface whatever the window's colour, and never the window's
 * select dropdown.
 *
 * @param {Array<[string, () => Element]>} selects Each one's name and its
 *   `sval-select`.
 */
async function checkOwnLists(selects) {
  for (const [what, select] of selects) {
    for (const transparency of [0, 0.4]) {
      const seeThrough = !!windowLook(transparency);
      const name = `${what}${seeThrough ? ", in a see-through window" : ""}`;
      const el = select();
      Assert.ok(el.ownList, `${name}: it draws its own list`);
      Assert.equal(
        fieldInner(el).localName,
        "button",
        `${name}: a button stands for the select`
      );
      // A Sval menu in the page's own document, which is solid as the page
      // is.
      const reference = await menuLook(el.ownerDocument, el);
      const shown = BrowserTestUtils.waitForEvent(el, "sval-select-shown");
      el.scrollIntoView({ block: "center" });
      await clickOn(fieldInner(el), name);
      await within(shown, 10_000, `${name}: its list showing`);
      const popup = el.listPopup;
      Assert.equal(
        popup.parentElement.localName,
        "menulist",
        `${name}: its list is a dropdown's`
      );
      Assert.equal(
        popup.ownerDocument,
        el.ownerDocument,
        `${name}: drawn in the page's own document`
      );
      Assert.notEqual(
        document.querySelector("#ContentSelectDropdown > menupopup")?.state,
        "open",
        `${name}: the window's select dropdown stays shut`
      );
      checkList(popup, reference, name);
      checkSurface(popup, null, name);
      await closeList(popup);
    }
  }
}

add_task(async function the_default_engines_list_is_a_sval_menu() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("search");
  // Its options carry the engines' icons, in the Sval dropdown of its own
  // that every select in Settings opens.
  const engine = await ui.view.settingDrawn("defaultEngineNormal");
  Assert.equal(ui.view.paneOf(engine), "search", "in Search");
  Assert.equal(engine.localName, "sval-select", "the engine's sval-select");
  await TestUtils.waitForCondition(
    () => engine.hasIcons,
    "its choices carry the engines' icons"
  );
  // The list is a popup of the page, on the page's opaque surface, so it
  // matches a solid Sval menu.
  windowLook(0);
  const reference = await menuLook(document, gURLBar.inputField);
  const popup = await ui.view.openList("defaultEngineNormal");
  atTaskEnd(() => popup.hidePopup());
  Assert.equal(
    popup.parentElement.localName,
    "menulist",
    "its list is a dropdown's"
  );
  checkList(popup, reference, "the engines' list");
  checkSurface(popup, null, "the engines' list");
  await closeList(popup);
});

add_task(async function settings_selects_open_a_sval_menu() {
  await panelWithFolder(null);
  const ui = await openSettings();
  const doc = ui.page.document;
  const lines = doc.getElementById("sval-pins-lines");
  // The pane that holds it, with any Advanced around it open.
  await ui.view.show(ui.view.paneOf(lines));
  ui.page.SvalSettingsUI._openAdvanced(lines);
  await fieldDrawn(lines);
  Assert.ok(lines.checkVisibility(), "the pins' select shows");
  Assert.ok(!lines.hasIcons, "a select whose choices carry no icons");
  await checkOwnLists([
    ["Appearance's pins lines, a sval-select", () => lines],
  ]);
});

add_task(async function sites_selects_open_a_sval_menu() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("sites");
  const camera = await TestUtils.waitForCondition(
    () =>
      ui.page.document.querySelector(
        "sval-permission-default#svalSiteDefault-camera sval-select"
      ),
    "Sites' camera default"
  );
  await fieldDrawn(camera);
  await checkOwnLists([["Sites' camera default", () => camera]]);
});

add_task(async function a_site_pages_select_opens_a_sval_menu() {
  const { SvalSiteProtections, SITE_BRANCH } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
  SvalSiteProtections.setMedia("sval-dropdowns-test.com", "block");
  atTaskEnd(() => clearPrefBranches(SITE_BRANCH));
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.show("sites");
  ui.page.SvalSitePageSettings.showSite("sval-dropdowns-test.com");
  const media = await TestUtils.waitForCondition(
    () =>
      ui.page.document
        .querySelector('[data-sval-key="site-media"]')
        ?.checkVisibility() &&
      ui.page.document.querySelector('[data-sval-key="site-media"]'),
    "the site page's video and audio choice"
  );
  await fieldDrawn(media);
  await checkOwnLists([
    ["the site page's video and audio choice", () => media],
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
  // The dialog's field draws its text larger than a menu's on every
  // platform, so a row that kept the field's size would show here.
  const popup = await openSelect(fieldInner(select));
  for (const item of popup.querySelectorAll(":scope > menuitem")) {
    Assert.equal(
      getComputedStyle(item).fontSize,
      getComputedStyle(popup).fontSize,
      "the dialog's rows read at the menu's size"
    );
  }
  await closeList(popup);
});

add_task(async function a_web_pages_select_opens_a_sval_menu() {
  const url =
    "data:text/html,<select style='margin-top:200px'><option>One</option><option selected>Two</option><option>Three</option></select>";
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
    if (AppConstants.platform == "macosx") {
      // macOS opens the list with the chosen option over the select, which
      // sits low enough on the page for the list to open over it.
      const selectTop = await SpecialPowers.spawn(
        browser,
        [],
        () =>
          content.mozInnerScreenY +
          content.document.querySelector("select").getBoundingClientRect().top
      );
      const chosen = popup.querySelector(':scope > menuitem[selected="true"]');
      sameLength(
        window.mozInnerScreenY + chosen.getBoundingClientRect().top,
        selectTop,
        "the chosen option's row over the select"
      );
    }
    await closeList(popup);
  });
});

add_task(async function a_web_pages_list_reads_at_the_pages_size() {
  // The minimum font size, which the page's own sizes already hold up, is
  // browser_selectpopup_minFontSize.js's, under the pref its manifest sets
  // at startup.
  const url =
    "data:text/html,<body lang='en-US'><select style='margin-top:200px'>" +
    "<option style='font-size:24px'>Large</option>" +
    "<option style='font-size:12px'>Small</option></select>";
  await BrowserTestUtils.withNewTab(url, async browser => {
    const open = async () => {
      const shown = BrowserTestUtils.waitForSelectPopupShown(window);
      // As a click on it would, with the user's activation the picker needs.
      await SpecialPowers.spawn(browser, [], () => {
        SpecialPowers.wrap(content.document).notifyUserGestureActivation();
        content.document.querySelector("select").showPicker();
      });
      return within(shown, 10_000, "the page's select list");
    };
    const sizes = popup =>
      [...popup.querySelectorAll(":scope > menuitem")].map(item =>
        parseFloat(getComputedStyle(item).fontSize)
      );
    let popup = await open();
    const [large, small] = sizes(popup);
    sameLength(large, 24, "a row takes its option's size");
    sameLength(small, 12, "each its own");
    Assert.equal(
      getComputedStyle(popup.querySelector(":scope > menuitem")).fontFamily,
      getComputedStyle(popup).fontFamily,
      "in the menu's typeface"
    );
    await closeList(popup);

    const changed = BrowserTestUtils.waitForEvent(window, "FullZoomChange");
    FullZoom.setZoom(2, browser);
    await within(changed, 5_000, "the page's zoom change");
    try {
      popup = await open();
      const [zoomedLarge] = sizes(popup);
      sameLength(zoomedLarge, large * 2, "a zoomed page's rows grow with it");
      await closeList(popup);
    } finally {
      await within(FullZoom.reset(browser), 5_000, "the zoom reset");
    }
  });
});

add_task(async function a_menulist_in_settings_opens_a_sval_menu() {
  const ui = await openSettings();
  await ui.view.show("sync");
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
  ui.view.paneElement("sync").querySelector(".sval-card").prepend(list);
  atTaskEnd(() => list.remove());
  list.value = "b";
  const reference = await menuLook(doc, list);
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  list.scrollIntoView({ block: "center" });
  await clickOn(list, "the list");
  await within(shown, 10_000, "the menulist's list showing");
  checkList(popup, reference, "a Settings menulist");
  checkSurface(popup, null, "a Settings menulist");
  await closeList(popup);
});
