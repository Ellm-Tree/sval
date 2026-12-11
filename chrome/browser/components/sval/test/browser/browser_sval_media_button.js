/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * The media button shows wherever sound can be heard from (spec §10.7): a
 * tab's row, a collapsed group's row, and a workspace's entry in the
 * switcher. It pauses media the tab's media controller can pause and plays
 * it again, and mutes and unmutes sound with nothing to pause.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);

const SvalWorkspaceEntries = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs"
);

/**
 * Plays a looping media element with sound in `tab`'s page, and waits for
 * Firefox to mark the tab audible. Its five seconds of tone are made in the
 * page as a WAV file: the media controller takes only media longer than
 * `media.mediacontrol.eligible.media.duration.s`.
 *
 * @param {Element} tab A loaded tab.
 */
async function playVideo(tab) {
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const rate = 8000;
    const samples = rate * 5;
    const bytes = new DataView(new ArrayBuffer(44 + samples * 2));
    const text = (at, value) =>
      [...value].forEach((c, i) => bytes.setUint8(at + i, c.charCodeAt(0)));
    text(0, "RIFF");
    bytes.setUint32(4, 36 + samples * 2, true);
    text(8, "WAVEfmt ");
    bytes.setUint32(16, 16, true);
    bytes.setUint16(20, 1, true);
    bytes.setUint16(22, 1, true);
    bytes.setUint32(24, rate, true);
    bytes.setUint32(28, rate * 2, true);
    bytes.setUint16(32, 2, true);
    bytes.setUint16(34, 16, true);
    text(36, "data");
    bytes.setUint32(40, samples * 2, true);
    for (let i = 0; i < samples; i++) {
      const value = Math.sin((2 * Math.PI * 440 * i) / rate) * 8000;
      bytes.setInt16(44 + i * 2, value, true);
    }
    const blob = new content.Blob([bytes.buffer], { type: "audio/wav" });
    const video = content.document.createElement("video");
    video.src = content.URL.createObjectURL(blob);
    video.loop = true;
    content.document.body.append(video);
    // A player that declares its state as YouTube does, following its
    // media: Gecko takes the declared state over what the media does.
    const session = content.navigator.mediaSession;
    video.addEventListener("play", () => (session.playbackState = "playing"));
    video.addEventListener("pause", () => (session.playbackState = "paused"));
    await video.play();
    session.playbackState = "playing";
  });
  await TestUtils.waitForCondition(
    () => tab.hasAttribute("soundplaying"),
    "the tab is playing sound"
  );
}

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
 * @param {Element} tab A tab playing {@link playVideo}'s video.
 * @returns {Promise<boolean>} whether the video is paused.
 */
function videoPaused(tab) {
  return SpecialPowers.spawn(
    tab.linkedBrowser,
    [],
    () => content.document.querySelector("video").paused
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

/** @param {string} id A node id. */
function pressRowButton(id) {
  EventUtils.synthesizeMouseAtCenter(
    SvalPanel._rowElementFor(id).querySelector(".sval-row-audio"),
    {}
  );
}

add_setup(failOnConsoleErrors);

add_setup(async function media_plays_without_asking() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["media.autoplay.site-permission-only.default", 1],
      // Firefox's own delay before it takes `soundplaying` off a tab, which
      // the test profile sets to nothing: the button must not wait for it.
      ["browser.tabs.delayHidingAudioPlayingIconMS", 3000],
    ],
  });
});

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
  pressRowButton(id);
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

  pressRowButton(id);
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

  pressRowButton(id);
  await TestUtils.waitForCondition(() => tab.muted, "the tab is muted");
  await TestUtils.waitForCondition(
    () => rowMedia(id) === "unmute",
    "and the row offers to unmute"
  );

  pressRowButton(id);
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

  pressRowButton(group);
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
});

add_task(
  async function a_hidden_workspace_pauses_and_plays_from_the_switcher() {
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
    const press = () =>
      EventUtils.synthesizeMouseAtCenter(
        entry.querySelector(".sval-switcher-audio"),
        {}
      );
    press();
    await TestUtils.waitForCondition(
      () => videoPaused(tab),
      "its video pauses"
    );
    Assert.equal(menu.state, "open", "the switcher stays open");
    await TestUtils.waitForCondition(
      () => entry.getAttribute("data-media") === "play",
      "and the entry offers to play"
    );

    press();
    await TestUtils.waitForCondition(
      async () => !(await videoPaused(tab)),
      "the video plays again"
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
  }
);

/**
 * Opens and shows a tab of the shown workspace, which leaves the tab that
 * plays behind it.
 *
 * @returns {Promise<Element>}
 */
function showAnotherTab() {
  return within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      TITLED_TAB_URL.replace("%s", "other")
    ),
    10_000,
    "another tab opening"
  );
}

