/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * Manage Favorites, the Favorites editor (favorites editor spec): Firefox's
 * routes to its Library open the editor; rows select as the Workspace
 * panel's do; a delete of many is one change one Undo takes back; a drag of
 * a selection across folders lands as one move; rename opens ready to type;
 * the editor and its menu stay inside a small window; and a change made
 * elsewhere shows in the open editor.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { SvalFavoritesStore, FAVORITES_ROOT, ROOT_GUIDS } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
  );
const { EDITOR_URL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFavoritesEditor.sys.mjs"
);

const store = () => SvalFavoritesStore.instance;

/** Deletes every favorite, folder and separator, and every pin. */
async function emptyFavorites() {
  for (const root of ROOT_GUIDS) {
    for (const row of store().children(root)) {
      await store().delete(row.guid, { undoable: false });
    }
  }
}

/**
 * @param {Window} [win]
 * @returns {Document|null} the editor's page, once it shows in `win`.
 */
function editorDoc(win = window) {
  const doc = win.gDialogBox.dialog?._frame?.contentDocument;
  return doc?.documentURI === EDITOR_URL ? doc : null;
}

/**
 * Waits for the editor to show in `win` with its rows drawn, and closes it
 * when the task ends.
 *
 * @param {Window} [win]
 * @returns {Promise<Document>}
 */
async function editorShown(win = window) {
  await TestUtils.waitForCondition(
    () => editorDoc(win)?.querySelector(".sval-fe-row[tabindex='0']"),
    "the editor showing its rows"
  );
  const doc = editorDoc(win);
  atTaskEnd(() => closeEditor(win));
  return doc;
}

/**
 * Closes the editor in `win` when it shows, as Done does.
 *
 * @param {Window} [win]
 */
async function closeEditor(win = window) {
  const doc = editorDoc(win);
  if (!doc) {
    return;
  }
  doc.defaultView.close();
  await TestUtils.waitForCondition(
    () => !win.gDialogBox.isOpen,
    "the editor closing"
  );
}

/**
 * @param {Document} doc The editor's page.
 * @returns {string[]} the names its rows show, in order, with a folder's
 *   contents after a ">" for each level.
 */
function shownNames(doc) {
  return [...doc.querySelectorAll(".sval-fe-row")]
    .sort((a, b) => parseFloat(a.style.top) - parseFloat(b.style.top))
    .map(
      el =>
        ">".repeat(Number(el.getAttribute("aria-level")) - 1) +
        el.querySelector(".sval-fe-label")?.textContent
    );
}

/**
 * @param {Document} doc
 * @param {string} name
 * @returns {Element} the row showing `name`.
 */
function rowNamed(doc, name) {
  return [...doc.querySelectorAll(".sval-fe-row")].find(
    el => el.querySelector(".sval-fe-label")?.textContent === name
  );
}

/**
 * @param {Document} doc
 * @returns {string[]} the names of the rows the editor shows selected.
 */
function selectedNames(doc) {
  return [...doc.querySelectorAll('.sval-fe-row[aria-selected="true"]')]
    .sort((a, b) => parseFloat(a.style.top) - parseFloat(b.style.top))
    .map(el => el.querySelector(".sval-fe-label").textContent);
}

/**
 * Clicks the row showing `name`.
 *
 * @param {Document} doc
 * @param {string} name
 * @param {object} [options] As `clickOn` takes them.
 */
async function clickRow(doc, name, options = {}) {
  const row = await TestUtils.waitForCondition(
    () => rowNamed(doc, name),
    `the row ${name}`
  );
  // Gecko builds a drawn row's accessibles a moment later, and a click is
  // checked against them (`AccessibilityUtils.assertCanBeClicked`).
  await within(accessibleOf(row), 10_000, `the row ${name}'s accessible`);
  await clickOn(row, `the row ${name}`, options);
}

/**
 * Presses `key` in the editor's outline, which has the focus.
 *
 * @param {Document} doc
 * @param {string} key
 * @param {object} [options]
 * @returns {Promise<void>}
 */
function keyInTree(doc, key, options = {}) {
  return keyOn(doc.querySelector(".sval-fe-tree"), key, "the outline", options);
}

/**
 * Opens the editor with its key, as a person does.
 *
 * @param {Window} [win]
 * @returns {Promise<void>}
 */
function pressManageFavorites(win = window) {
  return keyOn(win, "O", "the window", { accelKey: true, shiftKey: true });
}

