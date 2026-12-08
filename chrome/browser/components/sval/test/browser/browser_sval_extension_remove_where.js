/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Removing a synced extension or theme while another device syncs asks
 * whether to remove it from this device or from every device (extension sync spec
 * §6). With no other device, removing asks as it always has.
 */

/* import-globals-from head.js */

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  SvalDeviceNames: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  XPIDatabase: "resource://gre/modules/addons/XPIDatabase.sys.mjs",
});
const { INSTALLED_BRANCH, REMOVE_WHERE_STATE, entryOf } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs"
  );
const { KEY_PREFIX, KIND_PREFIX } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs"
);
const { AddonTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/AddonTestUtils.sys.mjs"
);

AddonTestUtils.initMochitest(this);

// Firefox keeps an internal address for each extension it has loaded
// (`UUIDMap` in Extension.sys.mjs), and the entry of one these tasks remove
// is still there when the file ends.
keepPrefs("extensions.webextensions.uuids");

const ID = "synced@sval.test";
const NAME = "Synced";
const OTHER_DEVICE = "00112233445566778899aabbccddeeff";

const THEME_ID = "synced-theme@sval.test";

/**
 * Installs an add-on that syncs: from a file, since the harness can't
 * reach addons.mozilla.org, with the record of where it came from an AMO
 * install has. Its entry stands, as on a device that is syncing it.
 *
 * @param {object} [options]
 * @param {string} [options.id]
 * @param {boolean} [options.theme] A theme in place of an extension.
 */
async function installSynced({ id = ID, theme = false } = {}) {
  const manifest = { name: NAME, browser_specific_settings: { gecko: { id } } };
  if (theme) {
    manifest.theme = { colors: { frame: "#123456" } };
  }
  const xpi = AddonTestUtils.createTempWebExtensionFile({ manifest });
  const install = await AddonManager.getInstallForFile(xpi);
  const installed = AddonTestUtils.promiseInstallEvent("onInstallEnded");
  await install.install();
  await within(installed, 10_000, "the add-on installing");
  XPIDatabase.setAddonProperties(await XPIDatabase.getVisibleAddonForID(id), {
    sourceURI: "https://addons.mozilla.org/firefox/downloads/file/1/x.xpi",
  });
  atTaskEnd(async () => {
    await (await AddonManager.getAddonByID(id))?.uninstall();
    Services.prefs.clearUserPref(INSTALLED_BRANCH + id);
  });
  Services.prefs.setStringPref(
    INSTALLED_BRANCH + id,
    JSON.stringify({
      id,
      type: theme ? "theme" : "extension",
      name: NAME,
      enabled: true,
    })
  );
}

/**
 * Another device's name in the settings document, as a device that syncs
 * here publishes it, and for a phone or tablet the kind it says it is,
 * read again by `SvalDeviceNames`.
 *
 * @param {object} [options]
 * @param {string} [options.name]
 * @param {?string} [options.kind] `"phone"` or `"tablet"`, or null for a
 *   computer, which says no kind.
 */
async function anotherDevice({ name = "Laptop", kind = null } = {}) {
  const engine = SvalDeviceNames.engine;
  const write = async (prefix, value) => {
    await engine.mutate({
      kind: "setSetting",
      document: "settings",
      key: prefix + OTHER_DEVICE,
      valueJson: value === null ? null : JSON.stringify(value),
      now: Date.now(),
    });
  };
  const reread = async () => {
    SvalDeviceNames.stop();
    await SvalDeviceNames.startFor(engine);
  };
  await write(KEY_PREFIX, name);
  if (kind) {
    await write(KIND_PREFIX, kind);
  }
  await reread();
  atTaskEnd(async () => {
    await write(KEY_PREFIX, null);
    if (kind) {
      await write(KIND_PREFIX, null);
    }
    await reread();
  });
  Assert.deepEqual(SvalDeviceNames.others(), [name], "a second device");
}

/**
 * Opens the extension's page in Settings and presses its Remove.
 *
 * @param {Element} browser
 */
async function pressRemove(browser) {
  BrowserTestUtils.startLoadingURIString(
    browser,
    `about:preferences#extensions-extension?id=${encodeURIComponent(ID)}`
  );
  const button = await within(
    TestUtils.waitForCondition(
      () =>
        browser.contentDocument?.querySelector(
          '#sval-extension-cards [data-sval-key="page-remove"]'
        ),
      "the extension's Remove"
    ),
    10_000,
    "the extension's page showing"
  );
  // The Remove card is the page's last, below the window's fold.
  button.scrollIntoView({ block: "center" });
  await clickOn(button, "Remove");
}

