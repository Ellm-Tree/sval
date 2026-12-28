/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A folder on an SMB server or with a cloud provider (`SvalRemoteFolder`): the root
 * Sval keeps for it, the names it is shown by, and the sign-in kept with the
 * sync key.
 */

const { tempPath } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { SvalSecretStore, MemoryKeyStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs"
);
const { SvalRemoteFolder, SIGN_INS_SECRET } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs"
);
const { folderProblem } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs"
);
const { friendlyFolderName } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);

do_get_profile();

add_task(function a_root_is_built_from_what_the_user_typed() {
  const root = SvalRemoteFolder.smbRoot;
  Assert.equal(
    root({ server: "nas.local", share: "Shared", folder: "Sval Sync" }),
    "smb://nas.local/Shared/Sval%20Sync"
  );
  Assert.equal(
    root({
      server: " smb://nas.local:4445/ignored ",
      share: "Shared",
      folder: "\\a\\b\\",
      username: "me@home",
    }),
    "smb://me%40home@nas.local:4445/Shared/a/b",
    "a pasted address, backslashes and an @ in the name all read"
  );
  Assert.equal(root({ server: "", share: "Shared" }), null, "a server");
  Assert.equal(root({ server: "nas", share: " " }), null, "and a share");
  Assert.equal(
    root({ server: "nas", share: "s", folder: "a/../b" }),
    null,
    "and no step up"
  );
});

add_task(function a_root_reads_back_into_its_parts() {
  const parts = SvalRemoteFolder.parseSmbRoot(
    "smb://me%40home@nas.local:4445/Shared/a%20b/c"
  );
  Assert.deepEqual(parts, {
    host: "nas.local",
    port: 4445,
    share: "Shared",
    folder: "a b/c",
    username: "me@home",
  });
  Assert.equal(SvalRemoteFolder.parseSmbRoot("/Volumes/Shared"), null);
  Assert.equal(SvalRemoteFolder.parseSmbRoot("smb://nas"), null);
});

add_task(function a_remote_folder_is_named_without_its_username() {
  const at = "smb://me@nas.local/Shared/Sync/Sval%20Folder";
  Assert.equal(friendlyFolderName(at), "Sval Folder");
  Assert.equal(friendlyFolderName("smb://nas/Shared"), "Shared");
  Assert.equal(
    SvalRemoteFolder.remoteFolderPlace(at),
    "smb://nas.local/Shared/Sync/Sval Folder"
  );
  Assert.equal(
    SvalRemoteFolder.remoteFolderPlace("smb://nas:4445/Shared"),
    "smb://nas:4445/Shared"
  );
});

add_task(function the_folder_above_is_its_parent() {
  Assert.equal(SvalRemoteFolder.remoteFilename("smb://u@nas/s/a/sval"), "sval");
  Assert.equal(
    SvalRemoteFolder.remoteParent("smb://u@nas/s/a/sval"),
    "smb://u@nas/s/a"
  );
  Assert.equal(SvalRemoteFolder.remoteFilename("smb://nas/s"), null);
  Assert.equal(SvalRemoteFolder.remoteParent("smb://nas/s"), null);
});

add_task(function a_dropbox_folder_is_named_from_its_root() {
  const root = SvalRemoteFolder.cloudRoot("dropbox", "Apps/Sval Sync");
  Assert.equal(root, "dropbox:/Apps/Sval%20Sync");
  Assert.deepEqual(SvalRemoteFolder.parseCloudRoot(root), {
    service: "dropbox",
    name: "Dropbox",
    folder: "Apps/Sval Sync",
  });
  Assert.ok(SvalRemoteFolder.isRemoteRoot(root));
  Assert.equal(friendlyFolderName(root), "Sval Sync");
  Assert.equal(
    SvalRemoteFolder.remoteFolderPlace(root),
    "Dropbox/Apps/Sval Sync"
  );
  Assert.equal(SvalRemoteFolder.remoteParent(root), "dropbox:/Apps");
  Assert.equal(SvalRemoteFolder.remoteFilename(root), "Sval Sync");

  const top = SvalRemoteFolder.cloudRoot("dropbox", "");
  Assert.equal(top, "dropbox:/");
  Assert.equal(SvalRemoteFolder.remoteFolderPlace(top), "Dropbox");
  Assert.equal(SvalRemoteFolder.remoteParent(top), null);
  Assert.equal(SvalRemoteFolder.parseCloudRoot("/Users/me/Dropbox"), null);
});

add_task(function a_onedrive_folder_is_named_as_a_dropbox_one_is() {
  const root = SvalRemoteFolder.cloudRoot("onedrive", "Apps/Sval #1");
  Assert.equal(root, "onedrive:/Apps/Sval%20%231");
  Assert.ok(SvalRemoteFolder.isRemoteRoot(root));
  Assert.equal(
    SvalRemoteFolder.remoteFolderPlace(root),
    "OneDrive/Apps/Sval #1"
  );
  Assert.equal(SvalRemoteFolder.remoteParent(root), "onedrive:/Apps");
  for (const other of ["box:/Sval", "constructor:/Sval", "file:///Sval"]) {
    Assert.ok(!SvalRemoteFolder.isRemoteRoot(other), other);
  }
});

