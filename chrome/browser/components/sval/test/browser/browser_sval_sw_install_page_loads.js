/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A page loads while its service worker's install is still caching files
 * from the same server. The server holds every file the install asks for,
 * so an install that takes every connection to the server leaves the
 * page's load waiting until the install ends.
 */

const INSTALL_PAGE = ROOT + "sval_sw_install_page.html";
const SERVER = ROOT + "sval_sw_install_slow.sjs";

async function serverStats(run) {
  const response = await fetch(`${SERVER}?stats=${run}`);
  return response.json();
}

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

add_task(async function test_a_page_loads_while_its_worker_installs() {
  const run = crypto.randomUUID();
  registerCleanupFunction(() => fetch(`${SERVER}?release=${run}`));
  const tab = await openPage(INSTALL_PAGE);
  try {
    const install = SpecialPowers.spawn(tab.linkedBrowser, [run], r =>
      content.wrappedJSObject.installed(
        `sval_sw_install_cache_sw.js?run=${r}&hold=1`,
        `sval_sw_install_scope/${r}/`
      )
    );
    const limit = Services.prefs.getIntPref(
      "dom.serviceWorkers.installingFetchLimit"
    );
    await TestUtils.waitForCondition(
      async () => (await serverStats(run)).inFlight >= limit,
      "the install's first files reaching the server"
    );

    const page = await within(
      SpecialPowers.spawn(tab.linkedBrowser, [SERVER], server =>
        content.fetch(`${server}?page=1`).then(r => r.text())
      ),
      10_000,
      "the page's load while the install holds its files"
    );
    is(page, "page", "the page loaded while the install was caching");

    await fetch(`${SERVER}?release=${run}`);
    await within(install, 20_000, "the worker's install");
    is((await serverStats(run)).served, 12, "the install cached every file");
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
});
