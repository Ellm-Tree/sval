/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * Making and managing pins (pins spec §6, §7, §8): a tab pinned from its
 * menu or by a drop, the pin's own menu with "Show in", Delete and the
 * Favorites menu's Undo, and a pinned folder's popover.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

const { SvalFavorites } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFavorites.sys.mjs"
);

add_setup(pinsSetup);

/**
 * @param {string} [url]
 * @returns {Promise<{tab: object, id: string}>} a tab of the workspace.
 */
async function aTab(url = PAGE) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "a tab opening"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  const id = SvalPanel.observer.nodeIdFor(tab);
  // The tab's row unfolds from no height as it opens; a person clicks or
  // drags it once it has.
  const row = await TestUtils.waitForCondition(
    () => SvalPanel._rowElementFor(id),
    "the tab's row"
  );
  await untilClickable(row, "the tab's row");
  return { tab, id };
}

/**
 * Opens the pin's menu on its tile, as a right-click does.
 *
 * @param {Element} tile
 * @returns {Promise<object>} the pin's menu, as `SvalMenu.create` gave it.
 */
async function pinMenuOn(tile) {
  const handle = SvalPanel.pins.pinMenu;
  await openMenu(handle, () =>
    EventUtils.synthesizeMouseAtCenter(tile, { type: "contextmenu", button: 2 })
  );
  return handle;
}

/**
 * @param {object} handle A menu, as `SvalMenu.create` gave it.
 * @returns {string[]} the items it shows, by id, "-" for a separator.
 */
function shown(handle) {
  return Array.from(handle.popup.children)
    .filter(el => !el.hidden)
    .map(el =>
      el.localName === "menuseparator"
        ? "-"
        : el.getAttribute("data-sval-menu-id")
    );
}

async function choose(menu, command) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.activateItem(menuItem({ popup: menu }, command));
  await within(hidden, 10_000, `the menu closing on ${command}`);
}

add_task(async function a_tab_is_pinned_from_its_menu_as_it_was() {
  forgetFavorites();
  const { tab, id } = await aTab(LINKS_PAGE);
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.wrappedJSObject.pinMark = "as it was";
  });
  const menu = SvalPanel._els.contextMenu;
  const showing = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  EventUtils.synthesizeMouseAtCenter(SvalPanel._rowElementFor(id), {
    type: "contextmenu",
    button: 2,
  });
  await within(showing, 10_000, "the tab's menu opens");
  Assert.ok(
    !menuItem({ popup: menu }, "pin").hidden,
    "a tab's menu offers Pin"
  );
  await choose(menu, "pin");

  await TestUtils.waitForCondition(
    () => rowGuids().length === 1,
    "a pin shows"
  );
  const [guid] = rowGuids();
  const pin = pinsFixture.store.get(guid);
  Assert.equal(pin.url, LINKS_PAGE, "a pin of its address");
  Assert.equal(pin.parentGuid, PINS, "in the pins root");
  Assert.ok(
    !pinsFixture.store.isFavorite(LINKS_PAGE),
    "and no favorite (pins-root spec §6)"
  );
  Assert.ok(
    !(await tabNodes()).some(node => node.content?.url === LINKS_PAGE),
    "the tab left the tab list"
  );
  Assert.equal(selectedPinGuid(), guid, "and is the pin's page, selected");
  Assert.equal(
    await SpecialPowers.spawn(
      tab.linkedBrowser,
      [],
      () => content.wrappedJSObject.pinMark
    ),
    "as it was",
    "as it was"
  );
});

/**
 * Pin to This Workspace pins the tab, limited to the workspace it was in.
 */
add_task(async function a_tab_is_pinned_to_this_workspace() {
  forgetFavorites();
  const { id } = await aTab(LINKS_PAGE);
  const menu = SvalPanel._els.contextMenu;
  const showing = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  EventUtils.synthesizeMouseAtCenter(SvalPanel._rowElementFor(id), {
    type: "contextmenu",
    button: 2,
  });
  await within(showing, 10_000, "the tab's menu opens");
  Assert.ok(
    !menuItem({ popup: menu }, "pinHere").hidden,
    "a tab's menu offers Pin to This Workspace"
  );
  await choose(menu, "pinHere");

  await TestUtils.waitForCondition(
    () => rowGuids().length === 1,
    "a pin shows"
  );
  const [guid] = rowGuids();
  Assert.deepEqual(
    pinsFixture.store.pinScopeOf(guid),
    [SvalWindowWorkspace.of(window).id],
    "limited to this workspace"
  );
  Assert.equal(selectedPinGuid(), guid, "and is the pin's page, selected");
});

