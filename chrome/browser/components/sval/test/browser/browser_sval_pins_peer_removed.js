/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * A pin's page that asks to stay shows its leave prompt when another device
 * removes its pin or its workspace, however slowly it answers. Stay on Page
 * keeps the page as a tab with a row, and Leave closes it.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

let twoDevices;
add_setup(pinsSetup);
add_setup(async () => {
  twoDevices = await pinsOnTwoDevices();
});

const { SYNC_DOCUMENT } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { giveBack, isUserEntry, isUserInControl } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
);
const { PromptTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PromptTestUtils.sys.mjs"
);

/** What the page holds that a reload would lose. */
const DRAFT = "typed and not sent";

/**
 * A pin's page holding a draft, which asks to stay. It answers later than
 * Firefox waits before closing a tab (`dom.beforeunload_timeout_ms`).
 *
 * @param {string} name Distinguishes the task's pin.
 * @returns {Promise<{guid: string, tab: object}>}
 */
async function pinAskingToStay(name) {
  const url = `${PAGE}?${name}`;
  const guid = await pinFavorite(url, name);
  const tab = await clickTile(guid, url);
  await makePageAsk(tab);
  return { guid, tab };
}

/**
 * Gives the page in `tab` a draft and a leave handler that answers later than
 * Firefox waits before closing a tab (`dom.beforeunload_timeout_ms`) and
 * asks to stay.
 *
 * @param {object} tab
 */
async function makePageAsk(tab) {
  const busyMs =
    Services.prefs.getIntPref("dom.beforeunload_timeout_ms") + 1000;
  await SpecialPowers.spawn(tab.linkedBrowser, [busyMs, DRAFT], (ms, draft) => {
    content.document.body.dataset.draft = draft;
    content.onbeforeunload = event => {
      const until = Date.now() + ms;
      while (Date.now() < until) {
        // The page is busy.
      }
      event.preventDefault();
    };
  });
  // The page has been used, so its handler may ask.
  await clickPage(tab.linkedBrowser);
}

/**
 * An agent's workspace in the document, as pairing makes one, left again
 * when the task ends.
 *
 * @returns {Promise<string>} its id.
 */
async function agentWorkspace() {
  const { engine, home } = pinsFixture;
  const id = await engine.mutate({
    kind: "addAgentWorkspace",
    name: "Test Agent",
    agentLabel: "Test Agent",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    await showWorkspace(home);
    await engine.mutate({ kind: "remove", id, now: Date.now() });
  });
  return id;
}

/**
 * A tab of the shown workspace in front, so the pin's page is behind it.
 *
 * @returns {Promise<object>} the tab.
 */
async function tabInFront() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE2),
    10_000,
    "the load of the tab in front"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  return tab;
}

/**
 * Sends this device's changes to the folder, and `there` takes them.
 *
 * @param {object} devices As `pinsOnTwoDevices` returns them.
 * @param {string} document The document `there` reads.
 */
async function send(devices, document) {
  const { here, there } = devices;
  await within(here.syncWithFolder(), 20_000, "this profile's pass");
  await within(there.sync(document), 20_000, "the other device's pass");
}

/**
 * `there` publishes `removal`, a pass here brings it in, and the page in
 * `tab` asks whether to leave: answers it.
 *
 * @param {object} devices As `pinsOnTwoDevices` returns them.
 * @param {object} removal The other device's mutation.
 * @param {string} document The document `there` publishes it in.
 * @param {object} tab The tab whose page asks.
 * @param {number} button As `PromptTestUtils.handlePrompt` numbers the
 *   buttons: 0 leaves, 1 stays.
 */
