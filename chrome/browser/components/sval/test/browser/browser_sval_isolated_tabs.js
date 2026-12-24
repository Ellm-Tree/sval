/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* globals browser */

/**
 * Isolated tabs (isolated tabs spec): one tab with a cookie jar of its own.
 * Every way a tab opens from it takes the right jar, a restore and Undo
 * Close Tab bring it back in a jar of its own, and closing it deletes its
 * sign-ins. Run against the window's own panel, engine and tab observer,
 * because the jar is chosen where a tab is made and only a real window
 * makes tabs.
 */

const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);
const { SvalQuickPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs"
);
const { LINK_ISOLATED_ITEM_ID, LINK_WORKSPACE_MENU_ID, PAGE_MENU_ID } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPageMenu.sys.mjs"
  );
const SvalTree = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { SvalFavoritesStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
);
const { isPin } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPinTab.sys.mjs"
);
const { SvalPinPages } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPinPages.sys.mjs"
);

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

const ISOLATED_LINKS = ROOT + "sval_isolated_links.html";
const OTHER_PAGE = ROOT + "sval_agent_page2.html";

/** The workspace the window shows between tasks. */
let home = null;

add_setup(async function () {
  await within(SvalPanel.started, 40_000, "the panel's startup");
  home = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Home",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  expectWorkspaceTabs();
  Assert.ok(
    await within(
      SvalWindowWorkspace.of(window).switchTo(home),
      10_000,
      "the switch to Home"
    ),
    "the window shows this file's workspace"
  );
  await settle();
});

/**
 * Clicks `selector` in `browser`'s page as a person's press and release, so
 * the page has the user's activation a popup needs.
 *
 * @param {string} selector
 * @param {object} browser
 * @returns {Promise<void>}
 */
async function pageClick(selector, browser) {
  await BrowserTestUtils.synthesizeMouseAtCenter(
    selector,
    { type: "mousedown" },
    browser
  );
  await BrowserTestUtils.synthesizeMouseAtCenter(
    selector,
    { type: "mouseup" },
    browser
  );
}

/** Waits for the observer to file what the window did. */
async function settle() {
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
}

/**
 * A workspace, removed with everything in it when the task ends.
 *
 * @param {object} [options]
 * @param {boolean} [options.isolated]
 * @returns {Promise<string>} its id.
 */
async function workspace({ isolated = false } = {}) {
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: isolated ? "Isolated" : "Shared",
    isolated,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    await SvalWindowWorkspace.of(window).switchTo(home);
    await settle();
    if ((await SvalPanel.engine.tree()).nodes?.[id]) {
      await removeWorkspace(id);
    }
    await SvalPanel.refresh();
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * Opens `url` as a tab of the shown workspace and isolates it from its row,
 * as the row menu's Isolate Tab… does, answering its dialog with `choice`.
 *
 * @param {string} url
 * @param {string|null} [choice] What becomes of the sign-ins on the tab's
 *   site, as `isolateFromRow` takes it.
 * @returns {Promise<{tab: object, id: string, jar: number}>} the tab once
 *   it has reloaded in its own jar.
 */
async function isolatedTab(url, choice = null) {
  const opened = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "the tab opening"
  );
  await settle();
  const id = SvalPanel.observer.nodeIdFor(opened);
  Assert.ok(id, "the tab is filed");
  await isolateFromRow(id, choice);
  await settle();
  let tab;
  await TestUtils.waitForCondition(() => {
    tab = SvalPanel.observer.tabFor(id);
    return tab && tab.userContextId !== 0;
  }, "the tab reopens in a jar of its own");
  expectOpened(tab);
  await pageReady(tab.linkedBrowser, url);
  return { tab, id, jar: tab.userContextId };
}

/**
 * Sets a cookie for `url`'s host in `jar`, removed when the task ends.
 *
 * @param {string} url
 * @param {number} jar
 * @param {string} [account] The cookie's value, which names the sign-in.
 */
function signIn(url, jar, account = "1") {
  const host = new URL(url).hostname;
  Services.cookies.add(
    host,
    "/",
    "sval-isolated-tab",
    account,
    true,
    false,
    false,
    Date.now() + 3600 * 1000,
    { userContextId: jar },
    Ci.nsICookie.SAMESITE_LAX,
    Ci.nsICookie.SCHEME_HTTPS
  );
  atTaskEnd(() =>
    Services.cookies.removeCookiesWithOriginAttributes(
      JSON.stringify({ userContextId: jar }),
      host
    )
  );
}

/**
 * @param {string} url
 * @param {number} jar
 * @returns {boolean} whether `jar` holds a cookie for `url`'s host.
 */
function signedIn(url, jar) {
  return !!Services.cookies.getCookiesFromHost(new URL(url).hostname, {
    userContextId: jar,
  }).length;
}

/**
 * Sets a cookie named `name` for `host` in `jar`, removed when the task
 * ends.
 *
 * @param {string} host
 * @param {number} jar
 * @param {string} name
 */
function putCookie(host, jar, name) {
  Services.cookies.add(
    host,
    "/",
    name,
    "1",
    true,
    false,
    false,
    Date.now() + 3600 * 1000,
    { userContextId: jar },
    Ci.nsICookie.SAMESITE_LAX,
    Ci.nsICookie.SCHEME_HTTPS
  );
  atTaskEnd(() =>
    Services.cookies.remove(host, name, "/", { userContextId: jar })
  );
}

/**
 * @param {string} host
 * @param {number} jar
 * @param {string} name
 * @returns {boolean} whether `jar` holds the cookie `name` for `host`.
 */
function hasCookie(host, jar, name) {
  return Services.cookies
    .getCookiesFromHost(host, { userContextId: jar })
    .some(cookie => cookie.name === name);
}

