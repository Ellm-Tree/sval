/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from pairing_head.js */

/**
 * Add a device and Enter code work with a folder in Dropbox or on an SMB
 * server, whose root is a URL that `PathUtils` refuses.
 *
 * Nothing reaches a server: each shared-folder request for the remote root
 * goes to a local folder through the real helper, so what is checked is
 * every path `SvalPairing` builds from a remote root and hands back.
 */

const { SvalSharedFolder } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs"
);
const { SvalRemoteFolder } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs"
);

/**
 * Sends every request for `remote` to `local`.
 *
 * @param {string} remote The remote root.
 * @param {string} local A local folder standing in for it.
 * @returns {Function} puts the real requests back.
 */
function serveRemoteFrom(remote, local) {
  const real = {};
  for (const name of ["writeFile", "readDir", "remove"]) {
    real[name] = SvalSharedFolder[name];
    SvalSharedFolder[name] = request => {
      Assert.equal(request.root, remote, `${name} asks the remote root`);
      return real[name].call(SvalSharedFolder, { ...request, root: local });
    };
  }
  return () => Object.assign(SvalSharedFolder, real);
}

async function pairsThrough(remote) {
  const local = await freshRoot();
  const restore = serveRemoteFrom(remote, local);
  try {
    await pairsIn(remote);
  } finally {
    restore();
  }
}

async function pairsIn(remote) {
  const key = crypto.getRandomValues(new Uint8Array(32));

  const offer = await SvalPairing.offer(remote, key, Date.now());
  Assert.ok(
    SvalRemoteFolder.isRemoteRoot(offer.path),
    "the offer's path is in the remote folder"
  );
  Assert.strictEqual(
    await SvalPairing.stillOffered(offer.path),
    true,
    "the offering device finds its offer"
  );

  const claimed = await SvalPairing.claim(remote, offer.code, Date.now());
  Assert.equal(claimed.status, "claimed", "the other device claims it");
  Assert.deepEqual(Array.from(claimed.keyBytes), Array.from(key));

  await SvalPairing.withdraw(claimed.path);
  Assert.strictEqual(
    await SvalPairing.stillOffered(offer.path),
    false,
    "the claimer's withdrawal takes it away"
  );
}

add_task(async function a_device_pairs_through_a_dropbox_folder() {
  await pairsThrough(SvalRemoteFolder.cloudRoot("dropbox", "Apps/Sval Sync"));
});

add_task(async function a_device_pairs_through_the_top_of_a_dropbox() {
  await pairsThrough(SvalRemoteFolder.cloudRoot("dropbox", ""));
});

add_task(async function a_device_pairs_through_an_smb_share() {
  await pairsThrough("smb://me@nas:4450/share");
});
