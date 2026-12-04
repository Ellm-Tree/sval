/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * The toolbar in the Workspace panel (`SvalToolbar`): its sets at the
 * panel's top and the records in its footer, in every kind of window, the
 * address floating the Launcher, and a prompt sliding the hidden panel in.
 */

const {
  EXTENSIONS_BUTTON_ID,
  IN_PANEL_ATTR,
  IN_PANEL_PREF,
  OVERFLOW_LIST_ID,
  RECORDS_ID,
  SET_CONTROLS,
  SET_LEAVE,
  TOOLBAR_ID,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
);
const { FLOATING, SvalLauncher } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLauncher.sys.mjs"
);

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);

add_setup(() => failOnConsoleErrors());

const RECORDS = SET_CONTROLS.records;
const IN_THE_PANEL = [
  ...Object.entries(SET_CONTROLS)
    .filter(([set]) => set !== "records")
    .flatMap(([, ids]) => ids),
  EXTENSIONS_BUTTON_ID,
];

/**
 * @param {string} set
 * @param {Document} [doc]
 * @returns {Element} The set named `set` in `doc`'s toolbar.
 */
const setOf = (set, doc = document) =>
  set === "records"
    ? doc.getElementById(RECORDS_ID)
    : doc.querySelector(`#${TOOLBAR_ID} .sval-set[data-set="${set}"]`);

/** @param {Document} [doc] */
const container = (doc = document) =>
  doc.getElementById("sval-panel-container");

/**
 * Whether every widget stands where the setting puts it.
 *
 * @param {boolean} inPanel
 * @returns {boolean}
 */
function arranged(inPanel) {
  const box = inPanel
    ? container()
    : document.getElementById("sval-toolbar-host");
  return [...IN_THE_PANEL, ...RECORDS].every(id => {
    const node = document.getElementById(id);
    return !node || box.contains(node) || SvalToolbar.hasLeft(window, id);
  });
}

/**
 * Sets the toolbar's place until the task ends, and waits for the widgets
 * to stand there.
 *
 * @param {boolean} inPanel
 */
async function toolbarInPanel(inPanel = true) {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await SpecialPowers.pushPrefEnv({ set: [[IN_PANEL_PREF, inPanel]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await TestUtils.waitForCondition(
    () => arranged(inPanel),
    "the header's widgets taking their places"
  );
  // The controls take their places before the panel lays them out: the
  // toolbar draws its layout in a task of its own
  // (`SvalToolbar`'s `fit`), and a panel sliding back in stands over
  // the page until its slide ends. A button clicked before then is not yet
  // where it stays.
  if (inPanel) {
    await TestUtils.waitForCondition(
      () =>
        SvalToolbar.drawnLayout(window)?.width ===
          container().getBoundingClientRect().width &&
        !container().hasAttribute("sval-overlay"),
      "the toolbar drawn for the panel's width"
    );
  }
}

/**
 * Asserts that each set stands once in `doc`, where `doc`'s kind of window
 * hosts it, with the widgets the setting puts there.
 *
 * @param {Document} doc
 * @param {boolean} hasPanel
 */
function assertHosted(doc, hasPanel) {
  Assert.equal(doc.querySelectorAll(`#${TOOLBAR_ID}`).length, 1, "one toolbar");
  for (const set of Object.keys(SET_CONTROLS)) {
    Assert.ok(setOf(set, doc), `the ${set} set`);
  }
  const toolbar = doc.getElementById(TOOLBAR_ID);
  const records = doc.getElementById(RECORDS_ID);
  if (hasPanel) {
    Assert.equal(
      container(doc).firstElementChild,
      toolbar,
      "the toolbar stands at the panel's top"
    );
    Assert.ok(
      records.closest(".sval-panel-footer"),
      "the records stand in the panel's footer"
    );
  } else {
    Assert.ok(
      doc.getElementById("navigator-toolbox").contains(toolbar),
      "the toolbar stands in the header row"
    );
    Assert.ok(toolbar.contains(records), "with the records");
  }
  Assert.ok(
    toolbar.contains(doc.getElementById("urlbar-container")),
    "the address is in the toolbar"
  );
  for (const id of RECORDS) {
    Assert.ok(records.contains(doc.getElementById(id)), `${id} is a record`);
  }
  Assert.ok(
    doc.getElementById("nav-bar"),
    "Firefox's toolbar stays in the window"
  );
}

add_task(
  async function the_setting_moves_the_widgets_into_the_panel_and_back() {
    await toolbarInPanel(true);
    Assert.ok(
      document.documentElement.hasAttribute(IN_PANEL_ATTR),
      "the window is marked for the layout"
    );
    assertHosted(document, true);
    Assert.ok(
      gURLBar.checkVisibility(),
      "the address shows at the panel's top"
    );

    await toolbarInPanel(false);
    Assert.ok(
      !document.documentElement.hasAttribute(IN_PANEL_ATTR),
      "the window's mark goes"
    );
    const row = document.getElementById("sval-toolbar-host");
    for (const id of [...IN_THE_PANEL, ...RECORDS]) {
      const node = document.getElementById(id);
      Assert.ok(
        !node || row.contains(node) || SvalToolbar.hasLeft(window, id),
        `${id} goes back to the row`
      );
    }
    Assert.ok(gURLBar.checkVisibility(), "the address shows above the page");
  }
);

add_task(async function a_window_opened_with_the_setting_on_has_its_toolbar() {
  await toolbarInPanel(true);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a new window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the new window closing")
  );
  await within(win.SvalPanel.started, 10_000, "the new window's panel");
  // The window builds each record's button in its set after the panel starts.
  const doc = win.document;
  await within(
    TestUtils.waitForCondition(() =>
      RECORDS.every(id =>
        doc.getElementById(RECORDS_ID).contains(doc.getElementById(id))
      )
    ),
    10_000,
    "the new window's records"
  );
  assertHosted(doc, true);
  Assert.ok(
    win.document.getElementById("urlbar").checkVisibility(),
    "and the address shows"
  );
});

add_task(async function a_popup_keeps_its_address_row() {
  await toolbarInPanel(true);
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.com/"),
    10_000,
    "a page"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const opened = BrowserTestUtils.waitForNewWindow();
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.window.open("about:blank", "", "popup,width=400,height=300");
  });
  const popup = await within(opened, 10_000, "a page's popup");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(popup), 10_000, "the popup closing")
  );
  // A page's popup shows its row of window buttons and address
  // (`SvalPagePopup`), and builds no toolbar wherever the setting puts it.
  Assert.ok(!popup.document.getElementById(TOOLBAR_ID), "no toolbar is built");
  Assert.ok(
    popup.document.getElementById("sval-popup-address").checkVisibility(),
    "the popup shows its address row"
  );
  Assert.ok(
    !popup.document
      .getElementById("sval-toolbar-host")
      ?.checkVisibility({ visibilityProperty: true }),
    "and no toolbar"
  );
});