add_task(async function a_tab_dropped_on_the_empty_row_is_pinned() {
  forgetFavorites();
  const { id } = await aTab(LINKS_PAGE);
  const block = SvalPanel._els.pins;
  Assert.ok(block.hidden, "with no pins there is no row");
  const dataTransfer = new DataTransfer();
  const send = (type, element) => {
    const rect = element.getBoundingClientRect();
    const event = new DragEvent(type, {
      bubbles: true,
      cancelable: true,
      clientX: rect.left + rect.width / 2,
      clientY: rect.top + rect.height / 2,
      dataTransfer,
    });
    element.dispatchEvent(event);
    return event;
  };
  const source = SvalPanel._rowElementFor(id);
  send("dragstart", source);
  Assert.ok(!block.hidden, "a drag shows where to drop");
  const zone = block.querySelector(".sval-pins-drop");
  const card = () =>
    document.querySelector("panel.sval-drag-popup .sval-drag-card");
  Assert.equal(card().dataset.look, "row", "the dragged tab shows as its row");
  Assert.ok(send("dragover", zone).defaultPrevented, "the zone takes the tab");
  Assert.equal(card().dataset.look, "pin", "and over the zone, as a pin");
  Assert.ok(block.hasAttribute("data-drop-over"), "which the zone marks");
  const landing = () =>
    document.querySelector(
      ".sval-drag-landing > .sval-drag-card[data-look='pin']"
    );
  const landed = BrowserTestUtils.waitForMutationCondition(
    document.documentElement,
    { childList: true },
    landing
  );
  send("drop", zone);
  send("dragend", source);
  await TestUtils.waitForCondition(
    () => rowGuids().length === 1,
    "it is pinned"
  );
  await within(landed, 10_000, "the pin flying into its place");
  Assert.ok(
    !(await tabNodes()).some(node => node.content?.url === LINKS_PAGE),
    "and left the tab list"
  );
});

/**
 * A drag from the tree ends with the panel's. A sync that changes the dragged
 * row mid-drag rebuilds it, and the `dragend` then goes to a row no longer in
 * the panel.
 */
add_task(async function the_drop_zone_goes_when_a_redrawn_drag_ends() {
  forgetFavorites();
  const { id } = await aTab(LINKS_PAGE);
  const block = SvalPanel._els.pins;
  Assert.ok(block.hidden, "with no pins there is no row");
  const dataTransfer = new DataTransfer();
  const send = (type, element) =>
    element.dispatchEvent(
      new DragEvent(type, { bubbles: true, cancelable: true, dataTransfer })
    );
  const source = SvalPanel._rowElementFor(id);
  send("dragstart", source);
  Assert.ok(!block.hidden, "a drag shows where to drop");
  await pinsFixture.engine.mutate({
    kind: "setAppearance",
    id,
    color: null,
    emoji: "\u{1F34E}",
    now: Date.now(),
  });
  await SvalPanel.refresh();
  Assert.ok(!source.isConnected, "the redraw replaced the dragged row");
  send("dragend", source);
  Assert.equal(SvalPanel.draggedId, undefined, "the panel's drag is over");
  Assert.ok(block.hidden, "and the row is gone with it");
});

