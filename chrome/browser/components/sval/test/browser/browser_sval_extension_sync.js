/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Extensions from the user's other devices (extension sync spec §4): Settings
 * › Extensions lists the ones this device lacks, Add installs one only
 * through Firefox's permission prompt, and the extensions button's notice
 * leads there until the user turns it off.
 */

/* import-globals-from head.js */
/* import-globals-from sval_extension_notices_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_extension_notices_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  SvalAddons: "moz-src:///browser/components/sval/SvalAddons.sys.mjs",
});
const { INSTALLED_BRANCH, NOTICE_KEY, NOTICE_OFF_PREF } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs"
  );
const { AddonTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/AddonTestUtils.sys.mjs"
);

AddonTestUtils.initMochitest(this);

// Firefox keeps an internal address for each extension it has loaded
// (`UUIDMap` in Extension.sys.mjs), and the entry of one these tasks remove
// is still there when the file ends.
keepPrefs("extensions.webextensions.uuids");

const ID = "elsewhere@sval.test";
const OTHER_ID = "later@sval.test";

/**
 * addons.mozilla.org is out of the harness's reach, so its address for
 * an extension leads to a file that is the extension, as AMO's would.
 */
add_setup(function serveFromAFile() {
  const xpi = AddonTestUtils.createTempWebExtensionFile({
    manifest: {
      name: "Elsewhere",
      browser_specific_settings: { gecko: { id: ID } },
      permissions: ["<all_urls>"],
    },
  });
  const amoUrl = SvalAddons.amoUrl;
  SvalAddons.amoUrl = () => Services.io.newFileURI(xpi).spec;
  registerCleanupFunction(() => (SvalAddons.amoUrl = amoUrl));
});

/**
 * Another device's entry for `id`, as settings sync applies it.
 *
 * @param {string} id
 * @param {string} name
 */
async function entryFromAnotherDevice(id, name) {
  await SpecialPowers.pushPrefEnv({
    set: [[INSTALLED_BRANCH + id, JSON.stringify({ id, name, enabled: true })]],
  });
}

function uninstallAtTaskEnd(id) {
  atTaskEnd(async () => {
    await (await AddonManager.getAddonByID(id))?.uninstall();
  });
}

/**
 * Opens Settings at the other devices' list in a new tab, and waits for
 * `id`'s row.
 *
 * @param {Element} browser
 * @param {string} id
 * @returns {Promise<Element>} the row.
 */
async function otherDevicesRow(browser, id) {
  // Opening at the list draws it twice, and the second draw, which shows the
  // list, puts focus on its first control.
  return within(
    TestUtils.waitForCondition(
      () =>
        browser.contentDocument
          ?.getElementById("sval-extensions-other")
          ?.contains(browser.contentDocument.activeElement) &&
        browser.contentDocument.querySelector(
          `#sval-extensions-other:not([hidden]) [data-extension-id="${CSS.escape(id)}"]`
        ),
      "the extension's row in the other devices' list"
    ),
    10_000,
    "the other devices' list showing the extension"
  );
}

/**
 * Resolves with Firefox's permission prompt once it shows.
 *
 * @returns {Promise<Element>} the prompt's `popupnotification`.
 */
function permissionPrompt() {
  const { panel } = PopupNotifications;
  return within(
    new Promise(resolve => {
      const shown = () => {
        if (PopupNotifications.getNotification("addon-webext-permissions")) {
          panel.removeEventListener("popupshown", shown);
          resolve(panel.firstElementChild);
        }
      };
      panel.addEventListener("popupshown", shown);
    }),
    10_000,
    "Firefox's permission prompt showing"
  );
}

