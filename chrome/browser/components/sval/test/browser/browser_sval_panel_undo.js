/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * The panel's Undo message holds a delete back: closing several tabs or a
 * split, deleting a group and deleting a Workspace hide what went at once,
 * unload its tabs, and leave the document alone until the message goes. Undo shows
 * it all again; the message timing out, being dismissed, another delete, or
 * the window closing makes the delete.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

const { SvalFirefox } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFirefox.sys.mjs"
);
const { SPLIT, TAB } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { SvalTabs } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTabs.sys.mjs"
);
const { SvalSessionFile } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionFile.sys.mjs"
);

/**
 * @param {Window} [win]
 * @returns {Element|null} the message showing in `win`'s panel.
 */
function message(win = window) {
  return win.SvalPanel._els.undoRegion.querySelector(".sval-undo");
}

/**
 * Presses the message's Undo, as a click on it does, and waits for what it
 * brings back.
 *
 * @param {Function} back Answers whether Undo is done.
 */
async function pressUndo(back) {
  const undo = message()?.querySelector('[data-command="undo"]');
  Assert.ok(undo, "the message offers Undo");
  undo.click();
  Assert.ok(!message(), "the message goes");
  await TestUtils.waitForCondition(back, "Undo brings it back");
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
}

/**
 * Keeps each message `win`'s panel shows up for the rest of the task, as a
 * person does by resting the pointer on it (`_armUndo` pauses the message's
 * timer while it is hovered), and makes any delete still held back when the
 * task ends.
 *
 * @param {Window} [win]
 */
function messageLasts(win = window) {
  const region = win.SvalPanel._els.undoRegion;
  const hover = () => {
    const shown = region.querySelector(".sval-undo");
    if (shown) {
      EventUtils.synthesizeMouseAtCenter(shown, { type: "mousemove" }, win);
    }
  };
  const watch = new win.MutationObserver(hover);
  watch.observe(region, { childList: true });
  atTaskEnd(async () => {
    watch.disconnect();
    if (!win.closed) {
      pointerOffTheMessage(win);
      await within(
        win.SvalPanel.undo.commit(),
        10_000,
        "a delete still held back being made"
      );
    }
  });
}

/**
 * Moves the pointer onto the page, off the Undo message.
 *
 * @param {Window} [win]
 */
function pointerOffTheMessage(win = window) {
  EventUtils.synthesizeMouseAtCenter(
    win.gBrowser.selectedBrowser,
    { type: "mousemove" },
    win
  );
}

/**
 * Opens `count` tabs in this window's Workspace, each filed.
 *
 * @param {number} count
 * @returns {Promise<{tabs: object[], ids: string[]}>}
 */
async function openTabs(count) {
  const tabs = [];
  const ids = [];
  for (let i = 0; i < count; i++) {
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(gBrowser, `${PAGE2}?${i}`),
      10_000,
      "a page opening"
    );
    await filedAt(tab);
    tabs.push(tab);
    ids.push(SvalPanel.observer.nodeIdFor(tab));
  }
  return { tabs, ids };
}

/**
 * Closes the tab rows `ids` as one selection, through the row menu's Close.
 * Each is added as Accel-click adds it, which starts the selection from the
 * tab on screen, and that tab is taken out again when it is not one of them.
 *
 * @param {string[]} ids
 * @param {object} [panel] The window's `SvalPanel`.
 */
async function closeRows(ids, panel = SvalPanel) {
  const { selection } = panel;
  for (const id of ids) {
    if (!(selection.several && selection.has(id))) {
      selection.toggle(id);
    }
  }
  const viewed = selection.viewedId();
  if (!ids.includes(viewed) && selection.has(viewed)) {
    selection.toggle(viewed);
  }
  await within(
    panel.run("close", panel._rowFor(ids.at(-1))),
    10_000,
    "the close"
  );
}

/**
 * A group in this window's Workspace holding `tabs`.
 *
 * @param {object[]} tabs
 * @returns {Promise<string>} its id.
 */
