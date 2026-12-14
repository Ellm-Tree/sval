/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the files that install an extension through Firefox's permission
 * prompt share.
 */

const { AddonTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/AddonTestUtils.sys.mjs"
);

AddonTestUtils.initMochitest(this);

/**
 * An extension's XPI, removed when the file ends.
 *
 * @param {string} id
 * @param {string} name
 * @param {object} [manifest] More of the manifest.
 * @returns {nsIFile}
 */
function xpiFor(id, name, manifest = {}) {
  return AddonTestUtils.createTempWebExtensionFile({
    manifest: {
      browser_specific_settings: { gecko: { id } },
      name,
      ...manifest,
    },
  });
}

/**
 * Uninstalls the add-on `id` when the task ends, if it is still there.
 *
 * @param {string} id
 */
function uninstallAtTaskEnd(id) {
  atTaskEnd(async () => {
    await (await AddonManager.getAddonByID(id))?.uninstall();
  });
}

/**
 * Resolves with Firefox's permission prompt once it shows in the selected
 * browser (`ExtensionsUI.showPermissionsPrompt`).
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

/**
 * Clicks one of the permission prompt's buttons once the prompt is open and
 * the button can take the click.
 *
 * @param {Element} prompt From {@link permissionPrompt}.
 * @param {"button"|"secondaryButton"} which
 */
function answerPrompt(prompt, which) {
  Assert.equal(
    PopupNotifications.panel.state,
    "open",
    "the permission prompt is open"
  );
  Assert.equal(prompt.getAttribute("popupid"), "addon-webext-permissions");
  const button = prompt[which];
  Assert.ok(
    BrowserTestUtils.isVisible(button) && !button.disabled,
    "its button can take the click"
  );
  button.click();
}

/**
 * Installs `xpi` as Settings' "Install an extension from a file" does, through
 * Firefox's permission prompt, which it accepts, and waits for the extension
 * to start.
 *
 * @param {nsIFile} xpi
 * @param {string} id The extension's id.
 */
async function installFromFile(xpi, id) {
  uninstallAtTaskEnd(id);
  const prompted = permissionPrompt();
  const started = AddonTestUtils.promiseWebExtensionStartup(id);
  const install = await AddonManager.getInstallForFile(xpi);
  AddonManager.installAddonFromAOMWithOptions(
    gBrowser.selectedBrowser,
    gBrowser.currentURI,
    install,
    {}
  );
  answerPrompt(await prompted, "button");
  await within(started, 10_000, "the extension starting");
}
