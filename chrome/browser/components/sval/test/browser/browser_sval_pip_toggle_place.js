/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The Picture-in-Picture toggle over a video sits halfway down the video's
 * edge, clear of the rows of controls players draw along the top and the
 * bottom. It stays away while the player has a Picture-in-Picture button of
 * its own over the video.
 */

const VIDEO_PAGE = ROOT + "sval_pip_video_page.html";

/**
 * Points at the page's video and reads the toggle once it has answered.
 *
 * @param {Element} browser
 * @param {boolean} shown Whether the toggle is expected.
 * @returns {Promise<{above: number, below: number}|null>} the room over and
 *   under the toggle, or null while it is not drawn.
 */
async function pointAtVideo(browser, shown) {
  // The first move sets the page tracking the pointer, so each try moves.
  let step = 0;
  let answer;
  await TestUtils.waitForCondition(
    async () => {
      await BrowserTestUtils.synthesizeMouse(
        "#call",
        60 + (step++ % 20),
        60,
        { type: "mousemove" },
        browser
      );
      answer = await SpecialPowers.spawn(browser, [], () => {
        const video = content.document.getElementById("call");
        const root = video.openOrClosedShadowRoot;
        const toggle = root?.getElementById("pictureInPictureToggle");
        if (!root?.querySelector(".controlsOverlay.hovering")) {
          return "not hovering";
        }
        const box = toggle.getBoundingClientRect();
        const over = video.getBoundingClientRect();
        return box.height
          ? { above: box.top - over.top, below: over.bottom - box.bottom }
          : null;
      });
      return answer !== "not hovering" && !!answer === shown;
    },
    `the toggle ${shown ? "showing" : "staying away"}`
  );
  return answer;
}

add_task(async function the_toggle_sits_halfway_down() {
  const tab = await openPage(VIDEO_PAGE);
  const { above, below } = await pointAtVideo(tab.linkedBrowser, true);
  sameLength(above, below, "the room over the toggle and under it");
  BrowserTestUtils.removeTab(tab);
});

add_task(async function a_players_own_button_replaces_the_toggle() {
  const tab = await openPage(VIDEO_PAGE);
  const browser = tab.linkedBrowser;
  const setButton = attributes =>
    SpecialPowers.spawn(browser, [attributes], given => {
      const doc = content.document;
      const button =
        doc.getElementById("own") ??
        doc.body.appendChild(doc.createElement("button"));
      for (const name of [...button.getAttributeNames()]) {
        button.removeAttribute(name);
      }
      for (const [name, value] of Object.entries({ id: "own", ...given })) {
        button.setAttribute(name, value);
      }
      const { left, top } = doc.getElementById("call").getBoundingClientRect();
      Object.assign(button.style, {
        position: "absolute",
        left: `${left + 10}px`,
        top: `${top + 10}px`,
        width: "30px",
        height: "30px",
      });
      if (given.hidden) {
        button.style.display = "none";
      }
    });

  for (const attributes of [
    { class: "vjs-picture-in-picture-control" },
    { class: "jw-icon-pip" },
    { "aria-label": "Enter Picture-in-Picture" },
    { "data-plyr": "pip" },
    { class: "PlayerPipButton" },
  ]) {
    await setButton(attributes);
    info(JSON.stringify(attributes));
    Assert.equal(await pointAtVideo(browser, false), null, "no toggle");
  }
  for (const attributes of [
    { class: "pipeline-settings" },
    { class: "jw-icon-pip", hidden: "true" },
    { class: "jw-icon-pip", disabled: "true" },
  ]) {
    await setButton(attributes);
    info(JSON.stringify(attributes));
    Assert.ok(await pointAtVideo(browser, true), "the toggle shows");
  }
  BrowserTestUtils.removeTab(tab);
});
