/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * HTTPS-Only Mode, on by default: a site with no secure version opens only
 * from its warning page or the Privacy and Security button's certificate
 * view, each of which lets it open until Sval quits, or until the private
 * windows close in one, or, outside private windows, without the warning
 * on every device, a site choice that syncs (`SvalSiteProtections`).
 */

const { SvalSiteProtections, SITE_BRANCH } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
);
const { openFromWarningPage } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
);

const PREF = "dom.security.https_only_mode";
const HOST = "expired.example.com";
// The harness serves this host over http, and its https only with an expired
// certificate, so HTTPS-Only Mode finds no secure version of it.
// eslint-disable-next-line sdl/no-insecure-url
const PLAIN_PAGE = `http://${HOST}/`;

const PROT_PAGE = "https://example.com/";

const httpPrincipal = Services.scriptSecurityManager.createContentPrincipal(
  Services.io.newURI(PLAIN_PAGE),
  {}
);

function exception() {
  return Services.perms.testExactPermissionFromPrincipal(
    httpPrincipal,
    "https-only-load-insecure"
  );
}

function panel() {
  return document.getElementById("sval-protection-panel");
}

async function openCertificateView() {
  const shown = BrowserTestUtils.waitForEvent(panel(), "popupshown");
  document.getElementById("sval-protection-button").click();
  await within(shown, 5_000, "the panel's popupshown");
  document.getElementById("sval-prot-conn").click();
}

async function closePanel() {
  if (panel().state === "closed") {
    return;
  }
  const hidden = BrowserTestUtils.waitForEvent(panel(), "popuphidden");
  panel().hidePopup();
  await within(hidden, 5_000, "the panel's popuphidden");
}

/**
 * @param {Browser} browser
 * @returns {Promise<string>} The address of the document the browser shows.
 */
function documentURI(browser) {
  return SpecialPowers.spawn(browser, [], () => content.document.documentURI);
}

add_setup(async function () {
  // The harness profiles turn HTTPS-Only Mode off, since the harness serves
  // its own pages over plain http; this file is about the mode.
  await SpecialPowers.pushPrefEnv({ set: [[PREF, true]] });
  registerCleanupFunction(() => {
    SvalSiteProtections.setRule(HOST, null);
    Services.perms.removeFromPrincipal(
      httpPrincipal,
      "https-only-load-insecure"
    );
  });
});

add_task(function sval_turns_it_on_by_default() {
  Assert.ok(
    Services.prefs.getDefaultBranch("").getBoolPref(PREF),
    "Sval ships HTTPS-Only Mode on in every window"
  );
});

add_task(async function a_site_opens_from_the_warning_then_always() {
  const tab = BrowserTestUtils.addTab(gBrowser, PLAIN_PAGE);
  const browser = tab.linkedBrowser;
  const warned = BrowserTestUtils.waitForErrorPage(browser);
  await selectTab(tab);
  await within(warned, 15_000, "the warning page");
  Assert.ok(
    (await documentURI(browser)).startsWith("about:httpsonlyerror"),
    "a site with no secure version shows the warning first"
  );

  const opened = BrowserTestUtils.browserLoaded(browser, false, PLAIN_PAGE);
  await SpecialPowers.spawn(browser, [], () =>
    content.document.getElementById("openInsecure").click()
  );
  await within(opened, 15_000, "the site opening from the warning");
  Assert.equal(
    exception(),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW_SESSION,
    "the warning page lets it open until Sval quits"
  );

  await openCertificateView();
  try {
    const always = document.getElementById("sval-prot-https-only-always");
    Assert.ok(always, "the certificate view offers to always open it");
    const hidden = BrowserTestUtils.waitForEvent(panel(), "popuphidden");
    always.click();
    await within(hidden, 5_000, "the panel closing on the choice");
  } finally {
    await closePanel();
  }
  Assert.ok(
    SvalSiteProtections.insecureFor(HOST),
    "the choice is the host's, saved with its other site choices"
  );
  Assert.ok(
    Services.prefs.prefHasUserValue(SITE_BRANCH + HOST),
    "in the pref settings sync carries"
  );
  Assert.equal(
    exception(),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW,
    "and Gecko lets the site open with no end"
  );

  await openCertificateView();
  try {
    Assert.ok(
      !document.getElementById("sval-prot-https-only-always"),
      "a saved choice is not offered again"
    );
    const warnedAgain = BrowserTestUtils.waitForErrorPage(browser);
    document.getElementById("sval-prot-https-only").click();
    await within(warnedAgain, 15_000, "the warning after turning it back on");
  } finally {
    await closePanel();
  }
  Assert.ok(
    !SvalSiteProtections.insecureFor(HOST),
    "turning the mode back on takes the saved choice away"
  );
  Assert.equal(
    exception(),
    Services.perms.UNKNOWN_ACTION,
    "and the exception with it"
  );
  BrowserTestUtils.removeTab(tab);
});

