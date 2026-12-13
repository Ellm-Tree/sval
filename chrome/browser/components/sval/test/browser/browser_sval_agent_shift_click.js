/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */

/**
 * Shift opens a page in a Peek, which is in no Workspace, so a page opened
 * from an agent's tab never takes it: a link the user Shift-clicks there,
 * having taken control, opens as a tab in the agent's own window and
 * Workspace, and the page menu offers no Peek there.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_take_control_helpers.js",
  this
);

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { PAGE_MENU_ID, PEEK_LINK_ITEM_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPageMenu.sys.mjs"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

/**
 * Records every window that opens until the task ends.
 *
 * @returns {Window[]}
 */
function windowsOpening() {
  const opened = [];
  const observer = (subject, topic) => {
    if (topic === "domwindowopened") {
      opened.push(subject);
    }
  };
  Services.ww.registerNotification(observer);
  atTaskEnd(() => Services.ww.unregisterNotification(observer));
  return opened;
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

/**
 * A page the user opens with Shift from Sval's own controls in the agent's
 * window, such as Home, is the user's: it opens in a Peek in the shared
 * jar, and the agent's Workspace gains no tab.
 */
add_task(async function the_users_shift_click_in_an_agents_window_peeks() {
  const { SvalPeek } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
  );
  const { win, tabs, agent, browser } = await layerSetup({
    isolated: true,
  });
  const agentJar = win.gBrowser.defaultUserContextId;
  Assert.notEqual(agentJar, 0, "the agent's Workspace has a jar of its own");
  await takeControlOf(win, browser);
  const before = (await tabs.listTabs(agent.workspaceId)).length;
  const strays = strayNodes(agent);
  const opened = [];
  const observer = (subject, topic) => {
    if (topic === "domwindowopened") {
      opened.push(expectOpened(subject));
    }
  };
  Services.ww.registerNotification(observer);
  atTaskEnd(async () => {
    Services.ww.unregisterNotification(observer);
    for (const w of opened.filter(o => !o.closed)) {
      await within(BrowserTestUtils.closeWindow(w), 10_000, "it closing");
    }
  });
  const home = win.HomePage.get(win).split("|")[0];
  await clickOn(win.document.getElementById("home-button"), "Home", {
    shiftKey: true,
  });
  await TestUtils.waitForCondition(() => opened.length, "a window opens");
  const peek = opened[0];
  await TestUtils.waitForCondition(
    () => peek.gBrowserInit?.delayedStartupFinished,
    "the window starts"
  );
  await pageReady(peek.gBrowser.selectedBrowser, home);
  Assert.ok(SvalPeek.isPeek(peek), "a Peek opened");
  Assert.equal(
    peek.gBrowser.selectedTab.userContextId,
    0,
    "in the shared jar, without the agent's sign-ins"
  );
  await within(win.SvalPanel.observer.settled(), 10_000, "its observer");
  Assert.equal(
    (await tabs.listTabs(agent.workspaceId)).length,
    before,
    "the agent's Workspace gained no tab"
  );
  Assert.deepEqual(strays.filed, [], "no tab was filed anywhere");
});

add_task(async function a_shift_clicked_link_stays_in_the_agents_workspace() {
  const { win, call, tab, tabs, agent } = await layerSetup();
  await call("navigate_tab", { tab, to: LINKS });
  const { browser } = await tabs.tabIn(agent, tab);
  await takeControlOf(win, browser);
  const windows = windowsOpening();
  const strays = strayNodes(agent);
  const opened = BrowserTestUtils.waitForEvent(
    win.gBrowser.tabContainer,
    "TabOpen"
  );
  await clickInPage("#allowed-tab", { shiftKey: true }, browser);
  const born = expectOpened(
    (await within(opened, 10_000, "a tab opening")).target
  );
  await within(
    BrowserTestUtils.browserLoaded(born.linkedBrowser, false, PAGE2),
    10_000,
    "the tab's load"
  );
  Assert.equal(born.documentGlobal, win, "in the agent's own window");
  await within(win.SvalPanel.observer.settled(), 10_000, "its observer");
  Assert.deepEqual(windows, [], "no window, and no Peek, opened");
  Assert.deepEqual(strays, [], "no tab was filed outside its workspace");
});

add_task(async function the_page_menu_offers_no_peek_in_an_agents_tab() {
  const { win, call, tab, tabs, agent } = await layerSetup();
  await call("navigate_tab", { tab, to: LINKS });
  const { browser } = await tabs.tabIn(agent, tab);
  await takeControlOf(win, browser);
  const menu = win.document.getElementById(PAGE_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#allowed-tab",
    { type: "contextmenu", button: 2 },
    browser
  );
  await within(shown, 10_000, "the page menu");
  atTaskEnd(() => menu.hidePopup());
  Assert.ok(
    win.document.getElementById("context-openlinkintab").checkVisibility(),
    "the menu is a link's"
  );
  Assert.ok(
    !win.document.getElementById(PEEK_LINK_ITEM_ID).checkVisibility(),
    "with no Open Link in Peek"
  );
});
