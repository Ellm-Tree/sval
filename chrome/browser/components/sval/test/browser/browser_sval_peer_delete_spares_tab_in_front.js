/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Another device's close never takes away a tab the user has in front of
 * them, and a tab in a call stays on this device. A tab behind whose page
 * asks to stay closes only when the user answers Leave, however long the page
 * takes to ask, and a page that does not answer is kept.
 *
 * Device A is this window's panel on a shared folder, and device B an engine
 * that keeps that folder as its own location, as in
 * `browser_sval_two_devices.js`.
 */

const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { SYNC_DOCUMENT } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);

const CALL_PAGE = ROOT + "sval_capture_page.html";

/**
 * This window as device A on a shared folder, and device B on it.
 *
 * @param {string} label Distinguishes this task's temporary paths.
 * @returns {Promise<object>} `{ a, b, workspace, publishA, sync }`, where
 *   `sync()` runs B's pass and then A's, so each has the other's last file.
 */
async function twoDevices(label) {
  const device = await panelOnAFolder(label, { shared: true });
  const keys = await svalKeys();
  const b = new SvalEngine({
    root: SvalPanel.sharedRootSetting(),
    keyBytes: keys.syncKey,
    deviceId: randomBytes(16),
  });
  atTaskEnd(() => stopEngine(b));
  const publishA = async () => {
    await within(SvalPanel.observer.settled(), 10_000, "A's observer");
    await TestUtils.waitForCondition(
      async () => (await SvalPanel.syncWithFolder()) === "reached",
      "A's pass reached the folder"
    );
  };
  return { a: device.engine, b, workspace: device.workspace, publishA };
}

/**
 * Opens `url` in a tab of A's that B has too.
 *
 * @param {object} devices As `twoDevices` returns them.
 * @param {string} url
 * @returns {Promise<{tab: object, id: string}>}
 */
async function sharedTab(devices, url) {
  const { a, b, publishA } = devices;
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "the tab's load"
  );
  const id = taggedId(tab);
  Assert.ok(id, "the tab was tagged");
  await TestUtils.waitForCondition(
    async () => id in (await nodes(a)),
    "the tab reached A's document"
  );
  await publishA();
  await b.sync(SYNC_DOCUMENT, Date.now());
  Assert.ok(id in (await nodes(b)), "and reached B");
  return { tab, id };
}

/**
 * B closes `id` and publishes it, and A's pass brings the close in.
 *
 * @param {object} devices As `twoDevices` returns them.
 * @param {string} id
 */
async function closeOnB(devices, id) {
  const { b, publishA } = devices;
  await b.mutate({ kind: "remove", id, now: Date.now() });
  await b.sync(SYNC_DOCUMENT, Date.now());
  await publishA();
  await within(SvalPanel.observer.settled(), 10_000, "A's observer");
}

add_task(async function a_peer_close_of_the_selected_tab_keeps_it_open() {
  const devices = await twoDevices("selected");
  const { tab, id } = await sharedTab(devices, "https://example.com/front");
  Assert.ok(tab.selected, "the tab is the one A's window shows");

  await closeOnB(devices, id);

  Assert.ok(!tab.closing && tab.isConnected, "A's tab is still open");
  Assert.equal(gBrowser.selectedTab, tab, "and still in front");
  Assert.equal(taggedId(tab), id, "under its own id");
  Assert.ok(id in (await nodes(devices.a)), "A put its node back");

  await devices.publishA();
  await devices.b.sync(SYNC_DOCUMENT, Date.now());
  Assert.ok(id in (await nodes(devices.b)), "and the tab came back on B");
});

add_task(async function a_peer_close_of_a_tab_behind_closes_it() {
  const devices = await twoDevices("behind");
  const { tab, id } = await sharedTab(devices, "https://example.com/behind");
  const front = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      "https://example.org/front"
    ),
    10_000,
    "the load of the tab in front"
  );
  Assert.ok(!tab.selected && front.selected, "the shared tab is behind");

  const closed = BrowserTestUtils.waitForEvent(tab, "TabClose");
  await closeOnB(devices, id);
  await within(closed, 10_000, "A closing the tab behind");
  Assert.ok(!(id in (await nodes(devices.a))), "its node stays deleted");
});

