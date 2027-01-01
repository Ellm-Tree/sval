/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A joining device's first run names the other device's folder on an SMB
 * server or in Dropbox, as Settings › Sync and devices does: the SMB panel
 * keeps the password and uses the server's folder, and the Dropbox panel
 * signs in, browses the Dropbox and keeps the sign-in for the folder used.
 * A folder Sval can't reach leaves its panel open with what was typed or
 * browsed to, so a second try needs no retyping. Escape closes a panel and
 * gives focus back to the button that opened it. A folder in use takes the
 * place of the ways to choose one, which Change brings back.
 *
 * Nothing reaches a server: Dropbox's sign-in and listings are stubbed, and
 * so is the panel's `chooseSharedFolder`, which would reach the folder.
 */
/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_first_run_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_helpers.js",
  this
);

const { SvalRemoteFolder } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs"
);
const { NotNextcloud, SignInCancelled, SvalCloudSignIn } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalCloudSignIn.sys.mjs"
  );

/** The folders the stubbed Dropbox holds, by `/`-separated folder. */
const DROPBOX_FOLDERS = {
  "": ["Apps", "Work"],
  Work: ["Sval"],
  "Work/Sval": [],
};

/**
 * Stubs what reaches a server, for the rest of the file.
 *
 * @returns {{used: string[], signIn: object, reach: object, made: string[][]}} the folders
 *   the step used, what the next Dropbox sign-in does (`{ token }` or
 *   `{ cancel: true }`), and whether a server or Dropbox folder answers
 *   (`{ fails: true }` for one that does not, `{ empty: true }` for one that
 *   holds no Workspaces), and the folders `made`.
 */
function stubServers() {
  const used = [];
  const signIn = { token: "token-1" };
  const reach = { fails: false };
  const real = {
    chooseSharedFolder: SvalPanel.chooseSharedFolder,
    signIn: SvalCloudSignIn.signIn,
    signInToNextcloud: SvalCloudSignIn.signInToNextcloud,
    listFolders: SvalSharedFolder.listFolders,
    makeDir: SvalSharedFolder.makeDir,
  };
  SvalPanel.chooseSharedFolder = async path => {
    used.push(path);
    return { reached: true, empty: !!reach.empty };
  };
  SvalCloudSignIn.signIn = async () => {
    if (signIn.cancel) {
      throw new SignInCancelled();
    }
    return signIn.token;
  };
  SvalCloudSignIn.signInToNextcloud = async ({ host }) => {
    if (signIn.cancel) {
      throw new SignInCancelled();
    }
    if (signIn.missing) {
      throw new NotNextcloud();
    }
    const base = "remote.php/dav/files/me";
    return { host, base, username: "me", password: "secret" };
  };
  const made = [];
  // Every folder made, by its root.
  const there = [];
  SvalSharedFolder.makeDir = async ({ root, path }) => {
    if (path.endsWith("?")) {
      return { reachable: false, reason: "io-error", error: "UnknownError" };
    }
    made.push([root, path]);
    there.push(SvalRemoteFolder.remoteJoin(root, path));
    return { reachable: true };
  };
  SvalSharedFolder.listFolders = async ({ root, auth }) => {
    if (reach.answer) {
      return reach.answer;
    }
    if (reach.fails) {
      return { reachable: false, reason: "io-error", error: "NetworkError" };
    }
    const added = there
      .map(folder => folder.slice(folder.lastIndexOf("/") + 1))
      .filter(name => there.includes(SvalRemoteFolder.remoteJoin(root, name)));
    const dropbox = SvalRemoteFolder.parseCloudRoot(root);
    if (!dropbox) {
      Assert.equal(auth.password, "secret", "the server is asked as signed in");
      return { reachable: true, folders: added };
    }
    Assert.equal(auth.refreshToken, signIn.token, "listed as signed in");
    return {
      reachable: true,
      folders: [...(DROPBOX_FOLDERS[dropbox.folder] ?? []), ...added],
    };
  };
  registerCleanupFunction(async () => {
    SvalPanel.chooseSharedFolder = real.chooseSharedFolder;
    SvalCloudSignIn.signIn = real.signIn;
    SvalCloudSignIn.signInToNextcloud = real.signInToNextcloud;
    SvalSharedFolder.listFolders = real.listFolders;
    SvalSharedFolder.makeDir = real.makeDir;
    await SvalRemoteFolder.keepOnly(null);
  });
  return { used, signIn, reach, made };
}

