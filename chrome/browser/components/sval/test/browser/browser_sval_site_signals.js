/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * What the site controls show from the tab and from the prompts Firefox
 * opens: location, a VR headset and a serial port in use, each told by the
 * tab's sharing state (`gBrowser.updateBrowserSharing`); storage-access
 * grants under their own heading in the site menu; and the anchors of the
 * prompts the site controls do not host, which stand in the Site set, the
 * Launcher floating or not.
 */

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { FLOATING } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLauncher.sys.mjs"
);

const SIGNALS_PAGE = "https://example.com/";

function byId(id, win = window) {
  return win.document.getElementById(id);
}

function menuIn(win = window) {
  return byId("sval-site-menu", win);
}

async function openSiteMenu() {
  const shown = BrowserTestUtils.waitForEvent(menuIn(), "popupshown");
  byId("sval-site-menu-button").click();
  await within(shown, 5_000, "the site menu's popupshown");
}

async function closeSiteMenu() {
  if (menuIn().state === "closed") {
    return;
  }
  const hidden = BrowserTestUtils.waitForEvent(menuIn(), "popuphidden");
  menuIn().hidePopup();
  await within(hidden, 5_000, "the site menu's popuphidden");
}

/**
 * @returns {string[]} The kinds the live segment shows in use.
 */
function liveKinds() {
  return [...byId("sval-live-devices").querySelectorAll(".sval-live-cell")].map(
    cell => cell.dataset.kind
  );
}

add_task(async function a_vr_headset_and_a_serial_port_show_in_use() {
  await BrowserTestUtils.withNewTab(SIGNALS_PAGE, async browser => {
    gBrowser.updateBrowserSharing(browser, { xr: true });
    Assert.deepEqual(liveKinds(), ["xr"], "the VR headset shows in use");
    gBrowser.updateBrowserSharing(browser, { serial: "serial" });
    Assert.deepEqual(
      liveKinds(),
      ["xr", "serial"],
      "and the serial port beside it"
    );
    const cell = byId("sval-live-devices").querySelector(
      '.sval-live-cell[data-kind="serial"] .sval-header-glyph'
    );
    Assert.equal(cell.dataset.icon, "serial", "with its own glyph");
    gBrowser.updateBrowserSharing(browser, { xr: null, serial: null });
    Assert.deepEqual(liveKinds(), [], "each goes when the page stops");
  });
});

add_task(async function location_in_use_shows_from_the_tab() {
  await BrowserTestUtils.withNewTab(SIGNALS_PAGE, async browser => {
    const button = byId("sval-location-button");
    Assert.ok(button.hidden, "no location button before the page uses it");
    gBrowser.updateBrowserSharing(browser, { geo: true });
    Assert.equal(button.dataset.state, "live", "the button shows it in use");
    gBrowser.updateBrowserSharing(browser, { geo: false });
    Assert.ok(button.hidden, "and goes when the page stops");
  });
});

add_task(async function storage_grants_stand_under_their_own_heading() {
  const site = Services.scriptSecurityManager.createContentPrincipal(
    Services.io.newURI(SIGNALS_PAGE),
    {}
  );
  const grant = "3rdPartyStorage^https://example.org";
  Services.perms.addFromPrincipal(site, grant, Services.perms.ALLOW_ACTION);
  atTaskEnd(() => Services.perms.removeFromPrincipal(site, grant));
  await BrowserTestUtils.withNewTab(SIGNALS_PAGE, async () => {
    await openSiteMenu();
    atTaskEnd(closeSiteMenu);
    const grants = byId("sval-site-storage-grants");
    Assert.ok(grants, "the grants have a section of their own");
    Assert.ok(
      grants.querySelector(`[id="sval-site-perm-${grant}"]`),
      "holding the embedded site's grant"
    );
    Assert.ok(
      !grants.querySelector("#sval-site-perm-camera"),
      "apart from the device permissions"
    );
  });
});

/**
 * Shows a prompt anchored to `anchor`, as Firefox's prompts that the site
 * controls do not host are, and resolves once it shows.
 *
 * @param {Element} browser
 * @param {string} anchor An anchor's id in the anchor box.
 * @returns {Promise<object>} The notification.
 */
async function showPrompt(browser, anchor) {
  const shown = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popupshown"
  );
  const notification = PopupNotifications.show(
    browser,
    `sval-test-${anchor}`,
    "A prompt",
    anchor,
    { label: "OK", accessKey: "O", callback() {} },
    []
  );
  await within(shown, 5_000, `the prompt anchored to #${anchor}`);
  return notification;
}

async function hidePrompt(notification) {
  const hidden = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popuphidden"
  );
  notification.remove();
  await within(hidden, 5_000, "the prompt hiding");
}

add_task(async function prompts_anchor_in_the_site_set() {
  await BrowserTestUtils.withNewTab(SIGNALS_PAGE, async browser => {
    for (const anchor of [
      "addons-notification-icon",
      "eme-notification-icon",
      "webauthn-notification-icon",
      "midi-notification-icon",
    ]) {
      const notification = await showPrompt(browser, anchor);
      const icon = byId(anchor);
      Assert.ok(icon.checkVisibility(), `#${anchor} shows`);
      Assert.ok(
        icon.closest('.sval-set[data-set="site"]'),
        `#${anchor} stands in the Site set`
      );
      Assert.equal(
        PopupNotifications.panel.anchorNode,
        icon,
        `the prompt opens from #${anchor}`
      );
      await hidePrompt(notification);
    }
  });
});

add_task(async function a_prompt_keeps_its_anchor_while_the_launcher_floats() {
  await BrowserTestUtils.withNewTab(SIGNALS_PAGE, async browser => {
    const shown = SvalLauncherTestUtils.opened(window, () =>
      byId("Browser:OpenLocation").doCommand()
    );
    await within(shown, 10_000, "the Launcher's list");
    await within(
      TestUtils.waitForCondition(() => gURLBar.hasAttribute(FLOATING)),
      5_000,
      "the Launcher floating"
    );
    atTaskEnd(() => SvalLauncherTestUtils.close(window));
    const notification = await showPrompt(browser, "addons-notification-icon");
    Assert.ok(
      byId("addons-notification-icon").checkVisibility(),
      "the anchor shows over the floating Launcher"
    );
    await hidePrompt(notification);
  });
});
