/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pairing_helpers.js */

/**
 * Withdrawing a pairing offer as the offering page closes or moves, and
 * again after a withdrawal that failed (spec §6.7). The file shares a fresh
 * profile with `browser_sval_pairing_offer.js` (browser-pairing-offer.toml).
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pairing_helpers.js",
  this
);

/**
 * Closes `ui`'s tab and resolves once its page is gone: `pagehide` is the
 * last of the page's own listeners to hear about it.
 *
 * @param {object} ui What `openSettingsPage` returned.
 */
async function closeSettingsPage(ui) {
  const hidden = BrowserTestUtils.waitForEvent(ui.page, "pagehide");
  BrowserTestUtils.removeTab(ui.tab);
  await within(hidden, 10_000, "the settings page's pagehide");
}

/**
 * A withdrawal from the page that failed, because the folder was away,
 * leaves the offer in the folder, so closing the page tries again.
 */
add_task(async function closing_the_page_retries_a_withdrawal_that_failed() {
  const us = await thisDevice("close-retry");
  const ui = await openSettingsPage("offer");
  await showACode(ui);
  const path = ui.page.SvalPairingSettings._offer.path;

  const bringBack = await folderAway(us.root);
  ui.els.offerWithdraw.click();
  await TestUtils.waitForCondition(
    () => ui.els.offerStatus.dataset.state === "not-withdrawn",
    "the page says the withdrawal failed"
  );
  await bringBack();
  Assert.ok(await IOUtils.exists(path), "and the offer is still there");

  await closeSettingsPage(ui);
  await TestUtils.waitForCondition(
    async () => !(await IOUtils.exists(path)),
    "closing the page withdrew it"
  );
});

/**
 * Moving the offering page's tab into a window of its own is not closing it:
 * the offer stays, and so does the page's hold on it, until that window
 * closes.
 */
add_task(async function moving_the_offering_page_keeps_its_offer() {
  await thisDevice("move-page");
  const ui = await openSettingsPage("offer");
  await showACode(ui);
  const offer = ui.page.SvalPairingSettings._offer;

  const opened = BrowserTestUtils.waitForNewWindow();
  gBrowser.replaceTabWithWindow(ui.tab);
  const win = await within(opened, 10_000, "the moved page's window");
  Assert.equal(
    ui.page.SvalPairingSettings._offer,
    offer,
    "the page still holds its offer"
  );
  Assert.ok(await IOUtils.exists(offer.path), "and it is still in the folder");

  await within(
    BrowserTestUtils.closeWindow(win),
    10_000,
    "the moved page's window's close"
  );
  await TestUtils.waitForCondition(
    async () => !(await IOUtils.exists(offer.path)),
    "closing it withdrew it"
  );
});

/**
 * Leaving the offering page for another address in the same tab takes the
 * offer back, and leaves nothing of the page behind: the tab, which stays
 * open, holds no listener of the page's.
 */
add_task(async function leaving_the_offering_page_in_its_tab_frees_it() {
  await thisDevice("leave-page");
  let ui = await openSettingsPage("offer");
  await showACode(ui);
  const { path } = ui.page.SvalPairingSettings._offer;
  const ref = Cu.getWeakReference(ui.page);
  const { tab } = ui;
  // The event names the page, so the test lets go of it once it has come.
  let hidden = BrowserTestUtils.waitForEvent(ui.page, "pagehide");
  ui = null;
  const loaded = BrowserTestUtils.browserLoaded(
    tab.linkedBrowser,
    false,
    "about:blank"
  );
  BrowserTestUtils.startLoadingURIString(tab.linkedBrowser, "about:blank");
  await within(hidden, 10_000, "the settings page's pagehide");
  await within(loaded, 10_000, "the next address loading");
  hidden = null;
  // Back would bring the page out of the back-forward cache. Once the cache
  // lets it go, as it does for a page left long enough, nothing may hold it.
  tab.linkedBrowser.browsingContext.sessionHistory.evictAllDocumentViewers();
  await TestUtils.waitForCondition(
    async () => !(await IOUtils.exists(path)),
    "leaving the page took the offer back"
  );
  ok(await pageFreed(ref), "the page left behind is not a ghost window");
  BrowserTestUtils.removeTab(tab);
});