/**
 * Has the panel's folder not answer, then checks that the panel says so
 * inside itself, stays open, and never chose the folder.
 *
 * @param {object} reach As `stubServers` returns it.
 * @param {Element} section The folder step.
 * @param {Element} go The panel's button that uses the folder.
 * @param {string[]} used As `stubServers` returns it.
 */
async function failToReach(reach, section, go, used) {
  const chosen = used.length;
  reach.fails = true;
  go.click();
  const panel = go.closest(".sval-fr-connect");
  const status = section.querySelector(".sval-fr-status");
  Assert.ok(
    panel.contains(section.querySelector(".sval-fr-working")),
    "the panel shows it's connecting inside itself"
  );
  await TestUtils.waitForCondition(
    () => status.dataset.said && !go.disabled && !go.closest("[inert]"),
    "the folder doesn't answer"
  );
  reach.fails = false;
  Assert.equal(
    status.dataset.said,
    "unreachable",
    "the step says the folder can't be reached"
  );
  Assert.ok(panel.contains(status), "inside the panel");
  Assert.ok(!panel.hidden, "which stays open");
  Assert.ok(section.dataset.connecting, "in place of the folder zone");
  Assert.deepEqual(used.slice(chosen), [], "and the folder isn't chosen");
}

/**
 * Checks that the step shows the folder in use in place of the ways to
 * choose one, with Continue ready to press, then presses Change.
 *
 * @param {Document} doc
 * @param {string} name What the step says the folder is.
 * @param {string} place Where it says the folder is.
 */
function showsChosenThenChange(doc, name, place) {
  const section = shownSection(doc);
  const ways = section.querySelector(".sval-fr-folder-ways");
  const change = section.querySelector(".sval-fr-change-folder");
  const text = selector => section.querySelector(selector).textContent;
  Assert.ok(ways.hidden, "the ways to choose a folder are put away");
  Assert.equal(text(".sval-fr-folder-name"), name, "the step says it's in use");
  Assert.equal(text(".sval-fr-folder"), place, "and where it is");
  Assert.equal(doc.activeElement, button(doc, "continue"), "Continue is next");
  change.click();
  Assert.ok(!ways.hidden, "Change brings the ways back");
  Assert.ok(change.hidden, "in its own place");
  Assert.equal(text(".sval-fr-folder-name"), name, "keeping the folder in use");
  Assert.ok(!button(doc, "continue").disabled, "which Continue still takes");
}

/**
 * @param {Element} section The folder step.
 * @returns {string[]} the folders the Dropbox panel lists.
 */
function listed(section) {
  return [...section.querySelectorAll(".sval-fr-cloud-folder")].map(
    row => row.dataset.name
  );
}