add_task(async function the_pins_menu_and_show_in() {
  forgetFavorites();
  const { store, home, work } = pinsFixture;
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  await clickTile(guid, LINKS_PAGE);
  let menu = await pinMenuOn(tileOf(guid));
  Assert.deepEqual(shown(menu), [
    "reset",
    "saveCurrent",
    "-",
    "rename",
    "editAddress",
    "duplicate",
    "copyMarkdownLink",
    "-",
    "showIn",
    "-",
    "unload",
    "keepLoaded",
    "closePage",
    "-",
    "unpin",
    "moveToFavorites",
    "delete",
  ]);
  Assert.ok(
    menuItem(menu, "reset").hasAttribute("disabled"),
    "Back to Saved Page is off on the saved page"
  );

  const showIn = menuItem(menu, "showIn");
  const popup = showIn.menupopup;
  const opened = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  showIn.openMenu(true);
  await within(opened, 10_000, "Show in opens");
  const box = id => menuItem(menu, `showIn:${id}`);
  Assert.ok(box(home) && box(work), "one box per workspace");
  Assert.equal(box(home).getAttribute("checked"), "true", "every one ticked");
  popup.activateItem(box(home));
  await TestUtils.waitForCondition(
    () => !box(home).hasAttribute("checked"),
    "Home is unticked"
  );
  Assert.equal(popup.state, "open", "the submenu stays open while ticking");
  const hidden = BrowserTestUtils.waitForPopupEvent(menu.popup, "hidden");
  menu.close();
  await within(hidden, 10_000, "the menu closes");
  await TestUtils.waitForCondition(() => {
    const scope = store.pinScopeOf(guid);
    return scope?.includes(work) && !scope.includes(home);
  }, "the pin is limited to the workspaces still ticked, Work among them");
  await TestUtils.waitForCondition(() => !tileOf(guid), "and leaves Home");

  // The Favorites menu's Undo puts the scope back.
  await SvalFavorites.undo();
  await TestUtils.waitForCondition(
    () => store.pinScopeOf(guid) === null,
    "Undo shows it everywhere again"
  );
  await untilPinShows(guid);
});

add_task(async function a_pin_put_to_sleep_wakes_where_it_was() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);
  BrowserTestUtils.startLoadingURIString(page.linkedBrowser, PAGE);
  await pageReady(page.linkedBrowser, PAGE);

  let menu = await pinMenuOn(tileOf(guid));
  Assert.ok(
    !menuItem(menu, "unload").hasAttribute("disabled"),
    "Put to Sleep is on while the page is loaded"
  );
  await choose(menu.popup, "unload");
  await TestUtils.waitForCondition(
    () => !page.linkedPanel,
    "the pin's page is unloaded"
  );
  Assert.ok(pinTabs().includes(page), "the pin keeps its page");

  menu = await pinMenuOn(tileOf(guid));
  Assert.ok(
    menuItem(menu, "unload").hasAttribute("disabled"),
    "Put to Sleep is off while the page sleeps"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu.popup, "hidden");
  menu.close();
  await within(hidden, 10_000, "the menu closes");

  await clickTile(guid, PAGE);
  Assert.equal(gBrowser.selectedTab, page, "the same page wakes");
});

add_task(async function keep_awake_on_a_pin_keeps_its_page_loaded() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);

  let menu = await pinMenuOn(tileOf(guid));
  Assert.ok(
    !menuItem(menu, "keepLoaded").hasAttribute("checked"),
    "Keep Awake starts unchecked"
  );
  await choose(menu.popup, "keepLoaded");
  Assert.ok(page.undiscardable, "the page is kept loaded");

  menu = await pinMenuOn(tileOf(guid));
  Assert.equal(
    menuItem(menu, "keepLoaded").getAttribute("checked"),
    "true",
    "Keep Awake shows checked"
  );
  Assert.ok(
    menuItem(menu, "unload").hasAttribute("disabled"),
    "Put to Sleep is off while the page is kept awake"
  );
  await choose(menu.popup, "keepLoaded");
  Assert.ok(!page.undiscardable, "the page may sleep again");
});

/**
 * Close Page closes the pin's page as ⌘W does: the pin stays in the row,
 * and the next click starts again at its saved address (§5).
 */