async function aGroupOf(tabs) {
  const engine = SvalPanel.engine;
  const group = await engine.mutate({
    kind: "addGroup",
    parent: SvalWindowWorkspace.of(window).id,
    name: "Reading",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  for (const tab of tabs) {
    await engine.mutate({
      kind: "moveNode",
      id: SvalPanel.observer.nodeIdFor(tab),
      newParent: group,
      before: null,
      after: null,
      now: Date.now(),
    });
  }
  await SvalPanel.refresh();
  atTaskEnd(async () => {
    if ((await nodes(engine))[group]) {
      await engine.mutate({ kind: "removeKeepingChildren", id: group });
      await SvalPanel.refresh();
    }
  });
  return group;
}

/**
 * Chooses `command` in the menu of a split's pane.
 *
 * @param {string} id The pane's tab id.
 * @param {string} command
 */
async function chooseOnPane(id, command) {
  const pane = SvalPanel._els.tree.querySelector(
    `.sval-split-pane[data-node-id="${CSS.escape(id)}"]`
  );
  await activateMenuItem(await openContextMenu(pane), command);
}

/**
 * Deletes `group` through its row's "Delete group…", answering the question
 * with `button`, and waits for the Undo message that holds the delete back.
 *
 * @param {string} group
 * @param {string} button `"ok"` to delete its tabs with it, `"extra"` to
 *   move them out.
 */
async function deleteGroup(group, button) {
  const earlier = message();
  await chooseOnRow(group, "deleteGroup");
  await answerDialog({ button });
  await TestUtils.waitForCondition(
    () => message() && message() !== earlier,
    "the Undo message for the delete shows"
  );
}

/**
 * Deletes workspace `id` through its menu's "Delete Workspace…", accepting
 * the question, and waits for the Undo message that holds the delete back.
 *
 * @param {string} id
 */
async function deleteWorkspace(id) {
  const earlier = message();
  await chooseOnWorkspace(id, "deleteWorkspace");
  await answerDialog();
  await TestUtils.waitForCondition(
    () => message() && message() !== earlier,
    "the Undo message for the delete shows"
  );
}

/**
 * Asserts that each of `tabs` is held back: no row, hidden, not on screen,
 * and its node still in the document.
 *
 * @param {object[]} tabs
 * @param {string[]} ids
 */
async function assertHeldBack(tabs, ids) {
  const all = await nodes(SvalPanel.engine);
  for (const [i, tab] of tabs.entries()) {
    Assert.ok(!SvalPanel._rowFor(ids[i]), "its row went at once");
    Assert.ok(SvalFirefox.isHiddenForDelete(tab), "its tab is hidden");
    Assert.ok(!tab.selected, "and not on screen");
    Assert.ok(ids[i] in all, "the document still holds its node");
  }
}

/**
 * Asserts that each of `tabs` shows again with its row.
 *
 * @param {object[]} tabs
 * @param {string[]} ids
 */
function assertShownAgain(tabs, ids) {
  for (const [i, tab] of tabs.entries()) {
    Assert.ok(gBrowser.tabs.includes(tab), "its tab stayed in the window");
    Assert.ok(!tab.hidden, "and shows again");
    Assert.ok(SvalPanel._rowFor(ids[i]), "its row is back");
  }
}

add_task(async function closing_several_tabs_waits_on_the_message() {
  messageLasts();
  const { tabs, ids } = await openTabs(3);
  const [first, second, third] = ids;
  const before = SvalPanel._rows.map(row => row.id);
  const onScreen = gBrowser.selectedTab;

  await closeRows([first, second]);
  await assertHeldBack(tabs.slice(0, 2), [first, second]);
  Assert.ok(message(), "Undo is offered");
  Assert.equal(
    message().closest('[role="status"]'),
    SvalPanel._els.undoRegion,
    "in a status region a screen reader announces"
  );
  Assert.ok(SvalPanel._rowFor(third), "a tab not selected stays");

  await pressUndo(() => SvalPanel._rowFor(second));
  assertShownAgain(tabs.slice(0, 2), [first, second]);
  Assert.deepEqual(
    SvalPanel._rows.map(row => row.id),
    before,
    "every row is back in its place"
  );
  Assert.equal(gBrowser.selectedTab, onScreen, "the tab on screen stays");
});

add_task(async function a_hidden_tab_is_unloaded_and_its_audio_stops() {
  messageLasts();
  await SpecialPowers.pushPrefEnv({
    set: [["media.autoplay.site-permission-only.default", 1]],
  });
  const { tabs, ids } = await openTabs(2);
  const noisy = tabs[1];
  await SpecialPowers.spawn(noisy.linkedBrowser, [], async () => {
    const context = new content.AudioContext();
    const oscillator = context.createOscillator();
    oscillator.connect(context.destination);
    oscillator.start();
    await context.resume();
  });
  await TestUtils.waitForCondition(
    () => noisy.hasAttribute("soundplaying"),
    "the tab really is playing audio"
  );

  await closeRows(ids);
  Assert.ok(SvalFirefox.isLazy(noisy), "the tab holds no page");
  Assert.ok(!noisy.hasAttribute("soundplaying"), "and plays nothing");
  Assert.ok(SvalFirefox.isLazy(tabs[0]), "the other is unloaded too");
  await assertHeldBack(tabs, ids);

  Assert.notEqual(gBrowser.selectedTab, noisy, "another tab is on screen");
  await pressUndo(
    () => SvalPanel._rowFor(ids[1]) && gBrowser.selectedTab === noisy
  );
  assertShownAgain(tabs, ids);
  Assert.equal(gBrowser.selectedTab, noisy, "the tab on screen is again");
  await TestUtils.waitForCondition(
    () => !SvalFirefox.isLazy(noisy),
    "and loads its page again"
  );
});

/**
 * @param {Element} tree The panel's tree.
 * @param {string} id A row's node id.
 * @returns {boolean} whether the row lies wholly inside the tree's box.
 */
function rowInSight(tree, id) {
  const box = tree.getBoundingClientRect();
  const rect = SvalPanel._rowElementFor(id).getBoundingClientRect();
  return (
    (rect.top >= box.top || edgesMeet(rect.top, box.top)) &&
    (rect.bottom <= box.bottom || edgesMeet(rect.bottom, box.bottom))
  );
}

add_task(async function closing_several_tabs_never_scrolls_the_tree() {
  messageLasts();
  const tree = SvalPanel._els.tree;
  for (let i = 0; i < 40; i++) {
    BrowserTestUtils.addTab(gBrowser, `${PAGE2}?scroll${i}`, {
      createLazyBrowser: true,
    });
  }
  await TestUtils.waitForCondition(
    () =>
      gBrowser.tabs.every(tab =>
        SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(tab))
      ),
    "a row for every tab"
  );
  const first = gBrowser.tabs[0];
  const firstId = SvalPanel.observer.nodeIdFor(first);
  const closing = gBrowser.tabs.slice(-2);
  const ids = closing.map(tab => SvalPanel.observer.nodeIdFor(tab));
  // The tab seen before the closed one is the tab a close lands on.
  await selectTab(first);
  await selectTab(closing[1]);
  await TestUtils.waitForCondition(
    () => rowInSight(tree, ids[1]),
    "the tree scrolled to the last tab's row"
  );
  Assert.ok(!rowInSight(tree, firstId), "the first tab's row is out of sight");

  // Rows with no tab here can follow the tabs' rows, so the place is read.
  const place = SvalPanel._rows.findIndex(row => row.id === ids[0]);
  await closeRows(ids);
  await switchDone();
  await TestUtils.waitForCondition(
    () =>
      gBrowser.selectedTab === first &&
      !tree
        .getAnimations({ subtree: true })
        .some(each => each.playState === "running"),
    "the first tab on screen and the rows at rest"
  );
  const landing =
    SvalPanel._rows[Math.min(place, SvalPanel._rows.length - 1)].id;
  Assert.equal(
    document.activeElement,
    SvalPanel._rowElementFor(landing),
    "focus is on the row that took the closed rows' place"
  );
  Assert.ok(rowInSight(tree, firstId), "the tree shows the selected tab's row");
  Assert.ok(
    !rowInSight(tree, landing),
    "and did not scroll to the focused row"
  );
});

/**
 * The one task that waits out the message's own timer (`SvalPanelUndo.messageMs`).
 * The pointer is moved off the message first, since resting on it is what
 * holds the message up.
 */
add_task(async function the_delete_is_made_when_the_message_times_out() {
  const { tabs, ids } = await openTabs(2);
  pointerOffTheMessage();
  await closeRows(ids);
  Assert.ok(message(), "Undo is offered");
  await TestUtils.waitForCondition(
    () => !message(),
    "the message goes when its time is up",
    100,
    Math.ceil((2 * SvalPanel.undo.messageMs) / 100)
  );
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(SvalPanel.engine);
    return ids.every(id => !(id in all));
  }, "the document loses both nodes");
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !gBrowser.tabs.includes(tab)),
    "their tabs close"
  );
  const closed = SvalSessionStore.getClosedTabDataForWindow(window).slice(0, 2);
  Assert.ok(
    closed.every(entry => !entry.state.hidden),
    "each closed tab Firefox keeps comes back shown"
  );
});

