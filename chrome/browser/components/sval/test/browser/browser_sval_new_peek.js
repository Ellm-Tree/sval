/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * New Peek, from the File menu, the Launcher or Accel+Alt+N, opens an empty
 * Peek signed in as the window it was asked for in: a page the user
 * opens and closes without filing it in a workspace. A Peek opens where the
 * last one closed. Shift-click on Back or Forward opens the page before or
 * after in a Peek, signed in as the tab it was clicked on.
 */

const { PLACE_KEYS, PLACE_STORE, SvalPeek, isPeek, nextPlace, workspaceTitle } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
  );

const PEEK_PAGE = "https://example.com/browser/?new-peek";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

function forgetPlace() {
  for (const key of PLACE_KEYS) {
    Services.xulStore.removeValue(PLACE_STORE.doc, PLACE_STORE.id, key);
  }
}

/**
 * Runs `open`, and returns the Peek it opened, closed when the task ends.
 *
 * @param {Function} open
 * @returns {Promise<Window>}
 */
async function peekFrom(open) {
  const opened = BrowserTestUtils.waitForNewWindow({
    url: BROWSER_NEW_TAB_URL,
  });
  open();
  const win = await within(opened, 20_000, "the Peek");
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the Peek closing"
      );
    }
  });
  return win;
}

/**
 * An isolated workspace named Work, which this window shows until the task
 * ends.
 *
 * @returns {Promise<string>} its id.
 */
async function showIsolatedWorkspace() {
  const home = SvalWindowWorkspace.of(window).id;
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Work",
    isolated: true,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (SvalWindowWorkspace.of(window).id !== home) {
      await SvalWindowWorkspace.of(window).switchTo(home);
      await within(
        SvalPanel.observer.settled(),
        10_000,
        "SvalPanel.observer settling"
      );
      // A workspace with no tab of its own opens a blank one when the window
      // switches back to it.
      expectOpened(...gBrowser.tabs);
    }
    await removeWorkspace(id);
    await SvalPanel.refresh();
  });
  await SvalPanel.refresh();
  Assert.ok(
    await SvalWindowWorkspace.of(window).switchTo(id),
    "the window shows Work"
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  expectOpened(...gBrowser.tabs);
  return id;
}

add_task(async function the_file_menu_offers_new_peek_on_its_key() {
  const popup = document.getElementById("menu_FilePopup");
  popup.dispatchEvent(new Event("popupshowing"));
  const item = document.getElementById("sval-menu-new-peek");
  Assert.equal(item.parentNode, popup, "New Peek is in the File menu");
  Assert.equal(
    item.previousElementSibling.id,
    "menu_newPrivateWindow",
    "after New Private Window"
  );
  const key = document.getElementById(item.getAttribute("key"));
  Assert.equal(key.getAttribute("key"), "N", "on N");
  Assert.equal(key.getAttribute("modifiers"), "accel,alt", "with Accel+Alt");
  Assert.equal(
    item.getAttribute("acceltext"),
    ShortcutUtils.prettifyShortcut(key),
    "and names it"
  );

  const win = await peekFrom(() => item.doCommand());
  Assert.ok(isPeek(win), "it opens a Peek");
});

add_task(async function the_key_opens_an_empty_peek_in_no_workspace() {
  forgetPlace();
  const before = Object.keys(await nodes(SvalPanel.engine)).length;
  const win = await peekFrom(() =>
    EventUtils.synthesizeKey("n", { accelKey: true, altKey: true })
  );
  Assert.ok(isPeek(win), "a Peek");
  Assert.deepEqual(SvalPeek.windows(), [win], "the only one");
  await TestUtils.waitForCondition(
    () => win.gURLBar.focused,
    "with its address bar focused"
  );
  const tab = win.gBrowser.selectedTab;
  Assert.equal(tab.userContextId, 0, "in the shared jar, as the window's");

  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, PEEK_PAGE);
  await pageReady(tab.linkedBrowser, PEEK_PAGE);
  Assert.equal(
    Object.keys(await nodes(SvalPanel.engine)).length,
    before,
    "and the page is in no workspace"
  );
});

