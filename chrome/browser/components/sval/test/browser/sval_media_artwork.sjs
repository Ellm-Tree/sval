/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// A page's Media Session artwork, as its server sees the requests for it.
// `?key=K` serves a picture and records the request's cookies under K;
// `?seen=K` answers with what was recorded, or "null" if K was never asked
// for. `?cookie=V` sets the cookie art=V for this host, in the jar of
// whichever page loads it.
function handleRequest(request, response) {
  response.setHeader("Cache-Control", "no-store", false);
  const query = new URLSearchParams(request.queryString);
  if (query.has("seen")) {
    response.setHeader("Content-Type", "application/json", false);
    response.write(
      getSharedState(`sval-media-artwork-${query.get("seen")}`) || "null"
    );
    return;
  }
  if (query.has("cookie")) {
    response.setHeader(
      "Set-Cookie",
      `art=${query.get("cookie")}; SameSite=None; Secure; Path=/`,
      false
    );
    response.setHeader("Content-Type", "text/html", false);
    response.write("<!doctype html><title>cookie</title>");
    return;
  }
  setSharedState(
    `sval-media-artwork-${query.get("key")}`,
    JSON.stringify({
      cookie: request.hasHeader("Cookie") ? request.getHeader("Cookie") : "",
    })
  );
  response.setHeader("Content-Type", "image/svg+xml", false);
  response.write(
    '<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40">' +
      '<rect width="40" height="40" fill="#888"/></svg>'
  );
}
