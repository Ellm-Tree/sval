/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * Sval's History panel (`history-panel.mjs`): opened by the header's history
 * button, on the panel's other side, with no switcher menu. From the top it
 * holds the list switch, the search, the scope switch with Group By, the
 * list and Clear Recent History…. Its headers open and close on a click
 * and with the arrow keys, Today starts open, a site's header shows its
 * newest page's icon, and its rows draw their focus ring inside their
 * rounded box.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { SvalHistorySync, FORGET_NOTE_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs"
);
const { IN_PANEL_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
);

const VISITED = "https://example.com/history-a";
const OTHER = "https://example.org/history-b";
const OLD = "https://example.net/history-old";
const DAY_MS = 24 * 60 * 60 * 1000;

add_setup(async function () {
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await hideHistory();
    await PlacesUtils.history.clear();
  });
});

/**
 * Whether a screen reader hears `node` as pressed.
 *
 * @param {Element} node
 * @returns {Promise<boolean>}
 */
async function heardPressed(node) {
  const acc = await accessibleOf(node);
  const state = {};
  acc.getState(state, {});
  return !!(state.value & Ci.nsIAccessibleStates.STATE_PRESSED);
}

/**
 * Today's two pages and one from ten days before.
 */
async function threeVisits() {
  const now = Date.now();
  await visit([
    { uri: OLD, title: "Old page", visitDate: now - 10 * DAY_MS },
    { uri: OTHER, title: "Page B", visitDate: now - 2000 },
    { uri: VISITED, title: "Page A", visitDate: now - 1000 },
  ]);
}

add_task(async function the_history_button_toggles_the_sidebar() {
  const button = document.getElementById("sval-history-button");
  Assert.ok(!button.querySelector("menupopup"), "the button has no menu");
  Assert.ok(!(await heardPressed(button)), "it is heard as off");
  button.doCommand();
  await TestUtils.waitForCondition(
    () =>
      SidebarController.isOpen && SidebarController.currentID === SIDEBAR_ID,
    "the History panel opens"
  );
  await TestUtils.waitForCondition(
    () =>
      SidebarController.browser.contentDocument?.documentURI ===
      "chrome://browser/content/sval/history-panel.html",
    "on Sval's own page"
  );
  await TestUtils.waitForCondition(
    () => heardPressed(button),
    "and the button is heard as pressed"
  );
  button.doCommand();
  await TestUtils.waitForCondition(
    () => !SidebarController.isOpen,
    "and closes again"
  );
  await TestUtils.waitForCondition(
    async () => !(await heardPressed(button)),
    "and the button is heard as off again"
  );
});

/**
 * A slide that leaves the box where it already is starts no transition, as
 * a slide reversed before the window's next style flush does. It ends at
 * once, so a hide asked for then still hides.
 */
add_task(async function a_slide_to_where_the_box_is_ends_at_once() {
  const { slide } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSlide.sys.mjs"
  );
  await showHistory();
  const box = document.getElementById("sidebar-box");
  const out = Promise.withResolvers();
  slide(box, false, out.resolve);
  await within(out.promise, 10_000, "the sidebar slides out");
  box.removeAttribute("sval-collapsed");
  const again = Promise.withResolvers();
  slide(box, false, again.resolve);
  await within(again.promise, 10_000, "the second slide out ends");
  slide(box, true);
  await TestUtils.waitForCondition(
    () => !box.hasAttribute("sval-overlay"),
    "the sidebar slides back in"
  );
  await hideHistory();
});

add_task(async function the_sidebar_slides_in_and_out_as_the_panel_does() {
  const box = document.getElementById("sidebar-box");
  const shown = SidebarController.show(SIDEBAR_ID);
  await TestUtils.waitForCondition(
    () => box.hasAttribute("sval-overlay"),
    "the sidebar starts out over the page"
  );
  await shown;
  await showHistory();
  SidebarController.hide();
  await TestUtils.waitForCondition(
    () => box.hasAttribute("sval-collapsed"),
    "a hide slides it out"
  );
  Assert.ok(SidebarController.isOpen, "first, before it closes");
  await TestUtils.waitForCondition(
    () => !SidebarController.isOpen,
    "and closes once out"
  );
  Assert.ok(
    !box.hasAttribute("sval-overlay") && !box.hasAttribute("sval-collapsed"),
    "leaving nothing for the next showing"
  );
});

add_task(async function the_sidebar_shows_no_header() {
  await showHistory();
  Assert.ok(
    document.getElementById("sidebar-switcher-target").hidden,
    "the switcher button is hidden"
  );
  Assert.ok(
    !document.getElementById("sidebar-header").checkVisibility(),
    "and the header with it, its title and close button included"
  );
  await hideHistory();
});

