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
const { SignInCancelled, SvalDropbox } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDropbox.sys.mjs"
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
 * @returns {{used: string[], signIn: object, reach: object}} the folders
 *   the step used, what the next Dropbox sign-in does (`{ token }` or
 *   `{ cancel: true }`), and whether a server or Dropbox folder answers
 *   (`{ fails: true }` for one that does not).
 */
function stubServers() {
  const used = [];
  const signIn = { token: "token-1" };
  const reach = { fails: false };
  const real = {
    chooseSharedFolder: SvalPanel.chooseSharedFolder,
    signIn: SvalDropbox.signIn,
    listFolders: SvalSharedFolder.listFolders,
  };
  SvalPanel.chooseSharedFolder = async path => {
    used.push(path);
    return { reached: true };
  };
  SvalDropbox.signIn = async () => {
    if (signIn.cancel) {
      throw new SignInCancelled();
    }
    return signIn.token;
  };
  SvalSharedFolder.listFolders = async ({ root, auth }) => {
    if (reach.fails) {
      return { reachable: false, reason: "io-error", error: "NetworkError" };
    }
    const dropbox = SvalRemoteFolder.parseDropboxRoot(root);
    if (!dropbox) {
      Assert.equal(auth.password, "secret", "the server is asked as signed in");
      return { reachable: true, folders: [] };
    }
    Assert.equal(auth.refreshToken, signIn.token, "listed as signed in");
    return { reachable: true, folders: DROPBOX_FOLDERS[dropbox.folder] ?? [] };
  };
  registerCleanupFunction(async () => {
    SvalPanel.chooseSharedFolder = real.chooseSharedFolder;
    SvalDropbox.signIn = real.signIn;
    SvalSharedFolder.listFolders = real.listFolders;
    await SvalRemoteFolder.keepOnly(null);
  });
  return { used, signIn, reach };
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
  return [...section.querySelectorAll(".sval-fr-dropbox-folder")].map(
    row => row.dataset.name
  );
}

add_task(async function a_join_names_an_smb_or_dropbox_folder() {
  keepFirstRunPrefs();
  const { used, signIn, reach } = stubServers();

  const doc = await firstRunShown();
  await choosePath(doc, "join", STEPS.joinFolder);
  const section = shownSection(doc);
  const smbButton = section.querySelector(".sval-fr-connect-smb");
  const dropboxButton = section.querySelector(".sval-fr-connect-dropbox");
  const smb = section.querySelector(".sval-fr-smb");
  const dropbox = section.querySelector(".sval-fr-dropbox");
  for (const way of [
    section.querySelector(".sval-fr-choose-folder"),
    smbButton,
    dropboxButton,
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
  await typeInto(field("folder"), "Sval");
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
    ["folder", "Sval"],
    ["user", "me"],
    ["password", "secret"],
  ]) {
    Assert.equal(field(name).value, value, `the ${name} field keeps its value`);
    Assert.ok(!field(name).disabled, `and can be changed`);
  }
  Assert.ok(button(doc, "continue").disabled, "nothing is chosen yet");
  connect.click();
  await TestUtils.waitForCondition(
    () => used.includes(smbRoot) && !button(doc, "continue").disabled,
    "the SMB folder is used"
  );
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
  Assert.equal(section.dataset.connecting, "dropbox", "the panel opens");
  Assert.deepEqual(listed(section), DROPBOX_FOLDERS[""], "with its folders");
  const up = dropbox.querySelector(".sval-fr-dropbox-up");
  const use = dropbox.querySelector(".sval-fr-dropbox-use");
  Assert.ok(up.disabled, "Back waits at the root");
  Assert.ok(!use.disabled, "the root can be used");
  dropbox.querySelector('.sval-fr-dropbox-folder[data-name="Work"]').click();
  await TestUtils.waitForCondition(
    () => !up.disabled && listed(section).includes("Sval"),
    "a folder opens"
  );
  dropbox.querySelector('.sval-fr-dropbox-folder[data-name="Sval"]').click();
  await TestUtils.waitForCondition(
    () => !use.disabled && !listed(section).length,
    "an empty folder opens"
  );
  up.click();
  await TestUtils.waitForCondition(
    () => !use.disabled && listed(section).includes("Sval"),
    "Back goes up one level"
  );
  const dropboxRoot = SvalRemoteFolder.dropboxRoot("Work");
  await failToReach(reach, section, use, used);
  Assert.ok(listed(section).includes("Sval"), "at the folder browsed to");
  use.click();
  const working = section.querySelector(".sval-fr-working");
  Assert.ok(!working.hidden, "the step shows it's setting up the folder");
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

  await endWith(doc, "later");
});
