/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_agent_on_helpers.js */
/* import-globals-from sval_private_helpers.js */
/* globals browser */

/**
 * Which workspace the New Window command's window shows (launcher spec §3,
 * spec §10.7): the next one down from the window it was pressed in that no
 * window shows, wrapping at the bottom, and one of its own once every
 * workspace has a window. A private window shows none of them. Each task
 * presses the command's key and reads the windows as a person does. A window
 * an extension opens takes none of them either.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_on_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_private_helpers.js",
  this
);

add_setup(failOnConsoleErrors);

add_setup(privateSetup);

add_setup(async function () {
  expectWorkspaceTabs();
});

/**
 * @param {string} title
 * @returns {{url: string, title: string}} a page for `workspaceWith`.
 */
function page(title) {
  return { url: titledRed(title), title };
}

/**
 * @param {Window} win
 * @returns {Promise<string|undefined>} the workspace `win`'s switcher marks
 *   as the one the window is on.
 */
async function currentIn(win) {
  const menu = await openSwitcherIn(win);
  const current = menu.querySelector(
    '[data-workspace-id][aria-current="true"]'
  );
  const id = current?.dataset.workspaceId;
  await closeSwitcherIn(menu);
  return id;
}

/**
 * The profile's own workspace is the first in the switcher, and the task's
 * are below it. From the last one the command wraps to the first, then goes
 * on down.
 */
add_task(async function new_window_wraps_from_the_last_workspace() {
  const home = SvalWindowWorkspace.of(window).id;
  const homeRows = rowIdsIn(window);
  const middle = await workspaceWith("Middle", { pages: [page("Between")] });
  const last = await workspaceWith("Last", { pages: [page("Bottom")] });
  Assert.deepEqual(
    (await switcherIdsIn(window)).listed,
    [home, middle.id, last.id],
    "the switcher lists the profile's workspace, then the task's two"
  );
  await switchVia(window, last.id);

  const wrapped = await newWindowCommand(window);
  Assert.equal(
    await currentIn(wrapped),
    home,
    "from the last workspace, the new window is on the first"
  );
  Assert.deepEqual(rowIdsIn(wrapped), homeRows, "drawing its rows");

  const next = await newWindowCommand(window);
  Assert.equal(
    switcherNameIn(next),
    "Middle",
    "the next window passes the first, which has a window, for the second"
  );
  Assert.equal(await currentIn(next), middle.id, "which its switcher marks");
  Assert.deepEqual(rowIdsIn(next), middle.tabs, "drawing its rows");
  Assert.deepEqual(shownTabIdsIn(next), middle.tabs, "with its tab on show");

  Assert.equal(switcherNameIn(window), "Last", "this window stayed");
  Assert.deepEqual(rowIdsIn(window), last.tabs, "on its own rows");
});

/**
 * A new window is for working somewhere else, so with a window on every
 * workspace it gets one of its own, which every other window then lists.
 */
add_task(async function new_window_with_every_workspace_shown_makes_one() {
  const home = SvalWindowWorkspace.of(window).id;
  const only = await workspaceWith("Only", { pages: [page("Alone")] });

  const taken = await newWindowCommand(window);
  Assert.equal(switcherNameIn(taken), "Only", "the one free workspace");
  Assert.deepEqual(
    (await switcherIdsIn(window)).free,
    [],
    "which leaves no workspace without a window"
  );

  const made = await newWindowCommand(window);
  const own = await currentIn(made);
  Assert.ok(
    own && own !== home && own !== only.id,
    "the next window is on a workspace neither window shows"
  );
  Assert.notEqual(switcherNameIn(made), "Only", "which is not the other's");
  Assert.ok(
    !rowIdsIn(made).some(id => only.tabs.includes(id)),
    "and draws none of its tabs"
  );
  Assert.equal(switcherNameIn(taken), "Only", "that window stayed on its own");

  await TestUtils.waitForCondition(
    () => own in SvalPanel.nodes,
    "the new workspace reaches the window the command was pressed in"
  );
  const { listed, free } = await switcherIdsIn(window);
  Assert.deepEqual(
    listed,
    [home, only.id, own],
    "whose switcher lists it after the others"
  );
  Assert.deepEqual(free, [], "as one a window shows");
});

/**
 * A private window shows a temporary workspace of its own tabs
 * (private-windows spec), which is none of the profile's. It holds no
 * workspace away from the other windows, and its own is not theirs to go to.
 */
