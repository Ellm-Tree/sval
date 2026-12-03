/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Sync and devices category's Devices section, as
 * `SvalDevicesSettings`: this device's name and the other devices'. It
 * also shows the parts of the category an address names, and turns the
 * category's controls off while every window is private.
 *
 * `settings-page.mjs` loads this as a classic script into Settings, after
 * the Sync card's and Add a device's scripts, whose parts it shows.
 */

"use strict";

{
  const ui = window.SvalSettingsUI;
  const { isPrivateOnly, prefSetting } = window.SvalSettingsHelpers;

  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    DEVICE_NAME_PREF:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    DEVICE_NAMES_TOPIC:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    SvalDeviceNames:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    computerName: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  });

  /** Sync and devices' category. */
  const CATEGORY = "devices";

  /** The parts of the category an address names. */
  const PARTS = new Set([
    "storage",
    "offer",
    "claim",
    "change",
    "choose",
    "top",
  ]);

  const SvalDevicesSettings = {
    /** The Devices section's elements, found by `init`. */
    _els: null,

    /**
     * Finds and wires the other devices' names, and shows the parts of the
     * category an address names.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      this._els = {
        heading: byId(`sval-pane-${CATEGORY}-title`),
        deviceList: byId("sval-device-list"),
        deviceEmpty: byId("sval-device-empty"),
      };
      lifetime.topic(lazy.DEVICE_NAMES_TOPIC, () =>
        this._describeOtherDevices()
      );
      this._describeOtherDevices();
      if (isPrivateOnly()) {
        this._showPrivateOnly();
      }
      window.SvalSettingsPage.registerParts(CATEGORY, {
        show: part => this._showPart(part),
      });
    },

    /**
     * Turns off every control of Sync and devices, its dialogs' included:
     * storage, syncing, pairing and the device's name have nothing to act
     * on. The Sync card's state says why (`SvalPanelModel.syncPage`). The
     * device name's setting is disabled too, so a redraw keeps it off.
     */
    _showPrivateOnly() {
      const controls =
        "button, input, sval-button, sval-field, sval-switch, sval-select, sval-choice";
      const storage = window.SvalStorageSettings._els;
      // Disabled rather than `inert`, which would hide the card's state from
      // a screen reader too.
      for (const control of [
        ...(document
          .getElementById(`sval-pane-${CATEGORY}`)
          ?.querySelectorAll(controls) ?? []),
        ...[
          storage.locationDialog,
          storage.dropboxDialog,
          storage.serverDialog,
        ].flatMap(dialog => [...dialog.querySelectorAll(controls)]),
      ]) {
        control.disabled = true;
      }
    },

    /**
     * Shows the part of Sync and devices an address names: `"offer"`,
     * `"claim"` or `"storage"` put the caret on the device flow, the code
     * field or the folder's way forward; `"change"` and `"choose"` run the
     * Sync card's Change… and Choose folder…; `"top"` or nothing lands on
     * the category's title, which the page does itself.
     *
     * @param {?string} part
     */
    _showPart(part) {
      const storage = window.SvalStorageSettings;
      const page = storage._page;
      if (part === "offer" && page?.addDevice) {
        window.SvalPairingSettings._els.pairingOpen.focus();
      } else if (part === "claim" && page?.primary?.command === "enterCode") {
        storage.runSyncCommand("enterCode");
      } else if (part === "change" && page?.location) {
        // The footer's Change… and Choose another folder… do what the Sync
        // card's do, in every state with a folder chosen.
        storage.runSyncCommand("changeLocation");
      } else if (
        part === "choose" &&
        page?.primary?.command === "chooseInUse"
      ) {
        storage.runSyncCommand("chooseInUse");
      } else if (part && part !== "top") {
        // The state's own way forward, else the folder's.
        const els = storage._els;
        (
          els.syncButtons.querySelector("sval-button") ??
          (els.storageChange.hidden ? els.storageChoose : els.storageChange)
        ).focus();
      } else if (part === "top") {
        this._els.heading.focus();
      }
    },

    /**
     * Shows the part of Sync and devices `which` names, with the caret
     * there. The panel calls this on a settings tab that is already open.
     *
     * @param {string} [which] `"claim"`, `"offer"`, `"storage"`, or anything
     *   else, or nothing, for the category's title.
     */
    focusSection(which) {
      const part = PARTS.has(which) ? which : "top";
      window.SvalSettingsPage.go(`${CATEGORY}-${part}`);
    },

    /** The names the other devices published, or that there are none. */
    _describeOtherDevices() {
      const { deviceList, deviceEmpty } = this._els;
      const others = lazy.SvalDeviceNames.others();
      const shown = [...deviceList.children].map(row => row.textContent);
      if (shown.join("\n") !== others.join("\n")) {
        deviceList.replaceChildren(
          ...others.map(name => ui._el("sval-row", {}, name))
        );
      }
      deviceList.hidden = !others.length;
      if (!others.length !== !!deviceEmpty.firstChild) {
        deviceEmpty.replaceChildren(
          ...(others.length
            ? []
            : [
                ui._emptyState(
                  "No other devices",
                  "Devices you add show in this list."
                ),
              ])
        );
      }
    },

    /**
     * Declares the Devices section: this device's name, the other devices'
     * names, and Add a device's flow, the last two Sval's own parts.
     */
    register() {
      const { Preferences, SettingGroupManager, SvalSettingsPage } = window;
      // Other devices show the name beside the agent Workspaces that came
      // from this one. It is device-local, and this device alone publishes
      // it. A name equal to the computer's is stored as none, so it follows
      // the computer's if that changes.
      prefSetting("svalDeviceName", lazy.DEVICE_NAME_PREF, {
        type: "string",
        get: name => name || lazy.computerName(),
        set: typed => {
          const name = String(typed).replace(/\s+/g, " ").trim();
          return name === lazy.computerName() ? "" : name;
        },
        // A tidied name the pref already holds changes nothing, so the field
        // is drawn again with it.
        onUserChange: (_value, _deps, setting) => setting.onChange(),
        disabled: isPrivateOnly,
      });
      Preferences.addSetting({ id: "svalOtherDevices" });
      SettingGroupManager.registerGroups({
        svalYourDevices: {
          headingLevel: 2,
          controlAttrs: {
            label: "Devices",
            searchkeywords: "device name other devices add a device code",
          },
          items: [
            {
              id: "svalDeviceName",
              control: "sval-field",
              controlAttrs: {
                id: "sval-device-name",
                label: "Device name",
                description:
                  "Other devices show the device name next to agent Workspaces.",
                placeholder: lazy.computerName(),
                size: "code",
                maxlength: "64",
                spellcheck: "false",
                autocomplete: "off",
              },
            },
            {
              id: "svalOtherDevices",
              control: "moz-fieldset",
              controlAttrs: { label: "Other devices" },
              items: [
                SvalSettingsPage.partItem(
                  "svalOtherDevicesList",
                  "svalOtherDevicesList"
                ),
              ],
            },
            SvalSettingsPage.partItem("svalAddDevice", "svalAddDevice"),
          ],
        },
      });
    },
  };

  window.SvalDevicesSettings = SvalDevicesSettings;
}