/**
 * Asserts that each shown button of the header's pills holds its icon's
 * round wash as far from each outlined end as from the outline's top, in
 * whichever row the setting puts it.
 *
 * @param {boolean} inPanel
 */
function assertWashesConcentric(inPanel) {
  const ids = [
    "sval-panel-button",
    EXTENSIONS_BUTTON_ID,
    "sval-notices-button",
    "downloads-button",
    "sval-history-button",
    "back-button",
    "forward-button",
    "reload-button",
  ];
  let checked = 0;
  for (const id of ids) {
    const button = document.getElementById(id);
    if (!button?.checkVisibility()) {
      continue;
    }
    const wash = button
      .querySelector(
        ":scope > :is(.toolbarbutton-icon, .toolbarbutton-badge-stack)"
      )
      .getBoundingClientRect();
    // Reload stands in a toolbar item, which carries the pill's outline.
    const outlined = id === "reload-button" ? button.parentNode : button;
    const box = outlined.getBoundingClientRect();
    const style = getComputedStyle(outlined);
    const top = wash.top - box.top;
    Assert.equal(box.bottom - wash.bottom, top, `${id}: bottom as top`);
    if (parseFloat(style.borderLeftWidth)) {
      Assert.equal(wash.left - box.left, top, `${id}: left end as top`);
    }
    if (parseFloat(style.borderRightWidth)) {
      Assert.equal(box.right - wash.right, top, `${id}: right end as top`);
    }
    // A shadow's vertical offset, the second length of each shadow, would
    // shade one border and not the other.
    for (const shadow of style.boxShadow.split(/,(?![^(]*\))/)) {
      const lengths = shadow.match(/-?[\d.]+px/g) ?? [];
      Assert.equal(
        parseFloat(lengths[1] ?? "0"),
        0,
        `${id}: no shadow on one side`
      );
    }
    checked++;
  }
  Assert.greaterOrEqual(checked, 3, `pills measured, in panel: ${inPanel}`);
}

add_task(async function a_pills_icon_washes_sit_in_its_ends() {
  for (const inPanel of [false, true]) {
    await toolbarInPanel(inPanel);
    assertWashesConcentric(inPanel);
  }
});

add_task(async function the_site_controls_row_matches_the_rows_pills() {
  await toolbarInPanel(true);
  const tab = await openPage("https://example.com/");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const menu = document.getElementById("sval-site-menu-button");
  await TestUtils.waitForCondition(
    () => menu.checkVisibility(),
    "the site's controls showing"
  );
  const extensions = document.getElementById(EXTENSIONS_BUTTON_ID);
  Assert.equal(
    menu.getBoundingClientRect().height,
    extensions.getBoundingClientRect().height,
    "the site controls' pill is as tall as the extensions'"
  );
  const wash = menu
    .querySelector(".toolbarbutton-icon")
    .getBoundingClientRect();
  const box = menu.getBoundingClientRect();
  const top = wash.top - box.top;
  Assert.equal(box.bottom - wash.bottom, top, "its wash is centred");
  Assert.equal(box.right - wash.right, top, "and as far from the pill's end");
});

add_task(async function the_site_controls_leave_out_of_sight() {
  await toolbarInPanel(true);
  const tab = await openPage("https://example.com/");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  // The controls the site shows, before the panel narrows.
  const leaving = SET_LEAVE.site.leave.filter(id =>
    document.getElementById(id)?.checkVisibility()
  );
  SvalPanel._setPanelWidth(48);
  atTaskEnd(() => SvalPanel._setPanelWidth(null));
  const away = id =>
    document.getElementById(id).getAttribute("sval-left") === "hidden";
  Assert.greater(leaving.length, 0, "the site set has controls that leave");
  await within(
    TestUtils.waitForCondition(
      () => leaving.every(away),
      "the site's controls leaving in the column"
    ),
    10_000,
    "the site's controls leaving"
  );
  const overflowList = document.getElementById(OVERFLOW_LIST_ID);
  for (const id of leaving) {
    Assert.ok(
      !overflowList.contains(document.getElementById(id)),
      `${id} stays out of »`
    );
  }
  SvalPanel._setPanelWidth(null);
  await within(
    TestUtils.waitForCondition(
      () => leaving.every(id => !away(id)),
      "the site's controls coming back"
    ),
    10_000,
    "the site's controls coming back"
  );
});

