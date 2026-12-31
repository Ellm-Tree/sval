/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Password manager and Security keys cards in Privacy and protection,
 * as `SvalPasswordsSettings`. Choosing a password manager calls
 * `SvalPasswordManager`, the module first run calls, so the answer is
 * applied one way however it was reached.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const ui = window.SvalSettingsUI;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalPasswordManager:
      "moz-src:///browser/components/sval/SvalPasswordManager.sys.mjs",
  });

  const SvalPasswordsSettings = {
    /** The cards' elements, found by `init`. */
    _els: null,

    /**
     * Finds and wires the Password manager and Security keys cards, and
     * draws the manager first run chose.
     */
    init() {
      const byId = id => document.getElementById(id);
      this._els = {
        passwordManager: byId("sval-password-manager"),
        passwordManagerStatus: byId("sval-password-manager-status"),
        passwordManagerSave: byId("sval-password-manager-save"),
        securityKeys: byId("sval-security-keys"),
        securityKeysOpen: byId("sval-security-keys-open"),
      };
      this._buildPasswordManagers();
      this._els.securityKeys.hidden = !(
        "@mozilla.org/network/protocol/about;1?what=webauthn" in Cc
      );
      this._els.securityKeysOpen.addEventListener("click", () =>
        window.browsingContext.topChromeWindow?.openTrustedLinkIn(
          "about:webauthn",
          "tab"
        )
      );
      this._describePasswordManager();
      // First run's answer can change in another window, and coming back to
      // the tab is when the page shows it.
      window.addEventListener("focus", () => this._describePasswordManager());
    },

    /**
     * One option per manager this platform is offered, and "None of these",
     * with a button that applies the choice. Choosing installs an extension,
     * so an option only selects: arrowing through the group passes over
     * every manager, checking each option it passes.
     */
    _buildPasswordManagers() {
      const { SvalPasswordManager } = lazy;
      const group = this._els.passwordManager;
      group.append(
        ...SvalPasswordManager.choices().map(key =>
          htmlElement(
            document,
            "sval-choice-option",
            { value: key },
            SvalPasswordManager.managerFor(key)?.name ??
              text("settings-passwords-none")
          )
        )
      );
      group.addEventListener("change", () => {
        ui._say(this._els.passwordManagerStatus, "");
        this._describePasswordManagerSave();
      });
      this._els.passwordManagerSave.addEventListener("click", () => {
        if (group.selectedOption) {
          this.choosePasswordManager(group.value);
        }
      });
    },

    _describePasswordManager() {
      // A choice being saved stays chosen.
      if (this._els.passwordManager.hasAttribute("data-saving")) {
        return;
      }
      ui._selectRadio(
        "sval-password-manager",
        lazy.SvalPasswordManager.current()
      );
      this._describePasswordManagerSave();
    },

    /**
     * The button says what it does: Add extension for a manager, Save for
     * none, which installs nothing. It is off only while a choice is being
     * saved, and when nothing is chosen or to be chosen. Choosing the current
     * manager again installs its extension again after the user removed it.
     */
    _describePasswordManagerSave() {
      const { SvalPasswordManager } = lazy;
      const chosen =
        this._els.passwordManager.selectedOption?.value ??
        SvalPasswordManager.NONE;
      const installs = !!SvalPasswordManager.managerFor(chosen);
      this._els.passwordManagerSave.dataset.action = installs
        ? "install"
        : "save";
      ui._setText(
        this._els.passwordManagerSave,
        installs
          ? text("settings-passwords-add-extension")
          : text("settings-passwords-save")
      );
      this._els.passwordManagerSave.disabled =
        this._els.passwordManager.hasAttribute("data-saving") ||
        (chosen === SvalPasswordManager.NONE &&
          SvalPasswordManager.current() === SvalPasswordManager.NONE);
    },

    /**
     * Records the password manager and installs its extension when it is
     * absent (spec §7.3). An install that fails keeps the choice and says so.
     *
     * @param {string} key One of `SvalPasswordManager.choices()`.
     */
    async choosePasswordManager(key) {
      const { SvalPasswordManager } = lazy;
      const group = this._els.passwordManager;
      const status = this._els.passwordManagerStatus;
      group.toggleAttribute("data-saving", true);
      this._describePasswordManagerSave();
      ui._say(
        status,
        SvalPasswordManager.managerFor(key)
          ? text("settings-passwords-adding")
          : ""
      );
      let said;
      try {
        const result = await SvalPasswordManager.choose(key);
        said = result?.failed
          ? text("settings-passwords-install-failed")
          : text("settings-passwords-saved");
      } catch (err) {
        lazy.SvalLog.warn(
          `the password manager was not set: ${lazy.SvalLog.errorName(err)}`
        );
        said = text("settings-passwords-failed");
      }
      group.removeAttribute("data-saving");
      ui._say(status, said);
      this._describePasswordManagerSave();
    },
  };

  window.SvalPasswordsSettings = SvalPasswordsSettings;
}