add_task(async function dismissing_the_message_makes_the_delete() {
  messageLasts();
  const { ids } = await openTabs(2);
  await closeRows(ids);
  message().querySelector('[data-command="dismissUndo"]').click();
  Assert.ok(!message(), "the message goes");
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(SvalPanel.engine);
    return ids.every(id => !(id in all));
  }, "the document loses both nodes");
});

add_task(async function deleting_a_group_waits_and_undo_keeps_its_tabs() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  const group = await aGroupOf(tabs);

  await deleteGroup(group, "ok");
  Assert.ok(!SvalPanel._rowFor(group), "the group's row went");
  await assertHeldBack(tabs, ids);
  Assert.ok(group in (await nodes(SvalPanel.engine)), "the group stays");

  await pressUndo(() => SvalPanel._rowFor(ids[1]));
  Assert.ok(SvalPanel._rowFor(group), "the group's row is back");
  assertShownAgain(tabs, ids);
  const all = await nodes(SvalPanel.engine);
  for (const id of ids) {
    Assert.equal(all[id].placement.parent, group, "each tab is in the group");
  }
});

add_task(async function a_group_deleted_with_its_tabs_goes_on_commit() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  const group = await aGroupOf(tabs);
  await deleteGroup(group, "ok");
  await within(SvalPanel.undo.commit(), 10_000, "the commit");
  const all = await nodes(SvalPanel.engine);
  Assert.ok(!(group in all), "the group went");
  Assert.ok(
    ids.every(id => !(id in all)),
    "with its tabs"
  );
  Assert.ok(
    tabs.every(tab => !gBrowser.tabs.includes(tab)),
    "whose tabs closed"
  );
});

/**
 * Chooses `command` on `group`'s row, which keeps the group as a folder of
 * pins or favorites, and waits for the Undo message that holds it back. The
 * folder it makes is deleted when the task ends.
 *
 * @param {string} group
 * @param {string} command
 * @returns {Promise<object>} the Favorites store.
 */
async function keepGroup(group, command) {
  const { SvalFavoritesStore } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
  );
  const store = SvalFavoritesStore.readyInstance;
  const before = new Set(store.all().map(row => row.guid));
  atTaskEnd(async () => {
    for (const row of store.all()) {
      if (!before.has(row.guid) && store.get(row.guid)) {
        await store.delete(row.guid, { undoable: false });
      }
    }
  });
  const earlier = message();
  await chooseOnRow(group, command);
  await TestUtils.waitForCondition(
    () => message() && message() !== earlier,
    "the Undo message for the move shows"
  );
  return store;
}

/**
 * @param {object} store The Favorites store.
 * @param {string} parent A folder's guid.
 * @returns {object|undefined} the folder named "Reading" in `parent`.
 */
function readingIn(store, parent) {
  return store.children(parent).find(row => row.name === "Reading");
}

add_task(
  async function move_group_to_favorites_files_it_when_the_message_goes() {
    messageLasts();
    const { tabs, ids } = await openTabs(2);
    const group = await aGroupOf(tabs);
    const { FAVORITES_ROOT } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
    );

    const drawn = SvalPanel._rows
      .filter(row => ids.includes(row.id))
      .map(row => tabs[ids.indexOf(row.id)].linkedBrowser.currentURI.spec);
    const store = await keepGroup(group, "moveGroupToFavorites");
    await assertHeldBack(tabs, ids);
    const folder = readingIn(store, FAVORITES_ROOT);
    Assert.ok(
      folder,
      "Favorites ends with a folder named for the group while the message shows"
    );
    Assert.deepEqual(
      store.children(folder.guid).map(row => row.url),
      drawn,
      "holding a favorite for each tab, in the order the group drew them"
    );

    await within(SvalPanel.undo.commit(), 10_000, "the commit");
    Assert.ok(store.get(folder.guid), "the folder stays once the message goes");
    const all = await nodes(SvalPanel.engine);
    Assert.ok(!(group in all), "the group left the Workspace");
    Assert.ok(
      tabs.every(tab => !gBrowser.tabs.includes(tab)),
      "and its tabs closed"
    );
  }
);

add_task(async function undo_keeps_the_group_and_takes_the_folder_back() {
  messageLasts();
  const { tabs, ids } = await openTabs(1);
  const group = await aGroupOf(tabs);
  const { FAVORITES_ROOT } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
  );

  const store = await keepGroup(group, "moveGroupToFavorites");
  Assert.ok(readingIn(store, FAVORITES_ROOT), "Favorites holds the folder");
  await pressUndo(() => SvalPanel._rowFor(group));
  assertShownAgain(tabs, ids);
  await TestUtils.waitForCondition(
    () => !readingIn(store, FAVORITES_ROOT),
    "Undo takes the folder out of Favorites"
  );
});

add_task(async function pin_to_this_workspace_pins_the_group_as_a_folder() {
  messageLasts();
  const { tabs } = await openTabs(1);
  const group = await aGroupOf(tabs);
  const { PINS_ROOT } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
  );

  const store = await keepGroup(group, "pinHere");
  const folder = readingIn(store, PINS_ROOT);
  Assert.ok(folder, "the pins row holds a folder named for the group");
  Assert.deepEqual(
    store.pinScopeOf(folder.guid),
    [SvalWindowWorkspace.of(window).id],
    "limited to this Workspace"
  );
  Assert.deepEqual(
    store.children(folder.guid).map(row => row.url),
    [`${PAGE2}?0`],
    "with a pin for the tab"
  );
});

/**
 * Starts deleting `group` with its tabs, where the page in `tab` asks whether
 * to leave, and answers the page.
 *
 * @param {string} group
 * @param {Element} tab A tab in `group` whose page asks to stay.
 * @param {number} button The answer, as `PromptTestUtils.handlePrompt`
 *   numbers the buttons: 0 leaves, 1 stays.
 */
async function deleteGroupAndAnswerPage(group, tab, button) {
  const { PromptTestUtils } = ChromeUtils.importESModule(
    "resource://testing-common/PromptTestUtils.sys.mjs"
  );
  const asked = PromptTestUtils.waitForPrompt(tab.linkedBrowser, {
    modalType: Services.prompt.MODAL_TYPE_CONTENT,
    promptType: "confirmEx",
  });
  await chooseOnRow(group, "deleteGroup");
  await answerDialog({ button: "ok" });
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
}