add_task(async function the_floating_launchers_address_clears_the_pills_end() {
  await moveWindowOnScreen();
  const tab = await openPage("https://example.com/");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  for (const inPanel of [false, true]) {
    await toolbarInPanel(inPanel);
    // A moved field breaks out of its row again a frame later
    // (`UrlbarInput.#updateLayoutBreakoutDimensions`), and only then floats.
    await TestUtils.waitForCondition(
      () => gURLBar.hasAttribute("breakout"),
      "the field breaking out of its row"
    );
    const shown = SvalLauncherTestUtils.opened(window, () =>
      document.getElementById("Browser:OpenLocation").doCommand()
    );
    await within(shown, 10_000, "the Launcher's list");
    await TestUtils.waitForCondition(
      () => gURLBar.hasAttribute(FLOATING),
      "the Launcher floating over the page"
    );
    // The pill the field stands in: the row's one pill, or in the panel
    // the field's own, which its `::before` draws past its start.
    const field = document.getElementById("urlbar-container");
    const rowPill = field.closest("#sval-header-pill");
    const pill = rowPill ?? field;
    const address = document.getElementById("sval-launcher-address");
    Assert.ok(address.checkVisibility(), "the pill keeps the address");
    const pillStart =
      pill.getBoundingClientRect().left +
      (rowPill
        ? 0
        : parseFloat(getComputedStyle(field, "::before").insetInlineStart));
    const radius = pill.getBoundingClientRect().height / 2;
    Assert.ok(
      field.contains(address) &&
        address.getBoundingClientRect().left >=
          field.getBoundingClientRect().left,
      `the address stands in the field, in panel: ${inPanel}`
    );
    Assert.greaterOrEqual(
      address.getBoundingClientRect().left - pillStart,
      radius,
      `the address clears the pill's rounded start, in panel: ${inPanel}`
    );
    EventUtils.synthesizeKey("KEY_Escape");
    await TestUtils.waitForCondition(
      () => !gURLBar.hasAttribute(FLOATING),
      "Escape returning the address bar"
    );
  }
});

/**
 * Where each part of a Peek's header row stands, relative to the window,
 * once the address field has caught up with its place in the row.
 *
 * The field breaks out of the row and takes its container's width from a
 * ResizeObserver a frame or more later (`UrlbarInput`, `--urlbar-width`),
 * starting over each time the row moves it, so until then its box holds
 * the width from before.
 *
 * @param {Document} doc
 * @returns {Promise<{[id: string]: DOMRect}>}
 */
async function peekRow(doc) {
  const field = doc.getElementById("urlbar");
  const place = doc.getElementById("urlbar-container");
  await TestUtils.waitForCondition(
    () =>
      field.hasAttribute("breakout") &&
      Math.abs(
        field.getBoundingClientRect().width -
          place.getBoundingClientRect().width
      ) <= 1,
    "the Peek's address taking its place's width"
  );
  const parts = {
    tag: "#sval-peek-tag",
    back: "#back-button > .toolbarbutton-icon",
    address: "#urlbar",
    favorite: "#sval-favorite-button > .toolbarbutton-icon",
    open: "#sval-peek-open",
  };
  return Object.fromEntries(
    Object.entries(parts).map(([name, sel]) => [
      name,
      doc.querySelector(sel).getBoundingClientRect(),
    ])
  );
}

/**
 * Resizes `win`'s content area to `width` and waits until it has it. The
 * frame's width differs by platform, so the change is made relative to the
 * content area.
 *
 * @param {Window} win
 * @param {number} width
 */
async function resizeInner(win, width) {
  win.resizeBy(width - win.innerWidth, 0);
  await TestUtils.waitForCondition(
    () => win.innerWidth === width,
    `the window ${width}px wide`
  );
}

add_task(async function a_peek_keeps_its_own_header_row() {
  await toolbarInPanel(true);
  const url = "https://example.com/browser/?panel-toolbar-peek";
  const opened = BrowserTestUtils.waitForNewWindow({ url });
  runCommandLine(["-url", url]);
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  const doc = peek.document;
  assertHosted(doc, false);
  Assert.ok(
    doc.getElementById("urlbar").checkVisibility(),
    "the Peek's address shows"
  );
  // One pill from Back to the favorite button, between the tag and the
  // open button, as the row stands with the toolbar above the page.
  const pill = doc.getElementById("sval-header-pill");
  for (const id of [
    "back-button",
    "urlbar-container",
    "sval-favorite-button",
  ]) {
    Assert.ok(pill.contains(doc.getElementById(id)), `${id} is in the pill`);
  }
  Assert.equal(
    doc.getElementById("sval-peek-tag").nextElementSibling,
    pill,
    "the Peek's tag stands before the pill"
  );
  // No set inside the pill draws a fill of its own over it.
  for (const set of pill.querySelectorAll(
    ":scope > .sval-set:is([data-set='nav'], [data-set='address']) > .sval-set-target"
  )) {
    Assert.equal(
      peek.getComputedStyle(set).backgroundColor,
      "rgba(0, 0, 0, 0)",
      `${set.id} draws no pill of its own`
    );
  }
  // The row as it opens, whose room depends on the platform's window
  // buttons; at 761px, the narrowest the open button shows its label at
  // (`sval-peek.css`), where the address is at its floor and the label gives
  // way; and at the Peek's narrowest.
  const widths = [peek.innerWidth, 761, 720];
  const inPanel = [];
  for (const width of widths) {
    await resizeInner(peek, width);
    inPanel.push(await peekRow(doc));
  }

  // Turned off with the Peek open, the setting leaves the row as it was.
  await toolbarInPanel(false);
  await TestUtils.waitForCondition(
    () =>
      doc
        .getElementById("sval-header-pill")
        .contains(doc.getElementById("back-button")),
    "the Peek's buttons in its header row"
  );
  for (const [i, width] of widths.entries()) {
    await resizeInner(peek, width);
    const above = await peekRow(doc);
    for (const [id, rect] of Object.entries(above)) {
      for (const side of ["left", "right", "top", "bottom"]) {
        Assert.lessOrEqual(
          Math.abs(rect[side] - inPanel[i][id][side]),
          2,
          `at ${width}px the ${id}'s ${side} edge stands where it does with the toolbar in the panel`
        );
      }
    }
  }
});

