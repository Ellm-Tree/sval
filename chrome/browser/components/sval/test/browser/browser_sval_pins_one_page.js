/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */
/* globals browser */

/**
 * A pin has one page per jar, across every workspace and every window (pins
 * spec §5): the workspaces that share a jar share the page, a workspace with
 * a jar of its own has a page of its own, and selecting the pin in another
 * window moves the page there. Whatever acts on the pin acts on that page.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

add_setup(pinsSetup);

const { unloadTabs } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTabActions.sys.mjs"
);
const { PromptTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PromptTestUtils.sys.mjs"
);

/**
 * @param {string} guid
 * @returns {object[]} the pin's pages, in every window.
 */
function pagesOf(guid) {
  return pinPagesEverywhere().filter(tab => pinGuidOf(tab) === guid);
}

/**
 * A workspace added to the document, removed when the task ends with the
 * window back on Home.
 *
 * @param {string} name
 * @param {object} [options]
 * @param {boolean} [options.isolated]
 * @returns {Promise<string>} its id.
 */
async function addWorkspace(name, { isolated = false } = {}) {
  const { engine, home } = pinsFixture;
  const id = await engine.mutate({
    kind: "addWorkspace",
    name,
    isolated,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    await showWorkspace(home);
    if ((await engine.tree()).nodes?.[id]) {
      await removeWorkspace(id);
    }
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * Opens a second window showing `workspace`, closed when the task ends.
 *
 * @param {string} workspace
 * @returns {Promise<Window>}
 */
async function windowShowing(workspace) {
  const opening = BrowserTestUtils.domWindowOpenedAndLoaded();
  SvalPanel.switcher.openInNewWindow(workspace);
  const win = await within(opening, 20_000, "the second window opening");
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the second window closing"
      );
    }
  });
  await TestUtils.waitForCondition(
    () =>
      SvalWindowWorkspace.of(win)?.id === workspace &&
      win.SvalPanel?.observer &&
      win.SvalPanel._els?.pins,
    "the second window shows the workspace"
  );
  await within(
    win.SvalPanel.observer.settled(),
    10_000,
    "the second window's observer settling"
  );
  return win;
}

add_task(async function workspaces_sharing_a_jar_share_the_pins_page() {
  const { home, work } = pinsFixture;
  const third = await addWorkspace("Third");
  const fourth = await addWorkspace("Fourth");
  const guid = await pinFavorite(PAGE, "Shared");
  expectWorkspaceTabs();
  const page = await clickTile(guid, PAGE);
  await SpecialPowers.spawn(page.linkedBrowser, [], () => {
    content.document.body.dataset.mark = "kept";
  });

  for (const id of [work, third, fourth]) {
    await showWorkspace(id);
    Assert.equal(
      await clickTile(guid, PAGE),
      page,
      "the pin shows the same page in every workspace sharing the jar"
    );
  }
  Assert.equal(
    await SpecialPowers.spawn(
      page.linkedBrowser,
      [],
      () => content.document.body.dataset.mark
    ),
    "kept",
    "the page is as it was left"
  );
  Assert.equal(pagesOf(guid).length, 1, "the pin has one page");
  await showWorkspace(home);
  assertOnePagePerPin();
});

add_task(async function an_isolated_workspace_has_a_page_of_its_own() {
  const { home } = pinsFixture;
  const isolated = await addWorkspace("Isolated", { isolated: true });
  const guid = await pinFavorite(PAGE, "Mail");
  expectWorkspaceTabs();
  const shared = await clickTile(guid, PAGE);

  await showWorkspace(isolated);
  const own = await clickTile(guid, PAGE);
  Assert.notEqual(own, shared, "the isolated workspace's pin has its own page");
  Assert.notEqual(
    own.userContextId,
    shared.userContextId,
    "in the workspace's own jar"
  );
  Assert.equal(pagesOf(guid).length, 2, "one page per jar");

  await showWorkspace(home);
  Assert.equal(
    await clickTile(guid, PAGE),
    shared,
    "back in Home, the pin shows the shared page"
  );
  assertOnePagePerPin();
});

/**
 * The page of a pin Home alone shows, opened in one window, stays loaded
 * there out of sight once that window moves to Work. A second window on Home
 * selects the pin: the page moves to it, so the pin has one page, and Put to
 * Sleep there unloads it.
 */
