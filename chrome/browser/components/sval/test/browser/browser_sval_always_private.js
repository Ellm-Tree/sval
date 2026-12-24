/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_private_helpers.js */

/**
 * "Open every new window as a private window" (private-windows spec): the
 * window Sval starts with and every new one is the private window New
 * Private Window opens, nothing in one is saved, and the profile's engine
 * runs beneath them.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_private_helpers.js",
  this
);

const { ALWAYS_PRIVATE_PREF, SvalAlwaysPrivate } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAlwaysPrivate.sys.mjs"
);
const { SvalExternalLinks } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExternalLinks.sys.mjs"
);

/** Anything Sval ever kept in the login manager, which should be nothing. */
async function svalLogins() {
  return (await Services.logins.searchLoginsAsync({ origin: "chrome://sval" }))
    .length;
}

add_task(async function every_new_window_is_a_private_window() {
  Assert.ok(
    !PrivateBrowsingUtils.permanentPrivateBrowsing,
    "Gecko's own always-private start is not in use"
  );
  const opened = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    15_000,
    "New Private Window opening"
  );
  const waiting = BrowserTestUtils.waitForNewWindow();
  document.getElementById("cmd_newNavigator").doCommand();
  const asked = await within(waiting, 15_000, "New Window opening");
  const looks = [];
  try {
    for (const [what, win] of [
      ["the first window", window],
      ["New Window's", asked],
      ["New Private Window's", opened],
    ]) {
      await within(win.SvalPanel.started, 10_000, "the panel starting");
      Assert.ok(
        PrivateBrowsingUtils.isWindowPrivate(win),
        `${what} is private`
      );
      Assert.equal(win.SvalPanel.engine.isPrivate, true, "on a private tree");
      Assert.ok(
        win.document.getElementById("sval-private-badge").checkVisibility(),
        "with the private badge"
      );
      Assert.ok(
        win.SvalPanel._els.favoritesBar.checkVisibility(),
        "and Favorites"
      );
      looks.push({
        mark: win.document.documentElement.getAttribute("privatebrowsingmode"),
        page: win.BROWSER_NEW_TAB_URL,
        color: win.getComputedStyle(win.document.documentElement)
          .backgroundColor,
      });
    }
    Assert.deepEqual(looks[0], looks[2], "the first looks as any other does");
    Assert.deepEqual(looks[1], looks[2], "and so does New Window's");
  } finally {
    await closePrivate(asked);
    await closePrivate(opened);
  }
});

/** The setting is read as each window opens, with no restart. */
add_task(async function it_turns_off_at_once() {
  await SpecialPowers.pushPrefEnv({ set: [[ALWAYS_PRIVATE_PREF, false]] });
  const waiting = BrowserTestUtils.waitForNewWindow();
  OpenBrowserWindow();
  const normal = await within(waiting, 15_000, "a new window opening");
  try {
    await within(normal.SvalPanel.started, 10_000, "the panel starting");
    Assert.ok(
      !PrivateBrowsingUtils.isWindowPrivate(normal),
      "the next window is a normal one"
    );
    Assert.ok(
      PrivateBrowsingUtils.isWindowPrivate(window),
      "and the one already open stays private"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(normal),
      15_000,
      "the normal window closing"
    );
    await SpecialPowers.popPrefEnv();
  }
});

/**
 * What was normal stays normal: a tab moved to a window of its own keeps its
 * session, and a closed window comes back as it was. The Dock icon opens a
 * new window, a private one, in place of the closed one.
 */
add_task(async function a_normal_windows_tabs_and_windows_stay_normal() {
  const waitingFor = async (open, what) => {
    const waiting = BrowserTestUtils.waitForNewWindow();
    open();
    const win = await within(waiting, 15_000, what);
    await within(win.SvalPanel.started, 10_000, "its panel starting");
    return win;
  };
  const normal = await waitingFor(
    () => OpenBrowserWindow({ private: false }),
    "a normal window opening"
  );
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      normal.gBrowser,
      "https://example.com/moved"
    ),
    15_000,
    "a page loading"
  );
  const moved = await waitingFor(
    () => normal.gBrowser.replaceTabWithWindow(tab),
    "the tab's window opening"
  );
  Assert.ok(
    !PrivateBrowsingUtils.isWindowPrivate(moved),
    "a tab moved to its own window keeps its session"
  );
  await within(BrowserTestUtils.closeWindow(moved), 15_000, "it closing");
  await within(BrowserTestUtils.closeWindow(normal), 15_000, "it closing");

  Assert.equal(
    SvalSessionStore.reopenLastWindow(),
    null,
    "the Dock icon leaves a new window to open"
  );
  const back = await waitingFor(
    () => SvalSessionStore.undoCloseWindow(0),
    "the closed window coming back"
  );
  Assert.ok(
    !PrivateBrowsingUtils.isWindowPrivate(back),
    "a closed normal window comes back normal"
  );
  await within(BrowserTestUtils.closeWindow(back), 15_000, "it closing");
});