add_task(async function close_page_keeps_the_pin_and_starts_it_afresh() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);
  BrowserTestUtils.startLoadingURIString(page.linkedBrowser, PAGE);
  await pageReady(page.linkedBrowser, PAGE);

  let menu = await pinMenuOn(tileOf(guid));
  Assert.equal(
    menuItem(menu, "closePage").getAttribute("key"),
    "key_close",
    "Close Page shows the close key"
  );
  Assert.ok(
    !menuItem(menu, "closePage").hasAttribute("disabled"),
    "Close Page is on while the pin has a page"
  );
  await choose(menu.popup, "closePage");
  await TestUtils.waitForCondition(
    () => !pinTabs().includes(page),
    "the pin's page closes"
  );
  Assert.ok(tileOf(guid), "the pin stays in the row");

  menu = await pinMenuOn(tileOf(guid));
  Assert.ok(
    menuItem(menu, "closePage").hasAttribute("disabled"),
    "Close Page is off while the pin has no page"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu.popup, "hidden");
  menu.close();
  await within(hidden, 10_000, "the menu closes");

  await clickTile(guid, LINKS_PAGE);
  Assert.notEqual(gBrowser.selectedTab, page, "a new page opens");
});

/**
 * Duplicate opens the page the pin shows as an ordinary tab, and the pin
 * keeps its own page.
 */
add_task(async function duplicate_opens_the_pins_page_as_a_tab() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  await untilPinShows(guid);
  let menu = await pinMenuOn(tileOf(guid));
  Assert.ok(
    menuItem(menu, "duplicate").hasAttribute("disabled"),
    "Duplicate is off while the pin has no page open"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(menu.popup, "hidden");
  menu.close();
  await within(hidden, 10_000, "the menu closes");

  const page = await clickTile(guid, LINKS_PAGE);
  BrowserTestUtils.startLoadingURIString(page.linkedBrowser, PAGE2);
  await pageReady(page.linkedBrowser, PAGE2);
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  menu = await pinMenuOn(tileOf(guid));
  await choose(menu.popup, "duplicate");
  const copy = (await within(opened, 10_000, "the copy opening")).target;
  await pageReady(copy.linkedBrowser, PAGE2);
  await within(SvalPanel.observer.settled(), 10_000, "the copy being filed");

  Assert.ok(!pinTabs().includes(copy), "the copy is no pin's page");
  Assert.ok(pinTabs().includes(page), "the pin keeps its page");
  const id = SvalPanel.observer.nodeIdFor(copy);
  await TestUtils.waitForCondition(
    () => SvalPanel._rowElementFor(id),
    "the copy has a row in the tab list"
  );
});

/** The media entry shows while the pin's page makes sound, and quiets it. */
add_task(async function the_media_entry_quiets_the_pins_page() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);
  await SpecialPowers.pushPrefEnv({
    set: [["media.autoplay.site-permission-only.default", 1]],
  });
  await SpecialPowers.spawn(page.linkedBrowser, [], async () => {
    const context = new content.AudioContext();
    const tone = context.createOscillator();
    tone.connect(context.destination);
    tone.start();
    await context.resume();
  });
  await TestUtils.waitForCondition(
    () => page.hasAttribute("soundplaying"),
    "the pin's page is playing sound"
  );
  const menu = await pinMenuOn(tileOf(guid));
  Assert.ok(!menuItem(menu, "media").hidden, "the entry shows");
  await choose(menu.popup, "media");
  await TestUtils.waitForCondition(() => page.muted, "the page is muted");
});

add_task(async function copy_markdown_link_copies_the_pins_page() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const page = await clickTile(guid, LINKS_PAGE);
  const menu = await pinMenuOn(tileOf(guid));
  await SimpleTest.promiseClipboardChange(
    `[${page.label}](${LINKS_PAGE})`,
    () => choose(menu.popup, "copyMarkdownLink")
  );
});

add_task(async function delete_removes_the_favorite_and_undo_brings_both() {
  forgetFavorites();
  await aTab();
  const { store } = pinsFixture;
  const first = await pinFavorite(PAGE2, "First");
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const last = await pinFavorite(ORG_PAGE, "Last");
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "three pins"
  );
  await pickMenuItem(await pinMenuOn(tileOf(guid)), "delete");
  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes");
  Assert.ok(store.get(guid), "its Favorite waits on the panel's message");
  await within(SvalPanel.undo.commit(), 10_000, "the delete");
  Assert.equal(store.get(guid), null, "and goes with it");
  Assert.ok(SvalFavorites.canUndo(), "Undo is offered");
  await SvalFavorites.undo();
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "Undo brings the Favorite and its pin back, in its place"
  );
  Assert.ok(store.isPinned(guid));
});