add_task(async function the_sidebar_opens_opposite_the_panel() {
  const settings = SvalPanel.settings;
  const original = settings.placement;
  const content = document.getElementById("tabbrowser-tabbox");
  const box = document.getElementById("sidebar-box");
  const panel = document.getElementById("sval-panel-container");
  await showHistory();
  for (const side of ["left", "right"]) {
    settings.placement = side;
    SvalPanel._applyPlacement();
    await TestUtils.waitForTick();
    const sidebarLeft = box.getBoundingClientRect().left;
    const panelLeft = panel.getBoundingClientRect().left;
    const contentLeft = content.getBoundingClientRect().left;
    if (side === "left") {
      Assert.less(panelLeft, contentLeft, "the panel is left");
      Assert.greater(sidebarLeft, contentLeft, "the sidebar is right");
    } else {
      Assert.greater(panelLeft, contentLeft, "the panel is right");
      Assert.less(sidebarLeft, contentLeft, "the sidebar is left");
    }
  }
  settings.placement = original;
  SvalPanel._applyPlacement();
  await hideHistory();
});

add_task(async function the_sidebar_starts_as_low_as_the_page() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  // Firefox marks Home as taken out of `#nav-bar` once it moves
  // (`BrowserUsageTelemetry`), which the file puts back.
  await SpecialPowers.pushPrefEnv({
    set: [
      [IN_PANEL_PREF, true],
      ["browser.engagement.home-button.has-removed", false],
    ],
  });
  await TestUtils.waitForCondition(
    () => document.documentElement.hasAttribute("sval-toolbar-in-panel"),
    "the toolbar moving into the panel"
  );
  await showHistory();
  const page = gBrowser.selectedBrowser
    .closest(".browserSidebarContainer")
    .getBoundingClientRect();
  const sidebar = SidebarController.browser.getBoundingClientRect();
  Assert.greater(page.top, 0, "the page stands below the window's top");
  sameLength(sidebar.top, page.top, "the sidebar's top meets the page's");
  await hideHistory();
  await SpecialPowers.popPrefEnv();
});

add_task(async function the_panel_holds_its_parts_in_order() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const order = [
    "#sval-history-lists",
    "#sval-history-search",
    "#sval-history-scope",
    "#sval-history-list",
    "#sval-history-clear",
  ].map(selector => panel.querySelector(selector));
  Assert.ok(order.every(Boolean), "every part is there");
  for (let i = 1; i < order.length; i++) {
    Assert.ok(
      order[i - 1].compareDocumentPosition(order[i]) &
        Node.DOCUMENT_POSITION_FOLLOWING,
      `${order[i - 1].id} comes before ${order[i].id}`
    );
  }
  const groupBy = panel.querySelector("#sval-history-group-by");
  const search = panel.querySelector("#sval-history-search");
  Assert.equal(
    groupBy.parentElement,
    search.parentElement,
    "Group By shares the search field's row"
  );
  Assert.equal(
    search.nextElementSibling,
    groupBy,
    "at the row's end, after the field"
  );
  const scope = panel.querySelector("#sval-history-scope");
  sameLength(
    scope.getBoundingClientRect().width,
    search.parentElement.getBoundingClientRect().width,
    "and the scope switch takes the whole width"
  );
  Assert.equal(groupBy.type, "icon", "Group By is a circle");
  const button = groupBy.shadowRoot.querySelector("button");
  const style = button.documentGlobal.getComputedStyle(button);
  sameLength(button.offsetWidth, button.offsetHeight, "as wide as it is tall");
  Assert.greaterOrEqual(
    parseFloat(style.borderTopLeftRadius),
    button.offsetHeight / 2 - 1,
    "and round"
  );
  const gap = parseFloat(
    panel.documentGlobal.getComputedStyle(groupBy.parentElement).columnGap
  );
  Assert.greater(gap, 0, "with room between it and the switch");
});

