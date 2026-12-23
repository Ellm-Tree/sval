/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * History's Closed filter: the tabs the window closed in the scope's
 * Workspace, the latest first. A closed tab whose page held typed text
 * shows a mark, Drafts lists only those, and the
 * search finds the text. A click reopens the tab here. The row's menu
 * copies the text and deletes the closed tab. All marks a closed tab's
 * page, and its row reopens the tab. A private window has no filter.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { MENU_IDS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);

const { SvalFirefox } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFirefox.sys.mjs"
);

const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

const TYPED_PAGE = ROOT + "sval_typed_text.html";
const TYPED = "Dear Sam, the draft is attached.";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * A window of the task's own, closed when the task ends. All Workspaces
 * lists the tabs closed in any window, one that has closed too, so every
 * window's are forgotten first.
 *
 * @returns {Promise<Window>}
 */
async function closedTabsWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 15_000, "the window closing")
  );
  await within(win.SvalPanel.started, 40_000, "its panel's startup");
  for (const { closedId } of SessionStore.getClosedWindowData()) {
    SessionStore.forgetClosedWindowById(closedId);
  }
  for (const each of SessionStore.getWindows({ private: false })) {
    while (SessionStore.getClosedTabCountForWindow(each)) {
      SessionStore.forgetClosedTab(each, 0);
    }
  }
  return win;
}

/**
 * Opens `url` in `win`, types `text` into its page's text area if given,
 * and closes the tab once the session store holds the text.
 *
 * @param {Window} win
 * @param {string} url
 * @param {string} [text]
 */
async function openAndClose(win, url, text) {
  const before = SessionStore.getClosedTabCountForWindow(win);
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, url),
    10_000,
    "a tab opening"
  );
  if (text) {
    await SpecialPowers.spawn(tab.linkedBrowser, [text], typed => {
      const note = content.document.getElementById("note");
      note.focus();
      note.value = typed;
      note.dispatchEvent(new content.InputEvent("input", { bubbles: true }));
    });
    // The session store collects a page's fields on a timer, and a flush
    // collects them at once.
    await within(
      TabStateFlusher.flush(tab.linkedBrowser),
      10_000,
      "the session store collecting the page"
    );
    Assert.equal(
      JSON.parse(SessionStore.getTabState(tab)).formdata?.id?.note,
      text,
      "the session store holds the typed text"
    );
  }
  BrowserTestUtils.removeTab(tab);
  await TestUtils.waitForCondition(
    () => SessionStore.getClosedTabCountForWindow(win) === before + 1,
    "Firefox keeps the closed tab"
  );
}

/**
 * Shows History in `win` on Closed Tabs.
 *
 * @param {Window} win
 * @returns {Promise<Element>} the panel.
 */
async function showClosedTabs(win) {
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  const lists = panel.querySelector("#sval-history-lists");
  await choiceDrawn(lists);
  await clickIn(lists.querySelector('sval-choice-option[value="closed"]'));
  await TestUtils.waitForCondition(
    () => panel.list === "closed",
    "Closed Tabs shows"
  );
  return panel;
}

/**
 * @param {Element} panel
 * @returns {string[]} the addresses Closed Tabs lists, top to bottom.
 */
function listed(panel) {
  return panel.rows.map(row => row.url);
}

/**
 * Picks `value` of History's filter.
 *
 * @param {Element} panel
 * @param {string} value
 */
async function chooseFilter(panel, value) {
  const filter = panel.querySelector("#sval-history-lists");
  await choiceDrawn(filter);
  await clickIn(filter.querySelector(`sval-choice-option[value="${value}"]`));
  await TestUtils.waitForCondition(
    () => panel.list === value,
    `the filter ${value}`
  );
}

/**
 * The drawn row of the closed tab at `url`.
 *
 * @param {Element} panel
 * @param {string} url
 * @returns {Promise<Element>}
 */
async function closedRowAt(panel, url) {
  const row = await TestUtils.waitForCondition(
    () => panel.rows.find(each => each.url === url),
    `${url} listed`
  );
  return rowElement(panel, row.key, url);
}

/**
 * Opens the menu of the closed tab at `url`.
 *
 * @param {Element} panel
 * @param {string} url
 * @returns {Promise<Element>}
 */