/**
 * Waits for the add-on manager to say whether `ID` is installed.
 *
 * @param {boolean} installed
 * @param {string} what
 */
async function installedIs(installed, what) {
  await within(
    TestUtils.waitForCondition(
      async () => !!(await AddonManager.getAddonByID(ID)) === installed,
      what
    ),
    10_000,
    what
  );
}

const entry = () => entryOf(Services.prefs, INSTALLED_BRANCH + ID);

add_task(async function cancel_keeps_the_extension() {
  await installSynced();
  await anotherDevice();
  await BrowserTestUtils.withNewTab("about:blank", async browser => {
    await pressRemove(browser);
    const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
    await pressDialogButton(asked.doc, "cancel");
    await svalDialogClosed(window, asked, "the dialog closes");
  });
  Assert.ok(await AddonManager.getAddonByID(ID), "the extension stays");
  Assert.ok(entry(), "and so does its entry");
});

add_task(async function this_device_only_keeps_the_entry() {
  await installSynced();
  await anotherDevice();
  await BrowserTestUtils.withNewTab("about:blank", async browser => {
    await pressRemove(browser);
    const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
    await pressDialogButton(asked.doc, "extra");
    await installedIs(false, "the extension leaves this device");
  });
  Assert.ok(entry(), "the other devices keep the extension");
});

add_task(async function all_devices_clears_the_entry() {
  await installSynced();
  await anotherDevice();
  await BrowserTestUtils.withNewTab("about:blank", async browser => {
    await pressRemove(browser);
    const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
    await pressDialogButton(asked.doc, "ok");
    await installedIs(false, "the extension leaves this device");
  });
  Assert.equal(entry(), null, "and leaves every other device");
});

add_task(async function removing_a_theme_asks_too() {
  await installSynced({ id: THEME_ID, theme: true });
  await anotherDevice();
  await BrowserTestUtils.withNewTab(
    "about:preferences#extensions-themes",
    async browser => {
      const button = await within(
        TestUtils.waitForCondition(
          () =>
            browser.contentDocument?.querySelector(
              `[data-sval-key="theme-remove:${CSS.escape(THEME_ID)}"]`
            ),
          "the theme's Remove"
        ),
        10_000,
        "the themes list showing the theme"
      );
      await clickOn(button, "Remove");
      const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
      Assert.ok(asked.warning.hidden, "a theme has no synced settings to lose");
      await pressDialogButton(asked.doc, "ok");
      await within(
        TestUtils.waitForCondition(
          async () => !(await AddonManager.getAddonByID(THEME_ID)),
          "the theme leaves this device"
        ),
        10_000,
        "the theme leaving this device"
      );
    }
  );
  Assert.equal(
    entryOf(Services.prefs, INSTALLED_BRANCH + THEME_ID),
    null,
    "and leaves every other device"
  );
});

add_task(async function the_extensions_menu_asks_too() {
  await installSynced();
  await anotherDevice();
  const removing = BrowserAddonUI.removeAddon(ID, "unifiedExtensions");
  const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
  await pressDialogButton(asked.doc, "extra");
  await within(removing, 10_000, "the menu's removal ending");
  await installedIs(false, "the extension leaves this device");
  Assert.ok(entry(), "the other devices keep the extension");
});

add_task(async function addons_mozilla_org_asks_too() {
  await installSynced();
  await anotherDevice();
  // addons.mozilla.org's Remove (`mozAddonManager`) reaches the web API with
  // the page's browser.
  let removing = AddonManager.webAPI.addonUninstall(
    gBrowser.selectedBrowser,
    ID
  );
  let asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
  await pressDialogButton(asked.doc, "cancel");
  Assert.equal(
    await within(removing, 10_000, "the page's answer"),
    false,
    "Cancel tells the page nothing was removed"
  );
  Assert.ok(await AddonManager.getAddonByID(ID), "and the extension stays");

  removing = AddonManager.webAPI.addonUninstall(gBrowser.selectedBrowser, ID);
  asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
  await pressDialogButton(asked.doc, "ok");
  Assert.equal(
    await within(removing, 10_000, "the page's answer"),
    true,
    "the page hears the extension was removed"
  );
  await installedIs(false, "the extension leaves this device");
  Assert.equal(entry(), null, "and every other device");
});

/**
 * Checks that each of the question's answers shows its label on one line,
 * inside its pill.
 *
 * @param {object} asked `svalDialogAsking`'s result.
 */