add_task(async function a_pins_page_moves_to_the_window_that_selects_it() {
  const { home, work, store } = pinsFixture;
  const guid = await pinFavorite(PAGE, "Home only");
  await store.setPinScope(guid, [home]);
  expectWorkspaceTabs();
  const page = await clickTile(guid, PAGE);
  await SpecialPowers.spawn(page.linkedBrowser, [], () => {
    content.document.body.dataset.mark = "moved";
  });
  await showWorkspace(work);
  Assert.ok(page.linkedPanel, "the page stays loaded out of sight");

  const other = await windowShowing(home);
  const tile = await TestUtils.waitForCondition(
    () =>
      other.SvalPanel._els.pins.querySelector(
        `button.sval-pin[data-key="pin:${guid}"]`
      ),
    "the second window's tile"
  );
  await clickOn(tile, "the tile in the second window");
  await TestUtils.waitForCondition(
    () => pinGuidOf(other.gBrowser.selectedTab) === guid,
    "the second window shows the pin's page"
  );
  const moved = other.gBrowser.selectedTab;
  Assert.deepEqual(pagesOf(guid), [moved], "the pin has one page, there");
  Assert.deepEqual(pinTabs(), [], "the first window holds none");
  Assert.equal(
    await SpecialPowers.spawn(
      moved.linkedBrowser,
      [],
      () => content.document.body.dataset.mark
    ),
    "moved",
    "the page moved with what it held"
  );

  await unloadTabs(other, [moved]);
  await TestUtils.waitForCondition(
    () => !moved.linkedPanel,
    "Put to Sleep unloads the page"
  );
  Assert.ok(
    pagesOf(guid).every(tab => !tab.linkedPanel),
    "no page of the pin is loaded in any window"
  );
  assertOnePagePerPin();
  // Home is the second window's until it closes.
  await within(
    BrowserTestUtils.closeWindow(other),
    10_000,
    "the second window closing"
  );
  await showWorkspace(home);
});

add_task(async function a_page_that_stays_open_is_still_its_pins() {
  await showWorkspace(pinsFixture.home);
  const guid = await pinFavorite(PAGE, "Draft");
  const page = await clickTile(guid, PAGE);
  await SpecialPowers.spawn(page.linkedBrowser, [], () => {
    content.onbeforeunload = event => event.preventDefault();
  });
  atTaskEnd(async () => {
    if (!page.closing && page.linkedBrowser) {
      await SpecialPowers.spawn(page.linkedBrowser, [], () => {
        content.onbeforeunload = null;
      });
    }
  });

  // The page has been used, so its handler may ask.
  await clickPage(page.linkedBrowser);
  // Firefox asks a page only once it has heard the page has a handler
  // (`gBrowser._hasBeforeUnload`).
  await TestUtils.waitForCondition(
    () => page.linkedBrowser.hasBeforeUnload,
    "Firefox knows the page asks to stay"
  );
  // Closing a tab waits for its page's answer (`gBrowser.removeTab` calls
  // `permitUnload`), so the answer is set up before the close.
  const answered = PromptTestUtils.waitForPrompt(page.linkedBrowser, {
    modalType: Services.prompt.MODAL_TYPE_CONTENT,
    promptType: "confirmEx",
  }).then(async dialog => {
    // The dialog is Firefox's own, whose buttons a headless window leaves
    // unfocusable to the accessibility API.
    AccessibilityUtils.setEnv({ focusableRule: false });
    try {
      await within(
        PromptTestUtils.handlePrompt(dialog, { buttonNumClick: 1 }),
        10_000,
        "the dialog closing once answered"
      );
    } finally {
      AccessibilityUtils.resetEnv();
    }
  });
  SvalPinPages.of(window).close(guid);
  await within(answered, 10_000, "Stay on Page");

  Assert.ok(!page.closing && page.isConnected, "the page stays open");
  Assert.equal(
    SvalPinPages.of(window).tabOf(guid),
    page,
    "and is still the pin's page"
  );
  Assert.equal(await clickTile(guid, PAGE), page, "which the pin selects");
  assertOnePagePerPin();
});

/**
 * @param {Document} doc about:processes' document.
 * @param {object} tab
 * @returns {Element|null} the cell about:processes names `tab` in, which a
 *   double-click goes to (`Control`'s `dblclick` listener).
 */