add_task(async function add_installs_through_the_permission_prompt() {
  await entryFromAnotherDevice(ID, "Elsewhere");
  uninstallAtTaskEnd(ID);
  await BrowserTestUtils.withNewTab(
    "about:preferences#extensions-otherDevices",
    async browser => {
      const row = await otherDevicesRow(browser, ID);
      const prompted = permissionPrompt();
      await clickOn(row.querySelector("sval-button"), "Add");
      const prompt = await prompted;
      Assert.equal(prompt.getAttribute("popupid"), "addon-webext-permissions");
      const started = AddonTestUtils.promiseWebExtensionStartup(ID);
      const shown = extensionsPanelShown();
      prompt.button.click();
      await within(started, 10_000, "the extension starting");
      await shown;
      clearNotices();

      await within(
        TestUtils.waitForCondition(
          () =>
            browser.contentDocument.getElementById("sval-extensions-other")
              .hidden,
          "the other devices' list empties"
        ),
        10_000,
        "the added extension leaving the list"
      );
      Assert.ok(
        browser.contentDocument.querySelector(
          `#sval-extensions-list [data-extension-id="${CSS.escape(ID)}"]`
        ),
        "the extension is in the Installed list"
      );
    }
  );
});

add_task(async function a_declined_prompt_installs_nothing() {
  await entryFromAnotherDevice(ID, "Elsewhere");
  await BrowserTestUtils.withNewTab(
    "about:preferences#extensions-otherDevices",
    async browser => {
      const row = await otherDevicesRow(browser, ID);
      const prompted = permissionPrompt();
      await clickOn(row.querySelector("sval-button"), "Add");
      const prompt = await prompted;
      const hidden = BrowserTestUtils.waitForPopupEvent(
        PopupNotifications.panel,
        "hidden"
      );
      prompt.secondaryButton.click();
      await within(hidden, 10_000, "the prompt closing");

      const button = await within(
        TestUtils.waitForCondition(() => {
          const add = browser.contentDocument.querySelector(
            `[data-extension-id="${CSS.escape(ID)}"] sval-button`
          );
          return add && !add.disabled && add;
        }, "the row's Add is ready again"),
        10_000,
        "the row coming back to Add"
      );
      Assert.ok(button, "the extension stays in the list");
      Assert.equal(
        await AddonManager.getAddonByID(ID),
        null,
        "nothing was installed"
      );
      Assert.ok(
        !browser.contentDocument.getElementById("sval-extensions-other-message")
          .dataset.failed,
        "and declining is not a failure"
      );
    }
  );
});

add_task(async function the_notice_leads_to_the_list() {
  // The notice shows for an extension it has not been shown for.
  await entryFromAnotherDevice("notice@sval.test", "Notice");
  // Settings takes over an empty tab, so the window shows a page.
  await BrowserTestUtils.withNewTab("https://example.com/", async () => {
    const [bar] = await waitForBars(1, "the notice about other devices shows");
    Assert.equal(
      bar.dataset.key,
      NOTICE_KEY,
      "it is the other devices' notice"
    );

    const opened = BrowserTestUtils.waitForNewTab(gBrowser, null, true);
    bar.querySelector('[data-action="show"]').click();
    const tab = await within(opened, 10_000, "Settings opening");
    atTaskEnd(() => BrowserTestUtils.removeTab(tab));
    await otherDevicesRow(tab.linkedBrowser, "notice@sval.test");
    Assert.equal(
      tab.linkedBrowser.currentURI.ref,
      "extensions-otherDevices",
      "Settings opens at the list"
    );
    await waitForBars(0, "answering takes the notice away");
  });
});

add_task(async function dont_show_again_keeps_the_notice_away() {
  await SpecialPowers.pushPrefEnv({ clear: [[NOTICE_OFF_PREF]] });
  atTaskEnd(() => Services.prefs.clearUserPref(NOTICE_OFF_PREF));
  await entryFromAnotherDevice("first@sval.test", "First");
  const [bar] = await waitForBars(1, "the notice about other devices shows");
  bar.querySelector('[data-action="off"]').click();
  await waitForBars(0, "the notice goes");
  Assert.ok(
    Services.prefs.getBoolPref(NOTICE_OFF_PREF),
    "turned off on this device"
  );
  await closeExtensionsPanel();

  // An extension the notice never showed would bring the notice back.
  await entryFromAnotherDevice(OTHER_ID, "Later");
  await BrowserTestUtils.withNewTab(
    "about:preferences#extensions-otherDevices",
    async browser => {
      await otherDevicesRow(browser, OTHER_ID);
    }
  );
  await waitForBars(0, "the notice stays away");
  Assert.ok(
    !extensionsButton().hasAttribute("sval-notice"),
    "and the button has no badge"
  );
});
