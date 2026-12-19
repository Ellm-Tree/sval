/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Play in a Picture-in-Picture window is the user's press, as Play on the
 * page is: it plays a video on a site that asks first, and plays none on a
 * site set never to play.
 */

const VIDEO_PAGE = ROOT + "sval_media_gate_page.html";

// Served from Mozilla's picture-in-picture tests (`!/` in browser.toml).
const VIDEO =
  "https://example.com/browser/toolkit/components/pictureinpicture/tests/test-video-long.mp4";

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    // Opening picture-in-picture records that its toggle was used
    // (`PictureInPictureChild.sys.mjs`). Undone when the file ends.
    clear: [["media.videocontrols.picture-in-picture.video-toggle.has-used"]],
  });
});

/**
 * Opens a page whose video the media gate kept from playing, and opens the
 * video in a Picture-in-Picture window.
 *
 * @returns {Promise<{browser: Element, player: Window}>}
 */
async function unplayedVideoInPlayer() {
  const { linkedBrowser: browser } = await openPage(VIDEO_PAGE);
  const played = await within(
    SpecialPowers.spawn(browser, [VIDEO], async src => {
      const video = content.document.createElement("video");
      video.width = 320;
      video.height = 240;
      video.loop = true;
      const loaded = ContentTaskUtils.waitForEvent(video, "loadeddata");
      video.preload = "auto";
      video.src = src;
      content.document.body.prepend(video);
      await loaded;
      return video.play().then(
        () => "playing",
        e => e.name
      );
    }),
    20_000,
    "the video loading"
  );
  Assert.equal(played, "NotAllowedError", "the page can't start the video");

  const opened = BrowserTestUtils.domWindowOpenedAndLoaded(null);
  await SpecialPowers.spawn(browser, [], () => {
    content.windowUtils.dispatchEventToChromeOnly(
      content.document.querySelector("video"),
      new content.CustomEvent("MozTogglePictureInPicture", { bubbles: true })
    );
  });
  const player = await within(opened, 10_000, "the Picture-in-Picture window");
  atTaskEnd(async () => {
    if (!player.closed) {
      await within(
        BrowserTestUtils.closeWindow(player),
        10_000,
        "the Picture-in-Picture window closing"
      );
    }
  });
  await within(
    SpecialPowers.spawn(browser, [], () =>
      ContentTaskUtils.waitForCondition(
        () => content.document.querySelector("video").isCloningElementVisually,
        "the video showing in the window"
      )
    ),
    10_000,
    "the video showing in the window"
  );
  return { browser, player };
}

/**
 * Presses Play in a Picture-in-Picture window.
 *
 * @param {Window} player
 */
async function pressPlay(player) {
  await clickOn(
    player.document.getElementById("playpause"),
    "Play in the Picture-in-Picture window"
  );
}

add_task(async function play_in_the_window_plays_on_a_site_that_asks_first() {
  const { browser, player } = await unplayedVideoInPlayer();
  await pressPlay(player);
  Assert.ok(
    await within(
      SpecialPowers.spawn(browser, [], async () => {
        const video = content.document.querySelector("video");
        await ContentTaskUtils.waitForCondition(
          () => !video.paused && video.currentTime > 0,
          "the video playing"
        );
        return true;
      }),
      10_000,
      "the video playing"
    ),
    "the video plays"
  );
});

add_task(async function play_in_the_window_is_refused_on_a_denied_site() {
  const principal =
    Services.scriptSecurityManager.createContentPrincipalFromOrigin(
      new URL(VIDEO_PAGE).origin
    );
  Services.perms.addFromPrincipal(
    principal,
    "autoplay-media",
    Services.perms.DENY_ACTION
  );
  atTaskEnd(() =>
    Services.perms.removeFromPrincipal(principal, "autoplay-media")
  );
  const { browser, player } = await unplayedVideoInPlayer();
  await pressPlay(player);
  // The press and this question reach the page over one channel, in order.
  Assert.ok(
    await within(
      SpecialPowers.spawn(
        browser,
        [],
        () => content.document.querySelector("video").paused
      ),
      10_000,
      "the page answering"
    ),
    "the video stays paused"
  );
});