add_task(async function a_private_window_holds_no_workspace() {
  const home = SvalWindowWorkspace.of(window).id;
  const spare = await workspaceWith("Spare", { pages: [page("Unshown")] });
  const priv = await openPrivate();
  atTaskEnd(() => closePrivate(priv));

  const { listed, free } = await switcherIdsIn(window);
  Assert.deepEqual(
    listed,
    [home, spare.id],
    "the switcher lists the profile's workspaces and nothing of the " +
      "private window's"
  );
  Assert.deepEqual(free, [spare.id], "and offers the spare one a window");

  const win = await newWindowCommand(window);
  Assert.ok(
    !PrivateBrowsingUtils.isWindowPrivate(win),
    "the command pressed in an ordinary window opens an ordinary window"
  );
  Assert.equal(switcherNameIn(win), "Spare", "on the next free workspace");
  Assert.deepEqual(rowIdsIn(win), spare.tabs, "drawing its rows");
  Assert.deepEqual(
    (await switcherIdsIn(window)).free,
    [],
    "which that window now holds"
  );
  Assert.ok(!priv.closed, "and the private window is still open");
  Assert.ok(
    !rowIdsIn(priv).some(id => spare.tabs.includes(id)),
    "drawing none of the workspace's rows"
  );
});

/**
 * Loads an extension that opens a window with `windows.create` on "open",
 * holding the pages it is sent or else the home page, and on "open-with-tab"
 * one holding the tab the user is on. It closes every tab it
 * opened there with `tabs.remove` on "close-tabs", and closes the window
 * with `windows.remove` on "close-window".
 *
 * @returns {Promise<object>}
 */
async function loadWindowExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    background() {
      let created = null;
      browser.test.onMessage.addListener(async (message, urls) => {
        if (message === "open") {
          created = await browser.windows.create(urls ? { url: urls } : {});
          browser.test.sendMessage("opened");
        } else if (message === "open-with-tab") {
          const [tab] = await browser.tabs.query({
            active: true,
            lastFocusedWindow: true,
          });
          created = await browser.windows.create({ tabId: tab.id });
          browser.test.sendMessage("opened");
        } else if (message === "close-tabs") {
          await browser.tabs.remove(created.tabs.map(tab => tab.id));
          browser.test.sendMessage("closed");
        } else if (message === "close-window") {
          await browser.windows.remove(created.id);
          browser.test.sendMessage("closed");
        }
      });
    },
  });
  await within(extension.startup(), 20_000, "the extension starting");
  atTaskEnd(() =>
    within(extension.unload(), 10_000, "the extension unloading")
  );
  return extension;
}

/**
 * @param {object} extension As {@link loadWindowExtension} gives it.
 * @param {string[]} [urls] The pages the window is opened with.
 * @param {string} [message] What the extension is asked: "open", or
 *   "open-with-tab".
 * @returns {Promise<Window>} the window the extension opens, its panel
 *   started. It closes when the task ends, and its workspace goes after it.
 */
function extensionWindow(extension, urls, message = "open") {
  return secondWindow(() =>
    newWindowAfter(async () => {
      extension.sendMessage(message, urls);
      await within(
        extension.awaitMessage("opened"),
        20_000,
        "the extension's window opening"
      );
    })
  );
}

/**
 * Has `extension` close what it opened, and waits for its window to go and
 * for that window's last write.
 *
 * @param {object} extension As {@link loadWindowExtension} gives it.
 * @param {Window} win Its window.
 * @param {string} how "close-tabs" or "close-window", or "user" for the
 *   user closing the window themselves.
 * @returns {Promise<object>} the document's nodes afterwards.
 */
async function extensionCloses(extension, win, how) {
  const { closedWindowsDecided } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
  );
  const shown = SvalWindowWorkspace.of(win).id;
  if (how === "user") {
    await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
  } else {
    const closed = BrowserTestUtils.domWindowClosed(win);
    extension.sendMessage(how);
    await within(extension.awaitMessage("closed"), 10_000, "the extension");
    await within(closed, 10_000, "the extension's window going");
  }
  await within(closedWindowsDecided(shown), 10_000, "its last write");
  return (await SvalPanel.engine.tree()).nodes ?? {};
}

/**
 * An extension is promised a window holding the tabs it asked for and no
 * others (`windows.create`), and it may close every tab it finds there. So
 * its window shows a new workspace of its own, where the New Window command
 * would take the next one free, and closing its tabs closes the window,
 * takes that workspace with it and closes no tab of another workspace.
 */