/** The now-playing card's parts (`sval-panel.js`, `_build`). */
function card() {
  const bar = SvalPanel._els.mediaBar;
  const [tabButton, position, controls] = bar.children;
  const [pictureInPicture, previous, toggle, next, stop] = controls.children;
  const [time, scrubber, length] = position.children;
  return {
    bar,
    tabButton,
    pictureInPicture,
    stop,
    art: tabButton.querySelector(".sval-media-favicon"),
    title: tabButton.querySelector(".sval-media-title"),
    place: tabButton.querySelector(".sval-media-place"),
    position,
    time,
    scrubber,
    length,
    previous,
    toggle,
    next,
  };
}

/**
 * @param {Element} tab
 * @returns {Promise<number>} where its video is, in seconds.
 */
function videoTime(tab) {
  return SpecialPowers.spawn(
    tab.linkedBrowser,
    [],
    () => content.document.querySelector("video").currentTime
  );
}

add_task(async function the_card_controls_what_plays_in_another_workspace() {
  const { ids, observer } = await withSwitcherTabs();
  const [first, second] = ids.workspaces;
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  Assert.ok(parts.bar.hidden, "with nothing playing the footer shows no card");

  await playVideo(tab);
  Assert.ok(parts.bar.hidden, "nor while the tab playing is the one shown");
  Assert.ok(
    await SvalWindowWorkspace.of(window).switchTo(second),
    "the window switched"
  );
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden,
    "the card shows for the workspace left playing"
  );
  const item = SvalPanelModel.switcherItemOf(SvalPanel.nodes, first, second);
  Assert.equal(
    parts.place.textContent,
    `In ${SvalWorkspaceEntries.switcherItemLabel(item)}`,
    "naming the workspace it plays in"
  );
  Assert.ok(parts.title.textContent, "and what plays");
  Assert.equal(
    parts.bar.getAttribute("data-media"),
    "pause",
    "offering to pause"
  );

  await clickOn(parts.toggle, "the toggle");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  await TestUtils.waitForCondition(
    () => parts.bar.getAttribute("data-media") === "play",
    "and the card offers to play"
  );
  await clickOn(parts.toggle, "the toggle");
  await TestUtils.waitForCondition(
    async () => !(await videoPaused(tab)),
    "the card plays it again"
  );

  await clickOn(parts.tabButton, "the tab button");
  await TestUtils.waitForCondition(
    () => SvalWindowWorkspace.of(window).id === first,
    "its tab goes to the workspace it plays in"
  );
  await switchDone();
  Assert.equal(gBrowser.selectedTab, tab, "and shows the tab");
  await TestUtils.waitForCondition(
    () => parts.bar.hidden,
    "where the card, its tab shown, hides"
  );
});

add_task(async function the_scrubber_shows_and_moves_the_position() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden && !parts.position.hidden,
    "the card shows the position"
  );
  Assert.equal(parts.length.textContent, "0:05", "and the length");
  Assert.equal(Number(parts.scrubber.max), 5, "which the scrubber spans");
  Assert.ok(!parts.scrubber.disabled, "a video can be moved to a time");
  const shown = parts.time.textContent;
  await TestUtils.waitForCondition(
    () => parts.time.textContent !== shown,
    "the time played moves on as it plays"
  );

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.document.querySelector("video").pause();
  });
  parts.scrubber.value = "4";
  parts.scrubber.dispatchEvent(new Event("input"));
  Assert.equal(parts.time.textContent, "0:04", "a drag shows its time");
  parts.scrubber.dispatchEvent(new Event("change"));
  await TestUtils.waitForCondition(
    async () => Math.abs((await videoTime(tab)) - 4) < 0.5,
    "and its release moves the video there"
  );
});

add_task(async function track_buttons_follow_what_the_page_offers() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  Assert.ok(
    parts.previous.disabled && parts.next.disabled,
    "a page with no tracks leaves both track buttons disabled"
  );
  Assert.ok(
    !parts.previous.hidden && !parts.next.hidden,
    "and shown, so the card keeps its shape"
  );

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.setActionHandler("nexttrack", () => {
      content.document.body.dataset.next = "yes";
    });
  });
  await TestUtils.waitForCondition(
    () => !parts.next.disabled,
    "next track is enabled"
  );
  Assert.ok(parts.previous.disabled, "and previous, which it lacks, is not");
  await clickOn(parts.next, "the next");
  await TestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        tab.linkedBrowser,
        [],
        () => content.document.body.dataset.next === "yes"
      ),
    "and plays it"
  );
});

