/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Extensions and themes from the user's other devices (extension sync spec
 * §4): Settings › Extensions lists the ones this device lacks, Add installs one only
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
  SvalExtensionWorkspaces:
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
  XPIDatabase: "resource://gre/modules/addons/XPIDatabase.sys.mjs",
});
const { INSTALLED_BRANCH, NOTICE_KEY, NOTICE_OFF_PREF, entryOf } =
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
const THEME_ID = "theme-elsewhere@sval.test";

/**
 * addons.mozilla.org is out of the harness's reach, so its address for
 * an extension leads to a file that is the extension, as AMO's would.
 */
add_setup(function serveFromAFile() {
  const files = {
    [ID]: AddonTestUtils.createTempWebExtensionFile({
      manifest: {
        name: "Elsewhere",
        browser_specific_settings: { gecko: { id: ID } },
        permissions: ["<all_urls>"],
      },
    }),
    [THEME_ID]: AddonTestUtils.createTempWebExtensionFile({
      manifest: {
        name: "Theme Elsewhere",
        browser_specific_settings: { gecko: { id: THEME_ID } },
        theme: { colors: { frame: "#123456", tab_background_text: "#fff" } },
      },
    }),
  };
  const amoUrl = SvalAddons.amoUrl;
  SvalAddons.amoUrl = id =>
    Services.io.newFileURI(files[decodeURIComponent(id)] ?? files[ID]).spec;
  registerCleanupFunction(() => (SvalAddons.amoUrl = amoUrl));
});

/**
 * Another device's entry for `id`, as settings sync applies it.
 *
 * @param {string} id
 * @param {string} name
 * @param {string} [type]
 */