/**
 * Stop Isolating Tab… on tab `id`, from its row, answering the danger
 * dialog that asks first with its primary button or Cancel.
 *
 * @param {string} id
 * @param {boolean} ok
 */
async function stopIsolating(id, ok) {
  const done = SvalPanel.run("shareTab", SvalPanel._rowFor(id));
  let dialog;
  await TestUtils.waitForCondition(() => {
    dialog = gDialogBox.dialog;
    return dialog && !dialog._isClosing;
  }, "a dialog opens");
  await dialogShown(dialog, "the dialog's load");
  const doc = dialog._frame.contentDocument;
  await TestUtils.waitForCondition(
    () => doc.querySelector('[data-button="ok"]'),
    "the dialog has drawn its buttons"
  );
  const page = doc.querySelector("sval-dialog");
  Assert.equal(
    page.state,
    "stop-isolating-tab",
    "the dialog asks to stop isolating the tab"
  );
  Assert.equal(page.tone, "danger", "as a danger");
  await clickOn(
    doc.querySelector(`[data-button="${ok ? "ok" : "cancel"}"]`),
    ok ? "Stop isolating" : "Cancel"
  );
  await within(done, 10_000, "Stop Isolating Tab");
}

/**
 * Isolate Tab… gives the tab a jar of its own, named for its node, which the
 * tree records, and its row the isolated mark. Stop Isolating Tab… asks
 * first, then takes it back to the Workspace's jar and deletes the jar it
 * had.
 */
add_task(async function isolating_a_tab_gives_it_a_jar_of_its_own() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  Assert.equal(
    SvalWorkspaceJar.identityOf(jar)?.tabId,
    id,
    "the jar is the tab's own"
  );
  Assert.ok(
    SvalPanel.nodes[id].lifecycle?.isolated,
    "the tree says the tab is isolated"
  );
  Assert.ok(
    document.querySelector(`#sval-row-${id} > .sval-row-isolated`),
    "its row wears the isolated mark"
  );
  Assert.equal(
    gBrowser.defaultUserContextId ?? 0,
    0,
    "the window's new tabs stay in the Workspace's jar"
  );
  signIn(OTHER_PAGE, jar);

  await stopIsolating(id, false);
  await settle();
  Assert.ok(
    SvalPanel.nodes[id].lifecycle?.isolated,
    "Cancel leaves the tab isolated"
  );
  Assert.equal(SvalPanel.observer.tabFor(id), tab, "the same tab");
  Assert.ok(signedIn(OTHER_PAGE, jar), "signed in");

  await stopIsolating(id, true);
  await settle();
  let shared;
  await TestUtils.waitForCondition(() => {
    shared = SvalPanel.observer.tabFor(id);
    return shared && shared !== tab && shared.userContextId === 0;
  }, "the tab reopens in the Workspace's jar");
  expectOpened(shared);
  await SvalPanel.refresh();
  await settle();
  Assert.ok(!SvalWorkspaceJar.identityOf(jar), "the jar it had is gone");
  Assert.ok(!signedIn(OTHER_PAGE, jar), "with its sign-ins");
  Assert.ok(
    !document.querySelector(`#sval-row-${id} > .sval-row-isolated`),
    "and its row's mark"
  );
});

/**
 * What a page in an isolated tab opens with a live opener stays in the
 * tab's jar, as a popup window that files nothing in the Workspace. A tab
 * the user opens from it, and a `target="_blank"` link's, take the
 * Workspace's jar.
 */
add_task(async function tabs_opened_from_an_isolated_tab_take_the_shared_jar() {
  const { tab, jar } = await isolatedTab(ISOLATED_LINKS);
  const browser = tab.linkedBrowser;

  // Cmd-click and middle-click, as `ClickHandlerParent` opens a link: the
  // page's jar asked for, the page's browser as the opener.
  const click = BrowserTestUtils.waitForNewTab(gBrowser, OTHER_PAGE + "?click");
  openLinkIn(OTHER_PAGE + "?click", "tab", {
    userContextId: jar,
    openerBrowser: browser,
    triggeringPrincipal: browser.contentPrincipal,
    inBackground: true,
  });
  const clicked = await within(click, 10_000, "the clicked link's tab");
  Assert.equal(clicked.userContextId, 0, "a clicked link takes the shared jar");

  // A `target="_blank"` link opens with no opener.
  const blank = BrowserTestUtils.waitForNewTab(gBrowser, OTHER_PAGE + "?blank");
  await pageClick("#blank", browser);
  const blankTab = await within(blank, 10_000, "the _blank tab");
  Assert.equal(blankTab.userContextId, 0, "a _blank link takes the shared jar");
  Assert.equal(
    blankTab.linkedBrowser.browsingContext.originAttributes.userContextId,
    0,
    "and loads in it"
  );
  await settle();
  const blankId = SvalPanel.observer.nodeIdFor(blankTab);
  Assert.ok(blankId, "it is a tab of the Workspace");
  Assert.ok(
    !SvalPanel.nodes[blankId]?.lifecycle?.isolated,
    "and no isolated tab"
  );

  // A popup with an opener, asked for with window features.
  await popupOnIsland(browser, jar, "#popup");
});

/**
 * Links dropped together on an isolated tab load the first in the tab and
 * open the rest as new tabs, which take the Workspace's jar.
 */
