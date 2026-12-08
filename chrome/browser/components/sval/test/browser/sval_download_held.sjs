/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// A file served as an attachment that stops halfway, so its download stays
// under way until the test says: `?hold=<key>&name=<file>` sends the first
// half and holds the rest until a `?release=<key>` arrives. A request for a
// range, as a paused download's resume sends, gets the rest at once.
//
// What is held outlives the file that asked, because every file of a run
// shares this server, so each hold names its own key, and holds the last
// request that named it.
const HALF = "x".repeat(64 * 1024);
const BODY = HALF + HALF;
const ETAG = '"sval-download-held"';

function heldKey(key) {
  return `sval_download_held:${key}`;
}

function headers(response, name) {
  response.setHeader("Cache-Control", "no-cache", false);
  response.setHeader("Content-Type", "application/octet-stream", false);
  response.setHeader(
    "Content-Disposition",
    `attachment; filename="${name}"`,
    false
  );
  response.setHeader("Accept-Ranges", "bytes", false);
  response.setHeader("ETag", ETAG, false);
}

function handleRequest(request, response) {
  const query = new URLSearchParams(request.queryString);
  if (query.has("release")) {
    const key = heldKey(query.get("release"));
    getObjectState(key, waiting => {
      setObjectState(key, null);
      try {
        waiting?.write(HALF);
        waiting?.finish();
      } catch (e) {
        // A download paused or cancelled since has dropped its connection.
      }
    });
    response.setHeader("Content-Type", "text/plain", false);
    response.write("released");
    return;
  }
  const name = query.get("name") || "held.bin";
  const range = request.hasHeader("Range")
    ? /bytes=(\d+)-/.exec(request.getHeader("Range"))
    : null;
  if (range) {
    const from = Number(range[1]);
    response.setStatusLine(request.httpVersion, 206, "Partial Content");
    headers(response, name);
    response.setHeader(
      "Content-Range",
      `bytes ${from}-${BODY.length - 1}/${BODY.length}`,
      false
    );
    response.setHeader("Content-Length", String(BODY.length - from), false);
    response.write(BODY.slice(from));
    return;
  }
  response.processAsync();
  headers(response, name);
  response.setHeader("Content-Length", String(BODY.length), false);
  response.write(HALF);
  // A download tried again asks again, and its request is the one held.
  setObjectState(heldKey(query.get("hold")), response);
}
