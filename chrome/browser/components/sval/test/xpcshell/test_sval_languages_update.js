/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from languages_head.js */

/**
 * An update stages the next release's pack for each of Sval's languages, from
 * that release's signed list, so the first start after the update is in the
 * user's language (translation spec §6).
 */

const NEXT = "9.9.9-rc.2";
const LATER = "9.9.9-rc.3";

add_setup(async function () {
  await AddonTestUtils.promiseStartupManager();
  await useTestSource();
  SvalLanguages.start();
  await publish(RELEASE, { de: await makePack() });
  await SvalLanguages.setLanguage("de");
  Assert.equal(packInUse(), RELEASE);
});

add_task(async function an_update_stages_the_next_releases_pack() {
  await publish(NEXT, {
    de: await makePack({ release: NEXT, version: "1.1" }),
  });
  // What `UpdateService` asks for an update whose `displayVersion` is NEXT.
  await within(
    AddonManager.stageLangpacksForAppUpdate("1", "1", NEXT),
    10_000,
    "the next release's pack to be staged"
  );
  Assert.equal(packInUse(), RELEASE, "this release keeps its own pack");

  await startAnotherBuild(NEXT);
  Assert.equal(packInUse(), NEXT, "the update starts in German");
  Assert.equal((await germanPack()).version, "1.1");
});

add_task(async function an_update_goes_ahead_without_a_pack() {
  // LATER publishes nothing, so there is no list to take a pack from.
  await within(
    AddonManager.stageLangpacksForAppUpdate("1", "1", LATER),
    10_000,
    "the update's wait for packs to end"
  );
  await startAnotherBuild(LATER);
  Assert.equal(packInUse(), null, "the update starts in English");

  await (await germanPack()).uninstall();
  Services.locale.requestedLocales = ["en-US"];
});
