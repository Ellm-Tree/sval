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

add_task(function a_server_address_is_read_however_it_is_typed() {
  const read = SvalRemoteFolder.serverAddress;
  const at = { host: "nas.example.com:5006", path: "dav/My files" };
  for (const typed of [
    "nas.example.com:5006/dav/My files",
    " https://nas.example.com:5006/dav/My%20files/ ",
    "HTTPS://NAS.example.com:5006//dav/My%20files?x=1",
    "davs://nas.example.com:5006/dav/My%20files",
  ]) {
    Assert.deepEqual(read(typed), at, typed);
  }
  Assert.deepEqual(read("nas"), { host: "nas", path: "" });
  for (const typed of ["", "   ", "https://", "a b/c", "nas/%zz"]) {
    Assert.equal(read(typed), null, typed);
  }
});

add_task(function a_webdav_folder_is_named_by_its_address() {
  const root = SvalRemoteFolder.webDavRoot({
    service: "webdav",
    host: "nas:5006",
    folder: "dav/Sval #1",
    username: "me@home",
  });
  Assert.equal(root, "webdav://me%40home@nas:5006/dav/Sval%20%231");
  Assert.ok(SvalRemoteFolder.isRemoteRoot(root));
  Assert.deepEqual(SvalRemoteFolder.parseWebDavRoot(root), {
    service: "webdav",
    host: "nas:5006",
    base: "",
    folder: "dav/Sval #1",
    username: "me@home",
  });
  Assert.equal(friendlyFolderName(root), "Sval #1");
  Assert.equal(
    SvalRemoteFolder.remoteFolderPlace(root),
    "https://nas:5006/dav/Sval #1"
  );
  Assert.equal(SvalRemoteFolder.folderTrail(root), "nas:5006 › dav › Sval #1");
  const parent = SvalRemoteFolder.remoteParent(root);
  Assert.equal(parent, "webdav://me%40home@nas:5006/dav");
  Assert.equal(SvalRemoteFolder.remoteJoin(parent, "Sval #1"), root);
  Assert.equal(SvalRemoteFolder.remoteParent("webdav://nas/"), null);
  Assert.equal(SvalRemoteFolder.remoteFilename("webdav://nas/"), null);
});

add_task(function a_nextcloud_folder_leaves_out_where_the_server_keeps_it() {
  const top = SvalRemoteFolder.webDavRoot({
    service: "nextcloud",
    host: "example.com",
    base: "cloud/remote.php/dav/files/me too",
    username: "me@example.com",
  });
  const root = SvalRemoteFolder.remoteJoin(top, "Sync", "Sval");
  Assert.equal(
    root,
    "nextcloud://me%40example.com@example.com/cloud/remote.php/dav/files/me%20too/Sync/Sval"
  );
  Assert.equal(
    SvalRemoteFolder.remoteFolderPlace(root),
    "example.com/Sync/Sval"
  );
  Assert.equal(SvalRemoteFolder.folderTrail(root), "Nextcloud › Sync › Sval");
  Assert.equal(friendlyFolderName(root), "Sval");
  Assert.equal(friendlyFolderName(top), "Nextcloud");
  Assert.equal(SvalRemoteFolder.remoteParent(top), null);
  Assert.equal(
    SvalRemoteFolder.remoteParent(SvalRemoteFolder.remoteJoin(top, "Sync")),
    top
  );
});

add_task(function a_webdav_problem_says_what_to_check() {
  const said = (root, error, failures) =>
    SvalRemoteFolder.problemOf(root, { reason: "io-error", error, failures });
  const nas = "webdav://me@nas/dav";
  for (const [error, failures, problem] of [
    ["SignInError", "401", "sign-in"],
    ["NotAllowedError", "403", "denied"],
    ["UnknownError", "302", "not-webdav"],
    ["UnknownError", "405", "not-webdav"],
    ["UnknownError", "answer_not_multistatus", "not-webdav"],
    ["NetworkError", "timeout, tls", "certificate"],
    ["NetworkError", "timeout", "unreachable"],
    ["UnknownError", "507", "refused"],
    ["NetworkError", undefined, "unreachable"],
  ]) {
    const { problem: found, text } = said(nas, error, failures);
    Assert.equal(found, problem, `${error} ${failures}`);
    Assert.ok(text.includes("nas"), "and the text names the server");
  }
  const { text } = said(
    "nextcloud://me@c/remote.php/dav/files/me",
    "SignInError"
  );
  Assert.ok(text.startsWith("Nextcloud "), text);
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