/**
 * Opens `url` in a tab both devices have, whose page asks to stay after
 * holding its process for `busyMs` each time it is asked, and puts another
 * tab in front of it.
 *
 * @param {object} devices As `twoDevices` returns them.
 * @param {string} url
 * @param {number} [busyMs]
 * @returns {Promise<{tab: object, id: string, front: object}>}
 */
async function tabBehindThatAsks(devices, url, busyMs = 0) {
  const { tab, id } = await sharedTab(devices, url);
  await SpecialPowers.spawn(tab.linkedBrowser, [busyMs], ms => {
    content.onbeforeunload = event => {
      const root = content.document.documentElement;
      root.dataset.asks = Number(root.dataset.asks ?? 0) + 1;
      const until = Date.now() + ms;
      while (Date.now() < until) {
        // Busy, as a page on a loaded machine is.
      }
      event.preventDefault();
    };
  });
  // The page has been used, so its handler may ask.
  await clickPage(tab.linkedBrowser);
  const front = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.org/on"),
    10_000,
    "the load of the tab in front"
  );
  Assert.ok(!tab.selected, "the shared tab is behind");
  return { tab, id, front };
}

/**
 * @param {object} tab
 * @returns {Promise<number>} how many times its page has been asked whether it
 *   may unload.
 */
function timesAsked(tab) {
  return SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    Number(content.document.documentElement.dataset.asks ?? 0)
  );
}

/**
 * Lets `tab`'s page go without asking, for the task's teardown.
 *
 * @param {object} tab
 */
function stopAsking(tab) {
  return SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.onbeforeunload = null;
  });
}

/**
 * @param {object} tab
 * @returns {number} how many leave prompts are open in it.
 */
function promptsIn(tab) {
  return gBrowser.getTabDialogBox(tab.linkedBrowser).getContentDialogManager()
    ._dialogs.length;
}

/**
 * @param {object} tab
 * @returns {Promise<object>} the leave prompt of its page, once it shows.
 */
function leavePromptOf(tab) {
  const { PromptTestUtils } = ChromeUtils.importESModule(
    "resource://testing-common/PromptTestUtils.sys.mjs"
  );
  return within(
    PromptTestUtils.waitForPrompt(tab.linkedBrowser, {
      modalType: Services.prompt.MODAL_TYPE_CONTENT,
      promptType: "confirmEx",
    }),
    30_000,
    "the page asks to stay"
  );
}

/**
 * Answers a leave prompt: `button` 0 leaves, 1 stays.
 *
 * @param {object} dialog
 * @param {number} button
 */
