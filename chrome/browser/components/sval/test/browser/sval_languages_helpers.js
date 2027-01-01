/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the files about choosing Sval's language share: a release with one
 * language pack, German, and its signed list, served from a server of the
 * test's own on this machine, and a signing key of the test's, since no
 * test holds the key that signs Sval's updates. Each file loads this with
 * `loadSubScript` into its own scope.
 */

/* exported SvalLanguages, GERMAN, GERMAN_CONTINUE, GERMAN_LANGUAGE, WEBSITE_LANGUAGE, languageRelease, germanPack */

const { SvalLanguages } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLanguages.sys.mjs"
);
const { HttpServer } = ChromeUtils.importESModule(
  "resource://testing-common/httpd.sys.mjs"
);

const GERMAN = "de";
const GERMAN_ID = "langpack-de@sval.app";
/** What the pack calls first run's Continue: the test's own word. */
const GERMAN_CONTINUE = "Weiter im Test";
/** What the pack calls the menu of Settings' language card. */
const GERMAN_LANGUAGE = "Sprache im Test";
const WEBSITE_LANGUAGE = "intl.accept_languages";

/** How a release signs its list. A real key is longer. */
const SIGNING = {
  name: "RSASSA-PKCS1-v1_5",
  modulusLength: 2048,
  publicExponent: new Uint8Array([1, 0, 1]),
  hash: "SHA-384",
};

/**
 * A German language pack as `scripts/build-langpack.py` lays one out, for
 * the Gecko this build is, with first run's messages and Settings', one of
 * each in the test's own words. It holds the brand's terms too: a `Localization` shows
 * nothing of a language that lacks one of its files.
 *
 * @returns {Promise<{bytes: Uint8Array, sha256: string}>}
 */
async function makeGermanPack() {
  const english = async file =>
    (await fetch(`resource:///localization/en-US/${file}`)).text();
  const brand = await english("branding/brand.ftl");
  // Every message of the file, as a release's pack has: in automation a
  // message a language lacks throws where a release falls back to English
  // (`MaybeReportErrorsToGecko`).
  const firstRun = (await english("sval/first-run.ftl")).replace(
    /^first-run-continue = .*$/m,
    `first-run-continue = ${GERMAN_CONTINUE}`
  );
  const settings = (await english("sval/settings.ftl")).replace(
    /^settings-language-preferred = .*$/m,
    `settings-language-preferred = ${GERMAN_LANGUAGE}`
  );
  const major = Services.appinfo.version.split(".")[0];
  const files = {
    "manifest.json": JSON.stringify({
      manifest_version: 2,
      name: "Language: de",
      version: "1.0",
      langpack_id: GERMAN,
      browser_specific_settings: {
        gecko: {
          id: GERMAN_ID,
          strict_min_version: `${major}.0`,
          strict_max_version: `${major}.*`,
        },
      },
      sources: { browser: { base_path: "browser/" } },
      languages: { [GERMAN]: { chrome_resources: {}, version: "1" } },
    }),
    "browser/localization/de/branding/brand.ftl": brand,
    "browser/localization/de/sval/first-run.ftl": firstRun,
    "browser/localization/de/sval/settings.ftl": settings,
  };
  const path = tempPath("sval-langpack-", ".xpi");
  const zip = Cc["@mozilla.org/zipwriter;1"].createInstance(Ci.nsIZipWriter);
  // Write-only, create, truncate.
  zip.open(await IOUtils.getFile(path), 0x02 | 0x08 | 0x20);
  for (const [name, text] of Object.entries(files)) {
    const stream = Cc["@mozilla.org/io/string-input-stream;1"].createInstance(
      Ci.nsIStringInputStream
    );
    stream.setUTF8Data(text);
    zip.addEntryStream(
      name,
      Date.now() * 1000,
      Ci.nsIZipWriter.COMPRESSION_NONE,
      stream,
      false
    );
  }
  zip.close();
  return {
    bytes: await IOUtils.read(path),
    sha256: await IOUtils.computeHexDigest(path, "sha256"),
  };
}