/**
 * A private window shows a stored exception's switch and cannot use it: the
 * exception is the normal windows' own, kept on disk and synced.
 */
add_task(async function a_private_window_cannot_change_a_stored_exception() {
  SvalSiteProtections.setInsecure(HOST, true);
  Assert.equal(
    exception(),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW,
    "the site has a stored exception"
  );
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  try {
    await within(win.SvalPanel.started, 10_000, "the private panel's startup");
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(win.gBrowser, PLAIN_PAGE),
      15_000,
      "the site opening in the private window"
    );
    const doc = win.document;
    const popup = doc.getElementById("sval-protection-panel");
    const shown = BrowserTestUtils.waitForEvent(popup, "popupshown");
    doc.getElementById("sval-protection-button").click();
    await within(shown, 5_000, "the private window's panel showing");
    doc.getElementById("sval-prot-conn").click();
    const toggle = doc.getElementById("sval-prot-https-only");
    Assert.ok(toggle, "the switch is shown");
    Assert.ok(toggle.isLocked, "and cannot be used");
    Assert.equal(toggle.dataset.reason, "private", "because of the window");
    toggle.click();
    Assert.ok(
      SvalSiteProtections.insecureFor(HOST),
      "a press leaves the saved choice"
    );
    Assert.equal(
      exception(),
      Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW,
      "and the stored exception"
    );
    const hidden = BrowserTestUtils.waitForEvent(popup, "popuphidden");
    popup.hidePopup();
    await within(hidden, 5_000, "the private window's panel hiding");
    BrowserTestUtils.removeTab(tab);
  } finally {
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the private window closing"
    );
  }
});

/**
 * The certificate view on the warning page opens the site for now, a
 * permission every tab of the site reads until Sval quits, kept on this
 * device, beside the choice to always open it.
 */