add_task(async function an_extensions_window_shows_a_workspace_of_its_own() {
  const homeRows = rowIdsIn(window);
  const spare = await workspaceWith("Spare", { pages: [page("Unshown")] });
  const before = new Set(Object.keys(SvalPanel.nodes));
  const extension = await loadWindowExtension();
  const urls = [titledRed("One"), titledRed("Two")];

  const win = await extensionWindow(extension, urls);
  Assert.ok(win.toolbar.visible, "the extension opened a full window");
  const browsers = win.gBrowser.tabs.map(tab => tab.linkedBrowser);
  Assert.equal(
    browsers.length,
    urls.length,
    "the window holds the tabs the extension asked for and no others"
  );
  for (const [index, url] of urls.entries()) {
    await committed(browsers[index], url);
  }
  const own = await currentIn(win);
  Assert.ok(
    own && !before.has(own),
    "it shows a workspace that did not exist before"
  );
  await TestUtils.waitForCondition(
    () => rowIdsIn(win).length === urls.length,
    "its panel draws a row for each of the extension's tabs"
  );
  Assert.ok(
    !rowIdsIn(win).some(id => spare.tabs.includes(id)),
    "and none of the free workspace's"
  );
  Assert.deepEqual(
    (await switcherIdsIn(window)).free,
    [spare.id],
    "which still has no window"
  );

  const next = await newWindowCommand(window);
  Assert.equal(
    switcherNameIn(next),
    "Spare",
    "the New Window command still takes the next free workspace"
  );
  Assert.deepEqual(shownTabIdsIn(next), spare.tabs, "with its tab on show");

  const after = await extensionCloses(extension, win, "close-tabs");
  Assert.ok(win.closed, "closing the extension's tabs closes its window");
  Assert.ok(!(own in after), "and its workspace goes with it");
  Assert.ok(
    spare.tabs.every(id => id in after),
    "the other workspace keeps its tabs"
  );
  Assert.deepEqual(shownTabIdsIn(next), spare.tabs, "open in its window");
  Assert.deepEqual(rowIdsIn(window), homeRows, "and so does this window's");
});

/**
 * The workspace made for an extension's window goes when that window
 * closes, with the tabs the extension put there, whoever closes it: the
 * extension is done with them, and kept they would pile up as nameless
 * workspaces on every device.
 */
for (const how of ["close-window", "user"]) {
  add_task(async function an_extensions_window_takes_its_workspace_with_it() {
    info(`closed by: ${how}`);
    const spare = await workspaceWith("Spare", { pages: [page("Unshown")] });
    const before = new Set(Object.keys(SvalPanel.nodes));
    const extension = await loadWindowExtension();
    const url = titledRed("One");

    const win = await extensionWindow(extension, [url]);
    await committed(win.gBrowser.selectedBrowser, url);
    await TestUtils.waitForCondition(
      () => rowIdsIn(win).length === 1,
      "its panel draws the extension's tab"
    );
    const tabs = rowIdsIn(win);
    const own = await currentIn(win);
    Assert.ok(own && !before.has(own), "the window shows a new workspace");

    const after = await extensionCloses(extension, win, how);
    Assert.ok(!(own in after), "which goes with the window");
    Assert.ok(!tabs.some(id => id in after), "with the tab opened in it");
    Assert.ok(
      spare.tabs.every(id => id in after),
      "and the other workspace keeps its tabs"
    );
  });
}

/**
 * An extension that names no page gets the home page in its window, though a
 * Workspace with tabs of its own is free for a new window to take.
 */
add_task(async function an_extensions_window_loads_the_home_page() {
  await workspaceWith("Spare", { pages: [page("Unshown")] });
  const extension = await loadWindowExtension();
  const win = await extensionWindow(extension);
  await pageReady(win.gBrowser.selectedBrowser, win.HomePage.get(win));
  Assert.equal(win.gBrowser.tabs.length, 1, "in its one tab");
});

/**
 * An extension's window that closes with nothing opened in it leaves no
 * workspace behind, as a window the New Window command made does.
 */
add_task(async function an_extensions_unused_window_leaves_no_workspace() {
  const spare = await workspaceWith("Spare", { pages: [page("Unshown")] });
  const before = new Set(Object.keys(SvalPanel.nodes));
  const extension = await loadWindowExtension();

  const win = await extensionWindow(extension);
  const own = await currentIn(win);
  Assert.ok(
    own && !before.has(own),
    "the window shows a workspace that did not exist before"
  );

  const after = await extensionCloses(extension, win, "close-window");
  Assert.ok(!(own in after), "which goes with the window");
  Assert.ok(spare.id in after, "and the free workspace stays");
});

/**
 * A window an extension makes from an open tab (`windows.create` with
 * `tabId`) holds that tab alone, which moves to the window's new workspace
 * as a tab moved into any window joins that window's (spec §10.7).
 */
add_task(async function an_extensions_window_made_from_a_tab_takes_it() {
  const spare = await workspaceWith("Spare", { pages: [page("Unshown")] });
  const before = new Set(Object.keys(SvalPanel.nodes));
  const extension = await loadWindowExtension();
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, titledRed("Moved")),
    10_000,
    "a page opening"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  const id = SvalPanel.observer.nodeIdFor(tab);
  Assert.ok(id, "the tab is filed in this window's workspace");

  const win = await extensionWindow(extension, undefined, "open-with-tab");
  const own = await currentIn(win);
  Assert.ok(
    own && !before.has(own),
    "the window shows a workspace that did not exist before"
  );
  await TestUtils.waitForCondition(
    () => rowIdsIn(win).length && !rowIdsIn(window).includes(id),
    "the tab's row moves to the new window"
  );
  Assert.deepEqual(rowIdsIn(win), [id], "which draws that tab alone");
  Assert.deepEqual(shownTabIdsIn(win), [id], "and holds no other");
  Assert.deepEqual(
    (await switcherIdsIn(window)).free,
    [spare.id],
    "the free workspace still has no window"
  );
});
