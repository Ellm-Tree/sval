/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */
/* import-globals-from sval_archive_helpers.js */

/**
 * Archive tab and Never archive in a tab's menu (archive controls spec §6):
 * Archive is named for what it takes, archives at once wherever the tabs
 * are, and lists them in Archived tabs, from where a grouped tab goes back
 * into its group. Never archive is checked only when every selected tab
 * carries the mark. Neither is offered on a group, on a selection holding
 * one, in an agent's Workspace or in a private window.
 */

const { SvalHistorySidebar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_archive_helpers.js",
  this
);

add_setup(async function the_archive_is_this_windows() {
  await forgetsItsEntries();
  await archiveFor({ engine: SvalPanel.engine, settings: SvalPanel.settings });
});

/**
 * `withFreshPanel`'s Workspace with a split of two tabs in the second group.
 *
 * @returns {Promise<object>} `withFreshPanel`'s result, `ids` with `split`
 *   and `panes` too.
 */
async function menuFixture() {
  // Firefox records the first split it shows, as its own tests clear.
  atTaskEnd(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  const split = crypto.randomUUID();
  const panes = [crypto.randomUUID(), crypto.randomUUID()];
  const fixture = await withFreshPanel({
    before: ({ engine, ids }) =>
      engine.mutate({
        kind: "batch",
        now: Date.now(),
        ops: [
          { kind: "addSplit", parent: ids.groupB, id: split },
          ...panes.map((id, i) => ({
            kind: "addTab",
            parent: split,
            id,
            name: `Pane ${i}`,
            url: `https://example.com/Pane${i}`,
          })),
        ],
      }),
  });
  Object.assign(fixture.ids, { split, panes });
  return fixture;
}

/**
 * Selects the rows `ids` and no other, as Accel-clicks on them do. The
 * first Accel-click also selects the tab on screen, which a last click
 * takes out again when it is not one of `ids`.
 *
 * @param {string[]} ids Two rows or more.
 */
function selectRows(ids) {
  const { selection } = SvalPanel;
  selection.clear();
  for (const id of ids) {
    selection.toggle(id);
  }
  for (const id of ids) {
    if (!selection.has(id)) {
      selection.toggle(id);
    }
  }
  for (const id of selection.around({ id: ids[0] }) ?? []) {
    if (!ids.includes(id)) {
      selection.toggle(id);
    }
  }
  Assert.deepEqual(
    [...(selection.around({ id: ids[0] }) ?? [])].sort(),
    [...ids].sort(),
    "the rows are selected"
  );
}

/**
 * What the row menu opened on `id` offers for archiving.
 *
 * @param {string} id A row.
 * @returns {Promise<object>} `{ archive, never, takes, checked }`: whether
 *   each entry shows, what Archive takes and whether Never archive is
 *   checked. The menu is closed again.
 */
async function archiveEntriesOn(id) {
  const menu = await openContextMenu(SvalPanel._rowElementFor(id));
  const archive = menuItem({ popup: menu }, "archive");
  const never = menuItem({ popup: menu }, "neverArchive");
  const offered = {
    archive: !archive.hidden,
    never: !never.hidden,
    takes: archive.hidden ? null : archive.dataset.takes,
    checked: never.hasAttribute("checked"),
  };
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the row menu hiding");
  return offered;
}

/**
 * @param {string} id A tab's node.
 * @returns {Promise<boolean|undefined>} whether it carries Never archive,
 *   in the tree and in the panel's copy of the tree the menu reads, or
 *   undefined while the two differ, until the panel's next redraw.
 */
async function neverArchived(id) {
  const marked = nodes => nodes[id]?.lifecycle?.never_archive === true;
  const inTree = marked((await SvalPanel.engine.tree()).nodes);
  return inTree === marked(SvalPanel.nodes) ? inTree : undefined;
}

add_task(async function archive_is_named_for_what_it_takes() {
  const { ids } = await menuFixture();

  Assert.deepEqual(
    await archiveEntriesOn(ids.tab1),
    { archive: true, never: true, takes: "tab", checked: false },
    "a tab in a group offers Archive tab and Never archive, clear"
  );
  Assert.equal(
    (await archiveEntriesOn(ids.loose)).takes,
    "tab",
    "and so does a loose tab"
  );
  Assert.equal(
    (await archiveEntriesOn(ids.panes[1])).takes,
    "split",
    "a pane offers Archive Split"
  );

  selectRows([ids.tab1, ids.tab4]);
  Assert.equal(
    (await archiveEntriesOn(ids.tab1)).takes,
    "tabs",
    "a selection of two tabs offers Archive tabs"
  );
  selectRows([ids.tab1, ids.panes[0]]);
  Assert.equal(
    (await archiveEntriesOn(ids.panes[0])).takes,
    "tabs",
    "and so does a tab with a split"
  );
  selectRows(ids.panes);
  Assert.equal(
    (await archiveEntriesOn(ids.panes[0])).takes,
    "split",
    "both panes of one split offer Archive Split"
  );

  selectRows([ids.tab4, ids.groupA]);
  Assert.deepEqual(
    await archiveEntriesOn(ids.tab4),
    { archive: false, never: false, takes: null, checked: false },
    "a selection holding a group offers neither"
  );
  SvalPanel.selection.clear();
  Assert.deepEqual(
    await archiveEntriesOn(ids.groupA),
    { archive: false, never: false, takes: null, checked: false },
    "nor does a group's own row"
  );
});

add_task(async function archive_tab_archives_a_grouped_tab_and_it_restores() {
  const { engine, ids } = await menuFixture();
  await chooseOnRow(ids.tab2, "archive");
  await within(SvalArchive.instance.whenIdle(), 10_000, "the archive idle");
  Assert.deepEqual(
    await childrenOf(engine, ids.groupA),
    [ids.tab1, ids.tab3],
    "the tab left its group at once"
  );
  await TestUtils.waitForCondition(
    () => !SvalPanel._rowElementFor(ids.tab2),
    "and its row is gone"
  );
  const entry = (await SvalArchive.instance.entries()).find(
    each => each.workspace === ids.workspace && each.title === "Two"
  );
  Assert.equal(entry?.group, ids.groupA, "its entry names its group");

  // The pass the Archive asks for writes the removal, and the window's tab
  // for it closes.
  await engine.sync(TREE_DOCUMENT, Date.now());
  await TestUtils.waitForCondition(
    () => !SvalPanel.observer.tabFor(ids.tab2),
    "the window's tab for it closes"
  );

  // "Open in <Workspace>" restores it into the Workspace it came from.
  SvalHistorySidebar.restoreToItsWorkspace(window, entry);
  await TestUtils.waitForCondition(
    async () => (await childrenOf(engine, ids.groupA)).length === 3,
    "a restore into its Workspace puts it back"
  );
  const children = await childrenOf(engine, ids.groupA);
  Assert.equal(children[0], ids.tab1, "into its group");
  Assert.equal(children[2], ids.tab3, "between its neighbours");
  Assert.equal(
    (await engine.tree()).nodes[children[1]].content.url,
    "https://example.com/Two",
    "with its page"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  expectOpened(gBrowser.selectedTab);
});

/**
 * Chooses Archive tab on the row of `id`, whose page in `tab` asks whether
 * to leave, and answers the page.
 *
 * @param {object} tab The tab of `id`.
 * @param {string} id
 * @param {number} button The answer, as `PromptTestUtils.handlePrompt`
 *   numbers the buttons: 0 leaves, 1 stays.
 */
async function archiveAndAnswerPage(tab, id, button) {
  const { PromptTestUtils } = ChromeUtils.importESModule(
    "resource://testing-common/PromptTestUtils.sys.mjs"
  );
  const asked = PromptTestUtils.waitForPrompt(tab.linkedBrowser, {
    modalType: Services.prompt.MODAL_TYPE_CONTENT,
    promptType: "confirmEx",
  });
  await chooseOnRow(id, "archive");
  const dialog = await within(asked, 10_000, "the page asks to stay");
  // The dialog is Firefox's own, whose buttons a headless window leaves
  // unfocusable to the accessibility API.
  AccessibilityUtils.setEnv({ focusableRule: false });
  await within(
    PromptTestUtils.handlePrompt(dialog, { buttonNumClick: button }),
    10_000,
    "the dialog closing once answered"
  );
  AccessibilityUtils.resetEnv();
  await within(SvalArchive.instance.whenIdle(), 10_000, "the archive idle");
}

add_task(async function archive_tab_asks_a_page_holding_unsaved_work_once() {
  const { engine } = await menuFixture();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE2),
    10_000,
    "a page opening"
  );
  await filedAt(tab);
  const id = SvalPanel.observer.nodeIdFor(tab);
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.onbeforeunload = event => event.preventDefault();
  });
  // The page has been used, so its handler may ask.
  await clickPage(tab.linkedBrowser);
  const archived = async () =>
    (await SvalArchive.instance.entries()).filter(each => each.url === PAGE2)
      .length;

  await archiveAndAnswerPage(tab, id, 1);
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  Assert.ok(id in (await nodes(engine)), "staying keeps the tab's node");
  Assert.ok(SvalPanel._rowFor(id), "and its row");
  Assert.ok(gBrowser.tabs.includes(tab), "and its page open");
  Assert.equal(await archived(), 0, "and archives nothing");

  let asks = 0;
  const count = () => asks++;
  window.addEventListener("DOMWillOpenModalDialog", count, true);
  const closed = BrowserTestUtils.waitForEvent(tab, "TabClose");
  await archiveAndAnswerPage(tab, id, 0);
  await within(closed, 10_000, "leaving closes the tab");
  await within(SvalPanel.refresh(), 10_000, "a redraw");
  window.removeEventListener("DOMWillOpenModalDialog", count, true);
  Assert.equal(asks, 1, "the page asked once");
  Assert.ok(!(id in (await nodes(engine))), "the tab left its Workspace");
  Assert.equal(await archived(), 1, "for the Archive");
});