/** Favorites A, B and C, and a folder F holding D and E. */
async function someFavorites() {
  await emptyFavorites();
  atTaskEnd(() => emptyFavorites());
  await store().insertTree([
    { title: "A", url: "https://a.example/" },
    { title: "B", url: "https://b.example/" },
    { title: "C", url: "https://c.example/" },
    {
      title: "F",
      children: [
        { title: "D", url: "https://d.example/" },
        { title: "E", url: "https://e.example/" },
      ],
    },
  ]);
}

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await within(store().whenReady(), 10_000, "Favorites reading");
});

add_task(async function the_library_routes_open_the_editor() {
  await someFavorites();
  await pressManageFavorites();
  await editorShown();
  Assert.ok(
    !Services.wm.getMostRecentWindow("Places:Organizer"),
    "no Library window"
  );
  await closeEditor();

  document.getElementById("Browser:ShowAllBookmarks").doCommand();
  const doc = await editorShown();
  await keyInTree(doc, "KEY_Escape");
  await TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "Escape closes the editor"
  );
  Assert.ok(
    !Services.wm.getMostRecentWindow("Places:Organizer"),
    "and no Library window opened"
  );
});

add_task(async function rows_select_as_the_panels_do() {
  await someFavorites();
  await pressManageFavorites();
  const doc = await editorShown();
  Assert.deepEqual(shownNames(doc), ["A", "B", "C", "F"], "folders closed");

  await clickRow(doc, "A");
  Assert.deepEqual(selectedNames(doc), ["A"], "a click selects one");
  await clickRow(doc, "C", { accelKey: true });
  Assert.deepEqual(selectedNames(doc), ["A", "C"], "accel adds one");
  await clickRow(doc, "F", { shiftKey: true });
  Assert.deepEqual(selectedNames(doc), ["C", "F"], "Shift takes the range");
  await clickRow(doc, "B");
  Assert.deepEqual(selectedNames(doc), ["B"], "a click starts again");

  await keyInTree(doc, "KEY_ArrowDown", { shiftKey: true });
  Assert.deepEqual(selectedNames(doc), ["B", "C"], "Shift+Down extends it");
  await keyInTree(doc, "KEY_End");
  await keyInTree(doc, "KEY_ArrowRight");
  await TestUtils.waitForCondition(
    () => rowNamed(doc, "D"),
    "Right opens the folder"
  );
  Assert.deepEqual(shownNames(doc), ["A", "B", "C", "F", ">D", ">E"]);
});

add_task(async function a_delete_of_many_is_one_undo() {
  await someFavorites();
  await pressManageFavorites();
  const doc = await editorShown();
  await clickRow(doc, "A");
  await clickRow(doc, "F", { accelKey: true });
  await keyInTree(doc, "KEY_Delete");
  await TestUtils.waitForCondition(
    () => !rowNamed(doc, "F"),
    "the folder goes"
  );
  Assert.deepEqual(shownNames(doc), ["B", "C"], "with A and all F held");
  Assert.ok(
    doc.querySelector(".sval-fe-undo-host .sval-undo"),
    "the Undo message shows"
  );
  Assert.equal(store().favoritesIn(FAVORITES_ROOT).length, 2);

  await keyInTree(doc, "z", { accelKey: true });
  await TestUtils.waitForCondition(
    () => rowNamed(doc, "F"),
    "the undo key brings them back"
  );
  Assert.deepEqual(shownNames(doc), ["A", "B", "C", "F"], "each in its place");
  const folder = store()
    .children(FAVORITES_ROOT)
    .find(row => row.name === "F");
  Assert.deepEqual(
    store()
      .children(folder.guid)
      .map(row => row.name),
    ["D", "E"],
    "and the folder's favorites with it"
  );
});

add_task(async function a_drag_across_folders_lands_as_one_move() {
  await someFavorites();
  const folder = store()
    .children(FAVORITES_ROOT)
    .find(row => row.name === "F");
  await pressManageFavorites();
  const doc = await editorShown();
  await clickRow(doc, "F");
  await keyInTree(doc, "KEY_ArrowRight");
  await TestUtils.waitForCondition(() => rowNamed(doc, "D"), "F open");
  await clickRow(doc, "A");
  await clickRow(doc, "D", { accelKey: true });

  // A drag's events, each carrying the one `DataTransfer` a drag hands
  // every event, as `browser_sval_list_reorder.js` sends them.
  const { DataTransfer: PageTransfer, DragEvent: PageDragEvent } =
    doc.defaultView;
  const dataTransfer = new PageTransfer();
  const drag = (type, target, at = 0.5) => {
    const box = target.getBoundingClientRect();
    target.dispatchEvent(
      new PageDragEvent(type, {
        bubbles: true,
        cancelable: true,
        dataTransfer,
        clientX: box.x + box.width / 4,
        clientY: box.y + box.height * at,
      })
    );
  };
  const source = rowNamed(doc, "A");
  drag("dragstart", source);
  // Into C's top quarter: a drop before C.
  drag("dragover", rowNamed(doc, "C"), 0.125);
  Assert.ok(
    doc.querySelector(".sval-fe-drop-line"),
    "a line marks where the rows land"
  );
  drag("drop", rowNamed(doc, "C"), 0.125);
  drag("dragend", source);
  await TestUtils.waitForCondition(
    () =>
      store()
        .children(FAVORITES_ROOT)
        .map(row => row.name)
        .join() === "B,A,D,C,F",
    "A and D land before C, in the order they are drawn"
  );
  Assert.deepEqual(
    store()
      .children(folder.guid)
      .map(row => row.name),
    ["E"],
    "D left its folder"
  );
  await keyInTree(doc, "z", { accelKey: true });
  await TestUtils.waitForCondition(
    () =>
      store()
        .children(FAVORITES_ROOT)
        .map(row => row.name)
        .join() === "A,B,C,F",
    "one Undo puts both back"
  );
});