async function closedRowMenu(panel, url) {
  const row = await closedRowAt(panel, url);
  await untilClickable(row, `${url}'s row`);
  return popupOpened(panel, "sval-history-row-menu", () => {
    for (const type of ["mousedown", "contextmenu"]) {
      EventUtils.synthesizeMouseAtCenter(
        row,
        { type, button: 2 },
        panel.documentGlobal
      );
    }
  });
}

/**
 * @param {Element} menu
 * @param {string} id
 * @returns {Element}
 */
function itemOf(menu, id) {
  return menu.querySelector(`[data-sval-menu-id="${id}"]`);
}

add_task(function typed_text_is_each_text_field_of_the_page_and_its_frames() {
  Assert.equal(SvalFirefox.typedTextOf(null), "", "no form data, no text");
  Assert.equal(
    SvalFirefox.typedTextOf({
      url: "https://example.com/",
      id: { subject: "Hello", agree: true, empty: "  ", size: 3 },
      xpath: { "/html/body/textarea": "Body text" },
      innerHTML: "<p>markup</p>",
      children: [
        null,
        { url: "https://example.org/", id: { reply: "From a frame" } },
      ],
    }),
    "Hello\n\nBody text\n\nFrom a frame",
    "strings alone, blank ones left out, frames after the page"
  );
});

