/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's language packs: the release's signed list of them, installing one,
 * and keeping the installed one the running release's (translation spec §4
 * to §6).
 *
 * A pack is Gecko's language pack add-on, which Mozilla has not signed. The
 * add-on manager asks this module about such a pack wherever it would ask
 * for Mozilla's signature (`packMark`, `checkedMark`, `runsMark`), and the
 * answer rests on one thing: the pack's SHA-256 is in a list that the key
 * for Sval's updates signed and that this module fetched and verified. The
 * answer is kept on the add-on as its mark, `{ release, sha256 }`, in the
 * add-on database, and a pack runs only in the release its mark names.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
});

const WEBSITE_LANGUAGE_PREF = "intl.accept_languages";

/**
 * The certificates a release's updater is built with
 * (`toolkit/mozapps/update/updater/moz.build`), packaged from the same
 * files. A list counts when either one's key signed it, as an update does:
 * whoever holds such a key can replace all of Sval, so a key of the list's
 * own would be one more secret and no more trust.
 */
const UPDATE_CERTIFICATES = [
  "chrome://browser/content/sval/update-primary.der",
  "chrome://browser/content/sval/update-secondary.der",
];

/** How a list is signed: `openssl dgst -sha384 -sign`. */
const SIGNATURE = { name: "RSASSA-PKCS1-v1_5", hash: "SHA-384" };

/**
 * Where the lists and packs are, the public keys a list may be signed with
 * (each a SubjectPublicKeyInfo, or null for the update certificates'), and
 * the release this build is, as a list and a pack's mark name it.
 */
const SOURCE = {
  base: "https://download.sval.app/langpacks",
  keys: null,
  release: AppConstants.MOZ_APP_VERSION_DISPLAY,
};

/**
 * In automation there is no host until a test names its own: the harness
 * forbids every host but its own server, and Sval asks for the list as it
 * starts on a new profile.
 */
const startingSource = () => ({
  ...SOURCE,
  base: Cu.isInAutomation ? null : SOURCE.base,
});
const source = startingSource();

/**
 * Each pack this module has asked the add-on manager to install since Sval
 * started, as its SHA-256 from a verified list and the release of that list.
 *
 * @type {Map<string, string>}
 */
const asked = new Map();

/**
 * Each release's list since Sval started, once verified. A release's files
 * are never replaced, so the host is asked for a list once.
 *
 * @type {Map<string, Map<string, {file: string, sha256: string}>>}
 */
const lists = new Map();

/**
 * @param {string} locale
 * @returns {boolean} Whether Sval can run in the language now: it ships in
 *   the app, or its pack is on.
 */
const inPlace = locale =>
  Services.locale.packagedLocales.includes(locale) ||
  Services.locale.availableLocales.includes(locale);

/** Why a list or a pack could not be had. */
export class SvalLanguageError extends Error {
  /**
   * @param {"offline"|"list"|"unavailable"|"hash"|"refused"} reason
   *   `offline`: the host could not be reached or did not have the file.
   *   `list`: the list failed its signature, is for another release or is
   *   malformed. `unavailable`: the release has no pack for the language.
   *   `hash`: the pack is not the file the list names. `refused`: the add-on
   *   manager would not install the pack.
   */
  constructor(reason) {
    super(`language pack: ${reason}`);
    this.name = "SvalLanguageError";
    this.reason = reason;
  }
}

/**
 * @param {string} url
 * @returns {Promise<Uint8Array>} The file's bytes.
 */
async function bytesAt(url) {
  let response;
  try {
    response = await fetch(url, { credentials: "omit", cache: "no-store" });
  } catch {
    throw new SvalLanguageError("offline");
  }
  if (!response.ok) {
    throw new SvalLanguageError("offline");
  }
  return new Uint8Array(await response.arrayBuffer());
}

/**
 * @returns {Promise<Uint8Array[]>} The public keys a list may be signed
 *   with, each a SubjectPublicKeyInfo.
 */