/**
 * Deleting a pin holds the delete back behind the panel's message, whose
 * Undo shows the pin again in its place, with the Workspaces it shows in.
 */
add_task(async function the_panels_undo_brings_a_deleted_pin_back() {
  forgetFavorites();
  await aTab();
  const { store } = pinsFixture;
  const first = await pinFavorite(PAGE2, "First");
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  const last = await pinFavorite(ORG_PAGE, "Last");
  const scope = [SvalWindowWorkspace.of(window).id];
  await store.setPinScope(guid, scope);
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "three pins"
  );
  await pickMenuItem(await pinMenuOn(tileOf(guid)), "delete");
  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes");
  Assert.ok(store.isPinned(guid), "the store keeps it while Undo is offered");
  const undo = SvalPanel._els.undoRegion.querySelector(
    '.sval-undo [data-command="undo"]'
  );
  Assert.ok(undo, "the panel offers Undo");
  undo.click();
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "the Favorite and its pin come back, in its place"
  );
  Assert.deepEqual(store.pinScopeOf(guid), scope, "showing where it did");
  Assert.ok(
    !SvalPanel._els.undoRegion.querySelector(".sval-undo"),
    "and the message goes"
  );
});

/**
 * Move to Favorites makes an open pin's page a tab at once and puts the pin
 * at the end of Favorites with no scope (pins-root spec §6), and the panel's
 * Undo message takes it back: the pin in its place with the Workspaces it
 * shows in, and the tab its page again, the same browser, out of the tab
 * list.
 */
add_task(async function the_panels_undo_brings_a_pin_moved_to_favorites_back() {
  forgetFavorites();
  const { store } = pinsFixture;
  await aTab();
  const first = await pinFavorite(PAGE2, "First");
  const last = await pinFavorite(ORG_PAGE, "Last");
  const { tab, id } = await aTab(LINKS_PAGE);
  const guid = await SvalPanel.pins.pinTab(id, {
    afterGuid: first,
    beforeGuid: last,
  });
  const scope = [SvalWindowWorkspace.of(window).id];
  await store.setPinScope(guid, scope);
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "three pins, the tab's in the middle"
  );
  const page = await clickTile(guid, LINKS_PAGE);
  Assert.equal(page, tab, "the pin's page is the tab pinned");
  const browser = page.linkedBrowser;

  await pickMenuItem(await pinMenuOn(tileOf(guid)), "moveToFavorites");
  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes");
  Assert.equal(
    store.children(TOOLBAR).at(-1)?.guid,
    guid,
    "it is the last of Favorites"
  );
  Assert.ok(!store.isPinned(guid), "and no pin");
  Assert.equal(store.pinScopeOf(guid), null, "with no scope");
  await TestUtils.waitForCondition(
    () => SvalPanel.observer.nodeIdFor(page),
    "its page is a tab at once"
  );
  const made = SvalPanel.observer.nodeIdFor(page);
  const inTree = async () => {
    await tabNodes();
    return !!(await SvalPanel.engine.tree()).nodes?.[made];
  };
  Assert.ok(await inTree(), "in the tab list");
  const undo = SvalPanel._els.undoRegion.querySelector(
    '.sval-undo [data-command="undo"]'
  );
  Assert.ok(undo, "the panel offers Undo");
  undo.click();

  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "the pin comes back, in its place"
  );
  Assert.deepEqual(store.pinScopeOf(guid), scope, "showing where it did");
  await TestUtils.waitForCondition(
    async () => !(await inTree()),
    "the tab the move made leaves the tab list"
  );
  Assert.equal(SvalPanel.observer.nodeIdFor(page), null, "no row is its page");
  Assert.equal(selectedPinGuid(), guid, "the pin is selected");
  Assert.equal(
    SvalPinPages.of(window).tabOf(guid)?.linkedBrowser,
    browser,
    "its page is the same browser"
  );
  Assert.equal(browser.currentURI.spec, LINKS_PAGE, "at the same address");
  Assert.ok(
    !SvalPanel._els.undoRegion.querySelector(".sval-undo"),
    "and the message goes"
  );
});

/**
 * @returns {string|null} the node id of the tab list's first row.
 */