add_task(async function a_site_opens_for_now_from_the_panel() {
  SvalSiteProtections.setRule(HOST, null);
  Services.perms.removeFromPrincipal(httpPrincipal, "https-only-load-insecure");
  atTaskEnd(() =>
    Services.perms.removeFromPrincipal(
      httpPrincipal,
      "https-only-load-insecure"
    )
  );
  const tab = BrowserTestUtils.addTab(gBrowser, PLAIN_PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const browser = tab.linkedBrowser;
  const warned = BrowserTestUtils.waitForErrorPage(browser);
  await selectTab(tab);
  await within(warned, 15_000, "the warning page");

  await openCertificateView();
  try {
    const now = document.getElementById("sval-prot-https-only-now");
    Assert.ok(now, "the certificate view offers to open the site for now");
    Assert.ok(
      document.getElementById("sval-prot-https-only-always"),
      "beside the choice to always open it"
    );
    const opened = BrowserTestUtils.browserLoaded(browser, false, PLAIN_PAGE);
    now.click();
    await within(opened, 15_000, "the site opening for now");
  } finally {
    await closePanel();
  }
  Assert.equal(
    exception(),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW_SESSION,
    "Gecko lets the site open until Sval quits"
  );
  Assert.ok(
    !SvalSiteProtections.insecureFor(HOST),
    "and nothing is saved to sync"
  );
});

/**
 * Opened for now from a private window, the site opens in that private
 * session alone: the exception is the private session's, normal windows
 * still warn, and it goes when the private windows close.
 */
add_task(async function a_private_window_opens_a_site_for_its_session() {
  SvalSiteProtections.setRule(HOST, null);
  Services.perms.removeFromPrincipal(httpPrincipal, "https-only-load-insecure");
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  let closed = false;
  atTaskEnd(async () => {
    if (!closed) {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        "the private window closing"
      );
    }
  });
  await within(win.SvalPanel.started, 10_000, "the private panel's startup");
  const tab = BrowserTestUtils.addTab(win.gBrowser, PLAIN_PAGE);
  const browser = tab.linkedBrowser;
  const warned = BrowserTestUtils.waitForErrorPage(browser);
  await selectTab(tab);
  await within(warned, 15_000, "the private window's warning page");
  const doc = win.document;
  const popup = doc.getElementById("sval-protection-panel");
  const shown = BrowserTestUtils.waitForEvent(popup, "popupshown");
  doc.getElementById("sval-protection-button").click();
  await within(shown, 5_000, "the private window's panel showing");
  doc.getElementById("sval-prot-conn").click();
  const now = doc.getElementById("sval-prot-https-only-now");
  Assert.ok(now, "the private window offers to open the site for now");
  Assert.ok(
    !doc.getElementById("sval-prot-https-only-always"),
    "and nothing that syncs"
  );
  const opened = BrowserTestUtils.browserLoaded(browser, false, PLAIN_PAGE);
  now.click();
  await within(opened, 15_000, "the site opening in the private window");
  const privatePrincipal =
    Services.scriptSecurityManager.createContentPrincipal(
      Services.io.newURI(PLAIN_PAGE),
      browser.contentPrincipal.originAttributes
    );
  Assert.greater(
    browser.contentPrincipal.privateBrowsingId,
    0,
    "the page is a private one"
  );
  Assert.equal(
    Services.perms.testExactPermissionFromPrincipal(
      privatePrincipal,
      "https-only-load-insecure"
    ),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW_SESSION,
    "the private session has the exception"
  );
  Assert.equal(
    exception(),
    Services.perms.UNKNOWN_ACTION,
    "normal windows have none"
  );
  closed = true;
  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the private window closing"
  );
  await within(
    TestUtils.waitForCondition(
      () =>
        Services.perms.testExactPermissionFromPrincipal(
          privatePrincipal,
          "https-only-load-insecure"
        ) === Services.perms.UNKNOWN_ACTION,
      "the private session's exception going"
    ),
    10_000,
    "the private session's exception going"
  );
});

/**
 * @param {Browser} browser Showing the warning page.
 * @returns {Promise<object>} Each way past it the page offers, by id, as
 *   its Fluent id, and whether the line saying how long the first lasts
 *   shows.
 */
function warningChoices(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const doc = content.document;
    return {
      openInsecure:
        doc.getElementById("openInsecure")?.getAttribute("data-l10n-id") ??
        null,
      openAlways:
        doc.getElementById("openAlways")?.getAttribute("data-l10n-id") ?? null,
      lasts: !!doc.getElementById("explanation-continue"),
    };
  });
}

/**
 * The warning page offers what the certificate view does: open the site
 * until Sval quits, or always open it on every device.
 */
