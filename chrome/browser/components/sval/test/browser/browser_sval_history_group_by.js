/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_archive_helpers.js */

/**
 * The History panel's Group By: a menu of how History is grouped, Date,
 * Site, Date and Site or None, and below a divider its order, Most Recent
 * or Most Visited. The panel keeps the choice, the menu stays inside a
 * small window, and Archived Tabs groups by the same menu, newest first.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_archive_helpers.js",
  this
);

const { PANEL_URL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);

const A = "https://example.com/group-a";
const B = "https://example.org/group-b";

add_setup(async function () {
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await hideHistory();
    await PlacesUtils.history.clear();
    Services.xulStore.removeDocument(PANEL_URL);
  });
});

/**
 * Two pages today: A the newer, B visited more often.
 */
async function twoPages() {
  const now = Date.now();
  await visit([
    { uri: B, title: "B", visitDate: now - 5000 },
    { uri: B, title: "B", visitDate: now - 4000 },
    { uri: B, title: "B", visitDate: now - 3000 },
    { uri: A, title: "A", visitDate: now - 1000 },
  ]);
  atTaskEnd(() => Services.xulStore.removeDocument(PANEL_URL));
}

/**
 * Opens Group By's menu and chooses `id`.
 *
 * @param {Element} panel
 * @param {string} id The item's menu id, such as `group-site`.
 */
async function groupBy(panel, id) {
  const button = panel.querySelector("#sval-history-group-by");
  const menu = await popupOpened(panel, "sval-history-group-by-menu", () =>
    clickIn(button)
  );
  const item = menu.querySelector(`[data-sval-menu-id="${id}"]`);
  await chooseMenuItem(item, menu, id);
}

/**
 * @param {Element} panel
 * @returns {string[]} the pages listed, top first.
 */
function pages(panel) {
  return panel.rows.filter(row => row.type === "page").map(row => row.url);
}

add_task(async function the_menu_offers_groupings_then_orders() {
  await twoPages();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const button = panel.querySelector("#sval-history-group-by");
  Assert.equal(button.getAttribute("aria-haspopup"), "menu");
  const menu = await popupOpened(panel, "sval-history-group-by-menu", () =>
    clickIn(button)
  );
  Assert.equal(button.getAttribute("aria-expanded"), "true", "heard open");
  const items = [...menu.children]
    .filter(el => !el.hidden)
    .map(el =>
      el.localName === "menuseparator"
        ? "-"
        : `${el.getAttribute("data-sval-menu-id")}:${el.getAttribute("type")}`
    );
  Assert.deepEqual(items, [
    "group-date:radio",
    "group-site:radio",
    "group-dateSite:radio",
    "group-none:radio",
    "-",
    "sort-recent:radio",
    "sort-visited:radio",
  ]);
  Assert.equal(
    menu.querySelector("[checked]")?.getAttribute("data-sval-menu-id"),
    "group-date",
    "Date is chosen at first"
  );
  Assert.ok(
    menu
      .querySelector('[data-sval-menu-id="sort-recent"]')
      .hasAttribute("checked"),
    "and Most Recent"
  );
  await closePopup(menu);
  Assert.equal(button.getAttribute("aria-expanded"), "false", "heard closed");
});

