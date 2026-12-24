/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_tab_model_helpers.js */

/**
 * `TabAttrModified` and the names in its `detail.changed`, which nothing
 * documents and several callers read. ext-tabs.js turns `image`, `muted`,
 * `soundplaying`, `undiscardable`, `label`, `sharing` and `attention` into
 * `tabs.onUpdated`'s fields, and Sval's site controls, rows and Ctrl+Tab
 * redraw on them. Each name comes with the tab's own state already
 * changed, which is what those callers then read.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

const ICON =
  "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==";

const TITLE = "A title the page set";

/**
 * Records `TabAttrModified` on the window and answers the names each one
 * for `tab` carried, in order, read when it is called.
 *
 * @param {Element} tab
 * @returns {Function} answers the names seen so far, flattened.
 */
function namesFor(tab) {
  const events = recordTabEvents(tab.documentGlobal, ["TabAttrModified"]);
  return () =>
    events.filter(e => e.target == tab).flatMap(e => e.detail.changed);
}

tabModelTask(async function TabAttrModified_bubbles_from_the_tab_it_names({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const events = recordTabEvents(win, ["TabAttrModified"]);
  gBrowser.setIcon(tab, ICON);
  const event = events.findLast(e => e.detail.changed.includes("image"));
  Assert.equal(event?.target, tab, "on the tab");
  Assert.ok(event.bubbles, "bubbling to the window");
  Assert.ok(Array.isArray(event.detail.changed), "changed is an array");
  await observerSettled(win);
});

tabModelTask(async function each_change_an_extension_hears_names_itself({
  win,
  gBrowser,
}) {
  const tab = await openLoaded(PAGE, win);
  const browser = tab.linkedBrowser;
  const names = namesFor(tab);
  const latest = () => names().at(-1);

  gBrowser.setIcon(tab, ICON);
  Assert.equal(latest(), "image", "setIcon: image");
  Assert.equal(gBrowser.getIcon(tab), ICON, "getIcon reads it back");

  tab.toggleMuteAudio();
  Assert.equal(latest(), "muted", "toggleMuteAudio: muted");
  Assert.ok(tab.muted, "the tab is muted");
  Assert.ok(browser.audioMuted, "and so is its browser");
  tab.toggleMuteAudio();
  Assert.ok(!tab.muted && !browser.audioMuted, "and unmuted again");

  tab.undiscardable = true;
  Assert.equal(latest(), "undiscardable", "undiscardable");
  tab.undiscardable = false;

  tab.attention = true;
  Assert.equal(latest(), "attention", "attention");
  Assert.ok(tab.hasAttribute("attention"), "the tab asks for attention");
  tab.attention = false;

  // As WebRTCParent reports a page sharing the screen.
  gBrowser.updateBrowserSharing(browser, { webRTC: { screen: "Screen" } });
  atTaskEnd(() => gBrowser.resetBrowserSharing(browser));
  Assert.equal(latest(), "sharing", "updateBrowserSharing: sharing");
  Assert.equal(
    gBrowser.getTabSharingState(tab).screen,
    "Screen",
    "getTabSharingState reads it"
  );
  gBrowser.resetBrowserSharing(browser);
  Assert.equal(latest(), "sharing", "resetBrowserSharing: sharing");
  Assert.ok(
    !gBrowser.getTabSharingState(tab).screen,
    "and the screen is no longer shared"
  );

  const titled = TestUtils.waitForCondition(
    () => names().includes("label"),
    "the title change reaching the tab"
  );
  await SpecialPowers.spawn(browser, [TITLE], title => {
    content.document.title = title;
  });
  await titled;
  Assert.equal(tab.label, TITLE, "label: the tab carries the page's title");
  await observerSettled(win);
});

tabModelTask(async function a_page_playing_sound_names_soundplaying({ win }) {
  const tab = await openLoaded(PAGE, win);
  const names = namesFor(tab);
  // Sval asks before a site plays sound, so the site is given the user's
  // Always allow, as the site menu records it. Gecko also holds back a
  // page's sound until its tab has been in front
  // (`media.block-autoplay-until-in-foreground`).
  const principal = tab.linkedBrowser.contentPrincipal;
  Services.perms.addFromPrincipal(
    principal,
    "autoplay-media",
    Services.perms.ALLOW_ACTION
  );
  atTaskEnd(() =>
    Services.perms.removeFromPrincipal(principal, "autoplay-media")
  );
  await selectTab(tab);
  await within(
    SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
      const context = new content.AudioContext();
      const oscillator = context.createOscillator();
      const gain = context.createGain();
      gain.gain.value = 0.2;
      oscillator.connect(gain).connect(context.destination);
      oscillator.start();
      await context.resume();
    }),
    10_000,
    "the page starting its sound"
  );
  await TestUtils.waitForCondition(
    () => names().includes("soundplaying"),
    "the tab saying it plays sound"
  );
  Assert.ok(tab.soundPlaying, "the tab is playing sound");
  Assert.ok(tab.hasAttribute("soundplaying"), "and carries the attribute");
  await observerSettled(win);
});

tabModelTask(async function a_load_names_busy_while_it_runs({ win }) {
  const tab = await openLoaded(PAGE, win);
  const names = namesFor(tab);
  await loadIn(tab.linkedBrowser, PAGE2);
  await TestUtils.waitForCondition(
    () => !tab.hasAttribute("busy"),
    "the tab no longer busy once loaded"
  );
  Assert.ok(names().includes("busy"), "the load named busy");
  await observerSettled(win);
});