async function removeThereAndAnswer(devices, removal, document, tab, button) {
  const { here, there } = devices;
  const asked = PromptTestUtils.waitForPrompt(tab.linkedBrowser, {
    modalType: Services.prompt.MODAL_TYPE_CONTENT,
    promptType: "confirmEx",
  });
  await there.mutate(removal);
  await within(there.sync(document), 20_000, "the other device's pass");
  await within(here.syncWithFolder(), 20_000, "this profile's pass");
  const dialog = await within(asked, 20_000, "the page asks to stay");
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

/**
 * The other device deletes the pin `guid`, and this one answers its page.
 *
 * @param {object} devices
 * @param {string} guid
 * @param {object} tab
 * @param {number} button
 */
async function deletePinThere(devices, guid, tab, button) {
  await send(devices, PINS_TREE);
  const id = await devices.there.favoriteId(guid);
  await removeThereAndAnswer(
    devices,
    { kind: "remove", document: "favorites", id, now: Date.now() },
    PINS_TREE,
    tab,
    button
  );
}

/**
 * Waits for `tab` to be an ordinary tab of `workspace` with a row, its page
 * as it was.
 *
 * @param {object} tab
 * @param {string} workspace
 * @returns {Promise<string>} its node id.
 */
async function keptAsTab(tab, workspace) {
  await TestUtils.waitForCondition(async () => {
    const id = taggedId(tab);
    return (
      id && (await nodes(SvalPanel.engine))[id]?.placement.parent === workspace
    );
  }, "the page is a tab of its workspace");
  const id = taggedId(tab);
  atTaskEnd(async () => {
    await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
      content.onbeforeunload = null;
    });
  });
  Assert.ok(!tab.closing && tab.isConnected, "the page's tab is open");
  Assert.ok(!isPin(tab), "and is no pin's page");
  Assert.equal(
    await SpecialPowers.spawn(
      tab.linkedBrowser,
      [],
      () => content.document.body.dataset.draft
    ),
    DRAFT,
    "holding what it held"
  );
  return id;
}

add_task(async function a_peer_delete_of_a_pin_asks_its_slow_page() {
  const { home } = pinsFixture;
  const stays = await pinAskingToStay("stays");
  await tabInFront();

  await deletePinThere(twoDevices, stays.guid, stays.tab, 1);
  const id = await keptAsTab(stays.tab, home);
  await TestUtils.waitForCondition(() => SvalPanel._rowFor(id), "with a row");
  Assert.ok(!tileOf(stays.guid), "and the pin is gone");

  const leaves = await pinAskingToStay("leaves");
  await tabInFront();
  const closed = BrowserTestUtils.waitForEvent(leaves.tab, "TabClose");
  await deletePinThere(twoDevices, leaves.guid, leaves.tab, 0);
  await within(closed, 10_000, "leaving closes the page");
});

add_task(
  async function a_peer_delete_of_a_left_workspaces_pin_keeps_it_there() {
    const { home, work } = pinsFixture;
    expectWorkspaceTabs();
    await showWorkspace(work);
    const { guid, tab } = await pinAskingToStay("left");
    await showWorkspace(home);
    const front = gBrowser.selectedTab;

    await deletePinThere(twoDevices, guid, tab, 1);
    const id = await keptAsTab(tab, work);

    await selectTab(front);
    await TestUtils.waitForCondition(
      () => tab.hidden,
      "Home's window leaves the tab of Work out"
    );
    await showWorkspace(work);
    await TestUtils.waitForCondition(() => SvalPanel._rowFor(id), "Work's row");
    Assert.ok(!tab.hidden, "and Work shows its tab");
    await showWorkspace(home);
  }
);

/**
 * A tab of the workspace the window shows, holding a draft, whose page asks
 * to stay as a pin's page does (`pinAskingToStay`).
 *
 * @param {string} name Distinguishes the task's tab.
 * @returns {Promise<{tab: object}>}
 */
async function tabAskingToStay(name) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, `${PAGE}?${name}`),
    10_000,
    "the load of the tab asking to stay"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  // Pages visited before, which are the user's history.
  for (const visited of [`${PAGE2}?one`, `${PAGE2}?two`]) {
    BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, visited);
    await within(
      BrowserTestUtils.browserLoaded(tab.linkedBrowser, false, visited),
      10_000,
      "a page visited earlier"
    );
  }
  await makePageAsk(tab);
  return { tab };
}