function labelsWhole(asked) {
  const buttons = [...asked.card.querySelectorAll(":scope > sval-button")];
  Assert.equal(buttons.length, 3, "three answers");
  for (const button of buttons) {
    const pill = button.shadowRoot
      .querySelector("button")
      .getBoundingClientRect();
    const range = asked.doc.createRange();
    range.selectNodeContents(button);
    const lines = [...range.getClientRects()];
    const label = button.textContent.trim();
    Assert.equal(lines.length, 1, `${label} sits on one line`);
    const [line] = lines;
    Assert.ok(
      line.left >= pill.left &&
        line.right <= pill.right &&
        line.top >= pill.top &&
        line.bottom <= pill.bottom,
      `${label} sits inside its pill`
    );
  }
}

add_task(async function each_answer_keeps_its_label_whole() {
  await installSynced();
  await anotherDevice();
  const removing = BrowserAddonUI.removeAddon(ID, "unifiedExtensions");
  const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
  await within(
    Promise.resolve(asked.doc.mozSubdialogReady),
    10_000,
    "the card fitting the box"
  );
  labelsWhole(asked);
  await pressDialogButton(asked.doc, "cancel");
  await within(removing, 10_000, "the menu's removal ending");
});

add_task(async function in_a_small_window_the_answers_stack_inside_it() {
  await installSynced();
  await anotherDevice();
  const { outerWidth, outerHeight } = window;
  atTaskEnd(async () => {
    const back = BrowserTestUtils.waitForEvent(window, "resize");
    window.resizeTo(outerWidth, outerHeight);
    await within(back, 10_000, "the window growing back");
  });
  const resized = BrowserTestUtils.waitForEvent(window, "resize");
  window.resizeTo(420, 520);
  await within(resized, 10_000, "the window shrinking");
  const removing = BrowserAddonUI.removeAddon(ID, "unifiedExtensions");
  const asked = await svalDialogAsking(window, REMOVE_WHERE_STATE);
  await within(
    Promise.resolve(asked.doc.mozSubdialogReady),
    10_000,
    "the card fitting the box"
  );
  const box = asked.doc.defaultView.frameElement.closest(".dialogBox");
  await within(
    TestUtils.waitForCondition(() => {
      const r = box.getBoundingClientRect();
      return (
        r.top >= 0 &&
        r.left >= 0 &&
        r.bottom <= window.innerHeight &&
        r.right <= window.innerWidth
      );
    }, "the dialog lies inside the window"),
    10_000,
    "the dialog inside the small window"
  );
  Assert.ok(asked.card.hasAttribute("overflowing"), "the answers stack");
  labelsWhole(asked);
  const top = id =>
    asked.card
      .querySelector(`:scope > [data-button="${id}"]`)
      .getBoundingClientRect().top;
  Assert.less(top("ok"), top("extra"), "the primary first");
  Assert.less(top("extra"), top("cancel"), "and Cancel last");
  await pressDialogButton(asked.doc, "cancel");
  await within(removing, 10_000, "the menu's removal ending");
});

add_task(async function with_one_device_removing_asks_as_before() {
  await installSynced();
  Assert.deepEqual(SvalDeviceNames.others(), [], "no other device");
  await BrowserTestUtils.withNewTab("about:blank", async browser => {
    await pressRemove(browser);
    const confirm = await within(
      TestUtils.waitForCondition(
        () =>
          browser.contentDocument.querySelector(
            'dialog.sval-confirm[data-state="remove-extension"][open]'
          ),
        "Settings' own Remove dialog"
      ),
      10_000,
      "Settings asking to remove"
    );
    Assert.ok(!gDialogBox.isOpen, "with no question of where");
    await pressDialogButton(confirm, "cancel");
  });
  Assert.ok(await AddonManager.getAddonByID(ID), "the extension stays");
});

add_task(async function an_iphone_alone_asks_as_before() {
  await installSynced();
  await anotherDevice({ name: "iPhone", kind: "phone" });
  await BrowserTestUtils.withNewTab("about:blank", async browser => {
    await pressRemove(browser);
    const confirm = await within(
      TestUtils.waitForCondition(
        () =>
          browser.contentDocument.querySelector(
            'dialog.sval-confirm[data-state="remove-extension"][open]'
          ),
        "Settings' own Remove dialog"
      ),
      10_000,
      "Settings asking to remove"
    );
    Assert.ok(!gDialogBox.isOpen, "with no question of where");
    await pressDialogButton(confirm, "cancel");
  });
  Assert.ok(await AddonManager.getAddonByID(ID), "the extension stays");
});