add_task(async function a_click_on_the_address_floats_the_launcher() {
  await toolbarInPanel(true);
  // The Launcher opens its view as its first results come, and a docked
  // field keeps an open view over the panel's buttons below it: the task
  // waits for the results and closes the view with the Launcher.
  atTaskEnd(() => SvalLauncher.close(window, { focusPage: true }));
  // A moved field breaks out of its row again a frame later
  // (`UrlbarInput.#updateLayoutBreakoutDimensions`), and only then floats.
  await TestUtils.waitForCondition(
    () => gURLBar.hasAttribute("breakout"),
    "the field breaking out of its row"
  );
  // The press floats the field away before the release, so the click lands
  // on the container it leaves, which has no accessible of its own.
  AccessibilityUtils.setEnv({ mustHaveAccessibleRule: false });
  atTaskEnd(() => AccessibilityUtils.resetEnv());
  EventUtils.synthesizeMouseAtCenter(gURLBar.inputField, {});
  await TestUtils.waitForCondition(
    () => gURLBar.hasAttribute(FLOATING),
    "the Launcher floating over the page"
  );
  // The Launcher opens on a query, whose results open its view; the task's
  // end moves the field back, which has no box to place the view by.
  await within(
    gURLBar.lastQueryContextPromise,
    10_000,
    "the Launcher's first results"
  );
});

add_task(async function a_prompt_slides_the_hidden_panel_in() {
  await toolbarInPanel(true);
  for (const see of [false, true]) {
    const kind = see ? "see-through" : "solid";
    await windowSeeThrough(see);
    SvalPanel.toggleVisible();
    atTaskEnd(() => {
      if (container().hasAttribute("sval-collapsed")) {
        SvalPanel.toggleVisible();
      }
    });
    await TestUtils.waitForCondition(
      () => container().hasAttribute("sval-collapsed"),
      "the panel hiding"
    );
    SvalToolbar.beforePrompt(window);
    Assert.equal(
      container().getAttribute("sval-reveal"),
      "shown",
      `${kind}: the panel is in, so the prompt has its button to drop from`
    );
    Assert.ok(
      document
        .getElementById(TOOLBAR_ID)
        .checkVisibility({ visibilityProperty: true }),
      `${kind}: and the toolbar shows`
    );
    Assert.ok(
      container().hasAttribute("sval-overlay"),
      `${kind}: the panel is lifted over the page`
    );
    const fill = getComputedStyle(container()).backgroundColor;
    Assert.equal(
      fill,
      getComputedStyle(container().querySelector(".sval-panel"))
        .backgroundColor,
      `${kind}: the toolbar stands on the panel's own fill`
    );
    // A see-through panel is clear, and the page is cut where it stands
    // (`sval-header.css`, panel reveal), so the window shows through it.
    const panels = document.getElementById("tabbrowser-tabpanels");
    if (see) {
      Assert.notEqual(
        getComputedStyle(panels).clipPath,
        "none",
        `${kind}: the page is cut under the panel`
      );
    } else {
      Assert.greater(
        InspectorUtils.colorToRGBA(fill).a,
        0,
        `${kind}: the fill hides the page under it`
      );
    }
    SvalPanel.toggleVisible();
    await TestUtils.waitForCondition(
      () => !container().hasAttribute("sval-collapsed"),
      "the panel showing"
    );
  }
});

/**
 * The window's buttons and the panel's toggle: their boxes, from the panel's
 * toolbar or from the hidden panel's corner.
 *
 * @param {Element} root
 * @param {Element} toggle
 */
function windowRowBoxes(root, toggle) {
  const lights = root
    .querySelector(".titlebar-buttonbox-container")
    .getBoundingClientRect();
  const icon = toggle.querySelector(
    ":scope > :is(.toolbarbutton-icon, .sval-corner-tile)"
  );
  return {
    lights,
    lightsMiddle: lights.top + lights.height / 2,
    toggle: icon.getBoundingClientRect(),
  };
}

/** @param {boolean} hidden */
async function panelHidden(hidden) {
  await TestUtils.waitForCondition(
    () => container().hasAttribute("sval-collapsed") === hidden,
    `the panel ${hidden ? "hiding" : "showing"}`
  );
  await TestUtils.waitForCondition(
    () => !container().hasAttribute("sval-moving"),
    "the panel coming to rest"
  );
  // A hidden panel stays lifted over the page.
  if (!hidden) {
    await TestUtils.waitForCondition(
      () => !container().hasAttribute("sval-overlay"),
      "the panel's slide ending"
    );
  }
}