/**
 * Another device deletes a workspace of this one's holding a page that asks
 * to stay, while the window shows `shown`, and the user stays on the page.
 *
 * @param {object} options
 * @param {(name: string) => Promise<{tab: object}>} options.open Opens the
 *   page in the workspace the window shows.
 * @param {() => Promise<string>} options.after Shows the workspace the
 *   window is on when the other device's delete arrives, and gives its id.
 * @param {boolean} [options.isolated] Whether the workspace has a jar of its
 *   own. A pin's page goes with a workspace only then: the workspaces that
 *   share a jar share the page (pins spec §5).
 * @returns {Promise<{tab: object, shown: string}>}
 */
async function stayOnPageOfDeletedWorkspace({ open, after, isolated = false }) {
  const { engine } = pinsFixture;
  const before = new Set(Object.keys((await engine.tree()).nodes ?? {}));
  atTaskEnd(async () => {
    const held = (await engine.tree()).nodes ?? {};
    for (const [id, node] of Object.entries(held)) {
      if (node.kind === "tab" && !before.has(id)) {
        await engine.mutate({ kind: "remove", id, now: Date.now() });
      }
    }
  });
  const gone = await engine.mutate({
    kind: "addWorkspace",
    name: "Gone",
    isolated,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();
  await showWorkspace(gone);
  const { tab } = await open("workspace");
  const shown = await after();
  await send(twoDevices, SYNC_DOCUMENT);

  await removeThereAndAnswer(
    twoDevices,
    { kind: "remove", id: gone, now: Date.now() },
    SYNC_DOCUMENT,
    tab,
    1
  );
  return { tab, shown };
}

add_task(async function a_peer_delete_of_a_workspace_asks_its_pins_page() {
  const { home } = pinsFixture;
  const { tab } = await stayOnPageOfDeletedWorkspace({
    open: pinAskingToStay,
    isolated: true,
    after: async () => {
      await showWorkspace(home);
      return home;
    },
  });

  const id = await keptAsTab(tab, home);
  await TestUtils.waitForCondition(() => SvalPanel._rowFor(id), "with a row");
});

/**
 * The window shows an agent's workspace when another device deletes the
 * workspace the user's page is in. The page goes to the workspace the window
 * shows, and the agent is kept out of it: it holds the user's history and
 * form data (agent-control spec §6).
 */
add_task(async function a_pin_kept_into_an_agents_workspace_is_the_users() {
  const agent = await agentWorkspace();
  const { tab } = await stayOnPageOfDeletedWorkspace({
    open: pinAskingToStay,
    isolated: true,
    after: async () => {
      await showWorkspace(agent);
      return agent;
    },
  });

  await keptAsTab(tab, agent);
  Assert.ok(
    isUserInControl(tab.linkedBrowser.browsingContext.browserId),
    "the agent cannot act on the user's page"
  );
});

add_task(async function a_tab_kept_into_an_agents_workspace_is_the_users() {
  const agent = await agentWorkspace();
  const { tab } = await stayOnPageOfDeletedWorkspace({
    open: tabAskingToStay,
    after: async () => {
      await showWorkspace(agent);
      return agent;
    },
  });

  const id = await keptAsTab(tab, agent);
  const { browserId, sessionHistory } = tab.linkedBrowser.browsingContext;
  Assert.ok(
    isUserInControl(browserId),
    "the agent cannot act on the user's tab"
  );

  // Given back, the agent may step only into entries it makes.
  Assert.greater(sessionHistory.count, 1, "the tab has earlier pages");
  giveBack(browserId, id);
  for (let i = 0; i < sessionHistory.count; i++) {
    Assert.ok(
      isUserEntry(browserId, sessionHistory.getEntryAtIndex(i).ID, id),
      `the page at ${i} is still the user's`
    );
  }
});
