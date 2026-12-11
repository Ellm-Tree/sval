/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// An install that never finishes. Once it has run longer than the 60
// seconds any event gets, it tells the site's windows it is still running.
self.addEventListener("install", event => {
  event.waitUntil(new Promise(() => {}));
  setTimeout(async () => {
    const windows = await self.clients.matchAll({
      includeUncontrolled: true,
      type: "window",
    });
    for (const client of windows) {
      client.postMessage("still installing");
    }
  }, 65_000);
});