async function answer(dialog, button) {
  const { PromptTestUtils } = ChromeUtils.importESModule(
    "resource://testing-common/PromptTestUtils.sys.mjs"
  );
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
 * B closes `id`, A's pass brings the close in, and the page in `tab` asks
 * whether to leave: answers it.
 *
 * @param {object} devices As `twoDevices` returns them.
 * @param {object} tab A's tab for `id`, whose page asks to stay.
 * @param {string} id
 * @param {number} button As {@link answer} takes it.
 */
async function closeOnBAndAnswer(devices, tab, id, button) {
  const asked = leavePromptOf(tab);
  const closing = closeOnB(devices, id);
  const dialog = await asked;
  await answer(dialog, button);
  await within(closing, 20_000, "A taking B's close in");
}

add_task(async function a_peer_close_of_a_page_asking_to_stay_asks_once() {
  const devices = await twoDevices("stay");
  const { a, b, publishA } = devices;
  const { tab, id } = await sharedTab(devices, "https://example.com/draft");
  const group = await a.mutate({
    kind: "addGroup",
    parent: devices.workspace,
    name: "Drafts",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await a.mutate({
    kind: "moveNode",
    id,
    newParent: group,
    before: null,
    after: null,
    now: Date.now(),
  });
  await SvalPanel.refresh();
  await publishA();
  await b.sync(SYNC_DOCUMENT, Date.now());

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.onbeforeunload = event => event.preventDefault();
  });
  // The page has been used, so its handler may ask.
  await clickPage(tab.linkedBrowser);
  const front = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.org/on"),
    10_000,
    "the load of the tab in front"
  );
  Assert.ok(!tab.selected, "the shared tab is behind");

  await closeOnBAndAnswer(devices, tab, id, 1);
  Assert.ok(tab.isConnected && !tab.closing, "staying keeps A's tab open");
  await TestUtils.waitForCondition(
    async () => (await nodes(a))[id]?.placement.parent === group,
    "A put the tab back in its group"
  );
  await TestUtils.waitForCondition(() => SvalPanel._rowFor(id), "with its row");
  await within(SvalPanel.refresh(), 10_000, "a redraw");
  Assert.equal(promptsIn(tab), 0, "a redraw asks nothing more");
  Assert.ok(tab.isConnected && !tab.closing, "and leaves the tab open");

  await publishA();
  await b.sync(SYNC_DOCUMENT, Date.now());
  Assert.ok(id in (await nodes(b)), "the tab came back on B");

  // The page's question brought its tab to the front, where another
  // device's close would leave it.
  await selectTab(front);
  const closed = BrowserTestUtils.waitForEvent(tab, "TabClose");
  await closeOnBAndAnswer(devices, tab, id, 0);
  await within(closed, 10_000, "leaving closes A's tab");
  Assert.ok(!(id in (await nodes(a))), "and its node stays deleted");
});

add_task(async function a_peer_close_waits_for_a_page_slow_to_ask() {
  const devices = await twoDevices("slow");
  // Longer than `dom.beforeunload_timeout_ms`, after which Firefox closes a
  // tab whose page has not answered.
  const { tab, id, front } = await tabBehindThatAsks(
    devices,
    "https://example.com/slow",
    1_500
  );

  const asked = leavePromptOf(tab);
  await closeOnB(devices, id);
  Assert.deepEqual(
    SvalPanel.observer.closeOrphanTabs(SvalPanel._treeNodes),
    [],
    "a sweep while the page is being asked takes nothing"
  );
  await answer(await asked, 1);
  await TestUtils.waitForCondition(() => SvalPanel._rowFor(id), "with its row");
  Assert.ok(tab.isConnected && !tab.closing, "staying keeps A's tab open");
  Assert.equal(
    await timesAsked(tab),
    2,
    "asked once to learn it holds work and once for the prompt"
  );

  await devices.publishA();
  await devices.b.sync(SYNC_DOCUMENT, Date.now());
  await selectTab(front);
  const closed = BrowserTestUtils.waitForEvent(tab, "TabClose");
  await closeOnBAndAnswer(devices, tab, id, 0);
  await within(closed, 10_000, "leaving closes A's tab");
  Assert.ok(!(id in (await nodes(devices.a))), "and its node stays deleted");
});

add_task(async function a_peer_close_keeps_a_page_that_does_not_answer() {
  const devices = await twoDevices("hung");
  // Past `PAGE_ANSWER_MS`.
  const { tab, id } = await tabBehindThatAsks(
    devices,
    "https://example.com/hung",
    12_000
  );

  await closeOnB(devices, id);
  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(id),
    "the tab has its row again",
    100,
    200
  );
  Assert.ok(tab.isConnected && !tab.closing, "A's tab is still open");
  Assert.equal(promptsIn(tab), 0, "and nothing was asked of the user");
  await stopAsking(tab);
});