add_task(async function closed_tabs_lists_this_workspaces_latest_first() {
  const win = await closedTabsWindow();
  const panelOf = win.SvalPanel;
  const home = SvalWindowWorkspace.of(win).id;
  const other = crypto.randomUUID();
  await panelOf.engine.mutate({
    kind: "addWorkspace",
    name: "Closed elsewhere",
    id: other,
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(other));
  // A tab of its own, so the switch to it opens no blank tab.
  await panelOf.engine.mutate({
    kind: "addTab",
    parent: other,
    name: "Kept",
    url: PAGE,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const show = async id => {
    await SvalWindowWorkspace.of(win).switchTo(id);
    await within(panelOf._observer.settled(), 10_000, "the panel settling");
  };
  await openAndClose(win, PAGE);
  await openAndClose(win, PAGE2);
  await show(other);
  await openAndClose(win, LINKS);
  await show(home);

  const panel = await showClosedTabs(win);
  await TestUtils.waitForCondition(
    () => listed(panel).length === 2,
    "this Workspace's closed tabs"
  );
  Assert.deepEqual(listed(panel), [PAGE2, PAGE], "the latest first");
  Assert.ok(
    panel.querySelector("#sval-history-group-by").hidden,
    "Closed has no Group By"
  );
  const scope = panel.querySelector("#sval-history-scope");
  await choiceDrawn(scope);
  await clickIn(scope.querySelector('sval-choice-option[value="all"]'));
  await TestUtils.waitForCondition(
    () => listed(panel).length === 3,
    "All Workspaces' closed tabs"
  );
  Assert.deepEqual(
    listed(panel),
    [LINKS, PAGE2, PAGE],
    "every Workspace's, the latest first"
  );
  const row = await closedRowAt(panel, PAGE2);
  Assert.equal(row.getAttribute("draggable"), "false", "a row is not dragged");
});

add_task(async function typed_text_shows_filters_and_is_found() {
  const win = await closedTabsWindow();
  await openAndClose(win, TYPED_PAGE, TYPED);
  await openAndClose(win, PAGE);
  const panel = await showClosedTabs(win);
  await TestUtils.waitForCondition(
    () => listed(panel).length === 2,
    "both closed tabs"
  );

  const typed = await closedRowAt(panel, TYPED_PAGE);
  Assert.ok(typed.hasAttribute("data-typed"), "the typed tab is marked");
  Assert.ok(
    typed.querySelector(".sval-history-typed-mark"),
    "with the typed text's mark"
  );
  const plain = await closedRowAt(panel, PAGE);
  Assert.ok(!plain.hasAttribute("data-typed"), "a tab with none is not");
  Assert.ok(
    !plain.querySelector(".sval-history-typed-mark"),
    "and shows no mark"
  );

  await chooseFilter(panel, "typed");
  await TestUtils.waitForCondition(() => listed(panel).length === 1, "Drafts");
  Assert.deepEqual(listed(panel), [TYPED_PAGE], "lists the typed tab alone");
  await chooseFilter(panel, "closed");

  await typeInto(panel.searchField, "the draft");
  await TestUtils.waitForCondition(
    () => panel.term === "the draft" && listed(panel).length === 1,
    "the search"
  );
  Assert.deepEqual(listed(panel), [TYPED_PAGE], "finds the typed text");
  await typeInto(panel.searchField, "nothing like it");
  await TestUtils.waitForCondition(
    () =>
      panel.querySelector("#sval-history-empty").dataset.empty === "matches",
    "a search with no match says so"
  );
});

add_task(async function a_filter_with_nothing_says_so() {
  const win = await closedTabsWindow();
  await openAndClose(win, PAGE);
  const panel = await showClosedTabs(win);
  await TestUtils.waitForCondition(
    () => listed(panel).length === 1,
    "the closed tab"
  );
  await chooseFilter(panel, "typed");
  await TestUtils.waitForCondition(
    () => panel.querySelector("#sval-history-empty").dataset.empty === "typed",
    "Drafts has nothing to list"
  );
  await chooseFilter(panel, "closed");
});

add_task(async function a_click_reopens_the_tab_here() {
  const win = await closedTabsWindow();
  await openAndClose(win, TYPED_PAGE, TYPED);
  const panel = await showClosedTabs(win);
  const row = await closedRowAt(panel, TYPED_PAGE);
  const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, TYPED_PAGE);
  await clickIn(row);
  const tab = await within(opened, 10_000, "the closed tab reopening");
  Assert.equal(win.gBrowser.selectedTab, tab, "in front");
  await TestUtils.waitForCondition(
    () => !listed(panel).includes(TYPED_PAGE),
    "and it leaves Closed Tabs"
  );
  BrowserTestUtils.removeTab(tab);
});

add_task(async function copy_text_and_delete_closed_tab() {
  const win = await closedTabsWindow();
  await openAndClose(win, TYPED_PAGE, TYPED);
  await openAndClose(win, PAGE);
  const panel = await showClosedTabs(win);

  let menu = await closedRowMenu(panel, PAGE);
  Assert.ok(
    itemOf(menu, MENU_IDS.copyText).hidden,
    "a tab with no typed text offers no Copy Typed Text"
  );
  await closePopup(menu);

  menu = await closedRowMenu(panel, TYPED_PAGE);
  await chooseMenuItem(
    itemOf(menu, MENU_IDS.copyText),
    menu,
    "Copy Typed Text"
  );
  await TestUtils.waitForCondition(
    () => SpecialPowers.getClipboardData("text/plain") === TYPED,
    "the typed text is copied"
  );

  menu = await closedRowMenu(panel, TYPED_PAGE);
  await chooseMenuItem(
    itemOf(menu, MENU_IDS.delete),
    menu,
    "Delete Closed Tab"
  );
  await TestUtils.waitForCondition(
    () => !listed(panel).includes(TYPED_PAGE),
    "the closed tab leaves the list"
  );
  Assert.ok(
    !SessionStore.getClosedTabDataForWindow(win).some(
      entry => entry.state.entries.at(-1)?.url === TYPED_PAGE
    ),
    "and Firefox's recently closed tabs"
  );
  Assert.deepEqual(listed(panel), [PAGE], "the other stays");
});

add_task(async function a_private_window_has_no_closed_tabs() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  await openAndClose(win, PAGE);
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  Assert.ok(!panel.querySelector("#sval-history-lists"), "no list switch");
  panel.showList("closed");
  Assert.equal(panel.list, "history", "and History alone");
});

add_task(async function all_marks_a_closed_page_and_reopens_its_tab() {
  const win = await closedTabsWindow();
  await openAndClose(win, PAGE2);
  const panel = await showHistory(win);
  atTaskEnd(() => hideHistory(win));
  await chooseFilter(panel, "history");
  const row = await TestUtils.waitForCondition(
    () =>
      [...panel.querySelectorAll(".sval-history-page")].find(
        el =>
          el.dataset.mark === "closed" &&
          panel.rows.find(each => each.key === el.dataset.key)?.url === PAGE2
      ),
    "the page's row is marked closed"
  );
  Assert.ok(row.querySelector(".sval-history-mark"), "and says so");
  const opened = BrowserTestUtils.waitForNewTab(win.gBrowser, PAGE2);
  await clickIn(row);
  const tab = await within(opened, 10_000, "the closed tab reopening");
  Assert.equal(win.gBrowser.selectedTab, tab, "in front");
  await TestUtils.waitForCondition(
    () => !panel.querySelector(`.sval-history-page[data-mark="closed"]`),
    "and the page is no longer marked"
  );
  BrowserTestUtils.removeTab(tab);
});
