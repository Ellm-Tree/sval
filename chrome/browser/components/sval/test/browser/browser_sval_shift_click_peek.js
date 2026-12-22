/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * Shift opens a page in a Peek, beside what the user is doing, where Firefox
 * opens a new window: a link Shift-clicked, a page's `window.open` while
 * Shift is held, the page menu's Open Link in Peek, a row of the Launcher,
 * History or the History menu, a pinned Favorite, the Home button and Open
 * Image in New Tab. The Peek is in no Workspace, so no window opens on a
 * Workspace and no Workspace gains a tab. It is signed in as the page it
 * came from: an isolated Workspace's jar, and a private window's session.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const { PAGE_MENU_ID, PEEK_LINK_ITEM_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPageMenu.sys.mjs"
);
const { PINS_ROOT } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
);

const LINKS_PAGE = ROOT + "sval_shift_peek.html";
const IMAGE = ROOT + "sval_element_picker_image.sjs?same";

add_setup(failOnConsoleErrors);
add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * @returns {Promise<number>} how many nodes the tree holds, once this
 *   window's observer has written what it saw.
 */
async function nodeCount() {
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  return Object.keys(await nodes(SvalPanel.engine)).length;
}

/**
 * Runs `action`, and returns the one window it opens once that window has
 * loaded `url`, closed when the task ends. Every window that opens before
 * then counts, so a second one fails the task.
 *
 * @param {Function} action
 * @param {string} url
 * @returns {Promise<Window>}
 */
async function windowAfter(action, url) {
  const opened = [];
  const observer = (subject, topic) => {
    if (topic === "domwindowopened") {
      opened.push(subject);
    }
  };
  Services.ww.registerNotification(observer);
  atTaskEnd(() => Services.ww.unregisterNotification(observer));
  await action();
  await TestUtils.waitForCondition(() => opened.length, "a window opens");
  const win = expectOpened(opened[0]);
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    }
  });
  await TestUtils.waitForCondition(
    () => win.gBrowserInit?.delayedStartupFinished,
    "the window starts"
  );
  await pageReady(win.gBrowser.selectedBrowser, url);
  Assert.deepEqual(opened, [win], "one window opened");
  return win;
}

/**
 * Checks that `win` is a Peek holding `url` alone, in jar `jar`.
 *
 * @param {Window} win
 * @param {string} url
 * @param {number} jar
 */
function isPeekOn(win, url, jar) {
  Assert.ok(SvalPeek.isPeek(win), "a Peek opened");
  Assert.equal(win.gBrowser.tabs.length, 1, "with one page");
  Assert.equal(
    win.gBrowser.selectedBrowser.currentURI.spec,
    url,
    "the page asked for"
  );
  Assert.equal(win.gBrowser.selectedTab.userContextId, jar, "in its jar");
}

/**
 * An isolated workspace, which this window shows until the task ends.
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
      await within(SvalPanel.observer.settled(), 10_000, "the observer");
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
  await within(SvalPanel.observer.settled(), 10_000, "the observer");
  expectOpened(...gBrowser.tabs);
  return id;
}

/**
 * Presses and releases the mouse at `selector`'s centre in `browser`'s page
 * with `modifiers` held, which the page takes as a click. `clickOn` reads
 * the window's own document, which holds no page's element.
 *
 * @param {string} selector
 * @param {object} modifiers
 * @param {Element} browser
 */
async function clickInPage(selector, modifiers, browser) {
  for (const type of ["mousedown", "mouseup"]) {
    await BrowserTestUtils.synthesizeMouseAtCenter(
      selector,
      { type, ...modifiers },
      browser
    );
  }
}

add_task(async function a_shift_clicked_link_opens_a_peek() {
  const tab = await openPage(LINKS_PAGE);
  const before = await nodeCount();
  for (const [selector, url] of [
    ["#link", PAGE2],
    ["#blank", PAGE2 + "?blank"],
  ]) {
    const peek = await windowAfter(
      () => clickInPage(selector, { shiftKey: true }, tab.linkedBrowser),
      url
    );
    isPeekOn(peek, url, 0);
    Assert.equal(gBrowser.selectedTab, tab, "the page stays in front here");
    Assert.equal(gBrowser.tabs.length, 2, "and no tab opens here");
    await within(BrowserTestUtils.closeWindow(peek), 10_000, "Peek closing");
  }
  Assert.equal(await nodeCount(), before, "no Workspace gained a tab");
});