add_task(async function a_peer_close_of_two_pages_asks_one_at_a_time() {
  const devices = await twoDevices("two");
  const one = await tabBehindThatAsks(devices, "https://example.com/one");
  const two = await tabBehindThatAsks(devices, "https://example.com/two");
  const tabs = [one.tab, two.tab];

  const prompts = tabs.map(tab =>
    leavePromptOf(tab).then(dialog => ({ tab, dialog }))
  );
  for (const { id } of [one, two]) {
    await devices.b.mutate({ kind: "remove", id, now: Date.now() });
  }
  await devices.b.sync(SYNC_DOCUMENT, Date.now());
  await devices.publishA();

  const first = await Promise.race(prompts);
  const other = tabs.find(tab => tab !== first.tab);
  await TestUtils.waitForCondition(
    async () => (await timesAsked(other)) === 1,
    "the other page has said it holds work"
  );
  Assert.equal(promptsIn(other), 0, "and waits for the first answer");
  await answer(first.dialog, 1);
  const second = await prompts[tabs.indexOf(other)];
  Assert.ok(other.selected, "brought to the front");
  await answer(second.dialog, 1);

  for (const { id } of [one, two]) {
    await TestUtils.waitForCondition(
      () => SvalPanel._rowFor(id),
      "each tab has its row again"
    );
  }
  await stopAsking(one.tab);
  await stopAsking(two.tab);
});

