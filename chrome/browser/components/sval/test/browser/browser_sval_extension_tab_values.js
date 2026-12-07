/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * What an extension keeps on a tab with `sessions.setTabValue` stays with
 * the tab on this device. A Workspace switch closes the tabs of the
 * Workspace it leaves and makes them again on the way back, and a window
 * opening a Workspace makes its tabs too: each comes back with its values.
 * A value removed stays removed, a closed tab's values go with it, and none
 * of it reaches the synced tree or outlives a private window.
 */

const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);
const { SvalLocalSettings } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs"
);

const VALUED_URL =
  "https://example.com/browser/browser/components/sval/test/browser/sval_agent_page2.html";
const OTHER_URL =
  "https://example.com/browser/browser/components/sval/test/browser/sval_quick_peek_links.html?other";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Loads an extension that sets, reads and removes tab values when the test
 * asks.
 *
 * @param {object} [options] More of `ExtensionTestUtils.loadExtension`'s.
 * @returns {Promise<object>}
 */
async function loadExtension(options = {}) {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: "tab-values@sval.invalid" } },
      permissions: ["sessions", "tabs"],
    },
    background() {
      browser.test.onMessage.addListener(async (message, args) => {
        try {
          const { tabId, key, value } = args;
          let answer = null;
          if (message === "set") {
            await browser.sessions.setTabValue(tabId, key, value);
          } else if (message === "remove") {
            await browser.sessions.removeTabValue(tabId, key);
          } else {
            answer = (await browser.sessions.getTabValue(tabId, key)) ?? null;
          }
          browser.test.sendMessage(message, { answer });
        } catch (err) {
          browser.test.sendMessage(message, { error: err.message });
        }
      });
    },
    useAddonManager: "temporary",
    ...options,
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "the extension's unload"));
  return extension;
}

/**
 * Asks the extension to act on `tab`.
 *
 * @param {object} extension
 * @param {string} message "set", "get" or "remove".
 * @param {object} tab A Firefox tab.
 * @param {string} key
 * @param {*} [value]
 * @returns {Promise<*>} what `getTabValue` answered, null for nothing.
 */
async function ask(extension, message, tab, key, value) {
  extension.sendMessage(message, {
    tabId: ExtensionParent.apiManager.global.tabTracker.getId(tab),
    key,
    value,
  });
  const reply = await within(
    extension.awaitMessage(message),
    10_000,
    `the extension's ${message}`
  );
  Assert.ok(!reply.error, `the ${message} succeeds: ${reply.error}`);
  return reply.answer;
}

/**
 * A window of the task's own, on a Workspace of its own, and a second
 * Workspace with a tab of its own, so a switch to it opens no blank tab.
 * Both Workspaces go when the task ends.
 *
 * @returns {Promise<object>} `{ win, panel, home, other }`.
 */
async function windowAndSecondWorkspace() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a window opening"
  );
  const panel = win.SvalPanel;
  await within(panel.started, 10_000, "its panel's startup");
  const home = SvalWindowWorkspace.of(win).id;
  const other = await panel.engine.mutate({
    kind: "addWorkspace",
    name: "Second",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await panel.engine.mutate({
    kind: "addTab",
    parent: other,
    name: "Other",
    url: OTHER_URL,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the window closing"
      );
    }
    await removeWorkspace(other);
    await removeWorkspace(home);
  });
  await panel.refresh();
  return { win, panel, home, other };
}

/**
 * Switches `win` to Workspace `id` and waits for its tabs to be filed.
 *
 * @param {Window} win
 * @param {string} id
 */
async function showIn(win, id) {
  await within(SvalWindowWorkspace.of(win).switchTo(id), 10_000, "the switch");
  await within(
    win.SvalPanel.observer.settled(),
    10_000,
    "the observer settling"
  );
}

/**
 * Opens `url` in `win` in the background, and waits for it to be filed.
 *
 * @param {Window} win
 * @param {string} url
 * @returns {Promise<{tab: object, id: string}>} the tab and its node id.
 */
async function openFiled(win, url) {
  const tab = BrowserTestUtils.addTab(win.gBrowser, url);
  await within(
    BrowserTestUtils.browserLoaded(tab.linkedBrowser, false, url),
    10_000,
    "a tab loading"
  );
  let id;
  await TestUtils.waitForCondition(async () => {
    await within(
      win.SvalPanel.observer.settled(),
      10_000,
      "the observer settling"
    );
    id = win.SvalPanel.observer.nodeIdFor(tab);
    return id && (await nodes(win.SvalPanel.engine))[id];
  }, "the tab is filed");
  return { tab, id };
}

/**
 * @param {Window} win
 * @param {string} id A node id.
 * @returns {object} the tab `win` holds for node `id`.
 */
function tabOf(win, id) {
  const tab = win.SvalPanel.observer.tabFor(id);
  Assert.ok(tab, "the window holds a tab for the node");
  return tab;
}

/**
 * Switches `win` away to `away` and back to `home`, with `tab` unloaded
 * first, as Firefox's tab unloader leaves a tab: a switch keeps a loaded tab
 * hidden for a while, and takes an unloaded one out of the window at once,
 * so the way back makes it again from its node.
 *
 * @param {Window} win
 * @param {object} tab A tab of `home`'s, not the selected one.
 * @param {string} away
 * @param {string} home
 */
