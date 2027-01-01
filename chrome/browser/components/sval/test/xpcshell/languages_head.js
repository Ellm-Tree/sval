/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * What the language pack test files share: a release's packs and its signed
 * list, served from the harness's own server, and a signing key of the
 * test's, since no test holds the key that signs Sval's updates.
 *
 * The test files that use this name it in an `import-globals-from` comment.
 */

const { AddonTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/AddonTestUtils.sys.mjs"
);
const { AddonManager } = ChromeUtils.importESModule(
  "resource://gre/modules/AddonManager.sys.mjs"
);
const { SvalLanguages, SvalLanguageError } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLanguages.sys.mjs"
);
const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);

/** The release the tests have Sval take itself for. */
const RELEASE = "9.9.9-rc.1";
const BASE = "http://packs.example/langpacks";
const ID = "langpack-de@sval.app";

AddonTestUtils.init(this);
// An unsigned pack reads as unsigned: the harness's stand-in for the
// certificate check would call every add-on signed.
AddonTestUtils.useRealCertChecks = true;
AddonTestUtils.createAppInfo(
  "xpcshell@tests.mozilla.org",
  "XPCShell",
  "1",
  "1"
);

const server = AddonTestUtils.createHttpServer({ hosts: ["packs.example"] });

/** The requests the server has had, as paths. */
const requests = [];

/**
 * @param {string} path
 * @param {Uint8Array} bytes What the server answers a request for `path`
 *   with.
 */
function serve(path, bytes) {
  server.registerPathHandler(path, (request, response) => {
    requests.push(request.path);
    response.setStatusLine(request.httpVersion, 200, "OK");
    response.setHeader("Content-Type", "application/octet-stream");
    const out = Cc["@mozilla.org/binaryoutputstream;1"].createInstance(
      Ci.nsIBinaryOutputStream
    );
    out.setOutputStream(response.bodyOutputStream);
    out.writeByteArray(bytes);
  });
}

/**
 * A language pack as `scripts/build-langpack.py` lays one out, with one
 * message.
 *
 * @param {object} [options]
 * @param {string} [options.locale]
 * @param {string} [options.id]
 * @param {string} [options.release] The release the pack is built for,
 *   which its one message says.
 * @param {string} [options.version] The add-on's version.
 * @returns {Promise<{file: nsIFile, bytes: Uint8Array, sha256: string}>}
 */
async function makePack({
  locale = "de",
  id = `langpack-${locale}@sval.app`,
  release = RELEASE,
  version = "1.0",
} = {}) {
  const file = AddonTestUtils.createTempXPIFile({
    [`browser/localization/${locale}/sval/test.ftl`]: `built-for = ${release}\n`,
    // A reader of Sval's text reads the brand's file with its own, and a
    // language that lacks either file gives it no text at all.
    [`browser/localization/${locale}/branding/brand.ftl`]:
      "-brand-short-name = Sval\n",
    "manifest.json": {
      manifest_version: 2,
      name: `Language: ${locale}`,
      version,
      langpack_id: locale,
      browser_specific_settings: {
        gecko: { id, strict_min_version: "1", strict_max_version: "1.*" },
      },
      sources: { browser: { base_path: "browser/" } },
      languages: { [locale]: { chrome_resources: {}, version: release } },
    },
  });
  return {
    file,
    bytes: await IOUtils.read(file.path),
    sha256: await IOUtils.computeHexDigest(file.path, "sha256"),
  };
}

/** How a release signs its list. A real key is longer. */
const SIGNING = {
  name: "RSASSA-PKCS1-v1_5",
  modulusLength: 2048,
  publicExponent: new Uint8Array([1, 0, 1]),
  hash: "SHA-384",
};

let keys;

/**
 * @param {CryptoKeyPair} pair
 * @returns {Promise<Uint8Array>} The pair's public key, as Sval takes one.
 */
const publicKeyOf = async pair =>
  new Uint8Array(await crypto.subtle.exportKey("spki", pair.publicKey));

/**
 * Has Sval take itself for `release`, fetch from the harness's server and
 * trust the test's key.
 *
 * @param {string} [release]
 */
