/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Sync and devices pane's Sync card and its Advanced Sync key card (spec
 * §10.8): choosing, revealing, reusing and leaving the folder, and backing
 * up, restoring and replacing the sync key. Every change is the panel's
 * (`chooseSharedFolder`, `useFolderAgain`, `setUpSyncAgain`,
 * `restoreFromBackup`), and the report it answers with is shown word for
 * word: which folders are involved is known there and nowhere else. Sync
 * now, and the result lines (messages spec §9.6) the card writes with what
 * their one button does, are here too.
 *
 * `settings-page.mjs` loads this as a classic script into Settings, where it
 * is `SvalStorageSettings`, after Add a device's script, whose button and
 * words the Sync card's state draws.
 */

"use strict";

{
  const { isPrivateOnly, profilePanel } = window.SvalSettingsHelpers;
  const ui = window.SvalSettingsUI;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
    ASKED_PREF: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    FileUtils: "resource://gre/modules/FileUtils.sys.mjs",
    iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
    SvalCritical: "moz-src:///browser/components/sval/SvalCritical.sys.mjs",
    SvalDirect: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    SvalDropbox: "moz-src:///browser/components/sval/SvalDropbox.sys.mjs",
    SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
    SvalFeedbackForm:
      "moz-src:///browser/components/sval/SvalFeedbackForm.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalRemoteFolder:
      "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs",
    SvalSecretStore:
      "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs",
    SvalSharedFolder:
      "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs",
    SvalSyncState: "moz-src:///browser/components/sval/SvalSyncState.sys.mjs",
    describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  });

  /** How long the Dropbox browser waits for a folder's listing. */
  const LISTING_MS = 20_000;
  // `SvalPanelModel.sys.mjs` exports functions rather than one object of that
  // name, so it is imported as a namespace.
  ChromeUtils.defineLazyGetter(lazy, "SvalPanelModel", () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
    )
  );

  /**
   * What the system file manager is called, for the button that reveals the
   * sync folder in it.
   *
   * @returns {string}
   */
  function revealLabel() {
    switch (lazy.AppConstants.platform) {
      case "macosx":
        return "Show in Finder";
      case "win":
        return "Show in File Explorer";
      default:
        return "Show in Files";
    }
  }

  const SvalStorageSettings = {
    /**
     * The page state `#sval-storage-status`'s line was written in. A line
     * answers an act in the state it found, so `_drawSyncPage` withdraws it
     * once the state moves on, and it never sits beside a state it
     * contradicts.
     */
    _statusState: null,

    /** The folder being chosen, while it is, for `syncPage`. */
    _working: null,

    /** Whether the key store is the profile's file, as last read. */
    _keyInProfile: false,

    /** `syncPage`'s last answer, as drawn. */
    _page: null,

    /** The control that had focus when a choice of folder started. */
    _workingFrom: null,

    /**
     * The Dropbox browser's state while its dialog is open: the refresh
     * token it lists with, and the folder it shows, `/`-separated and empty
     * for the root of the Dropbox.
     */
    _dropbox: null,

    /**
     * `"syncing"` while a Sync now pressed here runs, else null. The page's
     * state says the rest, as the footer does.
     */
    _syncOutcome: null,

    /** The Sync card's buttons as drawn, as JSON; see `_drawSyncPage`. */
    _shownSyncActions: null,

    /** The cards' elements, found by `init`. */
    _els: null,

    /**
     * Finds and wires the Sync card and the Sync key card, draws them, and
     * redraws them whenever the panel's sync state moves.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      this._els = {
        storageKeyring: byId("sval-storage-keyring"),
        smbKeychain: byId("sval-smb-keychain"),
        syncKey: byId("sval-key"),
        // The category's Advanced, which holds the Sync key card alone.
        devicesAdvanced: byId("sval-devices-advanced"),
        syncState: byId("sval-sync-state"),
        syncStatus: byId("sval-sync-status"),
        syncLast: byId("sval-sync-last"),
        syncButtons: byId("sval-sync-buttons"),
        locationChoices: byId("sval-location-choices"),
        locationDialog: byId("sval-location-dialog"),
        storageChange: byId("sval-storage-change"),
        backupMissing: byId("sval-backup-missing"),
        setUpAgain: byId("sval-set-up-again"),
        storageChoose: byId("sval-storage-choose"),
        storageStop: byId("sval-storage-stop"),
        storageStatus: byId("sval-storage-status"),
        storageResultActions: byId("sval-storage-result-actions"),
        folderField: byId("sval-folder-field"),
        folderName: byId("sval-folder-name"),
        folderPath: byId("sval-folder-path"),
        folderReveal: byId("sval-folder-reveal"),
        storageSection: byId("sval-storage"),
        serverDialog: byId("sval-server-dialog"),
        serverForm: byId("sval-server-form"),
        serverHost: byId("sval-server-host"),
        serverShare: byId("sval-server-share"),
        serverFolder: byId("sval-server-folder"),
        serverUser: byId("sval-server-user"),
        serverPassword: byId("sval-server-password"),
        storageDropbox: byId("sval-storage-dropbox"),
        dropboxDialog: byId("sval-dropbox-dialog"),
        dropboxUp: byId("sval-dropbox-up"),
        dropboxPlace: byId("sval-dropbox-place"),
        dropboxFolders: byId("sval-dropbox-folders"),
        dropboxEmpty: byId("sval-dropbox-empty"),
        dropboxStatus: byId("sval-dropbox-status"),
        dropboxKeychain: byId("sval-dropbox-keychain"),
        dropboxUse: byId("sval-dropbox-use"),
        storageWorking: byId("sval-storage-working"),
        storageWorkingText: byId("sval-storage-working-text"),
        beforeUpdate: byId("sval-before-update"),
        beforeUpdateRestore: byId("sval-before-update-restore"),
        serverWorking: byId("sval-server-working"),
        serverWorkingText: byId("sval-server-working-text"),
        serverProblem: byId("sval-server-problem"),
        serverCancel: byId("sval-server-cancel"),
        serverConnect: byId("sval-server-connect"),
        dropboxWorking: byId("sval-dropbox-working"),
        dropboxWorkingText: byId("sval-dropbox-working-text"),
        dropboxProblem: byId("sval-dropbox-problem"),
        dropboxCancel: byId("sval-dropbox-cancel"),
      };
      this._els.folderReveal.textContent = revealLabel();
      // The Keychain asks as the sign-in is saved, so the dialog says so
      // first.
      for (const [notice, button] of [
        [this._els.smbKeychain, "Connect"],
        [this._els.dropboxKeychain, "Use this folder"],
      ]) {
        notice.querySelector(".sval-keychain-note").textContent =
          lazy.SvalRemoteFolder.keychainNote(button);
      }
      // Every control the page state offers runs through one place. A
      // dialog is the body's once it opens (`_openModal`), so the Change…
      // dialog listens for itself.
      for (const holder of [
        this._els.storageSection,
        this._els.syncKey,
        this._els.locationDialog,
        this._els.beforeUpdate,
      ]) {
        holder.addEventListener("click", event => {
          const command =
            event.target.closest("[data-command]")?.dataset.command;
          if (command) {
            this.runSyncCommand(command);
          }
        });
      }
      this._els.dropboxUp.addEventListener("click", () => {
        const folder = this._dropbox?.folder ?? "";
        this._browseDropbox(folder.split("/").slice(0, -1).join("/"));
      });
      this._els.dropboxDialog.addEventListener("close", () => {
        this._dropbox = null;
      });
      this._els.dropboxUse.addEventListener("click", () =>
        this._useDropboxFolder()
      );
      this._els.serverForm.addEventListener("submit", event => {
        event.preventDefault();
        this._connectServerFolder();
      });
      // The panel's own signal, so a pass this page did not ask for still
      // moves the page: spec §6.4 keeps the last-synced time in view.
      lifetime.topic(lazy.SvalPanelModel.SYNC_STATE_TOPIC, () =>
        this._drawSyncPage()
      );
      // A change the passes do not bring, such as a key put right in another
      // window.
      lifetime.topic(lazy.SvalSyncState.CHANGED_TOPIC, () =>
        this._drawSyncPage()
      );
      // Coming back to the tab is the moment the folder may have changed
      // under the page, and the key's store with it: no observer follows
      // either.
      const redraw = () => {
        this._drawSyncPage();
        this._readKeyStore();
        this._readBeforeUpdate();
      };
      window.addEventListener("focus", redraw);
      redraw();
    },

    /**
     * Stop syncing…: always confirms first, in the words `syncPage` gives
     * for the folder in use.
     */
    async _confirmStop() {
      const stop = this._page?.stop;
      if (!stop || isPrivateOnly()) {
        return;
      }
      const { ok } = await ui._confirm({
        title: stop.title,
        body: stop.body,
        ok: "Stop syncing",
        tone: "danger",
        state: "stop",
      });
      if (ok) {
        await this.stopSyncing();
      }
    },

    /**
     * Draws the Sync card, the Devices card's offer and the Advanced key
     * card from one `SvalPanelModel.syncPage`, which decides every word and
     * control. Nothing here decides one of its own.
     *
     * Redrawn on focus and after every pass, because the folder is the
     * profile's: a second window's page can change it, and a pass can find it
     * gone or back.
     */
    _drawSyncPage() {
      const panel = profilePanel();
      const els = this._els;
      const page = lazy.SvalPanelModel.syncPage({
        indicator: panel ? panel.indicatorState() : null,
        privateOnly: isPrivateOnly(),
        sharedRoot: panel?.sharedRootSetting() ?? null,
        backupSaved: !!panel?.settings?.backupSaved,
        keyInProfile: this._keyInProfile,
        working: this._working,
        pairing:
          !!window.SvalPairingSettings._offer ||
          !!window.SvalPairingSettings._claims?.looking,
        outcome: this._syncOutcome,
      });
      this._page = page;
      window.SvalDevicesSettings.setSyncs(page.addDevice);
      if (this._statusState !== null && this._statusState !== page.scope) {
        this._clearStorageReport();
      }
      els.storageSection.dataset.state = page.state;
      els.syncState.dataset.icon = page.icon;

      if (els.syncState.dataset.state !== page.tone) {
        els.syncState.dataset.state = page.tone;
        // A new state arrives with a small settle, unless the user asked for
        // less motion.
        if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
          els.syncState.querySelector(".sval-sync-words")?.animate(
            [
              { opacity: 0, transform: "translateY(2px)" },
              { opacity: 1, transform: "none" },
            ],
            { duration: 240, easing: "cubic-bezier(0.22, 0.8, 0.24, 1)" }
          );
        }
      }
      // Unchanged text is left alone: this redraws on every pass the panel's
      // poll runs, and assigning `textContent` replaces the text node whether
      // or not the words moved, which costs a paint.
      ui._setText(els.syncStatus, page.title);
      ui._setText(els.syncLast, page.detail);

      els.storageWorking.hidden = page.working === null;
      ui._setText(els.storageWorkingText, page.working ?? "");
      els.storageSection.toggleAttribute("aria-busy", page.working !== null);

      els.locationChoices.hidden = !page.choices;
      for (const choice of [
        ...els.locationChoices.querySelectorAll("button"),
        ...els.locationDialog.querySelectorAll("button[data-command]"),
      ]) {
        choice.disabled = page.locked;
      }
      els.folderField.hidden = !page.location;
      if (page.location) {
        ui._setText(els.folderName, page.location.name);
        ui._setText(els.folderPath, page.location.place);
        els.folderField.title = page.location.place;
        els.folderField.dataset.via = page.location.via;
      }
      els.folderReveal.hidden = !page.reveal;
      els.storageChange.hidden = !page.change;
      els.storageChange.disabled = page.locked;
      els.storageStop.hidden = !page.stop;
      els.storageStop.disabled = page.locked;
      if (page.stop) {
        ui._setText(els.storageStop, page.stop.label);
      }
      els.backupMissing.hidden = !page.backupNote;

      const actions = [page.primary, ...page.secondary].filter(Boolean);
      const actionsKey = JSON.stringify([actions, page.locked]);
      if (this._shownSyncActions !== actionsKey) {
        this._shownSyncActions = actionsKey;
        els.syncButtons.replaceChildren(
          ...actions.map((action, index) =>
            htmlElement(
              document,
              "sval-button",
              {
                ...(index === 0 && action === page.primary
                  ? { type: "primary" }
                  : {}),
                disabled: !!action.disabled || page.working !== null,
                busy: !!action.busy,
                dataset: { command: action.command },
              },
              action.label
            )
          )
        );
      }

      window.SvalPairingSettings._els.pairingStart.hidden = !page.addDevice;
      if (els.devicesAdvanced) {
        els.devicesAdvanced.hidden = !page.advanced;
      }
      els.storageKeyring.hidden = !page.keyringNote;
      window.SvalPairingSettings._describeFolder();
    },

    /**
     * Runs one of the page's controls, as `syncPage` names them.
     *
     * @param {string} command
     */
    async runSyncCommand(command) {
      const via = this._page?.location?.via;
      switch (command) {
        case "chooseLocal":
          this._els.locationDialog.close();
          return this.chooseFolder();
        case "chooseSmb":
          this._els.locationDialog.close();
          return this.chooseServerFolder();
        case "chooseDropbox":
          this._els.locationDialog.close();
          return this.chooseDropboxFolder();
        case "chooseInUse":
          return this.runSyncCommand(
            { smb: "chooseSmb", dropbox: "chooseDropbox" }[via] ?? "chooseLocal"
          );
        case "changeLocation":
          // A choice in it runs its command, which closes it.
          ui._openModal(this._els.locationDialog);
          return undefined;
        case "reveal":
          return this.revealFolder();
        case "useFolderAgain":
          return this.useFolderAgain();
        case "syncNow":
          return this.syncNow();
        case "enterCode":
          return window.SvalPairingSettings.enterCode();
        case "restore":
          return this.askForBackup();
        case "startOver":
          return this.setUpSyncAgain();
        case "saveBackup":
          return this.saveBackup();
        case "stop":
          return this._confirmStop();
        case "restoreBeforeUpdate":
          return this.restoreBeforeUpdate();
      }
      // The panel's own commands, as the footer runs them.
      const panelCommand = {
        retryKey: "retrySyncKey",
        dismissOthers: "dismissOtherWorkspaces",
        checkForUpdate: "checkForUpdate",
        showCritical: "reopenCritical",
      }[command];
      if (panelCommand) {
        await profilePanel()?.run(panelCommand, null);
        this._drawSyncPage();
      }
      return undefined;
    },

    /**
     * Reads which store keeps the sync key, for the notes that depend on it,
     * and redraws when that changed.
     */
    async _readKeyStore() {
      const backend = await lazy.SvalSecretStore.backend().catch(() => null);
      const inProfile = backend === lazy.SvalSecretStore.BACKENDS.profile;
      // The Keychain asks as Connect saves the password, so the dialog says
      // so first, on a Mac whose secrets the system store keeps or will.
      this._els.smbKeychain.hidden =
        lazy.AppConstants.platform !== "macosx" || inProfile;
      this._els.dropboxKeychain.hidden = this._els.smbKeychain.hidden;
      if (inProfile !== this._keyInProfile) {
        this._keyInProfile = inProfile;
        this._drawSyncPage();
      }
    },

    /**
     * Shows the card of Restore Sync Data From Before the Update while the
     * profile keeps this device's sync data from before the move to Loro.
     */
    async _readBeforeUpdate() {
      const engine = lazy.SvalEngine.sharedInstance;
      const held = engine
        ? await engine.hasDataFromBeforeUpdate().catch(err => {
            lazy.SvalLog.warn(
              `could not tell whether the sync data from before the update is kept: ${lazy.describeError(err)}`
            );
            return false;
          })
        : false;
      this._els.beforeUpdate.hidden = !held;
    },

    /**
     * Restore Sync Data From Before the Update: one dialog confirms, then
     * Sval asks to restart. Only once the restart is granted is the restore
     * asked for, and the next start runs it before its first pass
     * (`SvalEngine.restoreAtStart`), moves each document to Loro again, and
     * says so if the restore failed
     * (`SvalCritical.reportRestoreFromBeforeUpdate`). A restart refused
     * leaves everything as it was: a restore with no restart after it would
     * lose what the rest of the session does.
     */
    async restoreBeforeUpdate() {
      const engine = lazy.SvalEngine.sharedInstance;
      if (!engine) {
        return;
      }
      const { ok } = await ui._confirm({
        title: "Restore data from before the upgrade?",
        body:
          "Sval restarts with the sync data this device had before the update. " +
          "Changes you made on this device since the update, closed tabs included, " +
          "are lost unless another device on this update has synced the changes.",
        ok: "Restore and Restart",
        state: "restore-before-update",
      });
      if (!ok) {
        return;
      }
      const chrome = window.browsingContext.topChromeWindow;
      // The restore is asked for only once the restart is granted, and
      // runs at the next start, so a restart refused touches nothing.
      if (lazy.SvalCritical.mayRestart()) {
        const disarm = engine.armRestoreFromBeforeUpdate();
        if (lazy.SvalCritical.restartNow()) {
          return;
        }
        disarm();
      }
      await lazy.openSvalDialog(chrome, {
        icon: "sval",
        state: "restore-before-update-not-restarted",
        title: "Sval can't restart right now",
        body: "Your sync data from before the update wasn't restored.",
        primary: "OK",
        secondary: null,
      });
    },

    /** Shows the sync key's backup, through the panel that owns the key. */
    async saveBackup() {
      await profilePanel()?.offerBackup();
      this._drawSyncPage();
    },

    /**
     * Sets up sync again with a new sync key, and says how it went (messages
     * spec §7). A user who declined the confirmation is told nothing.
     */
    async setUpSyncAgain() {
      const panel = profilePanel();
      if (!panel) {
        return;
      }
      this._els.setUpAgain.disabled = true;
      try {
        const result = await panel.setUpSyncAgain();
        if (result.done) {
          this._showStorageReport({
            line: {
              status: "success",
              reason: "set-up",
              text: `This ${lazy.SvalPanelModel.computerNoun(
                lazy.AppConstants.platform
              )} has a new sync key. Add each other device again.`,
              action: { label: "Add a device…", command: "offerCode" },
            },
          });
        } else if (result.failure) {
          this._showStorageReport(
            {
              line: lazy.SvalPanelModel.pairingLine(
                result,
                lazy.AppConstants.platform,
                "Setup"
              ),
            },
            () => this.setUpSyncAgain()
          );
        }
      } finally {
        this._els.setUpAgain.disabled = false;
      }
    },

    /**
     * Restore from a backup…: one dialog with the backup key's field. The
     * dialog stays up while the key is tried on the folder, and says there
     * why a key was refused; a key that restored closes it, and the Sync card
     * says so (key-storage spec, "Backup and recovery").
     */
    async askForBackup() {
      const name = this._page?.location?.name;
      if (!profilePanel() || !name) {
        return;
      }
      await lazy.openSvalDialog(window.browsingContext.topChromeWindow, {
        icon: "key",
        state: "restore",
        title: "Restore from a backup",
        body: `Paste the backup key. Sval checks the backup key against ${name}.`,
        field: {
          label: "Backup key",
          validate: text =>
            lazy.SvalPanelModel.fromBackupCode(text)
              ? ""
              : "A backup key has 52 letters and numbers.",
        },
        primary: "Restore",
        onButton: (id, dialog) => {
          if (id === "ok") {
            this._restoreIn(dialog);
          }
          return id === "ok";
        },
      });
    },

    /**
     * Tries the key typed in the backup dialog `dialog` on the folder.
     *
     * @param {object} dialog The dialog's handle (`openSvalDialog`'s
     *   `onButton`).
     */
    async _restoreIn(dialog) {
      const panel = profilePanel();
      if (!panel) {
        return;
      }
      dialog.setButton("ok", { disabled: true });
      dialog.update({ warning: "Checking the backup key…", state: "checking" });
      const result = await panel.restoreFromBackup(dialog.value());
      if (result.restored) {
        dialog.close();
        this._showStorageReport({
          line: {
            status: "success",
            reason: "restored",
            text: result.message,
            action: null,
          },
        });
        return;
      }
      dialog.setButton("ok", { disabled: false });
      // A key tried on the folder fails with a join's line (messages spec
      // §7); one refused before that says what was typed.
      dialog.update({
        state: result.failure ?? result.refused,
        warning: result.failure
          ? lazy.SvalPanelModel.pairingLine(
              result,
              lazy.AppConstants.platform,
              "Restore"
            ).text
          : result.message,
      });
    },

    /**
     * Shows how an act on the card ended: the panel's sentence or result
     * line, in the state the page is in once it ended. `_drawSyncPage`
     * withdraws it when that state moves on.
     *
     * @param {object} report A `{ message, unreachable, line }` answer from
     *   the panel.
     * @param {Function} [retry] What the line's Try Again or Allow Access runs.
     */
    _showStorageReport(report, retry = null) {
      this._drawSyncPage();
      // A key the store refused is the card's state, and said once, there.
      if (
        report.line?.reason === "key-sealed" &&
        this._page.state === "key-sealed"
      ) {
        report = { message: null };
      }
      delete this._els.storageStatus.dataset.outcome;
      const said = !!(report.line ?? report.message);
      this._showResult(
        this._els.storageStatus,
        this._els.storageResultActions,
        report.line ?? null,
        { text: report.message ?? "", retry }
      );
      this._statusState = said ? this._page.scope : null;
      this._els.storageStatus.toggleAttribute(
        "data-unreachable",
        !!report.unreachable
      );
    },

    /** Withdraws the card's status line. */
    _clearStorageReport() {
      this._statusState = null;
      this._showResult(
        this._els.storageStatus,
        this._els.storageResultActions,
        null
      );
      this._els.storageStatus.removeAttribute("data-unreachable");
      delete this._els.storageStatus.dataset.outcome;
    },

    /**
     * Asks the user for the folder Sval syncs through, then has the panel share
     * through it.
     *
     * A folder on this computer, through `nsIFilePicker` in `modeGetFolder`,
     * the same call
     * `toolkit/content/widgets/moz-input-folder/moz-input-folder.mjs` and the
     * profile migrators make.
     *
     * `SvalPanel.chooseSharedFolder` makes the change and reports it, and the
     * report is rendered word for word: which two folders are involved is known
     * there and nowhere else.
     */
    async chooseFolder() {
      if (isPrivateOnly()) {
        return;
      }
      const panel = profilePanel();
      if (!panel) {
        this._drawSyncPage();
        return;
      }

      const picker = Cc["@mozilla.org/filepicker;1"].createInstance(
        Ci.nsIFilePicker
      );
      picker.init(
        window.browsingContext,
        "Choose a sync folder",
        Ci.nsIFilePicker.modeGetFolder
      );
      const current = panel.sharedRootSetting();
      if (current) {
        try {
          picker.displayDirectory = new lazy.FileUtils.File(current);
        } catch {
          // A path the platform cannot represent opens the picker where it
          // would open anyway.
        }
      }
      const result = await new Promise(resolve => picker.open(resolve));
      if (result !== Ci.nsIFilePicker.returnOK) {
        return;
      }
      await this._useFolder(panel, picker.file.path);
    },

    /**
     * Asks where a folder on an SMB server is, and the sign-in for it, filled
     * in with the folder in use when it is one.
     */
    chooseServerFolder() {
      if (isPrivateOnly()) {
        return;
      }
      const els = this._els;
      const current = lazy.SvalRemoteFolder.parseSmbRoot(
        profilePanel()?.sharedRootSetting() ?? null
      );
      let server = current?.host ?? "";
      if (current && current.port !== 445) {
        server += `:${current.port}`;
      }
      els.serverHost.value = server;
      els.serverShare.value = current?.share ?? "";
      els.serverFolder.value = current?.folder ?? "";
      els.serverUser.value = current?.username ?? "";
      els.serverPassword.value = "";
      ui._say(els.serverProblem, "");
      // Connect closes it once Sval reaches the server
      // (`_connectServerFolder`).
      ui._openModal(els.serverDialog);
      (current ? els.serverPassword : els.serverHost).focus();
    },

    /**
     * Has the panel share through the folder the server dialog names, once
     * the server answers with the password it was given. Until then the
     * dialog stays open with everything typed, and says why it couldn't.
     */
    async _connectServerFolder() {
      const els = this._els;
      const panel = profilePanel();
      const root = lazy.SvalRemoteFolder.smbRoot({
        server: els.serverHost.value,
        share: els.serverShare.value,
        folder: els.serverFolder.value,
        username: els.serverUser.value,
      });
      if (!root || !panel) {
        els.serverHost.focus();
        return;
      }
      const auth = { password: els.serverPassword.value };
      const fields = [
        els.serverHost,
        els.serverShare,
        els.serverFolder,
        els.serverUser,
        els.serverPassword,
        els.serverCancel,
        els.serverConnect,
      ];
      const kept = await this._reachInDialog("server", root, auth, fields);
      if (!kept) {
        return;
      }
      els.serverPassword.value = "";
      els.serverDialog.close();
      await this._useFolder(panel, root);
    },

    /**
     * Shows in an SMB or Dropbox dialog that its folder is being reached,
     * holding `controls` meanwhile, then keeps the sign-in once the folder
     * answers. A folder that does not answer, or a sign-in the store will
     * not keep, is said in the dialog, which stays open.
     *
     * @param {string} kind `server` or `dropbox`, which names the dialog's
     *   lines.
     * @param {string} root The folder.
     * @param {object} auth Its sign-in (`SvalRemoteFolder.keepSignIn`).
     * @param {Element[]} controls What the dialog holds while it works.
     * @returns {Promise<boolean>} whether the sign-in is kept, with the
     *   dialog still open.
     */
    async _reachInDialog(kind, root, auth, controls) {
      const els = this._els;
      const dialog = els[`${kind}Dialog`];
      const working = els[`${kind}Working`];
      const problem = els[`${kind}Problem`];
      ui._say(problem, "");
      const smb = lazy.SvalRemoteFolder.parseSmbRoot(root);
      ui._setText(
        els[`${kind}WorkingText`],
        `Connecting to ${smb ? smb.host : "Dropbox"}…`
      );
      working.hidden = false;
      working.scrollIntoView({ block: "nearest" });
      const from = document.activeElement;
      // A list has no disabled state, so it is made inert.
      const hold = held => {
        for (const control of controls) {
          if (control.localName === "sval-list") {
            control.inert = held;
          } else {
            control.disabled = held;
          }
        }
      };
      hold(true);
      let said = null;
      try {
        const unreached = await lazy.SvalRemoteFolder.reachProblem(
          root,
          auth,
          Date.now() + LISTING_MS
        );
        if (unreached) {
          said = unreached.text;
        } else {
          await lazy.SvalRemoteFolder.keepSignIn(root, auth);
        }
      } catch (err) {
        lazy.SvalLog.warn(
          `keeping a sign-in failed: ${lazy.SvalLog.errorName(err)}`
        );
        said =
          kind === "server"
            ? "Sval couldn't save the password, so the sync folder didn't change."
            : "Sval couldn't save the Dropbox sign-in, so the sync folder " +
              "didn't change.";
      } finally {
        working.hidden = true;
        hold(false);
      }
      // A dialog closed meanwhile was given up on.
      if (!dialog.open) {
        return false;
      }
      if (said) {
        ui._say(problem, said);
        problem.scrollIntoView({ block: "nearest" });
        if (from?.isConnected) {
          from.focus();
        }
        return false;
      }
      return true;
    },

    /**
     * Opens the Dropbox browser at the Dropbox folder in use, signed in as it
     * is, or signs in to Dropbox first and opens it at the Dropbox's root.
     */
    async chooseDropboxFolder() {
      if (isPrivateOnly() || !profilePanel()) {
        return;
      }
      const chosen = profilePanel().sharedRootSetting();
      const current = lazy.SvalRemoteFolder.parseDropboxRoot(chosen);
      const kept = current
        ? await lazy.SvalRemoteFolder.authFor(chosen).catch(() => null)
        : null;
      let token = kept?.refreshToken;
      if (!token) {
        token = await this._signInToDropbox();
        if (!token) {
          return;
        }
      }
      this._dropbox = { token, folder: current?.folder ?? "" };
      ui._say(this._els.dropboxProblem, "");
      ui._openModal(this._els.dropboxDialog);
      await this._browseDropbox(this._dropbox.folder);
    },

    /**
     * Signs in to Dropbox in a page of its own (`SvalDropbox`).
     *
     * @returns {Promise<?string>} the refresh token, or null when the user
     *   gave up or Dropbox refused.
     */
    async _signInToDropbox() {
      this._els.storageDropbox.disabled = true;
      try {
        return await lazy.SvalDropbox.signIn();
      } catch (err) {
        if (err?.name !== "SignInCancelled") {
          lazy.SvalLog.warn(
            `signing in to Dropbox failed: ${lazy.SvalLog.errorName(err)}`
          );
          this._showStorageReport({
            message: "Sval couldn't sign in to Dropbox.",
          });
        }
        return null;
      } finally {
        this._els.storageDropbox.disabled = false;
      }
    },

    /**
     * Shows the folders in `folder` of the user's Dropbox. A token Dropbox
     * no longer accepts is replaced by signing in again.
     *
     * @param {string} folder `/`-separated, empty for the Dropbox's root.
     */
    async _browseDropbox(folder) {
      const els = this._els;
      const state = this._dropbox;
      if (!state) {
        return;
      }
      state.folder = folder;
      const root = lazy.SvalRemoteFolder.dropboxRoot(folder);
      els.dropboxPlace.textContent =
        lazy.SvalRemoteFolder.remoteFolderPlace(root);
      els.dropboxUp.disabled = !folder;
      els.dropboxUse.disabled = true;
      els.dropboxFolders.replaceChildren();
      els.dropboxFolders.hidden = false;
      els.dropboxEmpty.replaceChildren();
      ui._say(els.dropboxStatus, "Loading folders…");
      const list = () =>
        lazy.SvalSharedFolder.listFolders({
          root,
          auth: { refreshToken: state.token },
          deadline: Date.now() + LISTING_MS,
        });
      let answer = await list();
      if (answer.error === "SignInError" && this._dropbox === state) {
        const token = await this._signInToDropbox();
        if (!token) {
          els.dropboxDialog.close();
          return;
        }
        state.token = token;
        answer = await list();
      }
      // A later click, or a closed dialog, has moved on from this listing.
      if (this._dropbox !== state || state.folder !== folder) {
        return;
      }
      if (!answer.reachable) {
        ui._say(
          els.dropboxStatus,
          answer.error === "SignInError"
            ? "Dropbox didn't accept Sval's sign-in."
            : "Sval can't reach Dropbox. Check your internet connection."
        );
        return;
      }
      ui._say(els.dropboxStatus, "");
      els.dropboxFolders.hidden = !answer.folders.length;
      if (!answer.folders.length) {
        els.dropboxEmpty.replaceChildren(
          ui._emptyState(
            "This folder has no folders",
            "Folders you make in Dropbox show in this list."
          )
        );
      }
      els.dropboxFolders.replaceChildren(
        ...answer.folders.map(name => {
          const open = htmlElement(
            document,
            "sval-button",
            {
              type: "quiet",
              className: "sval-dropbox-folder",
              icon: lazy.iconURL("folder"),
            },
            name
          );
          open.addEventListener("click", () =>
            this._browseDropbox(folder ? `${folder}/${name}` : name)
          );
          return htmlElement(document, "sval-row", {}, open);
        })
      );
      els.dropboxUse.disabled = false;
    },

    /**
     * Has the panel share through the Dropbox folder the browser shows, once
     * Dropbox answers for it. Until then the dialog stays open at that
     * folder, and says why it couldn't.
     */
    async _useDropboxFolder() {
      const els = this._els;
      const state = this._dropbox;
      const panel = profilePanel();
      if (!state || !panel) {
        return;
      }
      const root = lazy.SvalRemoteFolder.dropboxRoot(state.folder);
      const kept = await this._reachInDialog(
        "dropbox",
        root,
        { refreshToken: state.token },
        [els.dropboxUp, els.dropboxFolders, els.dropboxCancel, els.dropboxUse]
      );
      if (!kept || this._dropbox !== state) {
        return;
      }
      els.dropboxDialog.close();
      await this._useFolder(panel, root);
    },

    /**
     * Shows that a choice of folder is taking effect, and holds the card's
     * buttons until it has: saving a sign-in may wait on the Keychain, and
     * the first pass through a remote folder reads it over the network.
     *
     * @param {?string} path The folder being chosen, or null once done.
     */
    _setWorking(path) {
      const working = path !== null;
      // Holding the buttons blurs the one that started this on some
      // platforms: focus goes back to it once they are free.
      if (working) {
        this._workingFrom ??= document.activeElement;
      }
      this._working = path;
      this._drawSyncPage();
      if (!working) {
        const from = this._workingFrom;
        this._workingFrom = null;
        const lost =
          !document.activeElement || document.activeElement === document.body;
        if (lost && from?.isConnected && !from.disabled && !from.hidden) {
          from.focus();
        }
      }
    },

    /**
     * Has the panel share through `path`, and shows what it answered.
     *
     * @param {object} panel The window's `SvalPanel`.
     * @param {string} path The folder the user chose.
     */
    async _useFolder(panel, path) {
      this._setWorking(path);
      this._showStorageReport({ message: null });

      let report;
      try {
        report = await panel.chooseSharedFolder(path, { mint: true });
      } catch (err) {
        lazy.SvalLog.warn(
          `changing the sync folder failed: ${lazy.SvalLog.errorName(err)}`
        );
        report = {
          reached: false,
          message: "Sval couldn't change the sync folder.",
        };
      }

      // Choosing a folder here sets sync up, so it answers direct sync's
      // question as first run's preset does, with the switch on the page to
      // turn it off (direct sync spec §9).
      if (
        report.reached &&
        !Services.prefs.getBoolPref(lazy.ASKED_PREF, false)
      ) {
        lazy.SvalDirect.answer(true);
      }
      // What a pass said of the last folder says nothing about this one.
      this._syncOutcome = null;
      this._setWorking(null);
      // The panel's own words, verbatim. See this file's top comment.
      this._showStorageReport(report, () => this._useFolder(panel, path));
    },

    /**
     * Shows the sync folder in the system file manager. `nsIFile.reveal` is
     * what the downloads panel's "Show in Finder" calls.
     */
    revealFolder() {
      const path = profilePanel()?.sharedRootSetting();
      if (!path) {
        return;
      }
      try {
        this._reveal(path);
      } catch (err) {
        lazy.SvalLog.warn(
          `revealing the sync folder failed: ${lazy.SvalLog.errorName(err)}`
        );
        this._showStorageReport({ message: "Sval couldn't open the folder." });
      }
    },

    /**
     * @param {string} path
     */
    _reveal(path) {
      new lazy.FileUtils.File(path).reveal();
    },

    /** Asks the panel to publish into the chosen folder again. */
    async useFolderAgain() {
      if (isPrivateOnly()) {
        return;
      }
      const panel = profilePanel();
      if (!panel) {
        this._drawSyncPage();
        return;
      }
      this._setWorking(panel.sharedRootSetting());
      const report = await panel.useFolderAgain();
      this._setWorking(null);
      this._showStorageReport(report);
    },

    /** Stops sharing. Every workspace stays on this device. */
    async stopSyncing() {
      if (isPrivateOnly()) {
        return;
      }
      const panel = profilePanel();
      if (!panel) {
        this._drawSyncPage();
        return;
      }
      this._els.storageStop.disabled = true;
      const report = await panel.chooseSharedFolder(null);
      this._els.storageStop.disabled = false;
      this._syncOutcome = null;
      this._showStorageReport(report);
    },

    /**
     * Asks the panel for one sync pass.
     *
     * **The pass is the panel's, and so is what it found at the folder.** A
     * pass that came back hands the card to the panel's state, which decides
     * whether the folder's state is shown and when (messages spec §3). The
     * page says itself only that the pass is running, or that it failed.
     */
    async syncNow() {
      if (isPrivateOnly()) {
        return;
      }
      const panel = profilePanel();
      if (!panel) {
        // Nothing in this profile holds the engine a pass needs, so the page
        // redraws rather than reporting a refusal.
        this._drawSyncPage();
        return;
      }

      this._syncOutcome = "syncing";
      this._drawSyncPage();

      let failed = false;
      try {
        // Waits for the shared folder, whatever the interval: someone pressing
        // the button asked what the folder says now.
        failed = (await panel.syncWithFolder()) === null;
      } catch (err) {
        failed = true;
        lazy.SvalLog.error(
          `a sync pass asked for in settings failed: ${lazy.describeError(err)}`
        );
      }
      this._syncOutcome = null;
      this._showStorageReport(
        failed
          ? {
              line: {
                status: "error",
                reason: "sync-failed",
                text: "Sval couldn't sync.",
                action: null,
              },
            }
          : { message: null }
      );
    },

    /**
     * Says a result line (messages spec §9.6) in the status line `textEl`,
     * and puts its one button in `actionsEl`; with no `line`, says `text`
     * and clears the button. The line's `data-status` and `data-reason` name
     * which result it is.
     *
     * @param {Element} textEl A status line (`_statusLine`).
     * @param {Element} actionsEl The `.sval-result-actions` after it, in
     *   the same `.sval-result`.
     * @param {object|null} line `{ status, reason, text, action }`, as
     *   `SvalPanelModel.pairingLine` answers.
     * @param {object} [options]
     * @param {string} [options.text] The plain status, when `line` is null.
     * @param {Function} [options.retry] What the line's Try Again or Allow
     *   Access runs: the act whose result the line is.
     */
    _showResult(textEl, actionsEl, line, { text = "", retry = null } = {}) {
      ui._say(textEl, line ? line.text : text);
      if (line) {
        textEl.dataset.status = line.status;
      } else {
        delete textEl.dataset.status;
      }
      textEl.dataset.reason = line?.reason ?? "";
      const action = line?.action;
      if (!action) {
        actionsEl.replaceChildren();
        return;
      }
      const button = htmlElement(
        document,
        "sval-button",
        { dataset: { command: action.command } },
        action.label
      );
      button.addEventListener("click", () =>
        this._runResultAction(action.command, button, retry, line.text)
      );
      actionsEl.replaceChildren(button);
    },

    /**
     * Acts on a result line's button.
     *
     * @param {string} command One of `pairingLine`'s commands, or
     *   `"offerCode"`.
     * @param {Element} button The button pressed.
     * @param {Function|null} retry What `"tryAgain"` runs.
     * @param {string} text The line the button is on.
     */
    async _runResultAction(command, button, retry, text) {
      switch (command) {
        case "tryAgain":
          retry?.();
          return;
        case "chooseSharedFolder":
          window.SvalDevicesSettings.focusSection("storage");
          this.chooseFolder();
          return;
        case "offerCode":
          window.SvalPairingSettings.choosePath("offer");
          window.SvalPairingSettings.beginOffer();
          return;
        case "sendReport":
          await this._sendReport(button, text);
      }
    },

    /**
     * Send Report…: the feedback form, with the failure and the sync
     * indicator's state as its context (feedback spec §2).
     *
     * @param {Element} button
     * @param {string} text The failure's line.
     */
    async _sendReport(button, text) {
      const shown = profilePanel()?.syncIndicator();
      const state = shown
        ? [shown.severity, shown.title].filter(Boolean).join(", ")
        : lazy.SvalPanelModel.ON_THIS_DEVICE_ONLY;
      await lazy.SvalFeedbackForm.report(
        button,
        window.browsingContext.topChromeWindow,
        `${text} Sync: ${state}.`
      );
    },
  };

  window.SvalStorageSettings = SvalStorageSettings;
}
