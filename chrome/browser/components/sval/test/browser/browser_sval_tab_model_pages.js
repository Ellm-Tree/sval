/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * What the window's tab model (`gBrowser`) does with what happens to a
 * tab's page: links dropped on it, which `<browser>` hands to its
 * `droppedLinkHandler`, all but the first of which an isolated tab opens
 * outside its own jar; its process crashing, which reaches `TabCrashHandler` only through
 * the model; and F7, whose question about caret browsing the model asks.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

tabModelTask(async function a_link_dropped_on_a_page_opens_there({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const browser = tab.linkedBrowser;
  const loaded = pageReady(browser, PAGE2);
  // What the page's process hands the parent for a drop it did not take
  // itself (`BrowserParent::RecvDropLinks`): address, name and type.
  Assert.ok(
    browser.dropLinks([PAGE2, "", ""], browser.contentPrincipal),
    "the page's browser takes the drop"
  );
  await within(loaded, 10_000, "the dropped link loading");
  Assert.equal(gBrowser.selectedTab, tab, "in the tab it was dropped on");
  await observerSettled(win);
});

tabModelTask(async function links_dropped_together_open_after_the_first({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const browser = tab.linkedBrowser;
  const opened = recordTabEvents(gBrowser.tabContainer, ["TabOpen"]);
  const loaded = pageReady(browser, PAGE2);
  browser.dropLinks([PAGE2, "", "", PAGE, "", ""], browser.contentPrincipal);
  await within(loaded, 10_000, "the first link loading in the tab");
  await TestUtils.waitForCondition(
    () => opened.length,
    "a tab opening for the second"
  );
  const second = opened[0].target;
  expectOpened(second);
  Assert.equal(second._tPos, tab._tPos + 1, "right after the tab");
  await pageReady(second.linkedBrowser, PAGE);
  Assert.equal(gBrowser.selectedTab, tab, "the window stays on its tab");
  await observerSettled(win);
});

/**
 * Isolates `tab` from its row, as the row menu's Isolate Tab does.
 *
 * @param {Window} win
 * @param {Element} tab The selected tab, showing `PAGE`.
 * @returns {Promise<Element>} the tab once it has reopened in a jar of its
 *   own.
 */
async function isolate(win, tab) {
  const panel = win.SvalPanel;
  await observerSettled(win);
  const id = panel.observer.nodeIdFor(tab);
  const done = panel.run("isolateTab", panel._rowFor(id));
  const asked = await svalDialogAsking(win, "isolate-tab");
  await clickOn(asked.ok, "Isolate");
  await within(done, 10_000, "Isolate Tab");
  await observerSettled(win);
  let isolated = null;
  await TestUtils.waitForCondition(() => {
    isolated = panel.observer.tabFor(id);
    return isolated?.userContextId;
  }, "the tab reopening in a jar of its own");
  expectOpened(isolated);
  await pageReady(isolated.linkedBrowser, PAGE);
  return isolated;
}

tabModelTask(async function links_dropped_on_an_isolated_tab_keep_its_jar({
  win,
  gBrowser,
}) {
  const shown = await openLoaded(PAGE, win);
  await selectTab(shown);
  const tab = await isolate(win, shown);
  await switchDone(win);
  const jar = tab.userContextId;
  const browser = tab.linkedBrowser;
  const opened = recordTabEvents(gBrowser.tabContainer, ["TabOpen"]);
  const loaded = pageReady(browser, PAGE2);
  browser.dropLinks([PAGE2, "", "", PAGE, "", ""], browser.contentPrincipal);
  await within(loaded, 10_000, "the first link loading in the tab");
  Assert.equal(tab.userContextId, jar, "the isolated tab keeps its own jar");
  await TestUtils.waitForCondition(
    () => opened.length,
    "a tab opening for the second"
  );
  const second = opened[0].target;
  expectOpened(second);
  Assert.equal(
    second.userContextId,
    gBrowser.defaultUserContextId ?? 0,
    "the second opens in the window's jar, never the isolated tab's"
  );
  await pageReady(second.linkedBrowser, PAGE);
  await observerSettled(win);
});

tabModelTask(async function a_crashed_tab_comes_back_when_restored({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const browser = tab.linkedBrowser;
  // The session store collects the history it restores on a timer
  // (`browser.sessionstore.interval`), so it is collected now.
  await within(
    gBrowser.TabStateFlusher.flush(browser),
    10_000,
    "the tab's state collected"
  );
  // The crashed-tab page announces it once its buttons listen.
  const ready = BrowserTestUtils.waitForEvent(
    browser,
    "AboutTabCrashedLoad",
    false,
    null,
    true
  );
  await within(
    BrowserTestUtils.crashFrame(browser),
    30_000,
    "the tab's process crashing"
  );
  await within(ready, 10_000, "the crashed-tab page showing");
  Assert.equal(gBrowser.selectedTab, tab, "in the tab that crashed");
  const button = browser.contentDocument.getElementById("restoreTab");
  const back = pageReady(browser, PAGE);
  await clickOn(button, "Restore This Tab");
  await within(back, 20_000, "the page coming back");
  Assert.ok(!tab.hasAttribute("crashed"), "the tab is no longer crashed");
  await observerSettled(win);
});

tabModelTask(async function f7_asks_before_turning_caret_browsing_on({ win }) {
  await SpecialPowers.pushPrefEnv({
    set: [["accessibility.browsewithcaret", false]],
  });
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  // On the page, as for a person reading it. Pressed in the chrome, F7 asks
  // its question within the key press, which a test's key would wait on.
  const browser = tab.linkedBrowser;
  browser.focus();
  const loaded = TestUtils.topicObserved("common-dialog-loaded");
  await keyOn(browser, "KEY_F7", "F7");
  const [prompt] = await within(loaded, 10_000, "the question opening");
  Assert.ok(
    !Services.prefs.getBoolPref("accessibility.browsewithcaret"),
    "caret browsing waits for the answer"
  );
  await answerPrompt(prompt);
  await TestUtils.waitForCondition(
    () => Services.prefs.getBoolPref("accessibility.browsewithcaret"),
    "Turn On turning it on"
  );

  await keyOn(browser, "KEY_F7", "F7 again");
  await TestUtils.waitForCondition(
    () => !Services.prefs.getBoolPref("accessibility.browsewithcaret"),
    "F7 turning it off, with no question"
  );
  await observerSettled(win);
});