function topRowId() {
  return SvalPanel._rows[0]?.id ?? null;
}

/**
 * Unpin deletes the pin and makes its open page a tab at the top of
 * the tab list at once, leaving no Favorite (pins-root spec §6), and the
 * panel's Undo message takes it back: the pin in its place with the
 * Workspaces it shows in, and the tab its page again, the same browser.
 */
add_task(async function unpin_tab_makes_the_pins_page_a_tab() {
  forgetFavorites();
  const { store } = pinsFixture;
  await aTab();
  const first = await pinFavorite(PAGE2, "First");
  const last = await pinFavorite(ORG_PAGE, "Last");
  const { tab, id } = await aTab(LINKS_PAGE);
  const guid = await SvalPanel.pins.pinTab(id, {
    afterGuid: first,
    beforeGuid: last,
  });
  const scope = [SvalWindowWorkspace.of(window).id];
  await store.setPinScope(guid, scope);
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "three pins, the tab's in the middle"
  );
  const page = await clickTile(guid, LINKS_PAGE);
  Assert.equal(page, tab, "the pin's page is the tab pinned");
  const browser = page.linkedBrowser;

  await pickMenuItem(await pinMenuOn(tileOf(guid)), "unpin");
  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes");
  Assert.equal(store.get(guid), null, "deleted, with no Favorite left");
  await TestUtils.waitForCondition(
    () => SvalPanel.observer.nodeIdFor(page),
    "its page is a tab at once"
  );
  const made = SvalPanel.observer.nodeIdFor(page);
  await tabNodes();
  await TestUtils.waitForCondition(
    () => topRowId() === made,
    "at the top of the tab list"
  );
  Assert.equal(gBrowser.selectedTab, page, "still on screen");

  const undo = SvalPanel._els.undoRegion.querySelector(
    '.sval-undo [data-command="undo"]'
  );
  Assert.ok(undo, "the panel offers Undo");
  await clickOn(undo, "Undo");
  await TestUtils.waitForCondition(
    () => rowGuids().join() === [first, guid, last].join(),
    "the pin comes back, in its place"
  );
  Assert.deepEqual(store.pinScopeOf(guid), scope, "showing where it did");
  await TestUtils.waitForCondition(
    async () => !(await tabNodes()).some(node => node.id === made),
    "the tab Unpin made leaves the tab list"
  );
  Assert.equal(selectedPinGuid(), guid, "the pin is selected");
  Assert.equal(
    SvalPinPages.of(window).tabOf(guid)?.linkedBrowser,
    browser,
    "its page is the same browser"
  );
});

/**
 * Unpin on a pin with no page here opens the pin's address as a tab,
 * and on a pin inside a pin folder takes the pin out of the folder, which
 * goes once it holds one pin.
 */
add_task(async function unpin_tab_opens_a_pin_with_no_page() {
  forgetFavorites();
  const { store } = pinsFixture;
  await aTab();
  const folder = await pinsFolder("Folder");
  const inside = await pinFavorite(LINKS_PAGE, "Links", {
    parentGuid: folder,
  });
  const other = await pinFavorite(PAGE2, "Other", { parentGuid: folder });
  await TestUtils.waitForCondition(
    () => tileOf(folder),
    "the pin folder shows"
  );
  Assert.ok(!SvalPinPages.of(window).tabOf(inside), "the pin has no page");
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, LINKS_PAGE);
  await SvalPanel.pins.unpinGuid(inside);
  const tab = await within(opened, 10_000, "the pin's page opening");
  expectOpened(tab);
  await TestUtils.waitForCondition(
    () => SvalPanel.observer.nodeIdFor(tab),
    "a tab of the pin's address"
  );
  await tabNodes();
  Assert.equal(
    topRowId(),
    SvalPanel.observer.nodeIdFor(tab),
    "at the top of the tab list"
  );
  Assert.equal(store.get(inside), null, "the pin is deleted");
  await TestUtils.waitForCondition(
    () => !store.get(folder) && store.isPinned(other),
    "the pin folder goes, its last pin in the row"
  );
});

/**
 * Unpin on a pin another device deleted first changes nothing: no tab,
 * no page left open and no Undo message.
 */
