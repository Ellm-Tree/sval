/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * An extension's tabs.discard on a background tab asks the page whether it
 * may unload, and the user selects the tab while the page takes its time
 * to answer. The tab stays loaded, the extension sees it so, and switching
 * tabs works after (discard-rechecks-tab-after-asking.patch).
 */

const { ExtensionParent } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionParent.sys.mjs"
);

const HELD_SJS = ROOT + "sval_download_held.sjs";
const HELD_PATH = new URL(HELD_SJS).pathname;
const HOLD = `${HELD_SJS}?hold=sval-discard`;
const RELEASE = `${HELD_SJS}?release=sval-discard`;

/**
 * A page whose first `beforeunload` waits on a request the server holds,
 * so the page answers whether it may unload only once the test releases
 * the request. Later ones, as closing the tab runs, answer at once.
 */
const SLOW_TO_ANSWER = `https://example.com/document-builder.sjs?html=${encodeURIComponent(
  `<!doctype html><title>slow</title><script>
  let asked = false;
  addEventListener("beforeunload", () => {
    if (asked) {
      return;
    }
    asked = true;
    const request = new XMLHttpRequest();
    request.open("GET", ${JSON.stringify(HOLD)}, false);
    request.send();
  });
  </script><p>slow</p>`
)}`;

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

add_task(async function a_tab_selected_while_its_page_answers_stays_loaded() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { permissions: ["tabs"] },
    background() {
      browser.test.onMessage.addListener(async (question, tabId) => {
        if (question === "discard") {
          await browser.tabs.discard(tabId);
          browser.test.sendMessage("discard");
        } else {
          const tab = await browser.tabs.get(tabId);
          browser.test.sendMessage("tab", { discarded: tab.discarded });
        }
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));
  const { tabTracker } = ExtensionParent.apiManager.global;

  const slow = await openPage(SLOW_TO_ANSWER);
  const other = await openPage(PAGE);
  Assert.equal(gBrowser.selectedTab, other, "the slow page's tab is behind");

  const held = requestsTo(HELD_PATH);
  // Released whatever happens, so no request is left held for later files.
  atTaskEnd(() => within(fetch(RELEASE), 10_000, "the release"));
  extension.sendMessage("discard", tabTracker.getId(slow));
  await TestUtils.waitForCondition(
    () => held.started,
    "the page asking the server before it answers"
  );
  const switched = selectTab(slow);
  await within(fetch(RELEASE), 10_000, "the release");
  await within(extension.awaitMessage("discard"), 10_000, "the discard");
  await within(switched, 10_000, "the switch to the slow page's tab");

  Assert.equal(gBrowser.selectedTab, slow, "the tab is selected");
  Assert.ok(slow.linkedBrowser.frameLoader, "with its page loaded");
  extension.sendMessage("tab", tabTracker.getId(slow));
  Assert.deepEqual(
    await within(extension.awaitMessage("tab"), 10_000, "the tab"),
    { discarded: false },
    "the extension sees it loaded"
  );

  await selectTab(other);
  await selectTab(slow);
  Assert.equal(gBrowser.selectedTab, slow, "switching back and forth works");
});
