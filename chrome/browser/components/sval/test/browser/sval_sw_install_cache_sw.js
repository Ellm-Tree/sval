/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// Caches twelve slow files at install, all asked for at once, as a site's
// precache list does. The run's key comes in the script's query, and
// `hold` there asks the server to hold each file until the test releases it.
const params = new URL(location.href).searchParams;
const run = params.get("run");
const hold = params.has("hold") ? "&hold=1" : "";

self.addEventListener("install", event => {
  const files = Array.from(
    { length: 12 },
    (_, n) => `sval_sw_install_slow.sjs?run=${run}&file=${n}${hold}`
  );
  event.waitUntil(
    caches
      .open(run)
      .then(cache => cache.addAll(files))
      .catch(error => {
        new BroadcastChannel(`sval-sw-install:${run}`).postMessage(
          `${error.name}: ${error.message}`
        );
        throw error;
      })
  );
});