/** Settings opens in the private window it was asked for in. */
add_task(async function settings_opens_in_this_window() {
  const before = BrowserWindowTracker.windowCount;
  // A page, which Settings opens beside: it takes the place of an empty tab,
  // and closing the window's one tab would close the window.
  const page = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "https://example.com/"),
    15_000,
    "a page loading"
  );
  await openPreferences();
  await TestUtils.waitForCondition(
    () => /^about:(settings|preferences)/.test(gBrowser.currentURI.spec),
    "Settings is in this window"
  );
  Assert.equal(BrowserWindowTracker.windowCount, before, "and in no new one");
  Assert.notEqual(gBrowser.selectedTab, page, "in a tab of its own");
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
  BrowserTestUtils.removeTab(page);
});

/**
 * Gecko decides for a window whose opener says nothing, whichever code opens
 * it, and takes an opener that says at its word.
 */
add_task(async function gecko_decides_for_every_browser_window() {
  const open = features =>
    Services.ww.openWindow(
      null,
      AppConstants.BROWSER_CHROME_URL,
      "_blank",
      `chrome,dialog=no,all${features}`,
      null
    );
  for (const [on, features, isPrivate] of [
    [true, "", true],
    [true, ",non-private", false],
    [false, "", false],
    [false, ",private", true],
  ]) {
    await SpecialPowers.pushPrefEnv({ set: [[ALWAYS_PRIVATE_PREF, on]] });
    const win = open(features);
    await within(
      BrowserTestUtils.waitForEvent(win, "load"),
      15_000,
      "a window loading"
    );
    Assert.equal(
      PrivateBrowsingUtils.isWindowPrivate(win),
      isPrivate,
      `the setting ${on ? "on" : "off"}, asked for "${features}"`
    );
    await within(win.SvalPanel.started, 10_000, "the panel starting");
    await within(BrowserTestUtils.closeWindow(win), 15_000, "it closing");
    await SpecialPowers.popPrefEnv();
  }
});

/** A link from another app opens in a private window, and in no Peek. */
add_task(function links_from_other_apps_open_in_a_private_window() {
  Assert.deepEqual(
    SvalExternalLinks.destinationFor(
      Services.io.newURI("https://example.com/")
    ),
    { kind: "window" }
  );
});

/**
 * A page from another app opens as a tab of the private window, and so does
 * a tab handed over from an iPhone, an isolated one included.
 */
add_task(async function pages_from_outside_open_in_a_private_window() {
  const page = "https://example.com/from-outside?";
  const handed = extra =>
    `sval://tab?${new URLSearchParams({ url: `${page}handed`, id: "ab".repeat(16), ...extra })}`;
  const before = BrowserWindowTracker.windowCount;
  for (const [what, link, url] of [
    ["a link", `${page}link`, `${page}link`],
    ["a handed-over tab", handed({}), `${page}handed`],
    ["an isolated one", handed({ apart: "1" }), `${page}handed`],
  ]) {
    const opening = BrowserTestUtils.waitForNewTab(gBrowser, url, true);
    runCommandLine(["-url", link]);
    const tab = await within(opening, 15_000, `${what} opening`);
    Assert.ok(
      PrivateBrowsingUtils.isBrowserPrivate(tab.linkedBrowser),
      `${what} opens in this private window`
    );
    Assert.equal(BrowserWindowTracker.windowCount, before, "and in no other");
    BrowserTestUtils.removeTab(tab);
  }
});

/**
 * `--private` makes every window of the run private, a link beside it
 * included, whatever the user chose, and leaves that choice saved.
 */
