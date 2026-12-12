/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// A download that finishes before its record is in history keeps its note
// there, the size and state it ended with, which are all a later session
// knows of it.

const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { DownloadHistory } = ChromeUtils.importESModule(
  "resource://gre/modules/DownloadHistory.sys.mjs"
);
const { Downloads } = ChromeUtils.importESModule(
  "resource://gre/modules/Downloads.sys.mjs"
);
const { PlacesUtils } = ChromeUtils.importESModule(
  "resource://gre/modules/PlacesUtils.sys.mjs"
);

const URL = "https://example.com/quick.txt";
const SIZE = 9;

do_get_profile();

add_task(async function a_quick_download_keeps_its_note() {
  const path = PathUtils.join(await makeTempDir("sval-quick"), "quick.txt");
  const download = await Downloads.createDownload({
    source: URL,
    target: path,
  });
  download.startTime = new Date();
  download.stopped = true;
  download.succeeded = true;
  download.target.size = SIZE;

  // The download starts, and has finished before its record is written.
  await Promise.all([
    DownloadHistory.addDownloadToHistory(download),
    DownloadHistory.updateMetaData(download),
  ]);

  const { annotations } = await PlacesUtils.history.fetch(URL, {
    includeAnnotations: true,
  });
  const note = annotations.get("downloads/metaData");
  Assert.ok(note, "history holds the download's note");
  Assert.equal(JSON.parse(note).fileSize, SIZE, "with its size");
});
