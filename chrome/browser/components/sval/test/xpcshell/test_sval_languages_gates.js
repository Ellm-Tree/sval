/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from languages_head.js */

/**
 * An unsigned language pack is usable only when Sval installed it from its
 * signed list, and only in the release it was built for (translation spec
 * §4 to §6).
 */

const { XPIExports } = ChromeUtils.importESModule(
  "resource://gre/modules/addons/XPIExports.sys.mjs"
);

const NEXT = "9.9.9-rc.2";
const WEBSITE_LANGUAGE = "intl.accept_languages";

/**
 * @param {AddonInstall} install
 * @returns {Promise<number>} The error the install ends on.
 */
async function errorOf(install) {
  await within(
    install.install().catch(() => {}),
    10_000,
    "the install to end"
  );
  Assert.notEqual(install.state, AddonManager.STATE_INSTALLED);
  return install.error;
}

add_setup(async function () {
  await AddonTestUtils.promiseStartupManager();
  await useTestSource();
  SvalLanguages.start();
});

add_task(async function a_pack_from_anywhere_else_is_refused() {
  const pack = await makePack({ release: "from a file" });
  await publish(RELEASE, { de: pack });

  Assert.equal(
    await errorOf(await AddonManager.getInstallForFile(pack.file)),
    AddonManager.ERROR_SIGNEDSTATE_REQUIRED,
    "from a file"
  );
  Assert.equal(
    await errorOf(
      await AddonManager.getInstallForURL(`${BASE}/${RELEASE}/de.xpi`, {
        hash: `sha256:${pack.sha256}`,
      })
    ),
    AddonManager.ERROR_SIGNEDSTATE_REQUIRED,
    "from an address, with its hash"
  );
  Assert.equal(await germanPack(), null);

  // In the profile's extensions directory, as another program would leave
  // it.
  const dropped = PathUtils.join(
    PathUtils.profileDir,
    "extensions",
    `${ID}.xpi`
  );
  await IOUtils.copy(pack.file.path, dropped);
  await startAnotherBuild();
  Assert.equal(await germanPack(), null, "a dropped pack is not installed");
  Assert.ok(!Services.locale.availableLocales.includes("de"));
  await IOUtils.remove(dropped, { ignoreAbsent: true });
});

add_task(async function a_pack_with_another_id_is_refused_from_the_list() {
  const pack = await makePack({ id: "langpack-de@example.org" });
  await publish(RELEASE, { de: pack });
  Assert.equal(await reasonOf(SvalLanguages.install("de")), "refused");
  Assert.equal(
    await AddonManager.getAddonByID("langpack-de@example.org"),
    null
  );
});

add_task(async function a_language_leaves_website_language_as_it_was() {
  await publish(RELEASE, { de: await makePack() });
  Assert.ok(!Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE));
  const before = Services.locale.acceptLanguages;

  Assert.deepEqual(await SvalLanguages.setLanguage("de"), {
    restartNeeded: true,
  });
  Assert.equal(Services.locale.requestedLocale, "de");
  Assert.equal(packInUse(), RELEASE, "Sval reads the pack's text");
  Assert.equal(
    Services.locale.acceptLanguages,
    before,
    "sites are asked for the same languages"
  );
  Assert.equal(Services.prefs.getStringPref(WEBSITE_LANGUAGE), before);

  // A list the user chose is left alone.
  Services.prefs.setStringPref(WEBSITE_LANGUAGE, "fr");
  Assert.deepEqual(await SvalLanguages.setLanguage("en-US"), {
    restartNeeded: false,
  });
  Assert.equal(Services.locale.requestedLocale, "en-US");
  Assert.equal(packInUse(), null);
  await SvalLanguages.setLanguage("de");
  Assert.equal(Services.prefs.getStringPref(WEBSITE_LANGUAGE), "fr");
  Services.prefs.clearUserPref(WEBSITE_LANGUAGE);
});

add_task(async function a_pack_runs_only_in_its_release() {
  Assert.equal(packInUse(), RELEASE);

  // Another build of the same release keeps the pack.
  await startAnotherBuild();
  Assert.equal(packInUse(), RELEASE);
  Assert.ok(appText(), "what the pack lacks is still said");

  // The next release starts with no network and no pack of its own.
  await startAnotherBuild(NEXT);
  Assert.equal(packInUse(), null, "the pack's text is gone");
  Assert.equal(Services.locale.appLocaleAsBCP47, "en-US");
  Assert.ok(appText(), "Sval runs in English");
  Assert.ok(!Services.locale.availableLocales.includes("de"));
  Assert.ok((await germanPack()).appDisabled, "the old pack is off");

  // Once running, Sval fetches its own release's pack for the next start.
  SvalLanguages.start();
  Assert.ok(!SvalLanguages.restartNeeded);
  await publish(NEXT, { de: await makePack({ release: NEXT }) });
  await within(SvalLanguages.ensureCurrent(), 10_000, "the pack to be staged");
  Assert.ok(SvalLanguages.restartNeeded, "a restart would bring German");
  Assert.equal(packInUse(), null, "the UI stays in one language until then");

  await startAnotherBuild();
  Assert.equal(packInUse(), NEXT);
});

add_task(async function a_pack_whose_file_changed_is_turned_off() {
  const addon = await germanPack();
  Assert.ok(addon.isActive);
  const other = await makePack({ release: "swapped in" });
  const installed = addon
    .getResourceURI()
    .QueryInterface(Ci.nsIJARURI)
    .JARFile.QueryInterface(Ci.nsIFileURL).file;

  await quit();
  const { lastModifiedTime } = installed;
  await IOUtils.write(installed.path, other.bytes);
  installed.lastModifiedTime = lastModifiedTime;
  await AddonTestUtils.promiseStartupManager();

  // What Gecko does once a day for every add-on's signature.
  await within(
    XPIExports.XPIDatabase.verifySignatures(),
    10_000,
    "the signature check"
  );
  Assert.ok((await germanPack()).appDisabled, "the pack is off");
  Assert.ok(!Services.locale.availableLocales.includes("de"));

  await (await germanPack()).uninstall();
  Services.locale.requestedLocales = ["en-US"];
});
