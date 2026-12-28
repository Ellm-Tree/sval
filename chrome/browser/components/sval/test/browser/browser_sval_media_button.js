/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_media_helpers.js */

/**
 * The media button shows wherever sound can be heard from (spec §10.7): a
 * tab's row, a collapsed group's row, and a workspace's entry in the
 * switcher and on the strip. It pauses media the tab's media controller can
 * pause, and mutes and unmutes sound with nothing to pause. A tab's own row
 * plays its paused media again; a button that stands for tabs out of sight
 * goes once nothing in them plays or is muted.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_media_helpers.js",
  this
);

/**
 * Starts a Web Audio tone in `tab`'s page, which no media controller sees.
 *
 * @param {Element} tab A loaded tab.
 */
async function playTone(tab) {
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const context = new content.AudioContext();
    const oscillator = context.createOscillator();
    const gain = context.createGain();
    gain.gain.value = 0.2;
    oscillator.connect(gain).connect(context.destination);
    oscillator.start();
    await context.resume();
  });
  await TestUtils.waitForCondition(
    () => tab.hasAttribute("soundplaying"),
    "the tab is playing sound"
  );
}

/**
 * @param {string} id A node id.
 * @returns {string|null} the `data-media` its row carries.
 */
function rowMedia(id) {
  return SvalPanel._rowElementFor(id)?.getAttribute("data-media") ?? null;
}

/**
 * Records every value `id`'s row's `data-media` takes until `stop` is
 * called, so a task can see the button never pass through another state.
 *
 * @param {string} id A node id.
 * @returns {Function} stop, which answers the values in order.
 */
function recordRowMedia(id) {
  const el = SvalPanel._rowElementFor(id);
  const seen = [];
  const observer = new MutationObserver(() =>
    seen.push(el.getAttribute("data-media"))
  );
  observer.observe(el, { attributeFilter: ["data-media"] });
  return () => {
    observer.disconnect();
    return seen;
  };
}

/**
 * @param {string} id A node id.
 * @returns {Promise<void>} once its row's media button has been clicked.
 */
function pressRowButton(id) {
  return clickOn(
    SvalPanel._rowElementFor(id).querySelector(".sval-row-audio"),
    "the row's media button"
  );
}

add_setup(failOnConsoleErrors);

add_setup(mediaPlaysWithoutAsking);

add_task(async function a_video_pauses_and_plays_again() {
  const { ids, observer } = await withSwitcherTabs();
  const id = ids.tabs[0];
  const tab = observer.tabFor(id);
  await untilRestored(tab);
  Assert.equal(rowMedia(id), null, "a silent tab shows no button");

  await playVideo(tab);
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "pause",
    "a playing video offers to pause"
  );

  const stop = recordRowMedia(id);
  await pressRowButton(id);
  await TestUtils.waitForCondition(() => videoPaused(tab), "the video pauses");
  Assert.ok(!tab.muted, "rather than playing on muted");
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "play",
    "and the row offers to play it again"
  );
  Assert.ok(
    !tab.linkedBrowser.browsingContext.mediaController.isPlaying,
    "as the page's own player says"
  );
  Assert.ok(
    tab.hasAttribute("soundplaying"),
    "and before Firefox stops counting the tab as playing sound"
  );
  await TestUtils.waitForCondition(
    () => !tab.hasAttribute("soundplaying"),
    "the tab stops counting as playing sound"
  );
  // A redraw writes the attribute again with the value it holds.
  const seen = stop().filter((value, i, all) => value !== all[i - 1]);
  Assert.deepEqual(
    seen.slice(seen.indexOf("play")),
    ["play"],
    "the row went to play and stayed there"
  );
  Assert.ok(!seen.includes("mute"), "never passing through mute");

  await pressRowButton(id);
  await TestUtils.waitForCondition(
    async () => !(await videoPaused(tab)),
    "the video plays again"
  );
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "pause",
    "with the row offering to pause"
  );
});

add_task(async function the_row_follows_the_pages_own_player() {
  const { ids, observer } = await withSwitcherTabs();
  const id = ids.tabs[0];
  const tab = observer.tabFor(id);
  await untilRestored(tab);
  await playVideo(tab);
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "pause",
    "the row offers to pause"
  );

  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelector("video").pause()
  );
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "play",
    "paused in the page, the row offers to play"
  );
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelector("video").play()
  );
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "pause",
    "played in the page, the row offers to pause"
  );
});

add_task(async function the_button_names_what_plays() {
  const { ids, observer } = await withSwitcherTabs();
  const id = ids.tabs[0];
  const tab = observer.tabFor(id);
  await untilRestored(tab);
  await playVideo(tab);
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "Hello Music Video",
      artist: "Some Artist",
    });
  });
  const tooltip = () =>
    SvalPanel._rowElementFor(id).querySelector(".sval-row-audio").title;
  await TestUtils.waitForCondition(
    () => tooltip().includes("Hello Music Video by Some Artist"),
    "the button names the page's media"
  );

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "The Next Song",
    });
  });
  await TestUtils.waitForCondition(
    () => tooltip().includes("The Next Song"),
    "and follows it to the next"
  );
});