add_task(function a_folder_below_is_joined_and_taken_apart_again() {
  const inDropbox = SvalRemoteFolder.remoteJoin(
    SvalRemoteFolder.cloudRoot("dropbox", "Apps/Sval Sync"),
    "sval",
    "pair"
  );
  Assert.equal(inDropbox, "dropbox:/Apps/Sval%20Sync/sval/pair");
  Assert.equal(SvalRemoteFolder.remoteFilename(inDropbox), "pair");
  Assert.equal(
    SvalRemoteFolder.remoteParent(SvalRemoteFolder.remoteParent(inDropbox)),
    "dropbox:/Apps/Sval%20Sync"
  );

  const atTop = SvalRemoteFolder.remoteJoin("dropbox:/", "sval");
  Assert.equal(atTop, "dropbox:/sval");
  Assert.equal(SvalRemoteFolder.remoteParent(atTop), "dropbox:/");

  const onShare = SvalRemoteFolder.remoteJoin("smb://u@nas:4450/s", "sval");
  Assert.equal(onShare, "smb://u@nas:4450/s/sval");
  Assert.equal(SvalRemoteFolder.remoteParent(onShare), "smb://u@nas:4450/s");

  Assert.equal(SvalRemoteFolder.remoteJoin("/Users/me/Dropbox", "sval"), null);
});

add_task(function a_refused_sign_in_is_its_own_problem() {
  Assert.equal(folderProblem("io-error", "SignInError"), "sign-in");
  Assert.equal(folderProblem("io-error", "NetworkError"), "offline");
  Assert.equal(folderProblem("io-error", "NotAllowedError"), "denied");
});

add_task(async function a_password_is_kept_only_for_the_folder_in_use() {
  const keyStore = new MemoryKeyStore();
  await keyStore.asyncGenerateSecret(SvalSecretStore.userLabel());
  SvalSecretStore.path = tempPath("sval-secrets", ".json");
  SvalSecretStore.keyStore = keyStore;
  SvalSecretStore.systemStoreUsable = true;
  SvalRemoteFolder._reset();

  const a = "smb://u@nas/s/a";
  const b = "smb://u@nas/s/b";
  Assert.equal(await SvalRemoteFolder.authFor(a), null, "none at first");
  await SvalRemoteFolder.keepSignIn(a, { password: "pa" });
  await SvalRemoteFolder.keepSignIn(b, { refreshToken: "tb" });
  Assert.deepEqual(await SvalRemoteFolder.authFor(a), { password: "pa" });
  Assert.equal(
    await SvalRemoteFolder.authFor("/Volumes/s"),
    null,
    "a local folder has none"
  );

  SvalRemoteFolder._reset();
  Assert.deepEqual(
    await SvalRemoteFolder.authFor(b),
    { refreshToken: "tb" },
    "read back from the secret store"
  );

  await SvalRemoteFolder.moveSignIn(b, "smb://u@nas/s");
  Assert.equal(await SvalRemoteFolder.authFor(b), null);
  Assert.deepEqual(await SvalRemoteFolder.authFor("smb://u@nas/s"), {
    refreshToken: "tb",
  });

  await SvalRemoteFolder.keepOnly("smb://u@nas/s");
  Assert.equal(await SvalRemoteFolder.authFor(a), null, "the other is gone");
  await SvalRemoteFolder.keepOnly(null);
  Assert.equal(
    await SvalSecretStore.read(SIGN_INS_SECRET),
    null,
    "and with no remote folder, the secret is too"
  );
});

add_task(async function a_renewed_sign_in_is_kept_once_a_week() {
  const root = "onedrive:/Sval";
  const kept = () => SvalRemoteFolder.authFor(root);
  await SvalRemoteFolder.keepSignIn(root, { refreshToken: "t1" });
  await SvalRemoteFolder.renewSignIn(root, "t1", "t2");
  Assert.equal((await kept()).refreshToken, "t2", "the first is kept");
  await SvalRemoteFolder.renewSignIn(root, "t2", "t3");
  Assert.equal((await kept()).refreshToken, "t2", "the next too soon");

  const old = Date.now() - 8 * 24 * 60 * 60 * 1000;
  await SvalRemoteFolder.keepSignIn(root, { refreshToken: "t2", savedAt: old });
  await SvalRemoteFolder.renewSignIn(root, "t1", "t4");
  Assert.equal((await kept()).refreshToken, "t2", "one for another sign-in");
  await SvalRemoteFolder.renewSignIn(root, "t2", "t4");
  Assert.equal((await kept()).refreshToken, "t4", "and one a week later");

  await SvalRemoteFolder.renewSignIn("onedrive:/Other", "t4", "t5");
  Assert.equal(await SvalRemoteFolder.authFor("onedrive:/Other"), null);
  await SvalRemoteFolder.keepOnly(null);
});