add_task(async function the_hidden_panels_corner_stands_at_the_windows_edge() {
  await toolbarInPanel(true);
  atTaskEnd(async () => {
    if (container().hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
      await panelHidden(false);
    }
    await SvalPanel.placePanel("left");
  });
  // The name the panel's switcher shows, a new Workspace's included.
  const name = document.querySelector(".sval-switcher-name").textContent;
  for (const side of ["left", "right"]) {
    await SvalPanel.placePanel(side);
    const shown = windowRowBoxes(
      setOf("window"),
      document.getElementById("sval-panel-button")
    );
    SvalPanel.toggleVisible();
    await panelHidden(true);
    const corner = document.getElementById("sval-panel-corner");
    Assert.ok(corner.checkVisibility(), `${side}: the corner stands in`);
    const box = corner.getBoundingClientRect();
    const edge = side === "left" ? box.left : window.innerWidth - box.right;
    Assert.lessOrEqual(
      Math.abs(edge - 8),
      2,
      `${side}: the corner stands 8px from the window's edge (${edge})`
    );
    const toggle = document.getElementById("sval-panel-corner-button");
    const tile = toggle.querySelector(".sval-corner-tile");
    Assert.lessOrEqual(
      Math.abs(
        tile.getBoundingClientRect().top +
          tile.getBoundingClientRect().height / 2 -
          (shown.toggle.top + shown.toggle.height / 2)
      ),
      1,
      `${side}: its toggle keeps the line the panel's toggle stood on`
    );
    Assert.equal(
      toggle.querySelector(".sval-corner-name").textContent,
      name,
      `${side}: the toggle names the window's Workspace`
    );
    const acc = await accessibleOf(toggle);
    Assert.ok(
      acc.name.includes("Workspace Panel") && acc.name.includes(name),
      `${side}: its accessible name says what it does and names the Workspace`
    );
    for (const el of corner.querySelectorAll(".sval-corner-pill > *")) {
      if (!el.checkVisibility()) {
        continue;
      }
      const r = el.getBoundingClientRect();
      Assert.ok(
        r.left >= box.left - 0.5 && r.right <= box.right + 0.5,
        `${side}: ${el.id || el.className} stays inside the corner's pill`
      );
    }
    // It wears the switcher's shape and hover.
    const switcher = document.querySelector(".sval-switcher");
    const looks = () =>
      [toggle, switcher].map(el => {
        const style = getComputedStyle(el);
        return [style.backgroundColor, style.borderTopLeftRadius];
      });
    for (const el of [toggle, switcher]) {
      InspectorUtils.addPseudoClassLock(el, ":hover");
    }
    const [hovered, switcherHovered] = looks();
    for (const el of [toggle, switcher]) {
      InspectorUtils.clearPseudoClassLocks(el);
    }
    Assert.deepEqual(
      hovered,
      switcherHovered,
      `${side}: hovered, the toggle looks as the switcher does`
    );
    Assert.notDeepEqual(
      looks()[0],
      hovered,
      `${side}: and changes when hovered`
    );
    toggle.click();
    await panelHidden(false);
    Assert.ok(!corner.checkVisibility(), `${side}: the corner goes`);
  }
});

/**
 * The panel's and the page's slides, held halfway.
 *
 * @returns {Promise<Animation[]>}
 */
async function holdSlideHalfway() {
  const tabbox = document.getElementById("tabbrowser-tabbox");
  let moving = [];
  await TestUtils.waitForCondition(() => {
    // The page moves as what the tab box holds (`SvalSlide`, `push`).
    moving = [
      ...container().getAnimations(),
      ...tabbox.getAnimations({ subtree: true }),
    ];
    return moving.some(a => a.transitionProperty === "transform");
  }, "the slide starting");
  for (const animation of moving) {
    animation.pause();
    animation.currentTime = animation.effect.getComputedTiming().duration / 2;
  }
  return moving;
}

/**
 * The page's frame and the panel, as drawn, the panel without its gutter.
 *
 * @returns {{ page: DOMRect, panel: DOMRect }}
 */
function slideBoxes() {
  const frame = gBrowser.selectedBrowser
    .closest(".browserSidebarContainer")
    .getBoundingClientRect();
  // Beside a box on its right the page stands still and the content area's
  // edge moves with the box (`SvalSlide`, `edge`), cutting the page there,
  // and a lifted box with its gutter stands over the page.
  const area = document
    .getElementById("tabbrowser-tabbox")
    .getBoundingClientRect();
  const over = container().hasAttribute("sval-overlay")
    ? container().getBoundingClientRect()
    : null;
  const right = container().getAttribute("sval-placement") === "right";
  const left = Math.max(
    frame.left,
    area.left,
    over && !right ? over.right : -Infinity
  );
  // A page at its old width shows its color past its edge, in the fill that
  // stands for the rest of its viewport while it slides (`viewport`).
  const fill = document.getElementById("sval-viewport-fill");
  const drawnTo = fill?.checkVisibility()
    ? Math.max(frame.right, fill.getBoundingClientRect().right)
    : frame.right;
  const page = new DOMRect(
    left,
    frame.top,
    Math.min(drawnTo, area.right, over && right ? over.left : Infinity) - left,
    frame.height
  );
  // A lifted panel's box takes in its gutter, on its side toward the page.
  const lifted = container().hasAttribute("sval-overlay");
  const gutter = lifted
    ? parseFloat(container().style.getPropertyValue("--sval-slide-gutter"))
    : 0;
  const box = container().getBoundingClientRect();
  const panel = new DOMRect(
    box.left + (right ? gutter : 0),
    box.top,
    box.width - gutter,
    box.height
  );
  return { page, panel };
}