function processRowOf(doc, tab) {
  return (
    [...doc.querySelectorAll("#process-tbody .tab")].find(
      cell => cell.parentNode.win?.tab?.tab === tab
    ) ?? null
  );
}

/**
 * Double-clicks `tab`'s row in about:processes, as Firefox's own test of the
 * page does.
 *
 * @param {Element} browser about:processes' browser.
 * @param {object} tab
 */
async function doubleClickRowOf(browser, tab) {
  const doc = browser.contentDocument;
  const row = await TestUtils.waitForCondition(
    () => processRowOf(doc, tab),
    "about:processes lists the tab"
  );
  row.dispatchEvent(
    new browser.contentWindow.MouseEvent("dblclick", {
      bubbles: true,
      cancelable: true,
      view: browser.contentWindow,
    })
  );
}

add_task(async function about_processes_goes_to_a_tab_in_its_workspace() {
  const { home, work, store } = pinsFixture;
  expectWorkspaceTabs();
  await showWorkspace(home);
  const guid = await pinFavorite(PAGE, "Listed");
  await store.setPinScope(guid, [home]);
  const homeTab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE2),
    10_000,
    "a tab of Home's"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const page = await clickTile(guid, PAGE);
  await showWorkspace(work);

  const viewer = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:processes"),
    10_000,
    "about:processes opening in Work"
  );
  await doubleClickRowOf(viewer.linkedBrowser, page);
  await TestUtils.waitForCondition(
    () =>
      SvalWindowWorkspace.of(window).id === home && selectedPinGuid() === guid,
    "the pin's page shows in Home, with its pin selected"
  );

  await showWorkspace(work);
  await selectTab(viewer);
  await doubleClickRowOf(viewer.linkedBrowser, homeTab);
  await TestUtils.waitForCondition(
    () =>
      SvalWindowWorkspace.of(window).id === home &&
      gBrowser.selectedTab === homeTab,
    "Home's tab shows in Home"
  );
  await showWorkspace(work);
  BrowserTestUtils.removeTab(viewer);
  await showWorkspace(home);
  BrowserTestUtils.removeTab(homeTab);
  assertOnePagePerPin();
});

/**
 * @param {Window} win
 * @param {string} guid
 * @returns {Element|null} the pin's tile in `win`'s row.
 */
function tileIn(win, guid) {
  return win.SvalPanel._els.pins.querySelector(
    `button.sval-pin[data-key="pin:${guid}"]`
  );
}

/**
 * Clicks the pin's tile in `win` and waits for the window to show the pin
 * selected.
 *
 * @param {Window} win
 * @param {string} guid
 */
async function clickTileIn(win, guid) {
  const tile = await TestUtils.waitForCondition(
    () => tileIn(win, guid),
    "the pin's tile in the window"
  );
  await clickOn(tile, "the pin's tile");
  await TestUtils.waitForCondition(
    () => pinGuidOf(win.gBrowser.selectedTab) === guid,
    "the window shows the pin selected"
  );
}

/**
 * Two windows on Workspaces that share a jar. The pin's page on screen in
 * the second leaves it when the first selects the pin: the second keeps the
 * pin selected and shows the page's last frame, until it comes to the front
 * and takes the page back. The pin has one live page throughout.
 */