add_task(async function today_starts_open_and_a_header_toggles() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const today = await rowElement(panel, "d:Today", "Today's header");
  Assert.equal(today.getAttribute("aria-expanded"), "true", "Today is open");
  await rowElement(panel, `p:${VISITED}`, "today's page");
  Assert.equal(
    panel.rows.filter(row => row.type === "page").length,
    2,
    "and only Today's pages show"
  );
  const older = panel.rows.find(
    row => row.type === "header" && row.key !== "d:Today"
  );
  const olderEl = await rowElement(panel, older.key, "an older header");
  Assert.equal(olderEl.getAttribute("aria-expanded"), "false", "closed");

  await clickIn(today);
  await TestUtils.waitForCondition(
    () => today.getAttribute("aria-expanded") === "false",
    "a click closes Today"
  );
  Assert.ok(!panel.rows.some(row => row.type === "page"), "and its pages go");
  await clickIn(today);
  await TestUtils.waitForCondition(
    () => today.getAttribute("aria-expanded") === "true",
    "the next click opens it again"
  );

  // As a tree's keys do: Left closes, Right opens, Down moves on.
  const list = panel.querySelector("#sval-history-list");
  today.focus();
  await keyOn(list, "KEY_ArrowLeft", "Today's header");
  await TestUtils.waitForCondition(
    () => today.getAttribute("aria-expanded") === "false",
    "Left closes it"
  );
  await keyOn(list, "KEY_ArrowRight", "Today's header");
  await TestUtils.waitForCondition(
    () => today.getAttribute("aria-expanded") === "true",
    "Right opens it"
  );
  await keyOn(list, "KEY_ArrowRight", "Today's header");
  const first = await rowElement(panel, `p:${VISITED}`);
  await TestUtils.waitForCondition(
    () => panel.ownerDocument.activeElement === first,
    "Right again moves to its first page"
  );
  await keyOn(list, "KEY_ArrowLeft", "the first page");
  await TestUtils.waitForCondition(
    () => panel.ownerDocument.activeElement === today,
    "and Left back to the header"
  );
});

add_task(async function a_header_counts_its_pages() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const today = await rowElement(panel, "d:Today", "Today's header");
  await TestUtils.waitForCondition(
    () => today.querySelector(".sval-history-count").textContent === "2",
    "Today counts its two pages"
  );
  const count = today.querySelector(".sval-history-count");
  Assert.greater(
    count.getBoundingClientRect().left,
    today.querySelector(".sval-history-title").getBoundingClientRect().right -
      1,
    "after its name, at the row's end"
  );
});

add_task(async function a_page_row_shows_its_icon_title_and_time() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  Assert.equal(
    row.querySelector(".sval-history-icon").getAttribute("src"),
    `page-icon:${VISITED}`,
    "the page's icon"
  );
  const title = row.querySelector(".sval-history-title");
  Assert.equal(title.textContent, "Page A");
  const titleStyle = panel.documentGlobal.getComputedStyle(title);
  Assert.equal(titleStyle.textOverflow, "ellipsis", "ending in an ellipsis");
  Assert.equal(titleStyle.whiteSpace, "nowrap", "on one line");
  const time = row.querySelector(".sval-history-time");
  Assert.ok(time.textContent, "the visit's time");
  Assert.ok(!/\d+\/\d+/.test(time.textContent), "today's alone, no date");
  Assert.less(
    parseFloat(panel.documentGlobal.getComputedStyle(time).fontSize),
    parseFloat(titleStyle.fontSize),
    "in smaller type"
  );
  Assert.equal(
    row.getAttribute("title"),
    `Page A\n${VISITED}`,
    "its tooltip holds its whole title and address"
  );
});

add_task(async function a_rows_tooltip_is_the_windows_own() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  const tooltip = document.getElementById("aHTMLTooltip");
  const shown = BrowserTestUtils.waitForPopupEvent(tooltip, "shown");
  for (let i = 0; i < 4; i++) {
    EventUtils.synthesizeMouse(
      row,
      30 + i,
      10,
      { type: "mousemove" },
      panel.documentGlobal
    );
  }
  await within(shown, 10_000, "the window's tooltip showing");
  Assert.equal(
    tooltip.label,
    `Page A\n${VISITED}`,
    "the window's tooltip holds the row's title and address"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(tooltip, "hidden");
  tooltip.hidePopup();
  await within(hidden, 10_000, "the tooltip hiding");
});

add_task(async function a_rows_focus_ring_follows_its_rounded_box() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  row.focus();
  const list = panel.querySelector("#sval-history-list");
  await keyOn(list, "KEY_ArrowDown", "the row");
  await keyOn(list, "KEY_ArrowUp", "the next row");
  await TestUtils.waitForCondition(
    () => row.matches(":focus-visible"),
    "the row has the keyboard's focus"
  );
  const style = panel.documentGlobal.getComputedStyle(row);
  Assert.greater(parseFloat(style.borderTopLeftRadius), 0, "a rounded box");
  Assert.notEqual(style.outlineStyle, "none", "a focus ring");
  Assert.lessOrEqual(
    parseFloat(style.outlineOffset) + parseFloat(style.outlineWidth),
    0.5,
    "drawn inside the box, where its corners follow the box's"
  );
  Assert.equal(row.getAttribute("aria-selected"), "true", "and selected");
  Assert.notEqual(
    style.backgroundColor,
    "rgba(0, 0, 0, 0)",
    "in the accent's wash"
  );
});

