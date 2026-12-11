/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Answers sval_worker_import_script.js, a file that exists only here, with
 * the type of the client that asked for it: through `clients.get` for
 * `?get`, through `clients.matchAll` for `?matchAll`.
 */

self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", event =>
  event.waitUntil(self.clients.claim())
);

async function clientType(url, clientId) {
  if (url.search === "?get") {
    const client = await self.clients.get(clientId);
    return client ? client.type : "none";
  }
  const all = await self.clients.matchAll({ type: "worker" });
  const client = all.find(each => each.id === clientId);
  return client ? client.type : "none";
}

self.addEventListener("fetch", event => {
  const url = new URL(event.request.url);
  if (!url.pathname.endsWith("/sval_worker_import_script.js")) {
    return;
  }
  event.respondWith(
    clientType(url, event.clientId).then(
      type =>
        new Response(`self.foundClient = ${JSON.stringify(type)};`, {
          headers: { "Content-Type": "text/javascript" },
        })
    )
  );
});