add_task(async function rename_opens_ready_to_type() {
  await someFavorites();
  await pressManageFavorites();
  const doc = await editorShown();
  await clickRow(doc, "B");
  await keyInTree(doc, "KEY_F2");
  const field = await TestUtils.waitForCondition(
    () => doc.querySelector(".sval-fe-rename"),
    "the name becomes a field"
  );
  Assert.equal(doc.activeElement, field, "with focus");
  Assert.equal(field.selectionStart, 0, "its text selected from the start");
  Assert.equal(field.selectionEnd, field.value.length, "to the end");
  EventUtils.sendString("Bee", doc.defaultView);
  await keyOn(field, "KEY_Enter", "the name field");
  await TestUtils.waitForCondition(
    () =>
      store()
        .children(FAVORITES_ROOT)
        .some(row => row.name === "Bee"),
    "Return saves it"
  );
  Assert.ok(gDialogBox.isOpen, "and leaves the editor open");

  await keyInTree(doc, "KEY_F2");
  const again = await TestUtils.waitForCondition(
    () => doc.querySelector(".sval-fe-rename"),
    "the name becomes a field again"
  );
  await keyOn(again, "KEY_Escape", "the name field");
  await TestUtils.waitForCondition(
    () => !doc.querySelector(".sval-fe-rename"),
    "Escape takes the field away"
  );
  Assert.ok(gDialogBox.isOpen, "and leaves the editor open");
});

add_task(async function the_editor_and_its_menu_stay_inside_a_small_window() {
  await someFavorites();
  const win = await smallHistoryWindow(700, 400);
  win.document.getElementById("Browser:ShowAllBookmarks").doCommand();
  const doc = await editorShown(win);
  const frame = win.gDialogBox.dialog._frame;
  const rect = frame.getBoundingClientRect();
  Assert.greaterOrEqual(rect.left, 0, "the editor's left inside the window");
  Assert.greaterOrEqual(rect.top, 0, "its top");
  Assert.lessOrEqual(
    rect.right,
    win.innerWidth + 1,
    "its right inside the window"
  );
  Assert.lessOrEqual(rect.bottom, win.innerHeight + 1, "its bottom");

  await clickRow(doc, "A");
  const menu = doc.getElementById("sval-fe-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickRow(doc, "A", { type: "contextmenu", button: 2 });
  await within(shown, 10_000, "the menu showing");
  await checkInsideWindow(menu, win, "the editor's menu");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the menu hiding");
});

add_task(async function a_change_made_elsewhere_shows_in_the_open_editor() {
  await someFavorites();
  await pressManageFavorites();
  const doc = await editorShown();
  await store().add({ url: "https://g.example/", title: "G" });
  await TestUtils.waitForCondition(
    () => rowNamed(doc, "G"),
    "the new favorite shows"
  );
});

/**
 * Chooses the Favorites context menu's item `id` on the favorite `guid`,
 * opening the menu as a right-click on a home page tile does, and `submenu`
 * items after it, each by its label.
 *
 * @param {string} guid
 * @param {string} id
 * @param {string[]} [path] Labels down Open in ›.
 */
async function chooseOnFavorite(guid, id, path = []) {
  const { SvalFavoritesMenu, FAVORITES_CONTEXT_MENU_ID } =
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs"
    );
  const menu = document.getElementById(FAVORITES_CONTEXT_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  Assert.ok(
    SvalFavoritesMenu.openAt(window, guid, {
      screenX: window.mozInnerScreenX + 300,
      screenY: window.mozInnerScreenY + 200,
    }),
    "the menu opens"
  );
  await within(shown, 10_000, "the Favorites context menu showing");
  let popup = menu;
  let item = popup.querySelector(`:scope > [data-sval-menu-id="${id}"]`);
  for (const label of path) {
    const sub = item.menupopup ?? item.querySelector("menupopup");
    const open = BrowserTestUtils.waitForPopupEvent(sub, "shown");
    item.openMenu(true);
    await within(open, 10_000, "a submenu showing");
    popup = sub;
    item = [...popup.children].find(el => el.label === label);
    Assert.ok(item, `the submenu lists ${label}`);
  }
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  popup.activateItem(item);
  await within(hidden, 10_000, "the menu closing");
}

add_task(async function open_files_the_tab_where_new_tabs_go() {
  await someFavorites();
  const { workspace } = await viewingAGroupedTab();
  const a = store()
    .children(FAVORITES_ROOT)
    .find(row => row.name === "A");
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, a.url);
  await chooseOnFavorite(a.guid, "open");
  const tab = await within(opened, 10_000, "the favorite opening");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  Assert.equal(
    (await filedAt(tab)).parent,
    workspace,
    "in the Workspace itself, never the group of the tab in front"
  );
});

