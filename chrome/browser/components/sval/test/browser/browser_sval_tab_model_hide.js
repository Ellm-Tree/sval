/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Hiding and showing a tab through the window's tab model (`gBrowser`).
 * ext-tabs.js's `tabs.hide` and `tabs.show` call `hideTab(tab, extensionId)`
 * and `showTab`, read `hidden`, and on an extension's uninstall show again
 * the tabs whose `hiddenBy` names it. Sval hides the loaded tabs of a
 * Workspace a window leaves the same way (`SvalFirefox.hideForWorkspace`),
 * and relies on `hideTab` refusing the selected tab.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

const SOURCE = "sval-tab-model-test@example.com";

/**
 * Who hid `tab`, where ext-tabs.js reads it on an extension's uninstall and
 * `SvalFirefox.isHiddenForWorkspace` reads it.
 *
 * @param {Element} tab
 * @returns {string}
 */
function hiddenBy(tab) {
  return SvalSessionStore.getCustomTabValue(tab, "hiddenBy");
}

tabModelTask(async function hideTab_takes_a_tab_out_of_the_visible_tabs({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const place = tab._tPos;
  const events = recordTabEvents(win, ["TabHide", "TabShow"]);

  gBrowser.hideTab(tab, SOURCE);
  Assert.ok(tab.hidden, "the tab is hidden");
  Assert.ok(tab.hasAttribute("hidden"), "and carries the attribute");
  Assert.ok(!gBrowser.visibleTabs.includes(tab), "it is not a visible tab");
  Assert.ok(gBrowser.tabs.includes(tab), "it is still one of the tabs");
  Assert.equal(tab._tPos, place, "in its place");
  Assert.ok(tab.linkedPanel, "and still loaded");
  Assert.equal(hiddenBy(tab), SOURCE, "who hid it is recorded");
  Assert.deepEqual(
    events.map(e => [e.type, e.target]),
    [["TabHide", tab]],
    "TabHide came on the tab and bubbled to the window"
  );

  gBrowser.showTab(tab);
  Assert.ok(!tab.hidden, "showTab shows it");
  Assert.ok(gBrowser.visibleTabs.includes(tab), "among the visible tabs");
  Assert.ok(!hiddenBy(tab), "and forgets who hid it");
  Assert.deepEqual(
    events.map(e => [e.type, e.target]),
    [
      ["TabHide", tab],
      ["TabShow", tab],
    ],
    "TabShow came on the tab"
  );
  await observerSettled(win);
});

tabModelTask(async function hideTab_refuses_the_selected_tab({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  await selectTab(tab);
  const events = recordTabEvents(win, ["TabHide"]);
  gBrowser.hideTab(tab, SOURCE);
  Assert.ok(!tab.hidden, "the selected tab stays shown");
  Assert.equal(events.length, 0, "with no TabHide");
  Assert.ok(!hiddenBy(tab), "and nobody recorded as hiding it");
  await observerSettled(win);
});

tabModelTask(async function hideTab_hides_a_tab_sharing_the_camera({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const browser = tab.linkedBrowser;
  // As WebRTCParent reports a page using the camera.
  gBrowser.updateBrowserSharing(browser, { webRTC: { sharing: "camera" } });
  atTaskEnd(() => gBrowser.resetBrowserSharing(browser));
  gBrowser.hideTab(tab, SOURCE);
  Assert.ok(tab.hidden, "a tab using the camera hides with its Workspace");
  await observerSettled(win);
});

tabModelTask(async function a_hidden_tab_leaves_every_line_of_succession({
  win,
  gBrowser,
}) {
  const before = await openLoaded(PAGE, win);
  const tab = await openLoaded(PAGE2, win);
  gBrowser.setSuccessor(before, tab);
  gBrowser.hideTab(tab, SOURCE);
  Assert.ok(!before.successor, "no tab hands over to a hidden tab");
  await observerSettled(win);
});
