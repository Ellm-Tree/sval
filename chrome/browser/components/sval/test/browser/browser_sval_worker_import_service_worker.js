/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A dedicated worker's importScripts loads through its page's service worker
 * when that service worker asks about the worker with `clients.get` or
 * `clients.matchAll`. The worker is blocked in importScripts while it waits,
 * so the answer comes from the parent's record of the worker. hls.js loads
 * its transmuxer this way.
 */

const IMPORT_PAGE = ROOT + "sval_worker_import_page.html";

registerCleanupFunction(async () => {
  const { ServiceWorkerCleanUp } = ChromeUtils.importESModule(
    "resource://gre/modules/ServiceWorkerCleanUp.sys.mjs"
  );
  await within(
    ServiceWorkerCleanUp.removeFromHost("example.com"),
    10_000,
    "the site's service worker going"
  );
});

/**
 * @param {"get"|"matchAll"} how
 * @returns {Promise<string>} The client type the service worker found
 *   behind the worker's importScripts.
 */
async function importThrough(how) {
  const tab = await openPage(IMPORT_PAGE);
  try {
    await within(
      SpecialPowers.spawn(tab.linkedBrowser, [], () =>
        content.wrappedJSObject.controlled()
      ),
      10_000,
      "the service worker taking control of the page"
    );
    return await within(
      SpecialPowers.spawn(tab.linkedBrowser, [how], h =>
        content.wrappedJSObject.importThrough(h)
      ),
      10_000,
      `the worker's importScripts answered after clients.${how}`
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
}

add_task(async function test_clients_get_answers_a_worker_in_import_scripts() {
  is(
    await importThrough("get"),
    "worker",
    "clients.get finds the worker that is waiting on importScripts"
  );
});

add_task(
  async function test_clients_match_all_answers_a_worker_in_import_scripts() {
    is(
      await importThrough("matchAll"),
      "worker",
      "clients.matchAll finds the worker that is waiting on importScripts"
    );
  }
);
