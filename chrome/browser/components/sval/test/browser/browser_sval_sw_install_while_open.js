/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A service worker's install runs past the 60 seconds every other event
 * gets while a tab of its site is open, and stops within a grace period of
 * the site's last tab closing. The install waits on a real minute: this is
 * the one test of that timer.
 */

const INSTALL_PAGE = ROOT + "sval_sw_install_page.html";

// The install's message comes 65 seconds in, and the close a grace period
// after that.
requestLongerTimeout(4);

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

add_task(async function test_an_install_runs_on_only_while_its_site_is_open() {
  const scope = `sval_sw_install_scope/${crypto.randomUUID()}/`;
  const tab = await openPage(INSTALL_PAGE);
  const message = await within(
    SpecialPowers.spawn(tab.linkedBrowser, [scope], s =>
      content.wrappedJSObject.firstMessage("sval_sw_install_long_sw.js", s)
    ),
    90_000,
    "the install's message from 65 seconds in"
  );
  is(message, "still installing", "the install ran past a minute");

  BrowserTestUtils.removeTab(tab);
  const swm = Cc["@mozilla.org/serviceworkers/manager;1"].getService(
    Ci.nsIServiceWorkerManager
  );
  const scopeURL = new URL(scope, INSTALL_PAGE).href;
  // A first install that fails takes its registration with it. The grace
  // period is dom.serviceWorkers.idle_extended_timeout.
  await TestUtils.waitForCondition(
    () =>
      !Array.from(
        swm.getAllRegistrations().enumerate(Ci.nsIServiceWorkerRegistrationInfo)
      ).some(r => r.scope == scopeURL),
    "the install stopping once the site's last tab closed",
    1000,
    45
  );
});
