/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * The chrome each tab owns in the window's tab model (`gBrowser`): its
 * dialog box, where PromptParent, printing, SubDialog and Screenshots open
 * what belongs to one page, and its notification box, where the blocked
 * site, media, refresh and pop-up bars go. Each stays with its own tab and
 * shows only while that tab does. A page's prompt from a tab in the
 * background asks for attention rather than taking the window, as
 * tabbrowser's `DOMWillOpenModalDialog` handler does for a page without
 * leave to.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

tabModelTask(async function each_tab_has_its_own_dialog_box({ win, gBrowser }) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  const box = gBrowser.getTabDialogBox(first.linkedBrowser);
  Assert.ok(box, "a tab's browser has a dialog box");
  Assert.equal(
    gBrowser.getTabDialogBox(first.linkedBrowser),
    box,
    "the same box each time"
  );
  Assert.notEqual(
    gBrowser.getTabDialogBox(second.linkedBrowser),
    box,
    "and another tab has another"
  );
  Assert.throws(
    () => gBrowser.getTabDialogBox(),
    /aBrowser is required/,
    "a box is always asked for by browser"
  );
  await observerSettled(win);
});

tabModelTask(async function a_prompt_in_a_background_tab_waits_in_its_box({
  win,
  gBrowser,
}) {
  const shown = await openLoaded(PAGE, win);
  const tab = await openLoaded(PAGE2, win);
  await selectTab(shown);
  const names = recordTabEvents(win, ["TabAttrModified"]);

  const prompt = await pagePrompt(tab.linkedBrowser);
  const frame = prompt.browsingContext.embedderElement;
  Assert.ok(
    gBrowser.getPanel(tab.linkedBrowser).contains(frame),
    "the prompt is in the tab's own panel"
  );
  Assert.equal(gBrowser.selectedTab, shown, "the window stays on its tab");
  Assert.ok(
    tab.hasAttribute("attention"),
    "the prompting tab asks for attention"
  );
  Assert.ok(
    names.some(e => e.target == tab && e.detail.changed.includes("attention")),
    "and says so through TabAttrModified"
  );

  await selectTab(tab);
  Assert.ok(
    !tab.hasAttribute("attention"),
    "selecting the tab answers its call"
  );
  await answerPrompt(prompt);
  await observerSettled(win);
});

tabModelTask(async function each_tab_has_its_own_notification_box({
  win,
  gBrowser,
}) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  Assert.equal(
    gBrowser.readNotificationBox(first.linkedBrowser),
    null,
    "no box until one is asked for"
  );
  const box = gBrowser.getNotificationBox(first.linkedBrowser);
  Assert.equal(
    gBrowser.readNotificationBox(first.linkedBrowser),
    box,
    "then readNotificationBox finds it"
  );
  Assert.notEqual(
    gBrowser.getNotificationBox(second.linkedBrowser),
    box,
    "and another tab has another"
  );
  await observerSettled(win);
});

tabModelTask(async function a_tabs_notification_shows_only_with_its_tab({
  win,
  gBrowser,
}) {
  const shown = await openLoaded(PAGE, win);
  const tab = await openLoaded(PAGE2, win);
  await selectTab(shown);
  const box = gBrowser.getNotificationBox(tab.linkedBrowser);
  const bar = await within(
    box.appendNotification("sval-tab-model", {
      label: "tab model",
      priority: box.PRIORITY_INFO_HIGH,
    }),
    10_000,
    "the bar appending"
  );
  atTaskEnd(() => box.removeAllNotifications(true));
  Assert.equal(
    box.getNotificationWithValue("sval-tab-model"),
    bar,
    "the bar is in the tab's box"
  );
  Assert.ok(!BrowserTestUtils.isVisible(bar), "not shown over another tab");

  await selectTab(tab);
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(bar),
    "the bar showing with its tab"
  );
  await selectTab(shown);
  await TestUtils.waitForCondition(
    () => !BrowserTestUtils.isVisible(bar),
    "and going with it"
  );
  await observerSettled(win);
});