add_task(async function links_dropped_on_an_isolated_tab_take_the_shared_jar() {
  const { tab, jar } = await isolatedTab(OTHER_PAGE);
  const browser = tab.linkedBrowser;
  const first = OTHER_PAGE + "?first";
  const second = OTHER_PAGE + "?second";
  const opened = BrowserTestUtils.waitForEvent(
    gBrowser.tabContainer,
    "TabOpen"
  );
  const loaded = pageReady(browser, first);
  browser.dropLinks([first, "", "", second, "", ""], browser.contentPrincipal);
  const secondTab = expectOpened(
    (await within(opened, 10_000, "the second link's tab")).target
  );
  Assert.equal(
    secondTab.userContextId,
    0,
    "the second link opens in the shared jar"
  );
  await within(loaded, 10_000, "the first link loading in the tab");
  Assert.equal(tab.userContextId, jar, "the isolated tab keeps its own jar");
  await pageReady(secondTab.linkedBrowser, second);
  Assert.equal(
    secondTab.linkedBrowser.browsingContext.originAttributes.userContextId,
    0,
    "and loads in it"
  );
  await settle();
});

/**
 * Clicks `button` in the isolated tab's page, which opens a window with a
 * live opener, and checks the window is a popup on the tab's island.
 *
 * @param {object} browser The isolated tab's browser.
 * @param {number} jar Its jar.
 * @param {string} button
 */
async function popupOnIsland(browser, jar, button) {
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const popup = await newPopupAfter(() => pageClick(button, browser));
  Assert.ok(!popup.toolbar.visible, `${button} opens a popup window`);
  Assert.equal(
    popup.gBrowser.selectedBrowser.browsingContext.originAttributes
      .userContextId,
    jar,
    `${button}'s popup is in the isolated tab's jar`
  );
  Assert.ok(
    await SpecialPowers.spawn(
      browser,
      [],
      () => !!content.wrappedJSObject.opened?.opener
    ),
    "and reports back to it"
  );
  Assert.ok(!popup.SvalPanel.observer, "it files no tab");
  await within(
    BrowserTestUtils.closeWindow(popup),
    10_000,
    "the popup closing"
  );
}

/**
 * A page's `window.open` with no window features, which opens a tab
 * anywhere else, opens a popup window from an isolated tab, which keeps
 * its opener (`isolated-tab-popups.patch`).
 */
add_task(async function a_featureless_window_open_opens_a_popup() {
  const { tab, jar } = await isolatedTab(ISOLATED_LINKS);
  await popupOnIsland(tab.linkedBrowser, jar, "#open");
});

/**
 * Opens the popup window `action` makes and waits for its page.
 *
 * @param {Function} action
 * @returns {Promise<Window>}
 */
async function newPopupAfter(action) {
  const opened = BrowserTestUtils.waitForNewWindow();
  await action();
  const popup = await within(opened, 10_000, "the popup opening");
  await within(popup.SvalPanel.started, 10_000, "the popup's panel starting");
  return popup;
}

/** A Quick Peek of an isolated tab's link stays in the tab's jar. */
add_task(async function a_quick_peek_stays_in_the_isolated_tabs_jar() {
  const { tab, jar } = await isolatedTab(ISOLATED_LINKS);
  Assert.ok(
    SvalQuickPeek.open(tab.linkedBrowser, {
      href: OTHER_PAGE + "?peek",
      triggeringPrincipal: tab.linkedBrowser.contentPrincipal,
    }),
    "a Quick Peek opens"
  );
  const peek = SvalQuickPeek.tabOf(window);
  Assert.equal(peek?.userContextId, jar, "in the isolated tab's jar");
  SvalQuickPeek.close(window);
});

/**
 * Closing an isolated tab deletes its jar with its sign-ins, and with them
 * the recently-closed entry that would bring the tab back in that jar
 * (`SessionStore` forgets a jar's closed tabs as the jar's data goes).
 */
add_task(async function closing_an_isolated_tab_deletes_its_sign_ins() {
  const { tab, jar } = await isolatedTab(OTHER_PAGE);
  signIn(OTHER_PAGE, jar);
  await BrowserTestUtils.removeTab(tab);
  await settle();
  await SvalPanel.refresh();
  await settle();
  Assert.ok(!SvalWorkspaceJar.identityOf(jar), "its jar is gone");
  Assert.ok(!signedIn(OTHER_PAGE, jar), "with its sign-ins");
  Assert.ok(
    !SvalSessionStore.getClosedTabDataForWindow(window).some(
      closed => closed.state?.userContextId == jar
    ),
    "and no closed tab in its jar is kept"
  );
});

/**
 * The panel's Undo message, once it shows.
 *
 * @returns {Promise<Element>} its Undo button.
 */
async function undoOffered() {
  let undo;
  await TestUtils.waitForCondition(
    () =>
      (undo = SvalPanel._els.undoRegion.querySelector(
        '.sval-undo [data-command="undo"]'
      )),
    "the panel offers Undo"
  );
  return undo;
}

/** Runs the jar pass a redraw runs, over this window's tabs. */
async function jarPass() {
  await settle();
  await within(
    SvalPanel.observer.keepTabsInJar(),
    10_000,
    "a pass over the window's jars"
  );
}

/**
 * Closing an isolated tab from its row holds the delete behind the Undo
 * message, keeping the tab's jar, and Undo brings the tab back signed in.
 */
add_task(async function undo_brings_a_closed_isolated_tab_back_signed_in() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  signIn(OTHER_PAGE, jar);
  await SvalPanel.run("close", SvalPanel._rowFor(id));
  const undo = await undoOffered();
  Assert.ok(!SvalPanel._rowFor(id), "the tab's row goes");
  await jarPass();
  Assert.ok(SvalWorkspaceJar.identityOf(jar), "its jar stays meanwhile");
  Assert.ok(signedIn(OTHER_PAGE, jar), "signed in");

  await clickOn(undo, "Undo");
  await TestUtils.waitForCondition(
    () => SvalPanel._rowFor(id),
    "the tab's row comes back"
  );
  Assert.equal(SvalPanel.observer.tabFor(id), tab, "with its tab");
  Assert.ok(!tab.hidden, "shown");
  Assert.equal(tab.userContextId, jar, "in its own jar");
  await jarPass();
  Assert.ok(signedIn(OTHER_PAGE, jar), "still signed in");
});