add_task(async function a_peek_from_an_isolated_workspace_uses_its_jar() {
  await showIsolatedWorkspace();
  const jar = gBrowser.defaultUserContextId;
  Assert.greater(jar, 0, "Work has a jar of its own");

  const win = await peekFrom(() => SvalPeek.openEmpty(window));
  const tab = win.gBrowser.selectedTab;
  Assert.equal(tab.userContextId, jar, "the Peek is signed in as Work");
  Assert.equal(
    win.gBrowser.defaultUserContextId,
    jar,
    "and a tab opened in it would be too"
  );

  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, PEEK_PAGE);
  await pageReady(tab.linkedBrowser, PEEK_PAGE);
  const another = await peekFrom(() => SvalPeek.openEmpty(win));
  Assert.equal(
    another.gBrowser.selectedTab.userContextId,
    jar,
    "a Peek from that Peek is signed in as Work as well"
  );
});

add_task(async function moving_it_to_a_shared_workspace_reloads_it_there() {
  const home = SvalWindowWorkspace.of(window).id;
  const homeName = SvalPanel.nodes[home]?.content?.name || "Untitled Workspace";
  await showIsolatedWorkspace();
  const win = await peekFrom(() => SvalPeek.openEmpty(window));
  const browser = win.gBrowser.selectedBrowser;
  BrowserTestUtils.startLoadingURIString(browser, PEEK_PAGE);
  await pageReady(browser, PEEK_PAGE);

  const doc = win.document;
  const menu = doc.getElementById("sval-peek-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  doc.getElementById("sval-peek-open-more").click();
  await within(shown, 10_000, "the menu of other workspaces");
  const row = [...menu.querySelectorAll(".sval-peek-menu-row")].find(each =>
    each
      .querySelector(".sval-peek-menu-label")
      .textContent.includes(workspaceTitle(homeName))
  );
  Assert.ok(row, "it offers the shared workspace");
  row.click();
  await TestUtils.waitForCondition(
    () => win.gDialogBox.dialog && !win.gDialogBox.dialog._isClosing,
    "the Peek asks before it reloads the page"
  );
  await dialogShown(win.gDialogBox.dialog, "the dialog");
  const question = win.gDialogBox.dialog._frame.contentDocument;
  const closed = BrowserTestUtils.domWindowClosed(win);
  question.querySelector('sval-button[data-button="ok"]').click();
  await within(closed, 10_000, "the Peek closing");

  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    home,
    "the window switched back"
  );
  const tab = expectOpened(gBrowser.selectedTab);
  await pageReady(tab.linkedBrowser, PEEK_PAGE);
  Assert.equal(tab.userContextId, 0, "and the page loaded in the shared jar");
});

add_task(async function a_peek_opens_where_the_last_one_closed() {
  forgetPlace();
  const first = await peekFrom(() => SvalPeek.openEmpty(window));
  const { availLeft, availTop } = first.screen;
  const place = {
    left: availLeft + 40,
    top: availTop + 50,
    // Wider than a Peek's minimum (`sval-peek.css`).
    width: 760,
    height: 520,
  };
  first.moveTo(place.left, place.top);
  first.resizeBy(
    place.width - first.innerWidth,
    place.height - first.innerHeight
  );
  await TestUtils.waitForCondition(
    () =>
      (ON_WAYLAND ||
        (first.screenX === place.left && first.screenY === place.top)) &&
      first.innerWidth === place.width &&
      first.innerHeight === place.height,
    "the user moves and sizes the Peek"
  );
  await within(BrowserTestUtils.closeWindow(first), 10_000, "it closing");

  const second = await peekFrom(() => SvalPeek.openEmpty(window));
  await TestUtils.waitForCondition(
    () =>
      (ON_WAYLAND ||
        (second.screenX === place.left && second.screenY === place.top)) &&
      second.innerWidth === place.width &&
      second.innerHeight === place.height,
    "the next Peek opens there, at that size"
  );
});

