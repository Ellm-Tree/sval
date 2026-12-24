/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * Progress listeners on the window's tab model (`gBrowser`). The address
 * bar and the window's status hear the selected page through
 * `addProgressListener`, including the switch to another tab. ext-browser.js
 * builds `tabs.onUpdated`'s `status` and `url` from
 * `addTabsProgressListener`, as do Sval's site controls, page tools and
 * downloads, each told which browser a call is for.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

const { STATE_STOP, STATE_IS_NETWORK } = Ci.nsIWebProgressListener;

tabModelTask(async function addProgressListener_hears_the_selected_page_only({
  win,
  gBrowser,
}) {
  const shown = await openLoaded(PAGE, win);
  const other = await openLoaded(PAGE2, win);
  await selectTab(shown);
  const locations = [];
  const listener = {
    QueryInterface: ChromeUtils.generateQI([
      "nsIWebProgressListener",
      "nsISupportsWeakReference",
    ]),
    onLocationChange(webProgress, request, location) {
      if (webProgress.isTopLevel) {
        locations.push(location.spec);
      }
    },
  };
  gBrowser.addProgressListener(listener);
  atTaskEnd(() => gBrowser.removeProgressListener(listener));

  await loadIn(other.linkedBrowser, PAGE);
  Assert.deepEqual(locations, [], "a load in a background tab is not heard");

  await loadIn(shown.linkedBrowser, PAGE2);
  Assert.deepEqual(locations, [PAGE2], "a load in the selected tab is");

  await selectTab(other);
  Assert.equal(
    locations.at(-1),
    PAGE,
    "and selecting another tab reports that tab's address"
  );

  gBrowser.removeProgressListener(listener);
  const heard = locations.length;
  await loadIn(other.linkedBrowser, PAGE2);
  Assert.equal(locations.length, heard, "a removed listener hears nothing");
  await observerSettled(win);
});

tabModelTask(async function addTabsProgressListener_hears_every_tab_by_browser({
  win,
  gBrowser,
}) {
  const calls = [];
  const listener = {
    onLocationChange(browser, webProgress, request, location) {
      if (webProgress.isTopLevel) {
        calls.push(["location", browser, location.spec]);
      }
    },
    onStateChange(browser, webProgress, request, flags) {
      if (
        webProgress.isTopLevel &&
        flags & STATE_STOP &&
        flags & STATE_IS_NETWORK
      ) {
        calls.push(["stop", browser]);
      }
    },
  };
  gBrowser.addTabsProgressListener(listener);
  atTaskEnd(() => gBrowser.removeTabsProgressListener(listener));

  // Opened after the listener, so a tab's browser is heard from its start.
  const tab = await openLoaded(PAGE, win);
  const browser = tab.linkedBrowser;
  Assert.ok(!tab.selected, "the tab is in the background");
  calls.length = 0;
  await loadIn(browser, PAGE2);
  await TestUtils.waitForCondition(
    () => calls.some(([kind, b]) => kind == "stop" && b == browser),
    "the load's end heard"
  );
  Assert.deepEqual(
    calls.find(([kind]) => kind == "location"),
    ["location", browser, PAGE2],
    "the location change names the browser and its address"
  );

  gBrowser.removeTabsProgressListener(listener);
  calls.length = 0;
  await loadIn(browser, PAGE);
  Assert.deepEqual(calls, [], "a removed listener hears nothing");
  await observerSettled(win);
});