add_task(async function a_switch_leaves_a_leave_prompt_in_front() {
  const devices = await twoDevices("switching");
  const { tab, id } = await tabBehindThatAsks(
    devices,
    "https://example.com/switching"
  );
  const elsewhere = await devices.a.mutate({
    kind: "addWorkspace",
    name: "Elsewhere",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await SvalPanel.refresh();

  const asked = leavePromptOf(tab);
  await closeOnB(devices, id);
  const dialog = await asked;
  await within(
    SvalWindowWorkspace.of(window).switchTo(elsewhere),
    20_000,
    "the switch"
  );
  Assert.ok(!tab.hidden && tab.selected, "the prompt is still in front");

  await answer(dialog, 1);
  await TestUtils.waitForCondition(
    async () =>
      (await nodes(devices.a))[id]?.placement.parent === devices.workspace,
    "staying puts the tab back in its Workspace"
  );
  await stopAsking(tab);
});

add_task(async function a_peer_deleting_the_shown_workspace_still_asks() {
  const devices = await twoDevices("deleted");
  const { tab, id } = await tabBehindThatAsks(
    devices,
    "https://example.com/deleted",
    1_500
  );

  const asked = leavePromptOf(tab);
  await closeOnB(devices, devices.workspace);
  const dialog = await asked;
  const shown = SvalWindowWorkspace.of(window).id;
  Assert.notEqual(shown, devices.workspace, "the window moved on");
  Assert.ok(!tab.hidden && tab.selected, "and the prompt is in front");

  await answer(dialog, 1);
  await TestUtils.waitForCondition(
    async () => (await nodes(devices.a))[id]?.placement.parent === shown,
    "staying puts the tab in the Workspace the window shows"
  );
  await stopAsking(tab);
});

/**
 * A page the user stays on keeps its tab as it is when the Workspace it was in
 * is deleted and the one the window moves to has another jar: the same page,
 * with what was typed in it and its history, and no reload.
 */
add_task(
  async function a_page_stayed_on_keeps_its_jar_when_its_workspace_goes() {
    const devices = await twoDevices("jar");
    const { a, b, publishA } = devices;
    const apart = await a.mutate({
      kind: "addWorkspace",
      name: "Signed in apart",
      isolated: true,
      id: crypto.randomUUID(),
      now: Date.now(),
    });
    await publishA();
    await b.sync(SYNC_DOCUMENT, Date.now());
    await SvalPanel.refresh();
    await SvalWindowWorkspace.of(window).switchTo(apart);
    await switchDone();

    const { tab, id } = await sharedTab(devices, "https://example.com/draft");
    const jar = tab.userContextId;
    Assert.greater(jar, 0, "the tab is in its isolated Workspace's jar");
    const browser = tab.linkedBrowser;
    await SpecialPowers.spawn(browser, [], () => {
      const input = content.document.createElement("input");
      input.id = "draft";
      content.document.body.prepend(input);
      input.value = "typed and not sent";
      content.history.pushState({}, "", "#second");
      content.history.pushState({}, "", "#third");
      content.onbeforeunload = event => event.preventDefault();
    });
    await clickPage(browser);
    const history = browser.browsingContext.sessionHistory;
    const entries = history.count;
    await openPage("https://example.org/on");
    Assert.ok(!tab.selected, "the tab is behind");
    // B has the page the tab is on, so its close of the Workspace meets no
    // write of A's that would bring the tab back.
    await publishA();
    await b.sync(SYNC_DOCUMENT, Date.now());

    const asked = leavePromptOf(tab);
    await closeOnB(devices, apart);
    const dialog = await asked;
    const shown = SvalWindowWorkspace.of(window).id;
    Assert.notEqual(shown, apart, "the window moved on");
    await answer(dialog, 1);
    await TestUtils.waitForCondition(
      async () => (await nodes(a))[id]?.placement.parent === shown,
      "staying files the tab in the Workspace the window shows"
    );
    await within(
      SvalPanel.observer.settled(),
      10_000,
      "A's observer settling with the tab left as it is"
    );
    await within(
      SvalPanel.observer.keepTabsInJar(),
      10_000,
      "the tabs being checked against their jars"
    );

    Assert.ok(!tab.closing && tab.isConnected, "the tab is still open");
    Assert.equal(taggedId(tab), id, "under its own id");
    Assert.equal(tab.linkedBrowser, browser, "in the same browser");
    Assert.equal(tab.userContextId, jar, "and the same jar");
    Assert.ok(
      (await nodes(a))[id].lifecycle?.isolated,
      "the tab is filed isolated in the jar it is in"
    );
    Assert.equal(
      await SpecialPowers.spawn(
        browser,
        [],
        () => content.document.getElementById("draft")?.value
      ),
      "typed and not sent",
      "what was typed is still there"
    );
    Assert.equal(history.count, entries, "and so is the page's history");
    await stopAsking(tab);
  }
);

add_task(async function a_tab_in_a_call_stays_on_this_device() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["media.navigator.streams.fake", true],
      // Without it a fake device never counts as capturing
      // (`DeviceListener::CapturingAudio`), so the tab shares nothing.
      ["media.navigator.permission.fake", true],
      ["media.audio_loopback_dev", ""],
      ["media.video_loopback_dev", ""],
    ],
  });
  const devices = await twoDevices("call");
  const { tab, id } = await sharedTab(devices, CALL_PAGE);
  const browser = tab.linkedBrowser;
  const shown = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popupshown"
  );
  const started = SpecialPowers.spawn(browser, [], async () => {
    await content.wrappedJSObject.start();
    return content.wrappedJSObject.state;
  });
  await within(shown, 10_000, "the camera prompt");
  PopupNotifications.panel.firstElementChild.button.click();
  Assert.equal(await within(started, 10_000, "the call"), "started");
  await TestUtils.waitForCondition(
    () => tab.hasAttribute("sharing"),
    "Firefox shows the tab sharing"
  );
  await TestUtils.waitForCondition(
    async () => (await nodes(devices.a))[id]?.content.local === true,
    "A kept the call's tab on this device"
  );
  await devices.publishA();
  await devices.b.sync(SYNC_DOCUMENT, Date.now());
  Assert.ok(!(id in (await nodes(devices.b))), "B no longer has the tab");
  Assert.ok(tab.isConnected && !tab.closing, "A's tab is still in the call");

  await SpecialPowers.spawn(browser, [], () => {
    content.wrappedJSObject.hangUp();
  });
  await TestUtils.waitForCondition(
    async () => (await nodes(devices.a))[id]?.content.local !== true,
    "hanging up published the tab again"
  );
  await devices.publishA();
  await devices.b.sync(SYNC_DOCUMENT, Date.now());
  const onB = (await nodes(devices.b))[id];
  Assert.ok(onB, "B has the tab again, under its own id");
  Assert.equal(onB.content.url, CALL_PAGE, "at the call's address");
});

/**
 * A flush writes each tab's content one node at a time, from one read of the
 * tree. A pass that merges B's close of one of those tabs between the read
 * and that tab's write leaves the tabs after it written, and the flush goes
 * on to ask for its own pass.
 */