add_task(async function a_page_asking_to_stay_is_asked_before_its_group_goes() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  const group = await aGroupOf(tabs);
  const asking = tabs[1];
  await SpecialPowers.spawn(asking.linkedBrowser, [], () => {
    content.onbeforeunload = event => event.preventDefault();
  });
  // The page has been used, so its handler may ask.
  await clickPage(asking.linkedBrowser);

  await deleteGroupAndAnswerPage(group, asking, 1);
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  Assert.ok(!message(), "staying on the page deletes nothing");
  Assert.ok(SvalPanel._rowFor(group), "the group keeps its row");
  assertShownAgain(tabs, ids);
  const kept = await nodes(SvalPanel.engine);
  Assert.ok(
    [group, ...ids].every(id => id in kept),
    "and the document holds the group and its tabs"
  );
  await within(SvalPanel.refresh(), 10_000, "a redraw");
  Assert.ok(gBrowser.tabs.includes(asking), "a redraw leaves the page open");

  await deleteGroupAndAnswerPage(group, asking, 0);
  await TestUtils.waitForCondition(
    () => message(),
    "leaving the page shows the Undo message for the delete"
  );
  Assert.ok(!SvalPanel._rowFor(group), "the group's row went");
  await assertHeldBack(tabs, ids);

  await pressUndo(() => SvalPanel._rowFor(ids[1]));
  Assert.ok(SvalPanel._rowFor(group), "Undo brings the group's row back");
  assertShownAgain(tabs, ids);

  // A page still loaded would ask again when the task's tabs close.
  if (asking.linkedPanel) {
    await SpecialPowers.spawn(asking.linkedBrowser, [], () => {
      content.onbeforeunload = null;
    });
  }
});

/**
 * Undo can select a deleted tab again while the unload behind the Undo
 * message is asking the tab's page (`SvalFirefox.unloadForDelete`): the
 * page's process answers across the event loop, and the tab then on screen
 * keeps its page.
 */
add_task(async function a_tab_selected_while_its_page_is_asked_stays_loaded() {
  const { tabs } = await openTabs(2);
  const [behind] = tabs;
  // A page with a handler is one whose process is asked.
  await SpecialPowers.spawn(behind.linkedBrowser, [], () => {
    content.addEventListener("beforeunload", () => {});
  });
  Assert.ok(!behind.selected && behind.linkedPanel, "the tab is behind");

  // Runs once the unload is waiting for the page's answer.
  let switched;
  Services.tm.dispatchToMainThread(() => (switched = selectTab(behind)));
  const unloaded = gBrowser.discardBrowser(behind, true);
  Assert.ok(behind.selected, "the tab came to the front while it was asked");
  Assert.ok(!unloaded, "so it was not unloaded");
  Assert.ok(
    gBrowser.selectedBrowser?.frameLoader,
    "and the tab on screen holds its page"
  );
  await switched;
});

add_task(async function a_group_whose_tabs_move_out_shows_them_meanwhile() {
  messageLasts();
  const { tabs, ids } = await openTabs(3);
  const group = await aGroupOf(tabs.slice(0, 2));
  const other = await aGroupOf([]);
  await deleteGroup(group, "extra");
  Assert.ok(!SvalPanel._rowFor(group), "the group's row went");
  const menu = await openContextMenu(SvalPanel._rowElementFor(ids[2]));
  const offered = Array.from(
    menuItem({ popup: menu }, "moveToGroup").menupopup.children,
    entry => entry.getAttribute("data-sval-menu-id")
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the row menu closing");
  Assert.ok(
    !offered.includes(`moveParent:${group}`),
    "Move to Group leaves it out"
  );
  Assert.ok(
    offered.includes(`moveParent:${other}`),
    "and offers the group that stays"
  );
  for (const [i, tab] of tabs.slice(0, 2).entries()) {
    Assert.ok(SvalPanel._rowFor(ids[i]), "its tab's row shows");
    Assert.ok(!tab.hidden, "and its tab");
  }
  Assert.equal(
    (await nodes(SvalPanel.engine))[ids[0]].placement.parent,
    group,
    "the document keeps the tab in the group"
  );

  await within(SvalPanel.undo.commit(), 10_000, "the commit");
  const all = await nodes(SvalPanel.engine);
  Assert.ok(!(group in all), "the group went");
  Assert.equal(
    all[ids[0]].placement.parent,
    SvalWindowWorkspace.of(window).id,
    "and its tabs moved out"
  );
});

/**
 * A second Workspace, removed when the task ends.
 *
 * @returns {Promise<string>} its id.
 */
async function anotherWorkspace() {
  const engine = SvalPanel.engine;
  const id = crypto.randomUUID();
  await engine.mutate({
    kind: "batch",
    ops: [
      { kind: "addWorkspace", name: "Home", id },
      {
        kind: "addTab",
        parent: id,
        name: "Kept",
        url: PAGE2,
        id: crypto.randomUUID(),
      },
    ],
    now: Date.now(),
  });
  await SvalPanel.refresh();
  atTaskEnd(async () => {
    if ((await nodes(engine))[id]) {
      await removeWorkspace(id);
    }
  });
  return id;
}

add_task(async function a_workspace_waits_on_the_message_then_goes() {
  messageLasts();
  const other = await anotherWorkspace();

  await deleteWorkspace(other);
  Assert.ok(!(other in SvalPanel.nodes), "the panel leaves it out");
  Assert.ok(
    other in (await nodes(SvalPanel.engine)),
    "the document still holds it"
  );
  Assert.ok(message(), "Undo is offered");

  await pressUndo(() => other in SvalPanel.nodes);
  Assert.ok(other in SvalPanel.nodes, "Undo brings it back");

  await deleteWorkspace(other);
  await within(SvalPanel.undo.commit(), 10_000, "the commit");
  Assert.ok(
    !(other in (await nodes(SvalPanel.engine))),
    "the commit deletes it"
  );
});

add_task(async function the_workspace_on_screen_is_left_and_shown_on_undo() {
  messageLasts();
  expectWorkspaceTabs();
  const shown = SvalWindowWorkspace.of(window).id;
  const other = await anotherWorkspace();

  await deleteWorkspace(shown);
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    other,
    "the window shows the Workspace that is left"
  );
  Assert.ok(
    shown in (await nodes(SvalPanel.engine)),
    "the document still holds the one deleted"
  );

  await pressUndo(() => SvalWindowWorkspace.of(window).id === shown);
});

add_task(async function a_second_delete_makes_the_first() {
  messageLasts();
  const { tabs, ids } = await openTabs(4);
  const group = await aGroupOf(tabs.slice(2));

  await closeRows(ids.slice(0, 2));
  await deleteGroup(group, "ok");
  Assert.equal(
    SvalPanel._els.undoRegion.querySelectorAll(".sval-undo").length,
    1,
    "one message shows"
  );
  let all = await nodes(SvalPanel.engine);
  Assert.ok(
    ids.slice(0, 2).every(id => !(id in all)),
    "the tabs closed first are deleted"
  );
  Assert.ok(group in all, "the group waits");

  await pressUndo(() => SvalPanel._rowFor(group));
  all = await nodes(SvalPanel.engine);
  Assert.ok(SvalPanel._rowFor(group), "Undo takes back the group's delete");
  Assert.ok(
    ids.slice(0, 2).every(id => !(id in all)),
    "and leaves the tabs closed"
  );
});