add_task(function a_place_off_the_screen_is_not_used() {
  const area = { left: 0, top: 0, width: 1440, height: 875 };
  const kept = { left: 100, top: 80, width: 600, height: 400 };
  Assert.deepEqual(nextPlace(area, null, kept), kept, "one on it is");
  Assert.notDeepEqual(
    nextPlace(area, null, { ...kept, left: 1600 }),
    { ...kept, left: 1600 },
    "one past its edge, on a screen since unplugged, is not"
  );
});

const EARLIER_PAGE = "https://example.com/browser/?earlier";

/**
 * Shift-click on Back in this window: a Peek with a copy of a tab on
 * `EARLIER_PAGE` then `PEEK_PAGE`, at `EARLIER_PAGE`, with Forward to
 * `PEEK_PAGE`. No browser window opens and no Workspace gains a node.
 *
 * @returns {Promise<{tab: Element, win: Window}>} the original and the Peek.
 */
async function shiftClickBack() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, EARLIER_PAGE),
    10_000,
    "the earlier page"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, PEEK_PAGE);
  await pageReady(tab.linkedBrowser, PEEK_PAGE);
  await within(SvalPanel.observer.settled(), 10_000, "observer settling");
  const before = Object.keys(await nodes(SvalPanel.engine)).sort();
  const windows = BrowserWindowTracker.orderedWindows.filter(w => !isPeek(w));

  const opened = BrowserTestUtils.domWindowOpenedAndLoaded();
  BrowserCommands.back(new MouseEvent("click", { shiftKey: true }));
  const win = await within(opened, 20_000, "a window opening");
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the Peek closing"
      );
    }
  });
  Assert.ok(isPeek(win), "the window is a Peek");
  const copy = win.gBrowser.selectedTab;
  await pageReady(copy.linkedBrowser, EARLIER_PAGE);
  Assert.ok(copy.linkedBrowser.canGoForward, "with the page after it");
  Assert.equal(
    tab.linkedBrowser.currentURI.spec,
    PEEK_PAGE,
    "the original stays where it was"
  );
  Assert.deepEqual(
    BrowserWindowTracker.orderedWindows.filter(w => !isPeek(w)),
    windows,
    "no browser window opens"
  );
  await within(SvalPanel.observer.settled(), 10_000, "observer settling");
  Assert.deepEqual(
    Object.keys(await nodes(SvalPanel.engine)).sort(),
    before,
    "and no Workspace gains a node"
  );
  return { tab, win };
}

add_task(async function shift_click_on_back_opens_the_page_in_a_peek() {
  const { tab, win } = await shiftClickBack();
  Assert.equal(
    win.gBrowser.selectedTab.userContextId,
    tab.userContextId,
    "signed in as the tab"
  );
});

add_task(async function from_an_isolated_workspace_it_keeps_its_sign_ins() {
  const work = await showIsolatedWorkspace();
  const { tab, win } = await shiftClickBack();
  Assert.greater(tab.userContextId, 0, "Work's tab is in Work's jar");
  Assert.equal(
    win.gBrowser.selectedTab.userContextId,
    tab.userContextId,
    "and the Peek is signed in as Work"
  );

  const open = win.document.getElementById("sval-peek-open-main");
  await TestUtils.waitForCondition(
    () => open.dataset.workspace === work,
    "the Peek offers to open in Work"
  );
  const closed = BrowserTestUtils.domWindowClosed(win);
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  open.click();
  const { target: moved } = await within(opened, 10_000, "a tab in Work");
  await within(closed, 10_000, "the Peek closing");
  expectOpened(moved);
  atTaskEnd(() => BrowserTestUtils.removeTab(moved));
  await pageReady(moved.linkedBrowser, EARLIER_PAGE);
  Assert.equal(moved.userContextId, tab.userContextId, "signed in as Work");
});