add_task(async function a_slide_moves_the_panel_and_page_as_one() {
  // Halfway through hiding and through showing, on either side, the page
  // keeps its gap beside the panel, and neither the corner nor any window
  // buttons show over the moving panel.
  await toolbarInPanel(true);
  atTaskEnd(async () => {
    if (container().hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
      await panelHidden(false);
    }
    await SvalPanel.placePanel("left");
  });
  const corner = document.getElementById("sval-panel-corner");
  // The window buttons that ride the panel or stand in its corner. Where the
  // window draws them in a toolbar of its own, as Windows does in the menu
  // bar's, they stand still at the window's edge.
  const lights = () =>
    [
      ...document.querySelectorAll(
        ":is(#sval-panel-container, #sval-panel-corner) .titlebar-buttonbox-container"
      ),
    ].filter(el => el.checkVisibility({ visibilityProperty: true }));
  for (const side of ["left", "right"]) {
    await SvalPanel.placePanel(side);
    const rest = slideBoxes();
    const gapOf = ({ page, panel }) =>
      side === "left" ? page.left - panel.right : panel.left - page.right;
    const gap = gapOf(rest);
    for (const hiding of [true, false]) {
      const what = `${side}, ${hiding ? "hiding" : "showing"}`;
      SvalPanel.toggleVisible();
      const moving = await holdSlideHalfway();
      const mid = slideBoxes();
      Assert.lessOrEqual(
        Math.abs(gapOf(mid) - gap),
        1,
        `${what}: the page keeps its gap beside the panel (${gapOf(mid)}, ${gap})`
      );
      const away =
        side === "left"
          ? rest.panel.left - mid.panel.left
          : mid.panel.left - rest.panel.left;
      Assert.ok(
        away > 1 && away < rest.panel.width - 1,
        `${what}: the panel stands part way out (${away})`
      );
      Assert.ok(!corner.checkVisibility(), `${what}: the corner waits`);
      Assert.deepEqual(lights(), [], `${what}: no window buttons show`);
      for (const animation of moving) {
        animation.play();
        animation.finish();
      }
      await panelHidden(hiding);
      if (AppConstants.platform === "macosx") {
        Assert.equal(
          lights().length,
          1,
          `${what}: at rest, one box of window buttons shows`
        );
      }
      Assert.equal(
        corner.checkVisibility(),
        hiding,
        `${what}: the corner shows only with the panel out`
      );
    }
  }
});

add_task(async function a_hidden_panel_changes_sides_at_once() {
  // Moved to the other side while hidden, the panel's corner stands there at
  // once, and the panel then slides in beside the page on that side.
  await toolbarInPanel(true);
  atTaskEnd(async () => {
    if (container().hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
      await panelHidden(false);
    }
    await SvalPanel.placePanel("left");
  });
  await SvalPanel.placePanel("left");
  const shown = slideBoxes();
  const gap = shown.page.left - shown.panel.right;
  SvalPanel.toggleVisible();
  await panelHidden(true);
  await SvalPanel.placePanel("right");
  Assert.ok(
    !container()
      .getAnimations()
      .some(a => a.transitionProperty === "transform"),
    "the panel does not slide to change sides"
  );
  const corner = document.getElementById("sval-panel-corner");
  Assert.ok(corner.checkVisibility(), "the corner stays");
  Assert.greater(
    corner.getBoundingClientRect().left,
    window.innerWidth / 2,
    "on the right"
  );
  document.getElementById("sval-panel-corner-button").click();
  const moving = await holdSlideHalfway();
  const mid = slideBoxes();
  Assert.lessOrEqual(
    Math.abs(mid.panel.left - mid.page.right - gap),
    1,
    "the page keeps its gap beside the panel on its new side"
  );
  for (const animation of moving) {
    animation.play();
    animation.finish();
  }
  await panelHidden(false);
});

add_task(async function a_new_windows_corner_names_its_workspace() {
  // A window that opens on a tree already loaded draws its switcher before
  // its toolbar builds the hidden panel's corner, as a restart does.
  await toolbarInPanel(true);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    30_000,
    "a new window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 30_000, "the window closing")
  );
  await within(win.SvalPanel.started, 10_000, "the panel's startup");
  await SvalToolbar.fitted(win);
  const box = win.document.getElementById("sval-panel-container");
  win.SvalPanel.toggleVisible();
  await TestUtils.waitForCondition(
    () =>
      box.hasAttribute("sval-collapsed") && !box.hasAttribute("sval-moving"),
    "the panel hidden"
  );
  const name = win.document.querySelector(".sval-switcher-name").textContent;
  Assert.ok(name, "the switcher names the window's Workspace");
  Assert.equal(
    win.document.querySelector("#sval-panel-corner-button .sval-corner-name")
      .textContent,
    name,
    "the hidden panel's toggle names it too"
  );
});

add_task(async function a_long_workspace_name_ellipsises_in_the_corner() {
  await toolbarInPanel(true);
  const id = SvalWindowWorkspace.of(window).id;
  const was = SvalPanel.nodes[id].content.name;
  const rename = value =>
    SvalPanel.engine.mutate({
      kind: "rename",
      id,
      name: value,
      now: Date.now(),
    });
  await rename(
    "A Workspace with a name far too long for any corner of a window"
  );
  atTaskEnd(async () => {
    await rename(was);
    await SvalPanel.refresh();
    if (container().hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
      await panelHidden(false);
    }
  });
  await SvalPanel.refresh();
  SvalPanel.toggleVisible();
  await panelHidden(true);
  const label = document.querySelector(
    "#sval-panel-corner-button > .sval-corner-name"
  );
  Assert.greater(label.scrollWidth, label.clientWidth, "the name is cut short");
  Assert.equal(
    getComputedStyle(label).textOverflow,
    "ellipsis",
    "with an ellipsis"
  );
});