async function leaveAndReturn(win, tab, away, home) {
  Assert.ok(!tab.selected, "the tab is in the background");
  Assert.ok(win.gBrowser.discardBrowser(tab), "the tab unloads");
  await showIn(win, away);
  Assert.ok(!tab.isConnected, "the switch takes the tab out of the window");
  await showIn(win, home);
}

add_task(async function values_come_back_after_a_workspace_switch() {
  const extension = await loadExtension();
  const { win, home, other } = await windowAndSecondWorkspace();
  const { tab, id } = await openFiled(win, VALUED_URL);
  await ask(extension, "set", tab, "tree", { parent: 7, open: true });
  await ask(extension, "set", tab, "gone", "removed before the switch");
  await ask(extension, "remove", tab, "gone");

  await leaveAndReturn(win, tab, other, home);
  const back = tabOf(win, id);
  Assert.notEqual(back, tab, "the tab is made again from its node");
  Assert.deepEqual(
    await ask(extension, "get", back, "tree"),
    { parent: 7, open: true },
    "the extension reads its value back"
  );
  Assert.equal(
    await ask(extension, "get", back, "gone"),
    null,
    "a value removed stays removed"
  );

  // Removed from the tab made again, and gone on the next round.
  await ask(extension, "remove", back, "tree");
  // The way back shows the Workspace's one tab, and a shown tab stays loaded.
  await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, OTHER_URL),
    10_000,
    "another tab opening"
  );
  await leaveAndReturn(win, back, other, home);
  Assert.equal(
    await ask(extension, "get", tabOf(win, id), "tree"),
    null,
    "a value removed from a tab made again stays removed"
  );
});

add_task(
  async function values_come_back_in_a_window_that_opens_the_workspace() {
    const extension = await loadExtension();
    const { win, home } = await windowAndSecondWorkspace();
    const { tab, id } = await openFiled(win, VALUED_URL);
    await ask(extension, "set", tab, "mark", "kept");
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the window closing"
    );

    const next = await within(
      BrowserTestUtils.openNewBrowserWindow(),
      15_000,
      "another window opening"
    );
    const own = await within(next.SvalPanel.started, 10_000, "its panel").then(
      () => SvalWindowWorkspace.of(next).id
    );
    atTaskEnd(async () => {
      if (!next.closed) {
        await within(
          BrowserTestUtils.closeWindow(next),
          10_000,
          "the other window closing"
        );
      }
      await removeWorkspace(own);
    });
    await showIn(next, home);
    Assert.equal(
      await ask(extension, "get", tabOf(next, id), "mark"),
      "kept",
      "the tab the window made has the extension's value"
    );
  }
);

add_task(async function a_closed_tabs_values_go_with_it() {
  const extension = await loadExtension();
  const { win } = await windowAndSecondWorkspace();
  const { tab, id } = await openFiled(win, VALUED_URL);
  await ask(extension, "set", tab, "mark", "closing");
  Assert.ok(
    win.SvalPanel.settings.extensionValues(id),
    "this device keeps the value with the tab"
  );
  BrowserTestUtils.removeTab(tab);
  await TestUtils.waitForCondition(async () => {
    await within(
      win.SvalPanel.observer.settled(),
      10_000,
      "the observer settling"
    );
    return !(await nodes(win.SvalPanel.engine))[id];
  }, "the closed tab's node goes");
  Assert.equal(
    win.SvalPanel.settings.extensionValues(id),
    null,
    "its values go with it"
  );
});

add_task(async function values_stay_on_this_device() {
  const extension = await loadExtension();
  const { win, panel } = await windowAndSecondWorkspace();
  const { tab } = await openFiled(win, VALUED_URL);
  const marker = `device-only-${crypto.randomUUID()}`;
  await ask(extension, "set", tab, "mark", marker);
  await within(panel.observer.settled(), 10_000, "the observer settling");

  Assert.ok(
    !(await panel.engine.exportJson()).includes(marker),
    "the synced tree holds none of it"
  );
  await within(panel.settings.flush(), 10_000, "the settings written");
  const file = await IOUtils.readUTF8(SvalLocalSettings.profilePath());
  Assert.ok(file.includes(marker), "the device's own settings keep it");
});

add_task(async function a_private_windows_values_are_never_kept() {
  const extension = await loadExtension({ incognitoOverride: "spanning" });
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await within(win.SvalPanel.started, 10_000, "its panel's startup");
  const { tab } = await openFiled(win, VALUED_URL);
  const marker = `private-${crypto.randomUUID()}`;
  await ask(extension, "set", tab, "mark", marker);
  Assert.equal(
    await ask(extension, "get", tab, "mark"),
    marker,
    "the private tab holds the value while it is open"
  );

  await within(SvalPanel.settings.flush(), 10_000, "the settings written");
  const file = await IOUtils.readUTF8(SvalLocalSettings.profilePath());
  Assert.ok(!file.includes(marker), "nothing of it is written to the profile");
});
