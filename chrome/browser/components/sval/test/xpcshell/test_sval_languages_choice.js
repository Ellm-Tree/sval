/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from languages_head.js */

/**
 * What the two places a person chooses Sval's language ask of
 * `SvalLanguages` (translation spec §7): the release's languages by name,
 * the one a system's language selects, a download's progress, a choice
 * that Sval's text follows at once, and first run's choice, which is the
 * language sites are asked for too.
 */

const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);

const WEBSITE_LANGUAGE = "intl.accept_languages";

/** The text of the one message a test's pack holds, as Sval's UI reads it. */
const packText = textFrom("sval/test.ftl");

add_setup(async function () {
  await AddonTestUtils.promiseStartupManager();
});

add_task(async function the_harness_asks_no_host_until_a_test_names_one() {
  SvalLanguages.setSourceForTests();
  Assert.equal(await reasonOf(SvalLanguages.languages()), "offline");
  Assert.deepEqual(requests, [], "nothing was asked for");
});

add_task(async function the_languages_are_the_apps_then_the_releases() {
  await useTestSource();
  SvalLanguages.start();
  await publish(RELEASE, {
    fr: await makePack({ locale: "fr" }),
    de: await makePack(),
  });
  Assert.deepEqual(
    await SvalLanguages.languages(),
    ["en-US", "de", "fr"].map(code => ({
      code,
      name: SvalLanguages.nameOf(code),
    })),
    "English first, then the packs by name"
  );
  Assert.equal(SvalLanguages.nameOf("de"), "Deutsch", "in its own language");

  await publish(RELEASE, {});
  Assert.deepEqual(
    (await SvalLanguages.languages()).map(language => language.code),
    ["en-US"],
    "a release without packs has English"
  );
});

add_task(function a_systems_language_selects_its_language() {
  const languages = ["en-US", "de", "pt-BR", "zh-CN", "zh-TW"];
  for (const [system, expected] of [
    [["de-AT", "en-AT"], "de"],
    [["de"], "de"],
    [["pt-BR"], "pt-BR"],
    [["zh-TW", "en-US"], "zh-TW"],
    [["fi-FI", "de-DE"], "de"],
    [["en-GB"], "en-US"],
    [["fi-FI"], "en-US"],
    [[], "en-US"],
  ]) {
    Assert.equal(
      SvalLanguages.matching(system, languages),
      expected,
      `a system in ${system.join(", ") || "nothing"}`
    );
  }
});

add_task(async function first_runs_choice_is_the_language_for_sites_too() {
  await useTestSource();
  await publish(RELEASE, { de: await makePack() });
  Assert.ok(!Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE));
  // English has no such message. Asking makes the reader that a change of
  // language has to reach.
  Assert.throws(
    () => packText("built-for"),
    /\S/,
    "English lacks the pack's message"
  );
  const progress = [];
  await within(
    SvalLanguages.setLanguage("de", {
      sitesFollow: true,
      onProgress: (got, of) => progress.push([got, of]),
    }),
    10_000,
    "the language"
  );
  Assert.equal(Services.locale.appLocaleAsBCP47, "de", "Sval is in German");
  Assert.equal(
    packText("built-for"),
    RELEASE,
    "text read after the choice is the pack's"
  );
  Assert.equal(
    Services.locale.acceptLanguages.split(",")[0].trim(),
    "de",
    "sites are asked for German first"
  );
  Assert.ok(
    !Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE),
    "with no Website language of its own"
  );
  Assert.ok(progress.length, "the download said how far it was");
  const [got, of] = progress.at(-1);
  Assert.equal(got, of, "to its end");

  // The same choice in Settings leaves sites what they were asked for.
  await SvalLanguages.setLanguage("en-US", { sitesFollow: true });
  Assert.equal(Services.locale.appLocaleAsBCP47, "en-US");
  Assert.throws(
    () => packText("built-for"),
    /\S/,
    "text read after the choice is English"
  );
  const before = Services.locale.acceptLanguages;
  await SvalLanguages.setLanguage("de");
  Assert.equal(Services.locale.appLocaleAsBCP47, "de");
  Assert.equal(Services.locale.acceptLanguages, before);
  Assert.equal(Services.prefs.getStringPref(WEBSITE_LANGUAGE), before);

  Services.prefs.clearUserPref(WEBSITE_LANGUAGE);
  await SvalLanguages.setLanguage("en-US", { sitesFollow: true });
  await (await germanPack()).uninstall();
});

add_task(async function a_language_without_its_pack_arrives_with_the_pack() {
  await useTestSource();
  // As after an update that could stage no pack: German is the user's
  // language, and this release has no pack for it in place.
  Services.locale.requestedLocales = ["de"];
  Assert.equal(Services.locale.appLocaleAsBCP47, "en-US", "Sval is in English");

  await publish(RELEASE, { de: await makePack() });
  await within(SvalLanguages.ensureCurrent(), 10_000, "the pack's install");
  Assert.equal(Services.locale.appLocaleAsBCP47, "de", "Sval is in German");
  Assert.equal(packText("built-for"), RELEASE);
  Assert.ok(
    !Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE),
    "Website language is left as it was"
  );

  Services.locale.requestedLocales = ["en-US"];
  await (await germanPack()).uninstall();
});