/**
 * Close Tab's key on an isolated tab holds the delete as the panel's Close
 * does, and once the message goes the tab's jar goes with its sign-ins.
 */
add_task(async function close_tabs_key_holds_an_isolated_tabs_delete() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  signIn(OTHER_PAGE, jar);
  await selectTab(tab);
  await keyOn(window, "w", "the window", { accelKey: true });
  await undoOffered();
  Assert.ok(!tab.closing, "the tab waits behind the message");
  Assert.ok(
    (await SvalPanel.engine.tree()).nodes?.[id],
    "and its node stays in the tree"
  );

  await within(SvalPanel.undo.commit(), 10_000, "the message going");
  await TestUtils.waitForCondition(
    () => !SvalPanel.observer.tabFor(id),
    "the tab closes"
  );
  await SvalPanel.refresh();
  await jarPass();
  Assert.ok(!(await SvalPanel.engine.tree()).nodes?.[id], "its node is gone");
  Assert.ok(!SvalWorkspaceJar.identityOf(jar), "its jar is gone");
  Assert.ok(!signedIn(OTHER_PAGE, jar), "with its sign-ins");
});

/**
 * Isolate Tab… asks what becomes of the sign-ins on the tab's site, its
 * registrable domain with its subdomains. Move puts them in the tab's jar,
 * where the reloaded page sees them, and takes them out of the
 * Workspace's; Copy leaves them in both; Start signed out leaves them in
 * the Workspace's alone. Another site's sign-ins stay where they are.
 */
add_task(async function isolating_asks_what_becomes_of_the_sites_sign_ins() {
  const shared = SvalWorkspaceJar.userContextIdFor(SvalPanel.nodes, home);
  const host = new URL(OTHER_PAGE).hostname;
  const subdomain = `test1.${host}`;
  const elsewhere = "example.org";
  for (const [choice, inTab, inWorkspace] of [
    ["move", true, false],
    ["copy", true, true],
    ["signedOut", false, true],
  ]) {
    putCookie(host, shared, "site");
    putCookie(subdomain, shared, "subdomain");
    putCookie(elsewhere, shared, "elsewhere");
    const { tab, jar } = await isolatedTab(OTHER_PAGE, choice);
    Assert.equal(hasCookie(host, jar, "site"), inTab, `${choice}: the tab`);
    Assert.equal(
      hasCookie(subdomain, jar, "subdomain"),
      inTab,
      `${choice}: the tab, for a subdomain`
    );
    Assert.ok(
      !hasCookie(elsewhere, jar, "elsewhere"),
      `${choice}: no other site's`
    );
    Assert.equal(
      hasCookie(host, shared, "site"),
      inWorkspace,
      `${choice}: the Workspace`
    );
    Assert.equal(
      hasCookie(subdomain, shared, "subdomain"),
      inWorkspace,
      `${choice}: the Workspace, for a subdomain`
    );
    Assert.ok(
      hasCookie(elsewhere, shared, "elsewhere"),
      `${choice}: the other site's stay`
    );
    await pageReady(tab.linkedBrowser, OTHER_PAGE);
    Assert.equal(
      (
        await SpecialPowers.spawn(
          tab.linkedBrowser,
          [],
          () => content.document.cookie
        )
      ).includes("site=1"),
      inTab,
      `${choice}: what the reloaded page sees`
    );
  }
});

/**
 * Duplicate on isolated tab `id`, from its row, and checks the copy: an
 * isolated tab of its own, in a jar of its own named for its node, which
 * its session state names too, loading the page signed in as the original
 * in `jar` is, which a jar pass leaves where it is.
 *
 * @param {string} id
 * @param {number} jar
 */
async function duplicatesSignedIn(id, jar) {
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, OTHER_PAGE, true);
  await SvalPanel.run("duplicate", SvalPanel._rowFor(id));
  const copy = await within(opened, 10_000, "the copy loading the page");
  expectOpened(copy);
  await settle();
  let copyId;
  await TestUtils.waitForCondition(
    () => (copyId = SvalPanel.observer.nodeIdFor(copy)) && copyId !== id,
    "the copy is filed as a tab of its own"
  );
  Assert.ok(SvalPanel.nodes[copyId]?.lifecycle?.isolated, "an isolated tab");
  Assert.notEqual(copy.userContextId, jar, "in a jar of its own");
  Assert.equal(
    SvalWorkspaceJar.identityOf(copy.userContextId)?.tabId,
    copyId,
    "named for the copy's node"
  );
  Assert.equal(
    JSON.parse(SvalSessionStore.getTabState(copy)).userContextId,
    copy.userContextId,
    "which the copy's session state names"
  );
  await pageReady(copy.linkedBrowser, OTHER_PAGE);
  Assert.equal(
    await SpecialPowers.spawn(
      copy.linkedBrowser,
      [],
      () => content.document.cookie
    ),
    "sval-isolated-tab=isolated",
    "signed in as the original is"
  );
  Assert.ok(signedIn(OTHER_PAGE, jar), "and the original stays signed in");
  await jarPass();
  Assert.equal(
    SvalPanel.observer.tabFor(copyId),
    copy,
    "a jar pass leaves the copy where it is"
  );
  Assert.ok(
    SvalWorkspaceJar.identityOf(copy.userContextId),
    "and keeps the copy's jar"
  );
}

/**
 * Duplicate on an isolated tab opens a copy that is an isolated tab of its
 * own, in a jar of its own holding the original's sign-ins.
 */
add_task(async function duplicating_an_isolated_tab_copies_its_sign_ins() {
  const { id, jar } = await isolatedTab(OTHER_PAGE, "signedOut");
  signIn(OTHER_PAGE, jar, "isolated");
  await duplicatesSignedIn(id, jar);
});