async function listKeys() {
  if (source.keys) {
    return source.keys;
  }
  const certificates = Cc["@mozilla.org/security/x509certdb;1"].getService(
    Ci.nsIX509CertDB
  );
  return Promise.all(
    UPDATE_CERTIFICATES.map(async url => {
      const der = Array.from(await bytesAt(url));
      return new Uint8Array(
        certificates.constructX509(der).subjectPublicKeyInfo
      );
    })
  );
}

/**
 * A release's list of packs, once its signature has been checked over the
 * exact bytes fetched. Nothing of the list is read before that.
 *
 * @param {string} release
 * @returns {Promise<Map<string, {file: string, sha256: string}>>} The
 *   release's packs by language.
 */
async function verifiedList(release) {
  if (lists.has(release)) {
    return lists.get(release);
  }
  if (!source.base) {
    throw new SvalLanguageError("offline");
  }
  const at = `${source.base}/${encodeURIComponent(release)}/packs.json`;
  const [bytes, signature] = await Promise.all([
    bytesAt(at),
    bytesAt(`${at}.sig`),
  ]);
  let signed = false;
  for (const spki of await listKeys()) {
    try {
      const key = await crypto.subtle.importKey(
        "spki",
        spki,
        SIGNATURE,
        false,
        ["verify"]
      );
      signed ||= await crypto.subtle.verify(SIGNATURE, key, signature, bytes);
    } catch {
      // A key that is no RSA key throws: it has signed nothing.
    }
  }
  if (!signed) {
    throw new SvalLanguageError("list");
  }
  const packs = new Map();
  try {
    const list = JSON.parse(
      new TextDecoder("utf-8", { fatal: true }).decode(bytes)
    );
    if (list.version !== release) {
      throw new Error("another release's list");
    }
    for (const { locale, file, sha256 } of list.packs) {
      if (
        !/^[A-Za-z]{2,3}(-[A-Za-z0-9]+)*$/.test(locale) ||
        // One file beside the list: a name with a slash would leave it.
        !/^[A-Za-z0-9][A-Za-z0-9.-]*\.xpi$/.test(file) ||
        !/^[0-9a-f]{64}$/.test(sha256) ||
        packs.has(locale)
      ) {
        throw new Error("malformed entry");
      }
      packs.set(locale, { file, sha256 });
    }
  } catch {
    throw new SvalLanguageError("list");
  }
  lists.set(release, packs);
  return packs;
}

/**
 * The install of one language's pack from a release's verified list. The
 * add-on manager checks the download against the list's hash before it
 * reads the pack (`DownloadAddonInstall.onStopRequest`).
 *
 * @param {string} release
 * @param {string} locale
 * @returns {Promise<AddonInstall>}
 */
async function installFor(release, locale) {
  const pack = release && (await verifiedList(release)).get(locale);
  if (!pack) {
    throw new SvalLanguageError("unavailable");
  }
  asked.set(pack.sha256, release);
  await lazy.AddonManager.readyPromise;
  return lazy.AddonManager.getInstallForURL(
    `${source.base}/${encodeURIComponent(release)}/${pack.file}`,
    { hash: `sha256:${pack.sha256}` }
  );
}

/**
 * @param {AddonInstall} install An install that failed.
 * @returns {SvalLanguageError} Why.
 */
function failureOf(install) {
  switch (install.error) {
    case lazy.AddonManager.ERROR_NETWORK_FAILURE:
      return new SvalLanguageError("offline");
    case lazy.AddonManager.ERROR_INCORRECT_HASH:
      return new SvalLanguageError("hash");
  }
  SvalLog.warn(`the add-on manager refused a language pack: ${install.error}`);
  return new SvalLanguageError("refused");
}

/**
 * @param {nsIFile} file
 * @returns {string} The file's SHA-256, in hex.
 */
