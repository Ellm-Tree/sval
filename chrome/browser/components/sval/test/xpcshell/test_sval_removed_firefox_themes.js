/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A profile that had one of Firefox's Light, Dark or Alpenglow themes on,
 * in a build that ships none of them (`XPIProvider.startup`): the default
 * theme comes on and the missing themes leave the add-on list. A theme the
 * user installed stays on.
 */

const { AddonTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/AddonTestUtils.sys.mjs"
);
const { waitForCondition } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { AddonManager } = ChromeUtils.importESModule(
  "resource://gre/modules/AddonManager.sys.mjs"
);

const DEFAULT = "default-theme@mozilla.org";
const FIREFOX_THEMES = [
  ["firefox-compact-light@mozilla.org", "light"],
  ["firefox-compact-dark@mozilla.org", "dark"],
  ["firefox-alpenglow@mozilla.org", "alpenglow"],
];
const ACTIVE_PREF = "extensions.activeThemeID";

AddonTestUtils.init(this);
AddonTestUtils.createAppInfo(
  "xpcshell@tests.mozilla.org",
  "XPCShell",
  "1",
  "1"
);
AddonTestUtils.overrideCertDB();
// Built-in themes live in the application's scope.
Services.prefs.setIntPref(
  "extensions.enabledScopes",
  AddonManager.SCOPE_PROFILE | AddonManager.SCOPE_APPLICATION
);

const resources = Services.io
  .getProtocolHandler("resource")
  .QueryInterface(Ci.nsIResProtocolHandler);

const themeManifest = id => ({
  manifest_version: 2,
  name: id,
  version: "1.0",
  browser_specific_settings: { gecko: { id } },
  theme: { colors: { frame: "#ffffff", tab_background_text: "#000000" } },
});

/** Serves the themes from the address a build that ships them uses. */
async function serveFirefoxThemes() {
  const root = PathUtils.join(do_get_profile().path, "firefox-themes");
  for (const [id, folder] of FIREFOX_THEMES) {
    await IOUtils.makeDirectory(PathUtils.join(root, folder));
    await IOUtils.writeJSON(
      PathUtils.join(root, folder, "manifest.json"),
      themeManifest(id)
    );
  }
  resources.setSubstitution(
    "builtin-themes",
    Services.io.newFileURI(await IOUtils.getDirectory(root))
  );
}

let appVersion = 1;

for (const [active] of FIREFOX_THEMES) {
  add_task(async function the_default_theme_replaces_a_removed_one() {
    info(active);
    await serveFirefoxThemes();
    await AddonTestUtils.promiseStartupManager();
    for (const [id, folder] of FIREFOX_THEMES) {
      await AddonManager.maybeInstallBuiltinAddon(
        id,
        "1.0",
        `resource://builtin-themes/${folder}/`
      );
    }
    await (await AddonManager.getAddonByID(active)).enable();
    Assert.equal(Services.prefs.getCharPref(ACTIVE_PREF), active, "it is on");
    await AddonTestUtils.promiseShutdownManager();

    resources.setSubstitution("builtin-themes", null);
    await AddonTestUtils.promiseStartupManager(`${++appVersion}`);
    const standard = await AddonManager.getAddonByID(DEFAULT);
    await waitForCondition(
      () => standard.isActive,
      "the default theme comes on"
    );
    Assert.equal(Services.prefs.getCharPref(ACTIVE_PREF), DEFAULT);
    const themes = await AddonManager.getAddonsByTypes(["theme"]);
    Assert.deepEqual(
      themes.map(theme => theme.id),
      [DEFAULT],
      "no removed theme is left in the list"
    );
    await AddonTestUtils.promiseShutdownManager();
  });
}

add_task(async function an_installed_theme_stays_on() {
  const id = "installed-theme@test";
  await AddonTestUtils.promiseStartupManager();
  await AddonTestUtils.promiseInstallFile(
    AddonTestUtils.createTempWebExtensionFile({ manifest: themeManifest(id) })
  );
  // A theme installed from a file waits to be turned on.
  await (await AddonManager.getAddonByID(id)).enable();
  Assert.ok((await AddonManager.getAddonByID(id)).isActive, "it is on");

  await AddonTestUtils.promiseRestartManager(`${++appVersion}`);
  Assert.ok((await AddonManager.getAddonByID(id)).isActive, "it is still on");
  Assert.equal(Services.prefs.getCharPref(ACTIVE_PREF), id);
  await AddonTestUtils.promiseShutdownManager();
});
