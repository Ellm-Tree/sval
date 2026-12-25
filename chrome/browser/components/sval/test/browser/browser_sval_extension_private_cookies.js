/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * Each private window has a cookie jar of its own (`SvalPrivateJars`), and an
 * extension allowed in private windows sees each jar as a cookie store of its
 * own: it reads and writes the cookies of the window it names, and no other
 * window's.
 */

ChromeUtils.defineESModuleGetters(this, {
  ExtensionParent: "resource://gre/modules/ExtensionParent.sys.mjs",
  SvalPrivateJars: "moz-src:///browser/components/sval/SvalPrivateJars.sys.mjs",
});

const COOKIE_PAGE = "https://example.com/browser/";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * An extension that runs one `browser.cookies` or `browser.tabs` call per
 * message and answers its result, or its error's message.
 *
 * @param {boolean} inPrivate Whether it is allowed in private windows.
 * @returns {Promise<function(string, *): Promise<object>>}
 */
async function caller(inPrivate) {
  const extension = ExtensionTestUtils.loadExtension({
    incognitoOverride: inPrivate ? "spanning" : undefined,
    manifest: {
      permissions: ["browsingData", "cookies", "tabs", "https://example.com/*"],
    },
    background() {
      const changes = [];
      browser.cookies.onChanged.addListener(({ removed, cookie }) =>
        changes.push(`${removed ? "-" : "+"}${cookie.name} ${cookie.storeId}`)
      );
      browser.test.onMessage.addListener(async (call, details) => {
        const [api, method] = call.split(".");
        try {
          const value =
            call === "changes"
              ? changes.splice(0)
              : await browser[api][method](details);
          browser.test.sendMessage("answer", { value });
        } catch (error) {
          browser.test.sendMessage("answer", { error: error.message });
        }
      });
    },
  });
  await within(extension.startup(), 20_000, "the extension starting");
  atTaskEnd(() =>
    within(extension.unload(), 10_000, "the extension unloading")
  );
  return (call, details) => {
    extension.sendMessage(call, details);
    return within(extension.awaitMessage("answer"), 10_000, call);
  };
}

/** @returns {Promise<Window>} a private window on {@link COOKIE_PAGE}. */
async function privateWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(async () => {
    if (!win.closed) {
      await within(BrowserTestUtils.closeWindow(win), 10_000, "it closing");
    }
  });
  const browser = win.gBrowser.selectedBrowser;
  const loaded = BrowserTestUtils.browserLoaded(browser, false, COOKIE_PAGE);
  BrowserTestUtils.startLoadingURIString(browser, COOKIE_PAGE);
  await within(loaded, 20_000, "its page loading");
  return win;
}

const pageCookie = win =>
  SpecialPowers.spawn(
    win.gBrowser.selectedBrowser,
    [],
    () => content.document.cookie
  );

add_task(async function each_private_window_is_a_store_of_its_own() {
  const call = await caller(true);
  const [first, second] = [await privateWindow(), await privateWindow()];
  const { value: tabs } = await call("tabs.query", { url: COOKIE_PAGE });
  const storeOf = win =>
    tabs.find(
      tab =>
        ExtensionParent.apiManager.global.tabTracker.getTab(tab.id) ===
        win.gBrowser.selectedTab
    ).cookieStoreId;
  const [a, b] = [storeOf(first), storeOf(second)];
  Assert.ok(a.startsWith("firefox-private-"), "a private window has a store");
  Assert.ok(b.startsWith("firefox-private-"), "and so does the other");
  Assert.notEqual(a, b, "each its own");

  const { value: stores } = await call("cookies.getAllCookieStores");
  Assert.deepEqual(
    stores
      .filter(store => store.incognito)
      .map(store => store.id)
      .sort(),
    [a, b].sort(),
    "both are listed as private stores"
  );

  await call("changes");
  const set = await call("cookies.set", {
    url: COOKIE_PAGE,
    name: "from",
    value: "extension",
    storeId: a,
  });
  Assert.equal(set.value.storeId, a, "a cookie is set in the store named");
  Assert.equal(await pageCookie(first), "from=extension", "its page has it");
  Assert.equal(await pageCookie(second), "", "the other window's page doesn't");

  await SpecialPowers.spawn(second.gBrowser.selectedBrowser, [], () => {
    content.document.cookie = "from=page";
  });
  const valuesIn = async storeId =>
    (await call("cookies.getAll", { storeId })).value.map(c => c.value);
  await TestUtils.waitForCondition(
    async () => (await valuesIn(b)).length,
    "the page's cookie to reach the store"
  );
  Assert.deepEqual(await valuesIn(b), ["page"], "a page's cookie is read");
  Assert.deepEqual(await valuesIn(a), ["extension"], "from its window alone");
  Assert.deepEqual(
    (await call("cookies.getAll", { url: COOKIE_PAGE })).value,
    [],
    "neither is in the normal windows' store"
  );
  Assert.deepEqual(
    (await call("changes")).value,
    [`+from ${a}`, `+from ${b}`],
    "each change names its window's store"
  );

  await call("cookies.remove", { url: COOKIE_PAGE, name: "from", storeId: b });
  Assert.equal(await pageCookie(second), "", "a cookie is removed");
  Assert.equal(
    await pageCookie(first),
    "from=extension",
    "from the store named alone"
  );

  await within(BrowserTestUtils.closeWindow(first), 10_000, "it closing");
  await SvalPrivateJars._clearedForTests();
  Assert.ok(
    (await call("cookies.set", { url: COOKIE_PAGE, name: "late", storeId: a }))
      .error,
    "a closed window's store takes no cookie"
  );
});

add_task(async function an_extension_not_allowed_in_private_sees_no_store() {
  const call = await caller(false);
  const win = await privateWindow();
  const jar = win.gBrowser.selectedTab.userContextId;
  await SpecialPowers.spawn(win.gBrowser.selectedBrowser, [], () => {
    content.document.cookie = "kept=yes";
  });
  // The second is no window's, which the extension can't tell from the first.
  for (const id of [jar, jar + 1000]) {
    const { error } = await call("cookies.getAll", {
      storeId: `firefox-private-${id}`,
    });
    Assert.equal(
      error,
      "Extension disallowed access to the private cookies storeId.",
      "a private window's store is refused, open or not"
    );
    const { error: notRemoved } = await call("browsingData.removeCookies", {
      cookieStoreId: `firefox-private-${id}`,
    });
    Assert.equal(notRemoved, error, "and so is clearing it");
  }
  Assert.equal(await pageCookie(win), "kept=yes", "its cookies stay");
  Assert.deepEqual(
    (await call("cookies.getAllCookieStores")).value.filter(s => s.incognito),
    [],
    "and none is listed"
  );
});