add_task(async function open_in_files_the_tab_in_the_group_chosen() {
  await someFavorites();
  const { group } = await viewingAGroupedTab();
  const b = store()
    .children(FAVORITES_ROOT)
    .find(row => row.name === "B");
  const workspaceName = SvalPanel.switcher
    .openLinkItems()
    .find(item => item.data === SvalWindowWorkspace.of(window).id).label;
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, b.url);
  await chooseOnFavorite(b.guid, "openIn", [workspaceName, "Reading"]);
  const tab = await within(opened, 10_000, "the favorite opening");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  Assert.equal((await filedAt(tab)).parent, group, "in the group chosen");
});

add_task(async function the_favorites_button_takes_a_right_click() {
  await someFavorites();
  const { FAVORITES_CONTEXT_MENU_ID } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs"
  );
  const menu = document.getElementById(FAVORITES_CONTEXT_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await clickOn(SvalPanel._els.favorites, "the Favorites button", {
    type: "contextmenu",
    button: 2,
  });
  await within(
    shown,
    10_000,
    "the context menu showing, the Favorites menu closed"
  );
  Assert.equal(
    SvalPanel._els.favoritesMenu.state,
    "closed",
    "the Favorites menu stays closed"
  );
  Assert.ok(
    BrowserTestUtils.isVisible(
      menu.querySelector(':scope > [data-sval-menu-id="manage"]')
    ),
    "Manage Favorites is offered"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the menu closing");
});

add_task(async function the_favorites_menu_ends_with_manage_favorites() {
  await someFavorites();
  const popup = SvalPanel._els.favoritesMenu;
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  await clickOn(SvalPanel._els.favorites, "the Favorites button");
  await within(shown, 10_000, "the Favorites menu showing");
  const last = popup.querySelector(":scope > [data-footer]");
  Assert.ok(last, "Manage Favorites is at its foot");
  Assert.equal(
    last.previousElementSibling.localName,
    "menuseparator",
    "after a separator"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  popup.activateItem(last);
  await within(hidden, 10_000, "the menu closing");
  await editorShown();
});

add_task(async function move_down_moves_the_selection_from_the_keyboard() {
  await someFavorites();
  await pressManageFavorites();
  const doc = await editorShown();
  await clickRow(doc, "A");
  await clickRow(doc, "B", { shiftKey: true });
  await keyInTree(doc, "KEY_ArrowDown", { altKey: true });
  await TestUtils.waitForCondition(
    () =>
      store()
        .children(FAVORITES_ROOT)
        .map(row => row.name)
        .join() === "C,A,B,F",
    "A and B move down past C together"
  );
});

add_task(async function escape_ends_an_edit_the_menu_began() {
  await someFavorites();
  await pressManageFavorites();
  const doc = await editorShown();
  const menu = doc.getElementById("sval-fe-menu");
  for (const id of ["rename", "editAddress"]) {
    const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
    await clickRow(doc, "B", { type: "contextmenu", button: 2 });
    await within(shown, 10_000, "the menu showing");
    const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
    menu.activateItem(menu.querySelector(`[data-sval-menu-id="${id}"]`));
    await within(hidden, 10_000, "the menu closing");
    const field = await TestUtils.waitForCondition(
      () => doc.querySelector(".sval-fe-rename"),
      `${id} opens a field`
    );
    await TestUtils.waitForCondition(
      () => doc.activeElement === field,
      `${id}'s field has the focus`
    );
    await keyOn(field, "KEY_Escape", "the field");
    await TestUtils.waitForCondition(
      () => !doc.querySelector(".sval-fe-rename"),
      `Escape ends ${id}`
    );
    Assert.ok(gDialogBox.isOpen, "and leaves the editor open");
  }
});
