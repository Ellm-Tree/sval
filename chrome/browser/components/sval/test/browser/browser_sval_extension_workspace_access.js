/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * What an extension kept to one Workspace sees of a tab in another, from
 * its own APIs: no requests, no response bodies, no navigation events, no
 * address or title, no capture, no find, no activeTab grant and no
 * shortcut. In a tab of its own Workspace it gets each of them
 * (extension-workspaces.patch, extension-workspaces-js.patch).
 */

const { SvalExtensionWorkspaces } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs"
);
const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);

const ID = "workspace-access@sval.invalid";
const ACTIVE_ID = "workspace-active-tab@sval.invalid";
const SHORTCUT = "Alt+Shift+7";

const page = text =>
  `https://example.com/document-builder.sjs?html=${encodeURIComponent(
    `<title>${text}</title><p>${text}</p>`
  )}`;
/** The page shown in the Workspace the extension leaves out. */
const OUTSIDE = page("outside");
/** The page shown in the extension's own Workspace. */
const INSIDE = page("inside");

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/** @returns {object} The extension framework's tab and window trackers. */
function trackers() {
  return ExtensionParent.apiManager.global;
}

/**
 * A second window, on a Workspace of its own that is deleted when the task
 * ends.
 *
 * @returns {Promise<{win: Window, workspace: string}>}
 */
async function secondWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window's opening"
  );
  await within(win.SvalPanel.started, 20_000, "its panel starting");
  const workspace = SvalWindowWorkspace.of(win).id;
  Assert.notEqual(workspace, SvalWindowWorkspace.of(window).id);
  atTaskEnd(async () => {
    if (SvalPanel.nodes[workspace]) {
      await removeWorkspace(workspace);
    }
  });
  return { win, workspace };
}

/**
 * Loads an extension with host permissions on every site, available in
 * `workspace` alone. Its background reports each top-level request it
 * sees, each response body it reads, each navigation that completes and
 * each run of its shortcut, and answers the test's questions about a tab.
 *
 * @param {string} workspace
 * @returns {Promise<object>}
 */
async function loadReaching(workspace) {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: ID } },
      permissions: [
        "<all_urls>",
        "webRequest",
        "webRequestBlocking",
        "webNavigation",
        "find",
      ],
      commands: {
        "do-something": {
          suggested_key: { default: SHORTCUT },
          description: "Do something",
        },
      },
    },
    background() {
      let reporting = false;
      const ours = url => reporting && url.startsWith("https://example.com/");
      browser.webRequest.onBeforeRequest.addListener(
        details => {
          if (!ours(details.url)) {
            return {};
          }
          browser.test.sendMessage("request", details.url);
          const filter = browser.webRequest.filterResponseData(
            details.requestId
          );
          let told = false;
          filter.ondata = event => {
            if (!told) {
              told = true;
              browser.test.sendMessage("body", details.url);
            }
            filter.write(event.data);
          };
          filter.onstop = () => filter.close();
          return {};
        },
        { urls: ["<all_urls>"], types: ["main_frame"] },
        ["blocking"]
      );
      browser.webNavigation.onCompleted.addListener(details => {
        if (details.frameId === 0 && ours(details.url)) {
          browser.test.sendMessage("navigated", details.url);
        }
      });
      browser.commands.onCommand.addListener((name, tab) => {
        browser.test.sendMessage("command", tab?.windowId ?? null);
      });
      browser.test.onMessage.addListener(async (question, ids) => {
        if (question === "report") {
          reporting = true;
          browser.test.sendMessage("report");
          return;
        }
        const { tabId, windowId } = ids;
        if (question === "tab") {
          const tab = await browser.tabs.get(tabId);
          browser.test.sendMessage("tab", {
            url: tab.url ?? null,
            title: tab.title ?? null,
          });
        } else if (question === "capture") {
          const tries = [
            () => browser.tabs.captureTab(tabId),
            () => browser.tabs.captureVisibleTab(windowId),
          ];
          const results = [];
          for (const capture of tries) {
            try {
              await capture();
              results.push(true);
            } catch (e) {
              results.push(false);
            }
          }
          browser.test.sendMessage("capture", results);
        } else if (question === "find") {
          try {
            const { count } = await browser.find.find("inside", { tabId });
            browser.test.sendMessage("find", count);
          } catch (e) {
            browser.test.sendMessage("find", null);
          }
        }
      });
      browser.test.sendMessage("ready");
    },
    useAddonManager: "temporary",
  });
  SvalExtensionWorkspaces.setAvailableIn(ID, [workspace]);
  await within(extension.startup(), 10_000, "the extension starting");
  await within(extension.awaitMessage("ready"), 10_000, "its background");
  atTaskEnd(async () => {
    SvalExtensionWorkspaces.setAvailableIn(ID, null);
    await within(extension.unload(), 10_000, "the extension unloading");
  });
  return extension;
}

/**
 * @param {object} extension
 * @param {string} question
 * @param {object} tab
 * @returns {Promise<*>} The extension's answer about `tab`.
 */
async function ask(extension, question, tab) {
  const { tabTracker, windowTracker } = trackers();
  extension.sendMessage(question, {
    tabId: tabTracker.getId(tab),
    windowId: windowTracker.getId(tab.documentGlobal),
  });
  return within(
    extension.awaitMessage(question),
    10_000,
    `the extension's answer to ${question}`
  );
}