tabModelTask(
  async function ticking_allow_lets_a_sites_next_prompt_take_its_tab({
    win,
    gBrowser,
  }) {
    const shown = await openLoaded(PAGE, win);
    const tab = await openLoaded(PAGE2, win);
    await selectTab(shown);
    const principal = tab.linkedBrowser.contentPrincipal;
    atTaskEnd(() =>
      Services.perms.removeFromPrincipal(principal, "focus-tab-by-prompt")
    );

    let prompt = await pagePrompt(tab.linkedBrowser);
    // Answered as a person does, in the tab it waits in.
    await selectTab(tab);
    Assert.ok(
      BrowserTestUtils.isVisible(prompt.document.getElementById("checkbox")),
      "a background tab's prompt offers to let the site take the user there"
    );
    await within(
      PromptTestUtils.handlePrompt(prompt.Dialog, { checkboxState: true }),
      10_000,
      "the prompt closing"
    );
    Assert.equal(
      Services.perms.testPermissionFromPrincipal(
        principal,
        "focus-tab-by-prompt"
      ),
      Services.perms.ALLOW_ACTION,
      "ticking the box gives the site leave"
    );

    await selectTab(shown);
    prompt = await pagePrompt(tab.linkedBrowser);
    Assert.equal(gBrowser.selectedTab, tab, "the site's next prompt takes it");
    await switchDone(win);
    await answerPrompt(prompt);
    await observerSettled(win);
  }
);

tabModelTask(async function each_tab_has_its_own_find_bar({ win, gBrowser }) {
  const first = await openLoaded(PAGE, win);
  const second = await openLoaded(PAGE2, win);
  await selectTab(first);
  Assert.ok(!gBrowser.isFindBarInitialized(first), "no find bar until asked");
  const made = recordTabEvents(win, ["TabFindInitialized"]);
  // The find bar counts down the times it flashes on opening.
  atTaskEnd(() =>
    Services.prefs.clearUserPref("accessibility.typeaheadfind.flashBar")
  );

  await keyOn(win, "f", "the find key", { accelKey: true });
  await TestUtils.waitForCondition(
    () => gBrowser.getCachedFindBar(first)?.hidden === false,
    "the find bar opening on the tab"
  );
  const findBar = gBrowser.getCachedFindBar(first);
  atTaskEnd(() => findBar.close(true));
  Assert.ok(
    made.some(event => event.target == first),
    "the tab says its find bar is made, as PDF and translation pages hear"
  );
  Assert.equal(findBar.browser, first.linkedBrowser, "it finds in its page");
  Assert.ok(
    gBrowser.getPanel(first.linkedBrowser).contains(findBar),
    "and sits in the tab's own panel"
  );
  Assert.ok(!gBrowser.isFindBarInitialized(second), "another tab has none");

  await selectTab(second);
  Assert.ok(!win.gFindBarInitialized, "the window's find bar is the tab's");
  await selectTab(first);
  Assert.equal(win.gFindBar, findBar, "and comes back with it");
  Assert.ok(!findBar.hidden, "still open");
  await observerSettled(win);
});

tabModelTask(async function a_held_back_refresh_waits_for_the_users_leave({
  win,
  gBrowser,
}) {
  // Refresh blocking is a setting of its own, off by default.
  await SpecialPowers.pushPrefEnv({
    set: [["accessibility.blockautorefresh", true]],
  });
  const refreshing = `data:text/html,<meta http-equiv="refresh" content="0; url=${PAGE2}">`;
  const tab = await openLoaded(refreshing, win);
  await selectTab(tab);
  const box = gBrowser.getNotificationBox(tab.linkedBrowser);
  const bar = await TestUtils.waitForCondition(
    () => box.getNotificationWithValue("refresh-blocked"),
    "the tab's bar offering the refresh"
  );
  Assert.equal(
    tab.linkedBrowser.currentURI.spec,
    refreshing,
    "the page stays until the user allows it"
  );
  const loaded = pageReady(tab.linkedBrowser, PAGE2);
  await clickOn(
    bar.buttonContainer.querySelector(".notification-button"),
    "Allow"
  );
  await within(loaded, 10_000, "the refresh going ahead");
  await observerSettled(win);
});