add_task(async function archive_tabs_takes_a_selection_at_any_depth() {
  const { engine, ids } = await menuFixture();
  selectRows([ids.loose, ids.tab4, ids.panes[1]]);
  await chooseOnRow(ids.loose, "archive");
  await within(SvalArchive.instance.whenIdle(), 10_000, "the archive idle");
  const nodes = (await engine.tree()).nodes;
  Assert.deepEqual(
    [ids.loose, ids.tab4, ids.split, ...ids.panes].filter(id => id in nodes),
    [],
    "the loose tab, the grouped tab and the whole split left"
  );
  Assert.ok(ids.groupB in nodes, "their emptied group stays");
  Assert.deepEqual(
    [ids.tab1, ids.tab2, ids.tab3].filter(id => id in nodes),
    [ids.tab1, ids.tab2, ids.tab3],
    "and no tab outside the selection left"
  );
  Assert.deepEqual(
    (await SvalArchive.instance.entries())
      .filter(entry => entry.workspace === ids.workspace)
      .map(entry => entry.title)
      .sort(),
    ["Four", "Loose", "Pane 0", "Pane 1"],
    "each is in the Archive"
  );
});

add_task(async function never_archive_is_checked_only_when_all_carry_it() {
  const { ids } = await menuFixture();

  await chooseOnRow(ids.tab1, "neverArchive");
  await TestUtils.waitForCondition(
    async () => (await neverArchived(ids.tab1)) === true,
    "choosing it marks the tab"
  );
  Assert.ok(
    (await archiveEntriesOn(ids.tab1)).checked,
    "and it shows checked on that tab"
  );
  Assert.ok(
    !(await archiveEntriesOn(ids.tab2)).checked,
    "and clear on another"
  );

  selectRows([ids.tab1, ids.tab2]);
  Assert.ok(
    !(await archiveEntriesOn(ids.tab1)).checked,
    "a selection with one marked tab shows it clear"
  );
  await chooseOnRow(ids.tab1, "neverArchive");
  await TestUtils.waitForCondition(
    async () =>
      (await neverArchived(ids.tab1)) === true &&
      (await neverArchived(ids.tab2)) === true,
    "choosing it marks every selected tab"
  );
  Assert.ok(
    await neverArchived(ids.tab1),
    "the one already marked stays marked"
  );
  Assert.ok(
    (await archiveEntriesOn(ids.tab1)).checked,
    "an all-marked selection shows it checked"
  );
  await chooseOnRow(ids.tab1, "neverArchive");
  await TestUtils.waitForCondition(
    async () =>
      (await neverArchived(ids.tab1)) === false &&
      (await neverArchived(ids.tab2)) === false,
    "choosing it again clears every selected tab"
  );
  Assert.equal(await neverArchived(ids.tab2), false, "both");
  SvalPanel.selection.clear();

  Assert.equal(
    await neverArchived(ids.tab3),
    false,
    "a tab outside it is untouched"
  );
});