/**
 * A copy of an asleep isolated tab, whose session values the session store
 * restores before the copy's `TabOpen` is filed, is an isolated tab in a
 * jar of its own all the same.
 */
add_task(
  async function duplicating_an_asleep_isolated_tab_copies_its_sign_ins() {
    const { tab, id, jar } = await isolatedTab(OTHER_PAGE, "signedOut");
    signIn(OTHER_PAGE, jar, "isolated");
    await within(
      BrowserTestUtils.openNewForegroundTab(gBrowser, ISOLATED_LINKS),
      10_000,
      "another tab opening"
    );
    await settle();
    Assert.ok(gBrowser.discardBrowser(tab, true), "the isolated tab sleeps");
    await duplicatesSignedIn(id, jar);
  }
);

/**
 * An extension's tabs.duplicate on an isolated tab gets a copy that is an
 * isolated tab in a jar of its own, and a script the extension runs in the
 * copy's page finds the original's sign-in. Both tabs report their
 * Workspace's cookie store, as every isolated tab does.
 */
add_task(async function an_extensions_copy_of_an_isolated_tab_is_isolated() {
  const { tab, jar } = await isolatedTab(OTHER_PAGE, "signedOut");
  signIn(OTHER_PAGE, jar, "isolated");
  const extension = ExtensionTestUtils.loadExtension({
    manifest: { permissions: ["tabs", "<all_urls>"] },
    background() {
      browser.test.onMessage.addListener(async (question, tabId) => {
        if (question === "duplicate") {
          const original = await browser.tabs.get(tabId);
          const copy = await browser.tabs.duplicate(tabId);
          browser.test.sendMessage("duplicate", {
            id: copy.id,
            original: original.cookieStoreId,
            copy: copy.cookieStoreId,
          });
        } else {
          const [cookie] = await browser.tabs.executeScript(tabId, {
            code: "document.cookie",
          });
          browser.test.sendMessage("cookie", cookie);
        }
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));
  const { tabTracker } = ChromeUtils.importESModule(
    "resource://gre/modules/ExtensionParent.sys.mjs"
  ).ExtensionParent.apiManager.global;

  extension.sendMessage("duplicate", tabTracker.getId(tab));
  const seen = await within(
    extension.awaitMessage("duplicate"),
    10_000,
    "the copy"
  );
  const copy = tabTracker.getTab(seen.id);
  expectOpened(copy);
  await settle();
  const copyId = SvalPanel.observer.nodeIdFor(copy);
  Assert.ok(SvalPanel.nodes[copyId]?.lifecycle?.isolated, "an isolated tab");
  Assert.notEqual(copy.userContextId, jar, "in a jar of its own");
  Assert.notEqual(
    copy.userContextId,
    gBrowser.defaultUserContextId ?? 0,
    "apart from the Workspace's"
  );
  Assert.equal(seen.copy, seen.original, "reporting the original's store");

  await pageReady(copy.linkedBrowser, OTHER_PAGE);
  extension.sendMessage("cookie", seen.id);
  Assert.equal(
    await within(extension.awaitMessage("cookie"), 10_000, "the page's cookie"),
    "sval-isolated-tab=isolated",
    "the extension finds the copy signed in as the original is"
  );
});

/**
 * Close Tab's Undo message shows as the tab's row goes, with the tab's page
 * still loaded: the unload waits on the page's process, so it follows.
 */
add_task(async function the_undo_message_shows_before_the_page_unloads() {
  const { tab } = await isolatedTab(OTHER_PAGE);
  await selectTab(tab);
  const region = SvalPanel._els.undoRegion;
  let loadedAtMessage = null;
  const watch = new MutationObserver(() => {
    if (loadedAtMessage === null && region.querySelector(".sval-undo")) {
      loadedAtMessage = !tab.hasAttribute("discarded");
    }
  });
  watch.observe(region, { childList: true });
  atTaskEnd(() => watch.disconnect());
  document.getElementById("cmd_close").doCommand();
  await undoOffered();
  Assert.strictEqual(loadedAtMessage, true, "the page is loaded as it shows");
  await TestUtils.waitForCondition(
    () => tab.hasAttribute("discarded"),
    "then the page unloads"
  );
});

/**
 * A pass that reads a tree from before the tab was isolated, as a peer's
 * pass can, never removes the jar a tab uses.
 */
add_task(async function a_pass_on_an_older_tree_keeps_a_jar_a_tab_uses() {
  const before = structuredClone(SvalPanel.nodes);
  const { jar } = await isolatedTab(OTHER_PAGE);
  SvalWorkspaceJar.prune(before);
  Assert.ok(SvalWorkspaceJar.identityOf(jar), "the jar stays");
});

/**
 * The jar pass a redraw runs is handed the tree the window drew, and prunes
 * with the latest tree read as it runs: a workspace isolated since the
 * window drew has a jar the prune keeps, with its data (isolated workspaces
 * spec §4).
 */
add_task(async function a_jar_pass_keeps_a_workspace_isolated_since_the_draw() {
  const drawn = structuredClone(SvalPanel.nodes);
  const id = await workspace({ isolated: true });
  // The workspace's jar as its first tab would make it. No tab uses it, so
  // a prune that takes its workspace for a deleted one removes it.
  const jar = SvalWorkspaceJar.userContextIdFor(SvalPanel.nodes, id);
  Assert.ok(jar, "test setup: the workspace has a jar");
  putCookie("example.com", jar, "sval-isolated-since");

  await within(
    SvalPanel.observer.keepTabsInJar({ nodes: drawn }),
    10_000,
    "a jar pass on the tree drawn before"
  );

  Assert.ok(!drawn[id], "test setup: the drawn tree predates the workspace");
  Assert.ok(SvalWorkspaceJar.identityOf(jar), "the workspace's jar stays");
  Assert.ok(
    hasCookie("example.com", jar, "sval-isolated-since"),
    "with its data"
  );
});

/**
 * An isolated tab restored with its Workspace opens in its own jar, and moves
 * to another Workspace, isolated or not, with no question.
 */
add_task(async function an_isolated_tab_restores_and_moves_with_its_jar() {
  const id = await workspace();
  const tabId = crypto.randomUUID();
  await SvalPanel.engine.mutate({
    kind: "addTab",
    parent: id,
    name: "Page",
    url: OTHER_PAGE,
    id: tabId,
    isolated: true,
    now: Date.now(),
  });
  Assert.ok(await SvalWindowWorkspace.of(window).switchTo(id));
  await settle();
  const restored = SvalPanel.observer.tabFor(tabId);
  Assert.equal(
    SvalWorkspaceJar.identityOf(restored?.userContextId)?.tabId,
    tabId,
    "the restored tab is in its own jar"
  );
  const isolated = await workspace({ isolated: true });
  Assert.ok(
    await within(
      SvalPanel.confirmJarCrossing(tabId, isolated, null, id),
      2_000,
      "the move's question"
    ),
    "a move into an isolated Workspace asks nothing"
  );
});

/**
 * The page menu offers Open Link in Isolated Tab and Open Link in
 * Workspace ›, its isolated Workspaces marked.
 */
add_task(async function the_page_menu_opens_a_link_isolated() {
  const isolatedWs = await workspace({ isolated: true });
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, ISOLATED_LINKS),
    10_000,
    "the tab opening"
  );
  await settle();
  const menu = document.getElementById(PAGE_MENU_ID);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#link",
    { type: "contextmenu", button: 2 },
    tab.linkedBrowser
  );
  await within(shown, 10_000, "the page menu");
  const item = document.getElementById(LINK_ISOLATED_ITEM_ID);
  const submenu = document.getElementById(LINK_WORKSPACE_MENU_ID);
  Assert.ok(!item.hidden && !submenu.hidden, "both items show on a link");

  const popup = submenu.menupopup;
  const listed = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  submenu.openMenu(true);
  await within(listed, 10_000, "the Workspaces submenu");
  const entry = popup.querySelector(
    `[data-sval-menu-id="openLinkWorkspace:${isolatedWs}"]`
  );
  Assert.ok(entry, "the submenu lists the isolated Workspace");
  Assert.ok(
    entry.classList.contains("sval-workspace-menuitem"),
    "with its mark"
  );
  Assert.ok(
    popup.querySelector(`[data-sval-menu-id="openLinkWorkspace:${home}"]`),
    "and this window's Workspace"
  );

  const opened = BrowserTestUtils.waitForNewTab(gBrowser, OTHER_PAGE + "?link");
  await clickOn(item, "Open Link in Isolated Tab");
  const linkTab = await within(opened, 10_000, "the isolated tab opening");
  await settle();
  const id = SvalPanel.observer.nodeIdFor(linkTab);
  Assert.ok(SvalPanel.nodes[id]?.lifecycle?.isolated, "the tab is isolated");
  Assert.equal(
    SvalWorkspaceJar.identityOf(linkTab.userContextId)?.tabId,
    id,
    "in a jar of its own"
  );
});