add_task(async function each_grouping_lists_its_way() {
  await twoPages();
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());

  await groupBy(panel, "group-site");
  await TestUtils.waitForCondition(
    () => panel.groupBy === "site",
    "grouped by site"
  );
  const sites = panel.rows.filter(row => row.type === "header");
  Assert.ok(
    sites.length === 2 && sites.every(row => row.kind === "site"),
    "a header for each site"
  );
  const site = await rowElement(panel, "s:example.com", "a site's header");
  await TestUtils.waitForCondition(
    () =>
      site.querySelector(".sval-history-icon").getAttribute("src") ===
      `page-icon:${A}`,
    "showing its newest page's icon"
  );
  await clickIn(site);
  await TestUtils.waitForCondition(
    () => pages(panel).includes(A),
    "which opens on its pages"
  );

  await groupBy(panel, "group-dateSite");
  await TestUtils.waitForCondition(
    () => panel.groupBy === "dateSite",
    "grouped by date and site"
  );
  const today = await rowElement(panel, "d:Today", "Today's header");
  Assert.equal(today.getAttribute("aria-expanded"), "true", "Today is open");
  await TestUtils.waitForCondition(
    () =>
      panel.rows.some(
        row => row.type === "header" && row.kind === "site" && row.depth === 1
      ),
    "on its sites"
  );

  await groupBy(panel, "group-none");
  await TestUtils.waitForCondition(
    () => panel.groupBy === "none" && pages(panel).length === 2,
    "no headers"
  );
  Assert.deepEqual(pages(panel), [A, B], "newest first");
  await groupBy(panel, "sort-visited");
  await TestUtils.waitForCondition(
    () => pages(panel)[0] === B,
    "Most Visited puts the page visited most first"
  );
  Assert.equal(
    Services.xulStore.getValue(PANEL_URL, "sval-history-panel", "groupBy"),
    "none",
    "the choice is kept for the next showing"
  );
  await hideHistory();
  const again = await showHistory();
  Assert.equal(again.groupBy, "none", "and the next showing takes it");
  Assert.equal(again.sort, "visited");
});

add_task(async function archived_tabs_groups_by_the_same_menu() {
  const fixture = await withSwitcherTabs();
  const archive = await archiveFor(fixture);
  const ids = await archive.importEntries([
    {
      title: "On example.com",
      url: "https://example.com/archived-group",
      workspace: fixture.ids.workspaces[0],
      workspaceName: "Workspace 1",
      closedAt: Date.now() - 1000,
    },
    {
      title: "On example.org",
      url: "https://example.org/archived-group",
      workspace: fixture.ids.workspaces[0],
      workspaceName: "Workspace 1",
      closedAt: Date.now() - 2000,
    },
  ]);
  atTaskEnd(() => archive.forget(entry => ids.includes(entry.id)));
  atTaskEnd(() => Services.xulStore.removeDocument(PANEL_URL));
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  panel.showList("archived");
  await drawn(panel);
  const button = panel.querySelector("#sval-history-group-by");
  Assert.ok(!button.hidden, "Archived Tabs has Group By");
  const menu = await popupOpened(panel, "sval-history-group-by-menu", () =>
    clickIn(button)
  );
  const visited = menu.querySelector('[data-sval-menu-id="sort-visited"]');
  Assert.ok(!visited.hidden, "Most Visited shows");
  Assert.ok(visited.disabled, "and is unavailable, with no visits to count");
  Assert.ok(
    menu
      .querySelector('[data-sval-menu-id="sort-recent"]')
      .hasAttribute("checked"),
    "Most Recent is the order"
  );
  await chooseMenuItem(
    menu.querySelector('[data-sval-menu-id="group-site"]'),
    menu,
    "Site"
  );
  await TestUtils.waitForCondition(
    () =>
      panel.rows.some(row => row.key === "s:example.com") &&
      panel.rows.some(row => row.key === "s:example.org"),
    "a header for each site's archived tabs"
  );
});

add_task(async function the_header_keeps_its_controls_on_an_empty_list() {
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  for (const list of ["history", "archived"]) {
    panel.showList(list);
    await drawn(panel);
    for (const id of [
      "sval-history-search",
      "sval-history-scope",
      "sval-history-group-by",
    ]) {
      Assert.ok(
        panel.querySelector(`#${id}`)?.checkVisibility(),
        `${list} shows ${id}`
      );
    }
  }
});

add_task(async function the_menu_stays_inside_a_small_window() {
  const win = await smallHistoryWindow();
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  const menu = await popupOpened(panel, "sval-history-group-by-menu", () =>
    clickIn(panel.querySelector("#sval-history-group-by"))
  );
  await checkInsideWindow(menu, win, "Group By's menu");
  await closePopup(menu);
});
