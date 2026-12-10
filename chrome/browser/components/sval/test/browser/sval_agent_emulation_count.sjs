/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// A page the cache may keep for an hour, counting the requests that reach
// the server for it, by its query. `?read=<key>` answers the count for
// `<key>` and is never cached.
function handleRequest(request, response) {
  const query = new URLSearchParams(request.queryString);
  if (query.has("read")) {
    response.setHeader("Content-Type", "text/plain", false);
    response.setHeader("Cache-Control", "no-store", false);
    response.write(getState(`count-${query.get("read")}`) || "0");
    return;
  }
  const key = `count-${query.get("key")}`;
  const count = Number(getState(key) || "0") + 1;
  setState(key, String(count));
  response.setHeader("Content-Type", "text/html; charset=utf-8", false);
  response.setHeader("Cache-Control", "max-age=3600", false);
  response.write(`<!doctype html><title>Count</title><p>${count}</p>`);
}