add_task(async function the_panels_toggle_keeps_the_keyboard_as_it_hides() {
  await toolbarInPanel(true);
  atTaskEnd(() => {
    if (container().hasAttribute("sval-collapsed")) {
      SvalPanel.toggleVisible();
    }
  });
  const panelToggle = document.getElementById("sval-panel-button");
  Assert.equal(
    panelToggle.getAttribute("tabindex"),
    "0",
    "the toggle is its set's stop in the Tab order"
  );
  panelToggle.focus({ focusVisible: true });
  Assert.equal(document.activeElement, panelToggle, "the toggle takes focus");

  EventUtils.synthesizeKey(" ");
  await panelHidden(true);
  const cornerToggle = document.getElementById("sval-panel-corner-button");
  Assert.equal(
    document.activeElement,
    cornerToggle,
    "the corner's toggle takes the keyboard as the panel hides"
  );
  Assert.equal(
    cornerToggle.getAttribute("aria-pressed"),
    "false",
    "and says the panel is hidden"
  );

  EventUtils.synthesizeKey(" ");
  await panelHidden(false);
  Assert.equal(
    document.activeElement,
    panelToggle,
    "the panel's toggle takes it back as the panel shows"
  );
  Assert.equal(
    panelToggle.getAttribute("aria-pressed"),
    "true",
    "and says the panel shows"
  );
});

add_task(async function the_page_keeps_its_gap_below_the_windows_top() {
  for (const inPanel of [false, true]) {
    await toolbarInPanel(inPanel);
    const panels = document.getElementById("tabbrowser-tabpanels");
    const page = panels.querySelector(
      ":scope > .browserSidebarContainer.deck-selected"
    );
    const side = page.getBoundingClientRect().right;
    const gap =
      page.getBoundingClientRect().top - panels.getBoundingClientRect().top;
    Assert.equal(
      gap,
      inPanel ? panels.getBoundingClientRect().right - side : 0,
      `the page's top gap, in panel: ${inPanel}`
    );
  }
});

add_task(async function the_extensions_button_opens_its_menu_from_the_panel() {
  await toolbarInPanel(true);
  const panel = gUnifiedExtensions.panel;
  const button = document.getElementById("unified-extensions-button");
  await TestUtils.waitForCondition(
    () => button.checkVisibility(),
    "the extensions button showing"
  );
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  EventUtils.synthesizeMouseAtCenter(button, {});
  await within(shown, 10_000, "the extensions menu");
  atTaskEnd(async () => {
    const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
    panel.hidePopup();
    await within(hidden, 10_000, "the extensions menu closing");
  });
  Assert.ok(
    document
      .getElementById("unified-extensions-view")
      .querySelector("unified-extensions-item"),
    "it lists the extensions"
  );
});

add_task(async function downloads_open_upward_from_the_footer() {
  await toolbarInPanel(true);
  await moveWindowOnScreen();
  const button = document.getElementById("downloads-button");
  const panel = document.getElementById("downloadsPanel");
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  EventUtils.synthesizeMouseAtCenter(button, {});
  await within(shown, 10_000, "the Downloads panel");
  atTaskEnd(async () => {
    const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
    panel.hidePopup();
    await within(hidden, 10_000, "the Downloads panel closing");
  });
  await TestUtils.waitForCondition(
    () =>
      panel.getAttribute("sval-stem") === "placed" &&
      !panel.hasAttribute("sval-stem-pending"),
    "its stem placed, and it shown"
  );
  Assert.equal(
    panel.getAttribute("sval-stem-side"),
    "top",
    "it grows from the button's top, where the window has room"
  );
  // A popup's frame is laid out against the window's root
  // (`nsMenuPopupFrame::PerformMove`), so its rects are the window's.
  const content = panel.shadowRoot
    .querySelector('[part~="content"]')
    .getBoundingClientRect();
  Assert.lessOrEqual(
    content.bottom,
    button.getBoundingClientRect().top + 1,
    "its content stands above the button"
  );
  Assert.greater(content.height, 60, "with room for its rows");
});

/**
 * Opens a popover from its button and records, at each paint until its stem
 * is placed, where its window stands while it can be seen.
 *
 * @param {string} buttonId
 * @param {function(): Element} popoverOf
 * @returns {Promise<{seen: {left: number, top: number}[], rest: {left:
 *   number, top: number}}>} The seen places, and where it stands once placed.
 */
async function seenPlaces(buttonId, popoverOf) {
  const seen = [];
  // Each paint of the window, the popover's among them: where it can be
  // seen then is where it was seen.
  const record = () => {
    const popover = popoverOf();
    if (popover && popover.state !== "closed") {
      if (window.getComputedStyle(popover).opacity !== "0") {
        const { left, top } = popover.getOuterScreenRect();
        seen.push({ left, top });
      }
    }
  };
  window.addEventListener("MozAfterPaint", record);
  const shown = BrowserTestUtils.waitForEvent(
    window,
    "popupshown",
    false,
    e => e.target === popoverOf()
  );
  EventUtils.synthesizeMouseAtCenter(document.getElementById(buttonId), {});
  await within(shown, 10_000, `${buttonId}'s popover`);
  const popover = popoverOf();
  // A stem is placed against the popover's last move (`SvalStem`), so a
  // placed stem with no move pending marks where the popover rests.
  try {
    await TestUtils.waitForCondition(
      () =>
        popover.getAttribute("sval-stem") === "placed" &&
        !popover.hasAttribute("sval-stem-pending"),
      `${buttonId}'s popover placing its stem`
    );
  } catch (e) {
    throw new Error(
      `${e.message}: ${JSON.stringify({
        stem: popover.getAttribute("sval-stem"),
        pending: popover.getAttribute("sval-stem-pending"),
        state: popover.state,
        seen,
      })}`
    );
  }
  window.removeEventListener("MozAfterPaint", record);
  const { left, top } = popover.getOuterScreenRect();
  const hidden = BrowserTestUtils.waitForPopupEvent(popover, "hidden");
  popover.hidePopup();
  await within(hidden, 10_000, `${buttonId}'s popover closing`);
  return { seen, rest: { left, top } };
}

