/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * A download held back as possibly harmful shows in the Downloads panel as
 * a warning, and its review says why and lets the user allow it or delete
 * it. A file the user's organization blocks can't be allowed.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Adds a download held back with `verdict`, its data saved beside where its
 * file would go, as a reputation check leaves one.
 *
 * @param {string} name
 * @param {object} errorObj The block, as `DownloadError` serializes it.
 * @returns {Promise<object>} The download.
 */
async function heldBack(name, errorObj) {
  const dir = Services.prefs.getStringPref("browser.download.dir");
  const path = PathUtils.join(dir, name);
  const partFilePath = `${path}.part`;
  await IOUtils.writeUTF8(partFilePath, "held back");
  const download = await Downloads.createDownload({
    source: `${ROOT}sval_agent_download.sjs?name=${name}`,
    target: { path, partFilePath },
    hasBlockedData: true,
    errorObj,
  });
  const list = await Downloads.getList(Downloads.PUBLIC);
  await list.add(download);
  await download.refresh();
  return download;
}

const review = () => document.getElementById("sval-downloads-review");
const allowButton = () =>
  document.getElementById("sval-downloads-review-allow");
const deleteButton = () =>
  document.getElementById("sval-downloads-review-remove");
const mainOf = name => rowOf(name).querySelector(".sval-download-main");

/**
 * Opens the review of the row listing `name`, with a press on the row.
 *
 * @param {string} name
 */
async function openReview(name) {
  await TestUtils.waitForCondition(() => rowOf(name), `${name} is listed`);
  await clickOn(mainOf(name), "the held-back row");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(review()),
    "the review shows in place of the list"
  );
}

add_task(async function a_held_back_download_warns_and_can_be_allowed() {
  await downloadsGoToATempFolder();
  const download = await heldBack("uncommon.exe", {
    becauseBlockedByReputationCheck: true,
    reputationCheckVerdict: Downloads.Error.BLOCK_VERDICT_UNCOMMON,
  });
  await openDownloads();
  await TestUtils.waitForCondition(
    () => rowOf("uncommon.exe")?.dataset.state === "review",
    "the row warns about the download"
  );
  await openReview("uncommon.exe");
  Assert.equal(
    review().dataset.verdict,
    Downloads.Error.BLOCK_VERDICT_UNCOMMON
  );
  Assert.ok(
    BrowserTestUtils.isHidden(document.getElementById("sval-downloads-list")),
    "the list makes way for it"
  );
  Assert.equal(
    document.activeElement,
    deleteButton(),
    "the keyboard lands on Delete File, the safe choice"
  );
  Assert.ok(BrowserTestUtils.isVisible(allowButton()), "Allow is offered");
  Assert.ok(
    BrowserTestUtils.isHidden(
      document.getElementById("sval-downloads-review-learn-more")
    ),
    "with no link for a file that is only uncommon"
  );
  const group = await accessibleOf(review());
  Assert.ok(group.name, "a reader hears the review's title as its name");
  Assert.ok(group.description, "and why the file was held back");

  await clickOn(
    document.getElementById("sval-downloads-review-back"),
    "the review's Back"
  );
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isHidden(review()),
    "Back goes to the list"
  );
  Assert.equal(
    document.activeElement,
    mainOf("uncommon.exe"),
    "on the row it came from"
  );

  await openReview("uncommon.exe");
  await clickOn(allowButton(), "Allow Download");
  await TestUtils.waitForCondition(
    () => rowOf("uncommon.exe")?.dataset.state === "done",
    "allowed, the download is done"
  );
  Assert.ok(download.succeeded);
  Assert.ok(await IOUtils.exists(download.target.path), "with its file saved");
});

add_task(async function a_held_back_download_can_be_deleted() {
  await downloadsGoToATempFolder();
  const download = await heldBack("unwanted.exe", {
    becauseBlockedByReputationCheck: true,
    reputationCheckVerdict: Downloads.Error.BLOCK_VERDICT_POTENTIALLY_UNWANTED,
  });
  await openDownloads();
  await openReview("unwanted.exe");
  await clickOn(deleteButton(), "Delete File");
  await TestUtils.waitForCondition(
    () => !rowOf("unwanted.exe"),
    "the row leaves the list"
  );
  Assert.ok(BrowserTestUtils.isHidden(review()), "the list shows again");
  Assert.ok(
    !(await IOUtils.exists(download.target.partFilePath)),
    "and what it fetched is deleted"
  );
});

add_task(async function a_file_the_organization_blocks_cannot_be_allowed() {
  await downloadsGoToATempFolder();
  await heldBack("blocked.exe", {
    becauseBlockedByContentAnalysis: true,
    reputationCheckVerdict: Downloads.Error.BLOCK_VERDICT_MALWARE,
  });
  await openDownloads();
  await openReview("blocked.exe");
  Assert.ok(BrowserTestUtils.isHidden(allowButton()), "Allow is not offered");
  Assert.ok(BrowserTestUtils.isVisible(deleteButton()), "Delete File is");
});

add_task(async function a_harmful_files_review_links_the_details() {
  await downloadsGoToATempFolder();
  await heldBack("harmful.exe", {
    becauseBlockedByReputationCheck: true,
    reputationCheckVerdict: Downloads.Error.BLOCK_VERDICT_MALWARE,
  });
  await openDownloads();
  await openReview("harmful.exe");
  const link = document.getElementById("sval-downloads-review-learn-more");
  Assert.ok(BrowserTestUtils.isVisible(link), "the review links the details");
  Assert.ok(
    link.href.startsWith(
      Services.urlFormatter.formatURLPref("app.support.baseURL")
    ),
    "on Sval's site"
  );
  Assert.ok(link.href.endsWith("/harmful-downloads"), "for harmful files");
});
