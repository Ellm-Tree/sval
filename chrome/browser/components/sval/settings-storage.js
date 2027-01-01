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
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings-sync.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    CLOUDS: "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs",
    AppConstants: "resource://gre/modules/AppConstants.sys.mjs",
    ASKED_PREF: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    FileUtils: "resource://gre/modules/FileUtils.sys.mjs",
    iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
    SvalCritical: "moz-src:///browser/components/sval/SvalCritical.sys.mjs",
    SvalDirect: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    SvalCloudSignIn:
      "moz-src:///browser/components/sval/SvalCloudSignIn.sys.mjs",
    SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
    SvalFeedbackForm:
      "moz-src:///browser/components/sval/SvalFeedbackForm.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalRemoteFolder:
      "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs",
    SvalSecretStore:
      "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs",
    SvalSyncState: "moz-src:///browser/components/sval/SvalSyncState.sys.mjs",
    describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  });

  /** How long the cloud folder browser waits for a folder's listing. */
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
    return text("settings-sync-reveal", {
      platform: lazy.AppConstants.platform,
    });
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
     * The cloud folder browser's state while its dialog is open: the
     * provider (a key of `CLOUDS`), the refresh token it lists with, and the
     * folder it shows, `/`-separated and empty for the top of the user's
     * files.
     */
    _cloud: null,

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
        webDavDialog: byId("sval-webdav-dialog"),
        webDavTitle: byId("sval-webdav-dialog-title"),
        webDavForm: byId("sval-webdav-form"),
        webDavAddress: byId("sval-webdav-address"),
        webDavUser: byId("sval-webdav-user"),
        webDavPassword: byId("sval-webdav-password"),
        webDavWorking: byId("sval-webdav-working"),
        webDavWorkingText: byId("sval-webdav-working-text"),
        webDavProblem: byId("sval-webdav-problem"),
        webDavCancel: byId("sval-webdav-cancel"),
        webDavConnect: byId("sval-webdav-connect"),
        serverDialog: byId("sval-server-dialog"),
        serverForm: byId("sval-server-form"),
        serverHost: byId("sval-server-host"),
        serverShare: byId("sval-server-share"),
        serverUser: byId("sval-server-user"),
        serverPassword: byId("sval-server-password"),
        cloudTitle: byId("sval-cloud-dialog-title"),
        cloudDialog: byId("sval-cloud-dialog"),
        cloudUp: byId("sval-cloud-up"),
        cloudPlace: byId("sval-cloud-place"),
        cloudFolders: byId("sval-cloud-folders"),
        cloudMessage: byId("sval-cloud-message"),
        cloudSpinner: byId("sval-cloud-spinner"),
        cloudStatus: byId("sval-cloud-status"),
        cloudKeychain: byId("sval-cloud-keychain"),
        cloudUse: byId("sval-cloud-use"),
        cloudNew: byId("sval-cloud-new"),
        cloudRetry: byId("sval-cloud-retry"),
        cloudNewForm: byId("sval-cloud-new-form"),
        cloudNewName: byId("sval-cloud-new-name"),
        cloudNewCreate: byId("sval-cloud-new-create"),
        cloudNewProblem: byId("sval-cloud-new-problem"),
        storageWorking: byId("sval-storage-working"),
        storageWorkingText: byId("sval-storage-working-text"),
        beforeUpdate: byId("sval-before-update"),
        beforeUpdateRestore: byId("sval-before-update-restore"),
        serverWorking: byId("sval-server-working"),
        serverWorkingText: byId("sval-server-working-text"),
        serverProblem: byId("sval-server-problem"),
        serverCancel: byId("sval-server-cancel"),
        serverConnect: byId("sval-server-connect"),
        cloudWorking: byId("sval-cloud-working"),
        cloudWorkingText: byId("sval-cloud-working-text"),
        cloudProblem: byId("sval-cloud-problem"),
        cloudCancel: byId("sval-cloud-cancel"),
      };
      this._els.folderReveal.textContent = revealLabel();
      // The Keychain asks as the sign-in is saved, so the dialog says so
      // first.
      this._els.cloudKeychain.querySelector(".sval-keychain-note").textContent =
        lazy.SvalRemoteFolder.keychainNote();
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
      this._els.cloudUp.addEventListener("click", () => {
        const folder = this._cloud?.folder ?? "";
        if (!folder) {
          this._backToServer();
          return;
        }
        this._browseCloud(folder.split("/").slice(0, -1).join("/"));
      });
      this._els.cloudDialog.addEventListener("close", () => {
        // The event comes after close() returns, and the browser may be open
        // on another folder by then.
        if (this._els.cloudDialog.open) {
          return;
        }
        this._cloud = null;
        // Back to the server's form is on its way with it still typed.
        if (!this._els.serverDialog.open) {
          this._els.serverPassword.value = "";
        }
        if (!this._els.webDavDialog.open) {
          this._els.webDavPassword.value = "";
        }
      });
      this._els.cloudUse.addEventListener("click", () =>
        this._useCloudFolder()
      );
      this._els.cloudRetry.addEventListener("click", () =>
        this._browseCloud(this._cloud?.folder ?? "")
      );
      this._els.cloudNew.addEventListener("click", () =>
        this._nameCloudFolder()
      );
      this._els.cloudNewForm.addEventListener("submit", event => {
        event.preventDefault();
        this._makeCloudFolder();
      });
      // Escape gives up the name, and closes the dialog when none is asked.
      this._els.cloudNewForm.addEventListener("keydown", event => {
        if (event.key === "Escape") {
          event.preventDefault();
          event.stopPropagation();
          this._els.cloudNewForm.hidden = true;
          this._els.cloudNew.focus();
        }
      });
      this._els.serverForm.addEventListener("submit", event => {
        event.preventDefault();
        this._connectServerFolder();
      });
      this._els.webDavForm.addEventListener("submit", event => {
        event.preventDefault();
        this._connectWebDav();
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
        ok: text("settings-sync-stop-confirm"),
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
      // Unchanged text is left alone: this redraws on every pass Sval
      // runs, and assigning `textContent` replaces the text node whether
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
        case "choose:dropbox":
        case "choose:onedrive":
        case "choose:googledrive":
          this._els.locationDialog.close();
          return this.chooseCloudFolder(command.slice("choose:".length));
        case "choose:webdav":
        case "choose:nextcloud":
          this._els.locationDialog.close();
          return this.chooseWebDavFolder(command.slice("choose:".length));
        case "chooseInUse":
          return this.runSyncCommand(
            { folder: "chooseLocal", smb: "chooseSmb" }[via] ?? `choose:${via}`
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
      // The Keychain asks as Use this folder saves the sign-in, so the dialog
      // says so first, on a Mac whose secrets the system store keeps or will.
      this._els.cloudKeychain.hidden =
        lazy.AppConstants.platform !== "macosx" || inProfile;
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
        title: text("settings-sync-restore-update-title"),
        body: text("settings-sync-restore-update-body"),
        ok: text("settings-sync-restore-update-confirm"),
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
        title: text("settings-sync-restore-update-no-restart-title"),
        body: text("settings-sync-restore-update-no-restart-body"),
        primary: text("settings-sync-restore-update-no-restart-ok"),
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
              text: text("settings-sync-set-up-again-done"),
              action: {
                label: text("settings-sync-set-up-again-add-device"),
                command: "offerCode",
              },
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
        title: text("settings-sync-restore-title"),
        body: text("settings-sync-restore-body", { folder: name }),
        field: {
          label: text("settings-sync-restore-field"),
          validate: typed =>
            lazy.SvalPanelModel.fromBackupCode(typed)
              ? ""
              : text("settings-sync-restore-invalid"),
        },
        primary: text("settings-sync-restore-confirm"),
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
      dialog.update({
        state: "checking",
        warning: text("settings-sync-restore-checking"),
        waiting: true,
      });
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
        text("settings-sync-folder-picker-title"),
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
      els.serverUser.value = current?.username ?? "";
      els.serverPassword.value = "";
      ui._say(els.serverProblem, "");
      // Connect closes it once Sval reaches the server
      // (`_connectServerFolder`).
      ui._openModal(els.serverDialog);
      (current ? els.serverPassword : els.serverHost).focus();
    },

    /**
     * Opens the folder browser on the share the server dialog names, once the
     * server answers with the password it was given. Until then the dialog
     * stays open with everything typed, and says why it couldn't.
     */
    async _connectServerFolder() {
      const els = this._els;
      const panel = profilePanel();
      const { parseSmbRoot, smbRoot } = lazy.SvalRemoteFolder;
      const top = smbRoot({
        server: els.serverHost.value,
        share: els.serverShare.value,
        username: els.serverUser.value,
      });
      if (!top || !panel) {
        els.serverHost.focus();
        return;
      }
      const auth = { password: els.serverPassword.value };
      const reached = await this._workInDialog(
        "server",
        top,
        [
          els.serverHost,
          els.serverShare,
          els.serverUser,
          els.serverPassword,
          els.serverCancel,
          els.serverConnect,
        ],
        () => this._unreached(top, auth)
      );
      if (!reached) {
        return;
      }
      // The folder in use, when it is in this share.
      const { host, port, share } = parseSmbRoot(top);
      const inUse = parseSmbRoot(panel.sharedRootSetting());
      const same =
        inUse?.host === host && inUse.port === port && inUse.share === share;
      els.serverDialog.close();
      await this._openBrowser({
        service: null,
        form: "smb",
        top,
        auth,
        folder: same ? inUse.folder : "",
        title: text("settings-sync-browser-title-server", { host }),
      });
    },

    /** From the top of a server's folders back to the form that named it. */
    _backToServer() {
      const els = this._els;
      const webDav = this._cloud?.form === "webdav";
      ui._openModal(webDav ? els.webDavDialog : els.serverDialog);
      els.cloudDialog.close();
      (webDav ? els.webDavAddress : els.serverHost).focus();
    },

    /**
     * Asks where a folder on a WebDAV server is and the sign-in for it, or
     * where a Nextcloud is, filled in with the folder in use when it is one.
     * A Nextcloud in use opens at its folder, signed in as it is.
     *
     * @param {string} service `webdav` or `nextcloud`.
     */
    async chooseWebDavFolder(service) {
      if (isPrivateOnly() || !profilePanel()) {
        return;
      }
      const els = this._els;
      const chosen = profilePanel().sharedRootSetting();
      const { parseWebDavRoot, webDavRoot } = lazy.SvalRemoteFolder;
      const inUse = parseWebDavRoot(chosen);
      const current = inUse?.service === service ? inUse : null;
      const nextcloud = service === "nextcloud";
      const kept =
        current && nextcloud
          ? await lazy.SvalRemoteFolder.authFor(chosen).catch(() => null)
          : null;
      if (kept) {
        await this._openBrowser({
          service,
          top: webDavRoot({ ...current, folder: "" }),
          auth: kept,
          folder: current.folder,
          title: text("settings-sync-browser-title-cloud", {
            service: "Nextcloud",
          }),
        });
        return;
      }
      els.webDavDialog.dataset.service = service;
      ui._setText(
        els.webDavTitle,
        text(
          nextcloud
            ? "settings-sync-connect-nextcloud-title"
            : "settings-sync-connect-webdav-title"
        )
      );
      for (const field of [els.webDavUser, els.webDavPassword]) {
        field.hidden = nextcloud;
        field.previousElementSibling.hidden = nextcloud;
      }
      els.webDavAddress.placeholder = nextcloud
        ? "cloud.example.com"
        : "nas.example.com/webdav";
      els.webDavAddress.value = current
        ? [current.host, !nextcloud && current.folder].filter(Boolean).join("/")
        : "";
      els.webDavUser.value = current?.username ?? "";
      els.webDavPassword.value = "";
      ui._say(els.webDavProblem, "");
      ui._openModal(els.webDavDialog);
      (current && !nextcloud ? els.webDavPassword : els.webDavAddress).focus();
    },

    /**
     * Opens the folder browser on the server the WebDAV dialog names, once
     * the server takes the sign-in. Until then the dialog stays open with
     * everything typed, and says why it couldn't.
     */
    async _connectWebDav() {
      const els = this._els;
      const { service } = els.webDavDialog.dataset;
      const { serverAddress, webDavRoot } = lazy.SvalRemoteFolder;
      const address = serverAddress(els.webDavAddress.value);
      if (!address) {
        els.webDavAddress.focus();
        return;
      }
      const { host, path } = address;
      let at = null;
      const reached = await this._workInDialog(
        "webDav",
        webDavRoot({ service: "webdav", host }),
        [
          els.webDavAddress,
          els.webDavUser,
          els.webDavPassword,
          els.webDavCancel,
          els.webDavConnect,
        ],
        async () => {
          if (service === "nextcloud") {
            try {
              at = await this._signInToNextcloud(address);
              return null;
            } catch (err) {
              return lazy.SvalCloudSignIn.nextcloudProblem(err, host);
            }
          }
          const username = els.webDavUser.value.trim();
          at = {
            top: webDavRoot({ service, host, folder: path, username }),
            auth: { password: els.webDavPassword.value },
          };
          return this._unreached(at.top, at.auth);
        }
      );
      // A sign-in given up says nothing, and leaves the dialog as it was.
      if (!reached || !at) {
        return;
      }
      els.webDavDialog.close();
      await this._openBrowser({
        service: service === "nextcloud" ? service : null,
        form: "webdav",
        ...at,
        folder: "",
        title:
          service === "nextcloud"
            ? text("settings-sync-browser-title-cloud", {
                service: "Nextcloud",
              })
            : text("settings-sync-browser-title-server", { host }),
      });
    },

    /**
     * @param {{host: string, path: string}} address The Nextcloud's.
     * @returns {Promise<{top: string, auth: object}>} the top of the user's
     *   files there, and the sign-in for it.
     */
    async _signInToNextcloud(address) {
      const { password, ...where } =
        await lazy.SvalCloudSignIn.signInToNextcloud(address);
      const top = lazy.SvalRemoteFolder.webDavRoot({
        service: "nextcloud",
        ...where,
      });
      return { top, auth: { password } };
    },

    /**
     * Signs in again to the provider the folder browser shows, whose sign-in
     * is no longer accepted.
     *
     * @param {object} state The browser's.
     * @returns {Promise<boolean>} whether it is signed in.
     */
    async _signInAgain(state) {
      if (state.service !== "nextcloud") {
        const refreshToken = await this._signInToCloud(state.service);
        if (refreshToken) {
          state.auth = { refreshToken };
        }
        return !!refreshToken;
      }
      const { host, base } = lazy.SvalRemoteFolder.parseWebDavRoot(state.top);
      try {
        Object.assign(
          state,
          await this._signInToNextcloud({ host, path: base })
        );
        return true;
      } catch (err) {
        const message = lazy.SvalCloudSignIn.nextcloudProblem(err, host);
        if (message) {
          this._showStorageReport({ message });
        }
        return false;
      }
    },

    /**
     * @param {string} root An SMB or cloud folder.
     * @param {object} auth Its sign-in.
     * @returns {Promise<?string>} why Sval can't reach it, or null.
     */
    async _unreached(root, auth) {
      const unreached = await lazy.SvalRemoteFolder.reachProblem(
        root,
        auth,
        Date.now() + LISTING_MS
      );
      return unreached?.text ?? null;
    },

    /**
     * Shows in the server dialog or the folder browser that a folder is being
     * reached, holding `controls` meanwhile. What went wrong is said in the
     * dialog, which stays open.
     *
     * @param {string} kind `server`, `webDav` or `cloud`, which names the dialog's
     *   lines.
     * @param {string} root The folder.
     * @param {Element[]} controls What the dialog holds while it works.
     * @param {Function} work Resolves to what went wrong, or to null.
     * @returns {Promise<boolean>} whether nothing did, with the dialog still
     *   open.
     */
    async _workInDialog(kind, root, controls, work) {
      const els = this._els;
      const dialog = els[`${kind}Dialog`];
      const working = els[`${kind}Working`];
      const problem = els[`${kind}Problem`];
      ui._say(problem, "");
      const where = lazy.SvalRemoteFolder.remoteServerName(root);
      ui._setText(
        els[`${kind}WorkingText`],
        text("settings-sync-connecting", { where })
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
        said = await work();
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
     * Opens the folder browser at the provider's folder in use, signed in as
     * it is, or signs in first and opens it at the top of the user's files.
     *
     * @param {string} service A key of `CLOUDS`.
     */
    async chooseCloudFolder(service) {
      if (isPrivateOnly() || !profilePanel()) {
        return;
      }
      const chosen = profilePanel().sharedRootSetting();
      const inUse = lazy.SvalRemoteFolder.parseCloudRoot(chosen);
      const current = inUse?.service === service ? inUse : null;
      const kept = current
        ? await lazy.SvalRemoteFolder.authFor(chosen).catch(() => null)
        : null;
      let token = kept?.refreshToken;
      if (!token) {
        token = await this._signInToCloud(service);
        if (!token) {
          return;
        }
      }
      await this._openBrowser({
        service,
        top: lazy.SvalRemoteFolder.cloudRoot(service, ""),
        auth: { refreshToken: token },
        folder: current?.folder ?? "",
        title: text("settings-sync-browser-title-cloud", {
          service: lazy.CLOUDS[service],
        }),
      });
    },

    /**
     * Opens the folder browser.
     *
     * @param {object} at What it browses.
     * @param {?string} at.service A key of `CLOUDS`, `nextcloud`, or null for
     *   a server the user typed a sign-in for.
     * @param {string} [at.form] The form Back goes to from the top, `smb` or
     *   `webdav`.
     * @param {string} at.top The share, or the top of the user's files.
     * @param {object} at.auth The sign-in for it.
     * @param {string} at.folder Where it opens, `/`-separated below `top`.
     * @param {string} at.title
     */
    async _openBrowser({ title, ...at }) {
      this._cloud = at;
      ui._setText(this._els.cloudTitle, title);
      ui._say(this._els.cloudProblem, "");
      ui._openModal(this._els.cloudDialog);
      await this._browseCloud(at.folder);
    },

    /**
     * Signs in to a cloud provider in a page of its own (`SvalCloudSignIn`).
     *
     * @param {string} service A key of `CLOUDS`.
     * @returns {Promise<?string>} the refresh token, or null when the user
     *   gave up or the provider refused.
     */
    async _signInToCloud(service) {
      const button = document.getElementById(`sval-storage-${service}`);
      button.disabled = true;
      try {
        return await lazy.SvalCloudSignIn.signIn(service);
      } catch (err) {
        if (err?.name !== "SignInCancelled") {
          lazy.SvalLog.warn(
            `signing in to ${service} failed: ${lazy.SvalLog.errorName(err)}`
          );
          this._showStorageReport({
            message: text("settings-sync-sign-in-failed", {
              service: lazy.CLOUDS[service],
            }),
          });
        }
        return null;
      } finally {
        button.disabled = false;
      }
    },

    /**
     * Shows the folders in `folder` of the share or the user's files. A
     * provider's token no longer accepted is replaced by signing in again.
     *
     * @param {string} folder `/`-separated, empty for the top.
     */
    async _browseCloud(folder) {
      const els = this._els;
      const state = this._cloud;
      if (!state) {
        return;
      }
      state.folder = folder;
      let root = lazy.SvalRemoteFolder.remoteJoin(state.top, folder);
      els.cloudPlace.textContent = lazy.SvalRemoteFolder.folderTrail(root);
      els.cloudPlace.dataset.folder = folder;
      els.cloudUp.disabled = !folder && !state.form;
      els.cloudUse.disabled = true;
      els.cloudNew.disabled = true;
      els.cloudNewForm.hidden = true;
      ui._say(els.cloudProblem, "");
      els.cloudFolders.replaceChildren();
      this._cloudSays("working", text("settings-sync-browser-loading"));
      const list = () =>
        lazy.SvalRemoteFolder.listFolders(root, state.auth, LISTING_MS, () => {
          if (this._cloud !== state || state.folder !== folder) {
            return false;
          }
          this._cloudSays(
            "working",
            text("settings-sync-browser-setting-up", {
              service: lazy.CLOUDS[state.service],
            })
          );
          return true;
        });
      let answer = await list();
      if (
        answer.error === "SignInError" &&
        state.service &&
        this._cloud === state
      ) {
        if (!(await this._signInAgain(state))) {
          els.cloudDialog.close();
          return;
        }
        root = lazy.SvalRemoteFolder.remoteJoin(state.top, folder);
        answer = await list();
      }
      // A later click, or a closed dialog, has moved on from this listing.
      if (this._cloud !== state || state.folder !== folder) {
        return;
      }
      if (!answer.reachable) {
        this._cloudSays(
          "failed",
          lazy.SvalRemoteFolder.problemOf(root, answer).text
        );
        return;
      }
      this._cloudListed(answer.folders.length);
      els.cloudFolders.replaceChildren(
        ...answer.folders.map(child => {
          const open = htmlElement(
            document,
            "sval-button",
            {
              type: "quiet",
              className: "sval-cloud-folder",
              icon: lazy.iconURL("folder"),
            },
            child
          );
          open.addEventListener("click", () =>
            this._browseCloud(folder ? `${folder}/${child}` : child)
          );
          return htmlElement(document, "sval-row", {}, open);
        })
      );
      els.cloudUse.disabled = false;
      els.cloudNew.disabled = false;
    },

    /**
     * Shows a message in place of the browser's folders, or the folders.
     *
     * @param {string} state `list` for the folders, `working`, `empty` or
     *   `failed`, which can be tried again.
     * @param {string} [words] The message.
     */
    _cloudSays(state, words = "") {
      const els = this._els;
      els.cloudFolders.hidden = state !== "list";
      els.cloudMessage.hidden = state === "list";
      els.cloudMessage.dataset.state = state;
      els.cloudSpinner.hidden = state !== "working";
      els.cloudRetry.hidden = state !== "failed";
      els.cloudStatus.textContent = words;
    },

    /**
     * Shows the folders listed, or that there are none.
     *
     * @param {number} count How many there are.
     */
    _cloudListed(count) {
      if (count) {
        this._cloudSays("list");
        return;
      }
      const { service, folder } = this._cloud;
      this._cloudSays(
        "empty",
        service === "googledrive" && !folder
          ? text("settings-sync-browser-empty-googledrive")
          : text("settings-sync-browser-empty")
      );
    },

    /** Asks for the name of a folder to make in the one the browser shows. */
    _nameCloudFolder() {
      const els = this._els;
      els.cloudNewForm.hidden = false;
      els.cloudNewProblem.textContent = "";
      els.cloudNewName.value = text("settings-sync-browser-new-folder-name");
      els.cloudNewName.focus();
    },

    /**
     * Makes the folder named in the one the browser shows, which stays open
     * with focus on the new folder in its list.
     */
    async _makeCloudFolder() {
      const els = this._els;
      const state = this._cloud;
      const name = els.cloudNewName.value.trim();
      if (!state || !name) {
        return;
      }
      const { top, folder, auth } = state;
      const made = folder ? `${folder}/${name}` : name;
      const controls = [
        els.cloudNewName,
        els.cloudNewCreate,
        els.cloudUp,
        els.cloudUse,
        els.cloudNew,
      ];
      controls.forEach(control => (control.disabled = true));
      els.cloudNewForm.hidden = true;
      ui._say(els.cloudProblem, "");
      this._cloudSays(
        "working",
        text("settings-sync-browser-creating", { name })
      );
      const problem = await lazy.SvalRemoteFolder.makeFolder({
        top,
        folder: made,
        auth,
        deadline: Date.now() + LISTING_MS,
      });
      controls.forEach(control => (control.disabled = false));
      els.cloudUp.disabled = !folder && !state.form;
      if (this._cloud !== state || state.folder !== folder) {
        return;
      }
      if (problem) {
        this._cloudListed(els.cloudFolders.children.length);
        els.cloudNewForm.hidden = false;
        els.cloudNewProblem.textContent = problem.text;
        els.cloudNewName.focus();
        return;
      }
      await this._browseCloud(folder);
      if (this._cloud === state && state.folder === folder) {
        const row = [
          ...els.cloudFolders.querySelectorAll(".sval-cloud-folder"),
        ].find(open => open.textContent === name);
        (row ?? els.cloudNew).focus();
      }
    },

    /**
     * Has the panel share through the folder the browser shows, once the
     * server or provider answers for it and its sign-in is kept. Until then
     * the dialog stays open at that folder, and says why it couldn't.
     */
    async _useCloudFolder() {
      const els = this._els;
      const state = this._cloud;
      const panel = profilePanel();
      if (!state || !panel) {
        return;
      }
      const { service, auth } = state;
      const root = lazy.SvalRemoteFolder.remoteJoin(state.top, state.folder);
      const kept = await this._workInDialog(
        "cloud",
        root,
        [
          els.cloudUp,
          els.cloudNew,
          els.cloudFolders,
          els.cloudCancel,
          els.cloudUse,
        ],
        async () =>
          (await this._unreached(root, auth)) ??
          (await this._keepSignIn(root, auth, service))
      );
      els.cloudUp.disabled = !state.folder && !state.form;
      if (!kept || this._cloud !== state) {
        return;
      }
      els.cloudDialog.close();
      await this._useFolder(panel, root);
    },

    /**
     * Keeps a folder's sign-in.
     *
     * @param {string} root The folder.
     * @param {object} auth Its sign-in (`SvalRemoteFolder.keepSignIn`).
     * @param {?string} service As the folder browser's.
     * @returns {Promise<?string>} why it couldn't be kept, or null.
     */
    async _keepSignIn(root, auth, service) {
      try {
        await lazy.SvalRemoteFolder.keepSignIn(root, auth);
        return null;
      } catch (err) {
        lazy.SvalLog.warn(
          `keeping a sign-in failed: ${lazy.SvalLog.errorName(err)}`
        );
        return service
          ? text("settings-sync-sign-in-not-saved", {
              service: lazy.SvalRemoteFolder.remoteServerName(root),
            })
          : text("settings-sync-password-not-saved");
      }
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
          message: text("settings-sync-folder-not-changed"),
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
        this._showStorageReport({
          message: text("settings-sync-folder-not-opened"),
        });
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
                text: text("settings-sync-sync-failed"),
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
    _showResult(
      textEl,
      actionsEl,
      line,
      { text: plain = "", retry = null } = {}
    ) {
      ui._say(textEl, line ? line.text : plain);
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
     * @param {string} said The line the button is on.
     */
    async _runResultAction(command, button, retry, said) {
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
          await this._sendReport(button, said);
      }
    },

    /**
     * Send Report…: the feedback form, with the failure and the sync
     * indicator's state as its context (feedback spec §2).
     *
     * @param {Element} button
     * @param {string} said The failure's line.
     */
    async _sendReport(button, said) {
      const shown = profilePanel()?.syncIndicator();
      const state = shown
        ? [shown.severity, shown.title].filter(Boolean).join(", ")
        : text("settings-sync-report-on-this-device-only");
      await lazy.SvalFeedbackForm.report(
        button,
        window.browsingContext.topChromeWindow,
        text("settings-sync-report-context", { failure: said, state })
      );
    },
  };

  window.SvalStorageSettings = SvalStorageSettings;
}
