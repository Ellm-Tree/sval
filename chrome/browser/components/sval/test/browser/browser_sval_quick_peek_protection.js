/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * The shield in a Quick Peek's bar is a button that opens the protection
 * panel for the Quick Peek's page, which is a tab the window does not
 * select: the panel names that page's site and shows its certificate, and
 * the tab under the Quick Peek stays as it was.
 */

const { SvalQuickPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs"
);
const { SvalProtectionButton } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
);

/**
 * The page of links over plain http, so the tab under the Quick Peek has no
 * certificate, where the Quick Peek's page on example.org has one.
 */
const LINKS_PAGE =
  "http://mochi.test:8888/browser/browser/components/sval/test/browser/sval_quick_peek_links.html";
const ELSEWHERE =
  "https://example.org/browser/browser/components/sval/test/browser/sval_agent_page2.html";

add_setup(async function () {
  await within(SvalPanel.started, 40_000, "the panel's startup");
});

/**
 * Opens the page of links and Alt-clicks its link to example.org, as a
 * person does.
 *
 * @returns {Promise<{tab: object, quickPeek: object}>}
 */
async function quickPeekElsewhere() {
  const tab = await openPage(LINKS_PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  await BrowserTestUtils.synthesizeMouseAtCenter(
    "#elsewhere",
    { altKey: true },
    tab.linkedBrowser
  );
  await TestUtils.waitForCondition(
    () => SvalQuickPeek.tabOf(window),
    "a Quick Peek opens"
  );
  const quickPeek = SvalQuickPeek.tabOf(window);
  atTaskEnd(() => SvalQuickPeek.close(window));
  await within(
    pageReady(quickPeek.linkedBrowser, ELSEWHERE),
    10_000,
    "the Quick Peek's page"
  );
  return { tab, quickPeek };
}

/**
 * @param {object} quickPeek
 * @returns {Element} the shield in the Quick Peek's bar.
 */
function shieldOf(quickPeek) {
  return document
    .getElementById(quickPeek.linkedPanel)
    .querySelector(".sval-quick-peek-bar .sval-page-shield");
}

/**
 * Clicks the Quick Peek's shield once it shows, and waits for the panel.
 *
 * @param {object} quickPeek
 * @returns {Promise<Element>} the panel.
 */
async function openPanelFrom(quickPeek) {
  const shield = shieldOf(quickPeek);
  await TestUtils.waitForCondition(
    () => shield.checkVisibility(),
    "the Quick Peek's shield shows"
  );
  const panel = SvalProtectionButton.forWindow(window).popover.popup;
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  EventUtils.synthesizeMouseAtCenter(shield, {});
  await within(shown, 10_000, "the protection panel opening");
  return panel;
}

add_task(async function the_shield_opens_the_panel_for_the_quick_peeks_page() {
  const { tab, quickPeek } = await quickPeekElsewhere();
  const shield = shieldOf(quickPeek);
  Assert.equal(shield.localName, "button", "the shield is a button");
  Assert.ok(shield.getAttribute("aria-label"), "named for what it opens");

  const panel = await openPanelFrom(quickPeek);
  Assert.equal(panel.anchorNode, shield, "it grows from the shield");
  Assert.equal(
    panel.querySelector(".sval-prot-domain")?.textContent,
    "example.org",
    "it is about the Quick Peek's page"
  );
  Assert.equal(SvalQuickPeek.tabOf(window), quickPeek, "the Quick Peek stays");
  Assert.equal(gBrowser.selectedTab, tab, "over the same tab");

  panel.querySelector("#sval-prot-conn").click();
  await TestUtils.waitForCondition(
    () => panel.querySelector(".sval-prot-subview"),
    "the certificate view"
  );
  const encryption = panel.querySelector('[data-detail="encryption"]');
  Assert.ok(encryption, "it shows the page's encryption");
  Assert.ok(
    !encryption.hasAttribute("data-warn"),
    "from the Quick Peek's certificate, the http page under it having none"
  );

  const info = BrowserTestUtils.domWindowOpenedAndLoaded(null, win =>
    win.document.documentURI.startsWith("chrome://browser/content/pageinfo/")
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.querySelector("#sval-prot-more").click();
  const pageInfo = expectOpened(
    await within(info, 10_000, "Page Info opening")
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(pageInfo), 10_000, "Page Info closing")
  );
  await within(hidden, 10_000, "the panel closing");
  const viewCert = pageInfo.document.getElementById("security-view-cert");
  await within(
    TestUtils.waitForCondition(
      () => viewCert && !viewCert.collapsed,
      "Page Info's Security tab offering the certificate"
    ),
    10_000,
    "the Quick Peek page's certificate in Page Info"
  );
});

add_task(async function closing_the_quick_peek_closes_its_panel() {
  const { quickPeek } = await quickPeekElsewhere();
  const panel = await openPanelFrom(quickPeek);
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  SvalQuickPeek.close(window);
  await within(hidden, 10_000, "the panel closing with the Quick Peek");
});