add_task(async function the_card_goes_with_the_tab_that_played() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  await untilRestored(observer.tabFor(ids.tabs[0]));
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      TITLED_TAB_URL.replace("%s", "media")
    ),
    10_000,
    "a tab of its own opening"
  );
  await playVideo(tab);
  await selectTab(observer.tabFor(ids.tabs[0]));
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "heard, it shows");
  BrowserTestUtils.removeTab(tab);
  await TestUtils.waitForCondition(
    () => parts.bar.hidden,
    "with the tab that played gone, nothing is left to control"
  );
});

add_task(async function the_card_spans_the_top_of_the_footer() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  // The footer's content box, inside the room at each side of the panel's
  // content (`sval-panel.css`).
  const footerEl = SvalPanel._els.footer;
  const footer = footerEl.getBoundingClientRect();
  const style = window.getComputedStyle(footerEl);
  const own = parts.bar.getBoundingClientRect();
  sameLength(
    own.left,
    footer.left + parseFloat(style.paddingLeft),
    "from the footer's start"
  );
  sameLength(
    own.right,
    footer.right - parseFloat(style.paddingRight),
    "to its end"
  );
  Assert.lessOrEqual(
    own.bottom,
    SvalPanel._els.favorites.parentElement.getBoundingClientRect().top + 2,
    "above Favorites"
  );
});

add_task(async function play_works_after_the_next_track() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  // A player that swaps in the next track paused, and plays through its own
  // Media Session handler, as video sites do.
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    const session = content.navigator.mediaSession;
    session.setActionHandler("nexttrack", () => {
      const old = content.document.querySelector("video");
      const next = content.document.createElement("video");
      next.src = old.src;
      next.loop = true;
      next.addEventListener("play", () => (session.playbackState = "playing"));
      next.addEventListener("pause", () => (session.playbackState = "paused"));
      old.pause();
      old.remove();
      content.document.body.append(next);
    });
    session.setActionHandler("play", () =>
      content.document.querySelector("video").play()
    );
  });
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden && !parts.next.disabled,
    "next track is enabled"
  );
  await clickOn(parts.next, "the next");
  await TestUtils.waitForCondition(
    () => parts.bar.getAttribute("data-media") === "play",
    "the next track waits, paused"
  );
  await clickOn(parts.toggle, "the toggle");
  await TestUtils.waitForCondition(
    async () => !(await videoPaused(tab)),
    "and play plays it"
  );
});

add_task(async function stop_ends_the_media_and_puts_the_card_away() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  await clickOn(parts.stop, "the stop");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video stops");
  await TestUtils.waitForCondition(() => parts.bar.hidden, "the card goes");
  await TestUtils.waitForTick();
  Assert.ok(parts.bar.hidden, "and stays away while the tab is stopped");

  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelector("video").play()
  );
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden,
    "the card comes back once the tab plays again"
  );
});

add_task(async function the_card_shows_the_pages_artwork() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  Assert.ok(
    !parts.art.parentElement.hasAttribute("data-art"),
    "a page with no artwork shows its tab's icon"
  );

  const cover =
    "data:image/svg+xml," +
    encodeURIComponent(
      "<svg xmlns='http://www.w3.org/2000/svg' width='8' height='8'/>"
    );
  await SpecialPowers.spawn(tab.linkedBrowser, [cover], src => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "A Song",
      artwork: [
        { src: "https://example.com/small.png", sizes: "96x96" },
        { src, sizes: "512x512" },
      ],
    });
  });
  await TestUtils.waitForCondition(
    () => parts.art.parentElement.hasAttribute("data-art"),
    "the page's artwork shows"
  );
  Assert.ok(
    parts.art.parentElement.hasAttribute("data-art"),
    "filling the frame"
  );
  const remote = new URL(parts.art.getAttribute("src"));
  Assert.equal(remote.protocol, "moz-remote-image:", "decoded outside");
  Assert.equal(
    remote.searchParams.get("url"),
    cover,
    "the window, from the page's largest artwork"
  );
  Assert.equal(
    remote.searchParams.get("innerWindowId"),
    String(tab.linkedBrowser.browsingContext.currentWindowGlobal.innerWindowId),
    "loaded for the page that named it"
  );
  await TestUtils.waitForCondition(
    () => parts.art.complete && parts.art.naturalWidth > 0,
    "and it draws"
  );
});

