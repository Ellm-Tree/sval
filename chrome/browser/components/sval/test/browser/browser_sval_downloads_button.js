/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * The header's Downloads button (`SvalDownloadsButton`): one of Sval's own
 * controls, a circle, that opens the Downloads panel, rings its glyph with
 * the progress of the downloads under way, shows the header's dot once a
 * download finishes unseen, and moves for a download the panel doesn't
 * open for. A download in another window's Workspace changes nothing on
 * it (`browser_sval_downloads_workspaces.js`).
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

const BUTTON_ID = "sval-downloads-button";
const button = () => document.getElementById(BUTTON_ID);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

add_task(async function the_button_is_svals_own_and_opens_the_panel() {
  Assert.equal(
    document.getElementById("downloads-button"),
    null,
    "Firefox's button is gone"
  );
  Assert.ok(button().classList.contains("sval-control"), "one of Sval's");
  Assert.ok(
    document.getElementById("sval-toolbar-records").contains(button()),
    "in the header's records, with History"
  );
  Assert.ok(button().checkVisibility(), "shown before any download");
  Assert.equal(
    (await accessibleOf(button())).role,
    Ci.nsIAccessibleRole.ROLE_PUSHBUTTON,
    "a reader hears a button"
  );
  Assert.ok((await accessibleOf(button())).name, "with a name");
  checkButtonShapes(button().parentElement, "the Downloads button");

  const shown = downloadsPanelEvent();
  await clickOn(button(), "the Downloads button");
  const panel = await within(shown, 10_000, "the Downloads panel opening");
  atTaskEnd(() => closeDownloadsPanel());
  Assert.ok(button().contains(panel.anchorNode), "from the button");
  Assert.ok(button().hasAttribute("open"), "which shows it open");
  await closeDownloadsPanel();
  Assert.ok(!button().hasAttribute("open"), "until it closes");
});

add_task(async function a_download_under_way_rings_the_button() {
  await downloadsGoToATempFolder();
  const { release } = await heldDownload("ring.bin");
  await closeDownloadsPanel();
  await TestUtils.waitForCondition(
    () => button().hasAttribute("progress"),
    "the button shows progress"
  );
  const progress = parseFloat(
    button().style.getPropertyValue("--sval-dl-progress")
  );
  Assert.greater(progress, 0, "as a share of the whole");
  Assert.lessOrEqual(progress, 100);
  Assert.notEqual(
    getComputedStyle(button(), "::before").content,
    "none",
    "drawn as a ring"
  );
  await release();
  await TestUtils.waitForCondition(
    () => !button().hasAttribute("progress"),
    "the ring goes once the download is done"
  );
});

add_task(async function a_download_that_finishes_unseen_draws_the_dot() {
  await downloadsGoToATempFolder();
  const { release } = await heldDownload("unseen.bin");
  // The download opened the panel; the user closed it before the end.
  await closeDownloadsPanel();
  await release();
  await TestUtils.waitForCondition(
    () => button().getAttribute("attention") === "success",
    "the button wants a look"
  );
  Assert.notEqual(
    getComputedStyle(button(), "::after").content,
    "none",
    "with the header's dot"
  );
  await openDownloads();
  await TestUtils.waitForCondition(
    () => !button().hasAttribute("attention"),
    "opening the panel is the look"
  );
});

add_task(async function a_second_download_moves_the_button() {
  await downloadsGoToATempFolder();
  const first = await heldDownload("first.bin");
  await closeDownloadsPanel();
  const moved = [];
  const watch = new MutationObserver(() => {
    const type = button().getAttribute("notification");
    if (type) {
      moved.push(type);
    }
  });
  watch.observe(button(), { attributeFilter: ["notification"] });
  atTaskEnd(() => watch.disconnect());
  // With a download under way, the next leaves the panel closed
  // (`DownloadsDataCtor._notifyDownloadEvent`), and says so on the button.
  const second = await heldDownload("second.bin");
  await TestUtils.waitForCondition(
    () => moved.includes("start"),
    "the button moves for the new download"
  );
  Assert.equal(downloadsPanelState(), "closed", "and the panel stays shut");
  await first.release();
  await second.release();
});