add_task(async function the_warning_page_opens_a_site_always() {
  SvalSiteProtections.setRule(HOST, null);
  Services.perms.removeFromPrincipal(httpPrincipal, "https-only-load-insecure");
  atTaskEnd(() => {
    SvalSiteProtections.setRule(HOST, null);
    Services.perms.removeFromPrincipal(
      httpPrincipal,
      "https-only-load-insecure"
    );
  });
  const tab = BrowserTestUtils.addTab(gBrowser, PLAIN_PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const browser = tab.linkedBrowser;
  const warned = BrowserTestUtils.waitForErrorPage(browser);
  await selectTab(tab);
  await within(warned, 15_000, "the warning page");
  Assert.deepEqual(
    await warningChoices(browser),
    {
      openInsecure: "about-httpsonly-button-open-site",
      openAlways: "about-httpsonly-button-open-always",
      lasts: false,
    },
    "the page offers to open the site until Sval quits or always"
  );
  const opened = BrowserTestUtils.browserLoaded(browser, false, PLAIN_PAGE);
  await SpecialPowers.spawn(browser, [], () =>
    content.document.getElementById("openAlways").click()
  );
  await within(opened, 15_000, "the site opening from the warning");
  Assert.ok(
    SvalSiteProtections.insecureFor(HOST),
    "always is the host's choice, saved with its other site choices"
  );
  Assert.equal(
    exception(),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW,
    "and Gecko lets the site open with no end"
  );
});

/**
 * A private window's warning page opens the site until the private windows
 * close, and offers nothing that syncs.
 */
add_task(async function a_private_windows_warning_page_opens_for_its_session() {
  SvalSiteProtections.setRule(HOST, null);
  Services.perms.removeFromPrincipal(httpPrincipal, "https-only-load-insecure");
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
  const tab = BrowserTestUtils.addTab(win.gBrowser, PLAIN_PAGE);
  const browser = tab.linkedBrowser;
  const warned = BrowserTestUtils.waitForErrorPage(browser);
  await selectTab(tab);
  await within(warned, 15_000, "the private window's warning page");
  Assert.deepEqual(
    await warningChoices(browser),
    {
      openInsecure: "about-httpsonly-button-open-site",
      openAlways: null,
      lasts: false,
    },
    "the page offers to open the site until the private windows close"
  );
  const opened = BrowserTestUtils.browserLoaded(browser, false, PLAIN_PAGE);
  await SpecialPowers.spawn(browser, [], () =>
    content.document.getElementById("openInsecure").click()
  );
  await within(opened, 15_000, "the site opening in the private window");
  Assert.equal(
    Services.perms.testExactPermissionFromPrincipal(
      Services.scriptSecurityManager.createContentPrincipal(
        Services.io.newURI(PLAIN_PAGE),
        browser.contentPrincipal.originAttributes
      ),
      "https-only-load-insecure"
    ),
    Ci.nsIHttpsOnlyModePermission.LOAD_INSECURE_ALLOW_SESSION,
    "the private session has the exception"
  );
  Assert.equal(
    exception(),
    Services.perms.UNKNOWN_ACTION,
    "normal windows have none"
  );
  Assert.ok(!SvalSiteProtections.insecureFor(HOST), "and nothing is saved");
});

/**
 * The warning page's process asks for a choice, so the parent takes always
 * only from a normal window's warning, and either choice only from the top
 * frame while it shows the warning.
 */
add_task(async function the_parent_takes_a_choice_only_the_page_offers() {
  SvalSiteProtections.setRule(HOST, null);
  Services.perms.removeFromPrincipal(httpPrincipal, "https-only-load-insecure");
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
  const tab = BrowserTestUtils.addTab(win.gBrowser, PLAIN_PAGE);
  const browser = tab.linkedBrowser;
  const warned = BrowserTestUtils.waitForErrorPage(browser);
  await selectTab(tab);
  await within(warned, 15_000, "the private window's warning page");
  await SpecialPowers.spawn(browser, [], () =>
    content.wrappedJSObject.RPMSendAsyncMessage("openAlways")
  );
  // The page's messages reach the parent in the order it sent them, so
  // this round trip ends after the parent has answered the one above.
  await SpecialPowers.spawn(browser, [], () => {});
  Assert.ok(
    !SvalSiteProtections.insecureFor(HOST),
    "a private window's page saves no choice"
  );
  Assert.equal(
    exception(),
    Services.perms.UNKNOWN_ACTION,
    "and makes no exception"
  );
  Assert.ok(
    (await documentURI(browser)).startsWith("about:httpsonlyerror"),
    "and the warning stays"
  );

  await BrowserTestUtils.withNewTab(PROT_PAGE, async page => {
    for (const choice of ["openInsecure", "openAlways"]) {
      openFromWarningPage(page.browsingContext, choice);
    }
    Assert.ok(
      !SvalSiteProtections.insecureFor("example.com"),
      "a page that isn't the warning saves no choice"
    );
    Assert.equal(
      Services.perms.testExactPermissionFromPrincipal(
        Services.scriptSecurityManager.createContentPrincipal(
          Services.io.newURI(PROT_PAGE).mutate().setScheme("http").finalize(),
          {}
        ),
        "https-only-load-insecure"
      ),
      Services.perms.UNKNOWN_ACTION,
      "and makes no exception"
    );
  });
});