add_task(async function artwork_that_fails_to_load_leaves_its_icon() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "A Song",
      artwork: [
        { src: "https://example.com/no-such-cover.png", sizes: "512x512" },
      ],
    });
  });
  await TestUtils.waitForCondition(
    () => parts.title.textContent === "A Song",
    "the card takes the page's metadata"
  );
  await TestUtils.waitForCondition(
    () => !parts.art.parentElement.hasAttribute("data-art"),
    "artwork that fails gives way to the tab's icon"
  );
  const shown = parts.time.textContent;
  await TestUtils.waitForCondition(
    () => parts.time.textContent !== shown,
    "the card redraws as the video plays"
  );
  Assert.ok(
    !parts.art.parentElement.hasAttribute("data-art"),
    "and stays given way as the card redraws"
  );
});

add_task(async function a_narrower_panel_drops_controls_in_stages() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  const footer = SvalPanel._els.footer;
  const style = window.getComputedStyle(footer);
  const sides =
    style.boxSizing === "border-box"
      ? parseFloat(style.paddingLeft) + parseFloat(style.paddingRight)
      : 0;
  const shown = el => el.getBoundingClientRect().width > 0;
  // The card at a footer this wide inside its padding; reading a box lays
  // the footer out, its container queries included.
  const at = width => {
    footer.style.maxWidth = `${width + sides}px`;
    const own = parts.bar.getBoundingClientRect();
    Assert.lessOrEqual(
      own.right,
      footer.getBoundingClientRect().right + 1,
      `at ${width}px the card keeps inside the footer`
    );
    for (const button of [parts.previous, parts.toggle, parts.next]) {
      if (shown(button)) {
        Assert.lessOrEqual(
          button.getBoundingClientRect().right,
          own.right + 1,
          `at ${width}px each button keeps inside the card`
        );
      }
    }
  };
  try {
    at(250);
    Assert.ok(
      [
        parts.tabButton,
        parts.position,
        parts.pictureInPicture,
        parts.previous,
        parts.stop,
      ].every(shown),
      "a wide card shows all it holds"
    );
    const pip = parts.pictureInPicture.getBoundingClientRect();
    const stop = parts.stop.getBoundingClientRect();
    const play = parts.toggle.getBoundingClientRect();
    sameLength(
      play.left + play.width / 2 - pip.left,
      stop.right - (play.left + play.width / 2),
      "Play/Pause stands midway between Picture-in-Picture and Stop"
    );
    at(180);
    Assert.ok(
      !shown(parts.stop) && !shown(parts.pictureInPicture),
      "narrower, it drops Picture-in-Picture and Stop"
    );
    Assert.ok(
      shown(parts.tabButton) && shown(parts.position),
      "and keeps its tab and position"
    );
    at(150);
    Assert.ok(
      !shown(parts.tabButton) && !shown(parts.position),
      "narrower still, it drops those"
    );
    Assert.ok(
      [parts.previous, parts.toggle, parts.next].every(shown),
      "keeping the three buttons"
    );
    const full = parts.toggle.getBoundingClientRect().width;
    at(120);
    Assert.less(
      parts.toggle.getBoundingClientRect().width,
      full,
      "which then shrink"
    );
    Assert.ok(shown(parts.previous), "all three");
    at(80);
    Assert.ok(
      !shown(parts.previous) && !shown(parts.next) && shown(parts.toggle),
      "until Play/Pause is left alone"
    );
    Assert.ok(parts.toggle.title, "naming what plays on hover");
  } finally {
    footer.style.removeProperty("max-width");
  }
});

add_task(async function the_narrowest_panel_keeps_the_card_to_its_button() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  atTaskEnd(() => {
    SvalPanel.settings.panelWidth = null;
    SvalPanel._applyPanelWidth();
  });
  SvalPanel.settings.panelWidth = 48;
  SvalPanel._applyPanelWidth();
  const own = parts.bar.getBoundingClientRect();
  const button = parts.toggle.getBoundingClientRect();
  Assert.greater(button.height, 0, "Play/Pause shows");
  Assert.lessOrEqual(
    own.height,
    button.height + 12,
    "in a card no taller than it needs"
  );
  const footer = SvalPanel._els.footer.getBoundingClientRect();
  for (const [el, what] of [
    [SvalPanel._els.favorites.parentElement, "Favorites"],
    [SvalPanel._els.footer.querySelector(".sval-feedback-button"), "Feedback"],
  ]) {
    const box = el.getBoundingClientRect();
    Assert.ok(
      box.height > 0 && box.bottom <= footer.bottom + 1,
      `${what} still shows below it`
    );
  }
});