/**
 * Opens `url` in a new tab of `win` and waits for its page.
 *
 * @param {Window} win
 * @param {string} url
 * @returns {Promise<Element>} The tab.
 */
async function openIn(win, url) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, url),
    10_000,
    "the page loading"
  );
  await pageReady(tab.linkedBrowser, url);
  return tab;
}

/**
 * A tab of this window's Workspace on OUTSIDE, and a tab of the
 * extension's Workspace on INSIDE, opened in that order.
 *
 * @param {object} [options]
 * @param {boolean} [options.report] Whether the extension reports the
 *   requests, response bodies and navigations it sees.
 */
async function tabsInBoth({ report = false } = {}) {
  const { win, workspace } = await secondWindow();
  const extension = await loadReaching(workspace);
  if (report) {
    extension.sendMessage("report", {});
    await within(extension.awaitMessage("report"), 10_000, "its reporting");
  }
  const outside = await openIn(window, OUTSIDE);
  const inside = await openIn(win, INSIDE);
  return { extension, win, workspace, outside, inside };
}

/**
 * The extension's requests, response bodies and navigations reach it in
 * the order the pages loaded, so the first of each it reports would be
 * OUTSIDE's had it seen OUTSIDE's.
 */
add_task(async function no_requests_bodies_or_navigations_outside() {
  const { extension } = await tabsInBoth({ report: true });
  Assert.equal(
    await within(extension.awaitMessage("request"), 10_000, "a request"),
    INSIDE,
    "the first request it sees is its own Workspace's tab's"
  );
  Assert.equal(
    await within(extension.awaitMessage("body"), 10_000, "a response body"),
    INSIDE,
    "the first response body it reads is its own Workspace's tab's"
  );
  Assert.equal(
    await within(extension.awaitMessage("navigated"), 10_000, "a navigation"),
    INSIDE,
    "the first navigation it hears of is its own Workspace's tab's"
  );
});

add_task(async function no_address_title_capture_or_find_outside() {
  const { extension, outside, inside } = await tabsInBoth();
  Assert.deepEqual(
    await ask(extension, "tab", outside),
    { url: null, title: null },
    "no address or title of a tab outside its Workspace"
  );
  Assert.deepEqual(
    await ask(extension, "tab", inside),
    { url: INSIDE, title: "inside" },
    "the address and title of a tab in its Workspace"
  );
  Assert.deepEqual(
    await ask(extension, "capture", outside),
    [false, false],
    "no capture of a tab outside its Workspace, by either API"
  );
  Assert.deepEqual(
    await ask(extension, "capture", inside),
    [true, true],
    "a capture of a tab in its Workspace, by either API"
  );
  Assert.strictEqual(
    await ask(extension, "find", outside),
    null,
    "no find in a tab outside its Workspace"
  );
  Assert.equal(
    await ask(extension, "find", inside),
    1,
    "find in a tab in its Workspace"
  );
});

/**
 * The shortcut pressed in this window, whose Workspace leaves the
 * extension out, then in the extension's own Workspace's window. The first
 * run the extension hears of is the second press's. Each press is made with
 * the focus in its window's chrome: a key pressed in a page goes to the
 * page's process first and reaches the shortcut on that process's answer,
 * which can come after the other window's press.
 */
add_task(async function no_shortcut_outside() {
  const { extension, win } = await tabsInBoth();
  const { windowTracker } = trackers();

  await within(SimpleTest.promiseFocus(window), 10_000, "this window's focus");
  Services.focus.clearFocus(window);
  await keyOn(window, "7", "this window", { altKey: true, shiftKey: true });

  await within(SimpleTest.promiseFocus(win), 10_000, "the other's focus");
  Services.focus.clearFocus(win);
  await keyOn(win, "7", "the other window", { altKey: true, shiftKey: true });

  Assert.equal(
    await within(extension.awaitMessage("command"), 10_000, "a shortcut run"),
    windowTracker.getId(win),
    "the first run is from the window of its own Workspace"
  );
});

/**
 * An extension with activeTab and no host permissions, given activeTab on
 * a tab as clicking its button gives it (`unified-extensions-item`), runs
 * a script there only in its own Workspace.
 */
add_task(async function no_active_tab_grant_outside() {
  const { win, workspace } = await secondWindow();
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: ACTIVE_ID } },
      permissions: ["activeTab"],
      browser_action: {},
    },
    background() {
      browser.test.onMessage.addListener(async (question, { tabId }) => {
        try {
          await browser.tabs.executeScript(tabId, { code: "1" });
          browser.test.sendMessage("ran", true);
        } catch (e) {
          browser.test.sendMessage("ran", false);
        }
      });
    },
    useAddonManager: "temporary",
  });
  SvalExtensionWorkspaces.setAvailableIn(ACTIVE_ID, [workspace]);
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(async () => {
    SvalExtensionWorkspaces.setAvailableIn(ACTIVE_ID, null);
    await within(extension.unload(), 10_000, "the extension unloading");
  });
  const { tabManager } = WebExtensionPolicy.getByID(ACTIVE_ID).extension;

  const outside = await openIn(window, OUTSIDE);
  tabManager.addActiveTabPermission(outside);
  Assert.equal(
    await ask(extension, "ran", outside),
    false,
    "no grant on a tab outside its Workspace"
  );

  const inside = await openIn(win, INSIDE);
  tabManager.addActiveTabPermission(inside);
  Assert.equal(
    await ask(extension, "ran", inside),
    true,
    "a grant on a tab in its Workspace"
  );
});
