/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * What the media button's and the now-playing card's browser test files
 * share: a page playing media, another tab to leave it behind, and the
 * card's parts. Each file loads this with `loadSubScript` into its own
 * scope, after `sval_switcher_helpers.js`.
 */

/* exported playVideo, videoPaused, frameIn, mediaPlaysWithoutAsking, showAnotherTab, card */

/**
 * Plays a looping media element with sound in `tab`'s page, and waits for
 * Firefox to mark the tab audible. Its five seconds of tone are made in the
 * page as a WAV file: the media controller takes only media longer than
 * `media.mediacontrol.eligible.media.duration.s`.
 *
 * @param {Element} tab A loaded tab.
 * @param {object} [context] The frame of the tab to play in, its own page
 *   when left out.
 */
async function playVideo(tab, context = tab.linkedBrowser) {
  await SpecialPowers.spawn(context, [], async () => {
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
 * Adds a frame of another site to `context`'s page.
 *
 * @param {object} context A browser, or a frame's browsing context.
 * @returns {Promise<BrowsingContext>} the frame's, once it has loaded.
 */
function frameIn(context) {
  return within(
    SpecialPowers.spawn(context, [ORG_PAGE], async url => {
      const frame = content.document.createElement("iframe");
      const loaded = ContentTaskUtils.waitForEvent(frame, "load");
      frame.src = url;
      content.document.body.append(frame);
      await loaded;
      return frame.browsingContext;
    }),
    10_000,
    "the frame loading"
  );
}

/** Sets the prefs each file's media plays under, as its `add_setup`. */
async function mediaPlaysWithoutAsking() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["media.autoplay.site-permission-only.default", 1],
      // Firefox's own delay before it takes `soundplaying` off a tab, which
      // the test profile sets to nothing: the controls must not wait for it.
      ["browser.tabs.delayHidingAudioPlayingIconMS", 3000],
    ],
  });
}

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