/** @returns {Promise<?object>} Sval's German pack, when one is installed. */
const germanPack = () => AddonManager.getAddonByID(GERMAN_ID);

/**
 * Starts a release of the test's own and has Sval take it for the running
 * one's: a server on this machine that Sval fetches the list and the packs
 * from, and the test's key as the one a list is signed with. When the task
 * ends, Sval is in English again with no pack, and asks no host.
 *
 * Nothing is published until the task says so, and a file not published is
 * one the host does not have.
 *
 * @returns {Promise<{publish: Function, withhold: Function,
 *   hold: Function}>} `publish({ packs })` publishes the list, naming the
 *   German pack unless `packs` is false, and the pack. `withhold(name)`
 *   takes a published file away again. `hold()` has the pack's download
 *   stop halfway, and returns the function that lets it finish.
 */
async function languageRelease() {
  const release = Services.appinfo.version;
  const keys = await crypto.subtle.generateKey(SIGNING, true, [
    "sign",
    "verify",
  ]);
  const served = new Map();
  let held = null;
  const server = new HttpServer();
  server.registerPrefixHandler("/langpacks/", (request, response) => {
    const bytes = served.get(request.path.split("/").pop());
    if (!bytes) {
      response.setStatusLine(request.httpVersion, 404, "Not Found");
      return;
    }
    response.setStatusLine(request.httpVersion, 200, "OK");
    response.setHeader("Content-Type", "application/octet-stream");
    response.setHeader("Content-Length", String(bytes.length));
    const out = Cc["@mozilla.org/binaryoutputstream;1"].createInstance(
      Ci.nsIBinaryOutputStream
    );
    out.setOutputStream(response.bodyOutputStream);
    if (held && request.path.endsWith(".xpi")) {
      // Half now, and the rest once the task has seen the download.
      const half = Math.floor(bytes.length / 2);
      response.processAsync();
      out.writeByteArray(bytes.slice(0, half));
      held.then(() => {
        out.writeByteArray(bytes.slice(half));
        response.finish();
      });
      return;
    }
    out.writeByteArray(bytes);
  });
  server.start(-1);

  const before = Services.locale.requestedLocales;
  const pinned = Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE);
  atTaskEnd(async () => {
    Services.prefs.clearUserPref("intl.locale.requested");
    Assert.deepEqual(
      Services.locale.requestedLocales,
      before,
      "Sval is back in the language the task began in"
    );
    if (!pinned) {
      Services.prefs.clearUserPref(WEBSITE_LANGUAGE);
    }
    await within(
      Promise.resolve((await germanPack())?.uninstall()),
      10_000,
      "the pack's removal"
    );
    SvalLanguages.setSourceForTests();
    await within(
      new Promise(resolve => server.stop(resolve)),
      10_000,
      "the server stopping"
    );
  });
  SvalLanguages.setSourceForTests({
    // eslint-disable-next-line sdl/no-insecure-url
    base: `http://127.0.0.1:${server.identity.primaryPort}/langpacks`,
    keys: [
      new Uint8Array(await crypto.subtle.exportKey("spki", keys.publicKey)),
    ],
    release,
  });

  const pack = await makeGermanPack();
  return {
    async publish({ packs = true } = {}) {
      const list = new TextEncoder().encode(
        JSON.stringify({
          version: release,
          packs: packs
            ? [
                {
                  locale: GERMAN,
                  file: "de.xpi",
                  sha256: pack.sha256,
                  size: pack.bytes.length,
                },
              ]
            : [],
        })
      );
      // Sval asks for a release's list once, since a real release's never
      // changes, so a list published again is one it has yet to read.
      SvalLanguages.setSourceForTests({});
      served.set("packs.json", list);
      served.set(
        "packs.json.sig",
        new Uint8Array(
          await crypto.subtle.sign(SIGNING.name, keys.privateKey, list)
        )
      );
      served.set("de.xpi", pack.bytes);
    },
    withhold(name) {
      served.delete(name);
    },
    hold() {
      let letGo;
      held = new Promise(resolve => {
        letGo = resolve;
      });
      return () => {
        letGo();
        held = null;
      };
    },
  };
}