add_task(async function a_page_opened_while_shift_is_held_is_a_peek() {
  const tab = await openPage(LINKS_PAGE);
  const before = await nodeCount();
  const url = PAGE2 + "?opened";
  const peek = await windowAfter(
    () => clickInPage("#open", { shiftKey: true }, tab.linkedBrowser),
    url
  );
  isPeekOn(peek, url, 0);
  Assert.ok(
    SvalPeek.windows().includes(peek),
    "counted among the Peeks, as its switcher lists them"
  );
  Assert.equal(gBrowser.tabs.length, 2, "no tab opens here");
  Assert.equal(await nodeCount(), before, "no Workspace gained a tab");
});

add_task(async function an_isolated_workspaces_link_peeks_in_its_jar() {
  await showIsolatedWorkspace();
  const jar = gBrowser.defaultUserContextId;
  Assert.notEqual(jar, 0, "Work has a jar of its own");
  const tab = await openPage(LINKS_PAGE);
  Assert.equal(tab.userContextId, jar, "the page is in Work's jar");
  const peek = await windowAfter(
    () => clickInPage("#link", { shiftKey: true }, tab.linkedBrowser),
    PAGE2
  );
  isPeekOn(peek, PAGE2, jar);
});

add_task(async function a_private_windows_link_opens_a_private_peek() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "it closing")
  );
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  const tab = await openPage(LINKS_PAGE, win);
  const peek = await windowAfter(
    () => clickInPage("#link", { shiftKey: true }, tab.linkedBrowser),
    PAGE2
  );
  isPeekOn(peek, PAGE2, win.gBrowser.defaultUserContextId);
  Assert.ok(PrivateBrowsingUtils.isWindowPrivate(peek), "a private Peek");
  Assert.equal(SvalPeek.homeOf(peek), win, "in the window's session");
});

add_task(async function the_page_menu_opens_a_link_in_a_peek() {
  const tab = await openPage(LINKS_PAGE);
  const before = await nodeCount();
  const menu = document.getElementById(PAGE_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#link",
    { type: "contextmenu", button: 2 },
    tab.linkedBrowser
  );
  await within(shown, 10_000, "the page menu");
  const item = document.getElementById(PEEK_LINK_ITEM_ID);
  Assert.ok(!item.hidden, "it offers Open Link in Peek");
  Assert.ok(
    !document.getElementById("context-openlink"),
    "and no Open Link in New Window"
  );
  const peek = await windowAfter(() => menu.activateItem(item), PAGE2);
  isPeekOn(peek, PAGE2, 0);
  Assert.equal(await nodeCount(), before, "no Workspace gained a tab");
});

add_task(async function shift_with_open_image_opens_it_in_a_peek() {
  const tab = await openPage(LINKS_PAGE);
  const menu = document.getElementById(PAGE_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#image",
    { type: "contextmenu", button: 2 },
    tab.linkedBrowser
  );
  await within(shown, 10_000, "the page menu");
  const peek = await windowAfter(
    () =>
      menu.activateItem(document.getElementById("context-viewimage"), {
        shiftKey: true,
      }),
    IMAGE
  );
  isPeekOn(peek, IMAGE, 0);
});

add_task(async function shift_click_on_home_opens_the_home_page_in_a_peek() {
  // Home is disabled on the home page itself.
  await openPage(PAGE2);
  const button = document.getElementById("home-button");
  const home = window.HomePage.get(window).split("|")[0];
  const before = await nodeCount();
  const peek = await windowAfter(
    () => clickOn(button, "Home", { shiftKey: true }),
    home
  );
  isPeekOn(peek, home, 0);
  Assert.equal(await nodeCount(), before, "no Workspace gained a tab");
});

add_task(async function a_history_menu_page_opens_in_a_peek_with_shift() {
  await visit([{ uri: PAGE2, title: "Shift history page" }]);
  const popup = document.getElementById("historyMenuPopup");
  popup.dispatchEvent(new Event("popupshowing"));
  const item = await TestUtils.waitForCondition(
    () => popup.querySelector(`:scope > [data-page="${PAGE2}"]`),
    "the History menu lists the page"
  );
  const peek = await windowAfter(
    () =>
      item.dispatchEvent(
        new MouseEvent("command", { bubbles: true, shiftKey: true })
      ),
    PAGE2
  );
  isPeekOn(peek, PAGE2, 0);
});