add_task(async function a_join_names_an_smb_or_dropbox_folder() {
  keepFirstRunPrefs();
  const { used, signIn, reach, made } = stubServers();

  const doc = await firstRunShown();
  await choosePath(doc, "join", STEPS.joinFolder);
  const section = shownSection(doc);
  const smbButton = section.querySelector(".sval-fr-connect-smb");
  const dropboxButton = section.querySelector(".sval-fr-connect-dropbox");
  const smb = section.querySelector(".sval-fr-smb");
  const dropbox = section.querySelector(".sval-fr-cloud");
  for (const way of [
    section.querySelector(".sval-fr-choose-folder"),
    smbButton,
    dropboxButton,
    section.querySelector(".sval-fr-connect-onedrive"),
    section.querySelector(".sval-fr-connect-googledrive"),
  ]) {
    Assert.ok(!way.hidden && !way.disabled, `${way.className} is offered`);
  }
  Assert.ok(smb.hidden && dropbox.hidden, "no panel is open");

  // The SMB server.
  smbButton.click();
  Assert.equal(section.dataset.connecting, "smb", "the SMB panel opens");
  Assert.ok(!smb.hidden, "and shows");
  const field = name => smb.querySelector(`sval-field[name="${name}"]`);
  Assert.equal(doc.activeElement, field("host"), "focus is on the server");
  await typeInto(field("host"), "nas.local");
  await typeInto(field("share"), "Shared");
  await typeInto(field("user"), "me");
  await typeInto(field("password"), "secret");
  Assert.equal(
    fieldInner(field("password")).type,
    "password",
    "the password is hidden as it is typed"
  );
  Assert.ok(await pressReveal(field("password")), "the eye shows it");
  Assert.ok(!(await pressReveal(field("password"))), "and hides it again");
  const smbRoot = SvalRemoteFolder.smbRoot({
    server: "nas.local",
    share: "Shared",
    folder: "Sval",
    username: "me",
  });
  const connect = smb.querySelector(".sval-fr-smb-connect");
  await failToReach(reach, section, connect, used);
  for (const [name, value] of [
    ["host", "nas.local"],
    ["share", "Shared"],
    ["user", "me"],
    ["password", "secret"],
  ]) {
    Assert.equal(field(name).value, value, `the ${name} field keeps its value`);
    Assert.ok(!field(name).disabled, `and can be changed`);
  }
  Assert.ok(button(doc, "continue").disabled, "nothing is chosen yet");
  // Once the server answers, the folder is chosen as a cloud provider's is.
  const inShare = dropbox.querySelector(".sval-fr-cloud-place");
  const useInShare = dropbox.querySelector(".sval-fr-cloud-use");
  const browsing = folder => () =>
    !dropbox.hidden &&
    inShare.dataset.folder === folder &&
    !useInShare.disabled;
  connect.click();
  await TestUtils.waitForCondition(browsing(""), "the share's folders show");
  Assert.ok(smb.hidden, "in place of the SMB panel");
  dropbox.querySelector(".sval-fr-cloud-up").click();
  Assert.ok(!smb.hidden && dropbox.hidden, "Back at the top goes back to it");
  Assert.equal(field("password").value, "secret", "as it was typed");
  connect.click();
  await TestUtils.waitForCondition(browsing(""), "the folders show again");
  dropbox.querySelector(".sval-fr-cloud-new").click();
  dropbox.querySelector(".sval-fr-cloud-new-name").value = "Sval";
  dropbox.querySelector(".sval-fr-cloud-new-create").click();
  await TestUtils.waitForCondition(
    () => browsing("")() && listed(section).includes("Sval"),
    "a folder is made there"
  );
  Assert.deepEqual(
    made.pop(),
    [
      SvalRemoteFolder.smbRoot({
        server: "nas.local",
        share: "Shared",
        username: "me",
      }),
      "Sval",
    ],
    "in the share"
  );
  dropbox.querySelector('.sval-fr-cloud-folder[data-name="Sval"]').click();
  await TestUtils.waitForCondition(browsing("Sval"), "and opens on a click");
  useInShare.click();
  await TestUtils.waitForCondition(
    () => used.includes(smbRoot) && !button(doc, "continue").disabled,
    "the SMB folder is used"
  );
  Assert.ok(dropbox.hidden, "the folder panel closes");
  Assert.equal(field("password").value, "", "and the password is let go");
  Assert.ok(smb.hidden, "the SMB panel closes");
  Assert.ok(!section.dataset.connecting, "and the folder zone is back");
  showsChosenThenChange(
    doc,
    "Connected to nas.local",
    SvalRemoteFolder.remoteFolderPlace(smbRoot)
  );
  Assert.deepEqual(
    await SvalRemoteFolder.authFor(smbRoot),
    { password: "secret" },
    "the password is kept for the folder"
  );

  // The SMB panel opens on the folder in use, and Escape is its Cancel.
  smbButton.click();
  Assert.equal(field("host").value, "nas.local", "the server is filled in");
  Assert.equal(field("password").value, "", "the password is not");
  Assert.equal(doc.activeElement, field("password"), "and takes focus");
  Assert.equal(
    field("password").shadowRoot.activeElement,
    fieldInner(field("password")),
    "in the field's own control"
  );
  EventUtils.synthesizeKey("KEY_Escape", {}, doc.defaultView);
  Assert.ok(smb.hidden, "Escape closes the panel");
  Assert.equal(shownStep(doc), STEPS.joinFolder, "and keeps the step");
  Assert.equal(doc.activeElement, smbButton, "focus goes back to its button");

  // A Dropbox sign-in the user gives up opens nothing and says nothing.
  signIn.cancel = true;
  dropboxButton.click();
  await TestUtils.waitForCondition(
    () => !dropboxButton.disabled,
    "the sign-in ends"
  );
  Assert.ok(dropbox.hidden, "a cancelled sign-in opens no panel");
  Assert.equal(
    section.querySelector(".sval-fr-status").dataset.said ?? "",
    "",
    "and says nothing"
  );

  // Dropbox.
  delete signIn.cancel;
  dropboxButton.click();
  await TestUtils.waitForCondition(
    () => listed(section).length,
    "the Dropbox's root is listed"
  );
  Assert.equal(section.dataset.connecting, "cloud", "the panel opens");
  Assert.deepEqual(listed(section), DROPBOX_FOLDERS[""], "with its folders");
  const up = dropbox.querySelector(".sval-fr-cloud-up");
  const use = dropbox.querySelector(".sval-fr-cloud-use");
  Assert.ok(up.disabled, "Back waits at the root");
  Assert.ok(!use.disabled, "the root can be used");
  dropbox.querySelector('.sval-fr-cloud-folder[data-name="Work"]').click();
  await TestUtils.waitForCondition(
    () => !up.disabled && listed(section).includes("Sval"),
    "a folder opens"
  );
  dropbox.querySelector('.sval-fr-cloud-folder[data-name="Sval"]').click();
  await TestUtils.waitForCondition(
    () => !use.disabled && !listed(section).length,
    "an empty folder opens"
  );
  up.click();
  await TestUtils.waitForCondition(
    () => !use.disabled && listed(section).includes("Sval"),
    "Back goes up one level"
  );
  // A listing that fails says why and can be tried again, signed in as
  // before, and storage still being made is waited for.
  const retry = dropbox.querySelector(".sval-fr-cloud-retry");
  const saying = dropbox.querySelector(".sval-fr-cloud-status");
  Assert.ok(retry.hidden, "there is nothing to try again");
  reach.answer = {
    reachable: false,
    reason: "io-error",
    error: "NetworkError",
    failures: "timeout, 503 serviceNotAvailable",
  };
  up.click();
  await TestUtils.waitForCondition(() => !retry.hidden, "a listing fails");
  Assert.equal(saying.dataset.said, "refused");
  const askAgainMs = SvalRemoteFolder._askAgainMs;
  SvalRemoteFolder._askAgainMs = 0;
  reach.answer = {
    reachable: false,
    reason: "io-error",
    error: "SettingUpError",
  };
  retry.click();
  Assert.ok(retry.hidden, "trying again puts the button away");
  await TestUtils.waitForCondition(
    () => saying.dataset.said === "setting-up",
    "storage being made is said"
  );
  reach.answer = null;
  await TestUtils.waitForCondition(
    () => !use.disabled && listed(section).includes("Work"),
    "and its folders show once it's made"
  );
  SvalRemoteFolder._askAgainMs = askAgainMs;
  dropbox.querySelector('.sval-fr-cloud-folder[data-name="Work"]').click();
  await TestUtils.waitForCondition(
    () => !use.disabled && listed(section).includes("Sval"),
    "back in the folder"
  );

  // New folder stands above the folders, and Back in the row at the panel's
  // foot, which fits on one line.
  const picker = dropbox.querySelector(".sval-fr-cloud-picker");
  Assert.lessOrEqual(
    dropbox.querySelector(".sval-fr-cloud-new").getBoundingClientRect().bottom,
    picker.getBoundingClientRect().top,
    "New folder is above the folders"
  );
  const place = dropbox.querySelector(".sval-fr-cloud-place");
  const inPanel = dropbox.getBoundingClientRect();
  for (const control of dropbox.querySelectorAll(
    ".sval-fr-connect-actions > sval-button"
  )) {
    const box = control.getBoundingClientRect();
    Assert.equal(
      Math.round(box.top),
      Math.round(up.getBoundingClientRect().top),
      `${control.className} is beside Back`
    );
    Assert.ok(
      box.left >= inPanel.left && box.right <= inPanel.right,
      "inside the panel"
    );
  }

  // A folder is made in the one shown, which stays open.
  const newFolder = dropbox.querySelector(".sval-fr-cloud-new");
  const naming = dropbox.querySelector(".sval-fr-cloud-new-form");
  const newName = dropbox.querySelector(".sval-fr-cloud-new-name");
  newFolder.click();
  Assert.ok(!naming.hidden, "New folder asks for a name");
  Assert.equal(doc.activeElement, newName, "ready to type");
  await keyOn(newName, "KEY_Escape", "the folder's name");
  Assert.ok(naming.hidden, "Escape gives up the name");
  Assert.ok(!dropbox.hidden, "and keeps the panel");
  newFolder.click();
  newName.value = "What?";
  await keyOn(newName, "KEY_Enter", "the folder's name");
  await TestUtils.waitForCondition(
    () => naming.dataset.problem === "not-made" && !naming.hidden,
    "a name Dropbox refuses is said"
  );
  Assert.ok(!naming.hidden, "with the name still there to change");
  newName.value = "Tabs";
  await keyOn(newName, "KEY_Enter", "the folder's name");
  await TestUtils.waitForCondition(
    () => listed(section).includes("Tabs") && !use.disabled,
    "the new folder is listed"
  );
  Assert.equal(place.dataset.folder, "Work", "in the folder shown");
  Assert.equal(doc.activeElement.dataset.name, "Tabs", "with focus on it");
  Assert.deepEqual(made.pop(), ["dropbox:/", "Work/Tabs"], "once it's made");
  Assert.ok(naming.hidden, "and the name is put away");
  const dropboxRoot = SvalRemoteFolder.cloudRoot("dropbox", "Work");
  await failToReach(reach, section, use, used);
  Assert.ok(listed(section).includes("Sval"), "at the folder browsed to");
  use.click();
  const working = section.querySelector(".sval-fr-working");
  Assert.ok(!working.hidden, "the step shows it's setting up the folder");
  Assert.ok(picker.contains(working), "where the folders were");
  Assert.ok(dropboxButton.disabled, "and holds the ways to choose another");
  await TestUtils.waitForCondition(
    () => used.includes(dropboxRoot) && !button(doc, "continue").disabled,
    "the Dropbox folder is used"
  );
  Assert.ok(working.hidden, "until Sval has reached it");
  Assert.ok(!dropboxButton.disabled);
  Assert.ok(dropbox.hidden, "the Dropbox panel closes");
  showsChosenThenChange(
    doc,
    "Connected to Dropbox",
    SvalRemoteFolder.remoteFolderPlace(dropboxRoot)
  );
  Assert.deepEqual(
    await SvalRemoteFolder.authFor(dropboxRoot),
    { refreshToken: "token-1" },
    "the sign-in is kept for the folder"
  );

  // A WebDAV server: its address and sign-in, then its folders.
  const picks = dropbox.querySelector(".sval-fr-cloud-place");
  const use2 = dropbox.querySelector(".sval-fr-cloud-use");
  section.querySelector(".sval-fr-connect-webdav").click();
  const webDav = section.querySelector(".sval-fr-webdav");
  const typed = name => webDav.querySelector(`sval-field[name="${name}"]`);
  Assert.ok(!webDav.hidden, "the WebDAV panel opens");
  Assert.equal(doc.activeElement, typed("host"), "ready to type");
  typed("host").value = "https://nas.example/dav/Sval%20Sync/";
  typed("user").value = "me";
  typed("password").value = "secret";
  const connectWebDav = webDav.querySelector(".sval-fr-webdav-connect");
  await failToReach(reach, section, connectWebDav, used);
  connectWebDav.click();
  await TestUtils.waitForCondition(
    () => !dropbox.hidden && !use2.disabled,
    "the server's folders show"
  );
  Assert.equal(picks.dataset.folder, "", "from the address typed");
  up.click();
  Assert.ok(!webDav.hidden, "Back at the top goes back to the panel");
  Assert.equal(typed("password").value, "secret", "as it was");
  connectWebDav.click();
  await TestUtils.waitForCondition(
    () => !dropbox.hidden && !use2.disabled,
    "the folders show again"
  );
  use2.click();
  const webDavFolder = "webdav://me@nas.example/dav/Sval%20Sync";
  await TestUtils.waitForCondition(
    () => used.includes(webDavFolder) && !button(doc, "continue").disabled,
    "the WebDAV folder is used"
  );
  Assert.equal(typed("password").value, "", "the panel forgets the password");
  showsChosenThenChange(
    doc,
    "Connected to nas.example",
    "https://nas.example/dav/Sval Sync"
  );
  Assert.deepEqual(await SvalRemoteFolder.authFor(webDavFolder), {
    password: "secret",
  });

  // A Nextcloud: its address alone, since its own page signs in.
  const nextcloudButton = section.querySelector(".sval-fr-connect-nextcloud");
  nextcloudButton.click();
  const nextcloud = section.querySelector(".sval-fr-nextcloud");
  Assert.equal(nextcloud.querySelectorAll("sval-field").length, 1);
  const server = nextcloud.querySelector("sval-field");
  const connectNextcloud = nextcloud.querySelector(
    ".sval-fr-nextcloud-connect"
  );
  const status = section.querySelector(".sval-fr-status");
  server.value = "cloud.example";
  signIn.missing = true;
  connectNextcloud.click();
  await TestUtils.waitForCondition(
    () => status.dataset.said === "nextcloud",
    "a server that isn't a Nextcloud is said"
  );
  delete signIn.missing;
  signIn.cancel = true;
  connectNextcloud.click();
  await TestUtils.waitForCondition(
    () => !connectNextcloud.disabled && !status.dataset.said,
    "a sign-in given up says nothing"
  );
  Assert.ok(!nextcloud.hidden, "and leaves the panel open");
  delete signIn.cancel;
  connectNextcloud.click();
  await TestUtils.waitForCondition(
    () => !dropbox.hidden && !use2.disabled,
    "the Nextcloud's folders show"
  );
  Assert.equal(picks.dataset.folder, "", "from the top of the user's files");
  use2.click();
  const inNextcloud = "nextcloud://me@cloud.example/remote.php/dav/files/me";
  await TestUtils.waitForCondition(
    () => used.includes(inNextcloud) && !button(doc, "continue").disabled,
    "the Nextcloud folder is used"
  );
  showsChosenThenChange(doc, "Connected to Nextcloud", "cloud.example");
  // Signed in as it is, it opens at its folders.
  nextcloudButton.click();
  await TestUtils.waitForCondition(
    () => !dropbox.hidden && !use2.disabled,
    "the folder in use opens"
  );
  Assert.ok(nextcloud.hidden, "with no address to type");
  dropbox.querySelector(".sval-fr-cloud-cancel").click();
  Assert.equal(doc.activeElement, nextcloudButton, "Cancel goes back");

  // A folder with no Workspaces has no code to ask for.
  reach.empty = true;
  dropboxButton.click();
  await TestUtils.waitForCondition(
    () => !dropbox.hidden && !use.disabled,
    "the folders show again"
  );
  use.click();
  const nothing = section.querySelector(".sval-fr-empty");
  await TestUtils.waitForCondition(
    () => dropbox.hidden && nothing.textContent,
    "the step says the folder holds no Workspaces"
  );
  Assert.ok(button(doc, "continue").disabled, "no code step follows");
  Assert.ok(!button(doc, "start-here").hidden, "Start syncing here is offered");
  button(doc, "change-empty").click();
  Assert.ok(
    !section.querySelector(".sval-fr-folder-ways").hidden,
    "Choose another folder brings back the ways to choose one"
  );
  Assert.equal(nothing.textContent, "", "with nothing said of the last");
  Assert.ok(button(doc, "continue").disabled, "and nothing to continue with");

  await endWith(doc, "later");
});