add_task(async function neither_is_offered_in_an_agents_workspace() {
  const agent = await SvalPanel.engine.mutate({
    kind: "addAgentWorkspace",
    name: "Helper",
    agentLabel: "Helper",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const tab = await SvalPanel.engine.mutate({
    kind: "addTab",
    parent: agent,
    name: "Agent's",
    url: "https://example.com/Agent",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(agent));
  const opening = BrowserTestUtils.waitForNewWindow();
  SvalPanelModel.handWorkspaceTo(OpenBrowserWindow(), agent, { agent: true });
  const win = await within(opening, 10_000, "the agent's window opening");
  expectWorkspaceTabs(win);
  await within(win.SvalPanel.started, 20_000, "its panel's startup");
  await within(win.SvalPanel.observer.settled(), 10_000, "its observer");
  await TestUtils.waitForCondition(
    () => win.SvalPanel._rowElementFor(tab),
    "the agent's tab has a row"
  );
  // The overlay holds every menu in the window while the agent controls
  // its workspace (`SvalAgentMarking`), so the user takes control first.
  const take = await TestUtils.waitForCondition(
    () =>
      BrowserTestUtils.isVisible(
        win.document.querySelector(".sval-agent-overlay .sval-agent-take")
      ) && win.document.querySelector(".sval-agent-overlay .sval-agent-take"),
    "the overlay offers Take control"
  );
  take.click();
  const menu = await rightClickOpens(
    win.SvalPanel._rowElementFor(tab),
    win.SvalPanel._els.contextMenu
  );
  Assert.ok(
    !menuItem({ popup: menu }, "close").hidden,
    "the menu is filled for the agent's tab"
  );
  Assert.ok(menuItem({ popup: menu }, "archive").hidden, "with no Archive tab");
  Assert.ok(
    menuItem({ popup: menu }, "neverArchive").hidden,
    "and no Never archive"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the menu hiding");
  await within(BrowserTestUtils.closeWindow(win), 10_000, "its closing");
});

add_task(async function neither_is_offered_in_a_private_window() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      win.gBrowser,
      "https://example.com/Private"
    ),
    10_000,
    "a private tab"
  );
  await within(win.SvalPanel.observer.settled(), 10_000, "its observer");
  const id = win.SvalPanel.observer.nodeIdFor(tab);
  await TestUtils.waitForCondition(
    () => win.SvalPanel._rowElementFor(id),
    "the private tab has a row"
  );
  const menu = await rightClickOpens(
    win.SvalPanel._rowElementFor(id),
    win.SvalPanel._els.contextMenu
  );
  Assert.ok(menuItem({ popup: menu }, "archive").hidden, "no Archive tab");
  Assert.ok(
    menuItem({ popup: menu }, "neverArchive").hidden,
    "and no Never archive"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the row menu hiding");
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the private window closing"
  );
});