/**
 * Pins the isolated tab `id`, deleting the pin or the favorite it becomes,
 * with its pages, when the task ends.
 *
 * @param {string} id
 * @returns {Promise<{store: object, guid: string}>}
 */
async function pinIsolated(id) {
  const store = await within(
    SvalFavoritesStore.startFor(SvalPanel.engine),
    10_000,
    "the profile's Favorites"
  );
  const guid = await SvalPanel.run("pin", SvalPanel._rowFor(id));
  Assert.ok(guid, "the row menu's Pin Tab pins the tab");
  atTaskEnd(async () => {
    for (const tab of Array.from(gBrowser.tabs)) {
      if (isPin(tab)) {
        BrowserTestUtils.removeTab(tab);
      }
    }
    if (store.get(guid)) {
      await store.delete(guid);
    }
  });
  return { store, guid };
}

/**
 * The pin's tile in the pins row.
 *
 * @param {string} guid
 * @returns {Element}
 */
function pinTile(guid) {
  return SvalPanel._els.pins.querySelector(
    `button.sval-pin[data-key="pin:${guid}"]`
  );
}

/**
 * A pin made from a signed-in isolated tab is isolated and keeps the tab's
 * sign-ins. Selected again from another tab, the pin shows the tab pinned,
 * in the same jar, and its page sees the isolated tab's sign-in and never
 * the Workspace's for the same site.
 */