add_task(async function a_popover_is_first_seen_where_it_stays() {
  await toolbarInPanel(true);
  await moveWindowOnScreen();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.com/"),
    10_000,
    "a page"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const extensions = () => gUnifiedExtensions.panel;
  const siteMenu = () => document.getElementById("sval-site-menu");
  // Each opened after the other, which places it afresh.
  for (const [buttonId, popoverOf] of [
    ["unified-extensions-button", extensions],
    ["sval-site-menu-button", siteMenu],
    ["unified-extensions-button", extensions],
    [
      "sval-protection-button",
      () => document.getElementById("sval-protection-panel"),
    ],
  ]) {
    const { seen, rest } = await seenPlaces(buttonId, popoverOf);
    Assert.deepEqual(
      seen.filter(p => p.left !== rest.left || p.top !== rest.top),
      [],
      `${buttonId}'s popover is seen only where it comes to rest`
    );
  }
});

add_task(async function an_extensions_pinned_button_stands_in_the_tools_set() {
  await toolbarInPanel(true);
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: "pinned@sval.test" } },
      browser_action: { default_area: "navbar", default_title: "Pinned" },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  const widget = gUnifiedExtensions.browserActionFor(
    WebExtensionPolicy.getByID("pinned@sval.test")
  ).widget.id;
  // The set widens for it once the layout measures it.
  const node = document.getElementById(widget);
  Assert.ok(setOf("tools").contains(node), "it stands in the tools set");
  Assert.less(
    node.getBoundingClientRect().left,
    document.getElementById(EXTENSIONS_BUTTON_ID).getBoundingClientRect().left,
    "before the extensions button"
  );
  await TestUtils.waitForCondition(
    () => node.checkVisibility(),
    "it shows in the set"
  );
  Assert.equal(
    node.getBoundingClientRect().width,
    document.getElementById("sval-panel-button").getBoundingClientRect().width,
    "as one circle, as the toolbar's buttons are"
  );

  await toolbarInPanel(false);
  Assert.ok(
    document.getElementById("sval-toolbar-host").contains(node),
    "above the page it stands in the row"
  );
});

/**
 * Opens the extensions menu and returns the face its stem grows from, and
 * the look of the button's circle meanwhile, then closes it.
 *
 * @returns {Promise<{face: Element, circleFill: string}>}
 */
async function extensionsMenuFace() {
  const button = document.getElementById(EXTENSIONS_BUTTON_ID);
  await TestUtils.waitForCondition(
    () => button.checkVisibility(),
    "the extensions button showing"
  );
  const panel = gUnifiedExtensions.panel;
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  EventUtils.synthesizeMouseAtCenter(button, {});
  await within(shown, 10_000, "the extensions menu opening");
  const face = document.querySelector("[sval-stem-anchor]");
  const circle = button.querySelector(".toolbarbutton-icon");
  // The circle's hover look fades out (`sval-header.css`).
  await within(
    Promise.all(circle.getAnimations().map(a => a.finished)),
    10_000,
    "the circle's look settling"
  );
  const circleFill = getComputedStyle(circle).backgroundColor;
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(hidden, 10_000, "the extensions menu closing");
  return { face, circleFill };
}

add_task(async function a_lone_buttons_menu_grows_from_its_whole_pill() {
  const button = document.getElementById(EXTENSIONS_BUTTON_ID);
  const layouts = [
    ["the header", false, null],
    ["the panel's rows", true, 279],
    ["the column", true, 48],
  ];
  for (const [name, inPanel, width] of layouts) {
    await toolbarInPanel(inPanel);
    if (width) {
      SvalPanel._setPanelWidth(width);
      atTaskEnd(() => SvalPanel._setPanelWidth(null));
      await TestUtils.waitForCondition(
        () =>
          document.getElementById(TOOLBAR_ID).hasAttribute("sval-column") ===
          (width === 48),
        `the panel's ${name}`
      );
    }
    const { face, circleFill } = await extensionsMenuFace();
    Assert.ok(face?.contains(button), `in ${name}, the pill around it`);
    Assert.equal(
      Math.round(face.getBoundingClientRect().height),
      36,
      `in ${name}, the whole 36px pill`
    );
    Assert.equal(
      circleFill,
      "rgba(0, 0, 0, 0)",
      `in ${name}, the circle inside draws nothing of its own`
    );
  }
});

add_task(async function a_shared_pills_button_grows_its_menu_from_its_circle() {
  await toolbarInPanel(false);
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: "shared@sval.test" } },
      browser_action: { default_area: "navbar", default_title: "Shared" },
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  const { face } = await extensionsMenuFace();
  Assert.ok(
    face?.classList.contains("toolbarbutton-icon"),
    "beside a pinned extension, the button's circle"
  );
});
