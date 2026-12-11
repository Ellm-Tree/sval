/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A service worker that caches many files at install fetches only
 * dom.serviceWorkers.installingFetchLimit of them at a time, so the page's
 * own loads are not left waiting behind the whole list.
 */

const INSTALL_PAGE = ROOT + "sval_sw_install_page.html";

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

add_task(async function test_an_installing_worker_fetches_a_few_at_a_time() {
  const run = crypto.randomUUID();
  const tab = await openPage(INSTALL_PAGE);
  try {
    await within(
      SpecialPowers.spawn(tab.linkedBrowser, [run], r =>
        content.wrappedJSObject.installed(
          `sval_sw_install_cache_sw.js?run=${r}`,
          `sval_sw_install_scope/${r}/`
        )
      ),
      20_000,
      "the worker's install"
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
  const stats = await within(
    fetch(`${ROOT}sval_sw_install_slow.sjs?stats=${run}`).then(r => r.json()),
    10_000,
    "the server's count"
  );
  info(`Most in flight at once: ${stats.most}`);
  is(stats.served, 12, "the install cached every file");
  is(
    stats.most,
    Services.prefs.getIntPref("dom.serviceWorkers.installingFetchLimit"),
    "no more files were in flight at once than the limit"
  );
});
