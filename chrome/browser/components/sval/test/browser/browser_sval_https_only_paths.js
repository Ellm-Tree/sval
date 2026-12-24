/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A site with no secure version shows HTTPS-Only Mode's warning however the
 * tab reaches it again: a reload, a step back or forward, a restored tab, and
 * the site's name typed again, in a normal window and a private one. The tab
 * keeps the address the person asked for, never the failed secure one. A
 * secure address typed as such keeps its own connection error.
 */

const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

const PREF = "dom.security.https_only_mode";
const HOST = "expired.example.com";
// The harness serves this host over http, and its https only with an expired
// certificate, so HTTPS-Only Mode finds no secure version of it.
// eslint-disable-next-line sdl/no-insecure-url
const PLAIN_PAGE = `http://${HOST}/`;
const SECURE_PAGE = `https://${HOST}/`;
const OTHER_PAGE = "https://example.com/";

add_setup(async function () {
  // The harness profiles turn HTTPS-Only Mode off; this file is about it.
  await SpecialPowers.pushPrefEnv({ set: [[PREF, true]] });
});

/**
 * @param {Browser} browser
 * @returns {Promise<string>} Which page the browser shows: "warning" for
 *   HTTPS-Only Mode's, "certerror" for a connection error, or the address.
 */
async function pageOf(browser) {
  const uri = await SpecialPowers.spawn(
    browser,
    [],
    () => content.document.documentURI
  );
  if (uri.startsWith("about:httpsonlyerror")) {
    return "warning";
  }
  if (uri.startsWith("about:certerror")) {
    return "certerror";
  }
  return uri;
}

/**
 * Runs `act` and waits for the error page it brings.
 *
 * @param {Browser} browser
 * @param {Function} act
 * @param {string} what
 * @returns {Promise<string>} As `pageOf`.
 */
async function errorAfter(browser, act, what) {
  const shown = BrowserTestUtils.waitForErrorPage(browser);
  await act();
  await within(shown, 15_000, what);
  return pageOf(browser);
}

/**
 * Opens the plain site in a new tab of `win` and waits for its warning.
 *
 * @param {Window} win
 * @returns {Promise<Element>} The tab.
 */
async function warnedTab(win) {
  const tab = BrowserTestUtils.addTab(win.gBrowser, PLAIN_PAGE);
  atTaskEnd(() => {
    if (tab.isConnected) {
      BrowserTestUtils.removeTab(tab);
    }
  });
  const page = await errorAfter(
    tab.linkedBrowser,
    () => selectTab(tab),
    "the warning"
  );
  Assert.equal(page, "warning", "the site's first visit shows the warning");
  return tab;
}

/**
 * @param {Element} tab
 * @returns {Promise<string>} The address session history keeps for the tab's
 *   page.
 */
async function keptAddress(tab) {
  await within(
    TabStateFlusher.flush(tab.linkedBrowser),
    5_000,
    "the tab's state"
  );
  const { entries, index } = JSON.parse(SvalSessionStore.getTabState(tab));
  return entries[index - 1].url;
}

/** @returns {Promise<Window>} A private window, closed at the task's end. */
async function privateWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the private window closing"
    )
  );
  await within(win.SvalPanel.started, 10_000, "the private panel's startup");
  return win;
}

/**
 * Types `text` into `win`'s address bar and presses Enter.
 *
 * @param {Window} win
 * @param {string} text
 */
async function typeAddress(win, text) {
  await within(SimpleTest.promiseFocus(win), 10_000, "the window's focus");
  win.gURLBar.focus();
  win.gURLBar.value = text;
  await keyOn(win.gURLBar, "KEY_Enter", "the address bar");
}

add_task(async function the_tab_keeps_the_address_asked_for() {
  const tab = await warnedTab(window);
  Assert.equal(
    await keptAddress(tab),
    PLAIN_PAGE,
    "session history keeps the plain address"
  );
});

add_task(async function a_reload_shows_the_warning() {
  for (const win of [window, await privateWindow()]) {
    const tab = await warnedTab(win);
    const browser = tab.linkedBrowser;
    Assert.equal(
      await errorAfter(browser, () => browser.reload(), "the reload"),
      "warning",
      `a reload shows the warning (${win === window ? "normal" : "private"})`
    );
  }
});

add_task(async function back_and_forward_show_the_warning() {
  for (const win of [window, await privateWindow()]) {
    const tab = await warnedTab(win);
    const browser = tab.linkedBrowser;
    const left = BrowserTestUtils.browserLoaded(browser, false, OTHER_PAGE);
    BrowserTestUtils.startLoadingURIString(browser, OTHER_PAGE);
    await within(left, 15_000, "another page");
    const kind = win === window ? "normal" : "private";
    Assert.equal(
      await errorAfter(browser, () => browser.goBack(), "back"),
      "warning",
      `back shows the warning (${kind})`
    );
    // The other page comes back from the back-forward cache, with no load.
    const forward = BrowserTestUtils.waitForLocationChange(
      win.gBrowser,
      OTHER_PAGE
    );
    browser.goForward();
    await within(forward, 15_000, "forward");
    Assert.equal(
      await errorAfter(browser, () => browser.goBack(), "back again"),
      "warning",
      `back after forward shows the warning (${kind})`
    );
  }
});

add_task(async function a_restored_tab_shows_the_warning() {
  const tab = await warnedTab(window);
  await keptAddress(tab);
  BrowserTestUtils.removeTab(tab);
  const restored = SvalSessionStore.undoCloseTab(window, 0);
  atTaskEnd(() => BrowserTestUtils.removeTab(restored));
  const page = await errorAfter(
    restored.linkedBrowser,
    () => selectTab(restored),
    "the restored tab"
  );
  Assert.equal(page, "warning", "a restored tab shows the warning");
});

add_task(async function typing_the_site_again_shows_the_warning() {
  for (const win of [window, await privateWindow()]) {
    const tab = await warnedTab(win);
    const kind = win === window ? "normal" : "private";
    Assert.equal(
      await errorAfter(
        tab.linkedBrowser,
        () => typeAddress(win, HOST),
        "the typed site"
      ),
      "warning",
      `the site's name typed again shows the warning (${kind})`
    );
    const fresh = BrowserTestUtils.addTab(win.gBrowser, "about:blank");
    atTaskEnd(() => BrowserTestUtils.removeTab(fresh));
    await selectTab(fresh);
    Assert.equal(
      await errorAfter(
        fresh.linkedBrowser,
        () => typeAddress(win, HOST),
        "the typed site in a new tab"
      ),
      "warning",
      `and in a new tab (${kind})`
    );
  }
});

add_task(async function a_typed_secure_address_keeps_its_connection_error() {
  const tab = BrowserTestUtils.addTab(gBrowser, "about:blank");
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await selectTab(tab);
  Assert.equal(
    await errorAfter(
      tab.linkedBrowser,
      () => typeAddress(window, SECURE_PAGE),
      "the secure address"
    ),
    "certerror",
    "a secure address with a bad certificate shows its connection error"
  );
});