add_task(async function the_private_flag_lasts_for_the_run() {
  const defaults = Services.prefs.getDefaultBranch("");
  const path = PathUtils.join(PathUtils.tempDir, "sval-always-private.js");
  const file = await IOUtils.getFile(path);
  const page = "https://example.com/beside-the-flag";
  try {
    for (const chosen of [false, true]) {
      Services.prefs.setBoolPref(ALWAYS_PRIVATE_PREF, chosen);
      const opening = BrowserTestUtils.waitForNewTab(gBrowser, page, true);
      runCommandLine(["--private", "-url", page]);
      const tab = await within(opening, 15_000, "the page opening");
      Assert.ok(
        PrivateBrowsingUtils.isBrowserPrivate(tab.linkedBrowser),
        `with ${chosen} stored, a link beside the flag opens privately`
      );
      BrowserTestUtils.removeTab(tab);
      Assert.ok(SvalAlwaysPrivate.on, "and so does every new window");
      Services.prefs.savePrefFile(file);
      Assert.ok(
        (await IOUtils.readUTF8(path)).includes(
          `user_pref("${ALWAYS_PRIVATE_PREF}", ${chosen});`
        ),
        "and the user's choice is still written"
      );
      Services.prefs.unlockPref(ALWAYS_PRIVATE_PREF);
      defaults.setBoolPref(ALWAYS_PRIVATE_PREF, false);
    }
    Services.prefs.lockPref(ALWAYS_PRIVATE_PREF);
    SvalAlwaysPrivate.turnOnForThisRun();
    Assert.ok(!SvalAlwaysPrivate.on, "a policy that locks it off stands");
  } finally {
    Services.prefs.unlockPref(ALWAYS_PRIVATE_PREF);
    defaults.setBoolPref(ALWAYS_PRIVATE_PREF, false);
    Services.prefs.setBoolPref(ALWAYS_PRIVATE_PREF, true);
    await IOUtils.remove(path, { ignoreAbsent: true });
  }
});

/** A profile with Gecko's setting on moves to Sval's. */
add_task(function geckos_setting_moves_over() {
  const GECKO = "browser.privatebrowsing.autostart";
  Services.prefs.setBoolPref(ALWAYS_PRIVATE_PREF, false);
  Services.prefs.setBoolPref(GECKO, true);
  SvalAlwaysPrivate.moveGeckoSetting();
  Assert.ok(Services.prefs.getBoolPref(ALWAYS_PRIVATE_PREF), "Sval's is on");
  Assert.ok(!Services.prefs.getBoolPref(GECKO), "and Gecko's is off");
});

/**
 * A session of tabs, groups and names leaves Sval's files as they were, stores
 * no key, and leaves no marker anywhere in the profile.
 */
add_task(async function a_private_only_session_saves_nothing() {
  await within(SvalPanel.started, 10_000, "the panel starting");
  await flushEverything();
  const before = await snapshot(svalPaths());
  const loginsBefore = await svalLogins();

  const marks = [marker(), marker(), marker()];
  const panel = SvalPanel;
  const tabs = [];
  for (const mark of marks.slice(0, 2)) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(
          gBrowser,
          `data:text/html,<title>${mark}</title>`
        ),
        15_000,
        "a new tab opening and loading"
      )
    );
  }
  const adding = panel.run("addGroup", null);
  await answerContainerDialogIn(window, { name: marks[2] });
  await within(adding, 10_000, "the group's making");
  await TestUtils.waitForCondition(
    async () =>
      Object.values((await panel.engine.tree()).nodes).some(
        node => node.content?.name === marks[2]
      ),
    "the group is in the private tree"
  );
  for (const tab of tabs) {
    BrowserTestUtils.removeTab(tab);
  }
  await flushEverything();

  Assert.deepEqual(
    await snapshot(svalPaths()),
    before,
    "sval's files did not change"
  );
  Assert.equal(await svalLogins(), loginsBefore, "no key was stored");
  Assert.deepEqual(
    await findMarkers([PathUtils.profileDir], marks),
    [],
    "and nothing from the session is in the profile"
  );
  Assert.ok(SvalPrivateSession.isLive, "the session lives while windows do");
});