add_task(async function closing_the_window_makes_the_delete() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening"
  );
  const panel = win.SvalPanel;
  await TestUtils.waitForCondition(
    () => panel._observer && SvalWindowWorkspace.of(win).id,
    "the window's panel starts"
  );
  messageLasts(win);
  const tabs = [];
  for (let i = 0; i < 2; i++) {
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(win.gBrowser, `${PAGE2}?w${i}`),
      10_000,
      "a page opening"
    );
    await within(panel._observer.settled(), 10_000, "the observer settling");
    tabs.push(tab);
  }
  const ids = tabs.map(tab => panel._observer.nodeIdFor(tab));
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(panel._engine);
    return ids.every(id => id && all[id]);
  }, "both tabs are filed");
  await closeRows(ids, panel);
  Assert.ok(message(win), "Undo is offered");

  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  // The shutdown blocker waits for these.
  await within(
    panel._engine.closedWindowsFlushed(),
    10_000,
    "the closed window's last writes"
  );
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(SvalPanel.engine);
    return ids.every(id => !(id in all));
  }, "the document loses both nodes");
  const kept = SvalSessionStore.getClosedWindowData().flatMap(
    data => data.tabs ?? []
  );
  Assert.ok(
    kept.every(entry => !entry.hidden),
    "the closed window keeps no hidden tab"
  );
});

/**
 * Closes every tab row of this window's Workspace, which leaves the window
 * a home tab, and answers it.
 *
 * @returns {Promise<{home: object, before: object}>}
 */
async function closeEveryTab() {
  const before = gBrowser.selectedTab;
  const ids = SvalPanel._rows
    .filter(row => row.kind === TAB)
    .map(row => row.id);
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  await closeRows(ids);
  const { target: home } = await within(opened, 10_000, "a home tab opening");
  expectOpened(home);
  Assert.equal(gBrowser.selectedTab, home, "the home tab is on screen");
  return { home, before };
}

add_task(async function undo_closes_an_unused_home_tab() {
  messageLasts();
  await openTabs(1);
  const { home, before } = await closeEveryTab();
  await pressUndo(() => !gBrowser.tabs.includes(home));
  Assert.equal(gBrowser.selectedTab, before, "the tab on screen is again");
});

add_task(async function undo_keeps_a_home_tab_that_was_used() {
  messageLasts();
  await openTabs(1);
  const { home, before } = await closeEveryTab();
  BrowserTestUtils.startLoadingURIString(home.linkedBrowser, PAGE);
  await within(
    BrowserTestUtils.browserLoaded(home.linkedBrowser, false, PAGE),
    10_000,
    "the home tab loading a page"
  );
  await pressUndo(() => gBrowser.selectedTab === before);
  Assert.ok(gBrowser.tabs.includes(home), "the used home tab stays");
});

// The home tab the delete opens is filed while the delete waits, and the
// selection still names the group's tab, where a new tab would otherwise go.
add_task(async function deleting_the_only_group_leaves_the_home_tab_a_row() {
  messageLasts();
  const inGroup = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:newtab", false),
    10_000,
    "a home page opening"
  );
  await filedAt(inGroup);
  const id = SvalPanel.observer.nodeIdFor(inGroup);
  const group = await aGroupOf(
    SvalPanel._rows
      .filter(row => row.kind === TAB)
      .map(row => SvalPanel.observer.tabFor(row.id))
      .filter(Boolean)
  );
  await SvalPanel.selection.select(id);
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  await deleteGroup(group, "ok");
  const { target: home } = await within(opened, 10_000, "a home tab opening");
  expectOpened(home);
  const { parent } = await filedAt(home);
  Assert.equal(gBrowser.selectedTab, home, "while Undo waits, the home tab");
  Assert.equal(
    parent,
    SvalWindowWorkspace.of(window).id,
    "sits in the Workspace itself"
  );
  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(SvalPanel.observer.nodeIdFor(home)),
    "the panel draws its row"
  );

  pointerOffTheMessage();
  await within(SvalPanel.undo.commit(), 10_000, "the commit");
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const all = await nodes(SvalPanel.engine);
  Assert.ok(!(group in all), "the group went");
  Assert.ok(!gBrowser.tabs.includes(inGroup), "with its tab");
  Assert.equal(gBrowser.selectedTab, home, "the home tab stays on screen");
  const homeId = SvalPanel.observer.nodeIdFor(home);
  Assert.ok(homeId in all, "with a node");
  Assert.ok(SvalPanel._rowFor(homeId), "and a row");
});

add_task(async function escape_dismisses_the_message() {
  messageLasts();
  const { ids } = await openTabs(2);
  await closeRows(ids);
  Assert.ok(message(), "Undo is offered");
  SvalPanel._focusRow(SvalPanel._rows[0].id);
  EventUtils.synthesizeKey("KEY_Escape", {}, window);
  Assert.ok(!message(), "Escape in the tree takes it away");
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(SvalPanel.engine);
    return ids.every(id => !(id in all));
  }, "and the delete is made");
});

add_task(async function a_quit_makes_the_delete() {
  messageLasts();
  await SpecialPowers.pushPrefEnv({ set: [["browser.warnOnQuit", false]] });
  const { tabs, ids } = await openTabs(2);
  await closeRows(ids);

  // As Mozilla's quit tests ask (`browser_quit_close_current_tab.js`):
  // `canQuitApplication` raises `quit-application-requested` and quits
  // nothing itself.
  Assert.ok(canQuitApplication(undefined, "shortcut"), "nothing held the quit");
  Assert.ok(
    tabs.every(tab => !gBrowser.tabs.includes(tab)),
    "the hidden tabs close at once"
  );
  Assert.ok(!message(), "and the message goes");
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(SvalPanel.engine);
    return ids.every(id => !(id in all));
  }, "the document loses both nodes");
  await SvalSessionStore.saveForTests();
  const { state } = await SvalSessionFile.read();
  Assert.ok(
    !ids.some(id => id in state.pages),
    "the session keeps the page of neither deleted tab"
  );
});