async function entryFromAnotherDevice(id, name, type = "extension") {
  await SpecialPowers.pushPrefEnv({
    set: [
      [
        INSTALLED_BRANCH + id,
        JSON.stringify({ id, type, name, enabled: true }),
      ],
    ],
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
 * Resolves with Firefox's install prompt once it shows: the permission
 * prompt for an extension, the confirmation for a theme, which asks for no
 * permissions.
 *
 * @param {string} [id] The prompt's notification id.
 * @returns {Promise<Element>} the prompt's `popupnotification`.
 */
function permissionPrompt(id = "addon-webext-permissions") {
  const { panel } = PopupNotifications;
  return within(
    new Promise(resolve => {
      const shown = () => {
        if (PopupNotifications.getNotification(id)) {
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

add_task(async function add_installs_a_theme_through_the_prompt() {
  await entryFromAnotherDevice(THEME_ID, "Theme Elsewhere", "theme");
  uninstallAtTaskEnd(THEME_ID);
  await BrowserTestUtils.withNewTab(
    "about:preferences#extensions-otherDevices",
    async browser => {
      const row = await otherDevicesRow(browser, THEME_ID);
      const prompted = permissionPrompt("addon-install-confirmation");
      await clickOn(row.querySelector("sval-button"), "Add");
      const prompt = await prompted;
      const installed = AddonTestUtils.promiseInstallEvent("onInstallEnded");
      prompt.button.click();
      await within(installed, 10_000, "the theme installing");
      clearNotices();

      await within(
        TestUtils.waitForCondition(
          () =>
            browser.contentDocument.querySelector(
              `#sval-themes-list [data-theme-id="${CSS.escape(THEME_ID)}"]`
            ),
          "the theme in the Themes list"
        ),
        10_000,
        "the added theme showing in Themes"
      );
      await within(
        TestUtils.waitForCondition(
          () =>
            !browser.contentDocument.querySelector(
              `#sval-extensions-other-list [data-extension-id="${CSS.escape(THEME_ID)}"]`
            ),
          "the theme leaves the other devices' list"
        ),
        10_000,
        "the added theme leaving the other devices' list"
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

/**
 * Installs an add-on that syncs: from a file, with the record of where it
 * came from an AMO install has.
 *
 * @param {string} id
 * @param {object} manifest What its manifest holds besides its name and id.
 * @param {object} [files] The files it holds besides its manifest.
 * @returns {Promise<object>} The add-on's `AddonWrapper`.
 */
async function syncedAddon(id, manifest, files = {}) {
  const xpi = AddonTestUtils.createTempWebExtensionFile({
    manifest: {
      name: id,
      browser_specific_settings: { gecko: { id } },
      ...manifest,
    },
    files,
  });
  const install = await AddonManager.getInstallForFile(xpi);
  await within(install.install(), 10_000, "the add-on installing");
  XPIDatabase.setAddonProperties(await XPIDatabase.getVisibleAddonForID(id), {
    sourceURI: "https://addons.mozilla.org/firefox/downloads/file/1/x.xpi",
  });
  atTaskEnd(async () => {
    await (await AddonManager.getAddonByID(id))?.uninstall();
    Services.prefs.clearUserPref(INSTALLED_BRANCH + id);
  });
  return AddonManager.getAddonByID(id);
}

/**
 * Installs a theme that syncs, off, with its entry, as on a device syncing
 * it.
 *
 * @param {string} id
 * @returns {Promise<object>} The theme's `AddonWrapper`.
 */
async function syncedTheme(id) {
  const theme = await syncedAddon(id, {
    theme: { colors: { frame: "#123456" } },
  });
  await theme.disable();
  Services.prefs.setStringPref(
    INSTALLED_BRANCH + id,
    JSON.stringify({ id, type: "theme", name: id, enabled: false })
  );
  return theme;
}

/**
 * Waits for `id`'s entry to say the theme is on or off.
 *
 * @param {string} id
 * @param {boolean} enabled
 * @param {string} what
 */
async function entrySays(id, enabled, what) {
  await within(
    TestUtils.waitForCondition(
      () => entryOf(Services.prefs, INSTALLED_BRANCH + id)?.enabled === enabled,
      what
    ),
    10_000,
    what
  );
}

add_task(async function one_theme_on_follows_between_devices() {
  const dusk = await syncedTheme("dusk@sval.test");
  const dawn = await syncedTheme("dawn@sval.test");
  const defaultTheme = await AddonManager.getAddonByID(
    "default-theme@mozilla.org"
  );
  atTaskEnd(() => defaultTheme.enable());

  // Turning a theme on here turns the one that was on off, and both
  // entries say so for the other devices.
  await dusk.enable();
  await entrySays(dusk.id, true, "the theme turned on is on everywhere");
  await dawn.enable();
  await entrySays(dawn.id, true, "the next theme is on everywhere");
  await entrySays(dusk.id, false, "and the theme it replaced is off");

  // Another device turns the first theme back on.
  Services.prefs.setStringPref(
    INSTALLED_BRANCH + dusk.id,
    JSON.stringify({ id: dusk.id, type: "theme", name: dusk.id, enabled: true })
  );
  await within(
    TestUtils.waitForCondition(
      async () => (await AddonManager.getAddonByID(dusk.id)).isActive,
      "the theme the other device chose is on"
    ),
    10_000,
    "this device following the other's theme"
  );
  await entrySays(dawn.id, false, "and the theme it replaced is off here too");
});

add_task(
  async function a_synced_extension_kept_to_a_workspace_runs_privately() {
    const id = "private@sval.test";
    const addon = await syncedAddon(
      id,
      {
        browser_action: { default_area: "navbar" },
        content_scripts: [
          { matches: ["https://example.com/*"], js: ["ran.js"] },
        ],
      },
      { "ran.js": "document.documentElement.dataset.ran = 'yes'" }
    );
    SvalExtensionWorkspaces.setAvailableIn(id, [
      SvalWindowWorkspace.of(window).id,
    ]);
    atTaskEnd(() => SvalExtensionWorkspaces.setAvailableIn(id, null));
    Services.prefs.setStringPref(
      INSTALLED_BRANCH + id,
      JSON.stringify({ id, type: "extension", name: id, enabled: true })
    );
    await BrowserTestUtils.withNewTab(
      `about:preferences#extensions-extension?id=${encodeURIComponent(id)}`,
      async browser => {
        const shown = key => browser.contentDocument?.getElementById(key);
        await within(
          TestUtils.waitForCondition(
            () => shown("sval-extension-page-private"),
            "the extension's page"
          ),
          10_000,
          "the extension's page showing"
        );
        const restarted = AddonTestUtils.promiseWebExtensionStartup(id);
        shown("sval-extension-page-private").click();
        await within(restarted, 10_000, "the extension restarting");
        await within(
          TestUtils.waitForCondition(
            () => shown("sval-extension-page-private")?.checked,
            "the switch is on"
          ),
          10_000,
          "Run in private windows turning on"
        );
      }
    );
    await entrySays(id, true, "the extension is on everywhere");

    const win = await within(
      BrowserTestUtils.openNewBrowserWindow({ private: true }),
      20_000,
      "a private window opening"
    );
    atTaskEnd(() =>
      within(BrowserTestUtils.closeWindow(win), 10_000, "its closing")
    );
    const button = () =>
      win.gUnifiedExtensions
        .browserActionFor(WebExtensionPolicy.getByID(id))
        ?.widget.forWindow(win).node;
    await within(
      TestUtils.waitForCondition(
        () => WebExtensionPolicy.getByID(id) && button()?.checkVisibility(),
        "the extension's button"
      ),
      10_000,
      "the extension's button showing in a private window"
    );
    Assert.ok(addon.isActive, "the extension stays on");

    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(
        win.gBrowser,
        "https://example.com/"
      ),
      10_000,
      "a page loading in the private window"
    );
    await within(
      SpecialPowers.spawn(tab.linkedBrowser, [], () =>
        ContentTaskUtils.waitForCondition(
          () => content.document.documentElement.dataset.ran === "yes",
          "the extension's script runs on the page"
        )
      ),
      10_000,
      "the extension running on the private window's page"
    );
  }
);