add_task(async function unpin_on_a_pin_deleted_elsewhere_does_nothing() {
  forgetFavorites();
  const { store } = pinsFixture;
  // An earlier task's message goes, so a message here is this task's.
  await within(SvalPanel.undo.commit(), 10_000, "an earlier message going");
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  await untilPinShows(guid);
  const pin = SvalPanel.pins.pinOf(guid);
  await store.delete(guid, { undoable: false });
  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes");
  const ofAddress = async () =>
    (await tabNodes()).filter(node => node.content?.url === LINKS_PAGE).length;
  const before = await ofAddress();
  await SvalPanel.pins.unpin(pin);
  Assert.equal(await ofAddress(), before, "no tab of the pin's address");
  Assert.deepEqual(
    pinTabs().filter(tab => !tab.closing),
    [],
    "no pin's page left open"
  );
  Assert.ok(
    !SvalPanel._els.undoRegion.querySelector(".sval-undo"),
    "and no Undo message"
  );
});

/**
 * @param {string} type
 * @param {Element} element
 * @param {DataTransfer} dataTransfer
 * @param {number} [down] How far down `element` the pointer is.
 * @returns {DragEvent}
 */
function dragAt(type, element, dataTransfer, down = 0.5) {
  const rect = element.getBoundingClientRect();
  const event = new DragEvent(type, {
    bubbles: true,
    cancelable: true,
    clientX: rect.left + rect.width / 2,
    clientY: rect.top + rect.height * down,
    dataTransfer,
  });
  element.dispatchEvent(event);
  return event;
}

/**
 * A pin dragged onto the tab list is unpinned, its page a tab where it is
 * dropped.
 */
add_task(async function a_pin_dropped_on_the_tab_list_is_unpinned_there() {
  forgetFavorites();
  const { store } = pinsFixture;
  const { id: one } = await aTab(PAGE2);
  const { id: two } = await aTab(ORG_PAGE);
  const { tab, id } = await aTab(LINKS_PAGE);
  const guid = await SvalPanel.pins.pinTab(id);
  await untilPinShows(guid);
  await TestUtils.waitForCondition(
    () => !SvalPanel._rowFor(id),
    "the pinned tab leaves the tab list"
  );
  const at = rowId => SvalPanel._rows.findIndex(row => row.id === rowId);
  // Dropped on the top of the lower of the two, which has a row above it,
  // the page lands somewhere the top of the list is not.
  const lower = at(one) > at(two) ? one : two;

  const dataTransfer = new DataTransfer();
  const tile = tileOf(guid);
  dragAt("dragstart", tile, dataTransfer);
  const target = SvalPanel._rowElementFor(lower);
  // A pin, as any page dragged in, lands between rows: a row's middle,
  // where a tab makes a Split or a group, places it beside the row.
  Assert.ok(
    dragAt("dragover", target, dataTransfer, 0.5).defaultPrevented,
    "a row's middle takes the pin"
  );
  Assert.ok(SvalPanel._els.dropMark.hidden, "with no Split or group mark");
  Assert.ok(!SvalPanel._els.dropLine.hidden, "and a line where it goes");
  Assert.ok(
    dragAt("dragover", target, dataTransfer, 0.1).defaultPrevented,
    "the tab list takes the pin"
  );
  Assert.ok(!SvalPanel._els.dropLine.hidden, "a line marks where it goes");
  dragAt("drop", target, dataTransfer, 0.1);
  dragAt("dragend", tile, dataTransfer);

  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes");
  Assert.equal(store.get(guid), null, "deleted");
  let made;
  await TestUtils.waitForCondition(
    () => (made = SvalPanel.observer.nodeIdFor(tab)),
    "its page is a tab"
  );
  await tabNodes();
  await TestUtils.waitForCondition(
    () => at(made) > 0 && at(made) + 1 === at(lower),
    "right above the row it was dropped on the top of"
  );
});

/**
 * A pin whose delete waits on one window's Undo message leaves every
 * window's row, and Undo brings it back to each.
 */
