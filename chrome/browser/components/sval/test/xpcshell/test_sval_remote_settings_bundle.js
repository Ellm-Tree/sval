/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// Remote Settings' startup bundle holds many collections in one file, and
// Sval keeps only those browser.sval.remoteSettings.collections lists (spec
// §10.9): the rest are never written to the profile.

const { RemoteSettings } = ChromeUtils.importESModule(
  "resource://services-settings/remote-settings.sys.mjs"
);
const { Database } = ChromeUtils.importESModule(
  "resource://services-settings/Database.sys.mjs"
);
const { HttpServer } = ChromeUtils.importESModule(
  "resource://testing-common/httpd.sys.mjs"
);
const { FileUtils } = ChromeUtils.importESModule(
  "resource://gre/modules/FileUtils.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

// Remote Settings keeps its records in the profile.
do_get_profile();

const LISTED = "sval-test-listed";
const GATED_ON = "sval-test-gated-on";
const GATED_OFF = "sval-test-gated-off";
const UNLISTED = "sval-test-unlisted";
const ALL = [LISTED, GATED_ON, GATED_OFF, UNLISTED];

const COLLECTIONS_PREF = "browser.sval.remoteSettings.collections";
const ON_PREF = "browser.sval.test.bundleGateOn";
const OFF_PREF = "browser.sval.test.bundleGateOff";

/**
 * A changeset as the bundle holds one.
 *
 * @param {string} id The collection's name.
 * @returns {object}
 */
function changesetOf(id) {
  return {
    timestamp: 1700000000000,
    metadata: { id, bucket: "main", signature: {} },
    changes: [{ id: `${id}-record`, last_modified: 1700000000000 }],
  };
}

add_task(async function the_bundle_imports_only_the_collections_sval_lists() {
  const dir = await makeTempDir("sval-remote-settings-bundle");
  await IOUtils.makeDirectory(PathUtils.join(dir, "bundles"));
  await IOUtils.writeUTF8(
    PathUtils.join(dir, "bundles", "startup.json.mozlz4"),
    JSON.stringify(ALL.map(changesetOf)),
    { compress: true }
  );

  const server = new HttpServer();
  server.start(-1);
  const port = server.identity.primaryPort;
  server.registerDirectory("/cdn/", new FileUtils.File(dir));
  server.registerPathHandler("/v1/", (request, response) => {
    response.setStatusLine(null, 200, "OK");
    response.setHeader("Content-Type", "application/json; charset=UTF-8");
    response.write(
      JSON.stringify({
        capabilities: {
          attachments: { base_url: `http://localhost:${port}/cdn/` },
        },
      })
    );
  });

  Services.prefs.setStringPref(
    "services.settings.server",
    `http://localhost:${port}/v1`
  );
  Services.prefs.setStringPref(
    COLLECTIONS_PREF,
    `${LISTED},${GATED_ON}@${ON_PREF},${GATED_OFF}@${OFF_PREF}`
  );
  Services.prefs.setBoolPref(ON_PREF, true);
  Services.prefs.setBoolPref(OFF_PREF, false);
  registerCleanupFunction(async () => {
    for (const pref of [
      "services.settings.server",
      COLLECTIONS_PREF,
      ON_PREF,
      OFF_PREF,
    ]) {
      Services.prefs.clearUserPref(pref);
    }
    server.stop(() => {});
    await Database.destroy();
  });

  // The fixture's signatures are no real ones, so nothing but the list
  // decides what is imported.
  for (const id of ALL) {
    RemoteSettings(id).verifySignature = false;
  }

  const pulled = await RemoteSettings.pullStartupBundle();
  Assert.deepEqual(
    pulled.sort(),
    [`main/${GATED_ON}`, `main/${LISTED}`],
    "the listed collection and the one whose feature is on were imported"
  );
  for (const id of [LISTED, GATED_ON]) {
    Assert.deepEqual(
      (await RemoteSettings(id).db.list()).map(record => record.id),
      [`${id}-record`],
      `${id} holds its record`
    );
  }
  for (const id of [GATED_OFF, UNLISTED]) {
    // A collection never imported has no timestamp, and its database
    // refuses to list it.
    Assert.equal(
      await RemoteSettings(id).db.getLastModified(),
      null,
      `nothing of ${id} is in the profile`
    );
  }
});