add_task(async function a_history_row_opens_in_a_peek_with_shift() {
  await showIsolatedWorkspace();
  const jar = gBrowser.defaultUserContextId;
  await visit([{ uri: PAGE2, title: "Shift history row" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${PAGE2}`, "the page's row");
  const peek = await windowAfter(() => clickIn(row, { shiftKey: true }), PAGE2);
  isPeekOn(peek, PAGE2, jar);
});

add_task(async function a_pinned_favorite_opens_in_a_peek_with_shift() {
  const { store } = await favoritesFixture();
  const [guid] = await store.insertTree([{ url: PAGE2, title: "Second" }]);
  await store.move(guid, PINS_ROOT, undefined, { undoable: false });
  const tab = await openPage("about:home");
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    ContentTaskUtils.waitForCondition(
      () => content.document.querySelector(".fav-row .fav-tile"),
      "the row shows the pin"
    ).then(() => undefined)
  );
  const before = await nodeCount();
  const peek = await windowAfter(
    () =>
      clickInPage(".fav-row .fav-tile", { shiftKey: true }, tab.linkedBrowser),
    PAGE2
  );
  isPeekOn(peek, PAGE2, 0);
  Assert.ok(gBrowser.tabs.includes(tab), "the home page stays");
  Assert.equal(await nodeCount(), before, "no Workspace gained a tab");
});

add_task(async function shift_click_on_back_opens_the_previous_page() {
  const tab = await openPage(PAGE);
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, PAGE2);
  await pageReady(tab.linkedBrowser, PAGE2);
  const opened = [];
  const observer = (subject, topic) => {
    if (topic === "domwindowopened") {
      opened.push(expectOpened(subject));
    }
  };
  Services.ww.registerNotification(observer);
  atTaskEnd(async () => {
    Services.ww.unregisterNotification(observer);
    for (const win of opened.filter(w => !w.closed)) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    }
  });
  await clickOn(document.getElementById("back-button"), "Back", {
    shiftKey: true,
  });
  await TestUtils.waitForCondition(
    () =>
      opened.some(win =>
        win.gBrowser?.tabs.some(t => t.linkedBrowser.currentURI.spec === PAGE)
      ),
    "the previous page opens in a window of its own"
  );
  Assert.equal(tab.linkedBrowser.currentURI.spec, PAGE2, "this tab stays");
});

add_task(async function an_isolated_tabs_page_window_keeps_its_jar_to_itself() {
  const opened = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, LINKS_PAGE),
    10_000,
    "the tab opening"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer");
  const id = SvalPanel.observer.nodeIdFor(opened);
  await isolateFromRow(id);
  await within(SvalPanel.observer.settled(), 10_000, "the observer");
  let tab;
  await TestUtils.waitForCondition(() => {
    tab = SvalPanel.observer.tabFor(id);
    return tab && tab.userContextId !== 0;
  }, "the tab reopens in a jar of its own");
  expectOpened(tab);
  await pageReady(tab.linkedBrowser, LINKS_PAGE);
  const island = tab.userContextId;
  const url = PAGE2 + "?opened";
  const peek = await windowAfter(
    () => clickInPage("#open", { shiftKey: true }, tab.linkedBrowser),
    url
  );
  isPeekOn(peek, url, island);
  await within(SimpleTest.promiseFocus(peek), 10_000, "the Peek's focus");
  const next = await windowAfter(
    () => keyOn(peek, "t", "the Peek", { accelKey: true }),
    peek.BROWSER_NEW_TAB_URL
  );
  Assert.ok(SvalPeek.isPeek(next), "a new tab there is a Peek of its own");
  Assert.equal(
    next.gBrowser.selectedTab.userContextId,
    gBrowser.defaultUserContextId,
    "in the window's jar, without the isolated tab's sign-ins"
  );
});

add_task(async function a_private_popups_page_window_never_strands_a_peek() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    }
  });
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  const tab = await openPage(LINKS_PAGE, win);
  const popup = await windowAfter(
    () => clickInPage("#popup", {}, tab.linkedBrowser),
    LINKS_PAGE
  );
  Assert.ok(!popup.toolbar.visible, "the page opened a popup");
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  const url = PAGE2 + "?opened";
  const opened = await windowAfter(
    () =>
      clickInPage("#open", { shiftKey: true }, popup.gBrowser.selectedBrowser),
    url
  );
  Assert.ok(
    !SvalPeek.isPeek(opened) || SvalPeek.homeOf(opened),
    "no Peek opens without a window to open its page in"
  );
});