add_task(async function sound_with_nothing_to_pause_mutes() {
  const { ids, observer } = await withSwitcherTabs();
  const id = ids.tabs[0];
  const tab = observer.tabFor(id);
  await untilRestored(tab);
  await playTone(tab);
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "mute",
    "sound no controller holds offers to mute"
  );

  await pressRowButton(id);
  await TestUtils.waitForCondition(() => tab.muted, "the tab is muted");
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "unmute",
    "and the row offers to unmute"
  );

  await pressRowButton(id);
  await TestUtils.waitForCondition(() => !tab.muted, "the tab is unmuted");
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "mute",
    "and the row offers to mute again"
  );
});

add_task(async function a_collapsed_group_stands_for_its_tabs() {
  const { ids, engine, observer } = await withSwitcherTabs();
  const [first] = ids.workspaces;
  const id = ids.tabs[0];
  const tab = observer.tabFor(id);
  await untilRestored(tab);
  const group = crypto.randomUUID();
  await engine.mutate({
    kind: "addGroup",
    parent: first,
    name: "Music",
    id: group,
    now: Date.now(),
  });
  const { moveIntoTarget } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
  );
  await engine.mutate({
    kind: "moveNode",
    ...moveIntoTarget((await engine.tree()).nodes, id, group),
    now: Date.now(),
  });
  await SvalPanel.refresh();
  await playVideo(tab);

  Assert.equal(rowMedia(group), null, "an open group leaves it to its tab");
  await SvalPanel._setCollapsed(group, true);
  await TestUtils.waitForCondition(
    () => rowMedia(group) === "pause",
    "collapsed, the group offers to pause"
  );

  await pressRowButton(group);
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  await TestUtils.waitForCondition(
    () => rowMedia(group) === null,
    "and the group's button goes"
  );
});

add_task(async function media_goes_with_the_frame_that_played_it() {
  const { ids, observer } = await withSwitcherTabs();
  const id = ids.tabs[0];
  const tab = observer.tabFor(id);
  await untilRestored(tab);
  const removeFrame = () =>
    SpecialPowers.spawn(tab.linkedBrowser, [], () =>
      content.document.querySelector("iframe").remove()
    );

  await playVideo(tab, await frameIn(tab.linkedBrowser));
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "pause",
    "a video in a frame offers to pause"
  );
  await removeFrame();
  await TestUtils.waitForCondition(
    () => rowMedia(id) === null,
    "the button goes with a frame removed while it plays"
  );

  const inner = await frameIn(await frameIn(tab.linkedBrowser));
  await playVideo(tab, inner);
  await SpecialPowers.spawn(inner, [], () =>
    content.document.querySelector("video").pause()
  );
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "play",
    "a paused video in a frame's frame offers to play"
  );
  await removeFrame();
  await TestUtils.waitForCondition(
    () => rowMedia(id) === null,
    "the button goes with the frames"
  );
});

add_task(async function the_strips_button_pauses_and_goes() {
  await SpecialPowers.pushPrefEnv({
    set: [[SvalPanelModel.SWITCHER_PREF, "strip"]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const { ids, observer } = await withSwitcherTabs();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  const button = SvalPanel._els.strip.querySelector(
    `[data-workspace-id="${CSS.escape(ids.workspaces[0])}"] .sval-strip-audio`
  );
  await TestUtils.waitForCondition(
    () => button.checkVisibility(),
    "the Workspace's button shows"
  );
  await clickOn(button, "the strip's media button");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  await TestUtils.waitForCondition(
    () => !button.checkVisibility(),
    "and the button goes"
  );
});

add_task(async function a_hidden_workspace_pauses_from_the_switcher() {
  const { ids, observer } = await withSwitcherTabs();
  const [first, second] = ids.workspaces;
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  Assert.ok(
    await SvalWindowWorkspace.of(window).switchTo(second),
    "the window switched"
  );

  const menu = await openSwitcher();
  const [entry] = switcherEntries(menu, [first]);
  Assert.equal(
    entry.getAttribute("data-media"),
    "pause",
    "the entry of the workspace left offers to pause"
  );
  await clickOn(
    entry.querySelector(".sval-switcher-audio"),
    "the entry's media button"
  );
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  Assert.equal(menu.state, "open", "the switcher stays open");
  await TestUtils.waitForCondition(
    () => !entry.hasAttribute("data-media"),
    "and the entry's button goes"
  );
  Assert.equal(
    SvalWindowWorkspace.of(window).id,
    second,
    "all without switching"
  );
  await closeSwitcher(menu);

  for (let opened = 0; opened < 2; opened++) {
    const again = await openSwitcher();
    const [reopened] = switcherEntries(again, [first]);
    Assert.equal(
      reopened.querySelectorAll(".sval-switcher-audio").length,
      1,
      "each opening shows the entry's one media button"
    );
    await closeSwitcher(again);
  }
});