add_task(async function a_restored_hide_no_delete_holds_shows_again() {
  const { tabs } = await openTabs(2);
  const [tab] = tabs;
  // The session store's record of a tab whose window closed while its
  // delete waited on the message, a delete that was never made.
  const state = JSON.parse(SvalSessionStore.getTabState(tab));
  state.hidden = true;
  state.extData = { ...state.extData, hiddenBy: "sval-pending-delete" };
  SvalSessionStore.setTabState(tab, JSON.stringify(state));
  Assert.ok(SvalFirefox.isHiddenForDelete(tab), "the tab comes back hidden");

  await within(SvalPanel.refresh(), 10_000, "a redraw");
  Assert.ok(!tab.hidden, "the next redraw shows it");
});

add_task(async function undo_shows_a_workspace_again_in_the_window_it_left() {
  messageLasts();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening"
  );
  const panel = win.SvalPanel;
  await TestUtils.waitForCondition(
    () => panel._observer && SvalWindowWorkspace.of(win).id,
    "the window's panel starts"
  );
  const shown = SvalWindowWorkspace.of(win).id;
  // Somewhere for the other window to go while its Workspace is held back.
  await anotherWorkspace();
  await deleteWorkspace(shown);
  await TestUtils.waitForCondition(
    () => SvalWindowWorkspace.of(win).id !== shown,
    "the other window leaves it"
  );

  await pressUndo(() => SvalWindowWorkspace.of(win).id === shown);
  // The switch names its workspace before it redraws and fades in. Closing
  // the window before then leaves the switch unfinished, and the redraw's
  // queued `takeKeptTabs` then trips `SvalSerialQueue`'s re-entry check.
  await within(
    SvalWindowWorkspace.of(win).switchesSettled(),
    10_000,
    "the workspace switch"
  );
  Assert.ok(!win.closed, "the other window stays open");
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
});

/**
 * @param {object} tab
 * @returns {object[]} the tabs of the window's split holding `tab`, or none.
 */
function splitOf(tab) {
  return (
    gBrowser.splitViews.find(split => split.tabs.includes(tab))?.tabs ?? []
  );
}

add_task(async function one_pane_of_a_split_waits_on_the_message() {
  messageLasts();
  // Firefox records the first split it shows, as its own tests clear.
  atTaskEnd(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  const { tabs, ids } = await openTabs(3);
  gBrowser.addTabSplitView([tabs[0], tabs[1]]);
  let split;
  await TestUtils.waitForCondition(async () => {
    await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
    const all = await nodes(SvalPanel.engine);
    split = all[ids[0]]?.placement.parent;
    return all[split]?.kind === SPLIT && all[ids[1]].placement.parent === split;
  }, "the tree holds the split");

  await closeRows([ids[0], ids[2]]);
  await assertHeldBack([tabs[0], tabs[2]], [ids[0], ids[2]]);
  Assert.ok(SvalPanel._rowFor(ids[1]), "the other pane has a row");
  await TestUtils.waitForCondition(
    () => splitOf(tabs[1]).length < 2,
    "and shows alone"
  );
  Assert.equal(
    (await nodes(SvalPanel.engine))[ids[1]].placement.parent,
    split,
    "the document keeps the split"
  );

  await pressUndo(() => splitOf(tabs[0]).includes(tabs[1]) && !tabs[0].hidden);
  Assert.ok(SvalPanel._rowFor(split), "the split's row is back");

  await closeRows([ids[0], ids[2]]);
  await within(SvalPanel.undo.commit(), 10_000, "the commit");
  const all = await nodes(SvalPanel.engine);
  Assert.ok(!(ids[0] in all), "the pane is deleted");
  Assert.ok(!(split in all), "with the split it left one page in");
  Assert.equal(
    all[ids[1]].placement.parent,
    SvalWindowWorkspace.of(window).id,
    "the other is an ordinary tab"
  );
  Assert.less(splitOf(tabs[1]).length, 2, "shown alone");
});

/**
 * A group holding a split of two tabs, named and with widths of its own, so
 * a split rebuilt from its pages alone would differ from it.
 *
 * @returns {Promise<object>} `{ tabs, ids, split, group, before }`, `before`
 *   being the split's node as the document holds it.
 */
async function aSplitInAGroup() {
  // Firefox records the first split it shows, as its own tests clear.
  atTaskEnd(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  const { tabs, ids } = await openTabs(2);
  const group = await aGroupOf(tabs);
  const split = crypto.randomUUID();
  const ops = [
    { kind: "addSplit", parent: group, id: split, before: null, after: null },
    ...ids.map((id, index) => ({
      kind: "moveNode",
      id,
      newParent: split,
      before: ids[index - 1] ?? null,
      after: null,
    })),
    {
      kind: "setContent",
      id: split,
      name: "Research",
      shares: [30, 70],
    },
  ];
  await SvalPanel.engine.mutate({ kind: "batch", ops, now: Date.now() });
  await SvalPanel.refresh();
  await TestUtils.waitForCondition(
    () => splitOf(tabs[0]).includes(tabs[1]),
    "the window shows the split"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const before = (await nodes(SvalPanel.engine))[split];
  Assert.equal(before.content.name, "Research", "the split has a name");
  return { tabs, ids, split, group, before };
}

/**
 * Asserts that a split of {@link aSplitInAGroup} is back whole.
 *
 * @param {object} made What it answered.
 */
async function assertSplitIsBack(made) {
  const { tabs, ids, split, group, before } = made;
  await TestUtils.waitForCondition(
    () =>
      SvalPanel._rowFor(split) &&
      !tabs[0].hidden &&
      splitOf(tabs[0]).includes(tabs[1]),
    "the split shows again"
  );
  const all = await nodes(SvalPanel.engine);
  Assert.deepEqual(all[split], before, "with its name and widths");
  Assert.equal(all[split].placement.parent, group, "in its group");
  for (const id of ids) {
    Assert.equal(all[id].placement.parent, split, "with each page in it");
  }
}

add_task(async function close_all_on_a_split_waits_on_the_message() {
  messageLasts();
  const made = await aSplitInAGroup();
  const { tabs, ids, split } = made;

  await chooseOnPane(ids[0], "closeSplit");
  await TestUtils.waitForCondition(() => message(), "Undo is offered");
  await assertHeldBack(tabs, ids);
  Assert.ok(!SvalPanel._rowFor(split), "the split's row went too");
  await pressUndo(() => SvalPanel._rowFor(split));
  await assertSplitIsBack(made);

  await chooseOnPane(ids[0], "closeSplit");
  await TestUtils.waitForCondition(() => message(), "Undo is offered again");
  await within(SvalPanel.undo.commit(), 10_000, "the commit");
  const all = await nodes(SvalPanel.engine);
  Assert.ok(
    [split, ...ids].every(id => !(id in all)),
    "once the message goes, the split and its pages are deleted"
  );
  await TestUtils.waitForCondition(
    () => tabs.every(tab => !tab.isConnected),
    "and its tabs are closed"
  );
});

add_task(async function the_headers_close_all_waits_on_the_message() {
  messageLasts();
  const made = await aSplitInAGroup();
  await selectTab(made.tabs[0]);
  document.getElementById("splitViewCmd_closeTabs").doCommand();
  await TestUtils.waitForCondition(() => message(), "Undo is offered");
  await assertHeldBack(made.tabs, made.ids);
  await pressUndo(() => SvalPanel._rowFor(made.split));
  await assertSplitIsBack(made);
});

add_task(async function reopen_last_closed_tab_undoes_a_close_held_back() {
  messageLasts();
  const { tabs: earlier } = await openTabs(1);
  BrowserTestUtils.removeTab(earlier[0]);
  const made = await aSplitInAGroup();
  const [other] = (await openTabs(1)).ids;

  await chooseOnPane(made.ids[0], "closeSplit");
  await TestUtils.waitForCondition(() => message(), "Undo is offered");
  const open = gBrowser.tabs.length;
  await chooseOnRow(other, "reopenTab");
  await assertSplitIsBack(made);
  Assert.ok(!message(), "the message goes");
  Assert.equal(gBrowser.tabs.length, open, "no tab closed earlier reopens");

  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  await chooseOnRow(other, "reopenTab");
  const { target: reopened } = await within(
    opened,
    10_000,
    "the tab closed last reopening, with no close held back"
  );
  expectOpened(reopened);
  await filedAt(reopened);
});

add_task(async function the_undo_key_undoes_with_focus_in_the_panel() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  await closeRows(ids);
  SvalPanel._focusRow(SvalPanel._rows[0].id);
  EventUtils.synthesizeKey("z", { accelKey: true }, window);
  Assert.ok(!message(), "the message goes");
  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(ids[1]),
    "the undo key brings the rows back"
  );
  assertShownAgain(tabs, ids);
});

/**
 * The message names the undo key on its Undo button, and holds its text, Undo
 * and Dismiss on one line, over the top of the page and centred on it.
 */
add_task(async function the_message_lays_out_its_parts() {
  messageLasts();
  const { ids } = await openTabs(2);
  await closeRows(ids);
  const el = message();
  const key = el.querySelector(".sval-undo-key");
  Assert.equal(
    key?.textContent,
    ShortcutUtils.prettifyShortcut(document.getElementById("key_undo")),
    "Undo names the undo key as the menus do"
  );
  Assert.ok(
    el.querySelector(".sval-undo-button").getAttribute("aria-keyshortcuts"),
    "and tells a screen reader"
  );
  await Promise.all(
    el.getAnimations().map(animation => animation.finished.catch(() => {}))
  );
  const rectOf = selector => el.querySelector(selector).getBoundingClientRect();
  const text = rectOf(".sval-undo-text");
  const undo = rectOf(".sval-undo-button");
  const dismiss = rectOf(".sval-undo-dismiss");
  const middle = rect => rect.top + rect.height / 2;
  Assert.greaterOrEqual(undo.left, text.right, "Undo follows the text");
  Assert.greaterOrEqual(dismiss.left, undo.right, "Dismiss ends the line");
  sameLength(middle(undo), middle(text), "Undo is on the text's line");
  sameLength(middle(dismiss), middle(text), "and so is Dismiss");
  const box = el.getBoundingClientRect();
  const page = document
    .getElementById("tabbrowser-tabbox")
    .getBoundingClientRect();
  sameLength(
    box.left + box.width / 2,
    page.left + page.width / 2,
    "the message is centred on the page"
  );
  Assert.greater(box.top, page.top, "inside its top");
  Assert.less(box.bottom, middle(page), "in its upper half");
});

/** A click on each of the message's buttons reaches it over the page. */
add_task(async function the_message_takes_clicks_over_the_page() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  await closeRows(ids);
  await clickOn(message().querySelector(".sval-undo-button"), "Undo");
  Assert.ok(!message(), "Undo takes the message away");
  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(ids[1]),
    "Undo brings the rows back"
  );
  assertShownAgain(tabs, ids);

  await closeRows(ids);
  await clickOn(message().querySelector(".sval-undo-dismiss"), "Dismiss");
  Assert.ok(!message(), "Dismiss takes the message away");
  await TestUtils.waitForCondition(
    () => !SvalPanel._els.undoRegion.childElementCount,
    "and it has shrunk out of sight"
  );
  await TestUtils.waitForCondition(async () => {
    const all = await nodes(SvalPanel.engine);
    return ids.every(id => !(id in all));
  }, "and the tabs are deleted");
});