add_task(async function a_pin_keeps_its_isolated_tabs_sign_ins() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  signIn(OTHER_PAGE, jar, "isolated");
  signIn(
    OTHER_PAGE,
    SvalWorkspaceJar.userContextIdFor(SvalPanel.nodes, home),
    "shared"
  );
  const { store, guid } = await pinIsolated(id);
  const pin = store.get(guid);
  Assert.ok(pin.isolated, "the pin is isolated");
  Assert.equal(
    SvalWorkspaceJar.identityOf(jar)?.pinId,
    pin.id,
    "the tab's jar is the pin's"
  );
  await jarPass();
  await TestUtils.waitForCondition(() => pinTile(guid), "the pin's tile");
  Assert.ok(
    pinTile(guid).parentNode.querySelector(":scope > .sval-pin-isolated"),
    "the pin wears the isolated mark"
  );
  Assert.ok(
    (await accessibleOf(pinTile(guid))).description.includes("isolated"),
    "and its tile says so"
  );
  const homePage = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:home"),
    10_000,
    "the home page opens"
  );
  Assert.ok(
    await SpecialPowers.spawn(homePage.linkedBrowser, [guid], async pinned => {
      const selector = `.fav-row .fav-tile[data-guid="${pinned}"]`;
      await ContentTaskUtils.waitForCondition(
        () => content.document.querySelector(selector),
        "the pin's tile on the home page"
      );
      return !!content.document
        .querySelector(selector)
        .querySelector(".fav-isolated");
    }),
    "the home page's tile wears the isolated mark too"
  );

  await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, ISOLATED_LINKS),
    10_000,
    "another tab opening"
  );
  await settle();
  Assert.notEqual(
    SvalPinPages.of(window)?.selectedGuid,
    guid,
    "another tab shows"
  );
  await clickOn(pinTile(guid), "the pin's tile");
  await TestUtils.waitForCondition(
    () => SvalPinPages.of(window)?.selectedGuid === guid,
    "the pin's page shows"
  );
  Assert.equal(gBrowser.selectedTab, tab, "the pin's page is the tab pinned");
  Assert.equal(tab.userContextId, jar, "in the same jar");
  await pageReady(tab.linkedBrowser, OTHER_PAGE);
  Assert.equal(
    await SpecialPowers.spawn(
      tab.linkedBrowser,
      [],
      () => content.document.cookie
    ),
    "sval-isolated-tab=isolated",
    "the page sees the isolated tab's sign-in alone"
  );
});

/**
 * A pin folder showing an isolated pin as its selected pin wears no
 * isolated mark: the mark is an isolated pin's.
 */
add_task(async function a_pin_folder_wears_no_isolated_mark() {
  const { id } = await isolatedTab(OTHER_PAGE);
  const store = await within(
    SvalFavoritesStore.startFor(SvalPanel.engine),
    10_000,
    "the profile's Favorites"
  );
  const [folder] = await store.insertTree([], {
    pins: [{ title: "Folder", children: [] }],
  });
  atTaskEnd(async () => {
    for (const tab of Array.from(gBrowser.tabs)) {
      if (isPin(tab)) {
        BrowserTestUtils.removeTab(tab);
      }
    }
    await store.delete(folder);
  });
  const guid = await SvalPanel.pins.pinTab(id, { folderGuid: folder });
  Assert.ok(store.get(guid)?.isolated, "an isolated pin in the folder");
  await TestUtils.waitForCondition(
    () => SvalPinPages.of(window)?.selectedGuid === guid && pinTile(folder),
    "the folder's tile shows the pin, selected"
  );
  Assert.ok(
    !pinTile(folder).parentNode.querySelector(".sval-pin-isolated"),
    "the folder wears no isolated mark"
  );
});

/**
 * A jar handed to a pin takes the pin's name from an empty jar that already
 * held it, which goes, so one name never names two jars.
 */
add_task(async function a_jar_handed_to_a_pin_takes_its_name_alone() {
  const { id, jar } = await isolatedTab(OTHER_PAGE);
  const pinId = crypto.randomUUID();
  const stale = SvalWorkspaceJar.pinJar({ id: pinId, isolated: true }, 0);
  Assert.notEqual(stale, jar, "an empty jar holds the pin's name");
  Assert.ok(SvalWorkspaceJar.giveTabJarToPin(id, pinId), "the jar is handed");
  Assert.equal(
    SvalWorkspaceJar.pinJar({ id: pinId, isolated: true }, 0),
    jar,
    "the pin's name names the tab's jar"
  );
  Assert.ok(!SvalWorkspaceJar.identityOf(stale), "the empty jar is gone");
});

/**
 * Move to Favorites makes an isolated pin's open page an isolated tab that
 * keeps the pin's sign-ins, and its Undo gives them back to the pin.
 */
add_task(async function an_isolated_pins_page_stays_signed_in_as_a_tab() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  signIn(OTHER_PAGE, jar);
  const { store, guid } = await pinIsolated(id);
  await SvalPanel.pins.moveToFavoritesGuid(guid);
  let made;
  await TestUtils.waitForCondition(
    () => (made = SvalPanel.observer.nodeIdFor(tab)),
    "the pin's page is a tab"
  );
  await settle();
  Assert.ok(SvalPanel.nodes[made]?.lifecycle?.isolated, "an isolated tab");
  Assert.equal(
    SvalWorkspaceJar.identityOf(tab.userContextId)?.tabId,
    made,
    "in a jar of its own"
  );
  Assert.equal(tab.userContextId, jar, "the jar the pin had");
  Assert.ok(signedIn(OTHER_PAGE, jar), "still signed in");

  const undo = SvalPanel._els.undoRegion.querySelector(
    '.sval-undo [data-command="undo"]'
  );
  Assert.ok(undo, "the panel offers Undo");
  await clickOn(undo, "Undo");
  await TestUtils.waitForCondition(
    () => store.isPinned(guid) && !SvalPanel.observer.nodeIdFor(tab),
    "the pin comes back with its page"
  );
  Assert.equal(
    SvalWorkspaceJar.identityOf(jar)?.pinId,
    store.get(guid).id,
    "the jar is the pin's again"
  );
  Assert.ok(signedIn(OTHER_PAGE, jar), "still signed in");
});

/**
 * Unpin makes an isolated pin's page an isolated tab that keeps the
 * pin's sign-ins, and its Undo gives them back to the pin, isolated again.
 */