add_task(async function a_page_on_screen_elsewhere_leaves_its_last_frame() {
  const { home, work } = pinsFixture;
  const { SessionStore } = ChromeUtils.importESModule(
    "resource:///modules/sessionstore/SessionStore.sys.mjs"
  );
  await showWorkspace(home);
  const other = await windowShowing(work);
  const guid = await pinFavorite(PAGE, "Mail");
  await clickTileIn(other, guid);
  const [page] = pagesOf(guid);
  await pageReady(page.linkedBrowser, PAGE);
  Assert.equal(page.documentGlobal, other, "the page is in the second window");

  // Clicking in this window brings it to the front, as a person's click does.
  await within(SimpleTest.promiseFocus(window), 10_000, "this window");
  await clickTile(guid, PAGE);
  await TestUtils.waitForCondition(
    () => isStandIn(other.gBrowser.selectedTab),
    "the second window shows the pin's stand-in"
  );
  const standIn = other.gBrowser.selectedTab;
  Assert.equal(pinGuidOf(standIn), guid, "for the pin");
  Assert.equal(
    SvalPinPages.of(other).selectedGuid,
    guid,
    "the second window keeps the pin selected"
  );
  Assert.ok(
    standIn.linkedBrowser.parentNode.querySelector("img.sval-pin-stand-in"),
    "showing the page's last frame"
  );
  Assert.equal(pagesOf(guid).length, 1, "the pin has one live page");
  Assert.equal(pagesOf(guid)[0].documentGlobal, window, "here");
  const saved = SessionStore.getWindowState(other).windows[0].tabs;
  Assert.equal(
    saved.length,
    other.gBrowser.tabs.filter(tab => !isPin(tab)).length,
    "the session saves no stand-in"
  );

  await within(SimpleTest.promiseFocus(other), 10_000, "the second window");
  await TestUtils.waitForCondition(
    () =>
      isPinPage(other.gBrowser.selectedTab) &&
      pinGuidOf(other.gBrowser.selectedTab) === guid,
    "the page comes back to the second window"
  );
  Assert.ok(standIn.closing || !standIn.isConnected, "its stand-in gone");
  Assert.equal(pagesOf(guid).length, 1, "still one live page");
  await TestUtils.waitForCondition(
    () => isStandIn(gBrowser.selectedTab),
    "this window shows the stand-in in turn"
  );

  await within(SimpleTest.promiseFocus(window), 10_000, "this window");
  await TestUtils.waitForCondition(
    () => isPinPage(gBrowser.selectedTab),
    "the page comes back here"
  );
  const kept = other.gBrowser.selectedTab;
  Assert.ok(isStandIn(kept), "the second window shows the stand-in");
  const tab = other.gBrowser.tabs.find(each => !isPin(each) && !each.hidden);
  await selectTab(tab);
  await TestUtils.waitForCondition(
    () => kept.closing || !kept.isConnected,
    "a stand-in closes as its window selects another tab"
  );
  assertOnePagePerPin();
  await within(
    BrowserTestUtils.closeWindow(other),
    10_000,
    "the second window closing"
  );
});

/**
 * An extension in this window goes to a pin's page the Workspace it shows
 * does not show: the window goes to the Workspace that does, as for a tab of
 * another Workspace.
 */
add_task(async function an_extension_goes_to_a_pins_page_in_its_workspace() {
  const { home, work, store } = pinsFixture;
  expectWorkspaceTabs();
  await showWorkspace(home);
  const guid = await pinFavorite(PAGE, "Extension");
  await store.setPinScope(guid, [home]);
  await clickTile(guid, PAGE);

  const extension = ExtensionTestUtils.loadExtension({
    manifest: { permissions: ["tabs"] },
    background() {
      browser.test.onMessage.addListener(async (how, url) => {
        const [tab] = await browser.tabs.query({ url });
        if (how === "update") {
          await browser.tabs.update(tab.id, { active: true });
        } else {
          await browser.tabs.highlight({
            windowId: tab.windowId,
            tabs: [tab.index],
          });
        }
        browser.test.sendMessage("done");
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  for (const how of ["update", "highlight"]) {
    await showWorkspace(work);
    extension.sendMessage(how, PAGE);
    await within(extension.awaitMessage("done"), 10_000, `tabs.${how}`);
    await TestUtils.waitForCondition(
      () =>
        SvalWindowWorkspace.of(window).id === home &&
        selectedPinGuid() === guid,
      `tabs.${how} shows the page in Home, with its pin selected`
    );
  }
  await within(extension.unload(), 10_000, "the extension unloading");
  assertOnePagePerPin();
});

add_task(async function deleting_the_last_workspace_to_show_a_page_closes_it() {
  const { home } = pinsFixture;
  expectWorkspaceTabs();
  const isolated = await addWorkspace("Gone", { isolated: true });
  const guid = await pinFavorite(PAGE, "Isolated");
  await showWorkspace(isolated);
  const page = await clickTile(guid, PAGE);
  await showWorkspace(home);
  Assert.ok(page.linkedPanel, "the page stays loaded out of sight");

  await removeWorkspace(isolated);
  await SvalPanel.refresh();
  await TestUtils.waitForCondition(
    () => page.closing || !page.isConnected,
    "deleting its Workspace closes the page at once"
  );
  assertOnePagePerPin();
});