/**
 * A delete that moves off the tab on screen starts a tab switch, which can
 * end after the delete and give the page focus. The panel keeps it, so the
 * undo key reaches the message each time.
 */
add_task(async function the_undo_key_undoes_each_delete_in_turn() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  const group = await aGroupOf(tabs);
  for (const round of ["first", "second"]) {
    Assert.ok(tabs.includes(gBrowser.selectedTab), "a tab of the group shows");
    gBrowser.selectedBrowser.focus();
    await deleteGroup(group, "ok");
    Assert.ok(!tabs.includes(gBrowser.selectedTab), "another tab shows");
    await switchDone(window);
    await TestUtils.waitForCondition(
      () => SvalPanel._els.tree.contains(document.activeElement),
      `the panel has the focus once the tab switch ends, the ${round} time`
    );
    await keyOn(window, "z", `the undo key, the ${round} time`, {
      accelKey: true,
    });
    Assert.ok(!message(), `the ${round} message goes`);
    await TestUtils.waitForCondition(
      () => SvalPanel._rowFor(group),
      `the undo key brings the group back the ${round} time`
    );
    assertShownAgain(tabs, ids);
  }
});

/**
 * With a page holding focus, as it does after a person clicks in the panel,
 * the page answers the undo key first. A page that does nothing with it
 * leaves it to the message.
 */
add_task(async function the_undo_key_undoes_with_focus_in_a_page() {
  messageLasts();
  const { tabs, ids } = await openTabs(3);
  await closeRows(ids.slice(0, 2));
  gBrowser.selectedBrowser.focus();
  await TestUtils.waitForCondition(
    () =>
      document.commandDispatcher.focusedElement === gBrowser.selectedBrowser,
    "the page has focus"
  );
  await keyOn(gBrowser.selectedBrowser, "z", "the undo key", {
    accelKey: true,
  });
  await TestUtils.waitForCondition(() => !message(), "the message goes");
  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(ids[1]),
    "the undo key brings the rows back"
  );
  assertShownAgain(tabs.slice(0, 2), ids.slice(0, 2));
});