function sha256Of(file) {
  const hash = Cc["@mozilla.org/security/hash;1"].createInstance(
    Ci.nsICryptoHash
  );
  hash.init(Ci.nsICryptoHash.SHA256);
  const stream = Cc["@mozilla.org/network/file-input-stream;1"].createInstance(
    Ci.nsIFileInputStream
  );
  stream.init(file, -1, 0, 0);
  // Closed here, since reading the file's own length never reaches the end
  // that would close it, and Windows won't move a file that is open: the
  // add-on manager moves a staged pack once this has hashed it.
  try {
    hash.updateFromStream(stream, file.fileSize);
  } finally {
    stream.close();
  }
  return Array.from(hash.finish(false), byte =>
    byte.charCodeAt(0).toString(16).padStart(2, "0")
  ).join("");
}

export const SvalLanguages = {
  /**
   * Fetches the running release's pack when the user's language has none.
   * Called once, as Sval starts.
   */
  start() {
    this.ensureCurrent().catch(error => {
      SvalLog.warn(
        `no language pack for this release: ${error.reason ?? SvalLog.errorName(error)}`
      );
    });
  },

  /**
   * The languages Sval can run in, each with its name in that language:
   * the ones in the app, then the ones the running release has a pack for,
   * by name.
   *
   * @returns {Promise<Array<{code: string, name: string}>>}
   * @throws {SvalLanguageError} The release's list could not be had.
   */
  async languages() {
    const packaged = Services.locale.packagedLocales;
    const packs = await verifiedList(source.release);
    const named = locales =>
      locales.map(code => ({ code, name: this.nameOf(code) }));
    const collator = new Services.intl.Collator(undefined, { usage: "sort" });
    return [
      ...named(packaged),
      ...named(
        [...packs.keys()].filter(locale => !packaged.includes(locale))
      ).sort((a, b) => collator.compare(a.name, b.name)),
    ];
  },

  /**
   * @param {string} locale
   * @returns {string} The language's name in that language.
   */
  nameOf(locale) {
    return Services.intl.getLocaleDisplayNames(undefined, [locale], {
      preferNative: true,
    })[0];
  },

  /**
   * The language of `languages` that a person whose system is set to
   * `systemLocales` reads: the first of theirs Sval has, in any region's
   * form (`de-AT` reads `de`), or the app's own.
   *
   * @param {string[]} systemLocales `mozIOSPreferences.systemLocales`.
   * @param {string[]} languages
   * @returns {string}
   */
  matching(systemLocales, languages) {
    return Services.locale.negotiateLanguages(
      systemLocales,
      languages,
      Services.locale.defaultLocale,
      Services.locale.langNegStrategyLookup
    )[0];
  },

  /**
   * Installs the running release's pack for a language. No prompt shows.
   *
   * @param {string} locale
   * @param {(got: number, of: number) => void} [onProgress] Called as the
   *   pack downloads, with the bytes so far and the pack's size, which is
   *   -1 while the host has not said.
   * @throws {SvalLanguageError}
   */
  async install(locale, onProgress) {
    const install = await installFor(source.release, locale);
    if (onProgress) {
      install.addListener({
        onDownloadProgress: () =>
          onProgress(install.progress, install.maxProgress),
      });
    }
    try {
      await install.install();
    } catch {
      throw failureOf(install);
    }
  },

  /**
   * Installs the running release's pack for the user's language when Sval
   * runs in another one: the pack a release leaves behind is for that
   * release, and never runs in this one. The user's language is already the
   * one asked for, so Sval changes to it as the pack starts
   * (`LocaleService::SetAvailableLocales` negotiates again).
   *
   * @throws {SvalLanguageError}
   */
  async ensureCurrent() {
    const locale = Services.locale.requestedLocale;
    if (!locale || inPlace(locale)) {
      return;
    }
    await this.install(locale);
  },

  /**
   * Makes a language Sval's own, installing its pack first. The UI is in
   * the language once this resolves: an install ends after the pack has
   * started (`AddonInstall`'s `_startupPromise`), which registers its text
   * (`Langpack.startup`), and asking for a language whose text is
   * registered changes the app's language in the same turn
   * (`LocaleService::RequestedLocalesChanged`). Sites are asked
   * for the same languages as before: while Website language has no value
   * of its own, Gecko derives it from the app's language
   * (`LocaleService::GetAcceptLanguages`), so it is given the value in
   * effect, where Settings' Website language reads and writes it.
   *
   * @param {string} locale A language of the release's list, or `en-US`.
   * @param {object} [options]
   * @param {boolean} [options.sitesFollow] Leaves Website language without
   *   a value of its own, so sites are asked for `locale` first: first
   *   run's choice is the user's language for sites too.
   * @param {(got: number, of: number) => void} [options.onProgress] As
   *   {@link install}'s.
   * @throws {SvalLanguageError} Nothing has changed when it throws.
   */
  async setLanguage(locale, { sitesFollow = false, onProgress } = {}) {
    if (!inPlace(locale)) {
      await this.install(locale, onProgress);
    }
    if (
      !sitesFollow &&
      !Services.prefs.prefHasUserValue(WEBSITE_LANGUAGE_PREF)
    ) {
      Services.prefs.setStringPref(
        WEBSITE_LANGUAGE_PREF,
        Services.locale.acceptLanguages
      );
    }
    Services.locale.requestedLocales = [locale];
  },

  /**
   * For `AddonInstall.loadManifest`: the mark of a downloaded add-on that is
   * a pack this module asked for.
   *
   * @param {AddonInternal} addon The add-on as its manifest describes it.
   * @param {{algorithm: string, data: string}} fileHash The hash the
   *   add-on manager computed over the file.
   * @returns {?{release: string, sha256: string}}
   */
  packMark(addon, fileHash) {
    const release =
      fileHash?.algorithm === "sha256" ? asked.get(fileHash.data) : undefined;
    if (
      !release ||
      addon.type !== "locale" ||
      !addon.id.endsWith("@sval.app")
    ) {
      return null;
    }
    return { release, sha256: fileHash.data };
  },

  /**
   * For the places the add-on manager reads a pack's file again
   * (`XPIInstall.installStagedAddon`, `XPIDatabase.verifySignatures`): the
   * mark, while the file is still the one it was given for.
   *
   * @param {?{release: string, sha256: string}} mark
   * @param {nsIFile} file
   * @returns {?{release: string, sha256: string}}
   */
  checkedMark(mark, file) {
    if (!mark) {
      return null;
    }
    try {
      return sha256Of(file) === mark.sha256 ? mark : null;
    } catch {
      return null;
    }
  },

  /**
   * For `AddonInternal.isCorrectlySigned`: whether a marked pack runs in
   * this release. A pack of another release lacks the `.properties` keys
   * this one added, and a missing key throws.
   *
   * @param {{release: string}} mark
   * @returns {boolean}
   */
  runsMark(mark) {
    return mark.release === source.release;
  },

  /**
   * For `AppUpdate.stageLangpackUpdates`: the install that brings one of
   * Sval's packs to the release an update leads to.
   *
   * @param {AddonWrapper} addon An installed language pack.
   * @param {string} release The update's `displayVersion`.
   * @returns {Promise<AddonInstall>|undefined} Undefined for a pack that is
   *   not Sval's.
   */
  updateFor(addon, release) {
    const locale = /^langpack-(.+)@sval\.app$/.exec(addon.id)?.[1];
    return locale ? installFor(release, locale) : undefined;
  },

  /**
   * Points this module at a test's own server and signing key, or has it
   * take itself for another release.
   *
   * @param {{base?: string, keys?: Uint8Array[], release?: string}} [to]
   *   Nothing puts the build's own back. Either way, the lists read so far
   *   are forgotten.
   */
  setSourceForTests(to) {
    // Automation alone can reach this: a pref would let a profile, a policy
    // or an extension name its own key, and with it sign its own packs.
    if (!Cu.isInAutomation) {
      throw new Error("automation only");
    }
    Object.assign(source, to ?? startingSource());
    lists.clear();
  },
};