/** Settings says why storage, syncing and pairing are unavailable. */
add_task(async function settings_says_nothing_is_saved() {
  await within(SvalPanel.started, 10_000, "the panel starting");
  const tab = SvalPanel.openSettingsPage();
  try {
    const view = await SvalSettingsTestUtils.ready(tab);
    const page = view.window;
    Assert.equal(
      page.document.getElementById("sval-storage").dataset.state,
      "private-only",
      "the Sync and devices pane says why"
    );
    for (const id of [
      "sval-pairing-open",
      "sval-offer-copy",
      "sval-storage-choose",
    ]) {
      Assert.ok(page.document.getElementById(id).disabled, `${id} is off`);
    }
    // Nothing in the category acts: not the device's name, not a field or
    // a switch in its sections or their dialogs.
    const name = await TestUtils.waitForCondition(
      () => view.byId("sval-device-name"),
      "the device name is drawn"
    );
    Assert.equal(
      name.closest("sval-row")?.dataset.device,
      "this",
      "in this device's row of the list of devices"
    );
    const controls = [
      ...view
        .paneElement("sync")
        .querySelectorAll(
          "button, input, sval-button, sval-field, sval-switch, sval-select, sval-choice"
        ),
      ...["sval-server-dialog", "sval-dropbox-dialog", "sval-location-dialog"]
        .map(id => page.document.getElementById(id))
        .flatMap(dialog => [
          ...dialog.querySelectorAll("sval-field, sval-button, button"),
        ]),
    ];
    Assert.ok(controls.includes(name), "the device name is among them");
    for (const control of controls) {
      Assert.ok(
        control.disabled,
        `${control.id || control.localName} is off in private-only mode`
      );
    }
    Assert.equal(
      page.document.getElementById("sval-sync-buttons").childElementCount,
      0,
      "and nothing offers a pass"
    );
    Assert.equal(
      page.SvalSettingsHelpers.profilePanel(),
      null,
      "and there is no saved panel"
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
});

/**
 * The Sites card edits the choices of the window it is open in, which never
 * reach the synced pref.
 */
add_task(async function a_sites_card_choice_stays_private() {
  const { SvalSiteProtections, SITE_BRANCH } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
  const session = gBrowser.defaultUserContextId;
  SvalSiteProtections.setMedia("example.org", "allow", session);
  const tab = SvalPanel.openSettingsPage();
  try {
    const view = await SvalSettingsTestUtils.ready(tab);
    const page = view.window;
    await view.show("sites");
    const row = () =>
      page.document.querySelector('#sval-sites-body [data-site="example.org"]');
    await TestUtils.waitForCondition(
      () => row()?.checkVisibility(),
      "the card lists the private choice"
    );
    SvalSiteProtections.setMedia("example.net", "block", session);
    Assert.ok(
      page.document.querySelector('#sval-sites-body [data-site="example.net"]'),
      "a private choice made elsewhere shows at once"
    );
    SvalSiteProtections.setRule("example.net", null, session);
    Assert.ok(
      !page.document.querySelector(
        '#sval-sites-body [data-site="example.net"]'
      ),
      "and goes at once"
    );
    // The choices are made on the site's page.
    row().querySelector(".sval-sites-link").click();
    await TestUtils.waitForCondition(
      () =>
        page.document.getElementById("sval-site-title")?.textContent ===
        "example.org",
      "the site's page"
    );
    const exceptions = [
      ...page.document.querySelectorAll("#sval-site-page [data-exception]"),
    ];
    Assert.ok(
      exceptions.length && exceptions.every(toggle => toggle.disabled),
      "exceptions are off in private windows"
    );
    const head = page.document.getElementById("sval-site-exceptions");
    Assert.equal(head.dataset.why, "private", "and say why");
    Assert.ok(
      head.querySelector(".sval-site-row-sub").textContent,
      "in the line under their heading"
    );
    const protections = page.document.querySelector(
      '[data-sval-key="site-protections"]'
    );
    Assert.ok(
      protections.options.find(([value]) => value === "fingerprinting")[2],
      "fingerprinting protection can't go off on its own"
    );

    protections.value = "off";
    protections.dispatchEvent(new page.Event("change"));
    Assert.equal(
      SvalSiteProtections.protectionsFor("example.org", session),
      "off",
      "the choice is a private one"
    );
    Assert.equal(
      Services.perms.testExactPermissionFromPrincipal(
        Services.scriptSecurityManager.createContentPrincipal(
          Services.io.newURI("https://example.org/"),
          { privateBrowsingId: 1, userContextId: session }
        ),
        "trackingprotection-pb"
      ),
      Services.perms.ALLOW_ACTION,
      "in Firefox's private allow list"
    );
    page.document.getElementById("sval-site-back").click();
    await TestUtils.waitForCondition(
      () => row()?.checkVisibility(),
      "back on the list"
    );
    row().querySelector(".sval-sites-reset").click();
    Assert.deepEqual(
      SvalSiteProtections.ruleFor("example.org", session),
      {},
      "reset"
    );
    Assert.deepEqual(
      Services.prefs.getChildList(SITE_BRANCH),
      [],
      "the synced prefs are untouched"
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
    SvalSiteProtections.setRule("example.org", null, session);
  }
});

/**
 * My filters is stored, so a private-only Sites card names a site's lines
 * and its page lists them with no Show again, and Reset forgets the
 * window's choices without asking.
 */
add_task(async function the_sites_card_lists_hidden_elements_read_only() {
  const { SvalSiteProtections } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
  const { SvalBlocking } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalBlocking.sys.mjs"
  );
  const session = gBrowser.defaultUserContextId;
  const lines = "example.net##.sval-test-ad\nexample.org##.sval-test-ad";
  SvalBlocking.setMyFilters(lines);
  SvalSiteProtections.setMedia("example.org", "allow", session);
  const tab = SvalPanel.openSettingsPage();
  try {
    const view = await SvalSettingsTestUtils.ready(tab);
    const page = view.window;
    await view.show("sites");
    const row = site =>
      page.document.querySelector(`#sval-sites-body [data-site="${site}"]`);
    await within(
      TestUtils.waitForCondition(
        () => row("example.net")?.checkVisibility(),
        "a site with only a line has its row"
      ),
      10_000,
      "a site with only a line has its row"
    );
    Assert.ok(
      !row("example.net").querySelector(".sval-sites-reset"),
      "with nothing to reset"
    );
    Assert.equal(
      row("example.org").querySelector(".sval-sites-summary").dataset.differs,
      "media:allow removed:1",
      "a row names the site's lines"
    );
    row("example.org").querySelector(".sval-sites-link").click();
    await within(
      TestUtils.waitForCondition(
        () =>
          page.document.querySelector(
            '[data-site-card="hidden"] .sval-sites-hidden-row'
          ),
        "the site's page with its line"
      ),
      10_000,
      "the site's page with its line"
    );
    Assert.ok(
      !page.document.querySelector(".sval-sites-hidden-show"),
      "lines are listed with no Show again"
    );
    page.document.getElementById("sval-site-back").click();
    await within(
      TestUtils.waitForCondition(
        () => row("example.org")?.checkVisibility(),
        "back on the list"
      ),
      10_000,
      "back on the list"
    );
    row("example.org").querySelector(".sval-sites-reset").click();
    Assert.ok(
      !page.document.querySelector("dialog.sval-confirm[open]"),
      "Remove asks nothing"
    );
    Assert.deepEqual(
      SvalSiteProtections.ruleFor("example.org", session),
      {},
      "and forgets the window's choice"
    );
    Assert.equal(SvalBlocking.myFilters, lines, "and leaves My filters");
  } finally {
    BrowserTestUtils.removeTab(tab);
    SvalSiteProtections.setRule("example.org", null, session);
    SvalBlocking.setMyFilters("");
  }
});

/**
 * Colorshift is off in a private window, so a site whose only choice is a
 * style has no row there, as it has no card on a site's page.
 */
add_task(async function a_colorshift_style_lists_no_site_there() {
  const { SvalSiteProtections } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
  const { removeStyles, setStyle } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs"
  );
  const session = gBrowser.defaultUserContextId;
  setStyle("example.net", { theme: "dark" });
  setStyle("example.org", { theme: "dark" });
  SvalSiteProtections.setMedia("example.org", "allow", session);
  const tab = SvalPanel.openSettingsPage();
  try {
    const view = await SvalSettingsTestUtils.ready(tab);
    const page = view.window;
    await view.show("sites");
    const row = site =>
      page.document.querySelector(`#sval-sites-body [data-site="${site}"]`);
    await within(
      TestUtils.waitForCondition(
        () => row("example.org")?.checkVisibility(),
        "the site with a choice of the window's has its row"
      ),
      10_000,
      "the site with a choice of the window's has its row"
    );
    Assert.equal(
      row("example.org").querySelector(".sval-sites-summary").dataset.differs,
      "media:allow",
      "which leaves its style out"
    );
    Assert.ok(!row("example.net"), "and a site with only a style has none");
  } finally {
    BrowserTestUtils.removeTab(tab);
    SvalSiteProtections.setRule("example.org", null, session);
    removeStyles(["example.net", "example.org"]);
  }
});

/**
 * A site's page in a private window says its changes are the window's own,
 * edits the window's choices, and shows JavaScript as plain text.
 */
add_task(async function the_site_page_edits_the_windows_own_choices() {
  const { SvalSiteProtections } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );
  const session = gBrowser.defaultUserContextId;
  // The whole site's Permissions card lists only what an address holds.
  const principal = Services.scriptSecurityManager.createContentPrincipal(
    Services.io.newURI("https://example.org"),
    {}
  );
  Services.perms.addFromPrincipal(
    principal,
    "camera",
    Services.perms.ALLOW_ACTION
  );
  const tab = SvalPanel.openSettingsPage();
  try {
    const view = await SvalSettingsTestUtils.ready(tab);
    const page = view.window;
    const byId = id => page.document.getElementById(id);
    const byKey = key =>
      page.document.querySelector(`[data-sval-key="${key}"]`);
    page.SvalSitePageSettings.showSite("example.org");
    await within(
      TestUtils.waitForCondition(
        () => byId("sval-site-page")?.checkVisibility(),
        "the site's page showing"
      ),
      10_000,
      "the site's page showing"
    );
    Assert.ok(byId("sval-site-note").checkVisibility(), "with the note");
    Assert.equal(
      byKey("site-javascript").localName,
      "span",
      "JavaScript is plain text"
    );
    Assert.equal(byKey("site-javascript").dataset.value, "", "at the default");
    const permissions = page.document.querySelector(
      '[data-site-card="permissions"]'
    );
    Assert.ok(
      permissions.querySelector(".sval-site-value") &&
        !permissions.querySelector("select, button"),
      "Permissions are plain text with no ×"
    );
    const select = byKey("site-protections");
    select.value = "off";
    select.dispatchEvent(new Event("change"));
    Assert.equal(
      SvalSiteProtections.ruleFor("example.org", session).protections,
      "off",
      "the window's choice changes"
    );
    Assert.ok(
      !SvalSiteProtections.rules().has("example.org"),
      "and no stored one"
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
    SvalSiteProtections.setRule("example.org", null, session);
    Services.perms.removeFromPrincipal(principal, "camera");
  }
});

/**
 * Every window is a session of its own, and a popup shares the session of
 * the page that opened it.
 */
add_task(async function every_window_is_a_session_of_its_own() {
  await within(SvalPanel.started, 10_000, "the panel starting");
  const first = jarOf(window);
  Assert.ok(SvalPrivateJars.isPrivateJar(first), "the first window has a jar");
  const second = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    15_000,
    "a new window opening"
  );
  const secondJar = jarOf(second);
  try {
    await within(second.SvalPanel.started, 10_000, "the panel starting");
    Assert.ok(SvalPrivateJars.isPrivateJar(secondJar), "so has the next");
    Assert.notEqual(secondJar, first, "of its own");
    const here = await openIsolationPage(window);
    const there = await openIsolationPage(second);
    await writeSiteData(here.linkedBrowser, "first");
    await writeSiteData(there.linkedBrowser, "second");
    Assert.deepEqual(
      await readSiteData(here.linkedBrowser),
      { cookie: "first", storage: "first" },
      "each window keeps its own site data"
    );
    const popup = await openPopupFrom(here.linkedBrowser);
    const browser = popup.gBrowser.selectedBrowser;
    Assert.equal(
      browser.browsingContext.originAttributes.userContextId,
      first,
      "a popup is in its opener's jar"
    );
    Assert.deepEqual(
      await readSiteData(browser),
      { cookie: "first", storage: "first" },
      "and signed in as its opener is"
    );
    await closePrivate(popup);
    BrowserTestUtils.removeTab(here);
  } finally {
    await closePrivate(second);
  }
  Assert.deepEqual(cookiesIn(secondJar), [], "a closed window's data is gone");
  Assert.ok(
    cookiesIn(first).some(c => c.name === "sval" && c.value === "first"),
    "and the open one keeps its own"
  );
});