/**
 * A text field, in a page or in the chrome, keeps the undo key for its own
 * typing, and the message stays.
 */
add_task(async function the_undo_key_stays_the_fields() {
  messageLasts();
  const { tabs, ids } = await openTabs(2);
  const page = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      ROOT + "sval_agent_input.html"
    ),
    10_000,
    "the page with a field opening"
  );
  await closeRows(ids);

  const browser = page.linkedBrowser;
  browser.focus();
  await SpecialPowers.spawn(browser, [], () =>
    content.document.getElementById("field").focus()
  );
  EventUtils.sendString("abc", window);
  const typed = () =>
    SpecialPowers.spawn(
      browser,
      [],
      () => content.document.getElementById("field").value
    );
  await TestUtils.waitForCondition(
    async () => (await typed()) === "abc",
    "the page's field holds what was typed"
  );
  await keyOn(browser, "z", "the undo key in the page's field", {
    accelKey: true,
  });
  await TestUtils.waitForCondition(
    async () => (await typed()) !== "abc",
    "the key undoes the typing in the page"
  );
  Assert.ok(message(), "and leaves the message");
  await assertHeldBack(tabs, ids);

  gURLBar.focus();
  gURLBar.select();
  EventUtils.sendString("abc", window);
  Assert.equal(gURLBar.value, "abc", "the field holds what was typed");
  EventUtils.synthesizeKey("z", { accelKey: true }, window);
  Assert.notEqual(gURLBar.value, "abc", "the key undoes the typing");
  Assert.ok(message(), "and leaves the message");
  await assertHeldBack(tabs, ids);
  EventUtils.synthesizeKey("KEY_Escape", {}, window);
});

/**
 * A tab on the test page whose text area holds `text`, typed as a person
 * types it a moment before the close, before the session store's own
 * collection has the text.
 *
 * @param {string} text
 * @returns {Promise<{tab: object, id: string}>}
 */
async function aTabWithTypedText(text) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      ROOT + "sval_typed_text.html"
    ),
    10_000,
    "the page opening"
  );
  await filedAt(tab);
  await SpecialPowers.spawn(tab.linkedBrowser, [text], typed => {
    const note = content.document.getElementById("note");
    note.focus();
    note.value = typed;
    note.dispatchEvent(new content.InputEvent("input", { bubbles: true }));
  });
  return { tab, id: SvalPanel.observer.nodeIdFor(tab) };
}

add_task(async function a_tab_with_typed_text_waits_loaded() {
  messageLasts();
  const { tab, id } = await aTabWithTypedText("Dear team,");

  await within(
    SvalPanel.run("close", SvalPanel._rowFor(id)),
    10_000,
    "the close"
  );
  await assertHeldBack([tab], [id]);
  Assert.ok(message(), "Undo is offered");
  Assert.ok(!SvalFirefox.isLazy(tab), "the page stays loaded");
  Assert.ok(
    !tab.linkedBrowser.audioMuted && !SvalPanel.undo.held?.muted?.length,
    "a page playing no sound is left unmuted"
  );

  await pressUndo(() => SvalPanel._rowFor(id));
  assertShownAgain([tab], [id]);
  const kept = await SpecialPowers.spawn(
    tab.linkedBrowser,
    [],
    () => content.document.getElementById("note").value
  );
  Assert.equal(kept, "Dear team,", "the page kept the text");
  BrowserTestUtils.removeTab(tab);
});

/**
 * A tab whose page holds typed text hides as soon as it is closed, as any
 * close does, while its page is asked about the text, and the Undo message
 * follows.
 */
add_task(async function a_tab_with_typed_text_hides_at_once() {
  messageLasts();
  const { tab, id } = await aTabWithTypedText("Dear team,");
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  SvalPanel._focusRow(id);

  await keyOn(SvalPanel._rowElementFor(id), "KEY_Delete", "Delete on the row");
  Assert.ok(tab.hidden, "the tab is hidden at once");
  await TestUtils.waitForCondition(message, "Undo is offered");
  await assertHeldBack([tab], [id]);

  await pressUndo(() => SvalPanel._rowFor(id));
  assertShownAgain([tab], [id]);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function a_held_tab_goes_to_the_closed_list_with_its_text() {
  messageLasts();
  const { tab, id } = await aTabWithTypedText("Half a reply");

  await within(
    SvalPanel.run("close", SvalPanel._rowFor(id)),
    10_000,
    "the close"
  );
  await assertHeldBack([tab], [id]);
  await within(SvalPanel.undo.commit(), 10_000, "the close made");
  await TestUtils.waitForCondition(
    () =>
      SvalSessionStore.getClosedTabDataForWindow(window)[0]?.state?.formdata?.id
        ?.note === "Half a reply",
    "the closed tab keeps the text"
  );
  Assert.ok(
    !SvalSessionStore.getClosedTabDataForWindow(window)[0].state.muted,
    "and comes back unmuted"
  );
});

add_task(async function close_tab_holds_a_tab_with_typed_text() {
  messageLasts();
  const { tab, id } = await aTabWithTypedText("A draft");

  document.getElementById("cmd_close").doCommand();
  await TestUtils.waitForCondition(message, "Undo is offered");
  await assertHeldBack([tab], [id]);

  await pressUndo(() => SvalPanel._rowFor(id));
  assertShownAgain([tab], [id]);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function a_tab_with_nothing_typed_closes_at_once() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      ROOT + "sval_typed_text.html"
    ),
    10_000,
    "the page opening"
  );
  await filedAt(tab);
  const id = SvalPanel.observer.nodeIdFor(tab);
  const gone = within(
    BrowserTestUtils.waitForTabClosing(tab),
    10_000,
    "the tab closing"
  );

  await within(
    SvalPanel.run("close", SvalPanel._rowFor(id)),
    10_000,
    "the close"
  );
  await gone;
  Assert.ok(!message(), "no Undo is offered");
});

add_task(async function a_tab_using_the_camera_closes_at_once() {
  const { tab, id } = await aTabWithTypedText("Dear team,");
  // The state Firefox's webrtcUI sets on a browser while its page captures.
  tab.linkedBrowser._sharingState = {
    webRTC: { sharing: "camera", camera: 1 },
  };
  const gone = within(
    BrowserTestUtils.waitForTabClosing(tab),
    10_000,
    "the tab closing"
  );

  await within(
    SvalPanel.run("close", SvalPanel._rowFor(id)),
    10_000,
    "the close"
  );
  await gone;
  Assert.ok(!message(), "no Undo is offered");
});