async function useTestSource(release = RELEASE) {
  keys ??= await crypto.subtle.generateKey(SIGNING, true, ["sign", "verify"]);
  SvalLanguages.setSourceForTests({
    base: BASE,
    keys: [await publicKeyOf(keys)],
    release,
  });
}

/**
 * Publishes a release: its packs, its list and the list's signature.
 *
 * @param {string} release
 * @param {Record<string, {bytes: Uint8Array, sha256: string}>} packs By
 *   language.
 * @param {object} [options]
 * @param {(list: object) => void} [options.edit] Changes the list before it
 *   is signed.
 * @param {(bytes: Uint8Array) => void} [options.afterSigning] Changes the
 *   list's bytes once they are signed.
 * @param {(signature: Uint8Array) => void} [options.signature] Changes the
 *   signature.
 * @param {string} [options.text] The list's text, in place of the JSON.
 */
async function publish(release, packs, options = {}) {
  const list = {
    version: release,
    packs: Object.entries(packs).map(([locale, pack]) => ({
      locale,
      file: `${locale}.xpi`,
      sha256: pack.sha256,
      size: pack.bytes.length,
    })),
  };
  options.edit?.(list);
  const bytes = new TextEncoder().encode(options.text ?? JSON.stringify(list));
  const signature = new Uint8Array(
    await crypto.subtle.sign(SIGNING.name, keys.privateKey, bytes)
  );
  options.afterSigning?.(bytes);
  options.signature?.(signature);
  // Sval asks for a release's list once, since a real release's never
  // changes, so a list published again is one it has yet to read.
  SvalLanguages.setSourceForTests({});
  serve(`/langpacks/${release}/packs.json`, bytes);
  serve(`/langpacks/${release}/packs.json.sig`, signature);
  for (const [locale, pack] of Object.entries(packs)) {
    serve(`/langpacks/${release}/${locale}.xpi`, pack.bytes);
  }
}

/**
 * @param {Promise} promise An install that fails.
 * @returns {Promise<string>} Why, as `SvalLanguageError` gives it.
 */
async function reasonOf(promise) {
  const error = await within(
    promise.then(
      () => null,
      e => e
    ),
    10_000,
    "the install to fail"
  );
  Assert.ok(error instanceof SvalLanguageError, `it failed: ${error}`);
  return error.reason;
}

/** @returns {Promise<?object>} Sval's German pack, when one is installed. */
const germanPack = () => AddonManager.getAddonByID(ID);

/**
 * @returns {string} A message of Sval's own, which the app's English holds
 *   and every pack falls back to.
 */
const appText = () =>
  new Localization(["sval/common.ftl"], true).formatValueSync(
    "keys-name-space"
  );

/**
 * @returns {?string} The release that the pack Sval runs in says it was
 *   built for, or null while Sval runs in English.
 */
function packInUse() {
  try {
    return new Localization(["sval/test.ftl"], true).formatValueSync(
      "built-for"
    );
  } catch {
    // English has no such message, and in automation a missing one throws
    // (`MaybeReportErrorsToGecko`). A registry with no sources throws the
    // same way, so English has to format for this to be English.
    appText();
    return null;
  }
}

/**
 * Ends this run of Sval as a quit does. `promiseShutdownManager` clears
 * every source of the registry, the app's own with the packs'. A process
 * starts with one source per `l10n-registry` category entry, for the
 * packaged locales (`L10N_REGISTRY` in l10nregistry-ffi's `registry.rs`), so
 * the next start here gets the same.
 */
async function quit() {
  await AddonTestUtils.promiseShutdownManager();
  L10nRegistry.getInstance().registerSources(
    Array.from(
      Services.catMan.enumerateCategory("l10n-registry"),
      ({ entry, value }) =>
        new L10nFileSource(entry, "app", Services.locale.packagedLocales, value)
    )
  );
}

/**
 * Starts Sval again as another build, as after an update or a restart.
 *
 * @param {string} [release] The release the new build is.
 */
async function startAnotherBuild(release) {
  await quit();
  if (release) {
    await useTestSource(release);
  }
  AddonTestUtils.appInfo.appBuildID = String(
    Number(AddonTestUtils.appInfo.appBuildID) + 1
  );
  await AddonTestUtils.promiseStartupManager();
}