add_task(async function unpinning_an_isolated_pin_keeps_its_sign_ins() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  signIn(OTHER_PAGE, jar);
  const { store, guid } = await pinIsolated(id);
  await SvalPanel.pins.unpinGuid(guid);
  let made;
  await TestUtils.waitForCondition(
    () => (made = SvalPanel.observer.nodeIdFor(tab)),
    "the pin's page is a tab"
  );
  await settle();
  Assert.equal(store.get(guid), null, "the pin is deleted");
  Assert.ok(SvalPanel.nodes[made]?.lifecycle?.isolated, "an isolated tab");
  Assert.equal(
    SvalWorkspaceJar.identityOf(tab.userContextId)?.tabId,
    made,
    "in a jar of its own"
  );
  Assert.equal(tab.userContextId, jar, "the jar the pin had");
  await jarPass();
  Assert.ok(signedIn(OTHER_PAGE, jar), "still signed in");

  await clickOn(await undoOffered(), "Undo");
  await TestUtils.waitForCondition(
    () => store.isPinned(guid) && !SvalPanel.observer.nodeIdFor(tab),
    "the pin comes back with its page"
  );
  Assert.ok(store.get(guid).isolated, "isolated");
  Assert.equal(
    SvalWorkspaceJar.identityOf(jar)?.pinId,
    store.get(guid).id,
    "the jar is the pin's again"
  );
  await jarPass();
  Assert.ok(signedIn(OTHER_PAGE, jar), "still signed in");
});

/**
 * Takes `tab` out of the Workspace into a Peek of its own, as dragging its
 * row out of every window does (`SvalTabDragOut`).
 *
 * @param {object} tab
 * @returns {Promise<{peek: Window, page: object}>} the Peek and its tab.
 */
async function intoPeek(tab) {
  const win = tab.documentGlobal;
  await within(win.SvalPanel.observer.unfile(tab), 10_000, "the unfile");
  const opened = BrowserTestUtils.waitForNewWindow();
  SvalPeek.openTab(tab, win, null);
  const peek = await within(opened, 20_000, "the Peek");
  atTaskEnd(() =>
    peek.closed
      ? null
      : within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  return { peek, page: peek.gBrowser.selectedTab };
}

/**
 * An isolated tab back from a Peek is an isolated tab again, under the node
 * its own jar is named for, still signed in (`SvalTabs`' `adoptTab`).
 */
add_task(async function an_isolated_tab_back_from_a_peek_stays_isolated() {
  const { tab, id, jar } = await isolatedTab(OTHER_PAGE);
  const { page } = await intoPeek(tab);
  Assert.equal(page.userContextId, jar, "the Peek's page keeps its jar");

  const back = await within(
    SvalPanel.observer.adoptTab(page),
    10_000,
    "the page moving back"
  );
  Assert.ok(back, "the page moves back");
  expectOpened(back);
  await settle();
  const nodes = (await SvalPanel.engine.tree()).nodes;
  Assert.equal(
    SvalPanel.observer.nodeIdFor(back),
    id,
    "under the node its jar is named for"
  );
  Assert.ok(nodes[id]?.lifecycle?.isolated, "as an isolated tab");
  Assert.equal(back.userContextId, jar, "in its own jar");
});

/**
 * The tab a move from a Peek brought in answers no later arrival: a tab of
 * the same node carried in from a window showing an isolated workspace
 * is asked about, as any tab crossing into another jar is.
 */
add_task(async function a_later_arrival_of_a_tab_from_a_peek_is_asked() {
  const opened = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, OTHER_PAGE),
    10_000,
    "the tab opening"
  );
  await settle();
  const { page } = await intoPeek(opened);
  const back = await within(
    SvalPanel.observer.adoptTab(page),
    10_000,
    "the page moving back"
  );
  await settle();
  const id = SvalPanel.observer.nodeIdFor(back);
  Assert.ok(id, "the page is filed here");

  // Into a window showing an isolated workspace, and Move.
  const isolated = await workspace({ isolated: true });
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  expectWorkspaceTabs(win);
  await within(win.SvalPanel.started, 20_000, "its panel");
  await within(
    SvalWindowWorkspace.of(win).switchTo(isolated),
    10_000,
    "its switch to the isolated workspace"
  );
  const there = win.gBrowser.adoptTab(back, { selectTab: true });
  await answerJarQuestion(win, true);
  await TestUtils.waitForCondition(
    () =>
      win.gBrowser.tabs.find(
        t => win.SvalPanel.observer.nodeIdFor(t) === id && t.userContextId
      ),
    "the tab reopening in the isolated workspace's jar"
  );
  Assert.ok(there, "it moved there");
  const moved = win.gBrowser.tabs.find(
    t => win.SvalPanel.observer.nodeIdFor(t) === id
  );

  // And back here, which asks again.
  const here = gBrowser.adoptTab(moved, { selectTab: true });
  Assert.ok(here, "it moves back here");
  expectOpened(here);
  await answerJarQuestion(window, true);
  const mine = await TestUtils.waitForCondition(
    () =>
      gBrowser.tabs.find(
        t => SvalPanel.observer.nodeIdFor(t) === id && !t.userContextId
      ),
    "the tab reopening in this workspace's jar"
  );
  expectOpened(mine);
  await settle();
});

/**
 * Answers the question Sval asks in `win` before a tab crosses into
 * another jar.
 *
 * @param {Window} win
 * @param {boolean} ok Move, or Cancel.
 */
async function answerJarQuestion(win, ok) {
  let dialog;
  await TestUtils.waitForCondition(() => {
    dialog = win.gDialogBox.dialog;
    return dialog && !dialog._isClosing;
  }, "Sval asks before the tab crosses into another jar");
  await dialogShown(dialog, "the dialog's load");
  const doc = dialog._frame.contentDocument;
  await TestUtils.waitForCondition(
    () => doc.querySelector('[data-button="ok"]'),
    "the dialog has drawn its buttons"
  );
  await clickOn(
    doc.querySelector(`[data-button="${ok ? "ok" : "cancel"}"]`),
    ok ? "Move" : "Cancel"
  );
}
