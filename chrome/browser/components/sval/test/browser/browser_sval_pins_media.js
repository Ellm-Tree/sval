/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_media_helpers.js */

/**
 * A pin whose page plays carries a media button that pauses it, a pin folder
 * carries one for the pins inside, and the button goes once they are quiet.
 * The Workspace's button and the now-playing card follow a pin's page as
 * they follow a tab.
 */

for (const helpers of [
  "sval_switcher_helpers.js",
  "sval_media_helpers.js",
  "sval_pins_helpers.js",
]) {
  Services.scriptloader.loadSubScript(
    getRootDirectory(gTestPath) + helpers,
    this
  );
}

add_setup(async function () {
  await mediaPlaysWithoutAsking();
  await pinsSetup();
});

/**
 * @param {string} guid A pin's or a pin folder's.
 * @returns {?Element} the media button beside its tile.
 */
function buttonOf(guid) {
  return tileOf(guid)
    .closest(".sval-pin-slot")
    .querySelector(".sval-pin-audio");
}

add_task(async function a_pins_button_pauses_its_page() {
  const guid = await pinFavorite(PAGE, "A pin");
  const tab = await clickTile(guid, PAGE);
  await playVideo(tab);
  await TestUtils.waitForCondition(
    () => buttonOf(guid)?.title.startsWith("Pause "),
    "the pin offers to pause"
  );
  await clickOn(buttonOf(guid), "the pin's media button");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  await TestUtils.waitForCondition(
    () => !buttonOf(guid),
    "and the button goes"
  );
});

add_task(async function a_press_lasts_through_a_change_in_the_media() {
  const guid = await pinFavorite(PAGE, "A pin");
  const tab = await clickTile(guid, PAGE);
  await playVideo(tab);
  await TestUtils.waitForCondition(
    () => buttonOf(guid)?.title.startsWith("Pause "),
    "the pin offers to pause"
  );
  await untilClickable(buttonOf(guid), "the pin's media button");
  EventUtils.synthesizeMouseAtCenter(buttonOf(guid), { type: "mousedown" });
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "The Next Song",
    });
  });
  await TestUtils.waitForCondition(
    () => buttonOf(guid)?.title.includes("The Next Song"),
    "the button follows the page to its next song"
  );
  EventUtils.synthesizeMouseAtCenter(buttonOf(guid), { type: "mouseup" });
  await TestUtils.waitForCondition(
    () => videoPaused(tab),
    "the press still pauses the video"
  );
});

add_task(async function a_pin_folders_button_pauses_the_pin_inside() {
  const folder = await pinsFolder("Social");
  const guid = await pinFavorite(PAGE, "Inside", { parentGuid: folder });
  await untilPinShows(folder);
  await SvalPinPages.of(window).select({ guid, url: PAGE, name: "Inside" });
  await TestUtils.waitForCondition(
    () =>
      selectedPinGuid() === guid &&
      gBrowser.selectedBrowser.currentURI.spec === PAGE &&
      !gBrowser.selectedTab.hasAttribute("busy"),
    "the pin inside is shown"
  );
  const tab = gBrowser.selectedTab;
  await playVideo(tab);
  await TestUtils.waitForCondition(
    () => buttonOf(folder)?.title.startsWith("Pause "),
    "the folder offers to pause"
  );
  await clickOn(buttonOf(folder), "the folder's media button");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  await TestUtils.waitForCondition(
    () => !buttonOf(folder),
    "and the button goes"
  );
});

add_task(async function the_card_follows_a_pins_page() {
  const guid = await pinFavorite(PAGE, "A pin");
  const tab = await clickTile(guid, PAGE);
  await playVideo(tab);
  await showAnotherTab();
  const { bar } = card();
  await TestUtils.waitForCondition(
    () => !bar.hidden && bar.getAttribute("data-media") === "pause",
    "the card shows the pin's video playing"
  );
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelector("video").pause()
  );
  await TestUtils.waitForCondition(
    () => bar.getAttribute("data-media") === "play",
    "and that it paused"
  );
});
