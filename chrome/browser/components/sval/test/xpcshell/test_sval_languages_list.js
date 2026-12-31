/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from languages_head.js */

/**
 * A release's list of language packs counts only when a key that signs
 * Sval's updates signed the bytes Sval fetched, and it names that release. Sval installs a
 * pack only from such a list, and only the file the list names (translation
 * spec §4).
 */

let pack;

/** @returns {number} How many times a pack has been asked for. */
const packRequests = () => requests.filter(p => p.endsWith(".xpi")).length;

add_setup(async function () {
  Assert.ok(
    Services.prefs.getBoolPref("extensions.langpacks.signatures.required"),
    "Gecko asks for a signature on a language pack"
  );
  await AddonTestUtils.promiseStartupManager();
  pack = await makePack();
});

add_task(async function english_fetches_nothing() {
  await useTestSource();
  await publish(RELEASE, { de: pack });
  SvalLanguages.start();
  await SvalLanguages.ensureCurrent();
  Assert.deepEqual(requests, [], "Sval in English asks the host for nothing");
  Assert.ok(!SvalLanguages.restartNeeded);
});

add_task(async function only_the_update_keys_sign_a_list() {
  await useTestSource();
  await publish(RELEASE, { de: pack });
  // The server and the release are the test's, and the keys are the build's:
  // those of the certificates its updater trusts.
  SvalLanguages.setSourceForTests();
  SvalLanguages.setSourceForTests({ base: BASE, release: RELEASE });
  Assert.equal(await reasonOf(SvalLanguages.install("de")), "list");
  Assert.equal(packRequests(), 0, "no pack was fetched");
  Assert.equal(await germanPack(), null);
});

add_task(async function a_changed_list_is_refused() {
  await useTestSource();
  const refused = {
    "a byte of the list changed": { afterSigning: bytes => (bytes[12] ^= 1) },
    "a byte of the signature changed": { signature: s => (s[5] ^= 1) },
    "a signature of zeroes": { signature: s => s.fill(0) },
    "another release's list": { edit: list => (list.version = "9.9.8") },
    "text that is no list": { text: "not json" },
    "a pack outside the release's directory": {
      edit: list => (list.packs[0].file = "../other/de.xpi"),
    },
    "a hash of the wrong length": {
      edit: list => (list.packs[0].sha256 = "abcd"),
    },
  };
  for (const [what, options] of Object.entries(refused)) {
    await publish(RELEASE, { de: pack }, options);
    Assert.equal(await reasonOf(SvalLanguages.install("de")), "list", what);
  }
  Assert.equal(packRequests(), 0, "no pack was fetched");
  Assert.equal(await germanPack(), null);
});

add_task(async function a_missing_language_or_host_says_so() {
  await useTestSource();
  await publish(RELEASE, { de: pack });
  Assert.equal(await reasonOf(SvalLanguages.install("fr")), "unavailable");
  // Nothing is published for this release, so the server answers 404.
  await useTestSource("9.9.9-rc.2");
  Assert.equal(await reasonOf(SvalLanguages.install("de")), "offline");
});

add_task(async function a_pack_that_is_not_the_lists_file_is_refused() {
  await useTestSource();
  const other = await makePack({ release: "9.9.8" });
  await publish(RELEASE, { de: { ...other, sha256: pack.sha256 } });
  Assert.equal(await reasonOf(SvalLanguages.install("de")), "hash");
  Assert.equal(await germanPack(), null);
});

add_task(async function a_signed_list_installs_its_pack() {
  await useTestSource();
  await publish(RELEASE, { de: pack });
  // Either of two keys may have signed it, as with an update.
  const other = await crypto.subtle.generateKey(SIGNING, true, [
    "sign",
    "verify",
  ]);
  SvalLanguages.setSourceForTests({
    keys: [await publicKeyOf(other), await publicKeyOf(keys)],
  });
  await within(SvalLanguages.install("de"), 10_000, "the install");
  const addon = await germanPack();
  Assert.ok(addon.isActive, "the pack is on");
  Assert.ok(
    Services.locale.availableLocales.includes("de"),
    "Sval has German to run in"
  );
  Assert.ok(
    !(addon.permissions & AddonManager.PERM_CAN_UPGRADE),
    "no update check asks a server about the pack"
  );
  await addon.uninstall();
});