add_task(async function the_search_lists_its_matches_without_headers() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const search = panel.searchField;
  await typeInto(search, "page");
  await TestUtils.waitForCondition(
    () => panel.term === "page" && panel.rows.length === 3,
    "the search lists its matches"
  );
  Assert.ok(
    panel.rows.every(row => row.type === "page"),
    "with no headers, older pages included"
  );
  await keyOn(search, "KEY_ArrowDown", "the search field");
  await TestUtils.waitForCondition(
    () =>
      panel.ownerDocument.activeElement?.classList.contains("sval-history-row"),
    "Down moves into the list"
  );
  await typeInto(search, "nothing like it");
  await TestUtils.waitForCondition(
    () =>
      panel.querySelector("#sval-history-empty").dataset.empty === "matches",
    "a search with no match says so"
  );
  Assert.ok(panel.querySelector("#sval-history-list").hidden, "and no list");
  search.focus();
  await keyOn(search, "KEY_Escape", "the search field");
  await TestUtils.waitForCondition(() => panel.term === "", "cleared");
});

add_task(async function the_search_is_heard_controlling_the_list() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const search = panel.searchField;
  await fieldDrawn(search);
  Assert.ok(
    !search.hasAttribute("aria-controls"),
    "the attribute moves off the element"
  );
  const field = await accessibleOf(fieldInner(search));
  const list = await accessibleOf(panel.querySelector("#sval-history-list"));
  const controls = field.getRelationByType(
    Ci.nsIAccessibleRelation.RELATION_CONTROLLER_FOR
  );
  Assert.equal(controls.targetsCount, 1, "the search controls one thing");
  Assert.equal(controls.getTarget(0), list, "the history list");
});

add_task(async function an_empty_workspace_says_so() {
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  await TestUtils.waitForCondition(
    () => panel.querySelector("#sval-history-empty").dataset.empty === "here",
    "no history in this Workspace"
  );
  panel.showList("archived");
  await TestUtils.waitForCondition(
    () =>
      panel.querySelector("#sval-history-empty").dataset.empty === "archived" ||
      panel.rows.length,
    "Archived Tabs says it has none, when it has none"
  );
});

add_task(async function the_list_scrolls_with_the_panels_scrollbar() {
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const style = panel.documentGlobal.getComputedStyle(
    panel.querySelector("#sval-history-list")
  );
  Assert.equal(style.scrollbarWidth, "thin", "a thin scrollbar");
  Assert.notEqual(style.scrollbarColor, "auto", "in the panel's colour");
});

add_task(async function clear_recent_history_is_below_the_list() {
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const { Sanitizer } = ChromeUtils.importESModule(
    "resource:///modules/Sanitizer.sys.mjs"
  );
  const showUI = Sanitizer.showUI;
  let shown = 0;
  Sanitizer.showUI = () => shown++;
  try {
    const clear = panel.querySelector("#sval-history-clear");
    await TestUtils.waitForCondition(
      () => clear.shadowRoot?.querySelector("button"),
      "the button drawn"
    );
    Assert.ok(
      clear.shadowRoot.querySelector("button").title,
      "the button names itself"
    );
    await clickIn(clear);
    Assert.equal(shown, 1, "it opens Clear Recent History");
  } finally {
    Sanitizer.showUI = showUI;
  }
});

add_task(async function forgetting_a_site_says_what_other_devices_keep() {
  SvalHistorySync.watchClears();
  const url = "chrome://browser/content/places/clearDataForSite.xhtml";
  const opened = BrowserTestUtils.promiseAlertDialogOpen(null, url, {
    isSubDialog: true,
  });
  const closed = window.gDialogBox.open(url, {
    host: "example.com",
    hostOrBaseDomain: "example.com",
  });
  const dialog = await within(
    opened,
    10_000,
    "Forget About This Site's confirm"
  );
  Assert.ok(
    dialog.document.getElementById(FORGET_NOTE_ID),
    "the confirm says what forgetting leaves on other devices"
  );
  dialog.document.querySelector("dialog").cancelDialog();
  await within(closed, 10_000, "the confirm closing");
});

add_task(async function a_narrow_sidebar_keeps_every_part_inside() {
  await threeVisits();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const box = document.getElementById("sidebar-box");
  const width = box.style.width;
  atTaskEnd(() => {
    box.style.width = width;
  });
  box.style.width = "200px";
  await TestUtils.waitForCondition(
    () => panel.documentGlobal.innerWidth <= 210,
    "the sidebar narrowing"
  );
  await drawn(panel);
  const page = panel.ownerDocument.documentElement;
  Assert.lessOrEqual(
    page.scrollWidth,
    page.clientWidth + 1,
    "nothing reaches past the sidebar's edge"
  );
  const row = await rowElement(panel, `p:${VISITED}`);
  Assert.lessOrEqual(
    row.getBoundingClientRect().right,
    panel.documentGlobal.innerWidth + 1,
    "a row fits"
  );
  Assert.greater(
    row.querySelector(".sval-history-time").getBoundingClientRect().width,
    0,
    "and keeps its time"
  );
});
