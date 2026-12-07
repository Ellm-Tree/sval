/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * On macOS and Linux, an extension finds a desktop app whose manifest is
 * only in the Mozilla folders Firefox reads, and a manifest in Sval's own
 * folder wins over one of the same name there
 * (patches/native-messaging-mozilla-folders.patch).
 */

const { AppConstants } = ChromeUtils.importESModule(
  "resource://gre/modules/AppConstants.sys.mjs"
);
const { NativeManifests } = ChromeUtils.importESModule(
  "resource://gre/modules/NativeManifests.sys.mjs"
);
const { Schemas } = ChromeUtils.importESModule(
  "resource://gre/modules/Schemas.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

const MAC = AppConstants.platform == "macosx";
const ID = "native-mozilla@tests.sval.app";
const APPLE_NAME = "com.apple.passwordmanager";
const APPLES = `/Library/Application Support/Mozilla/NativeMessagingHosts/${APPLE_NAME}.json`;

function contextFor(id) {
  return {
    extension: { id },
    manifestVersion: 2,
    envType: "addon_parent",
    url: null,
    jsonStringify(...args) {
      return JSON.stringify(...args);
    },
    cloneScope: globalThis,
    logError() {},
    preprocessors: {},
    callOnClose: () => {},
    forgetOnClose: () => {},
  };
}

// The folder a type's manifests are in, under one of the folders searched.
function typeDir(parent, type) {
  const sub = {
    stdio: MAC ? "NativeMessagingHosts" : "native-messaging-hosts",
    storage: MAC ? "ManagedStorage" : "managed-storage",
  }[type];
  return PathUtils.join(parent, sub);
}

async function writeHost(parent, name) {
  const dir = typeDir(parent, "stdio");
  await IOUtils.makeDirectory(dir);
  const path = PathUtils.join(dir, `${name}.json`);
  await IOUtils.writeJSON(path, {
    name,
    description: "test host",
    path: "/usr/bin/true",
    type: "stdio",
    allowed_extensions: [ID],
  });
  return path;
}

let own;
let mozillas;

add_setup(async function () {
  // Loading the schemas reads the extension startup cache in the profile
  // (StartupCache in ExtensionParent.sys.mjs).
  do_get_profile();
  await Schemas.load("chrome://extensions/content/schemas/manifest.json");

  // Sval's own folders are empty ones, so nothing this machine's user
  // installed answers a lookup.
  own = await makeTempDir("sval-native-own");
  const ownDir = await IOUtils.getDirectory(own);
  const provider = {
    getFile(property) {
      return property == "XREUserNativeManifests" ||
        property == "XRESysNativeManifests"
        ? ownDir.clone()
        : null;
    },
  };
  Services.dirsvc.registerProvider(provider);
  registerCleanupFunction(() => Services.dirsvc.unregisterProvider(provider));

  // The user's Mozilla folder is under a home folder of the test's own, so
  // the lookups leave the real one alone.
  const home = await makeTempDir("sval-native-home");
  const realHome = Services.dirsvc.get("Home", Ci.nsIFile);
  Services.dirsvc.undefine("Home");
  Services.dirsvc.set("Home", await IOUtils.getDirectory(home));
  registerCleanupFunction(() => {
    Services.dirsvc.undefine("Home");
    Services.dirsvc.set("Home", realHome);
  });
  mozillas = MAC
    ? PathUtils.join(home, "Library", "Application Support", "Mozilla")
    : PathUtils.join(home, ".mozilla");
});

add_task(async function a_manifest_only_in_mozillas_folder_is_found() {
  const name = "sval_mozillas_only";
  const path = await writeHost(mozillas, name);
  const found = await NativeManifests.lookupManifest(
    "stdio",
    name,
    contextFor(ID)
  );
  Assert.equal(found?.path, path, "the host in Mozilla's folder is found");

  const storage = PathUtils.join(typeDir(mozillas, "storage"), `${ID}.json`);
  await IOUtils.makeDirectory(PathUtils.parent(storage));
  await IOUtils.writeJSON(storage, {
    name: ID,
    description: "test storage",
    type: "storage",
    data: { set: true },
  });
  const managed = await NativeManifests.lookupManifest(
    "storage",
    ID,
    contextFor(ID)
  );
  Assert.equal(managed?.path, storage, "and so is managed storage there");
  Assert.deepEqual(
    managed?.manifest.data,
    { set: true },
    "with the data it holds"
  );
});

add_task(async function svals_own_manifest_wins() {
  const name = "sval_in_both";
  await writeHost(mozillas, name);
  const ownPath = await writeHost(own, name);
  Assert.equal(
    (await NativeManifests.lookupManifest("stdio", name, contextFor(ID)))?.path,
    ownPath,
    "the host in Sval's own folder is found first"
  );
});

add_task(
  { skip_if: () => !MAC },
  async function apples_manifest_is_found_in_the_system_folder() {
    // macOS has shipped the file since 14. An older system has none, and
    // then the lookup finds nothing.
    const apples = (await IOUtils.exists(APPLES))
      ? await IOUtils.readJSON(APPLES)
      : null;
    const id = apples?.allowed_extensions[0] ?? ID;
    const found = await NativeManifests.lookupManifest(
      "stdio",
      APPLE_NAME,
      contextFor(id)
    );
    Assert.equal(
      found?.path ?? null,
      apples ? APPLES : null,
      "Apple's manifest is read from the system Mozilla folder"
    );
    Assert.equal(
      found?.manifest.path ?? null,
      apples?.path ?? null,
      "and it names the helper Apple's file names"
    );
  }
);
