/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pip_helpers.js */

/**
 * The now-playing card's Picture-in-Picture button opens the video of the
 * tab it stands for in a player of its own, and is disabled for media with
 * no picture.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pip_helpers.js",
  this
);

const { SvalMediaVideo } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMediaVideo.sys.mjs"
);

const VIDEO_PAGE = ROOT + "sval_media_gate_page.html";

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await SpecialPowers.pushPrefEnv({
    // Opening picture-in-picture records that its toggle was used
    // (`PictureInPictureChild.sys.mjs`). Undone when the file ends.
    clear: [["media.videocontrols.picture-in-picture.video-toggle.has-used"]],
  });
});

// Served from Mozilla's picture-in-picture tests (`!/` in browser.toml): a
// picture with no sound track.
const PICTURE =
  "https://example.com/browser/toolkit/components/pictureinpicture/tests/test-video-long.mp4";

/**
 * Plays a looping five-second tone in `browser`'s page, made in the page as
 * a WAV file, as the media controller takes only media longer than
 * `media.mediacontrol.eligible.media.duration.s`. With `picture`, the tone
 * plays from an `<audio>` beside a playing video with no sound, a pairing
 * Picture-in-Picture does not open on its own as the tab is left
 * (`videoIsPiPEligible` wants sound); without it, from a `<video>` with no
 * picture, as an audio player can keep one.
 *
 * @param {object} browser
 * @param {?string} picture The video's address, or null for none.
 */
async function playMedia(browser, picture) {
  atTaskEnd(() =>
    within(
      SpecialPowers.spawn(browser, [], () => {
        for (const media of content.document.querySelectorAll("audio, video")) {
          media.pause();
        }
      }),
      10_000,
      "the media stopping"
    )
  );
  const played = await SpecialPowers.spawn(
    browser,
    [picture],
    async pictureSrc => {
      const doc = content.document;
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
      const tone = doc.createElement(pictureSrc ? "audio" : "video");
      tone.src = content.URL.createObjectURL(blob);
      tone.loop = true;
      const media = [tone];
      if (pictureSrc) {
        const video = doc.createElement("video");
        video.src = pictureSrc;
        video.loop = true;
        media.push(video);
      }
      doc.body.append(...media);
      try {
        await Promise.all(media.map(m => m.play()));
        return "playing";
      } catch (e) {
        return e.name;
      }
    }
  );
  Assert.equal(played, "playing", "the media plays");
  const tab = gBrowser.getTabForBrowser(browser);
  await TestUtils.waitForCondition(
    () => tab.hasAttribute("soundplaying"),
    "the tab is playing sound"
  );
}

/**
 * Opens a page playing media, and shows the tab it opened from, so the card
 * stands for the media.
 *
 * @param {?string} picture {@link playMedia}'s.
 * @returns {Promise<Element>} The media's tab.
 */
async function mediaBehind(picture) {
  allowMediaOn(VIDEO_PAGE);
  const first = gBrowser.selectedTab;
  const tab = await openPage(VIDEO_PAGE);
  await playMedia(tab.linkedBrowser, picture);
  await selectTab(first);
  await TestUtils.waitForCondition(
    () => !SvalPanel._els.mediaBar.hidden,
    "the card shows"
  );
  return tab;
}

/** The card's Picture-in-Picture button. */
function pipButton() {
  return SvalPanel._els.mediaBar.querySelector(
    '[data-command="mediaPictureInPicture"]'
  );
}

add_task(async function the_button_opens_the_video_in_a_player() {
  const tab = await mediaBehind(PICTURE);
  const button = pipButton();
  Assert.equal(
    button.parentElement.firstElementChild,
    button,
    "the button starts the controls"
  );
  await TestUtils.waitForCondition(
    () => !button.disabled,
    "the button is enabled for a video"
  );

  const opened = BrowserTestUtils.domWindowOpenedAndLoaded(null);
  await clickOn(button, "the Picture-in-Picture button");
  const player = await within(
    opened,
    10_000,
    "a Picture-in-Picture window opening"
  );
  atTaskEnd(async () => {
    if (!player.closed) {
      await within(
        BrowserTestUtils.closeWindow(player),
        10_000,
        "the Picture-in-Picture window closing"
      );
    }
  });
  Assert.equal(
    player.document.documentElement.getAttribute("windowtype"),
    "Toolkit:PictureInPicture",
    "the window is a video's player"
  );
  Assert.ok(
    await within(
      SpecialPowers.spawn(tab.linkedBrowser, [], () =>
        ContentTaskUtils.waitForCondition(
          () =>
            content.document.querySelector("video").isCloningElementVisually,
          "the video showing in the window"
        ).then(() => true)
      ),
      10_000,
      "the video showing in the window"
    ),
    "the tab's video shows in the window"
  );
  await TestUtils.waitForCondition(
    () => SvalPanel._els.mediaBar.hidden,
    "the card goes while the player shows the video"
  );
});

add_task(async function the_button_is_disabled_for_sound_alone() {
  const tab = await mediaBehind(null);
  Assert.equal(
    await SvalMediaVideo.videoFrameOf(tab),
    null,
    "the page has no video to open"
  );
  // The card asked before this task did, over the same channel.
  await TestUtils.waitForTick();
  Assert.ok(pipButton().disabled, "so the button is disabled");
});