add_task(async function a_held_pin_leaves_every_windows_row() {
  forgetFavorites();
  await aTab();
  const guid = await pinFavorite(LINKS_PAGE, "Links");
  await untilPinShows(guid);
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening"
  );
  await TestUtils.waitForCondition(
    () => win.SvalPanel.observer && win.SvalPanel.pins,
    "the window's panel starts"
  );
  // The window starting starts the profile's Favorites in the file's place.
  await restoreFixtureFavorites();
  await win.SvalPanel.pins?.refresh();
  await SvalPanel.pins.refresh();
  await untilPinShows(guid);
  const guidsThere = () =>
    (win.SvalPanel.pins?.slots ?? []).map(slot => slot.guid);
  await TestUtils.waitForCondition(
    () => guidsThere().includes(guid),
    "the other window's row shows the pin"
  );

  await pickMenuItem(await pinMenuOn(tileOf(guid)), "delete");
  await TestUtils.waitForCondition(() => !tileOf(guid), "the pin goes here");
  Assert.ok(!guidsThere().includes(guid), "and from the other window's row");
  SvalPanel._els.undoRegion
    .querySelector('.sval-undo [data-command="undo"]')
    .click();
  await TestUtils.waitForCondition(() => tileOf(guid), "Undo brings it back");
  await TestUtils.waitForCondition(
    () => guidsThere().includes(guid),
    "to the other window's row too"
  );
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
});

add_task(async function a_pinned_folder_opens_its_pins_in_a_popover() {
  forgetFavorites();
  await aTab();
  const { store } = pinsFixture;
  const folder = { guid: await pinsFolder("Work") };
  const inner = await pinFavorite(LINKS_PAGE, "Links", {
    parentGuid: folder.guid,
    pin: false,
  });
  await within(store.whenIdle(), 10_000, "store going idle");
  const tile = await untilPinShows(folder.guid);
  Assert.ok(
    tile.querySelector(".sval-pin-plate"),
    "a folder is one tile, a plate of its icons"
  );
  await clickOn(tile, "the tile");
  await TestUtils.waitForCondition(
    () => document.getElementById("sval-pins-popover")?.state === "open",
    "its popover opens"
  );
  const panel = document.getElementById("sval-pins-popover");
  Assert.equal(
    panel.querySelector(".sval-pins-popover-title").textContent,
    "Work"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  EventUtils.synthesizeMouseAtCenter(
    panel.querySelector(`button[data-guid="${inner}"]`),
    {}
  );
  await within(hidden, 10_000, "picking a pin closes the popover");
  await TestUtils.waitForCondition(
    () => selectedPinGuid() === inner,
    "and selects it"
  );
  await TestUtils.waitForCondition(
    () =>
      tileOf(folder.guid)?.closest(".sval-pin-slot").hasAttribute("data-wide"),
    "the folder widens with its selected pin"
  );
  Assert.equal(
    tileOf(folder.guid).querySelector(".sval-pin-name").textContent,
    "Links"
  );
});

/**
 * The home page shows the pins of the workspace its tab is in, as the row
 * does (pins spec §9).
 */
add_task(async function the_home_page_shows_this_workspaces_pins() {
  forgetFavorites();
  const { store, work } = pinsFixture;
  const mail = await pinFavorite(LINKS_PAGE, "Mail");
  const news = await pinFavorite(PAGE2, "News");
  await store.setPinScope(mail, [work]);
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:home"),
    10_000,
    "the home page opens"
  );
  const names = () =>
    SpecialPowers.spawn(tab.linkedBrowser, [], () =>
      [...content.document.querySelectorAll(".fav-row .fav-name")].map(
        el => el.textContent
      )
    );
  await TestUtils.waitForCondition(
    async () => JSON.stringify(await names()) === JSON.stringify(["News"]),
    "a pin limited to Work is not on Home's home page"
  );
  await store.setPinScope(mail, null);
  await TestUtils.waitForCondition(
    async () =>
      JSON.stringify(await names()) === JSON.stringify(["Mail", "News"]),
    "shown everywhere, it is there, in the row's order"
  );
  // The row redraws from the same change as the page, on its own turn.
  await TestUtils.waitForCondition(
    () => JSON.stringify(rowGuids()) === JSON.stringify([mail, news]),
    "the same order as the row"
  );
  BrowserTestUtils.removeTab(tab);
});