add_task(
  async function a_peer_close_merged_mid_flush_leaves_the_rest_written() {
    const devices = await twoDevices("mid-flush");
    const { a, b, publishA } = devices;
    const shared = [];
    for (const name of ["one", "two", "three"]) {
      shared.push(await sharedTab(devices, `https://example.com/${name}`));
    }
    const [first, gone, last] = shared;
    Assert.ok(!gone.tab.selected, "the tab B closes is behind");

    // Titles the observer holds back, so one flush writes all three tabs. The
    // first title starts each tab's hold if its page's own did not, and the
    // second is held.
    const retitle = async when => {
      for (const { tab, id } of shared) {
        const title = `${id} ${when}`;
        await SpecialPowers.spawn(tab.linkedBrowser, [title], given => {
          content.document.title = given;
        });
        await TestUtils.waitForCondition(
          () => SvalPanel.observer.pendingName(id) === title,
          `the observer has the title ${title}`
        );
      }
    };
    await retitle("early");
    await publishA();
    await b.sync(SYNC_DOCUMENT, Date.now());
    await retitle("late");

    await b.mutate({ kind: "remove", id: gone.id, now: Date.now() });
    await b.sync(SYNC_DOCUMENT, Date.now());

    // A's pass runs as the flush's first write is on its way, after the
    // flush's read of the tree, and the write waits for it.
    let refused = null;
    let merged = false;
    const { mutate } = a;
    a.mutate = async op => {
      if (op.kind === "setContent" && !merged) {
        merged = true;
        await TestUtils.waitForCondition(async () => {
          await a.sync(SYNC_DOCUMENT, Date.now());
          return !(gone.id in (await nodes(a)));
        }, "A's pass merged B's close");
      }
      try {
        return await mutate.call(a, op);
      } catch (error) {
        if (op.kind === "setContent" && op.id === gone.id) {
          refused = error.code;
        }
        throw error;
      }
    };
    const { observer } = SvalPanel;
    const { onFlush } = observer;
    let asked = 0;
    observer.onFlush = given => {
      asked++;
      return onFlush.call(observer, given);
    };
    atTaskEnd(() => {
      delete a.mutate;
      observer.onFlush = onFlush;
    });

    await within(observer.settled(), 30_000, "the flush of the three titles");

    Assert.equal(
      refused,
      "no_such_node",
      "test setup: the flush wrote to the tab after the pass deleted it"
    );
    const held = await nodes(a);
    Assert.ok(!(gone.id in held), "B's close holds");
    Assert.equal(
      held[first.id].content.name,
      `${first.id} late`,
      "the tab written before it took its title"
    );
    Assert.equal(
      held[last.id].content.name,
      `${last.id} late`,
      "and the tab written after it did too"
    );
    Assert.equal(asked, 1, "and the flush asked for its pass");
  }
);

add_task(
  async function a_peer_tab_closed_unopened_comes_back_with_undo_close() {
    const devices = await twoDevices("undo");
    const id = crypto.randomUUID();
    await devices.b.sync(SYNC_DOCUMENT, Date.now());
    await devices.b.mutate({
      kind: "addTab",
      parent: devices.workspace,
      name: "From B",
      url: "https://example.com/from-b",
      id,
      now: Date.now(),
    });
    await devices.b.sync(SYNC_DOCUMENT, Date.now());
    await devices.publishA();
    await TestUtils.waitForCondition(
      () => SvalPanel._rows.some(row => row.id === id),
      "A's panel shows B's tab"
    );
    Assert.ok(!SvalPanel.observer.tabFor(id), "and A has never opened it");

    await SvalPanel._close(id);
    Assert.ok(!(id in (await nodes(devices.a))), "closing its row deleted it");

    const reopened = SvalPanel.observer.reopenClosedTab();
    Assert.ok(reopened, "Undo Close Tab reopened it");
    expectOpened(reopened);
    await TestUtils.waitForCondition(
      async () => id in (await nodes(devices.a)),
      "under its own id"
    );
  }
);
